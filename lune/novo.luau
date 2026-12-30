-- Da nome a um jogo criado a partir deste modelo. Uso: lune run novo nome-do-jogo
local fs = require("@lune/fs")
local process = require("@lune/process")

local name = process.args[1]
if name == nil or string.match(name, "^[a-z0-9][a-z0-9%-]*$") == nil then
	print("Uso: lune run novo nome-do-jogo (minusculas, numeros e hifen)")
	process.exit(1)
end

local function replaceIn(path: string, pattern: string, value: string)
	local content, count = string.gsub(fs.readFile(path), pattern, value, 1)
	assert(count == 1, `nao encontrei o nome do projeto em {path}`)
	fs.writeFile(path, content)
end

replaceIn("default.project.json", '"name": "[^"]*"', `"name": "{name}"`)
replaceIn("wally.toml", 'name = "([^/"]*)/[^"]*"', `name = "%1/{name}"`)
print(`Projeto renomeado para {name}`)
