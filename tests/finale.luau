local Config = require("../src/shared/Data/Config")
local Finale = require("../src/shared/Logic/Finale")

local function near(actual: number, expected: number)
	assert(math.abs(actual - expected) < 1e-6, `esperava {expected}, veio {actual}`)
end

return {
	["a contagem espera cada estagio cruzado, menos o de 100%"] = function()
		local base = Config.Blast.launchSeconds + Config.Blast.beforeStageSeconds
		local step = Config.Ceiling.stageSeconds
		near(Finale.sequenceSeconds(Config, { 100 }), base)
		near(Finale.sequenceSeconds(Config, { 75, 100 }), base + step)
		near(Finale.sequenceSeconds(Config, { 20, 50, 75, 100 }), base + 3 * step)
	end,
	["fases em ordem: contagem, explosao, voo e fim"] = function()
		local timing = Finale.timing(Config, { 75, 100 })
		near(timing.blastAt, Finale.sequenceSeconds(Config, { 75, 100 }) + 3)
		assert(Finale.phase(timing, 0) == "countdown")
		assert(Finale.phase(timing, timing.blastAt - 0.01) == "countdown")
		assert(Finale.phase(timing, timing.blastAt) == "blast")
		assert(Finale.phase(timing, timing.launchAt) == "flight")
		assert(Finale.phase(timing, timing.landAt) == "done")
		assert(Finale.phase(timing, 9999) == "done")
	end,
	["o voo sai e chega nas alturas certas e passa por cima"] = function()
		near(Finale.flightHeight(118, 178, 70, 0), 118)
		near(Finale.flightHeight(118, 178, 70, 1), 178)
		near(Finale.flightHeight(118, 178, 70, 0.5), 218)
	end,
	["a explosao final e maior que qualquer parcial"] = function()
		local final, partial = Config.FinalBlast, Config.Blast
		assert(final.scale > partial.maxScale)
		assert(final.shakeDegrees > partial.shakeDegrees * partial.maxScale)
		assert(final.shakeSeconds > partial.shakeSeconds)
		assert(final.chunkCount > partial.chunkCount * partial.maxScale)
	end,
}
