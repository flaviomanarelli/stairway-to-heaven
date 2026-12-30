--!strict
local FloorMap = require(script.FloorMap)
local FloorService = require(script.FloorService)

local map = FloorMap.load()
print(`[Servidor] mapa valido, com {#map.steps} degraus`)

FloorService.start(map)
print("[Servidor] pronto")
