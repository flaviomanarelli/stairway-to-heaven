--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ExplosivesView = require(script.ExplosivesView)
local Hud = require(script.Hud)
local PickupSound = require(script.PickupSound)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local SpawnCamera = require(script.SpawnCamera)
local Texts = require(ReplicatedStorage.Shared.Data.Texts)

local state: Remotes.RunState? = nil

local function shownLoad(current: Remotes.RunState): number
	return math.min(current.load + ExplosivesView.unconfirmedCount(), current.backpack)
end

local callbacks: ExplosivesView.Callbacks = {
	hasRoom = function()
		return state ~= nil and shownLoad(state) < state.backpack
	end,
	onTaken = function()
		PickupSound.play()
		Hud.pulseBackpack()
	end,
	onFull = function()
		Hud.notify(Texts.Notices.backpackFull)
	end,
}

Hud.start()
PickupSound.start()
SpawnCamera.start()

Remotes.floorUpdate().OnClientEvent:Connect(function(update: Remotes.FloorUpdate)
	-- O estado vem antes: a mesma mensagem confirma as coletas que ele ja conta
	state = update.state or state
	for _, id in update.collected do
		ExplosivesView.confirm(id, callbacks)
	end
	for _, item in update.spawned do
		ExplosivesView.add(item.id, item.position)
	end
end)

local function playerPosition(): Vector3?
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else nil
end

RunService.RenderStepped:Connect(function(deltaTime)
	if state then
		ExplosivesView.update(deltaTime, playerPosition(), callbacks)
		Hud.show(state, shownLoad(state))
	end
	Hud.update()
end)

print("[Cliente] pronto")
