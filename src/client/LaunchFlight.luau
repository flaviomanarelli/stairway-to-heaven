--!strict
-- Voo ate o proximo andar. O servidor prende o personagem e marca o destino; aqui e so a animacao,
-- feita em cada cliente para sair lisa tambem para quem assiste.
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local Effects = require(script.Parent.Effects)
local Finale = require(ReplicatedStorage.Shared.Logic.Finale)

local LaunchFlight = {}

local rules = Config.FinalBlast
-- Antes da camera, para ela seguir a posicao deste mesmo quadro
local PRIORITY = Enum.RenderPriority.Camera.Value - 2

function LaunchFlight.play(player: Player, target: CFrame, seconds: number)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not root or not root:IsA("BasePart") then
		return
	end
	local from = root.CFrame
	local spins = if GuiService.ReducedMotionEnabled then 0 else rules.spins
	local startedAt = os.clock()
	local bindName = `LaunchFlight{player.UserId}`
	Effects.trail(root, seconds)
	RunService:BindToRenderStep(bindName, PRIORITY, function()
		local progress = math.min((os.clock() - startedAt) / seconds, 1)
		if progress >= 1 or player.Character ~= character or not root.Parent then
			RunService:UnbindFromRenderStep(bindName)
			if progress < 1 then
				return
			end
		end
		local flat = from.Position:Lerp(target.Position, progress)
		local height =
			Finale.flightHeight(from.Position.Y, target.Position.Y, rules.arcHeight, progress)
		local turn = CFrame.Angles(0, progress * spins * 2 * math.pi, 0)
		root.CFrame = CFrame.new(flat.X, height, flat.Z)
			* from.Rotation:Lerp(target.Rotation, progress)
			* turn
	end)
end

return LaunchFlight
