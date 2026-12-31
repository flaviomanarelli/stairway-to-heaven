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
local DepositShow = require(script.DepositShow)
local ExplosivesView = require(script.ExplosivesView)
local GuideView = require(script.GuideView)
local Hud = require(script.Hud)
local LaunchFlight = require(script.LaunchFlight)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local SlideRide = require(script.SlideRide)
local Sounds = require(script.Sounds)
local SpawnCamera = require(script.SpawnCamera)
local TextFormat = require(ReplicatedStorage.Shared.Logic.TextFormat)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local state: Remotes.RunState? = nil
local wasFull = false
local shownPercent = 0

local function shownLoad(current: Remotes.RunState): number
	return math.min(current.load + ExplosivesView.unconfirmedCount(), current.backpack)
end

local callbacks: ExplosivesView.Callbacks = {
	hasRoom = function()
		return state ~= nil and shownLoad(state) < state.backpack
	end,
	onTaken = function()
		Sounds.pickup()
		Hud.pulseBackpack()
	end,
	onFull = function()
		Hud.notify(Texts.Notices.backpackFull)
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
DepositShow.start(map)

local function playerPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else nil
end

-- De lado, a camera bateria na mureta e entraria no personagem
SlideRide.start(map, function(look, up)
	BlastCamera.turnTo(playerPosition, look, up)
end)

local function onDeposit(deposit: Remotes.DepositResult)
	ClimbView.reset()
	GuideView.setActive(false)
	DepositShow.play(deposit, playerPosition, function()
		shownPercent = deposit.percent
		local percent = math.floor(deposit.percent)
		Hud.notify(TextFormat.fill(Texts.Notices.blast, { porcentagem = percent }))
	end, function(seconds)
		Hud.notify(TextFormat.fill(Texts.Notices.countdown, { segundos = seconds }))
	end)
end

local function onLaunch(player: Player, target: CFrame, seconds: number)
	Sounds.flight()
	LaunchFlight.play(player, target, seconds)
	if player == Players.LocalPlayer then
		DepositShow.finish(playerPosition, target.LookVector)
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
		ExplosivesView.confirm(id, callbacks)
	end
	for _, item in update.spawned do
		ExplosivesView.add(item.id, item.position)
	end
	if update.lost then
		Hud.notify(TextFormat.fill(Texts.Notices.loadLost, { quantidade = update.lost }))
	end
	if update.returned then
		task.spawn(SpawnCamera.reframe)
	end
	if update.finalBlast then
		local isOwner = update.finalBlast.owner == Players.LocalPlayer
		DepositShow.finalBlast(isOwner)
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
	if update.otherBlast then
		task.spawn(DepositShow.playForOther, update.otherBlast)
	end
	if update.deposit then
		task.spawn(onDeposit, update.deposit)
	end
end)

-- Avisa no instante em que enche, sem esperar o jogador encostar em outro explosivo
local function watchBackpack(current: Remotes.RunState)
	local load = shownLoad(current)
	local isFull = load >= current.backpack
	if isFull and not wasFull then
		Hud.notify(Texts.Notices.backpackFull)
		GuideView.setActive(true)
	elseif load == 0 and GuideView.isActive() then
		GuideView.setActive(false)
	end
	wasFull = isFull
end

RunService.RenderStepped:Connect(function(deltaTime)
	if state then
		local position = playerPosition()
		-- Com o andar concluido o servidor nao aceita mais coleta nem degrau
		local isPlaying = state.percent < 100
		ExplosivesView.update(deltaTime, if isPlaying then position else nil, callbacks)
		if position and isPlaying then
			ClimbView.update(position)
			GuideView.update(position)
		end
		watchBackpack(state)
		Hud.show(state, shownLoad(state), shownPercent)
	end
	Hud.update()
end)

print("[Cliente] pronto")
