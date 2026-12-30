--!strict
-- Converte pecas do mapa, alinhadas aos eixos, nas caixas que as regras puras entendem.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Climb = require(ReplicatedStorage.Shared.Logic.Climb)

local Boxes = {}

function Boxes.ofPart(part: BasePart): Climb.Box
	local center, half = part.Position, part.Size / 2
	return {
		minX = center.X - half.X,
		maxX = center.X + half.X,
		minZ = center.Z - half.Z,
		maxZ = center.Z + half.Z,
		topY = center.Y + half.Y,
	}
end

function Boxes.ofParts(parts: { BasePart }): { Climb.Box }
	local boxes = {}
	for _, part in parts do
		table.insert(boxes, Boxes.ofPart(part))
	end
	return boxes
end

return Boxes
