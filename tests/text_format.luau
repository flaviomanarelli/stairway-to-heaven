local TextFormat = require("../src/shared/Logic/TextFormat")

return {
	["preenche os trechos"] = function()
		local text = TextFormat.fill("Mochila: {atual}/{maximo}", { atual = 0, maximo = 25 })
		assert(text == "Mochila: 0/25", text)
	end,
	["mantem trecho sem valor e texto com porcentagem"] = function()
		assert(TextFormat.fill("Teto: {x}% {y}", { x = 20 }) == "Teto: 20% {y}")
	end,
}
