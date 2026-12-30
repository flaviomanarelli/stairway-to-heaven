local Config = require("../src/shared/Data/Config")
local FloorRun = require("../src/shared/Logic/FloorRun")

local function collectMany(run: any, amount: number)
	for _ = 1, amount do
		assert(run:collect(), "a mochila encheu antes da hora")
	end
end

local function climb(run: any)
	for step = 1, 50 do
		run:stepOn(step)
	end
end

local function finish(run: any)
	while not run:isFinished() do
		run:collect()
		run:deposit()
	end
end

return {
	["mochila cheia recusa e nao aumenta a velocidade"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, 25)
		local speed = run:speed()
		assert(not run:collect())
		assert(run.load == 25 and run.collected == 25 and run:speed() == speed)
	end,
	["cada degrau vale uma vez e so para cima"] = function()
		local run = FloorRun.new(Config)
		assert(run:stepOn(1) == 1)
		assert(run:stepOn(1) == 0, "parar ou pular no mesmo degrau rendeu")
		assert(run:stepOn(2) == 1)
		assert(run:stepOn(1) == 0, "descer rendeu")
		assert(run:stepOn(2) == 0, "subir de novo sem depositar rendeu")
		assert(run.strength == 2)
	end,
	["degraus pulados entre leituras contam"] = function()
		local run = FloorRun.new(Config)
		run:stepOn(2)
		run:stepOn(5)
		assert(run.strength == 5)
	end,
	["a subida so comeca pelos primeiros degraus"] = function()
		local run = FloorRun.new(Config)
		assert(run:stepOn(50) == 0)
		assert(run:stepOn(4) == 0)
		assert(run:stepOn(3) == 3)
	end,
	["degrau que nao existe nao rende"] = function()
		local run = FloorRun.new(Config)
		climb(run)
		assert(run:stepOn(51) == 0 and run:stepOn(0) == 0 and run:stepOn(-1) == 0)
		assert(run.strength == 50)
	end,
	["deposito rearma os degraus, sem premiar quem esta no topo"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, 1)
		climb(run)
		assert(run:deposit())
		assert(run:stepOn(50) == 0)
		climb(run)
		assert(run.strength == 100)
	end,
	["deposito vazio nao faz nada nem rearma degraus"] = function()
		local run = FloorRun.new(Config)
		climb(run)
		assert(run:deposit() == nil)
		climb(run)
		assert(run.strength == 50 and run:percent() == 0)
	end,
	["partida perfeita termina em 25, 39 e 36"] = function()
		local run = FloorRun.new(Config)
		local percents = {}
		for _, amount in { 25, 39, 36 } do
			collectMany(run, amount)
			climb(run)
			local result = run:deposit()
			assert(result and result.amount == amount and run.load == 0)
			table.insert(percents, result.percent)
		end
		assert(table.concat(percents, ",") == "25,64,100")
		assert(run:isFinished())
	end,
	["100% libera o andar e zera o deposito juntos, uma vez"] = function()
		local run = FloorRun.new(Config)
		local finishes = 0
		for _ = 1, 150 do
			run:collect()
			local result = run:deposit()
			if result and result.finished then
				finishes += 1
				assert(run.highestFloor == 2 and run.deposited == 0)
			end
		end
		assert(finishes == 1 and run.highestFloor == 2 and run:percent() == 100)
	end,
	["excesso nao passa da meta"] = function()
		local run = FloorRun.new(Config)
		for _, amount in { 25, 25, 25, 24 } do
			collectMany(run, amount)
			run:deposit()
		end
		collectMany(run, 25)
		local result = run:deposit()
		assert(result and result.percent == 100 and result.finished and run.load == 0)
	end,
	["andar concluido nao aceita carga"] = function()
		local run = FloorRun.new(Config)
		finish(run)
		run:collect()
		assert(run:deposit() == nil and run.load == 1)
	end,
	["cair perde so a carga"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, 25)
		climb(run)
		run:deposit()
		collectMany(run, 10)
		local speed = run:speed()
		assert(run:fall() == 10)
		assert(run.load == 0 and run.strength == 50 and run:percent() == 25)
		assert(run:speed() == speed)
	end,
	["cair depois de concluir nao desfaz o andar"] = function()
		local run = FloorRun.new(Config)
		finish(run)
		run:fall()
		assert(run:isFinished() and run.highestFloor == 2)
	end,
	["recomecar volta tudo ao inicio"] = function()
		local run = FloorRun.new(Config)
		climb(run)
		finish(run)
		run:restart()
		for key, value in FloorRun.new(Config) :: any do
			assert((run :: any)[key] == value, `{key} nao voltou ao inicio`)
		end
		assert(run:speed() == 16 and run:backpack() == 25 and run:percent() == 0)
	end,
	["dois jogadores nao se misturam"] = function()
		local first, second = FloorRun.new(Config), FloorRun.new(Config)
		collectMany(first, 5)
		climb(first)
		first:deposit()
		assert(second.collected == 0 and second.strength == 0 and second.deposited == 0)
	end,
}
