--!strict
-- Estado de um jogador e as acoes do ciclo. So o servidor deve chamar as acoes.
local Climb = require("./Climb")
local Fruits = require("./Fruits")
local Progression = require("./Progression")

local FloorRun = {}
FloorRun.__index = FloorRun

export type FloorRules = { read goal: number, read stepCount: number, read strengthPerStep: number }
export type Rules = {
	read Inventory: { read slots: number },
	read Strength: { read initial: number },
	read Fruits: { read kinds: { Fruits.Kind } },
	read Climb: { read startWithinSteps: number },
	read Ceiling: { read stages: { number } },
	read Floors: { FloorRules },
}
export type Shot = {
	fruits: Fruits.Counts,
	-- Energia inteira do disparo, mesmo a que passou da meta
	energy: number,
	percent: number,
	-- Parte da meta que este disparo cumpriu
	gainedPercent: number,
	crossedStages: { number },
	finished: boolean,
}
type Data = {
	rules: Rules,
	floor: number,
	highestFloor: number,
	strength: number,
	fruits: Fruits.Counts,
	delivered: number,
	highestStep: number,
}
export type FloorRun = typeof(setmetatable({} :: Data, FloorRun))

local function initialData(rules: Rules): Data
	return {
		rules = rules,
		floor = 1,
		highestFloor = 1,
		strength = rules.Strength.initial,
		fruits = Fruits.empty(rules.Fruits.kinds),
		delivered = 0,
		highestStep = 0,
	}
end

function FloorRun.new(rules: Rules): FloorRun
	return setmetatable(initialData(rules), FloorRun)
end

function FloorRun.load(self: FloorRun): number
	return Fruits.load(self.rules.Fruits.kinds, self.fruits)
end

function FloorRun.isFull(self: FloorRun): boolean
	return Fruits.count(self.fruits) >= self.rules.Inventory.slots
end

function FloorRun.isFinished(self: FloorRun): boolean
	return self.floor < self.highestFloor
end

function FloorRun.percent(self: FloorRun): number
	if self:isFinished() then
		return 100
	end
	return Progression.percent(self.delivered, self.rules.Floors[self.floor].goal)
end

-- Saber antes, sem recolher, se a fruta entraria
function FloorRun.wouldTake(self: FloorRun, kind: number): boolean
	local taken = Fruits.take(
		self.rules.Fruits.kinds,
		table.clone(self.fruits),
		kind,
		self.rules.Inventory.slots
	)
	return taken
end

-- Devolve falso quando a fruta nao entra: o inventario esta cheio de iguais ou melhores.
function FloorRun.collect(self: FloorRun, kind: number): boolean
	local taken =
		Fruits.take(self.rules.Fruits.kinds, self.fruits, kind, self.rules.Inventory.slots)
	return taken
end

-- Devolve a forca ganha
function FloorRun.stepOn(self: FloorRun, step: number): number
	local floorRules = self.rules.Floors[self.floor]
	local startWithin = self.rules.Climb.startWithinSteps
	local steps = Climb.newSteps(self.highestStep, step, floorRules.stepCount, startWithin)
	if steps == 0 then
		return 0
	end
	local gained = steps * floorRules.strengthPerStep
	self.highestStep = step
	self.strength += gained
	return gained
end

-- Dispara todas as frutas. Devolve nil quando nao ha fruta ou o andar ja foi concluido.
-- Em 100%, libera o proximo andar e zera a energia na mesma acao.
function FloorRun.shoot(self: FloorRun): Shot?
	if Fruits.count(self.fruits) == 0 or self:isFinished() then
		return nil
	end
	local goal = self.rules.Floors[self.floor].goal
	local before = self:percent()
	local fruits = self.fruits
	local energy = Progression.energy(self:load(), self.strength)
	self.fruits = Fruits.empty(self.rules.Fruits.kinds)
	self.highestStep = 0
	self.delivered = math.min(self.delivered + energy, goal)

	local after = self:percent()
	local finished = self.delivered >= goal
	if finished then
		self.highestFloor = self.floor + 1
		self.delivered = 0
	end
	return {
		fruits = fruits,
		energy = energy,
		percent = after,
		gainedPercent = after - before,
		crossedStages = Progression.crossedStages(self.rules.Ceiling.stages, before, after),
		finished = finished,
	}
end

-- Cair do predio ou resetar. Devolve quantas frutas se perderam; o resto fica.
function FloorRun.fall(self: FloorRun): number
	local lost = Fruits.count(self.fruits)
	self.fruits = Fruits.empty(self.rules.Fruits.kinds)
	return lost
end

function FloorRun.restart(self: FloorRun)
	local fresh = initialData(self.rules)
	self.floor = fresh.floor
	self.highestFloor = fresh.highestFloor
	self.strength = fresh.strength
	self.fruits = fresh.fruits
	self.delivered = fresh.delivered
	self.highestStep = fresh.highestStep
end

return FloorRun
