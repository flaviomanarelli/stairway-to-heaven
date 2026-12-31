--!strict
-- Aparencia provisoria de cada raridade, com pecas simples. Os modelos 3D entram aqui depois.
-- As tres se distinguem por forma, tamanho e efeito, nao so pela cor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local FruitShapes = {}

export type Piece = { part: Part, size: Vector3, offset: CFrame }
export type Shape = { pieces: { Piece }, effects: { Beam | ParticleEmitter } }

local looks = Config.FruitLooks
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"

local function piece(name: string, color: string, size: Vector3, offset: CFrame): Piece
	local part = Instance.new("Part")
	part.Name = name
	part.Color = Color3.fromHex(color)
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	return { part = part, size = size, offset = offset }
end

-- Bola que pode ser achatada: a peca Ball do Roblox so aceita esfera perfeita
local function oval(name: string, color: string, size: Vector3, offset: CFrame): Piece
	local item = piece(name, color, size, offset)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = item.part
	return item
end

-- Bola vermelha com cabinho
local function apple(): Shape
	local look = looks.low
	local size = look.size
	local stem = piece(
		"Stem",
		look.stem,
		Vector3.new(0.4, 0.14, 0.14) * size,
		CFrame.new(0, 1.15 * size, 0) * CFrame.Angles(0, 0, math.rad(75))
	)
	stem.part.Shape = Enum.PartType.Cylinder
	local body = piece("Apple", look.body, Vector3.one * size, CFrame.new(0, 0.55 * size, 0))
	body.part.Shape = Enum.PartType.Ball
	return { pieces = { body, stem }, effects = {} }
end

-- Arco amarelo de tres pecas, com as pontas para cima e um brilho leve
local function banana(): Shape
	local look = looks.medium
	local size = look.size
	local width = 0.34 * size
	local long = 0.72 * size
	local pieces = {}
	for index = -1, 1 do
		local bend = index * math.rad(38)
		local offset = CFrame.new(index * 0.37 * size, (0.25 + math.abs(index) * 0.15) * size, 0)
			* CFrame.Angles(0, 0, bend)
		table.insert(pieces, oval("Banana", look.body, Vector3.new(long, width, width), offset))
	end
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Texture = SPARK
	sparkle.Color = ColorSequence.new(Color3.fromHex(look.sparkle))
	sparkle.Rate = look.sparklesPerSecond
	sparkle.Lifetime = NumberRange.new(0.6, 1)
	sparkle.Speed = NumberRange.new(1.5, 3)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.Size = NumberSequence.new(0.9, 0)
	sparkle.LightEmission = 0.8
	sparkle.Parent = pieces[2].part
	return { pieces = pieces, effects = { sparkle } }
end

-- Oval verde listrada, deitada, com um facho de luz visivel de longe
local function watermelon(): Shape
	local look = looks.high
	local size = look.size
	local center = CFrame.new(0, 0.42 * size, 0)
	local body = Vector3.new(1.15, 0.8, 0.8) * size
	local pieces = { oval("Watermelon", look.body, body, center) }
	-- Cada disco fino atravessa a fruta e aparece dos dois lados como uma listra
	for index = 0, 3 do
		local stripe = Vector3.new(body.X * 1.01, body.Y * 1.04, 0.3 * size)
		local offset = center * CFrame.Angles(index * math.pi / 4, 0, 0)
		table.insert(pieces, oval("Stripe", look.stripe, stripe, offset))
	end
	local part = pieces[1].part
	local low, high = Instance.new("Attachment"), Instance.new("Attachment")
	high.Position = Vector3.yAxis * look.beamHeight
	low.Parent, high.Parent = part, part
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = low, high
	beam.Color = ColorSequence.new(Color3.fromHex(look.beam))
	beam.Width0, beam.Width1 = look.beamWidth, look.beamWidth
	beam.Transparency = NumberSequence.new(0.25, 1)
	beam.LightEmission = 0.3
	beam.LightInfluence = 0
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Parent = part
	return { pieces = pieces, effects = { beam } }
end

local builders = { apple, banana, watermelon }

function FruitShapes.build(kind: number): Shape
	return builders[kind]()
end

return FruitShapes
