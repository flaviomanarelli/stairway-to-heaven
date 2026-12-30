--!strict
-- Distancia, no plano do chao, entre um ponto e o trajeto do jogador entre duas leituras.
-- Olhar so a posicao atual perderia coletas em alta velocidade.
local Proximity = {}

export type Point = { x: number, z: number }

function Proximity.distanceToPath(point: Point, from: Point, to: Point): number
	local pathX, pathZ = to.x - from.x, to.z - from.z
	local lengthSquared = pathX * pathX + pathZ * pathZ
	local along = 0
	if lengthSquared > 0 then
		local projection = (point.x - from.x) * pathX + (point.z - from.z) * pathZ
		along = math.clamp(projection / lengthSquared, 0, 1)
	end
	local offX = point.x - (from.x + pathX * along)
	local offZ = point.z - (from.z + pathZ * along)
	return math.sqrt(offX * offX + offZ * offZ)
end

-- Inicio do trajeto a conferir. Um salto grande demais (reinicio, lancamento ou trapaca) nao
-- pode recolher tudo o que ficou no meio do caminho.
function Proximity.pathStart(previous: Point?, current: Point, maxPath: number): Point
	if previous == nil or Proximity.distanceToPath(previous, current, current) > maxPath then
		return current
	end
	return previous
end

return Proximity
