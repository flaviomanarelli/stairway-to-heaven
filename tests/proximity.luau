local Config = require("../src/shared/Data/Config")
local Proximity = require("../src/shared/Logic/Proximity")

local radius = Config.Explosives.pickupRadius
local maxPath = Config.Explosives.maxPathPerRead

local function at(x: number, z: number)
	return { x = x, z = z }
end

return {
	["recolhe no meio do caminho a 48 studs por segundo"] = function()
		local step = Config.Speed.max / Config.ServerReadsPerSecond
		local from, to = at(0, 0), at(step, 0)
		assert(Proximity.pathStart(from, to, maxPath) == from)
		assert(Proximity.distanceToPath(at(step / 2, radius - 0.1), from, to) <= radius)
	end,
	["recusa fora do raio, ao lado e alem do fim"] = function()
		assert(Proximity.distanceToPath(at(5, radius + 0.1), at(0, 0), at(10, 0)) > radius)
		assert(Proximity.distanceToPath(at(10 + radius + 0.1, 0), at(0, 0), at(10, 0)) > radius)
	end,
	["funciona parado"] = function()
		assert(Proximity.distanceToPath(at(3, 4), at(0, 0), at(0, 0)) == 5)
	end,
	["salto grande nao recolhe o que ficou no caminho"] = function()
		local current = at(80, 0)
		local start = Proximity.pathStart(at(0, 0), current, maxPath)
		assert(Proximity.distanceToPath(at(40, 0), start, current) > radius)
	end,
	["primeira leitura usa a posicao atual"] = function()
		local current = at(1, 2)
		assert(Proximity.pathStart(nil, current, maxPath) == current)
	end,
}
