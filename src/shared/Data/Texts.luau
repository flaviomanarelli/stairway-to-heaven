--!strict
-- Todos os textos que o jogador ve, em portugues. Trechos como {atual} sao trocados pelo codigo.
return table.freeze({
	Hud = table.freeze({
		slots = "{atual}/{maximo}",
		slotsTitle = "Espaços",
		loadTitle = "Carga",
		loadGain = "+{valor}",
		strength = "× Força {valor}",
		energy = "= Energia {valor}",
		strengthGain = "+{valor}",
		ceiling = "Teto: {porcentagem}%",
		shakeOn = "Tremor: ligado",
		shakeOff = "Tremor: desligado",
	}),
	Notices = table.freeze({
		inventoryFull = "Inventário cheio! Suba a escada e dispare o canhão.",
		blast = "BUM! Teto em {porcentagem}%",
		loadLost = "Você caiu! Frutas perdidas: {quantidade}",
		countdown = "Disparo final em {segundos}...",
		finished = "Você explodiu o teto! Fim do teste.",
		restart = "Pise no bloco para recomeçar.",
	}),
	-- Unidades dos numeros abreviados
	Units = table.freeze({ thousand = " mil", million = " mi" }),
})
