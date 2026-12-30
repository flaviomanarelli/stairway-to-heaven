--!strict
-- Com a mochila cheia, mostra uma trilha ate a escada e uma seta sobre o destino.
-- Na escada, a seta passa para o detonador. Some ao depositar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local ClientMap = require(script.Parent.ClientMap)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local Route = require(ReplicatedStorage.Shared.Logic.Route)

local GuideView = {}

type Chevron = { left: Part, right: Part }

local rules = Config.Guide
local COLOR = Color3.fromHex(rules.color)
local map: ClientMap.ClientMap
local folder = Instance.new("Folder")
local chevrons: { Chevron } = {}
local arrow: Model
local active = false

local function bar(): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = COLOR
	part.Size = Vector3.new(0.6, 0.15, 2.4)
	part.Transparency = 1
	part.Parent = folder
	return part
end

function GuideView.start(clientMap: ClientMap.ClientMap)
	map = clientMap
	folder.Name = "Guide"
	folder.Parent = Workspace
	for _ = 1, rules.chevronCount do
		table.insert(chevrons, { left = bar(), right = bar() })
	end
	-- Seta 3D apontando para baixo, visivel tambem atras de paredes
	arrow = Instance.new("Model")
	arrow.Name = "Arrow"
	for _, piece in
		{
			{ size = Vector3.new(1.4, 5, 1), offset = CFrame.new(0, 3.5, 0) },
			{
				size = Vector3.new(1.4, 4.5, 1),
				offset = CFrame.new(-1.3, 1.3, 0) * CFrame.Angles(0, 0, math.pi / 4),
			},
			{
				size = Vector3.new(1.4, 4.5, 1),
				offset = CFrame.new(1.3, 1.3, 0) * CFrame.Angles(0, 0, -math.pi / 4),
			},
		}
	do
		local part = bar()
		part.Size = piece.size
		part.CFrame = piece.offset
		part.Transparency = 0
		part.Parent = arrow
	end
	arrow.WorldPivot = CFrame.identity
	local highlight = Instance.new("Highlight")
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillColor = COLOR
	highlight.FillTransparency = 0.2
	highlight.OutlineColor = Color3.new(0, 0, 0)
	highlight.Parent = arrow
end

local function setChevron(chevron: Chevron, place: Route.Place?)
	local transparency = if place then 0 else 1
	chevron.left.Transparency = transparency
	chevron.right.Transparency = transparency
	if place == nil then
		return
	end
	local position = Vector3.new(place.x, map.groundY + rules.height, place.z)
	local base = CFrame.lookAlong(position, Vector3.new(place.directionX, 0, place.directionZ))
	-- Duas barras em V, com a ponta para a frente
	chevron.left.CFrame = base * CFrame.new(-0.75, 0, 0) * CFrame.Angles(0, -math.pi / 4, 0)
	chevron.right.CFrame = base * CFrame.new(0.75, 0, 0) * CFrame.Angles(0, math.pi / 4, 0)
end

local function setArrow(target: Vector3?)
	arrow.Parent = if target then folder else nil
	if target then
		local bounce = math.abs(math.sin(os.clock() * rules.bouncesPerSecond * math.pi))
		local position = target + Vector3.yAxis * (rules.arrowHeight + bounce * 2)
		-- Sempre de frente para a camera, so no eixo vertical
		local offset = Workspace.CurrentCamera.CFrame.Position - position
		local toCamera = offset * Vector3.new(1, 0, 1)
		local scale = offset.Magnitude / rules.arrowFullSizeDistance
		arrow:ScaleTo(math.clamp(scale, rules.arrowMinScale, 1))
		if toCamera.Magnitude > 0.1 then
			arrow:PivotTo(CFrame.lookAlong(position, toCamera))
		end
	end
end

function GuideView.setActive(value: boolean)
	active = value
	if not value then
		setArrow(nil)
		for _, chevron in chevrons do
			setChevron(chevron, nil)
		end
	end
end

function GuideView.isActive(): boolean
	return active
end

function GuideView.update(position: Vector3)
	if not active then
		return
	end
	if position.Y > map.groundY + rules.onStairsHeight then
		setArrow(map.detonator.Position)
		for _, chevron in chevrons do
			setChevron(chevron, nil)
		end
		return
	end
	setArrow(map.stairStart)

	local points: { Route.Point } = { { x = position.X, z = position.Z } }
	-- So passa pela quina quem ainda esta do lado de fora do corrimao
	local toCorner = map.stairCorner - map.stairStart
	local side = (position - map.stairStart):Dot(toCorner.Unit)
	if side > toCorner.Magnitude then
		table.insert(points, { x = map.stairCorner.X, z = map.stairCorner.Z })
	end
	table.insert(points, { x = map.stairStart.X, z = map.stairStart.Z })

	local flow = os.clock() * rules.flowSpeed % rules.spacing
	for index, chevron in chevrons do
		setChevron(chevron, Route.at(points, index * rules.spacing + flow))
	end
end

return GuideView
