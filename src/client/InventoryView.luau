--!strict
-- Painel da mochila. Separa duas ideias: o poder dela (carga, o numero maior) e quantas frutas
-- cabem. Embaixo ficam as 3 frutas e a energia prevista.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local FruitShapes = require(script.Parent.FruitShapes)
local Fruits = require(ReplicatedStorage.Shared.Logic.Fruits)
local Progression = require(ReplicatedStorage.Shared.Logic.Progression)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TextFormat = require(ReplicatedStorage.Shared.Logic.TextFormat)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local InventoryView = {}

type Cell = { frame: Frame, label: TextLabel, scale: UIScale }

local feedback = Config.PickupFeedback
local kinds = Config.Fruits.kinds
local slots = Config.Inventory.slots
local BACKGROUND = Color3.fromRGB(24, 26, 38)
local CELL = Color3.fromRGB(58, 63, 88)
local GLOW = Color3.fromRGB(40, 190, 90)
local POWER = Color3.fromRGB(92, 62, 8)
local SPACE = Color3.fromRGB(0, 120, 220)
local FULL = Color3.fromRGB(215, 85, 0)
local WHITE = Color3.new(1, 1, 1)
local LOAD = Color3.fromRGB(255, 216, 77)
local GAIN = Color3.fromRGB(124, 255, 138)
local FONT = Font.fromEnum(Enum.Font.BuilderSansBold)

local panel: Frame
local power: Frame
local loadTitle: TextLabel
local loadLabel: TextLabel
local loadScale: UIScale
local gainLabel: TextLabel
local space: Frame
local slotsTitle: TextLabel
local slotsLabel: TextLabel
local slotsTrack: Frame
local slotsFill: Frame
local fruitRow: Frame
local cells: { Cell } = {}
local strengthLabel: TextLabel
local energyLabel: TextLabel

local shownCounts: Fruits.Counts = Fruits.empty(kinds)
local targetLoad = 0
-- A carga conta de um valor ao outro
local countFrom = 0
local countStartedAt = 0
local gain = 0
local gainEndsAt = 0
-- Ganho de forca da subida atual
local lastStrength: number? = nil
local strengthGain = 0
local strengthGainEndsAt = 0

local function corner(parent: GuiObject, radius: number)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
end

local function box(name: string, color: Color3, transparency: number, parent: Instance): Frame
	local item = Instance.new("Frame")
	item.Name = name
	item.BackgroundColor3 = color
	item.BackgroundTransparency = transparency
	item.BorderSizePixel = 0
	item.Parent = parent
	corner(item, 8)
	return item
end

local function text(name: string, parent: Instance): TextLabel
	local item = Instance.new("TextLabel")
	item.Name = name
	item.BackgroundTransparency = 1
	item.FontFace = FONT
	item.TextColor3 = WHITE
	item.RichText = true
	item.Text = ""
	item.ZIndex = 2
	item.Parent = parent
	return item
end

local function addScale(parent: Instance): UIScale
	local item = Instance.new("UIScale")
	item.Parent = parent
	return item
end

-- A mesma forma que esta no chao, vista de frente
local function addIcon(kind: number, parent: Frame)
	local view = Instance.new("ViewportFrame")
	view.Name = "Icon"
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(0.52, 1)
	view.Ambient = Color3.fromRGB(190, 190, 190)
	view.LightColor = WHITE
	view.LightDirection = Vector3.new(-1, -1, -1)
	view.Parent = parent
	local model = Instance.new("Model")
	local shape = FruitShapes.build(kind)
	for _, effect in shape.effects do
		effect:Destroy()
	end
	for _, each in shape.pieces do
		each.part.CFrame = each.offset
		each.part.Parent = model
	end
	model.Parent = view
	local center, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 30
	local distance = math.max(size.X, size.Y) / 2 / math.tan(math.rad(15)) * 1.15 + size.Z / 2
	local eye = center.Position + Vector3.new(0, 0.25, 1).Unit * distance
	camera.CFrame = CFrame.lookAt(eye, center.Position)
	camera.Parent = view
	view.CurrentCamera = camera
end

function InventoryView.start(parent: Instance, order: number)
	panel = box("Inventory", BACKGROUND, 0.25, parent)
	panel.LayoutOrder = order
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.PaddingLeft = UDim.new(0, 5)
	padding.PaddingRight = UDim.new(0, 5)
	padding.Parent = panel

	power = box("Power", POWER, 0.1, panel)
	loadTitle = text("Title", power)
	loadTitle.Text = Texts.Hud.loadTitle
	loadLabel = text("Load", power)
	loadLabel.TextColor3 = LOAD
	loadScale = addScale(loadLabel)
	gainLabel = text("Gain", power)
	gainLabel.TextColor3 = GAIN
	gainLabel.TextXAlignment = Enum.TextXAlignment.Right

	space = box("Space", CELL, 0.2, panel)
	slotsTitle = text("Title", space)
	slotsTitle.Text = Texts.Hud.slotsTitle
	slotsLabel = text("Slots", space)
	slotsTrack = box("Track", BACKGROUND, 0.2, space)
	slotsFill = box("Fill", SPACE, 0, slotsTrack)

	fruitRow = box("Fruits", BACKGROUND, 1, panel)
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.Padding = UDim.new(0, 4)
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = fruitRow
	for kind in kinds do
		-- O espaco fica fixo na linha; so a celula de dentro cresce, a partir do centro
		local place = box(`Fruit{kind}`, CELL, 1, fruitRow)
		place.LayoutOrder = kind
		place.Size = UDim2.new(1 / #kinds, -3, 1, 0)
		local frame = box("Cell", CELL, 0.2, place)
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		frame.Size = UDim2.fromScale(1, 1)
		addIcon(kind, frame)
		local label = text("Count", frame)
		label.Position = UDim2.fromScale(0.5, 0)
		label.Size = UDim2.fromScale(0.5, 1)
		cells[kind] = { frame = frame, label = label, scale = addScale(frame) }
	end

	strengthLabel = text("Strength", panel)
	energyLabel = text("Energy", panel)
end

-- Em faixa, tudo lado a lado; senao, poder e espacos em cima, e as frutas embaixo
function InventoryView.setCompact(compact: boolean)
	if compact then
		panel.Size = UDim2.new(1, 0, 0, 46)
		power.Position, power.Size = UDim2.fromScale(0, 0), UDim2.fromScale(0.21, 1)
		space.Position, space.Size = UDim2.fromScale(0.22, 0), UDim2.fromScale(0.15, 1)
		fruitRow.Position, fruitRow.Size = UDim2.fromScale(0.38, 0), UDim2.fromScale(0.34, 1)
		strengthLabel.Position = UDim2.fromScale(0.73, 0)
		strengthLabel.Size = UDim2.fromScale(0.27, 0.45)
		energyLabel.Position = UDim2.fromScale(0.73, 0.45)
		energyLabel.Size = UDim2.fromScale(0.27, 0.55)
	else
		panel.Size = UDim2.new(1, 0, 0, 128)
		power.Position, power.Size = UDim2.fromScale(0, 0), UDim2.new(0.46, 0, 0, 62)
		space.Position, space.Size = UDim2.new(0.46, 4, 0, 0), UDim2.new(0.54, -4, 0, 62)
		fruitRow.Position, fruitRow.Size = UDim2.fromOffset(0, 66), UDim2.new(1, 0, 0, 32)
		strengthLabel.Position = UDim2.fromOffset(0, 100)
		strengthLabel.Size = UDim2.new(0.5, 0, 0, 20)
		energyLabel.Position = UDim2.new(0.5, 0, 0, 100)
		energyLabel.Size = UDim2.new(0.5, 0, 0, 20)
	end
	local titleHeight = if compact then 11 else 17
	local titleSize = if compact then 11 else 14
	loadTitle.TextSize, slotsTitle.TextSize = titleSize, titleSize
	gainLabel.TextSize = if compact then 13 else 18
	gainLabel.Size = UDim2.new(1, -5, 0, titleHeight + 2)
	-- No compacto o titulo vai para a esquerda e deixa o ganho caber ao lado
	loadTitle.Size = UDim2.new(1, -6, 0, titleHeight)
	loadTitle.Position = UDim2.fromOffset(6, 1)
	loadTitle.TextXAlignment = Enum.TextXAlignment.Left
	slotsTitle.Size = UDim2.new(1, 0, 0, titleHeight)
	slotsTitle.Position = UDim2.fromOffset(0, 1)
	-- Cresce a partir do centro
	loadLabel.AnchorPoint = Vector2.new(0.5, 0.5)
	loadLabel.Position = UDim2.new(0.5, 0, 0.5, titleHeight / 2)
	loadLabel.Size = UDim2.new(1, 0, 1, -titleHeight)
	loadLabel.TextSize = if compact then 27 else 42
	slotsLabel.Position = UDim2.fromOffset(0, titleHeight)
	slotsLabel.Size = UDim2.new(1, 0, 1, -titleHeight - (if compact then 7 else 14))
	slotsLabel.TextSize = if compact then 16 else 20
	slotsTrack.AnchorPoint = Vector2.new(0.5, 1)
	slotsTrack.Position = UDim2.new(0.5, 0, 1, if compact then -3 else -5)
	slotsTrack.Size = UDim2.new(1, -12, 0, if compact then 4 else 8)
	strengthLabel.TextSize = if compact then 13 else 16
	energyLabel.TextSize = if compact then 15 else 18
	for _, cell in cells do
		cell.label.TextSize = if compact then 17 else 20
	end
end

local function tween(target: Instance, seconds: number, goal: { [string]: any })
	TweenService:Create(target, TweenInfo.new(seconds, Enum.EasingStyle.Quad), goal):Play()
end

-- Compara com o que estava na tela: o que entrou aparece, e o que saiu em uma troca some quieto
local function react(fruits: Fruits.Counts, load: number)
	local isSwap = load > targetLoad and Fruits.count(fruits) == Fruits.count(shownCounts)
	for kind, amount in fruits do
		local cell = cells[kind]
		if amount > shownCounts[kind] then
			cell.scale.Scale = if isSwap then feedback.swapPulseScale else feedback.hudPulseScale
			tween(cell.scale, feedback.hudPulseSeconds, { Scale = 1 })
			if isSwap then
				cell.frame.BackgroundColor3 = GLOW
				tween(cell.frame, feedback.swapGlowSeconds, { BackgroundColor3 = CELL })
			end
		elseif amount < shownCounts[kind] and isSwap then
			cell.label.TextTransparency = 0.6
			tween(cell.label, feedback.swapFadeSeconds, { TextTransparency = 0 })
		end
	end
	shownCounts = table.clone(fruits)
	if load == targetLoad then
		return
	end
	local now = os.clock()
	if load > targetLoad then
		gain = (if now < gainEndsAt then gain else 0) + load - targetLoad
		gainEndsAt = now + feedback.gainSeconds
		loadScale.Scale = feedback.loadPulseScale
		tween(loadScale, feedback.loadCountSeconds, { Scale = 1 })
		local progress = math.min((now - countStartedAt) / feedback.loadCountSeconds, 1)
		countFrom += (targetLoad - countFrom) * progress
	else
		-- Disparo ou queda: zera na hora
		gainEndsAt = 0
		countFrom = load
	end
	targetLoad = load
	countStartedAt = now
end

local function strengthText(strength: number): string
	local now = os.clock()
	local last = lastStrength or strength
	if strength > last then
		if now >= strengthGainEndsAt then
			strengthGain = 0
		end
		strengthGain += strength - last
		strengthGainEndsAt = now + Config.StepFeedback.highlightSeconds
	end
	lastStrength = strength
	local shown = TextFormat.short(strength, Texts.Units)
	local line = TextFormat.fill(Texts.Hud.strength, { valor = shown })
	if now < strengthGainEndsAt then
		local added = TextFormat.fill(Texts.Hud.strengthGain, { valor = strengthGain })
		line ..= ` <font color="#{GAIN:ToHex()}">{added}</font>`
	end
	return line
end

-- `fruits` pode incluir coletas ainda nao confirmadas, para a resposta ser imediata
function InventoryView.show(state: Remotes.RunState, fruits: Fruits.Counts)
	local load = Fruits.load(kinds, fruits)
	react(fruits, load)
	for kind, amount in fruits do
		cells[kind].label.Text = tostring(amount)
	end

	local now = os.clock()
	local progress = math.min((now - countStartedAt) / feedback.loadCountSeconds, 1)
	local counted = math.round(countFrom + (targetLoad - countFrom) * progress)
	loadLabel.Text = TextFormat.short(counted, Texts.Units)
	gainLabel.Text = if now < gainEndsAt
		then TextFormat.fill(Texts.Hud.loadGain, { valor = gain })
		else ""

	local count = Fruits.count(fruits)
	slotsLabel.Text = TextFormat.fill(Texts.Hud.slots, { atual = count, maximo = slots })
	slotsFill.Size = UDim2.fromScale(count / slots, 1)
	slotsFill.BackgroundColor3 = if count >= slots then FULL else SPACE

	strengthLabel.Text = strengthText(state.strength)
	local energy = TextFormat.short(Progression.energy(load, state.strength), Texts.Units)
	energyLabel.Text = TextFormat.fill(Texts.Hud.energy, { valor = energy })
end

return InventoryView
