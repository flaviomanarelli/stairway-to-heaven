--!strict
-- Leva a camera a um ponto de onde se ve o teto e depois a devolve ao jogador.
-- Sem isso, quem sobe a escada fica de costas para o teto quebrando.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(game:GetService("ReplicatedStorage").Shared.Data.Config)

local BlastCamera = {}

local BIND_NAME = "BlastCamera"
local rules = Config.BlastCamera
local rootOffset = Vector3.zero
local rotation = CFrame.identity
local current = CFrame.identity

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

function BlastCamera.show(eye: Vector3, target: Vector3, playerPosition: Vector3)
	local camera = Workspace.CurrentCamera
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		rootOffset = camera.CFrame.Position - playerPosition
		rotation = camera.CFrame.Rotation
		current = camera.CFrame
	end
	camera.CameraType = Enum.CameraType.Scriptable
	local view = CFrame.lookAt(eye, target)
	moveTo(function()
		return view
	end)
end

-- `getPosition` acompanha o jogador, que pode ter andado enquanto a camera estava longe
function BlastCamera.hide(getPosition: () -> Vector3?)
	local last = getPosition() or current.Position
	moveTo(function()
		last = getPosition() or last
		return CFrame.new(last + rootOffset) * rotation
	end, function()
		RunService:UnbindFromRenderStep(BIND_NAME)
		Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
	end)
end

return BlastCamera
