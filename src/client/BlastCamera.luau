--!strict
-- Leva a camera a um ponto de onde se ve o teto e depois a devolve ao jogador.
-- Sem isso, quem sobe a escada fica de costas para o teto quebrando.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(game:GetService("ReplicatedStorage").Shared.Data.Config)
local ScreenLayout = require(script.Parent.ScreenLayout)

local BlastCamera = {}

local BIND_NAME = "BlastCamera"
local rules = Config.BlastCamera
local rootOffset = Vector3.zero
local rotation = CFrame.identity
local current = CFrame.identity
local active = false

local function moveSeconds(): number
	return if GuiService.ReducedMotionEnabled then 0 else rules.moveSeconds
end

local function moveTo(target: () -> CFrame, onArrive: (() -> ())?)
	local camera = Workspace.CurrentCamera
	local from, startedAt, seconds = current, os.clock(), moveSeconds()
	RunService:UnbindFromRenderStep(BIND_NAME)
	RunService:BindToRenderStep(BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function()
		local progress = if seconds > 0 then math.min((os.clock() - startedAt) / seconds, 1) else 1
		local eased = progress * progress * (3 - 2 * progress)
		current = from:Lerp(target(), eased)
		camera.CFrame = current
		if progress >= 1 and onArrive then
			onArrive()
		end
	end)
end

-- Devolve a camera na hora. Usada tambem quando nasce um personagem novo no meio da explosao.
function BlastCamera.cancel()
	if not active then
		return
	end
	active = false
	RunService:UnbindFromRenderStep(BIND_NAME)
	Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
end

function BlastCamera.show(eye: Vector3, target: Vector3, playerPosition: Vector3)
	local camera = Workspace.CurrentCamera
	if not active then
		rootOffset = camera.CFrame.Position - playerPosition
		rotation = camera.CFrame.Rotation
		current = camera.CFrame
	end
	active = true
	camera.CameraType = Enum.CameraType.Scriptable
	-- Olha um pouco acima do alvo, para ele aparecer abaixo da interface
	local hudPixels = if ScreenLayout.isLow() then rules.lowScreenHudPixels else rules.hudPixels
	local covered = math.min(hudPixels / camera.ViewportSize.Y, 0.6)
	local tilt = math.atan(covered * math.tan(math.rad(camera.FieldOfView / 2)))
	local view = CFrame.lookAt(eye, target) * CFrame.Angles(tilt, 0, 0)
	moveTo(function()
		return view
	end)
end

-- `getPosition` acompanha o jogador, que pode ter andado enquanto a camera estava longe
function BlastCamera.hide(getPosition: () -> Vector3?)
	if not active then
		return
	end
	local last = getPosition() or current.Position
	moveTo(function()
		last = getPosition() or last
		return CFrame.new(last + rootOffset) * rotation
	end, BlastCamera.cancel)
end

-- Vira a camera para `look`, atras do jogador. `up` a afasta do chao inclinado do escorregador.
-- Se ela estiver longe, mostrando o teto, so volta quando terminar, ja virada.
function BlastCamera.turnTo(getPosition: () -> Vector3?, look: Vector3, up: Vector3)
	local spawnRules = Config.SpawnCamera
	rootOffset = up * spawnRules.height - look * spawnRules.distance
	rotation = CFrame.lookAt(rootOffset, Vector3.zero).Rotation
	if not active then
		local camera = Workspace.CurrentCamera
		active = true
		current = camera.CFrame
		camera.CameraType = Enum.CameraType.Scriptable
		BlastCamera.hide(getPosition)
	end
end

return BlastCamera
