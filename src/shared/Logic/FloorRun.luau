--!strict
-- Estado de um jogador e as acoes do ciclo. So o servidor deve chamar as acoes.
local Progression = require("./Progression")

local FloorRun = {}
FloorRun.__index = FloorRun

export type FloorRules = { read goal: number, read stepCount: number, read strengthPerStep: number }
export type Rules = {
	read Speed: Progression.SpeedRules,
	read Backpack: Progression.BackpackRules,
	read Climb: { read startWithinSteps: number },
	read Ceiling: { read stages: { number } },
	read Floors: { FloorRules },
}
export type Deposit = {
	amount: number,
	percent: number,
	crossedStages: { number },
	finished: boolean,
}
type Data = {
	rules: Rules,
	floor: number,
	highestFloor: number,
	collected: number,
	strength: number,
	load: number,
	deposited: number,
	highestStep: number,
}
export type FloorRun = typeof(setmetatable({} :: Data, FloorRun))

function FloorRun.new(rules: Rules): FloorRun
	local data: Data = {
		rules = rules,
		floor = 1,
		highestFloor = 1,
		collected = 0,
		strength = 0,
		load = 0,
		deposited = 0,
		highestStep = 0,
	}
	return setmetatable(data, FloorRun)
end

function FloorRun.speed(self: FloorRun): number
	return Progression.speed(self.rules.Speed, self.collected)
end

function FloorRun.backpack(self: FloorRun): number
	return Progression.backpack(self.rules.Backpack, self.strength)
end

function FloorRun.isFinished(self: FloorRun): boolean
	return self.floor < self.highestFloor
end

function FloorRun.percent(self: FloorRun): number
	if self:isFinished() then
		return 100
	end
	return Progression.percent(self.deposited, self.rules.Floors[self.floor].goal)
end

-- Devolve falso com a mochila cheia: o explosivo continua no chao.
function FloorRun.collect(self: FloorRun): boolean
	if self.load >= self:backpack() then
		return false
	end
	self.load += 1
	self.collected += 1
	return true
end

-- Devolve a forca ganha. Conta tambem os degraus pulados entre duas leituras do servidor.
-- A subida so comeca pelos primeiros degraus: quem acabou de depositar esta no topo, e pisar
-- no ultimo degrau nao pode render a escada inteira.
function FloorRun.stepOn(self: FloorRun, step: number): number
	local floorRules = self.rules.Floors[self.floor]
	if step <= self.highestStep or step > floorRules.stepCount then
		return 0
	end
	if self.highestStep == 0 and step > self.rules.Climb.startWithinSteps then
		return 0
	end
	local gained = (step - self.highestStep) * floorRules.strengthPerStep
	self.highestStep = step
	self.strength += gained
	return gained
end

-- Entrega a carga toda. Devolve nil quando nao ha carga ou o andar ja foi concluido.
-- Em 100%, libera o proximo andar e zera o deposito na mesma acao.
function FloorRun.deposit(self: FloorRun): Deposit?
	if self.load == 0 or self:isFinished() then
		return nil
	end
	local goal = self.rules.Floors[self.floor].goal
	local before = self:percent()
	local amount = self.load
	self.load = 0
	self.highestStep = 0
	self.deposited = math.min(self.deposited + amount, goal)

	local after = self:percent()
	local finished = self.deposited >= goal
	if finished then
		self.highestFloor = self.floor + 1
		self.deposited = 0
	end
	return {
		amount = amount,
		percent = after,
		crossedStages = Progression.crossedStages(self.rules.Ceiling.stages, before, after),
		finished = finished,
	}
end

-- Cair do predio ou resetar. Devolve a carga perdida; o resto fica.
function FloorRun.fall(self: FloorRun): number
	local lost = self.load
	self.load = 0
	return lost
end

function FloorRun.restart(self: FloorRun)
	self.floor = 1
	self.highestFloor = 1
	self.collected = 0
	self.strength = 0
	self.load = 0
	self.deposited = 0
	self.highestStep = 0
end

return FloorRun
