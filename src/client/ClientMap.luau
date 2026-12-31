--!strict
-- Pecas do andar que o cliente usa so para mostrar coisas. A validacao completa e do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Boxes = require(ReplicatedStorage.Shared.Boxes)
local Climb = require(ReplicatedStorage.Shared.Logic.Climb)
local Config = require(ReplicatedStorage.Shared.Data.Config)

local ClientMap = {}

export type ClientMap = {
	steps: { BasePart },
	stepBoxes: { Climb.Box },
	detonator: BasePart,
	slide: BasePart,
	ceiling: Instance,
	groundY: number,
	-- Caminho ate a escada: um ponto fora do corrimao e a frente do primeiro degrau
	stairCorner: Vector3,
	stairStart: Vector3,
}

function ClientMap.load(): ClientMap
	local floor = Workspace:WaitForChild("Tower"):WaitForChild("Floor01")
	local folder = floor:WaitForChild("Steps")
	local steps: { BasePart } = {}
	for index = 1, Config.Floors[1].stepCount do
		table.insert(steps, folder:WaitForChild(string.format("Step%02d", index)) :: BasePart)
	end
	local area = floor:WaitForChild("ExplosiveArea") :: BasePart
	local groundY = area.Position.Y - area.Size.Y / 2

	local first, second = steps[1], steps[2]
	local flat = Vector3.new(1, 0, 1)
	local along = ((second.Position - first.Position) * flat).Unit
	local across = along:Cross(Vector3.yAxis)
	if across:Dot(area.Position - first.Position) < 0 then
		across = -across
	end
	local front = first.Position * flat + Vector3.yAxis * groundY
	local start = front - along * Config.Guide.startDistance
	return {
		steps = steps,
		stepBoxes = Boxes.ofParts(steps),
		detonator = floor:WaitForChild("Detonator") :: BasePart,
		slide = floor:WaitForChild("Slide"):WaitForChild("Ramp") :: BasePart,
		ceiling = floor:WaitForChild("Ceiling"),
		groundY = groundY,
		stairStart = start,
		stairCorner = start + across * Config.Guide.cornerDistance,
	}
end

return ClientMap
