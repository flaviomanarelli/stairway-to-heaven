--!strict
-- Desenha os explosivos deste jogador e responde na hora a coleta. A resposta e so visual:
-- quem decide e o servidor, e sem confirmacao o explosivo volta ao chao.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local ExplosivesView = {}

export type Callbacks = {
	hasRoom: () -> boolean,
	onTaken: () -> (),
	onFull: () -> (),
}
type Piece = { part: Part, size: Vector3, offset: CFrame }
type Item = {
	position: Vector3,
	pieces: { Piece },
	mode: "ground" | "hop" | "hidden",
	modeTime: number,
	confirmed: boolean,
	phase: number,
}

local rules = Config.Explosives
local feedback = Config.PickupFeedback
local colors = Config.ExplosiveColors
local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)

local folder = Instance.new("Folder")
folder.Name = "MyExplosives"
folder.Parent = Workspace

local items: { [number]: Item } = {}
local unconfirmed = 0

local function piece(shape: Enum.PartType, color: string, size: Vector3, offset: CFrame): Piece
	local part = Instance.new("Part")
	part.Shape = shape
	part.Color = Color3.fromHex(color)
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = folder
	return { part = part, size = size, offset = offset }
end

-- Tres formas simples: foguete, bombinha e bomba de tinta. A base fica em y = 0.
local function build(id: number): { Piece }
	local kind = id % 3
	if kind == 0 then
		local body = CFrame.new(0, 1.7, 0) * UPRIGHT
		return {
			piece(Enum.PartType.Cylinder, colors.rocketBody, Vector3.new(2.6, 1.4, 1.4), body),
			piece(Enum.PartType.Ball, colors.rocketTip, Vector3.one * 1.7, CFrame.new(0, 3.2, 0)),
		}
	elseif kind == 1 then
		local body = CFrame.new(0, 1.2, 0) * UPRIGHT
		local fuse = CFrame.new(0, 2.6, 0) * UPRIGHT
		return {
			piece(Enum.PartType.Cylinder, colors.crackerBody, Vector3.new(1.8, 2, 2), body),
			piece(Enum.PartType.Cylinder, colors.crackerFuse, Vector3.new(1.2, 0.6, 0.6), fuse),
		}
	end
	return {
		piece(Enum.PartType.Ball, colors.paintBody, Vector3.one * 2.5, CFrame.new(0, 1.5, 0)),
		piece(Enum.PartType.Block, colors.paintCap, Vector3.one * 0.9, CFrame.new(0, 2.9, 0)),
	}
end

local function draw(item: Item, height: number, turn: number, scale: number)
	local base = CFrame.new(item.position + Vector3.yAxis * height) * CFrame.Angles(0, turn, 0)
	for _, each in item.pieces do
		local offset = each.offset
		each.part.CFrame = base * CFrame.new(offset.Position * scale) * offset.Rotation
		each.part.Size = each.size * scale
	end
end

local function remove(id: number, item: Item)
	for _, each in item.pieces do
		each.part:Destroy()
	end
	items[id] = nil
end

local function setVisible(item: Item, visible: boolean)
	for _, each in item.pieces do
		each.part.Transparency = if visible then 0 else 1
	end
end

function ExplosivesView.add(id: number, position: Vector3)
	items[id] = {
		position = position,
		pieces = build(id),
		mode = "ground",
		modeTime = 0,
		confirmed = false,
		phase = id * 0.7,
	}
end

-- Coletas ja mostradas na tela que o servidor ainda nao confirmou
function ExplosivesView.unconfirmedCount(): number
	return unconfirmed
end

function ExplosivesView.confirm(id: number, callbacks: Callbacks)
	local item = items[id]
	if item == nil or item.confirmed then
		return
	end
	item.confirmed = true
	if item.mode == "ground" then
		item.mode = "hop"
		item.modeTime = 0
		callbacks.onTaken()
		return
	end
	unconfirmed -= 1
	if item.mode == "hidden" then
		remove(id, item)
	end
end

local function isTouching(item: Item, playerPosition: Vector3): boolean
	local offset = playerPosition - item.position
	if offset.Y < 0 or offset.Y > rules.pickupHeight then
		return false
	end
	return Vector3.new(offset.X, 0, offset.Z).Magnitude <= rules.clientPickupRadius
end

function ExplosivesView.update(deltaTime: number, playerPosition: Vector3?, callbacks: Callbacks)
	for id, item in items do
		item.modeTime += deltaTime
		if item.mode == "ground" then
			local clock = os.clock()
			local bob = math.sin(clock * feedback.bobsPerSecond * 2 * math.pi + item.phase)
			local turn = clock * feedback.turnsPerSecond * 2 * math.pi + item.phase
			draw(item, feedback.bobHeight * (1 + bob), turn, 1)
			if playerPosition and isTouching(item, playerPosition) then
				if callbacks.hasRoom() then
					item.mode = "hop"
					item.modeTime = 0
					unconfirmed += 1
					callbacks.onTaken()
				else
					callbacks.onFull()
				end
			end
		elseif item.mode == "hop" then
			local progress = math.min(item.modeTime / feedback.hopSeconds, 1)
			if progress < 1 then
				-- Sobe rapido, desacelera e encolhe so na segunda metade
				local height = feedback.hopHeight * (1 - (1 - progress) ^ 2)
				local scale = 1 - math.max(0, progress * 2 - 1) ^ 2 * 0.95
				draw(item, height, item.phase + progress * math.pi, scale)
			elseif item.confirmed then
				remove(id, item)
			else
				item.mode = "hidden"
				setVisible(item, false)
			end
		elseif item.modeTime >= feedback.confirmSeconds then
			item.mode = "ground"
			unconfirmed -= 1
			setVisible(item, true)
		end
	end
end

return ExplosivesView
