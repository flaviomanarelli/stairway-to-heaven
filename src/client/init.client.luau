--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local CameraShake = require(script.CameraShake)
local CeilingView = require(script.CeilingView)
local ClientMap = require(script.ClientMap)
local ClimbView = require(script.ClimbView)
local DepositShow = require(script.DepositShow)
local ExplosivesView = require(script.ExplosivesView)
local GuideView = require(script.GuideView)
local Hud = require(script.Hud)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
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

local function onDeposit(deposit: Remotes.DepositResult)
	ClimbView.reset()
	GuideView.setActive(false)
	DepositShow.play(deposit, playerPosition, function()
		shownPercent = deposit.percent
		local percent = math.floor(deposit.percent)
		Hud.notify(TextFormat.fill(Texts.Notices.blast, { porcentagem = percent }))
	end)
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
		ExplosivesView.update(deltaTime, position, callbacks)
		if position then
			ClimbView.update(position)
			GuideView.update(position)
		end
		watchBackpack(state)
		Hud.show(state, shownLoad(state), shownPercent)
	end
	Hud.update()
end)

print("[Cliente] pronto")
