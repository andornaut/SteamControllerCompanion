local wow = dofile("tests/wow.lua")
local path = "SteamControllerCompanion/SteamLayout/controller_neptune_steam_controller_companion.vdf"

-- The bundled VDF uses quoted strings and blocks. Keep repeated names in file order.
local function ReadLayout()
	local file = assert(io.open(path))
	local text = file:read("*a")
	file:close()
	local pos = 1
	local function ReadBlock()
		local block = {}
		while true do
			local name, start = text:match('^%s*"([^"]+)"%s*()', pos)
			if not name then
				return block
			end
			local value
			if text:sub(start, start) == "{" then
				pos = start + 1
				value = ReadBlock()
				pos = assert(text:match("^%s*}()", pos), "missing } for " .. name)
			else
				value, pos = text:match('^"([^"]*)"()', start)
				assert(value, "missing value for " .. name)
			end
			block[name] = block[name] or {}
			table.insert(block[name], value)
		end
	end
	local root = ReadBlock()
	assert(text:match("^%s*$", pos), "unexpected VDF content at byte " .. pos)
	return root.controller_mappings[1]
end

local function One(block, name)
	local values = block[name]
	assert(values and #values == 1, "expected one " .. name)
	return values[1]
end

local function SwitchInputs(layout)
	local groups, modes = {}, {}
	for _, group in ipairs(layout.group) do
		local id = One(group, "id")
		assert(not groups[id], "duplicate group " .. id)
		groups[id] = group
	end
	for index, preset in ipairs(layout.preset) do
		local action = One(One(layout, "actions"), One(preset, "name"))
		local mode = One(action, "title")
		local sources = One(preset, "group_source_bindings")
		for id in pairs(sources) do
			if One(sources, id) == "switch active" then
				assert(not modes[mode], "duplicate active switches for " .. mode)
				local group = assert(groups[id], "missing switch group " .. id)
				assert(One(group, "mode") == "switches", mode)
				modes[mode] = { inputs = One(group, "inputs"), index = index }
			end
		end
	end
	return modes
end

local function CheckLayout()
	local modes = SwitchInputs(ReadLayout())
	local game = wow.new()
	-- Distinct actions identify each back button independently of the defaults.
	local actions = {
		l4 = "TOGGLEQUESTLOG", l5 = "OPENALLBAGS", r4 = "TOGGLEAUTORUN", r5 = "TOGGLEWORLDMAP", view = "EDITBARS",
	}
	SteamControllerCompanionDB = actions
	game.login()

	local function Check(mode, input, press, action, destination)
		local label = mode .. " " .. input .. " " .. press
		local button = One(modes[mode].inputs, input)
		local activator = One(One(button, "activators"), press)
		local bindings = One(activator, "bindings").binding
		assert(bindings and #bindings == (destination and 4 or 3), label .. " unexpected binding count")
		assert(bindings[1] == "key_press LEFT_CONTROL", label .. " expected Ctrl")
		assert(bindings[2] == "key_press LEFT_SHIFT", label .. " expected Shift")
		local fn = assert(bindings[3]:match("^key_press (F%d+)$"), label .. " expected a function key")
		if destination then
			local change = "controller_action CHANGE_PRESET " .. modes[destination].index .. " 1 1"
			assert(bindings[4] == change, label .. " expected " .. change)
		end
		local key = "CTRL-SHIFT-" .. fn
		assert(game.bindings[key] == action,
			label .. " sends " .. key .. ", expected " .. action .. ", got " .. tostring(game.bindings[key]))
	end

	Check("Gamepad", "button_back_left_upper", "Full_Press", actions.l4)
	Check("Gamepad", "button_back_left", "Full_Press", actions.l5)
	Check("Gamepad", "button_back_right_upper", "Full_Press", actions.r4)
	Check("Gamepad", "button_back_right", "Full_Press", actions.r5)
	Check("Gamepad", "button_menu", "Long_Press", "CLICK GamepadActionBarEditFrameEnterEditMode")
	Check("Gamepad", "button_escape", "Long_Press", "CLICK SteamControllerCompanionModeButton:mouse", "Desktop")
	Check("Desktop", "button_escape", "Long_Press", "CLICK SteamControllerCompanionModeButton:gamepad", "Gamepad")
end

return { bundled_layout_matches_controller_bindings = CheckLayout }
