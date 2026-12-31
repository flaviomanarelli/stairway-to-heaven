--!strict
-- Contas de energia e dano do teto. Os numeros chegam por parametro, vindos de Data.
local Progression = {}

export type BlastRules = { read minScale: number, read maxScale: number }

function Progression.energy(load: number, strength: number): number
	return load * strength
end

-- Multiplica antes de dividir para as porcentagens inteiras sairem exatas.
function Progression.percent(energy: number, goal: number): number
	return math.clamp(energy * 100 / goal, 0, 100)
end

-- Porcentagem para mostrar: sem casas decimais, e nunca 0 depois do primeiro disparo.
function Progression.shownPercent(percent: number): number
	return if percent > 0 then math.max(1, math.floor(percent)) else 0
end

-- Estagio do teto; 0 e o teto inteiro. `stages` vem em ordem crescente.
-- Qualquer dano ja mostra o primeiro estagio, para o primeiro disparo sempre ter resultado.
function Progression.stage(stages: { number }, percent: number): number
	local reached = if percent > 0 then stages[1] else 0
	for _, stage in stages do
		if percent >= stage then
			reached = stage
		end
	end
	return reached
end

-- Estagios que um disparo cruzou, na ordem em que o teto deve mostra-los.
function Progression.crossedStages(stages: { number }, before: number, after: number): { number }
	local from = Progression.stage(stages, before)
	local to = Progression.stage(stages, after)
	local crossed = {}
	for _, stage in stages do
		if stage > from and stage <= to then
			table.insert(crossed, stage)
		end
	end
	return crossed
end

-- Tamanho do disparo parcial, pela porcentagem da meta que ele cumpriu.
-- A raiz faz diferenca ja nos disparos pequenos.
function Progression.blastScale(rules: BlastRules, gainedPercent: number): number
	local ratio = math.sqrt(math.clamp(gainedPercent / 100, 0, 1))
	return rules.minScale + (rules.maxScale - rules.minScale) * ratio
end

return Progression
