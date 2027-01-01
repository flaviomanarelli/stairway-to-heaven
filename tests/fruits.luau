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
	["com espaco, toda fruta entra"] = function()
		for kind = 1, 3 do
			local counts = { 4, 5, 5 }
			local taken, replaced = Fruits.take(kinds, counts, kind, 15)
			assert(taken and replaced == nil and Fruits.count(counts) == 15)
		end
	end,
	["cheio, troca a pior pela melhor"] = function()
		local counts = { 1, 13, 1 }
		local taken, replaced = Fruits.take(kinds, counts, 3, 15)
		assert(taken and replaced == 1 and table.concat(counts, ",") == "0,13,2")
		taken, replaced = Fruits.take(kinds, counts, 3, 15)
		assert(taken and replaced == 2 and table.concat(counts, ",") == "0,12,3")
	end,
	["cheio, igual ou pior nao entra nem muda nada"] = function()
		for _, case in { { { 0, 14, 1 }, 2 }, { { 0, 14, 1 }, 1 }, { { 0, 0, 15 }, 3 } } do
			local counts = table.clone(case[1] :: any)
			local taken, replaced = Fruits.take(kinds, counts, case[2] :: any, 15)
			assert(not taken and replaced == nil)
			assert(table.concat(counts, ",") == table.concat(case[1] :: any, ","))
		end
	end,
	["recolher nunca atrapalha: a carga so sobe, e pegar comuns antes nao piora o fim"] = function()
		for seed = 1, 200 do
			math.randomseed(seed)
			local all, withoutCommon = { 0, 0, 0 }, { 0, 0, 0 }
			local previous = 0
			for _ = 1, 60 do
				local kind = Fruits.roll(kinds, random)
				Fruits.take(kinds, all, kind, 15)
				if kind > 1 then
					Fruits.take(kinds, withoutCommon, kind, 15)
				end
				local load = Fruits.load(kinds, all)
				assert(load >= previous, "a carga caiu")
				assert(load >= Fruits.load(kinds, withoutCommon), "a comum tirou lugar da melhor")
				previous = load
			end
		end
	end,
}
