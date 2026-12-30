local Climb = require("../src/shared/Logic/Climb")
local Config = require("../src/shared/Data/Config")

local maxHeight = Config.Climb.maxHeight

-- Mesmas medidas da escada do mapa
local steps = {}
for index = 1, 50 do
	local x = -70 + 2.6 * (index - 1)
	local top = 40 + 1.5 * index
	table.insert(steps, { minX = x, maxX = x + 2.6, minZ = 46, maxZ = 60, topY = top })
end

local function standingOn(index: number, extraHeight: number?): number
	local box = steps[index]
	local y = box.topY + 3 + (extraHeight or 0)
	return Climb.stepAt(steps, box.minX + 1.3, y, 53, maxHeight)
end

return {
	["acha o degrau sob o personagem"] = function()
		for index = 1, 50 do
			assert(standingOn(index) == index)
		end
	end,
	["vale durante um pulo pequeno, nao la do alto"] = function()
		assert(standingOn(10, 4) == 10)
		assert(standingOn(10, 30) == 0)
	end,
	["embaixo, ao lado ou fora da escada nao conta"] = function()
		assert(Climb.stepAt(steps, 0, 43, 53, maxHeight) == 0, "embaixo da escada")
		assert(Climb.stepAt(steps, 0, 85, 40, maxHeight) == 0, "do outro lado do corrimao")
		assert(Climb.stepAt(steps, -73, 43, 53, maxHeight) == 0, "no chao, antes do degrau 1")
	end,
	["conta degraus novos e ignora os repetidos"] = function()
		assert(Climb.newSteps(0, 2, 50, 3) == 2)
		assert(Climb.newSteps(2, 5, 50, 3) == 3)
		assert(Climb.newSteps(5, 5, 50, 3) == 0)
		assert(Climb.newSteps(5, 4, 50, 3) == 0)
		assert(Climb.newSteps(0, 50, 50, 3) == 0)
	end,
}
