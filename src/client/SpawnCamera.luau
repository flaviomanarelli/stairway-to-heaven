--!strict
-- Ao nascer, poe a camera atras do personagem. A camera padrao as vezes nasce virada para fora
-- do predio, e quem anda para a frente cai.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local SpawnCamera = {}

local rules = Config.SpawnCamera

local function frame(character: Model)
	local root = character:WaitForChild("HumanoidRootPart") :: BasePart
	local camera = Workspace.CurrentCamera
	local look = root.CFrame.LookVector
	local startedAt = os.clock()
	-- Segura por um instante: a camera padrao ainda se reposiciona logo depois do nascimento
	camera.CameraType = Enum.CameraType.Scriptable
	while character.Parent and os.clock() - startedAt < rules.holdSeconds do
		local eye = root.Position - look * rules.distance + Vector3.yAxis * rules.height
		camera.CFrame = CFrame.lookAt(eye, root.Position)
		RunService.RenderStepped:Wait()
	end
	camera.CameraType = Enum.CameraType.Custom
end

function SpawnCamera.start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(frame)
	if player.Character then
		task.spawn(frame, player.Character)
	end
end

return SpawnCamera
