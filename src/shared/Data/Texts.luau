--!strict
-- Todos os textos que o jogador ve, em portugues. Trechos como {atual} sao trocados pelo codigo.
return table.freeze({
	Hud = table.freeze({
		backpack = "Mochila: {atual}/{maximo}",
		speed = "Velocidade: {valor}",
		strength = "Força: {valor}",
		strengthGain = "+{valor}",
		ceiling = "Teto: {porcentagem}%",
		shakeOn = "Tremor: ligado",
		shakeOff = "Tremor: desligado",
	}),
	Notices = table.freeze({
		backpackFull = "Mochila cheia! Suba a escada e detone a carga.",
		blast = "BUM! Teto em {porcentagem}%",
		loadLost = "Você caiu e perdeu {quantidade} explosivos da mochila.",
		countdown = "Explosão final em {segundos}...",
		finished = "Você explodiu o teto! Fim do teste.",
		restart = "Pise no bloco para recomeçar.",
	}),
})
