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
