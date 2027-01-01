--!strict
-- Ao nascer, poe a camera atras do personagem. A camera padrao as vezes nasce virada para fora
-- do predio, e quem anda para a frente cai.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BlastCamera = require(script.Parent.BlastCamera)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local ScreenLayout = require(script.Parent.ScreenLayout)

local SpawnCamera = {}

local rules = Config.SpawnCamera
-- Lidos uma vez so: dois nascimentos seguidos nao podem guardar o zoom ja preso
local nearestZoom = Players.LocalPlayer.CameraMinZoomDistance
local farthestZoom = Players.LocalPlayer.CameraMaxZoomDistance

-- A camera padrao volta sozinha para a distancia dela. Prender o zoom por um instante faz ela
-- adotar esta; depois o jogador volta a poder mudar.
local function keepZoom(distance: number)
	local player = Players.LocalPlayer
	player.CameraMinZoomDistance = distance
	player.CameraMaxZoomDistance = distance
	task.wait(rules.holdSeconds)
	player.CameraMinZoomDistance = nearestZoom
	player.CameraMaxZoomDistance = farthestZoom
end

local function frame(character: Model)
	BlastCamera.cancel()
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local camera = Workspace.CurrentCamera
	-- Quem nasce com a camera longe, no meio da explosao, nao vira o alvo dela sozinho:
	-- ela ficaria presa no personagem antigo
	camera.CameraSubject = character:WaitForChild("Humanoid") :: Humanoid
	local look = root.CFrame.LookVector
	local isNarrow = ScreenLayout.isNarrow()
	local distance = if isNarrow then rules.narrowDistance else rules.distance
	local height = if isNarrow then rules.narrowHeight else rules.height
	local startedAt = os.clock()
	-- Segura por um instante: a camera padrao ainda se reposiciona logo depois do nascimento
	camera.CameraType = Enum.CameraType.Scriptable
	while character.Parent and os.clock() - startedAt < rules.holdSeconds do
		local eye = root.Position - look * distance + Vector3.yAxis * height
		camera.CFrame = CFrame.lookAt(eye, root.Position)
		RunService.RenderStepped:Wait()
	end
	camera.CameraType = Enum.CameraType.Custom
	if isNarrow then
		keepZoom(Vector2.new(distance, height).Magnitude)
	end
end

-- Para quando o servidor leva o jogador a outro lugar sem criar um personagem novo
function SpawnCamera.reframe()
	local character = Players.LocalPlayer.Character
	if character then
		frame(character)
	end
end

function SpawnCamera.start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(frame)
	if player.Character then
		task.spawn(frame, player.Character)
	end
end

return SpawnCamera
