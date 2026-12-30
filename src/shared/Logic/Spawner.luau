--!strict
-- Sorteia posicoes de explosivos em uma area. `random` devolve um numero de 0 a 1.
local Proximity = require("./Proximity")

local Spawner = {}

export type Point = Proximity.Point
export type Area = { minX: number, maxX: number, minZ: number, maxZ: number }
export type Rules = {
	read visible: number,
	read maxVisible: number,
	read spacing: number,
	read placementAttempts: number,
}
export type Avoid = { point: Point, radius: number }

-- Devolve o primeiro ponto com espaco livre; se nenhum servir, o menos apertado dos sorteados.
function Spawner.pick(
	rules: Rules,
	area: Area,
	taken: { Point },
	avoid: { Avoid },
	random: () -> number
): Point
	local best: Point = { x = area.minX, z = area.minZ }
	local bestRoom = -math.huge
	for _ = 1, rules.placementAttempts do
		local candidate = {
			x = area.minX + (area.maxX - area.minX) * random(),
			z = area.minZ + (area.maxZ - area.minZ) * random(),
		}
		local room = math.huge
		for _, point in taken do
			local distance = Proximity.distanceToPath(candidate, point, point)
			room = math.min(room, distance - rules.spacing)
		end
		for _, item in avoid do
			local distance = Proximity.distanceToPath(candidate, item.point, item.point)
			room = math.min(room, distance - item.radius)
		end
		if room >= 0 then
			return candidate
		end
		if room > bestRoom then
			best, bestRoom = candidate, room
		end
	end
	return best
end

function Spawner.fill(rules: Rules, area: Area, random: () -> number): { Point }
	local points: { Point } = {}
	for _ = 1, math.min(rules.visible, rules.maxVisible) do
		table.insert(points, Spawner.pick(rules, area, points, {}, random))
	end
	return points
end

return Spawner
