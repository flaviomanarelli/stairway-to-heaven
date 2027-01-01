--!strict
-- Interface no topo da tela, longe do direcional e do botao de pulo do celular.
-- Com o celular deitado, vira uma faixa na altura dos botoes do Roblox.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local Fruits = require(ReplicatedStorage.Shared.Logic.Fruits)
local InventoryView = require(script.Parent.InventoryView)
local Progression = require(ReplicatedStorage.Shared.Logic.Progression)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local ScreenLayout = require(script.Parent.ScreenLayout)
local TextFormat = require(ReplicatedStorage.Shared.Logic.TextFormat)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local Hud = {}

local BACKGROUND = Color3.fromRGB(24, 26, 38)
local CEILING = Color3.fromRGB(215, 140, 0)
local NOTICE = Color3.fromRGB(190, 60, 0)
local FONT = Font.fromEnum(Enum.Font.BuilderSansBold)
local SHAKE_WIDTH = 130
local MARGIN = 8

local gui: ScreenGui
local column: Frame
local columnLimit: UISizeConstraint
local ceilingTrack: Frame
local ceilingFill: Frame
local ceilingLabel: TextLabel
local notice: TextLabel
local noticeEndsAt = 0

local function corner(parent: GuiObject, radius: number)
	local item = Instance.new("UICorner")
	item.CornerRadius = UDim.new(0, radius)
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

-- Barra do teto com a porcentagem dentro e uma marca em cada estagio
local function addCeilingBar(parent: Instance)
	ceilingTrack = Instance.new("Frame")
	ceilingTrack.Name = "CeilingBar"
	ceilingTrack.LayoutOrder = 2
	ceilingTrack.BackgroundColor3 = BACKGROUND
	ceilingTrack.BackgroundTransparency = 0.15
	ceilingTrack.Parent = parent
	corner(ceilingTrack, 7)
	ceilingFill = Instance.new("Frame")
	ceilingFill.Name = "Fill"
	ceilingFill.Size = UDim2.fromScale(0, 1)
	ceilingFill.BackgroundColor3 = CEILING
	ceilingFill.Parent = ceilingTrack
	corner(ceilingFill, 7)
	for _, stage in Config.Ceiling.stages do
		if stage < 100 then
			local mark = Instance.new("Frame")
			mark.Name = `Mark{stage}`
			mark.AnchorPoint = Vector2.new(0.5, 0)
			mark.Position = UDim2.fromScale(stage / 100, 0)
			mark.Size = UDim2.new(0, 2, 1, 0)
			mark.BackgroundColor3 = Color3.new(1, 1, 1)
			mark.BackgroundTransparency = 0.4
			mark.BorderSizePixel = 0
			mark.ZIndex = 2
			mark.Parent = ceilingTrack
		end
	end
	-- A esquerda, para nao ficar sob a marca de 50%
	ceilingLabel = label("Ceiling", 14, ceilingTrack)
	ceilingLabel.Position = UDim2.fromOffset(8, 0)
	ceilingLabel.Size = UDim2.new(1, -16, 1, 0)
	ceilingLabel.TextXAlignment = Enum.TextXAlignment.Left
	ceilingLabel.ZIndex = 3
end

-- Na barra do topo, ao lado dos botoes do Roblox: longe dos avisos e dos controles de toque
local function addShakeButton(isOn: () -> boolean, setOn: (boolean) -> ())
	local topBar = Instance.new("ScreenGui")
	topBar.Name = "TopBar"
	topBar.ResetOnSpawn = false
	topBar.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
	topBar.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local button = Instance.new("TextButton")
	button.Name = "ShakeButton"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -MARGIN, 0.5, 0)
	button.Size = UDim2.fromOffset(SHAKE_WIDTH, 34)
	button.BackgroundColor3 = BACKGROUND
	button.BackgroundTransparency = 0.35
	button.FontFace = FONT
	button.TextColor3 = Color3.new(1, 1, 1)
	button.TextSize = 14
	button.Parent = topBar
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

local function applyLayout()
	local compact = ScreenLayout.isLow()
	gui.ScreenInsets = if compact
		then Enum.ScreenInsets.TopbarSafeInsets
		else Enum.ScreenInsets.CoreUISafeInsets
	-- Em faixa, para antes do botao de tremor
	local reserved = if compact then SHAKE_WIDTH + 3 * MARGIN else 2 * MARGIN
	column.AnchorPoint = Vector2.new(if compact then 0 else 0.5, 0)
	column.Position = if compact then UDim2.fromOffset(MARGIN, 4) else UDim2.new(0.5, 0, 0, MARGIN)
	column.Size = UDim2.new(1, -reserved, 0, 0)
	columnLimit.MaxSize = Vector2.new(if compact then 460 else 360, math.huge)
	ceilingTrack.Size = UDim2.new(1, 0, 0, if compact then 16 else 20)
	ceilingLabel.TextSize = if compact then 13 else 15
	notice.TextSize = if compact then 16 else 18
	InventoryView.setCompact(compact)
end

function Hud.start(isShakeOn: () -> boolean, setShakeOn: (boolean) -> ())
	gui = Instance.new("ScreenGui")
	gui.Name = "Hud"
	gui.ResetOnSpawn = false

	column = Instance.new("Frame")
	column.Name = "Column"
	column.AutomaticSize = Enum.AutomaticSize.Y
	column.BackgroundTransparency = 1
	column.Parent = gui
	columnLimit = Instance.new("UISizeConstraint")
	columnLimit.Parent = column
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 4)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Parent = column

	InventoryView.start(column, 1)
	addCeilingBar(column)
	addShakeButton(isShakeOn, setShakeOn)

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
	padding.PaddingTop = UDim.new(0, 5)
	padding.PaddingBottom = UDim.new(0, 5)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = notice

	ScreenLayout.watch(applyLayout)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

-- `percent` so muda no instante da explosao, um pouco depois do servidor
function Hud.show(state: Remotes.RunState, fruits: Fruits.Counts, percent: number)
	InventoryView.show(state, fruits)
	local shown = Progression.shownPercent(percent)
	ceilingLabel.Text = TextFormat.fill(Texts.Hud.ceiling, { porcentagem = shown })
	ceilingFill.Size = UDim2.fromScale(percent / 100, 1)
end

-- Sem `seconds`, usa o tempo padrao dos avisos
function Hud.notify(text: string, seconds: number?)
	notice.Text = text
	notice.Visible = true
	noticeEndsAt = os.clock() + (seconds or Config.PickupFeedback.noticeSeconds)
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
