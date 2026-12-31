--!strict
-- Escorregador: quem entra senta e desce, venha de cima ou de baixo. So movimento, sem recompensa.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ClientMap = require(script.Parent.ClientMap)
local Config = require(ReplicatedStorage.Shared.Data.Config)

local SlideRide = {}

type Ride = {
	humanoid: Humanoid,
	root: BasePart,
	push: LinearVelocity,
	upright: AlignOrientation,
	attachment: Attachment,
}

local rules = Config.Slide
local ride: Ride? = nil

local function stop()
	local current = ride
	if not current then
		return
	end
	ride = nil
	current.push:Destroy()
	current.upright:Destroy()
	current.attachment:Destroy()
	current.humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	current.humanoid.AutoRotate = true
	current.humanoid.Sit = false
	-- Sai de pe: sem isto ele chega embaixo inclinado e tropeca
	local root = current.root
	root.CFrame = CFrame.lookAlong(root.Position, root.CFrame.LookVector * Vector3.new(1, 0, 1))
	root.AssemblyAngularVelocity = Vector3.zero
	current.humanoid:ChangeState(Enum.HumanoidStateType.Running)
end

local function begin(humanoid: Humanoid, root: BasePart, downhill: Vector3)
	local attachment = Instance.new("Attachment")
	attachment.Parent = root
	local push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Line
	push.LineDirection = downhill
	push.LineVelocity = rules.speed
	push.MaxForce = root.AssemblyMass * rules.maxAcceleration
	push.Parent = root
	-- Sem pulo: pulando se ganharia altura contra o empurrao
	humanoid:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
	humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
	humanoid.AutoRotate = false
	local facing = CFrame.lookAlong(Vector3.zero, downhill * Vector3.new(1, 0, 1))
	root.CFrame = facing + root.Position
	-- Mantem o personagem reto: sentado, ele tombaria de lado na rampa
	local upright = Instance.new("AlignOrientation")
	upright.Mode = Enum.OrientationAlignmentMode.OneAttachment
	upright.Attachment0 = attachment
	upright.CFrame = facing
	upright.RigidityEnabled = true
	upright.Parent = root
	ride = {
		humanoid = humanoid,
		root = root,
		push = push,
		upright = upright,
		attachment = attachment,
	}
end

-- `onDescend` avisa quando alguem entra por cima
function SlideRide.start(map: ClientMap.ClientMap, onDescend: (look: Vector3, up: Vector3) -> ())
	local ramp = map.slide
	local half = ramp.Size / 2
	local axis = ramp.CFrame.ZVector
	local downhill = if axis.Y < 0 then axis else -axis

	RunService.PreSimulation:Connect(function()
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			not humanoid
			or humanoid.Health <= 0
			or not root
			or not root:IsA("BasePart")
			or root.Anchored
		then
			stop()
			return
		end
		local offset = ramp.CFrame:PointToObjectSpace(root.Position)
		local inside = math.abs(offset.X) <= half.X
			and math.abs(offset.Z) <= half.Z
			and offset.Y >= half.Y
			and offset.Y <= half.Y + rules.height
		if not inside then
			stop()
			return
		end
		if not ride then
			begin(humanoid, root, downhill)
			if root.Position.Y > ramp.Position.Y then
				onDescend(downhill, ramp.CFrame.YVector)
			end
		end
		humanoid.Sit = true
	end)
end

return SlideRide
