--!strict
-- Tremor de camera. Pode ser desligado, e comeca desligado para quem pede menos movimento.
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local CameraShake = {}

local enabled = not GuiService.ReducedMotionEnabled
local strength = 0
local duration = 0
local startedAt = -math.huge
local applied = CFrame.identity

-- `degrees` e o maior desvio, no inicio; depois o tremor some aos poucos
function CameraShake.shake(degrees: number, seconds: number)
	if not enabled then
		return
	end
	strength, duration, startedAt = degrees, seconds, os.clock()
end

function CameraShake.isEnabled(): boolean
	return enabled
end

function CameraShake.setEnabled(value: boolean)
	enabled = value
	if not value then
		startedAt = -math.huge
	end
end

function CameraShake.start()
	-- Desfaz o desvio antes de a camera padrao ler a direcao, para ele nunca se acumular
	local before = Enum.RenderPriority.Camera.Value - 1
	RunService:BindToRenderStep("CameraShakeUndo", before, function()
		local camera = Workspace.CurrentCamera
		camera.CFrame *= applied:Inverse()
		applied = CFrame.identity
	end)
	local after = Enum.RenderPriority.Camera.Value + 2
	RunService:BindToRenderStep("CameraShake", after, function()
		local elapsed = os.clock() - startedAt
		if elapsed >= duration then
			return
		end
		local angle = math.rad(strength) * (1 - elapsed / duration) ^ 2
		local time = elapsed * 14
		applied = CFrame.Angles(
			math.noise(time, 1) * 2 * angle,
			math.noise(time, 2) * 2 * angle,
			math.noise(time, 3) * angle
		)
		Workspace.CurrentCamera.CFrame *= applied
	end)
end

return CameraShake
