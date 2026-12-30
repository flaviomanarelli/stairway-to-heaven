--!strict
-- O melhor momento da viagem: a carga sobe, explode e o teto muda de estagio logo em seguida.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlastCamera = require(script.Parent.BlastCamera)
local CameraShake = require(script.Parent.CameraShake)
local CeilingView = require(script.Parent.CeilingView)
local ClientMap = require(script.Parent.ClientMap)
local Config = require(ReplicatedStorage.Shared.Data.Config)
local Effects = require(script.Parent.Effects)
local Progression = require(ReplicatedStorage.Shared.Logic.Progression)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local Sounds = require(script.Parent.Sounds)

local DepositShow = {}

local rules = Config.Blast
local map: ClientMap.ClientMap
local ceilingCenter = Vector3.zero
local running = 0

function DepositShow.start(clientMap: ClientMap.ClientMap)
	map = clientMap
	local slab = map.ceiling:WaitForChild("Stage0"):WaitForChild("Slab") :: BasePart
	ceilingCenter = slab.Position - Vector3.yAxis * (slab.Size.Y / 2 + 1)
end

function DepositShow.isRunning(): boolean
	return running > 0
end

-- `onBlast` avisa a interface no instante da explosao
function DepositShow.play(
	deposit: Remotes.DepositResult,
	getPosition: () -> Vector3?,
	onBlast: () -> ()
)
	running += 1
	local scale = Progression.blastScale(rules, deposit.amount)
	local from = map.detonator.Position + Vector3.yAxis * 2
	local eye = from:Lerp(ceilingCenter, Config.BlastCamera.towardCeiling)
	eye = Vector3.new(eye.X, ceilingCenter.Y - Config.BlastCamera.belowCeiling, eye.Z)
	BlastCamera.show(eye, ceilingCenter, getPosition() or from)

	Sounds.launch()
	Effects.launch(from, ceilingCenter, rules.launchSeconds, rules.launchCount)
	task.wait(rules.launchSeconds)

	Effects.blast(ceilingCenter, scale)
	Effects.chunks(ceilingCenter, math.ceil(rules.chunkCount * scale))
	Sounds.blast(scale, 1)
	CameraShake.shake(rules.shakeDegrees * scale, rules.shakeSeconds)
	onBlast()
	task.wait(rules.beforeStageSeconds)

	for _, stage in deposit.crossedStages do
		CeilingView.show(stage)
		Effects.chunks(ceilingCenter, rules.chunkCount)
		Sounds.crack()
		CameraShake.shake(rules.stageShakeDegrees, rules.stageShakeSeconds)
		task.wait(Config.Ceiling.stageSeconds)
	end
	task.wait(rules.admireSeconds)
	running -= 1
	if running == 0 then
		BlastCamera.hide(getPosition)
	end
end

-- Explosao de outro jogador: menor, mais baixa, sem tremor e sem mexer na camera
function DepositShow.playForOther(amount: number)
	local scale = Progression.blastScale(rules, amount)
	Effects.blast(ceilingCenter, scale * rules.otherScale)
	Sounds.blast(scale, rules.otherVolume)
end

return DepositShow
