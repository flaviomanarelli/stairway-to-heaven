local Config = require("../src/shared/Data/Config")
local RateLimiter = require("../src/shared/Logic/RateLimiter")

return {
	["libera ate o limite e bloqueia o excesso"] = function()
		local limiter = RateLimiter.new(2, 1)
		assert(limiter:allow(1, 0))
		assert(limiter:allow(1, 0.1))
		assert(not limiter:allow(1, 0.2))
	end,
	["libera de novo na janela seguinte"] = function()
		local limiter = RateLimiter.new(1, 1)
		assert(limiter:allow(1, 0))
		assert(not limiter:allow(1, 0.9))
		assert(limiter:allow(1, 1))
	end,
	["coleta: aceita a corrida mais rapida e recusa o excesso"] = function()
		local rules = Config.Explosives
		local limiter = RateLimiter.new(rules.maxPickupsPerSecond, 1)
		-- Pior caso: duas fileiras coladas de explosivos, na velocidade maxima
		local rows = math.floor(rules.pickupRadius * 2 / rules.spacing) + 1
		local fastest = math.ceil(Config.Speed.max / rules.spacing) * rows
		for index = 1, rules.maxPickupsPerSecond do
			assert(limiter:allow(1, index / 100))
		end
		assert(fastest <= rules.maxPickupsPerSecond, `corrida honesta pega {fastest} por segundo`)
		assert(not limiter:allow(1, 0.5))
	end,
	["um jogador nao afeta o outro"] = function()
		local limiter = RateLimiter.new(1, 1)
		assert(limiter:allow(1, 0))
		assert(limiter:allow(2, 0))
	end,
	["esquecer o jogador zera a contagem"] = function()
		local limiter = RateLimiter.new(1, 1)
		assert(limiter:allow(1, 0))
		limiter:forget(1)
		assert(limiter:allow(1, 0.1))
	end,
}
