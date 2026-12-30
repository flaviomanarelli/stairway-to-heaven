--!strict
-- Pontos ao longo de um caminho com varios trechos, para desenhar a trilha ate a escada.
local Route = {}

export type Point = { x: number, z: number }
export type Place = { x: number, z: number, directionX: number, directionZ: number }

-- Lugar a `distance` do inicio, com a direcao do trecho. Devolve nil depois do fim.
function Route.at(points: { Point }, distance: number): Place?
	local left = distance
	for index = 2, #points do
		local from, to = points[index - 1], points[index]
		local x, z = to.x - from.x, to.z - from.z
		local length = math.sqrt(x * x + z * z)
		if length > 0 and left <= length then
			x, z = x / length, z / length
			return { x = from.x + x * left, z = from.z + z * left, directionX = x, directionZ = z }
		end
		left -= length
	end
	return nil
end

return Route
