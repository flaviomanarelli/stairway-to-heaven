local Route = require("../src/shared/Logic/Route")

local points = { { x = 0, z = 0 }, { x = 10, z = 0 }, { x = 10, z = 5 } }

return {
	["segue os trechos na ordem e aponta para a frente"] = function()
		local first = Route.at(points, 4)
		assert(first and first.x == 4 and first.z == 0 and first.directionX == 1)
		local second = Route.at(points, 12)
		assert(second and second.x == 10 and second.z == 2 and second.directionZ == 1)
	end,
	["acaba no destino"] = function()
		assert(Route.at(points, 15))
		assert(Route.at(points, 15.1) == nil)
	end,
	["trecho sem tamanho nao quebra"] = function()
		assert(Route.at({ { x = 1, z = 1 }, { x = 1, z = 1 } }, 0) == nil)
	end,
}
