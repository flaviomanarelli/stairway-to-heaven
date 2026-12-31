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
	["estagio muda exatamente na porcentagem"] = function()
		for percent, expected in { [0] = 0, [0.1] = 20, [19] = 20, [20] = 20, [49] = 20, [50] = 50 } do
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
	["porcentagem mostrada nunca e 0 depois do primeiro disparo"] = function()
		assert(Progression.shownPercent(0) == 0 and Progression.shownPercent(0.6) == 1)
		assert(Progression.shownPercent(28.3) == 28 and Progression.shownPercent(99.9) == 99)
		assert(Progression.shownPercent(100) == 100)
	end,
	["disparo cresce com a parte da meta, entre o minimo e o maximo"] = function()
		local rules = Config.Blast
		local previous = Progression.blastScale(rules, 0)
		assert(previous == rules.minScale)
		for _, amount in { 1, 12, 28, 60, 100 } do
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
		same(Progression.crossedStages(stages, 0, 3), { 20 })
		same(Progression.crossedStages(stages, 3, 25), {})
		same(Progression.crossedStages(stages, 3, 55), { 50 })
	end,
}
