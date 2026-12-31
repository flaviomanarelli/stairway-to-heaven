--!strict
-- Interface no topo da tela, longe do direcional e do botao de pulo do celular.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local Fruits = require(ReplicatedStorage.Shared.Logic.Fruits)
local Progression = require(ReplicatedStorage.Shared.Logic.Progression)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TextFormat = require(ReplicatedStorage.Shared.Logic.TextFormat)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local Hud = {}

local feedback = Config.PickupFeedback
local highlightSeconds = Config.StepFeedback.highlightSeconds
local BACKGROUND = Color3.fromRGB(24, 26, 38)
local FILL = Color3.fromRGB(0, 140, 255)
local FILL_FULL = Color3.fromRGB(255, 120, 0)
local CEILING = Color3.fromRGB(255, 190, 0)
local NOTICE = Color3.fromRGB(190, 60, 0)
local GAIN = "7CFF8A"
local FONT = Font.fromEnum(Enum.Font.BuilderSansBold)

local bar: Frame
local fill: Frame
local inventoryLabel: TextLabel
local pulse: UIScale
local loadLabel: TextLabel
local strengthLabel: TextLabel
local ceilingLabel: TextLabel
local notice: TextLabel
local ceilingFill: Frame
local noticeEndsAt = 0
-- Ganho de forca da subida atual
local lastStrength: number? = nil
local strengthGain = 0
local strengthGainEndsAt = 0

local function corner(parent: GuiObject, radius: number)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
	item.Parent = parent
end

local function limitWidth(parent: GuiObject, width: number)
	local item = Instance.new("UISizeConstraint")
	item.MaxSize = Vector2.new(width, math.huge)
	item.Parent = parent
end

local function label(name: string, textSize: number, parent: Instance): TextLabel
	local item = Instance.new("TextLabel")
	item.Name = name
	item.BackgroundTransparency = 1
	item.FontFace = FONT
	item.TextColor3 = Color3.new(1, 1, 1)
	item.TextSize = textSize
	item.Text = ""
	item.Parent = parent
	return item
end

local function statLabel(name: string, order: number, width: number, parent: Instance): TextLabel
	local item = label(name, 18, parent)
	-- Largura fixa, para a linha nao tremer quando os numeros mudam
	item.Size = UDim2.fromScale(width, 1)
	item.RichText = true
	item.LayoutOrder = order
	return item
end

-- Barra do teto, com uma marca em cada estagio
local function addCeilingBar(parent: Instance)
	local track = Instance.new("Frame")
	track.Name = "CeilingBar"
	track.LayoutOrder = 3
	track.Size = UDim2.new(1, 0, 0, 10)
	track.BackgroundColor3 = BACKGROUND
	track.BackgroundTransparency = 0.15
	track.Parent = parent
	limitWidth(track, 350)
	corner(track, 5)
	ceilingFill = Instance.new("Frame")
	ceilingFill.Name = "Fill"
	ceilingFill.Size = UDim2.fromScale(0, 1)
	ceilingFill.BackgroundColor3 = CEILING
	ceilingFill.Parent = track
	corner(ceilingFill, 5)
	for _, stage in Config.Ceiling.stages do
		if stage < 100 then
			local mark = Instance.new("Frame")
			mark.Name = `Mark{stage}`
			mark.AnchorPoint = Vector2.new(0.5, 0)
			mark.Position = UDim2.fromScale(stage / 100, 0)
			mark.Size = UDim2.new(0, 2, 1, 0)
			mark.BackgroundColor3 = Color3.new(1, 1, 1)
			mark.BorderSizePixel = 0
			mark.ZIndex = 2
			mark.Parent = track
		end
	end
end

-- Na barra do topo, ao lado dos botoes do Roblox: longe dos avisos e dos controles de toque
local function addShakeButton(isOn: () -> boolean, setOn: (boolean) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "TopBar"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local button = Instance.new("TextButton")
	button.Name = "ShakeButton"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -8, 0.5, 0)
	button.Size = UDim2.fromOffset(130, 34)
	button.BackgroundColor3 = BACKGROUND
	button.BackgroundTransparency = 0.35
	button.FontFace = FONT
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 14
	button.Parent = gui
	corner(button, 10)
	local function refresh()
		button.Text = if isOn() then Texts.Hud.shakeOn else Texts.Hud.shakeOff
	end
	button.Activated:Connect(function()
		setOn(not isOn())
		refresh()
	end)
	refresh()
end

function Hud.start(isShakeOn: () -> boolean, setShakeOn: (boolean) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets

	local column = Instance.new("Frame")
	column.Name = "Column"
	column.AnchorPoint = Vector2.new(0.5, 0)
	column.Position = UDim2.new(0.5, 0, 0, 8)
	column.Size = UDim2.fromScale(0.92, 0)
	column.AutomaticSize = Enum.AutomaticSize.Y
	column.BackgroundTransparency = 1
	column.Parent = gui
	-- Mais larga que o resto para o aviso caber em uma linha com o celular deitado
	limitWidth(column, 500)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 6)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = column

	bar = Instance.new("Frame")
	bar.Name = "Inventory"
	bar.LayoutOrder = 1
	bar.Size = UDim2.new(0.8, 0, 0, 40)
	bar.BackgroundColor3 = BACKGROUND
	bar.BackgroundTransparency = 0.15
	bar.Parent = column
	limitWidth(bar, 280)
	corner(bar, 12)
	fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)
	fill.BackgroundColor3 = FILL
	fill.BorderSizePixel = 0
	fill.Parent = bar
	corner(fill, 12)
	inventoryLabel = label("Label", 24, bar)
	inventoryLabel.Size = UDim2.fromScale(1, 1)
	inventoryLabel.ZIndex = 2
	inventoryLabel.RichText = true
	pulse = Instance.new("UIScale")
	pulse.Parent = bar

	local stats = Instance.new("Frame")
	stats.Name = "Stats"
	stats.LayoutOrder = 2
	stats.Size = UDim2.new(1, 0, 0, 28)
	stats.BackgroundColor3 = BACKGROUND
	stats.BackgroundTransparency = 0.35
	stats.Parent = column
	limitWidth(stats, 350)
	corner(stats, 10)
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = stats
	loadLabel = statLabel("Load", 1, 0.34, stats)
	strengthLabel = statLabel("Strength", 2, 0.38, stats)
	ceilingLabel = statLabel("Ceiling", 3, 0.28, stats)

	addCeilingBar(column)
	addShakeButton(isShakeOn, setShakeOn)

	notice = label("Notice", 18, column)
	notice.LayoutOrder = 4
	notice.Size = UDim2.fromScale(1, 0)
	notice.AutomaticSize = Enum.AutomaticSize.Y
	notice.BackgroundColor3 = NOTICE
	notice.BackgroundTransparency = 0.1
	notice.TextWrapped = true
	notice.Visible = false
	corner(notice, 10)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = notice

	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function colored(text: string, color: string): string
	return `<font color="#{color}">{text}</font>`
end

local function trackGains(state: Remotes.RunState)
	local now = os.clock()
	local last = lastStrength or state.strength
	if state.strength > last then
		if now >= strengthGainEndsAt then
			strengthGain = 0
		end
		strengthGain += state.strength - last
		strengthGainEndsAt = now + highlightSeconds
	end
	lastStrength = state.strength
end

-- `fruits` pode incluir coletas ainda nao confirmadas, para o numero acompanhar o pulso
-- `percent` so muda no instante da explosao, um pouco depois do servidor
function Hud.show(state: Remotes.RunState, fruits: Fruits.Counts, percent: number)
	trackGains(state)
	local now = os.clock()
	local slots = Config.Inventory.slots
	local count = math.min(Fruits.count(fruits), slots)
	local ratio = count / slots
	fill.Size = UDim2.fromScale(ratio, 1)
	fill.BackgroundColor3 = if ratio >= 1 then FILL_FULL else FILL
	inventoryLabel.Text = TextFormat.fill(Texts.Hud.inventory, { atual = count, maximo = slots })
	local load = TextFormat.short(Fruits.load(Config.Fruits.kinds, fruits), Texts.Units)
	loadLabel.Text = TextFormat.fill(Texts.Hud.load, { valor = load })
	local strength = TextFormat.short(state.strength, Texts.Units)
	strength = TextFormat.fill(Texts.Hud.strength, { valor = strength })
	if now < strengthGainEndsAt then
		local gain = TextFormat.fill(Texts.Hud.strengthGain, { valor = strengthGain })
		strength ..= " " .. colored(gain, GAIN)
	end
	strengthLabel.Text = strength
	ceilingLabel.Text =
		TextFormat.fill(Texts.Hud.ceiling, { porcentagem = Progression.shownPercent(percent) })
	ceilingFill.Size = UDim2.fromScale(percent / 100, 1)
end

function Hud.pulseInventory()
	pulse.Scale = feedback.hudPulseScale
	local info = TweenInfo.new(feedback.hudPulseSeconds, Enum.EasingStyle.Quad)
	TweenService:Create(pulse, info, { Scale = 1 }):Play()
end

-- Sem `seconds`, usa o tempo padrao dos avisos
function Hud.notify(text: string, seconds: number?)
	notice.Text = text
	notice.Visible = true
	noticeEndsAt = os.clock() + (seconds or feedback.noticeSeconds)
end

function Hud.clearNotice()
	noticeEndsAt = 0
end

function Hud.update()
	if notice.Visible and os.clock() >= noticeEndsAt then
		notice.Visible = false
	end
end

return Hud
