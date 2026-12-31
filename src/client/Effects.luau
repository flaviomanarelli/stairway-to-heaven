--!strict
-- Explosao colorida, foguetes da carga e pedacos do teto. So aparencia.
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local Effects = {}

local rules = Config.Blast
local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local folder = Instance.new("Folder")
folder.Name = "Effects"
folder.Parent = Workspace

local colors: { Color3 } = {}
for _, hex in rules.colors do
	table.insert(colors, Color3.fromHex(hex))
end

local function ghost(size: Vector3, position: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.Position = position
	return part
end

-- Foguetes coloridos sobem do detonador ate o teto
function Effects.launch(from: Vector3, to: Vector3, seconds: number, count: number)
	for index = 1, count do
		local color = colors[(index - 1) % #colors + 1]
		local rocket = ghost(Vector3.one * 1.6, from, color)
		rocket.Shape = Enum.PartType.Ball
		local low, high = Instance.new("Attachment"), Instance.new("Attachment")
		low.Position, high.Position = Vector3.yAxis * -0.7, Vector3.yAxis * 0.7
		low.Parent, high.Parent = rocket, rocket
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = low, high
		trail.Color = ColorSequence.new(color)
		trail.Transparency = NumberSequence.new(0, 1)
		trail.LightEmission = 1
		trail.Lifetime = 0.35
		trail.Parent = rocket
		rocket.Parent = folder

		local angle = index / count * 2 * math.pi
		local spread = Vector3.new(math.cos(angle), 0, math.sin(angle)) * rules.launchSpread
		local startedAt = os.clock()
		local connection: RBXScriptConnection
		connection = RunService.RenderStepped:Connect(function()
			local progress = (os.clock() - startedAt) / seconds
			if progress >= 1 then
				connection:Disconnect()
				rocket:Destroy()
				return
			end
			rocket.Position = from:Lerp(to, progress) + spread * math.sin(progress * math.pi)
		end)
	end
end

local function emit(holder: Part, texture: string, color: Color3, scale: number, amount: number)
	local isSmoke = texture == SMOKE
	local emitter = Instance.new("ParticleEmitter")
	emitter.Enabled = false
	emitter.Texture = texture
	emitter.Color = ColorSequence.new(color)
	emitter.LightEmission = if isSmoke then 0.2 else 0.9
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Drag = 3
	emitter.RotSpeed = NumberRange.new(-120, 120)
	emitter.Rotation = NumberRange.new(0, 360)
	if isSmoke then
		emitter.Speed = NumberRange.new(15 * scale, 35 * scale)
		emitter.Lifetime = NumberRange.new(0.7, 1.3)
		emitter.Size = NumberSequence.new(5 * scale, 14 * scale)
		emitter.Transparency = NumberSequence.new(0.35, 1)
	else
		emitter.Speed = NumberRange.new(45 * scale, 110 * scale)
		emitter.Lifetime = NumberRange.new(0.7, 1.5)
		emitter.Size = NumberSequence.new(4 * scale, 0)
		emitter.Acceleration = Vector3.yAxis * -35
	end
	emitter.Parent = holder
	emitter:Emit(math.ceil(amount * scale))
end

function Effects.blast(position: Vector3, scale: number)
	local flash = ghost(Vector3.one, position, Color3.new(1, 0.95, 0.7))
	flash.Shape = Enum.PartType.Ball
	flash.Parent = folder
	local info = TweenInfo.new(rules.flashSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local size = Vector3.one * rules.flashSize * scale
	TweenService:Create(flash, info, { Size = size, Transparency = 1 }):Play()

	local holder = ghost(Vector3.one, position, Color3.new())
	holder.Transparency = 1
	holder.Parent = folder
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 200, 120)
	light.Range = 60
	light.Brightness = rules.lightBrightness * scale
	light.Parent = holder
	TweenService:Create(light, TweenInfo.new(0.9), { Brightness = 0 }):Play()
	local burstInfo =
		TweenInfo.new(rules.burstSeconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for index, color in colors do
		local angle = index / #colors * 2 * math.pi
		local direction = Vector3.new(math.cos(angle), -0.35, math.sin(angle))
		local ball = ghost(Vector3.one, position, color)
		ball.Shape = Enum.PartType.Ball
		ball.Parent = folder
		TweenService:Create(ball, burstInfo, {
			Size = Vector3.one * rules.burstSize * scale,
			Position = position + direction * rules.burstSpread * scale,
			Transparency = 1,
		}):Play()
		Debris:AddItem(ball, 2)
		emit(holder, SPARK, color, scale, rules.sparksPerColor)
		emit(holder, SMOKE, color, scale, rules.puffsPerColor)
	end
	Debris:AddItem(flash, 2)
	Debris:AddItem(holder, 2)
end

-- Pedacos cinzas do teto, com alguns confetes no meio
function Effects.chunks(position: Vector3, count: number, spread: number)
	for index = 1, count do
		local isConfetti = index % 3 == 0
		local color = if isConfetti
			then colors[index % #colors + 1]
			else Color3.fromRGB(150, 150, 150)
		local size = if isConfetti then 1.2 else 1.5 + math.random() * 2.5
		local offset = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * spread
		local chunk = ghost(Vector3.new(size, size * 0.6, size), position + offset, color)
		chunk.Material = if isConfetti then Enum.Material.Neon else Enum.Material.SmoothPlastic
		chunk.Anchored = false
		chunk.Parent = folder
		chunk.AssemblyLinearVelocity = offset.Unit * math.random() * 18 - Vector3.yAxis * 10
		chunk.AssemblyAngularVelocity = Vector3.one * (math.random() * 12 - 6)
		Debris:AddItem(chunk, 2)
	end
end

-- Explosao grande no meio e outras menores em volta, uma apos a outra
function Effects.finalBlast(position: Vector3)
	local final = Config.FinalBlast
	Effects.blast(position, final.scale)
	Effects.chunks(position, final.chunkCount, final.chunkSpread)
	for index = 1, final.waveCount do
		task.delay(index * final.waveSeconds, function()
			local angle = index / final.waveCount * 2 * math.pi
			local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * final.waveRadius
			Effects.blast(position + offset, final.waveScale)
		end)
	end
end

-- Rastro colorido no personagem lancado
function Effects.trail(root: BasePart, seconds: number)
	local low, high = Instance.new("Attachment"), Instance.new("Attachment")
	low.Position, high.Position = Vector3.yAxis * -2, Vector3.yAxis * 2
	low.Parent, high.Parent = root, root
	local keys = {}
	for index, color in colors do
		table.insert(keys, ColorSequenceKeypoint.new((index - 1) / (#colors - 1), color))
	end
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = low, high
	trail.Color = ColorSequence.new(keys)
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.LightEmission = 0.6
	trail.FaceCamera = true
	trail.Lifetime = 0.8
	trail.Parent = root
	for _, item in { low, high, trail } :: { Instance } do
		Debris:AddItem(item, seconds)
	end
end

return Effects
