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
		-- Sorteios por explosivo antes de aceitar o ponto menos apertado
		placementAttempts = 60,
		respawnSeconds = 2,
		respawnAwayFromPlayer = 15,
		pickupRadius = 5,
		-- Altura maxima do jogador acima do piso para recolher
		pickupHeight = 8,
		-- O cliente anima um pouco mais perto do que o servidor aceita, para nao errar na borda
		clientPickupRadius = 4,
		maxPickupsPerSecond = 20,
		-- Um trajeto maior que este entre duas leituras e um salto: so vale o ponto de chegada
		maxPathPerRead = 15,
	}),

	-- So aparencia e som da coleta, no cliente
	PickupFeedback = table.freeze({
		hopHeight = 4,
		hopSeconds = 0.3,
		-- Sem confirmacao do servidor neste tempo, o explosivo volta ao chao
		confirmSeconds = 1,
		bobHeight = 0.35,
		bobsPerSecond = 0.6,
		turnsPerSecond = 0.25,
		hudPulseScale = 1.2,
		hudPulseSeconds = 0.25,
		noticeSeconds = 2.5,
		-- Som provisorio que ja vem com o Roblox. O tom sobe em coletas seguidas.
		sound = "rbxasset://sounds/electronicpingshort.wav",
		volume = 0.35,
		basePitch = 1.4,
		pitchStep = 0.06,
		maxPitchSteps = 10,
		streakSeconds = 0.8,
	}),

	-- Cores em hexadecimal, para este arquivo tambem abrir nos testes fora do Studio
	ExplosiveColors = table.freeze({
		rocketBody = "FF2D2D",
		rocketTip = "FFD500",
		crackerBody = "00B84A",
		crackerFuse = "FF8A00",
		paintBody = "E600C8",
		paintCap = "00D5FF",
	}),

	SpawnCamera = table.freeze({
		holdSeconds = 0.5,
		distance = 12,
		height = 5,
	}),

	-- Quantas vezes por segundo o servidor le a posicao dos jogadores
	ServerReadsPerSecond = 10,
})
