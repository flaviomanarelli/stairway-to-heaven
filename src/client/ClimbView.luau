--!strict
-- Acende na hora o degrau que rende forca. A forca em si vem do servidor.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ClientMap = require(script.Parent.ClientMap)
local Climb = require(ReplicatedStorage.Shared.Logic.Climb)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local Sounds = require(script.Parent.Sounds)

local ClimbView = {}

local rules = Config.StepFeedback
local map: ClientMap.ClientMap
local originalColors: { Color3 } = {}
local highest = 0

function ClimbView.start(clientMap: ClientMap.ClientMap)
	map = clientMap
	for _, step in map.steps do
		table.insert(originalColors, step.Color)
	end
end

local function light(index: number)
	local step = map.steps[index]
	local progress = index / #map.steps
	local hue = rules.bottomHue + (rules.topHue - rules.bottomHue) * progress
	step.Color = Color3.fromHSV(hue, rules.saturation, rules.flashValue)
	step.Material = Enum.Material.Neon
	local info = TweenInfo.new(rules.lightSeconds)
	local lit = Color3.fromHSV(hue, rules.saturation, rules.litValue)
	TweenService:Create(step, info, { Color = lit }):Play()
end

function ClimbView.update(position: Vector3)
	local step =
		Climb.stepAt(map.stepBoxes, position.X, position.Y, position.Z, Config.Climb.maxHeight)
	local gained = Climb.newSteps(highest, step, #map.steps, Config.Climb.startWithinSteps)
	if gained == 0 then
		return
	end
	for index = highest + 1, step do
		light(index)
	end
	highest = step
	Sounds.step(step / #map.steps)
end

-- Depois do deposito os degraus voltam a valer, entao apagam
function ClimbView.reset()
	highest = 0
	for index, step in map.steps do
		step.Material = Enum.Material.SmoothPlastic
		local info = TweenInfo.new(rules.lightSeconds)
		TweenService:Create(step, info, { Color = originalColors[index] }):Play()
	end
end

return ClimbView
