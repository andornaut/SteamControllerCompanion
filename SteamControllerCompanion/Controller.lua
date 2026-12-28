-- Binds the keys that our Steam layout sends for the back buttons and for holding View or Menu.
local _, ns = ...

-- Holding Menu changes Steam's own mode and sends the key of the WoW mode that goes with it.
local GAMEPAD_KEY, MOUSE_KEY = "CTRL-SHIFT-F10", "CTRL-SHIFT-F9"
-- Values other than TRAVEL and those in CLICKS are the names of WoW's own bindings.
ns.BUTTON_ACTIONS = {
	{ "NONE", "None" },
	{ "TOGGLEWORLDMAP", "Map" },
	{ "OPENALLBAGS", "Bags" },
	{ "TRAVEL", "Travel (mount or form)", "If you can't mount here, Travel tries Travel Form or Ghost Wolf." },
	{ "TOGGLECHARACTER0", "Character" },
	{ "TOGGLESPELLBOOK", "Spellbook" },
	{ "TOGGLEAUTORUN", "Auto-run" },
	{ "TOGGLEQUESTLOG", "Quest log" },
	{ "TOGGLEGROUPFINDER", "Group finder" },
	{ "TOGGLESOCIAL", "Friends" },
	{ "TOGGLEACHIEVEMENT", "Achievements", "Earn an achievement or join a guild to open this window." },
	{ "TOGGLETALENTS", "Talents" },
	{ "CALENDAR", "Calendar" },
	{ "TOGGLEGUILDTAB", "Guild" },
}
ns.HOLD_ACTIONS = {
	{ "EDITBARS", "Edit the gamepad bars" },
	{ "OPTIONS", "Open this add-on's options" },
}
-- The add-on cannot see these buttons itself. The add-on's layout in Steam sends these keys for them. The
-- options list them in this order, which is Steam's.
ns.CONTROLLER_BUTTONS = {
	{ id = "l4", key = "CTRL-SHIFT-F5", name = "L4 (upper left back button)", default = "TOGGLEAUTORUN" },
	{ id = "l5", key = "CTRL-SHIFT-F6", name = "L5 (lower left back button)", default = "TRAVEL" },
	{ id = "r4", key = "CTRL-SHIFT-F7", name = "R4 (upper right back button)", default = "TOGGLEWORLDMAP" },
	{ id = "r5", key = "CTRL-SHIFT-F8", name = "R5 (lower right back button)", default = "OPENALLBAGS" },
	{ id = "view", key = "CTRL-SHIFT-F4", name = "Hold View", default = "EDITBARS", isHold = true },
}
local TRAVEL_SPELLS = { 783, 2645 } -- Travel Form, Ghost Wolf
local INTERACT_CVAR = "interactOnLeftClick"
local MODE_CVAR = "InputDeviceInterfaceStyle"
-- Delay automatic corrections after login or a mode switch to ignore leftover input.
local QUIET_SECONDS = 2

local frame = CreateFrame("Frame")
local pending

function ns.Say(text)
	print("Steam Controller Companion: " .. text)
end

local mountButton = CreateFrame("Button", "SteamControllerCompanionMountButton")
mountButton:SetScript("OnClick", function()
	if IsMounted() then
		Dismount()
	else
		C_MountJournal.SummonByID(0) -- A random favorite
	end
end)

local optionsButton = CreateFrame("Button", "SteamControllerCompanionOptionsButton")
optionsButton:SetScript("OnClick", function() ns.OpenOptions() end)

-- Without a binding, WoW uses that of the same key with fewer modifiers. Ctrl-Shift-F8 could open a bag, as F8 does.
local nothingButton = CreateFrame("Button", "SteamControllerCompanionNothingButton")

function ns.IsGamepadMode()
	return C_InputInterfaceStyle.GetCurrentStyle() == Enum.InputDeviceInterfaceType.Gamepad
end

local notice = CreateFrame("Frame", nil, UIParent)
notice:Hide()
notice:SetFrameStrata("FULLSCREEN_DIALOG")
notice:SetPoint("CENTER", 0, 120)
notice:SetSize(620, 90)
local noticeBackground = notice:CreateTexture(nil, "BACKGROUND")
noticeBackground:SetAllPoints()
noticeBackground:SetColorTexture(0, 0, 0, 0.8)
local noticeText = notice:CreateFontString(nil, "ARTWORK", "GameFontNormalHuge")
noticeText:SetPoint("CENTER")

local function ShowNotice(text, isGamepad)
	noticeText:SetText(text:format(isGamepad and "gamepad" or "mouse and keyboard"))
	notice:Show()
end

-- True for gamepad, false for mouse and keyboard, nil if no switch is pending.
local onRelease, afterCombat
local quietUntil = 0

local function SetMode(isGamepad)
	quietUntil = GetTime() + QUIET_SECONDS
	local modes = Enum.InputDeviceInterfaceType
	C_CVar.SetCVar(MODE_CVAR, tostring(isGamepad and modes.Gamepad or modes.Mkb))
end

-- Hears presses without taking them from WoW, only while one could correct the mode. WoW does not tell a frame that
-- lets a press through about its release, so the press itself has to switch.
local listener = CreateFrame("Frame", nil, nil, "InsecureKeyboardInputPropagatorTemplate")
listener:Hide()
listener:EnableKeyboard(true)
listener:EnableGamePadButton(true)
listener:RegisterEvent("GLOBAL_MOUSE_DOWN")

local function UpdateListener()
	listener:SetShown(afterCombat ~= nil or not ns.IsGamepadMode())
end

local function SetAfterCombat(isGamepad)
	afterCombat = isGamepad
	UpdateListener()
end

local function CorrectMode(isGamepad)
	if isGamepad == nil or isGamepad == ns.IsGamepadMode() or onRelease ~= nil or not listener:IsShown()
		or InCombatLockdown() or GetTime() < quietUntil then
		return
	end
	SetMode(isGamepad)
end

-- Ignore the keys Steam sends for Menu so a pending switch cannot override the new request.
local LAYOUT_KEYS = { LCTRL = true, LSHIFT = true, F9 = true, F10 = true }
listener:SetScript("OnKeyDown", function(_, key)
	if not LAYOUT_KEYS[key] then
		CorrectMode(afterCombat)
	end
end)
listener:SetScript("OnEvent", function() CorrectMode(afterCombat) end)
-- Steam sends gamepad buttons only in its gamepad mode.
listener:SetScript("OnGamePadButtonDown", function() CorrectMode(true) end)

-- WoW reloads immediately on a mode change and ignores changes from timers.
-- Show the notice on press and switch on release or the next press. A press of the other mode replaces a waiting one.
-- WoW loses keys pressed during the reload and the add-on cannot find out, so the notice says to wait.
local modeButton = CreateFrame("Button", "SteamControllerCompanionModeButton")
modeButton:RegisterForClicks("AnyDown", "AnyUp")
modeButton:SetScript("OnClick", function(_, mode, isDown)
	local isGamepad = mode == "gamepad"
	local isStarting = isGamepad ~= onRelease
	if isStarting and not isDown then
		return
	end
	onRelease = nil
	if isStarting then
		notice:Hide()
		SetAfterCombat(nil)
		if isGamepad == ns.IsGamepadMode() then
			return
		end
	end
	if InCombatLockdown() then
		notice:Hide()
		SetAfterCombat(isGamepad)
		ns.Say("gamepad mode cannot change in combat. It changes the first time you press something after combat.")
	elseif isStarting then
		onRelease = isGamepad
		ShowNotice("Release Menu to switch to\n%s mode.\nWait for WoW to reload before you hold it again.", isGamepad)
	else
		notice:Hide()
		SetMode(isGamepad)
	end
end)

local function CanMount()
	for _, id in ipairs(C_MountJournal.GetMountIDs()) do
		local collected = select(11, C_MountJournal.GetMountInfoByID(id))
		if collected and C_MountJournal.GetMountUsabilityByID(id, true) then
			return true
		end
	end
	return false
end

local function BindTravel(key)
	if IsMounted() or CanMount() then
		SetOverrideBindingClick(frame, true, key, mountButton:GetName())
		return
	end
	for _, spell in ipairs(TRAVEL_SPELLS) do
		if C_SpellBook.IsSpellKnown(spell) then
			SetOverrideBindingSpell(frame, true, key, C_Spell.GetSpellName(spell))
			return
		end
	end
	SetOverrideBindingClick(frame, true, key, nothingButton:GetName())
end

local CLICKS = {
	NONE = nothingButton:GetName(),
	OPTIONS = optionsButton:GetName(),
	CALENDAR = "GameTimeFrame", -- The minimap calendar button has no named binding.
	EDITBARS = "GamepadActionBarEditFrameEnterEditMode", -- WoW's own
}

-- In gamepad mode, turn off left-click interaction so WoW handles selection and ground targeting.
local isLeftClickSet
local function SetLeftClick()
	isLeftClickSet = true
	local db = SteamControllerCompanionDB
	local value = C_CVar.GetCVar(INTERACT_CVAR)
	if ns.IsGamepadMode() then
		if value ~= "0" then
			db.restoresLeftClick = true
			C_CVar.SetCVar(INTERACT_CVAR, "0")
		end
	elseif db.restoresLeftClick == true then
		if value == "0" then
			C_CVar.SetCVar(INTERACT_CVAR, "1")
		end
		if C_CVar.GetCVar(INTERACT_CVAR) == "1" then
			db.restoresLeftClick = nil
		end
	end
end

-- Bindings cannot change in combat, so they wait for its end.
function ns.ApplyController()
	if InCombatLockdown() then
		pending = true
		return
	end
	pending = nil
	if not isLeftClickSet then
		SetLeftClick()
	end
	ClearOverrideBindings(frame)
	local db = SteamControllerCompanionDB
	UpdateListener()
	SetOverrideBindingClick(frame, true, GAMEPAD_KEY, modeButton:GetName(), "gamepad")
	SetOverrideBindingClick(frame, true, MOUSE_KEY, modeButton:GetName(), "mouse")
	-- If the player turns interaction back on, bind left click to selection only.
	if ns.IsGamepadMode() and C_CVar.GetCVar(INTERACT_CVAR) ~= "0" then
		SetOverrideBinding(frame, true, "BUTTON1", "TARGETMOUSEOVER")
	end
	for _, button in ipairs(ns.CONTROLLER_BUTTONS) do
		local action = db[button.id]
		if action == "TRAVEL" then
			BindTravel(button.key)
		elseif CLICKS[action] then
			SetOverrideBindingClick(frame, true, button.key, CLICKS[action])
		else
			SetOverrideBinding(frame, true, button.key, action)
		end
	end
end

local function LoadAction(button, saved)
	if saved == nil then
		return button.default
	end
	for _, choice in ipairs(button.isHold and ns.HOLD_ACTIONS or ns.BUTTON_ACTIONS) do
		if saved == choice[1] then
			return saved
		end
	end
	ns.Say("Unknown action for " .. button.name .. ". Using its default.")
	return button.default
end

local function LoadSettings()
	local db = SteamControllerCompanionDB
	if type(db) ~= "table" then
		if db ~= nil then
			ns.Say("Could not read the saved settings. Using defaults.")
		end
		db = {}
		SteamControllerCompanionDB = db
	end
	for _, button in ipairs(ns.CONTROLLER_BUTTONS) do
		db[button.id] = LoadAction(button, db[button.id])
	end
end

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, cvar)
	if event == "CVAR_UPDATE" then
		if cvar ~= INTERACT_CVAR then
			return
		end
		if isLeftClickSet and not ns.IsGamepadMode() and C_CVar.GetCVar(INTERACT_CVAR) == "0" then
			SteamControllerCompanionDB.restoresLeftClick = nil -- The player's own choice
		end
	elseif event == "GAME_PAD_DISCONNECTED" and onRelease ~= nil and #C_GamePad.GetAllDeviceIDs() == 0 then
		-- A disconnected controller may never send the release that ends a Menu hold.
		onRelease = nil
		notice:Hide()
	elseif event == "PLAYER_REGEN_DISABLED" then
		if afterCombat ~= nil then
			notice:Hide() -- It comes back after this fight
		end
		return
	elseif event == "PLAYER_REGEN_ENABLED" then
		if afterCombat ~= nil then
			ShowNotice("Switching to %s mode\nwhen you press something.", afterCombat)
		end
		if not pending then
			return
		end
	elseif event == "PLAYER_LOGIN" then
		quietUntil = GetTime() + QUIET_SECONDS
		LoadSettings()
		for _, name in ipairs({
			"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED", "NEW_MOUNT_ADDED", "PLAYER_LEVEL_UP",
			"MOUNT_JOURNAL_USABILITY_CHANGED", "PLAYER_MOUNT_DISPLAY_CHANGED", "PLAYER_ENTERING_WORLD",
			"ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA",
			"CVAR_UPDATE", "GAME_PAD_CONNECTED", "GAME_PAD_DISCONNECTED",
		}) do
			frame:RegisterEvent(name)
		end
	end
	ns.ApplyController()
end)
