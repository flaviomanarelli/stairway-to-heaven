--!strict
-- Ciclo do andar no servidor. Le a posicao dos jogadores e decide o que cada um recolheu.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Boxes = require(ReplicatedStorage.Shared.Boxes)
local Climb = require(ReplicatedStorage.Shared.Logic.Climb)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local FloorMap = require(script.Parent.FloorMap)
local FloorRun = require(ReplicatedStorage.Shared.Logic.FloorRun)
local Proximity = require(ReplicatedStorage.Shared.Logic.Proximity)
local RateLimiter = require(ReplicatedStorage.Shared.Logic.RateLimiter)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Spawner = require(ReplicatedStorage.Shared.Logic.Spawner)

local FloorService = {}

type Session = {
	run: FloorRun.FloorRun,
	explosives: { [number]: Spawner.Point },
	nextId: number,
	-- Um item por explosivo recolhido: quando reaparece e de onde saiu
	respawns: { { at: number, from: Spawner.Point } },
	lastPoint: Spawner.Point?,
}

local rules = Config.Explosives

function FloorService.start(map: FloorMap.FloorMap)
	local remote = Remotes.floorUpdate()
	local pickups = RateLimiter.new(rules.maxPickupsPerSecond, 1)
	local random = Random.new()
	local sessions: { [Player]: Session } = {}

	local stepBoxes = Boxes.ofParts(map.steps)
	local detonatorBox = Boxes.ofPart(map.detonator)
	local center, size = map.explosiveArea.Position, map.explosiveArea.Size
	local groundY = center.Y - size.Y / 2
	local area: Spawner.Area = {
		minX = center.X - size.X / 2,
		maxX = center.X + size.X / 2,
		minZ = center.Z - size.Z / 2,
		maxZ = center.Z + size.Z / 2,
	}
	local function nextRandom(): number
		return random:NextNumber()
	end

	local function stateOf(run: FloorRun.FloorRun): Remotes.RunState
		return {
			load = run.load,
			backpack = run:backpack(),
			speed = run:speed(),
			strength = run.strength,
			percent = run:percent(),
			highestStep = run.highestStep,
		}
	end

	local function place(session: Session, point: Spawner.Point, update: Remotes.FloorUpdate)
		local id = session.nextId
		session.nextId += 1
		session.explosives[id] = point
		table.insert(update.spawned, { id = id, position = Vector3.new(point.x, groundY, point.z) })
	end

	local function applySpeed(player: Player, session: Session)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.WalkSpeed = session.run:speed()
		end
	end

	local function respawnDue(session: Session, now: number, update: Remotes.FloorUpdate)
		for index = #session.respawns, 1, -1 do
			local respawn = session.respawns[index]
			if now >= respawn.at then
				table.remove(session.respawns, index)
				local taken = {}
				for _, point in session.explosives do
					table.insert(taken, point)
				end
				local avoid = { { point = respawn.from, radius = rules.spacing } }
				if session.lastPoint then
					local radius = rules.respawnAwayFromPlayer
					table.insert(avoid, { point = session.lastPoint, radius = radius })
				end
				place(session, Spawner.pick(rules, area, taken, avoid, nextRandom), update)
			end
		end
	end

	-- Posicao do personagem vivo, ou nil
	local function positionOf(player: Player): Vector3?
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid == nil or humanoid.Health <= 0 or root == nil or not root:IsA("BasePart") then
			return nil
		end
		return root.Position
	end

	local function climb(session: Session, position: Vector3): boolean
		local maxHeight = Config.Climb.maxHeight
		local step = Climb.stepAt(stepBoxes, position.X, position.Y, position.Z, maxHeight)
		return session.run:stepOn(step) > 0
	end

	-- Entrar na area do detonador com carga a detona na hora
	local function detonate(player: Player, session: Session, position: Vector3): FloorRun.Deposit?
		local maxHeight = Config.Climb.maxHeight
		if not Climb.isAbove(detonatorBox, position.X, position.Y, position.Z, maxHeight) then
			return nil
		end
		local result = session.run:deposit()
		if result then
			for other in sessions do
				if other ~= player then
					local update: Remotes.FloorUpdate =
						{ spawned = {}, collected = {}, otherBlast = result.amount }
					remote:FireClient(other, update)
				end
			end
		end
		return result
	end

	local function collectNearby(
		player: Player,
		session: Session,
		position: Vector3,
		now: number,
		update: Remotes.FloorUpdate
	)
		local current = { x = position.X, z = position.Z }
		local start = Proximity.pathStart(session.lastPoint, current, rules.maxPathPerRead)
		session.lastPoint = current

		local height = position.Y - groundY
		if height < 0 or height > rules.pickupHeight then
			return
		end
		local run = session.run
		for id, point in session.explosives do
			if run.load >= run:backpack() then
				break
			end
			if Proximity.distanceToPath(point, start, current) <= rules.pickupRadius then
				if not pickups:allow(player.UserId, now) or not run:collect() then
					break
				end
				session.explosives[id] = nil
				table.insert(session.respawns, { at = now + rules.respawnSeconds, from = point })
				table.insert(update.collected, id)
			end
		end
	end

	local function onPlayer(player: Player)
		if sessions[player] then
			return
		end
		local session: Session = {
			run = FloorRun.new(Config),
			explosives = {},
			nextId = 1,
			respawns = {},
			lastPoint = nil,
		}
		sessions[player] = session
		player.CharacterAdded:Connect(function(character)
			character:WaitForChild("Humanoid")
			applySpeed(player, session)
		end)
		applySpeed(player, session)

		local update: Remotes.FloorUpdate =
			{ state = stateOf(session.run), spawned = {}, collected = {} }
		for _, point in Spawner.fill(rules, area, nextRandom) do
			place(session, point, update)
		end
		remote:FireClient(player, update)
	end

	Players.PlayerAdded:Connect(onPlayer)
	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
		pickups:forget(player.UserId)
	end)
	for _, player in Players:GetPlayers() do
		onPlayer(player)
	end

	local sinceRead = 0
	RunService.Heartbeat:Connect(function(deltaTime)
		sinceRead += deltaTime
		if sinceRead < 1 / Config.ServerReadsPerSecond then
			return
		end
		sinceRead = 0
		local now = os.clock()
		for player, session in sessions do
			local update: Remotes.FloorUpdate = { spawned = {}, collected = {} }
			local position = positionOf(player)
			local climbed = false
			if position then
				climbed = climb(session, position)
				collectNearby(player, session, position, now, update)
				update.deposit = detonate(player, session, position)
			else
				session.lastPoint = nil
			end
			respawnDue(session, now, update)
			if #update.collected > 0 then
				applySpeed(player, session)
			end
			if #update.collected > 0 or climbed or update.deposit then
				update.state = stateOf(session.run)
			end
			if update.state or #update.spawned > 0 then
				remote:FireClient(player, update)
			end
		end
	end)
end

return FloorService
