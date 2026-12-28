-- Binds the keys that our Steam layout sends for the back buttons and for holding View or Menu.
local _, ns = ...

-- Holding Menu changes Steam's own mode and sends the key of the WoW mode that goes with it.
local GAMEPAD_KEY, MOUSE_KEY = "CTRL-SHIFT-F10", "CTRL-SHIFT-F9"
-- Values other than TRAVEL and those in CLICKS are the names of WoW's own bindings.
ns.BUTTON_ACTIONS = {
	{ "NONE", "None" },
	{ "TOGGLEWORLDMAP", "Map" },
	{ "OPENALLBAGS", "Bags" },
	{ "TRAVEL", "Travel (mount or form)" },
	{ "TOGGLECHARACTER0", "Character" },
	{ "TOGGLESPELLBOOK", "Spellbook" },
	{ "TOGGLEAUTORUN", "Auto-run" },
	{ "TOGGLEQUESTLOG", "Quest log" },
	{ "TOGGLEGROUPFINDER", "Group finder" },
	{ "TOGGLESOCIAL", "Friends" },
}
ns.HOLD_ACTIONS = {
	{ "EDITBARS", "Edit the gamepad bars" },
	{ "OPTIONS", "Open Steam Controller Companion options" },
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
local MODE_CVAR = "InputDeviceInterfaceStyle"
-- After a change of mode or a login, how long presses do not change the mode again. The last events from before the
-- change can still arrive.
local QUIET_SECONDS = 2

local frame = CreateFrame("Frame")
local pending

-- Every chat message goes through this, so that all name the add-on.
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

local isSwitching, wantsGamepad -- From the press that shows the notice to the one that switches
local afterCombat -- The mode to change to after combat: true for gamepad, false for mouse and keyboard, nil for neither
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
	if isGamepad == nil or isGamepad == ns.IsGamepadMode() or isSwitching or not listener:IsShown()
		or InCombatLockdown() or GetTime() < quietUntil then
		return
	end
	SetMode(isGamepad)
end

-- Holding Menu presses these itself, and its own key decides the mode.
local LAYOUT_KEYS = { LCTRL = true, LSHIFT = true, F9 = true, F10 = true }
listener:SetScript("OnKeyDown", function(_, key)
	if not LAYOUT_KEYS[key] then
		CorrectMode(afterCombat)
	end
end)
listener:SetScript("OnEvent", function() CorrectMode(afterCombat) end)
-- Steam sends gamepad buttons only in its gamepad mode.
listener:SetScript("OnGamePadButtonDown", function() CorrectMode(true) end)

-- Switches between Gamepad (Alpha) mode and the mouse and keyboard, as the checkbox in WoW's options does, unless WoW
-- already has the mode that the key asks for. WoW then reloads its interface before it can draw anything, and ignores a
-- change that a timer makes. So the first key press shows a notice, and its release or a second press switches,
-- whichever comes first. In combat WoW refuses, so the first press after it switches.
local modeButton = CreateFrame("Button", "SteamControllerCompanionModeButton")
modeButton:RegisterForClicks("AnyDown", "AnyUp")
modeButton:SetScript("OnClick", function(_, mode, isDown)
	if not isSwitching and not isDown then
		return
	end
	local isStarting = not isSwitching
	if isStarting then
		notice:Hide()
		wantsGamepad = mode == "gamepad"
		SetAfterCombat(nil)
		if wantsGamepad == ns.IsGamepadMode() then
			return
		end
	end
	isSwitching = false
	if InCombatLockdown() then
		notice:Hide()
		SetAfterCombat(wantsGamepad)
		ns.Say("gamepad mode cannot change in combat. It changes the first time you press something after combat.")
	elseif isStarting then
		isSwitching = true
		ShowNotice("Switching to %s mode.\nPlease wait...", wantsGamepad)
	else
		notice:Hide()
		SetMode(wantsGamepad)
	end
end)

local function HasMount()
	for _, id in ipairs(C_MountJournal.GetMountIDs()) do
		-- An owned mount can need a higher level. Being indoors now does not matter.
		if select(11, C_MountJournal.GetMountInfoByID(id)) and C_MountJournal.GetMountUsabilityByID(id, false) then
			return true
		end
	end
	return false
end

-- Binds the best way to travel that the character has now, or nothing.
local function BindTravel(key)
	if HasMount() then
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
	EDITBARS = "GamepadActionBarEditFrameEnterEditMode", -- WoW's own
}

-- Bindings cannot change in combat, so they wait for its end.
function ns.ApplyController()
	if InCombatLockdown() then
		pending = true
		return
	end
	pending = nil
	ClearOverrideBindings(frame)
	local db = SteamControllerCompanionDB
	UpdateListener()
	SetOverrideBindingClick(frame, true, GAMEPAD_KEY, modeButton:GetName(), "gamepad")
	SetOverrideBindingClick(frame, true, MOUSE_KEY, modeButton:GetName(), "mouse")
	-- A tap on a pad is a left click, which also uses the target while WoW's "Interact on Left Click" is on. This makes
	-- it only select. Windows and buttons still get normal clicks.
	if ns.IsGamepadMode() then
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

frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_REGEN_DISABLED" then
		if afterCombat ~= nil then
			notice:Hide() -- It comes back after this fight
		end
		return
	end
	if event == "PLAYER_REGEN_ENABLED" and afterCombat ~= nil then
		ShowNotice("Switching to %s mode\nwhen you press something.", afterCombat)
	end
	if event == "PLAYER_LOGIN" then
		quietUntil = GetTime() + QUIET_SECONDS
		SteamControllerCompanionDB = SteamControllerCompanionDB or {}
		for _, button in ipairs(ns.CONTROLLER_BUTTONS) do
			SteamControllerCompanionDB[button.id] = SteamControllerCompanionDB[button.id] or button.default
		end
		for _, name in ipairs({
			"PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED", "SPELLS_CHANGED", "NEW_MOUNT_ADDED", "PLAYER_LEVEL_UP",
		}) do
			frame:RegisterEvent(name)
		end
	elseif event == "PLAYER_REGEN_ENABLED" and not pending then
		return
	end
	ns.ApplyController()
end)
