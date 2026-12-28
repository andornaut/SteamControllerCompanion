-- Runs every test, from the repository root: lua5.1 tests/run.lua
local write, count, failures = io.write, 0, 0
for _, file in ipairs({ "controller_test", "layout_test" }) do
	local names, tests = {}, dofile("tests/" .. file .. ".lua")
	for name in pairs(tests) do
		table.insert(names, name)
	end
	table.sort(names)
	for _, name in ipairs(names) do
		local ok, message = xpcall(tests[name], debug.traceback)
		count = count + 1
		if not ok then
			failures = failures + 1
			write(("FAIL %s.%s\n%s\n"):format(file, name, message))
		end
	end
end
write(("%d tests, %d failed\n"):format(count, failures))
os.exit(failures == 0 and 0 or 1)
