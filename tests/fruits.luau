local Config = require("../src/shared/Data/Config")
local Fruits = require("../src/shared/Logic/Fruits")

local kinds = Config.Fruits.kinds

local function random(): number
	return math.random()
end

local function tally(list: { number }): { number }
	local counts = Fruits.empty(kinds)
	for _, kind in list do
		counts[kind] += 1
	end
	return counts
end

return {
	["o andar comeca com 42, 15 e 3, em ordem sorteada"] = function()
		math.randomseed(1)
		local first, second = Fruits.initial(kinds, random), Fruits.initial(kinds, random)
		assert(#first == Config.Fruits.visible)
		assert(table.concat(tally(first), ",") == "42,15,3")
		assert(table.concat(tally(second), ",") == "42,15,3")
		assert(table.concat(first) ~= table.concat(second), "a ordem nao mudou")
	end,
	["o sorteio fica perto de 70, 25 e 5 por cento"] = function()
		math.randomseed(1)
		local rolls = {}
		for _ = 1, 100000 do
			table.insert(rolls, Fruits.roll(kinds, random))
		end
		for index, expected in { 70, 25, 5 } do
			local percent = tally(rolls)[index] / 1000
			assert(math.abs(percent - expected) < 0.5, `raridade {index}: {percent}%`)
		end
	end,
	["o sorteio funciona nos extremos"] = function()
		local function at(value: number): number
			return Fruits.roll(kinds, function()
				return value
			end)
		end
		assert(at(0) == 1 and at(0.69) == 1 and at(0.71) == 2 and at(0.96) == 3 and at(1) == 3)
	end,
	["carga soma os valores, e cada fruta ocupa um espaco"] = function()
		assert(Fruits.load(kinds, { 9, 5, 1 }) == 34 and Fruits.count({ 9, 5, 1 }) == 15)
		assert(Fruits.load(kinds, { 1, 1, 1 }) == 14)
		assert(Fruits.load(kinds, Fruits.empty(kinds)) == 0)
	end,
}
