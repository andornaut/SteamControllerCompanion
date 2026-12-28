-- A stand-in for the parts of WoW's API that the add-on uses. new() returns a fresh game.
local function noop() end

-- Stub missing methods only for capitalized names so unset add-on fields still return nil.
local function Widget()
	local widget = { regions = {} }
	function widget.SetScript(self, name, handler) rawset(self, name, handler) end
	function widget.CreateTexture() return Widget() end
	function widget.CreateFontString()
		local text = Widget()
		function text.GetStringHeight() return 12 end
		table.insert(widget.regions, text)
		return text
	end
	function widget.SetText(self, value) rawset(self, "text", value) end
	function widget.IsShown(self) return rawget(self, "shown") or false end
	function widget.IsVisible(self)
		local parent = rawget(self, "parent")
		return self:IsShown() and (not parent or parent:IsVisible())
	end
	function widget.SetShown(self, value)
		local wasShown = self:IsShown()
		rawset(self, "shown", value)
		local handler = rawget(self, value and "OnShow" or "OnHide")
		if handler and value ~= wasShown then
			handler(self)
		end
	end
	function widget.Show(self) self:SetShown(true) end
	function widget.Hide(self) self:SetShown(false) end
	return setmetatable(widget, { __index = function(_, name) return name:find("^%u") and noop or nil end })
end

local function AddControls(game, frames)
	function game.fire(event, ...)
		for _, frame in ipairs(frames) do
			if frame.events[event] and frame.OnEvent then
				frame:OnEvent(event, ...)
			end
		end
	end

	function game.pressKey(key, modifiers)
		game.modifiers = modifiers
		for _, frame in ipairs(frames) do
			if frame.keyboard and frame:IsVisible() then
				frame:OnKeyDown(key)
			end
		end
		game.modifiers = nil
	end

	function game.hasText(part, isShown)
		for _, widget in ipairs(isShown and game.shownFrames() or frames) do
			for _, region in ipairs(widget.regions) do
				if type(rawget(region, "text")) == "string" and region.text:find(part, 1, true) then
					return true
				end
			end
		end
		return false
	end

	function game.shownFrames()
		local shown = {}
		for _, frame in ipairs(frames) do
			if frame:IsShown() then
				table.insert(shown, frame)
			end
		end
		return shown
	end

	function game.isVisible(part) return game.hasText(part, true) end

	function game.login()
		local ns = {}
		for line in io.lines("SteamControllerCompanion/SteamControllerCompanion.toc") do
			if line:find("%.lua$") then
				assert(loadfile("SteamControllerCompanion/" .. line))("SteamControllerCompanion", ns)
			end
		end
		game.fire("PLAYER_LOGIN")
		game.fire("PLAYER_ENTERING_WORLD")
	end

	-- As WoW does after a mode change. The saved options stay.
	function game.reload(style)
		for index in pairs(frames) do
			frames[index] = nil
		end
		for key in pairs(game.bindings) do
			game.bindings[key] = nil
		end
		game.cvars.InputDeviceInterfaceStyle = style
		game.login()
	end
end

local function AddOptionControls(game, frames)
	function game.option(name)
		local found
		for _, frame in ipairs(frames) do
			local title = rawget(frame, "title")
			if title == name then
				assert(not found, "two options are named " .. name)
				found = frame
			end
		end
		return assert(found, "no option is named " .. name)
	end

	function game.dropdowns()
		local dropdowns = {}
		for _, frame in ipairs(frames) do
			if rawget(frame, "choices") then
				table.insert(dropdowns, frame)
			end
		end
		return dropdowns
	end

	-- The choices in the open list, by their text.
	function game.listed()
		local listed = {}
		for _, frame in ipairs(frames) do
			if rawget(frame, "value") and frame:IsVisible() then
				listed[frame.text] = frame
			end
		end
		return listed
	end

	function game.choose(name, label)
		local dropdown = game.option(name)
		game.page:Show()
		dropdown:OnClick()
		local item = assert(game.listed()[label], name .. " does not offer " .. label)
		item:OnClick()
		assert(dropdown.text == label, name .. " shows " .. dropdown.text)
	end
end

-- Frames, WoW's settings and its modes.
local function GetInterface(game, frames)
	return {
		print = function(text) table.insert(game.printed, text) end,
		CreateFrame = function(_, name, parent, template)
			local frame = Widget()
			if template == "InsecureKeyboardInputPropagatorTemplate" then
				frame.EnableKeyboard = function(_, enabled) frame.keyboard = enabled end
				frame.EnableGamePadButton = function() game.listener = frame end
			end
			frame.parent, frame.shown = parent, true
			frame.events = {}
			frame.RegisterEvent = function(_, event) frame.events[event] = true end
			frame.GetName = function() return name end
			table.insert(frames, frame)
			if name then
				game[name] = frame
			end
			return frame
		end,
		hooksecurefunc = function(object, name, hook)
			local original = object[name]
			object[name] = function(...)
				original(...)
				hook(...)
			end
		end,
		C_GamePad = { GetAllDeviceIDs = function() return game.devices end },
		CreateKeyChordStringUsingMetaKeyState = function(key)
			return game.modifiers and game.modifiers .. "-" .. key or key
		end,
		GetTime = function() return game.time end,
		InCombatLockdown = function() return game.inCombat end,
		UIParent = Widget(),
		SlashCmdList = {},
		Enum = { InputDeviceInterfaceType = { Mkb = 0, Gamepad = 1 } },
		C_InputInterfaceStyle = { GetCurrentStyle = function() return tonumber(game.cvars.InputDeviceInterfaceStyle) end },
		C_CVar = {
			GetCVar = function(name) return game.cvars[name] end,
			SetCVar = function(name, value)
				assert(not game.inCombat, name .. " changed in combat")
				game.cvars[name] = value
				if name == "InputDeviceInterfaceStyle" then
					game.cvarWrites = game.cvarWrites + 1
				end
			end,
		},
	}
end

-- Key bindings, each kept as text.
local function GetBindings(game)
	local owners = {}
	local function Bind(frame, _, key, command)
		assert(not game.inCombat, "a binding changed in combat")
		game.bindings[key], owners[key] = command, frame
	end
	return {
		ClearOverrideBindings = function(frame)
			for key, owner in pairs(owners) do
				if owner == frame then
					game.bindings[key], owners[key] = nil, nil
				end
			end
		end,
		SetOverrideBinding = Bind,
		SetOverrideBindingSpell = function(frame, _, key, spell) Bind(frame, true, key, "SPELL " .. spell) end,
		SetOverrideBindingClick = function(frame, _, key, button, mouseButton)
			Bind(frame, true, key, "CLICK " .. button .. (mouseButton and ":" .. mouseButton or ""))
		end,
	}
end

-- WoW's options window and its gamepad cursor.
local function GetOptions(game)
	local function AssertMayMove()
		assert(game.cvars.InputDeviceInterfaceStyle == "1", "the gamepad cursor moved without gamepad mode")
		assert(not game.inCombat, "the gamepad cursor moved in combat")
	end
	local window = Widget()
	return {
		GameTooltip = Widget(),
		SettingsPanel = window,
		CreateAnchor = function(...) return { ... } end,
		SmartNavigation = {
			HandlePanelOpen = function(_, frame)
				AssertMayMove()
				game.cursorIn = frame == window and "window" or "list"
			end,
			SetTargetButtonForFrame = function(_, _, button)
				AssertMayMove()
				game.cursorOn = button
			end,
			UpdateParent = AssertMayMove,
			GetCurrentButton = function() return game.cursorOn end,
			SelectTopLeftButton = function()
				AssertMayMove()
				game.cursorOn = "first option"
			end,
		},
		SmartNavigation_MarkFrameIgnored = AssertMayMove,
		SmartNavigation_SetCustomCursorAnchorPointForFrame = AssertMayMove,
		Settings = {
			RegisterCanvasLayoutCategory = function(page)
				game.page = page
				return { GetID = function() return 7 end }
			end,
			RegisterAddOnCategory = noop,
			OpenToCategory = function(id) game.opened = id end,
		},
	}
end

-- Mounts and travel spells.
local function GetTravel(game)
	return {
		IsMounted = function() return game.mounted end,
		Dismount = function() game.mounted = false end,
		C_Spell = { GetSpellName = function(id) return "Spell " .. id end },
		C_SpellBook = { IsSpellKnown = function(id) return game.travelSpell == id end },
		C_MountJournal = {
			GetMountIDs = function() return game.mounts end,
			GetMountInfoByID = function() return nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, true end,
			GetMountUsabilityByID = function(_, checkIndoors)
				return game.level >= 40 and not game.mountsBlocked and not (checkIndoors and game.indoors)
			end,
			SummonByID = function(id) game.summonedID = id end,
		},
	}
end

local wow = {}

function wow.new()
	local game = {
		devices = {},
		mounts = {}, level = 14, time = 0, printed = {}, bindings = {}, inCombat = false,
		cvars = { InputDeviceInterfaceStyle = "1" }, cvarWrites = 0,
	}
	local frames = {}
	AddControls(game, frames)
	AddOptionControls(game, frames)
	for _, globals in ipairs({ GetInterface(game, frames), GetBindings(game), GetOptions(game), GetTravel(game) }) do
		for name, value in pairs(globals) do
			_G[name] = value
		end
	end
	SteamControllerCompanionDB, SteamControllerCompanion_OpenOptions = nil, nil
	return game
end

return wow
