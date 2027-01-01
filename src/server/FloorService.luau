--!strict
-- Ciclo do andar no servidor. Le a posicao dos jogadores e decide o que cada um recolheu.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Boxes = require(ReplicatedStorage.Shared.Boxes)
local Climb = require(ReplicatedStorage.Shared.Logic.Climb)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local Finale = require(ReplicatedStorage.Shared.Logic.Finale)
local FloorMap = require(script.Parent.FloorMap)
local FloorRun = require(ReplicatedStorage.Shared.Logic.FloorRun)
local Fruits = require(ReplicatedStorage.Shared.Logic.Fruits)
local Proximity = require(ReplicatedStorage.Shared.Logic.Proximity)
local RateLimiter = require(ReplicatedStorage.Shared.Logic.RateLimiter)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Spawner = require(ReplicatedStorage.Shared.Logic.Spawner)

local FloorService = {}

type FinaleState = {
	startedAt: number,
	timing: Finale.Timing,
	phase: Finale.Phase,
	-- Personagem preso durante o voo e onde ele pousa
	flying: { root: BasePart, target: CFrame }?,
}
type Session = {
	run: FloorRun.FloorRun,
	fruits: { [number]: { point: Spawner.Point, kind: number } },
	nextId: number,
	-- Um item por fruta recolhida: quando reaparece e de onde saiu
	respawns: { { at: number, from: Spawner.Point } },
	lastPoint: Spawner.Point?,
	-- Existe do disparo que completa a meta ate o jogador recomecar
	finale: FinaleState?,
}

local rules = Config.Fruits

function FloorService.start(map: FloorMap.FloorMap)
	local remote = Remotes.floorUpdate()
	local pickups = RateLimiter.new(rules.maxPickupsPerSecond, 1)
	local random = Random.new()
	local sessions: { [Player]: Session } = {}

	local stepBoxes = Boxes.ofParts(map.steps)
	local cannonBox = Boxes.ofPart(map.cannon)
	local restartBox = Boxes.ofPart(map.restart)
	local center, size = map.fruitArea.Position, map.fruitArea.Size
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
			fruits = run.fruits,
			strength = run.strength,
			percent = run:percent(),
			highestStep = run.highestStep,
		}
	end

	local function place(
		session: Session,
		point: Spawner.Point,
		kind: number,
		update: Remotes.FloorUpdate
	)
		local id = session.nextId
		session.nextId += 1
		session.fruits[id] = { point = point, kind = kind }
		local position = Vector3.new(point.x, groundY, point.z)
		table.insert(update.spawned, { id = id, position = position, kind = kind })
	end

	-- Frutas do comeco do andar, no lugar das que houver
	local function fillFloor(session: Session, update: Remotes.FloorUpdate)
		session.fruits = {}
		session.respawns = {}
		local kinds = Fruits.initial(rules.kinds, nextRandom)
		for index, point in Spawner.fill(rules, area, nextRandom) do
			place(session, point, kinds[index], update)
		end
	end

	local function respawnDue(session: Session, now: number, update: Remotes.FloorUpdate)
		for index = #session.respawns, 1, -1 do
			local respawn = session.respawns[index]
			if now >= respawn.at then
				table.remove(session.respawns, index)
				local taken = {}
				for _, fruit in session.fruits do
					table.insert(taken, fruit.point)
				end
				local avoid = { { point = respawn.from, radius = rules.spacing } }
				if session.lastPoint then
					local radius = rules.respawnAwayFromPlayer
					table.insert(avoid, { point = session.lastPoint, radius = radius })
				end
				local point = Spawner.pick(rules, area, taken, avoid, nextRandom)
				place(session, point, Fruits.roll(rules.kinds, nextRandom), update)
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

	-- Raiz do personagem e onde ela fica de pe sobre a peca, virada para `facing`
	local function standingOn(player: Player, part: BasePart, facing: Vector3): (BasePart?, CFrame)
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not root or not root:IsA("BasePart") then
			return nil, CFrame.identity
		end
		local height = part.Size.Y / 2 + humanoid.HipHeight + root.Size.Y / 2
		local position = part.Position + Vector3.yAxis * height
		local look = (facing - position) * Vector3.new(1, 0, 1)
		return root, CFrame.lookAlong(position, look)
	end

	local function moveTo(player: Player, part: BasePart, facing: Vector3)
		local root, target = standingOn(player, part, facing)
		if root then
			root.CFrame = target
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end

	local function loseFruits(session: Session, update: Remotes.FloorUpdate)
		local lost = session.run:fall()
		if lost > 0 then
			update.lost = lost
			update.state = stateOf(session.run)
		end
	end

	local function climb(session: Session, position: Vector3): boolean
		local maxHeight = Config.Climb.maxHeight
		local step = Climb.stepAt(stepBoxes, position.X, position.Y, position.Z, maxHeight)
		return session.run:stepOn(step) > 0
	end

	-- Entrar na area do canhao com frutas dispara tudo na hora
	local function shoot(player: Player, session: Session, position: Vector3): FloorRun.Shot?
		local maxHeight = Config.Climb.maxHeight
		if not Climb.isAbove(cannonBox, position.X, position.Y, position.Z, maxHeight) then
			return nil
		end
		local result = session.run:shoot()
		if result and result.finished then
			session.finale = {
				startedAt = os.clock(),
				timing = Finale.timing(Config, result.crossedStages),
				phase = "countdown",
				flying = nil,
			}
		end
		if result then
			for other in sessions do
				if other ~= player then
					local update: Remotes.FloorUpdate =
						{ spawned = {}, collected = {}, otherShot = result.gainedPercent }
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
		for id, fruit in session.fruits do
			local point = fruit.point
			local isNear = Proximity.distanceToPath(point, start, current) <= rules.pickupRadius
			-- Cheio, a fruta igual ou pior fica no chao sem contar como pedido
			if isNear and run:wouldTake(fruit.kind) then
				if not pickups:allow(player.UserId, now) or not run:collect(fruit.kind) then
					break
				end
				session.fruits[id] = nil
				table.insert(session.respawns, { at = now + rules.respawnSeconds, from = point })
				table.insert(update.collected, id)
			end
		end
	end

	local function sendToAll(update: Remotes.FloorUpdate)
		for player in sessions do
			remote:FireClient(player, update)
		end
	end

	-- O andar ja esta liberado desde o disparo. Daqui em diante so falta levar o jogador ate la:
	-- quem estiver morto na hora do voo vai direto quando renascer.
	local function advanceFinale(
		player: Player,
		finale: FinaleState,
		position: Vector3?,
		update: Remotes.FloorUpdate
	)
		local phase = Finale.phase(finale.timing, os.clock() - finale.startedAt)
		if phase == finale.phase then
			return
		end
		finale.phase = phase
		if phase == "blast" then
			sendToAll({ spawned = {}, collected = {}, finalBlast = { owner = player } })
		elseif phase == "flight" and position then
			local root, target = standingOn(player, map.nextArrival, map.restart.Position)
			if root then
				root.Anchored = true
				finale.flying = { root = root, target = target }
				local seconds = Config.FinalBlast.flightSeconds
				local launch = { player = player, target = target, seconds = seconds }
				sendToAll({ spawned = {}, collected = {}, launch = launch })
			end
		elseif phase == "done" then
			local flying = finale.flying
			finale.flying = nil
			if flying and flying.root:IsDescendantOf(workspace) then
				flying.root.CFrame = flying.target
				flying.root.Anchored = false
				flying.root.AssemblyLinearVelocity = Vector3.zero
				flying.root:SetNetworkOwner(player)
			end
			update.arrived = true
		end
	end

	-- Depois do voo: quem nao esta no andar de chegada vai para la, e o bloco recomeca tudo
	local function visitNextFloor(
		player: Player,
		session: Session,
		position: Vector3,
		update: Remotes.FloorUpdate
	)
		if position.Y < map.nextArrival.Position.Y then
			moveTo(player, map.nextArrival, map.restart.Position)
			update.returned = true
		elseif
			Climb.isAbove(restartBox, position.X, position.Y, position.Z, Config.Climb.maxHeight)
		then
			session.run:restart()
			session.finale = nil
			session.lastPoint = nil
			fillFloor(session, update)
			moveTo(player, map.arrival, center)
			update.state = stateOf(session.run)
			update.returned = true
			update.restarted = true
		end
	end

	local function onPlayer(player: Player)
		if sessions[player] then
			return
		end
		local session: Session = {
			run = FloorRun.new(Config),
			fruits = {},
			nextId = 1,
			respawns = {},
			lastPoint = nil,
		}
		sessions[player] = session
		local function onCharacter(character: Model)
			local humanoid = character:WaitForChild("Humanoid") :: Humanoid
			humanoid.WalkSpeed = Config.WalkSpeed
			-- Resetar vale como cair do predio
			humanoid.Died:Connect(function()
				local update: Remotes.FloorUpdate = { spawned = {}, collected = {} }
				loseFruits(session, update)
				if update.lost then
					remote:FireClient(player, update)
				end
			end)
		end
		player.CharacterAdded:Connect(onCharacter)
		if player.Character then
			task.spawn(onCharacter, player.Character)
		end

		local update: Remotes.FloorUpdate =
			{ state = stateOf(session.run), spawned = {}, collected = {} }
		fillFloor(session, update)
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
			local finale = session.finale
			if finale then
				advanceFinale(player, finale, position, update)
				-- O voo pode ter acabado de mudar o personagem de lugar
				position = if finale.phase == "flight" then nil else positionOf(player)
			end
			if position and finale and finale.phase == "done" then
				visitNextFloor(player, session, position, update)
			elseif position and position.Y < groundY - Config.Fall.belowGround then
				loseFruits(session, update)
				moveTo(player, map.arrival, center)
				session.lastPoint = nil
				update.returned = true
			elseif position and not finale then
				climbed = climb(session, position)
				collectNearby(player, session, position, now, update)
				update.shot = shoot(player, session, position)
			else
				session.lastPoint = nil
			end
			respawnDue(session, now, update)
			if #update.collected > 0 or climbed or update.shot then
				update.state = stateOf(session.run)
			end
			if update.state or update.returned or update.arrived or #update.spawned > 0 then
				remote:FireClient(player, update)
			end
		end
	end)
end

return FloorService
