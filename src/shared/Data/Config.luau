--!strict
-- Dados fixos do jogo. Nenhum numero de balanceamento fica fora desta pasta.
return table.freeze({
	-- Limite de pedidos que cada jogador pode mandar ao servidor
	RequestLimit = table.freeze({
		maxRequests = 10,
		windowSeconds = 1,
	}),

	-- Studs por segundo. Nao muda com o progresso.
	WalkSpeed = 20,

	-- Espacos somando todas as frutas
	Inventory = table.freeze({ slots = 15 }),

	Strength = table.freeze({ initial = 100 }),

	Climb = table.freeze({
		-- Uma subida nova so comeca ao pisar em um destes primeiros degraus
		startWithinSteps = 3,
		-- Altura maxima do centro do personagem acima do degrau ou do canhao
		maxHeight = 8,
	}),

	Slide = table.freeze({
		speed = 45,
		maxAcceleration = 400,
		-- Altura acima da rampa em que ainda empurra: maior que o pulo, para nao dar para pular nela
		height = 12,
	}),

	Fall = table.freeze({
		-- Abaixo do piso nesta distancia, o jogador caiu do predio
		belowGround = 20,
	}),

	-- Um item por andar. Esta versao tem so o andar 1. A meta e em energia: carga vezes forca.
	Floors = table.freeze({
		table.freeze({ goal = 18000, stepCount = 50, strengthPerStep = 1 }),
	}),

	Ceiling = table.freeze({
		-- Porcentagens da meta, em ordem crescente
		stages = table.freeze({ 20, 50, 75, 100 }),
		stageSeconds = 0.4,
		countdownSeconds = 3,
	}),

	Fruits = table.freeze({
		-- Baixa, media e alta. `chance` vale para as que reaparecem; `initial`, para o comeco.
		kinds = table.freeze({
			table.freeze({ chance = 70, value = 1, initial = 42 }),
			table.freeze({ chance = 25, value = 3, initial = 15 }),
			table.freeze({ chance = 5, value = 10, initial = 3 }),
		}),
		visible = 60,
		maxVisible = 150,
		spacing = 7,
		-- Sorteios de lugar por fruta antes de aceitar o ponto menos apertado
		placementAttempts = 200,
		respawnSeconds = 2,
		respawnAwayFromPlayer = 15,
		pickupRadius = 3,
		-- Altura maxima do jogador acima do piso para recolher
		pickupHeight = 8,
		-- O cliente anima um pouco mais perto do que o servidor aceita, para nao errar na borda
		clientPickupRadius = 2.5,
		maxPickupsPerSecond = 20,
		-- Um trajeto maior que este entre duas leituras e um salto: so vale o ponto de chegada
		maxPathPerRead = 15,
	}),

	-- So aparencia e som da coleta, no cliente
	PickupFeedback = table.freeze({
		hopHeight = 4,
		hopSeconds = 0.3,
		-- Sem confirmacao do servidor neste tempo, a fruta volta ao chao
		confirmSeconds = 1,
		bobHeight = 0.35,
		bobsPerSecond = 0.6,
		turnsPerSecond = 0.25,
		hudPulseScale = 1.1,
		hudPulseSeconds = 0.25,
		-- A carga sobe contando ate o valor novo; a fruta que entra em uma troca brilha mais
		loadCountSeconds = 0.4,
		loadPulseScale = 1.25,
		gainSeconds = 0.9,
		swapPulseScale = 1.2,
		swapGlowSeconds = 0.7,
		swapFadeSeconds = 0.5,
		noticeSeconds = 2.5,
	}),

	-- Degrau que rende forca acende e fica colorido ate o disparo. Matiz de 0 a 1.
	StepFeedback = table.freeze({
		lightSeconds = 0.35,
		bottomHue = 0.55,
		topHue = 0.12,
		saturation = 0.85,
		-- Brilho discreto: comeca um pouco mais claro e baixa, sem piscar em branco
		flashValue = 0.75,
		litValue = 0.4,
		-- Quanto tempo "+forca" fica em destaque
		highlightSeconds = 1.5,
	}),

	-- Trilha e seta ate a escada, com o inventario cheio
	Guide = table.freeze({
		color = "FFD500",
		chevronCount = 10,
		spacing = 5,
		flowSpeed = 9,
		height = 0.3,
		arrowHeight = 6,
		-- A seta encolhe de perto, para nao tapar a tela; tamanho cheio a partir desta distancia
		arrowFullSizeDistance = 60,
		arrowMinScale = 0.3,
		bouncesPerSecond = 1.2,
		startDistance = 4,
		cornerDistance = 14,
		onStairsHeight = 5,
	}),

	-- Sons provisorios
	Sounds = table.freeze({
		pickup = table.freeze({
			asset = "rbxasset://sounds/electronicpingshort.wav",
			volume = 0.35,
			basePitch = 1.4,
			pitchStep = 0.06,
			maxPitchSteps = 10,
			streakSeconds = 0.8,
			-- Notas de cada raridade: quanto mais rara, mais notas e mais agudas
			notes = table.freeze({
				table.freeze({ 1 }),
				table.freeze({ 1.26, 1.68 }),
				table.freeze({ 1.26, 1.68, 2.24 }),
			}),
			noteSeconds = 0.08,
		}),
		step = table.freeze({
			asset = "rbxasset://sounds/electronicpingshort.wav",
			volume = 0.2,
			bottomPitch = 0.7,
			topPitch = 2.1,
		}),
		launch = table.freeze({ asset = "rbxasset://sounds/swoosh.wav", volume = 0.6, pitch = 0.8 }),
		-- Disparos maiores soam mais graves
		blast = table.freeze({ asset = "rbxasset://sounds/collide.wav", volume = 1, pitch = 0.75 }),
		crack = table.freeze({ asset = "rbxasset://sounds/hit.wav", volume = 0.6, pitch = 0.7 }),
		-- Contagem: o tom sobe a cada segundo
		tick = table.freeze({
			asset = "rbxasset://sounds/electronicpingshort.wav",
			volume = 0.6,
			pitch = 0.6,
			pitchStep = 0.25,
		}),
		-- Camadas tocadas juntas: a mais grave dura mais
		final = table.freeze({
			asset = "rbxasset://sounds/collide.wav",
			volume = 2.5,
			pitches = table.freeze({ 0.35, 0.5, 0.75 }),
		}),
		flight = table.freeze({
			asset = "rbxasset://sounds/swoosh.wav",
			volume = 1.2,
			pitch = 0.35,
		}),
	}),

	-- Cores em hexadecimal, para este arquivo tambem abrir nos testes fora do Studio
	-- Tamanho em studs: a media tem 1,3 vez o da baixa, e a alta, o dobro
	FruitLooks = table.freeze({
		low = table.freeze({ size = 2.2, body = "E3202B", stem = "5B3A1E" }),
		medium = table.freeze({
			size = 2.86,
			body = "FFD400",
			sparkle = "FFF3A0",
			sparklesPerSecond = 3,
		}),
		high = table.freeze({
			size = 4.4,
			body = "35B84B",
			stripe = "0C5A2A",
			beam = "FF4F8B",
			-- Quase ate o teto, para aparecer por cima da escada e do escorregador
			beamHeight = 92,
			beamWidth = 3,
			beamFullDistance = 50,
			beamPulse = 0.25,
			silhouette = "35E05A",
			silhouetteStrength = 0.8,
			beamPulsesPerSecond = 0.8,
		}),
	}),

	-- Disparo parcial, so no cliente
	Blast = table.freeze({
		-- Tamanho conforme a parte da meta cumprida, de minScale ate maxScale em 100%
		minScale = 0.7,
		maxScale = 1.6,
		colors = table.freeze({ "FF2D2D", "FF8A00", "FFD500", "00B84A", "00A2FF", "E600C8" }),
		launchSeconds = 0.5,
		launchCount = 6,
		launchSpread = 6,
		-- Clarao curto e pequeno no meio; as cores ficam nas bolas que se abrem em volta
		flashSeconds = 0.2,
		flashSize = 14,
		burstSeconds = 0.6,
		burstSize = 15,
		burstSpread = 17,
		lightBrightness = 2,
		sparksPerColor = 30,
		puffsPerColor = 8,
		chunkCount = 12,
		chunkSpread = 30,
		beforeStageSeconds = 0.3,
		admireSeconds = 0.9,
		shakeDegrees = 1.6,
		shakeSeconds = 0.6,
		stageShakeDegrees = 0.6,
		stageShakeSeconds = 0.3,
		-- Como os outros jogadores percebem o disparo
		otherScale = 0.45,
		otherVolume = 0.3,
	}),

	-- Disparo final. Os tempos valem no servidor; o resto e aparencia.
	FinalBlast = table.freeze({
		-- Da explosao ate o lancamento, para dar tempo de ver
		launchDelaySeconds = 0.9,
		flightSeconds = 2.4,
		arcHeight = 70,
		spins = 2,
		scale = 3.2,
		-- Explosoes menores em volta, uma apos a outra
		waveCount = 5,
		waveSeconds = 0.12,
		waveRadius = 42,
		waveScale = 1.4,
		chunkCount = 70,
		chunkSpread = 120,
		shakeDegrees = 5,
		shakeSeconds = 1.6,
		countdownShakeDegrees = 0.4,
		countdownShakeSeconds = 0.4,
	}),

	-- De onde se ve o teto na explosao: parte do caminho ate o centro dele, e mais abaixo
	BlastCamera = table.freeze({
		moveSeconds = 0.35,
		towardCeiling = 0.3,
		belowCeiling = 45,
		-- Pixels do topo cobertos pela interface: a explosao fica centrada no que sobra
		hudPixels = 230,
		lowScreenHudPixels = 110,
	}),

	SpawnCamera = table.freeze({
		holdSeconds = 0.5,
		distance = 12,
		height = 5,
		-- No celular em pe a tela e estreita: de mais longe e do alto cabem mais frutas
		narrowDistance = 22,
		narrowHeight = 11,
	}),

	-- Tamanho da tela, em pixels, que muda a interface
	Screen = table.freeze({
		-- Mais baixa que isto (celular deitado), a interface vira uma faixa no topo
		lowHeight = 500,
	}),

	-- Quantas vezes por segundo o servidor le a posicao dos jogadores
	ServerReadsPerSecond = 10,
})
