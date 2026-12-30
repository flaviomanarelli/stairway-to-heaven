local Config = require("../src/shared/Data/Config")
local Progression = require("../src/shared/Logic/Progression")

local stages = Config.Ceiling.stages

local function near(actual: number, expected: number)
	assert(math.abs(actual - expected) < 0.05, `esperava {expected}, veio {actual}`)
end

local function same(actual: { number }, expected: { number })
	local a, b = table.concat(actual, ","), table.concat(expected, ",")
	assert(a == b, `esperava [{b}], veio [{a}]`)
end

return {
	["velocidade nos pontos combinados"] = function()
		near(Progression.speed(Config.Speed, 0), 16)
		near(Progression.speed(Config.Speed, 25), 20)
		near(Progression.speed(Config.Speed, 100), 24.6)
		near(Progression.speed(Config.Speed, 5500), 46.9)
	end,
	["velocidade sempre cresce e nunca passa do limite"] = function()
		local previous = 0
		for collected = 0, 5500 do
			local speed = Progression.speed(Config.Speed, collected)
			assert(speed > previous, `parou de crescer em {collected}`)
			assert(speed <= 48)
			previous = speed
		end
		assert(Progression.speed(Config.Speed, 1e9) <= 48)
	end,
	["mochila cresce com a forca"] = function()
		assert(Progression.backpack(Config.Backpack, 0) == 25)
		assert(Progression.backpack(Config.Backpack, 50) == 39)
		assert(Progression.backpack(Config.Backpack, 100) == 45)
	end,
	["estagio muda exatamente na porcentagem"] = function()
		for percent, expected in { [0] = 0, [19] = 0, [20] = 20, [49] = 20, [50] = 50 } do
			assert(Progression.stage(stages, percent) == expected, `errou em {percent}%`)
		end
		for percent, expected in { [74] = 50, [75] = 75, [99] = 75, [100] = 100 } do
			assert(Progression.stage(stages, percent) == expected, `errou em {percent}%`)
		end
	end,
	["porcentagem inteira sai exata e nao passa de 100"] = function()
		for deposited = 0, 100 do
			assert(Progression.percent(deposited, 100) == deposited)
		end
		assert(Progression.percent(150, 100) == 100)
	end,
	["explosao cresce com a carga, entre o minimo e o maximo"] = function()
		local rules = Config.Blast
		local previous = Progression.blastScale(rules, 0)
		assert(previous == rules.minScale)
		for _, amount in { 1, 25, 39, 133, 250 } do
			local scale = Progression.blastScale(rules, amount)
			assert(scale > previous)
			previous = scale
		end
		near(previous, rules.maxScale)
		near(Progression.blastScale(rules, 9999), rules.maxScale)
	end,
	["estagios cruzados saem em ordem, sem repetir"] = function()
		same(Progression.crossedStages(stages, 0, 25), { 20 })
		same(Progression.crossedStages(stages, 25, 64), { 50 })
		same(Progression.crossedStages(stages, 64, 100), { 75, 100 })
		same(Progression.crossedStages(stages, 20, 49), {})
	end,
}
