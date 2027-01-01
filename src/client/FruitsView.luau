--!strict
-- Desenha as frutas deste jogador e responde na hora a coleta. A resposta e so visual:
-- quem decide e o servidor, e sem confirmacao a fruta volta ao chao.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local FruitShapes = require(script.Parent.FruitShapes)
local Fruits = require(ReplicatedStorage.Shared.Logic.Fruits)

local FruitsView = {}

export type Callbacks = {
	wouldTake: (kind: number) -> boolean,
	onTaken: (kind: number) -> (),
}
type Item = {
	kind: number,
	position: Vector3,
	shape: FruitShapes.Shape,
	mode: "ground" | "hop" | "hidden",
	modeTime: number,
	confirmed: boolean,
	phase: number,
}

local rules = Config.Fruits
local feedback = Config.PickupFeedback

local folder = Instance.new("Folder")
folder.Name = "MyFruits"
folder.Parent = Workspace

local items: { [number]: Item } = {}
local unconfirmed = Fruits.empty(rules.kinds)

local function draw(item: Item, height: number, turn: number, scale: number)
	local base = CFrame.new(item.position + Vector3.yAxis * height) * CFrame.Angles(0, turn, 0)
	for _, each in item.shape.pieces do
		local offset = each.offset
		each.part.CFrame = base * CFrame.new(offset.Position * scale) * offset.Rotation
		each.part.Size = each.size * scale
	end
end

local function remove(id: number, item: Item)
	for _, each in item.shape.pieces do
		each.part:Destroy()
	end
	items[id] = nil
end

-- Tira todas as frutas, para o recomeco
function FruitsView.clear()
	for id, item in items do
		remove(id, item)
	end
	unconfirmed = Fruits.empty(rules.kinds)
end

local function setVisible(item: Item, visible: boolean)
	for _, each in item.shape.pieces do
		each.part.Transparency = if visible then 0 else 1
	end
	for _, effect in item.shape.effects do
		effect.Enabled = visible
	end
end

function FruitsView.add(id: number, position: Vector3, kind: number)
	local shape = FruitShapes.build(kind)
	for _, each in shape.pieces do
		each.part.Parent = folder
	end
	items[id] = {
		kind = kind,
		position = position,
		shape = shape,
		mode = "ground",
		modeTime = 0,
		confirmed = false,
		phase = id * 0.7,
	}
end

-- Coletas de cada raridade ja mostradas na tela que o servidor ainda nao confirmou
function FruitsView.unconfirmedCounts(): Fruits.Counts
	return unconfirmed
end

function FruitsView.confirm(id: number, callbacks: Callbacks)
	local item = items[id]
	if item == nil or item.confirmed then
		return
	end
	item.confirmed = true
	if item.mode == "ground" then
		item.mode = "hop"
		item.modeTime = 0
		callbacks.onTaken(item.kind)
		return
	end
	unconfirmed[item.kind] -= 1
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

function FruitsView.update(deltaTime: number, playerPosition: Vector3?, callbacks: Callbacks)
	for id, item in items do
		item.modeTime += deltaTime
		if item.mode == "ground" then
			local clock = os.clock()
			local bob = math.sin(clock * feedback.bobsPerSecond * 2 * math.pi + item.phase)
			local turn = clock * feedback.turnsPerSecond * 2 * math.pi + item.phase
			draw(item, feedback.bobHeight * (1 + bob), turn, 1)
			FruitShapes.attract(item.shape, item.position, clock)
			if playerPosition and isTouching(item, playerPosition) then
				-- Fruta que nao entra e ignorada em silencio
				if callbacks.wouldTake(item.kind) then
					item.mode = "hop"
					item.modeTime = 0
					unconfirmed[item.kind] += 1
					callbacks.onTaken(item.kind)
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
			unconfirmed[item.kind] -= 1
			setVisible(item, true)
		end
	end
end

return FruitsView
