-- Uso: lune run test
local fs = require("@lune/fs")
local process = require("@lune/process")

local failures = 0
for _, file in fs.readDir("tests") do
	local name = string.match(file, "^(.+)%.luau$")
	if name then
		for case, run in require("../tests/" .. name) :: { [string]: () -> () } do
			local ok, err = pcall(run)
			print(if ok then "ok  " else "ERRO", `{name}: {case}`, if ok then "" else err)
			failures += if ok then 0 else 1
		end
	end
end
process.exit(if failures == 0 then 0 else 1)
