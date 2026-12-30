-- Portao de qualidade. Uso: lune run check
local fs = require("@lune/fs")
local net = require("@lune/net")
local process = require("@lune/process")

local TYPES_URL =
	"https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/main/scripts/globalTypes.d.luau"

if not fs.isFile("globalTypes.d.luau") then
	local response = net.request(TYPES_URL)
	assert(response.ok, "nao consegui baixar os tipos do Roblox")
	fs.writeFile("globalTypes.d.luau", response.body)
end
if not fs.isDir("build") then
	fs.writeDir("build")
end

local steps = {
	{ "stylua", "--check", "src", "tests", "lune" },
	{ "selene", "src" },
	{ "rojo", "sourcemap", "default.project.json", "-o", "sourcemap.json" },
	{
		"luau-lsp",
		"analyze",
		"--definitions=@roblox=globalTypes.d.luau",
		"--sourcemap=sourcemap.json",
		"--base-luaurc=.luaurc",
		"src",
	},
	{ "lune", "run", "test" },
	{ "rojo", "build", "-o", "build/jogo.rbxl" },
}

for _, step in steps do
	local program = table.remove(step, 1) :: string
	print(`\n> {program} {table.concat(step, " ")}`)
	local result = process.exec(program, step, { stdio = "forward" })
	if not result.ok then
		print(`\nREPROVADO em: {program}`)
		process.exit(1)
	end
end
print("\nAPROVADO")
