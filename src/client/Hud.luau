--!strict
-- Interface no topo da tela, longe do direcional e do botao de pulo do celular.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local TextFormat = require(ReplicatedStorage.Shared.Logic.TextFormat)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local Hud = {}

local feedback = Config.PickupFeedback
local BACKGROUND = Color3.fromRGB(24, 26, 38)
local FILL = Color3.fromRGB(0, 140, 255)
local FILL_FULL = Color3.fromRGB(255, 120, 0)
local NOTICE = Color3.fromRGB(190, 60, 0)
local FONT = Font.fromEnum(Enum.Font.BuilderSansBold)

local bar: Frame
local fill: Frame
local backpackLabel: TextLabel
local pulse: UIScale
local speedLabel: TextLabel
local strengthLabel: TextLabel
local ceilingLabel: TextLabel
local notice: TextLabel
local noticeEndsAt = 0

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

local function statLabel(name: string, order: number, parent: Instance): TextLabel
	local item = label(name, 18, parent)
	item.AutomaticSize = Enum.AutomaticSize.X
	item.Size = UDim2.fromScale(0, 1)
	item.LayoutOrder = order
	return item
end

function Hud.start()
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
	bar.Name = "Backpack"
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
	backpackLabel = label("Label", 24, bar)
	backpackLabel.Size = UDim2.fromScale(1, 1)
	backpackLabel.ZIndex = 2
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
	row.HorizontalFlex = Enum.UIFlexAlignment.SpaceEvenly
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = stats
	speedLabel = statLabel("Speed", 1, stats)
	strengthLabel = statLabel("Strength", 2, stats)
	ceilingLabel = statLabel("Ceiling", 3, stats)

	notice = label("Notice", 18, column)
	notice.LayoutOrder = 3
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

-- `load` pode incluir coletas ainda nao confirmadas, para o numero acompanhar o pulso
function Hud.show(state: Remotes.RunState, load: number)
	local ratio = math.clamp(load / state.backpack, 0, 1)
	fill.Size = UDim2.fromScale(ratio, 1)
	fill.BackgroundColor3 = if ratio >= 1 then FILL_FULL else FILL
	backpackLabel.Text =
		TextFormat.fill(Texts.Hud.backpack, { atual = load, maximo = state.backpack })
	speedLabel.Text = TextFormat.fill(Texts.Hud.speed, { valor = math.round(state.speed) })
	strengthLabel.Text = TextFormat.fill(Texts.Hud.strength, { valor = state.strength })
	ceilingLabel.Text =
		TextFormat.fill(Texts.Hud.ceiling, { porcentagem = math.floor(state.percent) })
end

function Hud.pulseBackpack()
	pulse.Scale = feedback.hudPulseScale
	local info = TweenInfo.new(feedback.hudPulseSeconds, Enum.EasingStyle.Quad)
	TweenService:Create(pulse, info, { Scale = 1 }):Play()
end

function Hud.notify(text: string)
	notice.Text = text
	notice.Visible = true
	noticeEndsAt = os.clock() + feedback.noticeSeconds
end

function Hud.update()
	if notice.Visible and os.clock() >= noticeEndsAt then
		notice.Visible = false
	end
end

return Hud
