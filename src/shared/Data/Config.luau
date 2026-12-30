--!strict
-- Dados fixos do jogo. Nenhum numero de balanceamento fica fora desta pasta.
return table.freeze({
	-- Limite de pedidos que cada jogador pode mandar ao servidor
	RequestLimit = table.freeze({
		maxRequests = 10,
		windowSeconds = 1,
	}),
})
