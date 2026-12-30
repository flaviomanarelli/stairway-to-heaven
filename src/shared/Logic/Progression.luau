--!strict
-- Contas de velocidade, mochila e dano do teto. Os numeros chegam por parametro, vindos de Data.
local Progression = {}

export type SpeedRules = {
	read base: number,
	read quickGain: number,
	read quickScale: number,
	read longGain: number,
	read longScale: number,
	read max: number,
}
export type BackpackRules = { read base: number, read perRootOfStrength: number }

export type BlastRules = { read minScale: number, read maxScale: number, read fullAmount: number }

-- Ganho rapido nos primeiros explosivos, somado a um ganho longo ate o ultimo andar.
function Progression.speed(rules: SpeedRules, collected: number): number
	local quick = rules.quickGain * (1 - math.exp(-collected / rules.quickScale))
	local long = rules.longGain * (1 - math.exp(-collected / rules.longScale))
	return math.min(rules.base + quick + long, rules.max)
end

function Progression.backpack(rules: BackpackRules, strength: number): number
	return math.floor(rules.base + rules.perRootOfStrength * math.sqrt(strength))
end

-- Multiplica antes de dividir para as porcentagens inteiras sairem exatas.
function Progression.percent(deposited: number, goal: number): number
	return math.clamp(deposited * 100 / goal, 0, 100)
end

-- Estagio mais alto ja atingido; 0 e o teto inteiro. `stages` vem em ordem crescente.
function Progression.stage(stages: { number }, percent: number): number
	local reached = 0
	for _, stage in stages do
		if percent >= stage then
			reached = stage
		end
	end
	return reached
end

-- Estagios que um deposito cruzou, na ordem em que o teto deve mostra-los.
function Progression.crossedStages(stages: { number }, before: number, after: number): { number }
	local crossed = {}
	for _, stage in stages do
		if before < stage and after >= stage then
			table.insert(crossed, stage)
		end
	end
	return crossed
end

-- Tamanho da explosao parcial. A raiz faz diferenca ja nas cargas pequenas do andar 1.
function Progression.blastScale(rules: BlastRules, amount: number): number
	local ratio = math.sqrt(math.clamp(amount / rules.fullAmount, 0, 1))
	return rules.minScale + (rules.maxScale - rules.minScale) * ratio
end

return Progression
