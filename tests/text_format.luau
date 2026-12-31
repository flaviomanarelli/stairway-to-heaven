local Texts = require("../src/shared/Data/Texts")
local TextFormat = require("../src/shared/Logic/TextFormat")

return {
	["preenche os trechos"] = function()
		local text = TextFormat.fill("Frutas: {atual}/{maximo}", { atual = 0, maximo = 15 })
		assert(text == "Frutas: 0/15", text)
	end,
	["abrevia numeros grandes, sempre para baixo"] = function()
		local units = Texts.Units
		for value, expected in
			{
				[0] = "0",
				[150] = "150",
				[1000] = "1.000",
				[8850] = "8.850",
				[9999] = "9.999",
				[10000] = "10 mil",
				[12250] = "12,2 mil",
				[17999] = "17,9 mil",
				[25000] = "25 mil",
				[999999] = "999,9 mil",
				[1250000] = "1,2 mi",
			}
		do
			local text = TextFormat.short(value, units)
			assert(text == expected, `esperava {expected}, veio {text}`)
		end
	end,
	["mantem trecho sem valor e texto com porcentagem"] = function()
		assert(TextFormat.fill("Teto: {x}% {y}", { x = 20 }) == "Teto: 20% {y}")
	end,
}
