--!strict
-- Regra pura de exemplo, util em qualquer jogo: limita a frequencia de pedidos.
-- Nao usa servicos do Roblox, para rodar em teste fora do Studio.
local RateLimiter = {}
RateLimiter.__index = RateLimiter

type Window = { startedAt: number, count: number }
type Data = { maxRequests: number, windowSeconds: number, windows: { [number]: Window } }
export type RateLimiter = typeof(setmetatable({} :: Data, RateLimiter))

function RateLimiter.new(maxRequests: number, windowSeconds: number): RateLimiter
	local data: Data = { maxRequests = maxRequests, windowSeconds = windowSeconds, windows = {} }
	return setmetatable(data, RateLimiter)
end

function RateLimiter.allow(self: RateLimiter, userId: number, now: number): boolean
	local window = self.windows[userId]
	if window == nil or now - window.startedAt >= self.windowSeconds then
		self.windows[userId] = { startedAt = now, count = 1 }
		return true
	end
	window.count += 1
	return window.count <= self.maxRequests
end

-- Chame quando o jogador sair, para nao acumular memoria.
function RateLimiter.forget(self: RateLimiter, userId: number)
	self.windows[userId] = nil
end

return RateLimiter
