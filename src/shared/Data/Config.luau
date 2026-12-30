--!strict
-- Dados fixos do jogo. Nenhum numero de balanceamento fica fora desta pasta.
return table.freeze({
	-- Limite de pedidos que cada jogador pode mandar ao servidor
	RequestLimit = table.freeze({
		maxRequests = 10,
		windowSeconds = 1,
	}),

	-- Velocidade em studs por segundo, conforme os explosivos recolhidos na vida.
	-- "quick" e o ganho sentido no primeiro minuto; "long" dura ate o andar 10.
	Speed = table.freeze({
		base = 16,
		quickGain = 8,
		quickScale = 40,
		longGain = 24,
		longScale = 1800,
		max = 48,
	}),

	Backpack = table.freeze({
		base = 25,
		perRootOfStrength = 2,
	}),

	Climb = table.freeze({
		-- Uma subida nova so comeca ao pisar em um destes primeiros degraus
		startWithinSteps = 3,
	}),

	-- Um item por andar. Esta versao tem so o andar 1.
	Floors = table.freeze({
		table.freeze({ goal = 100, stepCount = 50, strengthPerStep = 1 }),
	}),

	Ceiling = table.freeze({
		-- Porcentagens da meta, em ordem crescente
		stages = table.freeze({ 20, 50, 75, 100 }),
		stageSeconds = 0.4,
		countdownSeconds = 3,
	}),

	Explosives = table.freeze({
		visible = 60,
		maxVisible = 150,
		spacing = 7,
		respawnSeconds = 2,
		pickupRadius = 5,
		maxPickupsPerSecond = 20,
	}),

	-- Quantas vezes por segundo o servidor le a posicao dos jogadores
	ServerReadsPerSecond = 10,
})
