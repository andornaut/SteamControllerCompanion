-- The options, opened with /scc or from WoW's add-on menu. Loads last: Controller.lua sets the defaults it shows.
local _, ns = ...
local category

local function AddOptions()
	ns.AddHeading("Buttons")
	ns.AddText("Choose what the back buttons and holding View do. Hold Menu to switch between the gamepad and the "
		.. "mouse and keyboard.")
	for _, button in ipairs(ns.CONTROLLER_BUTTONS) do
		ns.AddDropdown(button.name, button.isHold and ns.HOLD_ACTIONS or ns.BUTTON_ACTIONS, SteamControllerCompanionDB,
			button.id, button.default, ns.ApplyController, button.isHold and "Not available in combat."
			or "Travel uses your mount. Without one, it uses Travel Form or Ghost Wolf.")
	end

	ns.AddHeading("Setup")
	ns.AddText("The buttons only work with the \"World of Warcraft Forever - Steam Controller Companion\" layout in "
		.. "Steam. To set it up:\n\n"
		.. "1. Copy the file in this add-on's SteamLayout folder into Steam's controller_base/templates folder\n"
		.. "2. Restart Steam\n"
		.. "3. Add Battle.net to Steam as a non-Steam game\n"
		.. "4. Choose the layout for that game, then use it to start WoW\n\n"
		.. "Full instructions:\ngithub.com/andornaut/SteamControllerCompanion")

	ns.AddResetButton("Resets every option on this page for all your characters.")

	category = Settings.RegisterCanvasLayoutCategory(ns.page, "Steam Controller Companion")
	Settings.RegisterAddOnCategory(category)
end

function ns.OpenOptions()
	if InCombatLockdown() then
		ns.Say("the options cannot open in combat. Try again when it ends.")
		return
	end
	Settings.OpenToCategory(category:GetID())
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
	AddOptions()
	SLASH_STEAMCONTROLLERCOMPANION1 = "/scc"
	SlashCmdList.STEAMCONTROLLERCOMPANION = ns.OpenOptions
	SteamControllerCompanion_OpenOptions = ns.OpenOptions -- Named in the .toc for the add-on menu
end)
