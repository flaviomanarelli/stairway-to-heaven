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
local final = Config.FinalBlast
local map: ClientMap.ClientMap
local ceilingCenter = Vector3.zero
local running = 0
-- Contagem em andamento; a explosao final chega do servidor
local counting = false

function DepositShow.start(clientMap: ClientMap.ClientMap)
	map = clientMap
	local slab = map.ceiling:WaitForChild("Stage0"):WaitForChild("Slab") :: BasePart
	ceilingCenter = slab.Position - Vector3.yAxis * (slab.Size.Y / 2 + 1)
end

function DepositShow.isRunning(): boolean
	return running > 0
end

local function countDown(onCount: (number) -> ())
	counting = true
	local total = Config.Ceiling.countdownSeconds
	for index = 0, total - 1 do
		if not counting then
			return
		end
		onCount(total - index)
		Sounds.tick(index)
		local strength = final.countdownShakeDegrees * (index + 1)
		CameraShake.shake(strength, final.countdownShakeSeconds)
		task.wait(1)
	end
end

-- `onBlast` e `onCount` avisam a interface no instante da explosao e a cada segundo da contagem
function DepositShow.play(
	deposit: Remotes.DepositResult,
	getPosition: () -> Vector3?,
	onBlast: () -> (),
	onCount: (number) -> ()
)
	running += 1
	local scale = Progression.blastScale(rules, deposit.amount)
	local from = map.detonator.Position + Vector3.yAxis * 2
	local eye = from:Lerp(ceilingCenter, Config.BlastCamera.towardCeiling)
	eye = Vector3.new(eye.X, ceilingCenter.Y - Config.BlastCamera.belowCeiling, eye.Z)
	-- A camera so sai do jogador quando ha mudanca de estagio para ver
	if #deposit.crossedStages > 0 then
		BlastCamera.show(eye, ceilingCenter, getPosition() or from)
	end

	Sounds.launch()
	Effects.launch(from, ceilingCenter, rules.launchSeconds, rules.launchCount)
	task.wait(rules.launchSeconds)

	Effects.blast(ceilingCenter, scale)
	Effects.chunks(ceilingCenter, math.ceil(rules.chunkCount * scale), rules.chunkSpread)
	Sounds.blast(scale, 1)
	CameraShake.shake(rules.shakeDegrees * scale, rules.shakeSeconds)
	onBlast()
	task.wait(rules.beforeStageSeconds)

	for _, stage in deposit.crossedStages do
		-- 100% e a propria explosao final, depois da contagem
		if stage >= 100 then
			break
		end
		CeilingView.show(stage)
		Effects.chunks(ceilingCenter, rules.chunkCount, rules.chunkSpread)
		Sounds.crack()
		CameraShake.shake(rules.stageShakeDegrees, rules.stageShakeSeconds)
		task.wait(Config.Ceiling.stageSeconds)
	end
	if deposit.finished then
		countDown(onCount)
		return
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

-- Explosao final, inteira para todos. So o teto de quem a causou some.
function DepositShow.finalBlast(isOwner: boolean)
	if isOwner then
		counting = false
		CeilingView.show(100)
	end
	Effects.finalBlast(ceilingCenter)
	Sounds.finalBlast()
	CameraShake.shake(final.shakeDegrees, final.shakeSeconds)
end

-- A camera volta ao jogador no lancamento e o segue no voo, virada para onde ele vai pousar olhando
function DepositShow.finish(getPosition: () -> Vector3?, look: Vector3)
	running = 0
	counting = false
	BlastCamera.turnTo(getPosition, look, Vector3.yAxis)
	BlastCamera.hide(getPosition)
end

return DepositShow
