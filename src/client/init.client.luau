--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlastCamera = require(script.BlastCamera)
local CameraShake = require(script.CameraShake)
local CeilingView = require(script.CeilingView)
local ClientMap = require(script.ClientMap)
local ClimbView = require(script.ClimbView)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local ShotShow = require(script.ShotShow)
local Fruits = require(ReplicatedStorage.Shared.Logic.Fruits)
local FruitsView = require(script.FruitsView)
local GuideView = require(script.GuideView)
local Hud = require(script.Hud)
local LaunchFlight = require(script.LaunchFlight)
local Progression = require(ReplicatedStorage.Shared.Logic.Progression)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local SlideRide = require(script.SlideRide)
local Sounds = require(script.Sounds)
local SpawnCamera = require(script.SpawnCamera)
local TextFormat = require(ReplicatedStorage.Shared.Logic.TextFormat)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local state: Remotes.RunState? = nil
-- O aviso de cheio sai uma vez por enchimento; o disparo ou a queda o rearmam
local fullNoticed = false
local shownPercent = 0

local slots = Config.Inventory.slots

-- Frutas do servidor mais as que a tela ja mostrou como recolhidas
local function shownFruits(current: Remotes.RunState): Fruits.Counts
	local counts = table.clone(current.fruits)
	for kind, amount in FruitsView.unconfirmedCounts() do
		for _ = 1, amount do
			Fruits.take(Config.Fruits.kinds, counts, kind, slots)
		end
	end
	return counts
end

local callbacks: FruitsView.Callbacks = {
	wouldTake = function(kind)
		if state == nil then
			return false
		end
		local taken = Fruits.take(Config.Fruits.kinds, shownFruits(state), kind, slots)
		return taken
	end,
	onTaken = function(kind)
		Sounds.pickup(kind)
	end,
}

CameraShake.start()
Hud.start(CameraShake.isEnabled, CameraShake.setEnabled)
Sounds.start()
SpawnCamera.start()
local map = ClientMap.load()
ClimbView.start(map)
GuideView.start(map)
CeilingView.start(map)
ShotShow.start(map)

local function playerPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- De lado, a camera bateria na mureta e entraria no personagem
SlideRide.start(map, function(look, up)
	BlastCamera.turnTo(playerPosition, look, up)
end)

local function onShot(shot: Remotes.ShotResult)
	ClimbView.reset()
	GuideView.setActive(false)
	ShotShow.play(shot, playerPosition, function()
		shownPercent = shot.percent
		local percent = Progression.shownPercent(shot.percent)
		Hud.notify(TextFormat.fill(Texts.Notices.blast, { porcentagem = percent }))
	end, function(seconds)
		Hud.notify(TextFormat.fill(Texts.Notices.countdown, { segundos = seconds }))
	end)
end

local function onLaunch(player: Player, target: CFrame, seconds: number)
	Sounds.flight()
	LaunchFlight.play(player, target, seconds)
	if player == Players.LocalPlayer then
		ShotShow.finish(playerPosition, target.LookVector)
	end
end

local function onArrived()
	-- No toque, a camera gira sozinha durante o voo: mostra de novo o bloco de recomeco
	local character = Players.LocalPlayer.Character
	if character then
		BlastCamera.turnTo(playerPosition, character:GetPivot().LookVector, Vector3.yAxis)
	end
	Hud.notify(Texts.Notices.finished)
	task.wait(Config.PickupFeedback.noticeSeconds)
	if state and state.percent >= 100 then
		Hud.notify(Texts.Notices.restart, math.huge)
	end
end

local function onRestarted()
	shownPercent = 0
	CeilingView.show(0)
	ClimbView.reset()
	Hud.clearNotice()
end

Remotes.floorUpdate().OnClientEvent:Connect(function(update: Remotes.FloorUpdate)
	-- O estado vem antes: a mesma mensagem confirma as coletas que ele ja conta
	state = update.state or state
	for _, id in update.collected do
		FruitsView.confirm(id, callbacks)
	end
	if update.restarted then
		-- As frutas do novo comeco vem nesta mesma mensagem
		FruitsView.clear()
	end
	for _, item in update.spawned do
		FruitsView.add(item.id, item.position, item.kind)
	end
	if update.lost then
		Hud.notify(TextFormat.fill(Texts.Notices.loadLost, { quantidade = update.lost }))
	end
	if update.returned then
		task.spawn(SpawnCamera.reframe)
	end
	if update.finalBlast then
		local isOwner = update.finalBlast.owner == Players.LocalPlayer
		ShotShow.finalBlast(isOwner)
		if isOwner then
			Hud.clearNotice()
		end
	end
	if update.launch then
		local launch = update.launch
		onLaunch(launch.player, launch.target, launch.seconds)
	end
	if update.arrived then
		task.spawn(onArrived)
	end
	if update.restarted then
		onRestarted()
	end
	if update.otherShot then
		task.spawn(ShotShow.playForOther, update.otherShot)
	end
	if update.shot then
		task.spawn(onShot, update.shot)
	end
end)

-- Avisa no instante em que enche
local function watchInventory(shown: Fruits.Counts)
	local count = Fruits.count(shown)
	if count >= slots and not fullNoticed then
		fullNoticed = true
		Hud.notify(Texts.Notices.inventoryFull)
		GuideView.setActive(true)
	elseif count == 0 and fullNoticed then
		fullNoticed = false
		GuideView.setActive(false)
	end
end

RunService.RenderStepped:Connect(function(deltaTime)
	if state then
		local position = playerPosition()
		-- Com o andar concluido o servidor nao aceita mais coleta nem degrau
		local isPlaying = state.percent < 100
		FruitsView.update(deltaTime, if isPlaying then position else nil, callbacks)
		if position and isPlaying then
			ClimbView.update(position)
			GuideView.update(position)
		end
		local shown = shownFruits(state)
		watchInventory(shown)
		Hud.show(state, shown, shownPercent)
	end
	Hud.update()
end)

print("[Cliente] pronto")
