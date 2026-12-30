--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Data.Config)
local FloorMap = require(script.FloorMap)
local RateLimiter = require(ReplicatedStorage.Shared.Logic.RateLimiter)

-- Passe este limitador aos sistemas que recebem RemoteEvents.
local requests = RateLimiter.new(Config.RequestLimit.maxRequests, Config.RequestLimit.windowSeconds)

Players.PlayerRemoving:Connect(function(player)
	requests:forget(player.UserId)
end)

local map = FloorMap.load()
print(`[Servidor] mapa valido, com {#map.steps} degraus`)

print("[Servidor] pronto")
