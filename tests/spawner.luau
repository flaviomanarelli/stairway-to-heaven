local Config = require("../src/shared/Data/Config")
local Proximity = require("../src/shared/Logic/Proximity")
local Spawner = require("../src/shared/Logic/Spawner")

local rules = Config.Explosives
-- Mesmas medidas de ExplosiveArea no mapa
local area = { minX = -45, maxX = 45, minZ = -45.5, maxZ = 29.5 }

local function distance(a: any, b: any): number
	return Proximity.distanceToPath(a, b, b)
end

local function random(): number
	return math.random()
end

return {
	["quantidade certa, dentro da area e espacados"] = function()
		for seed = 1, 20 do
			math.randomseed(seed)
			local points = Spawner.fill(rules, area, random)
			assert(#points == rules.visible)
			for index, point in points do
				assert(point.x >= area.minX and point.x <= area.maxX)
				assert(point.z >= area.minZ and point.z <= area.maxZ)
				for other = index + 1, #points do
					assert(distance(point, points[other]) >= rules.spacing, `apertado: {seed}`)
				end
			end
		end
	end,
	["nunca passa do maximo visivel"] = function()
		math.randomseed(1)
		local many = table.clone(rules) :: any
		many.visible = 500
		assert(rules.maxVisible == 150 and #Spawner.fill(many, area, random) == 150)
	end,
	["reaparece longe do ponto recolhido e do jogador"] = function()
		for seed = 1, 20 do
			math.randomseed(seed)
			local points = Spawner.fill(rules, area, random)
			local taken = table.remove(points, 1) :: any
			local avoid = { { point = taken, radius = rules.respawnAwayFromPlayer } }
			local point = Spawner.pick(rules, area, points, avoid, random)
			assert(distance(point, taken) >= rules.respawnAwayFromPlayer)
		end
	end,
	["sem espaco, ainda devolve um ponto dentro da area"] = function()
		math.randomseed(1)
		local tiny = { minX = 0, maxX = 1, minZ = 0, maxZ = 1 }
		local point = Spawner.pick(rules, tiny, { { x = 0, z = 0 } }, {}, random)
		assert(point.x >= 0 and point.x <= 1 and point.z >= 0 and point.z <= 1)
	end,
}
