std = "lua51"
max_line_length = 120

files["SteamControllerCompanion"] = {
	globals = { "SLASH_STEAMCONTROLLERCOMPANION1", "SlashCmdList", "SteamControllerCompanionDB",
		"SteamControllerCompanion_OpenOptions" },
	read_globals = {
		"C_GamePad", "CreateKeyChordStringUsingMetaKeyState",
		"C_CVar", "C_InputInterfaceStyle", "C_MountJournal", "C_Spell", "C_SpellBook", "ClearOverrideBindings",
		"CreateAnchor", "CreateFrame", "Dismount", "Enum", "GameTooltip", "GetTime", "InCombatLockdown", "IsMounted",
		"SetOverrideBinding", "SetOverrideBindingClick", "SetOverrideBindingSpell", "Settings", "SettingsPanel",
		"SmartNavigation", "SmartNavigation_MarkFrameIgnored", "SmartNavigation_SetCustomCursorAnchorPointForFrame",
		"UIParent", "hooksecurefunc",
	},
}
files["tests"] = {
	globals = { "SteamControllerCompanionDB", "SteamControllerCompanion_OpenOptions" },
	read_globals = { "SettingsPanel", "SlashCmdList" },
}
