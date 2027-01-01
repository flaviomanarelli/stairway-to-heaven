local Config = require("../src/shared/Data/Config")
local FloorRun = require("../src/shared/Logic/FloorRun")

-- Recolhe tantas macas, bananas e melancias
local function collectMany(run: any, counts: { number })
	for kind, amount in counts do
		for _ = 1, amount do
			assert(run:collect(kind), "o inventario encheu antes da hora")
		end
	end
end

local function climb(run: any)
	for step = 1, 50 do
		run:stepOn(step)
	end
end

local function finish(run: any)
	while not run:isFinished() do
		run:collect(3)
		run:shoot()
	end
end

return {
	["cheio, a melhor entra no lugar da pior, e a igual ou pior e ignorada"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, { 9, 5, 1 })
		assert(run:isFull() and run:load() == 34)
		assert(not run:wouldTake(1) and not run:collect(1))
		assert(table.concat(run.fruits, ",") == "9,5,1")
		assert(run:wouldTake(3) and table.concat(run.fruits, ",") == "9,5,1", "consultar mudou")
		assert(run:collect(3) and table.concat(run.fruits, ",") == "8,5,2")
		assert(run:collect(2) and table.concat(run.fruits, ",") == "7,6,2")
		assert(run:isFull() and run:load() == 45)
	end,
	["energia e carga vezes forca"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, { 9, 5, 1 })
		climb(run)
		local shot = run:shoot()
		assert(shot and shot.energy == 5100 and table.concat(shot.fruits, ",") == "9,5,1")
		assert(run:load() == 0 and not run:isFull())
	end,
	["forca comeca em 100 e ganha 50 por subida"] = function()
		local run = FloorRun.new(Config)
		assert(run.strength == 100)
		for index = 1, 3 do
			run:collect(1)
			climb(run)
			assert(run.strength == 100 + 50 * index)
			run:shoot()
		end
	end,
	["cada degrau vale uma vez e so para cima"] = function()
		local run = FloorRun.new(Config)
		assert(run:stepOn(1) == 1)
		assert(run:stepOn(1) == 0, "parar ou pular no mesmo degrau rendeu")
		assert(run:stepOn(2) == 1)
		assert(run:stepOn(1) == 0, "descer rendeu")
		assert(run:stepOn(2) == 0, "subir de novo sem disparar rendeu")
		assert(run.strength == 102)
	end,
	["degraus pulados entre leituras contam"] = function()
		local run = FloorRun.new(Config)
		run:stepOn(2)
		run:stepOn(5)
		assert(run.strength == 105)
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
		assert(run.strength == 150)
	end,
	["disparo rearma os degraus, sem premiar quem esta no topo"] = function()
		local run = FloorRun.new(Config)
		run:collect(1)
		climb(run)
		assert(run:shoot())
		assert(run:stepOn(50) == 0)
		climb(run)
		assert(run.strength == 200)
	end,
	["disparo vazio nao faz nada nem rearma degraus"] = function()
		local run = FloorRun.new(Config)
		climb(run)
		assert(run:shoot() == nil)
		climb(run)
		assert(run.strength == 150 and run:percent() == 0)
	end,
	["tres cargas de 34 quebram o teto do andar 1"] = function()
		local run = FloorRun.new(Config)
		local energies, stages = {}, {}
		for _ = 1, 3 do
			collectMany(run, { 9, 5, 1 })
			climb(run)
			local shot = run:shoot()
			assert(shot)
			table.insert(energies, shot.energy)
			table.insert(stages, table.concat(shot.crossedStages, "+"))
		end
		assert(table.concat(energies, ",") == "5100,6800,8500")
		assert(table.concat(stages, ",") == "20,50,75+100", table.concat(stages, ","))
		assert(run:isFinished())
	end,
	["o primeiro disparo racha o teto mesmo abaixo de 20%, e so uma vez"] = function()
		local run = FloorRun.new(Config)
		run:collect(1)
		local first = run:shoot()
		assert(first and first.percent < 20 and table.concat(first.crossedStages, ",") == "20")
		collectMany(run, { 5, 9, 0 })
		local second = run:shoot()
		assert(second and second.percent < 20 and #second.crossedStages == 0)
		collectMany(run, { 5, 10, 0 })
		local third = run:shoot()
		assert(third and third.percent > 20 and #third.crossedStages == 0, "repetiu rachaduras")
	end,
	["100% libera o andar e zera a energia juntos, uma vez"] = function()
		local run = FloorRun.new(Config)
		local finishes = 0
		for _ = 1, 50 do
			run:collect(3)
			local shot = run:shoot()
			if shot and shot.finished then
				finishes += 1
				assert(run.highestFloor == 2 and run.delivered == 0)
			end
		end
		assert(finishes == 1 and run.highestFloor == 2 and run:percent() == 100)
	end,
	["o excesso se perde, mas a energia mostrada e inteira"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, { 0, 0, 15 })
		climb(run)
		local shot = run:shoot()
		assert(shot and shot.energy == 22500 and shot.percent == 100 and shot.finished)
		assert(run.delivered == 0)
	end,
	["andar concluido nao aceita disparo"] = function()
		local run = FloorRun.new(Config)
		finish(run)
		run:collect(1)
		assert(run:shoot() == nil and run:load() == 1)
	end,
	["cair perde so as frutas"] = function()
		local run = FloorRun.new(Config)
		collectMany(run, { 9, 5, 1 })
		climb(run)
		run:shoot()
		local percent = run:percent()
		collectMany(run, { 7, 2, 1 })
		assert(run:fall() == 10)
		assert(run:load() == 0 and run.strength == 150 and run:percent() == percent)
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
		run:collect(2)
		run:restart()
		for key, value in FloorRun.new(Config) :: any do
			if key == "fruits" then
				assert(table.concat(run.fruits, ",") == "0,0,0")
			else
				assert((run :: any)[key] == value, `{key} nao voltou ao inicio`)
			end
		end
		assert(run:percent() == 0)
	end,
	["dois jogadores nao se misturam"] = function()
		local first, second = FloorRun.new(Config), FloorRun.new(Config)
		collectMany(first, { 5, 0, 0 })
		assert(second:load() == 0)
		climb(first)
		first:shoot()
		assert(second.strength == 100 and second.delivered == 0)
	end,
}
