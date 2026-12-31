--!strict
-- Tempos da explosao final. O servidor conta por aqui; o cliente so encena.
local Finale = {}

export type Rules = {
	read Blast: { read launchSeconds: number, read beforeStageSeconds: number },
	read Ceiling: { read stageSeconds: number, read countdownSeconds: number },
	read FinalBlast: { read launchDelaySeconds: number, read flightSeconds: number },
}
export type Phase = "countdown" | "blast" | "flight" | "done"
-- Segundos desde o deposito que completou a meta
export type Timing = { blastAt: number, launchAt: number, landAt: number }

-- A ultima carga explode e o teto passa pelos estagios antes da contagem.
-- O de 100% nao entra: ele e a propria explosao final.
function Finale.sequenceSeconds(rules: Rules, crossedStages: { number }): number
	local seconds = rules.Blast.launchSeconds + rules.Blast.beforeStageSeconds
	for _, stage in crossedStages do
		if stage < 100 then
			seconds += rules.Ceiling.stageSeconds
		end
	end
	return seconds
end

function Finale.timing(rules: Rules, crossedStages: { number }): Timing
	local sequence = Finale.sequenceSeconds(rules, crossedStages)
	local blastAt = sequence + rules.Ceiling.countdownSeconds
	local launchAt = blastAt + rules.FinalBlast.launchDelaySeconds
	return {
		blastAt = blastAt,
		launchAt = launchAt,
		landAt = launchAt + rules.FinalBlast.flightSeconds,
	}
end

function Finale.phase(timing: Timing, elapsed: number): Phase
	if elapsed < timing.blastAt then
		return "countdown"
	elseif elapsed < timing.launchAt then
		return "blast"
	elseif elapsed < timing.landAt then
		return "flight"
	end
	return "done"
end

-- Altura do voo: sai de `from`, chega a `to` e passa `arc` acima do meio do caminho
function Finale.flightHeight(from: number, to: number, arc: number, progress: number): number
	return from + (to - from) * progress + 4 * arc * progress * (1 - progress)
end

return Finale
