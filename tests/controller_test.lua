local wow = dofile("tests/wow.lua")
local tests = {}

function tests.the_layouts_keys_work_without_any_setup()
	local game = wow.new()
	game.login()
	for key, action in pairs({
		["CTRL-SHIFT-F9"] = "CLICK SteamControllerCompanionModeButton:mouse",
		["CTRL-SHIFT-F10"] = "CLICK SteamControllerCompanionModeButton:gamepad",
		["CTRL-SHIFT-F5"] = "TOGGLEAUTORUN",
		["CTRL-SHIFT-F7"] = "TOGGLEWORLDMAP",
		["CTRL-SHIFT-F8"] = "OPENALLBAGS",
		["CTRL-SHIFT-F4"] = "CLICK SteamControllerCompanionOptionsButton",
	}) do
		assert(game.bindings[key] == action, key)
	end
end

function tests.unreadable_saved_settings_warn_and_restore_defaults()
	local game = wow.new()
	SteamControllerCompanionDB = "invalid"
	game.login()
	assert(#game.printed == 1 and game.printed[1]:find("saved settings"))
	assert(game.bindings["CTRL-SHIFT-F5"] == "TOGGLEAUTORUN")
	assert(game.option("R4 (upper right back button)").text == "Map")
end

function tests.only_invalid_saved_actions_revert_to_their_button_defaults()
	local game = wow.new()
	SteamControllerCompanionDB = { l4 = "UNKNOWN", l5 = "UNKNOWN", r4 = "OPENALLBAGS", view = "UNKNOWN" }
	game.login()
	assert(#game.printed == 3)
	assert(game.bindings["CTRL-SHIFT-F5"] == "TOGGLEAUTORUN")
	assert(game.option("L5 (lower left back button)").text == "Travel (mount or form)")
	assert(game.bindings["CTRL-SHIFT-F7"] == "OPENALLBAGS")
	assert(game.bindings["CTRL-SHIFT-F4"] == "CLICK SteamControllerCompanionOptionsButton")
end

function tests.travel_prefers_a_usable_mount_then_a_spell()
	local game = wow.new()
	game.mounts = { 5 }
	game.login()
	assert(game.bindings["CTRL-SHIFT-F6"] == "CLICK SteamControllerCompanionNothingButton")
	game.travelSpell = 2645
	game.fire("SPELLS_CHANGED")
	assert(game.bindings["CTRL-SHIFT-F6"] == "SPELL Spell 2645")
	game.level = 40
	game.fire("PLAYER_LEVEL_UP")
	assert(game.bindings["CTRL-SHIFT-F6"] == "CLICK SteamControllerCompanionMountButton")
	game.SteamControllerCompanionMountButton.OnClick()
	assert(game.summonedID == 0, "expected a random favorite mount")
end

function tests.travel_updates_when_mounting_changes_in_the_same_zone_or_across_zones()
	local game = wow.new()
	game.mounts, game.level, game.travelSpell = { 5 }, 40, 2645
	game.login()
	local key = "CTRL-SHIFT-F6"
	local mount = "CLICK SteamControllerCompanionMountButton"
	game.indoors = true
	game.fire("ZONE_CHANGED_INDOORS")
	assert(game.bindings[key] == "SPELL Spell 2645")
	game.indoors = false
	game.fire("ZONE_CHANGED")
	assert(game.bindings[key] == mount)
	game.mountsBlocked = true
	game.fire("ZONE_CHANGED_NEW_AREA")
	assert(game.bindings[key] == "SPELL Spell 2645")
	game.mountsBlocked = false
	game.fire("MOUNT_JOURNAL_USABILITY_CHANGED")
	assert(game.bindings[key] == mount)
	game.mountsBlocked = true
	game.fire("PLAYER_ENTERING_WORLD")
	assert(game.bindings[key] == "SPELL Spell 2645")
end

function tests.travel_can_dismount_where_mounting_is_blocked()
	local game = wow.new()
	game.mounted, game.travelSpell = true, 783
	game.login()
	assert(game.bindings["CTRL-SHIFT-F6"] == "CLICK SteamControllerCompanionMountButton")
	game.SteamControllerCompanionMountButton.OnClick()
	assert(game.mounted == false and game.summonedID == nil)
	game.fire("PLAYER_MOUNT_DISPLAY_CHANGED")
	assert(game.bindings["CTRL-SHIFT-F6"] == "SPELL Spell 783")
end

function tests.travel_waits_for_combat_to_end_before_rebinding()
	local game = wow.new()
	game.mounts, game.level, game.travelSpell = { 5 }, 40, 783
	game.login()
	game.inCombat, game.mountsBlocked = true, true
	game.fire("MOUNT_JOURNAL_USABILITY_CHANGED")
	assert(game.bindings["CTRL-SHIFT-F6"] == "CLICK SteamControllerCompanionMountButton")
	game.inCombat = false
	game.fire("PLAYER_REGEN_ENABLED")
	assert(game.bindings["CTRL-SHIFT-F6"] == "SPELL Spell 783")
end

function tests.back_buttons_can_open_more_windows_instead_of_travel()
	local game = wow.new()
	game.login()
	for label, binding in pairs({
		Achievements = "TOGGLEACHIEVEMENT",
		Talents = "TOGGLETALENTS",
		Calendar = "CLICK GameTimeFrame",
		Guild = "TOGGLEGUILDTAB",
	}) do
		game.choose("L5 (lower left back button)", label)
		game.fire("MOUNT_JOURNAL_USABILITY_CHANGED")
		assert(game.bindings["CTRL-SHIFT-F6"] == binding, label)
	end
end

function tests.a_button_switches_gamepad_mode_except_in_combat()
	local game = wow.new()
	game.login()
	local function Click(isDown)
		game.SteamControllerCompanionModeButton.OnClick(nil, "mouse", isDown)
		return game.cvars.InputDeviceInterfaceStyle
	end
	assert(Click(true) == "1", "WoW reloads before the notice can show")
	assert(game.isVisible("Release Menu"))
	assert(Click(false) == "0", "the release does not switch")
	game.cvars.InputDeviceInterfaceStyle = "1"
	Click(true)
	assert(Click(true) == "0", "a second press does not switch")
	assert(Click(false) == "0", "the release after a switch switches back")
	game.cvars.InputDeviceInterfaceStyle = "1"
	Click(true)
	game.inCombat = true
	assert(Click(true) == "1")
	game.inCombat = false
	assert(Click(false) == "1", "a press during combat switches after it")
end

function tests.combat_during_the_notice_is_reported_once()
	local game = wow.new()
	game.login()
	local function Click(isDown) game.SteamControllerCompanionModeButton.OnClick(nil, "mouse", isDown) end
	Click(true)
	game.inCombat = true
	Click(false)
	Click(false)
	assert(#game.printed == 1, #game.printed .. " messages")
	assert(game.printed[1]:find("cannot change in combat", 1, true))
	assert(game.cvars.InputDeviceInterfaceStyle == "1")
end

local GAMEPAD, MOUSE = "1", "0"

-- Advance past the login delay for automatic mode corrections.
local function StartIn(style)
	local game = wow.new()
	game.cvars.InputDeviceInterfaceStyle = style
	game.login()
	game.time = game.time + 60
	return game
end

local function HoldMenu(game, mode)
	game.SteamControllerCompanionModeButton.OnClick(nil, mode, true)
	game.SteamControllerCompanionModeButton.OnClick(nil, mode, false)
end

-- What the listener hears, only while it shows, as in WoW.
local function Hear(game, script, ...)
	if game.listener:IsShown() then
		game.listener[script](game.listener, ...)
	end
end

local function AssertMode(game, style, writes, message)
	assert(game.cvars.InputDeviceInterfaceStyle == style, message)
	assert(game.cvarWrites == writes, (message or "") .. " changed " .. game.cvarWrites .. " times")
end

local function EndCombat(game)
	game.inCombat = false
	game.fire("PLAYER_REGEN_ENABLED")
end

function tests.holding_menu_sets_the_mode_that_goes_with_steams()
	for _, style in ipairs({ GAMEPAD, MOUSE }) do
		for mode, expected in pairs({ gamepad = GAMEPAD, mouse = MOUSE }) do
			local game = StartIn(style)
			HoldMenu(game, mode)
			AssertMode(game, expected, style == expected and 0 or 1, mode)
		end
	end
end

function tests.a_hold_of_the_other_mode_replaces_the_one_that_waits_for_its_release()
	local game = StartIn(GAMEPAD)
	local Click = game.SteamControllerCompanionModeButton.OnClick
	Click(nil, "mouse", true)
	Click(nil, "gamepad", true)
	assert(not game.isVisible("Release Menu"), "the notice of the first hold stays")
	Click(nil, "mouse", false)
	Click(nil, "gamepad", false)
	AssertMode(game, GAMEPAD, 0, "a late release")
	HoldMenu(game, "mouse")
	AssertMode(game, MOUSE, 1, "the next hold")
end

function tests.the_first_press_after_combat_makes_the_change_that_combat_refused()
	for name, press in pairs({
		key = function(game) Hear(game, "OnKeyDown", "SPACE") end,
		click = function(game) Hear(game, "OnEvent", "GLOBAL_MOUSE_DOWN") end,
	}) do
		local game = StartIn(GAMEPAD)
		game.inCombat = true
		HoldMenu(game, "mouse")
		press(game)
		AssertMode(game, GAMEPAD, 0, name .. " in combat")
		EndCombat(game)
		assert(game.hasText("Switching to mouse and keyboard mode"), "no notice before the change")
		press(game)
		AssertMode(game, MOUSE, 1, name .. " on the first press")
		press(game)
		AssertMode(game, MOUSE, 1, name)
	end
end

function tests.a_new_fight_hides_the_notice_of_a_waiting_change_until_it_ends()
	local game = StartIn(GAMEPAD)
	game.inCombat = true
	HoldMenu(game, "mouse")
	EndCombat(game)
	assert(game.isVisible("Switching to mouse and keyboard mode"))
	game.fire("PLAYER_REGEN_DISABLED")
	game.inCombat = true
	assert(not game.isVisible("Switching to mouse and keyboard mode"), "the notice stays in a new fight")
	EndCombat(game)
	assert(game.isVisible("Switching to mouse and keyboard mode"))
	Hear(game, "OnKeyDown", "SPACE")
	AssertMode(game, MOUSE, 1)
end

function tests.a_later_hold_replaces_the_change_that_waits_for_the_end_of_combat()
	local game = StartIn(GAMEPAD)
	game.inCombat = true
	HoldMenu(game, "mouse")
	HoldMenu(game, "gamepad")
	EndCombat(game)
	Hear(game, "OnKeyDown", "SPACE")
	AssertMode(game, GAMEPAD, 0)
	assert(not game.listener:IsShown())
end

function tests.the_keys_of_the_layout_do_not_make_the_waiting_change()
	local game = StartIn(GAMEPAD)
	game.inCombat = true
	HoldMenu(game, "mouse")
	EndCombat(game)
	for _, key in ipairs({ "LCTRL", "LSHIFT", "F9", "F10" }) do
		Hear(game, "OnKeyDown", key)
	end
	HoldMenu(game, "gamepad")
	Hear(game, "OnKeyDown", "SPACE")
	AssertMode(game, GAMEPAD, 0)
end

function tests.a_gamepad_button_does_not_make_a_waiting_change_to_the_mouse()
	local game = StartIn(GAMEPAD)
	game.inCombat = true
	HoldMenu(game, "mouse")
	EndCombat(game)
	Hear(game, "OnGamePadButtonDown", "PADFORWARD")
	AssertMode(game, GAMEPAD, 0)
end

function tests.a_gamepad_button_in_mouse_mode_turns_gamepad_mode_on_once()
	local game = StartIn(MOUSE)
	Hear(game, "OnKeyDown", "SPACE")
	Hear(game, "OnEvent", "GLOBAL_MOUSE_DOWN")
	AssertMode(game, MOUSE, 0, "the keyboard or mouse")
	game.inCombat = true
	Hear(game, "OnGamePadButtonDown", "PAD1")
	AssertMode(game, MOUSE, 0, "in combat")
	game.inCombat = false
	Hear(game, "OnGamePadButtonDown", "PAD1")
	Hear(game, "OnGamePadButtonDown", "PAD1")
	AssertMode(game, GAMEPAD, 1, "after combat")
end

function tests.gamepad_buttons_left_over_from_a_change_to_the_mouse_do_not_undo_it()
	local game = StartIn(GAMEPAD)
	HoldMenu(game, "mouse")
	game.fire("SPELLS_CHANGED") -- Refresh the listener before simulating the reload.
	Hear(game, "OnGamePadButtonDown", "PADFORWARD")
	AssertMode(game, MOUSE, 1, "before the reload")
	game.fire("PLAYER_LOGIN")
	game.time = game.time + 1
	Hear(game, "OnGamePadButtonDown", "PADFORWARD")
	AssertMode(game, MOUSE, 1, "after the reload")
	game.time = game.time + 2
	Hear(game, "OnGamePadButtonDown", "PAD1")
	AssertMode(game, GAMEPAD, 2, "later")
end

function tests.presses_are_heard_only_in_mouse_mode()
	assert(not StartIn(GAMEPAD).listener:IsShown())
	assert(StartIn(MOUSE).listener:IsShown())
end

function tests.interact_on_left_click_is_off_only_in_gamepad_mode()
	local game = StartIn(GAMEPAD)
	assert(game.cvars.interactOnLeftClick == "0")
	assert(game.bindings.BUTTON1 == nil)
	game.reload(MOUSE)
	assert(game.cvars.interactOnLeftClick == "1", "the player's setting does not come back")
	assert(game.bindings.BUTTON1 == nil)
	game.reload(GAMEPAD)
	assert(game.cvars.interactOnLeftClick == "0")
end

function tests.a_player_who_keeps_interact_on_left_click_off_never_gets_it_back()
	local game = wow.new()
	game.cvars.interactOnLeftClick = "0"
	game.login()
	game.reload(MOUSE)
	assert(game.cvars.interactOnLeftClick == "0")

	game = StartIn(GAMEPAD)
	game.reload(MOUSE)
	game.cvars.interactOnLeftClick = "0"
	game.fire("CVAR_UPDATE", "interactOnLeftClick")
	game.reload(GAMEPAD)
	game.reload(MOUSE)
	assert(game.cvars.interactOnLeftClick == "0")
end

function tests.restoring_left_click_once_respects_a_later_change_while_the_addon_is_disabled()
	local game = StartIn(GAMEPAD)
	game.reload(MOUSE)
	assert(game.cvars.interactOnLeftClick == "1")
	-- The add-on misses CVAR_UPDATE while disabled.
	game.cvars.interactOnLeftClick = "0"
	game.reload(MOUSE)
	assert(game.cvars.interactOnLeftClick == "0")
end

function tests.a_left_click_only_selects_when_the_player_turns_interacting_on_in_gamepad_mode()
	local game = StartIn(GAMEPAD)
	game.cvars.interactOnLeftClick = "1"
	game.fire("CVAR_UPDATE", "interactOnLeftClick")
	assert(game.bindings.BUTTON1 == "TARGETMOUSEOVER")
	game.inCombat = true
	game.cvars.interactOnLeftClick = "0"
	game.fire("CVAR_UPDATE", "interactOnLeftClick")
	assert(game.bindings.BUTTON1 == "TARGETMOUSEOVER")
	EndCombat(game)
	assert(game.bindings.BUTTON1 == nil)
end

function tests.a_choice_changes_a_button_after_combat()
	local game = wow.new()
	game.cvars.InputDeviceInterfaceStyle = "0"
	game.login()
	game.inCombat = true
	game.choose("R4 (upper right back button)", "Bags")
	assert(game.bindings["CTRL-SHIFT-F7"] == "TOGGLEWORLDMAP")
	game.inCombat = false
	game.fire("PLAYER_REGEN_ENABLED")
	assert(game.bindings["CTRL-SHIFT-F7"] == "OPENALLBAGS")
end

-- WoW uses the binding of F7 for an unbound Ctrl-Shift-F7.
function tests.none_binds_a_button_that_does_nothing()
	local game = wow.new()
	game.login()
	game.choose("R4 (upper right back button)", "None")
	assert(game.bindings["CTRL-SHIFT-F7"] == "CLICK SteamControllerCompanionNothingButton")
end

function tests.holding_view_and_the_back_buttons_offer_the_same_actions()
	local game = wow.new()
	game.login()
	game.choose("View (hold)", "Map")
	assert(game.bindings["CTRL-SHIFT-F4"] == "TOGGLEWORLDMAP")
	game.choose("R5 (lower right back button)", "Open this add-on's options")
	assert(game.bindings["CTRL-SHIFT-F8"] == "CLICK SteamControllerCompanionOptionsButton")
	assert(game.option("R5 (lower right back button)").tooltip:find("combat"))
end

function tests.holding_view_opens_the_options_by_default()
	local game = wow.new()
	game.login()
	assert(game.bindings["CTRL-SHIFT-F4"] == "CLICK SteamControllerCompanionOptionsButton")
	game.SteamControllerCompanionOptionsButton.OnClick()
	assert(game.opened == 7)
end

function tests.a_second_press_resets_the_options()
	local game = wow.new()
	game.login()
	local button = game.option("Reset to defaults")
	game.choose("R4 (upper right back button)", "Bags")
	button:OnClick()
	button:OnLeave()
	button:OnClick()
	assert(SteamControllerCompanionDB.r4 == "OPENALLBAGS", "a press before leaving the button counted")
	button:OnClick()
	assert(SteamControllerCompanionDB.r4 == "TOGGLEWORLDMAP")
	assert(game.option("R4 (upper right back button)").text == "Map")
	assert(game.bindings["CTRL-SHIFT-F7"] == "TOGGLEWORLDMAP")
end

function tests.the_cursor_returns_to_a_dropdown_that_already_has_the_new_hint()
	local game = wow.new()
	game.login()
	local dropdown = game.option("View (hold)")
	local navigation, hint = _G.SmartNavigation, "unset"
	local enter = navigation.HandlePanelOpen
	function navigation.HandlePanelOpen(self, frame)
		enter(self, frame)
		if game.cursorIn == "window" then
			hint = dropdown.tooltip
		end
	end
	game.choose("View (hold)", "Map")
	assert(hint == nil, tostring(hint))
end

function tests.back_button_hints_follow_the_selected_action()
	local game = wow.new()
	game.login()
	local name = "L5 (lower left back button)"
	local button = game.option(name)
	assert(button.tooltip:find("Travel"))
	game.choose(name, "Achievements")
	assert(button.tooltip:find("achievement"))
	game.choose(name, "Map")
	assert(not button.tooltip)
	game.option("Reset to defaults"):OnClick()
	game.option("Reset to defaults"):OnClick()
	assert(button.tooltip:find("Travel"))
end

function tests.every_dropdown_offers_its_default()
	local game = wow.new()
	game.login()
	for _, dropdown in ipairs(game.dropdowns()) do
		local default = dropdown.GetValue()
		game.choose(dropdown.title, dropdown.text)
		assert(dropdown.GetValue() == default, dropdown.title .. " does not offer " .. default)
	end
end

function tests.choices_are_alphabetical_with_none_last()
	local game = wow.new()
	game.login()
	for _, dropdown in ipairs(game.dropdowns()) do
		local choices = dropdown.choices
		assert(choices[#choices][2] == "None", dropdown.title .. " has " .. choices[#choices][2] .. " last")
		for index = 2, #choices - 1 do
			assert(choices[index - 1][2] < choices[index][2], dropdown.title .. ": " .. choices[index][2])
		end
	end
end

function tests.the_gamepad_cursor_enters_the_list_and_comes_back()
	local game = wow.new()
	game.login()
	local dropdown = game.option("R4 (upper right back button)")
	game.page:Show()
	dropdown:OnClick()
	assert(game.cursorIn == "list" and game.cursorOn.text == "Map")
	game.listed()["Quest log"]:OnClick()
	assert(game.cursorIn == "window" and next(game.listed()) == nil)
	dropdown:OnClick()
	assert(game.cursorIn == "list")
	assert(dropdown.text == "Quest log" and game.cursorOn.text == "Quest log")
	assert(game.cursorOn.parent.SmartNavigationCloseHandler() == true, "B also leaves the page")
	assert(game.cursorIn == "window" and next(game.listed()) == nil)
	assert(SteamControllerCompanionDB.r4 == "TOGGLEQUESTLOG")
end

function tests.the_list_closes_for_combat_a_click_elsewhere_and_the_page()
	for name, close in pairs({
		combat = function(game) game.fire("PLAYER_REGEN_DISABLED") end,
		click = function(game) game.fire("GLOBAL_MOUSE_DOWN") end,
		page = function(game)
			game.page:Hide()
			game.page:Show()
		end,
	}) do
		local game = wow.new()
		game.login()
		game.page:Show()
		game.option("R4 (upper right back button)"):OnClick()
		assert(next(game.listed()), name)
		close(game)
		assert(next(game.listed()) == nil, name .. " leaves the list open")
	end
end

function tests.the_dropdowns_leave_the_gamepad_cursor_alone_in_mouse_mode()
	local game = wow.new()
	game.cvars.InputDeviceInterfaceStyle = "0"
	game.login()
	game.choose("R4 (upper right back button)", "Friends") -- The stand-in fails if the cursor moves
	assert(game.cursorIn == nil)
end

function tests.in_combat_only_the_mouse_opens_a_dropdown()
	for style, isOpen in pairs({ ["0"] = true, ["1"] = false }) do
		local game = wow.new()
		game.cvars.InputDeviceInterfaceStyle = style
		game.login()
		game.inCombat = true
		game.page:Show()
		game.option("R4 (upper right back button)"):OnClick()
		assert((next(game.listed()) ~= nil) == isOpen, style)
	end
end

function tests.entering_the_page_selects_an_option_that_shows()
	local game = wow.new()
	game.login()
	SettingsPanel:FocusContainer()
	assert(game.cursorOn == nil, "the page was not open")
	game.page:Show()
	SettingsPanel:FocusContainer()
	assert(game.cursorOn == "first option")
end

function tests.the_slash_command_and_the_addon_menu_open_the_options()
	for name, getOpen in pairs({
		["slash command"] = function() return SlashCmdList.STEAMCONTROLLERCOMPANION end,
		["add-on menu"] = function() return SteamControllerCompanion_OpenOptions end,
	}) do
		local game = wow.new()
		game.login()
		local open = getOpen()
		game.inCombat = true
		open("SteamControllerCompanion", "LeftButton")
		assert(game.opened == nil, name)
		game.inCombat = false
		open("SteamControllerCompanion", "LeftButton")
		assert(game.opened == 7, name)
	end
end

function tests.back_button_keys_require_both_control_and_shift()
	local game = StartIn(GAMEPAD)
	assert(game.hasText("Last back button key: none yet"))
	for index, button in ipairs({ "L4", "L5", "R4", "R5" }) do
		local key = "F" .. (index + 4)
		local chord = "CTRL-SHIFT-" .. key
		local binding = assert(game.bindings[chord])
		game.pressKey(key, "CTRL-SHIFT")
		game.page:Show()
		assert(game.hasText("Last back button key: " .. button .. " (" .. chord .. ")"))
		assert(game.bindings[chord] == binding)
	end
	game.pressKey("F5")
	game.pressKey("F6", "SHIFT")
	game.pressKey("F7", "ALT-CTRL")
	game.pressKey("F7", "CTRL-SHIFT-META")
	game.pressKey("F4", "CTRL-SHIFT")
	game.pressKey("F9", "CTRL-SHIFT")
	assert(game.hasText("Last back button key: R5"))
	AssertMode(game, GAMEPAD, 0)
end

function tests.extra_alt_reported_by_wow_does_not_hide_a_back_button()
	local game = StartIn(GAMEPAD)
	game.pressKey("F7", "ALT")
	assert(game.hasText("Last back button key: none yet"))
	game.pressKey("F7", "ALT-CTRL-SHIFT")
	assert(game.hasText("Last back button key: R4 (CTRL-SHIFT-F7)"))
	assert(game.bindings["CTRL-SHIFT-F7"] == "TOGGLEWORLDMAP")
end

function tests.gamepad_status_follows_the_devices_wow_still_sees()
	local game = wow.new()
	game.devices = { 2, 3 }
	game.login()
	game.page:Show()
	assert(game.hasText("WoW detects a gamepad."))
	game.devices = { 3 }
	game.fire("GAME_PAD_DISCONNECTED")
	assert(game.hasText("WoW detects a gamepad."))
	game.devices = {}
	game.fire("GAME_PAD_DISCONNECTED")
	assert(game.hasText("WoW detects no gamepad."))
	game.devices = { 4 }
	game.fire("GAME_PAD_CONNECTED")
	assert(game.hasText("WoW detects a gamepad."))
	game.page:Hide()
	game.devices = {}
	game.page:Show()
	assert(game.hasText("WoW detects no gamepad."))
	AssertMode(game, GAMEPAD, 0)
end

function tests.reconnecting_or_reentering_the_world_restores_bindings_and_mode_recovery()
	for _, event in ipairs({ "GAME_PAD_CONNECTED", "PLAYER_ENTERING_WORLD" }) do
		local game = StartIn(GAMEPAD)
		game.choose("R4 (upper right back button)", "Bags")
		game.fire("GAME_PAD_DISCONNECTED")
		game.cvars.InputDeviceInterfaceStyle = MOUSE
		game.bindings = {}
		game.devices = { 7 }
		game.fire(event)
		assert(game.hasText("WoW detects a gamepad."), event)
		assert(game.bindings["CTRL-SHIFT-F7"] == "OPENALLBAGS", event)
		assert(not game.bindings.BUTTON1, event)
		game.pressKey("F7", "CTRL-SHIFT")
		assert(game.hasText("Last back button key: R4"), event)
		AssertMode(game, MOUSE, 0, event)
		Hear(game, "OnGamePadButtonDown", "PAD1")
		AssertMode(game, GAMEPAD, 1, event)
	end
end

function tests.disconnecting_during_a_menu_hold_does_not_block_gamepad_recovery()
	local game = StartIn(MOUSE)
	local click = game.SteamControllerCompanionModeButton.OnClick
	click(nil, "gamepad", true)
	assert(game.isVisible("Release Menu"))
	game.devices = { 1 }
	game.fire("GAME_PAD_DISCONNECTED")
	assert(game.isVisible("Release Menu"), "another gamepad is still connected")
	game.devices = {}
	game.fire("GAME_PAD_DISCONNECTED")
	assert(not game.isVisible("Release Menu"))
	click(nil, "gamepad", false)
	AssertMode(game, MOUSE, 0)
	game.devices = { 2 }
	game.fire("GAME_PAD_CONNECTED")
	Hear(game, "OnGamePadButtonDown", "PAD1")
	AssertMode(game, GAMEPAD, 1)
end

function tests.reconnecting_in_combat_keeps_the_pending_menu_change()
	local game = StartIn(GAMEPAD)
	game.inCombat = true
	HoldMenu(game, "mouse")
	game.fire("GAME_PAD_DISCONNECTED")
	game.devices = { 5 }
	game.fire("GAME_PAD_CONNECTED")
	assert(game.hasText("WoW detects a gamepad."))
	EndCombat(game)
	AssertMode(game, GAMEPAD, 0)
	game.pressKey("SPACE")
	AssertMode(game, MOUSE, 1)
end

return tests
