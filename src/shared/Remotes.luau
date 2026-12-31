--!strict
-- Eventos do servidor para o cliente. O cliente nao envia nada.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Remotes = {}

export type RunState = {
	-- Quantidade de cada raridade: baixa, media e alta
	fruits: { number },
	strength: number,
	percent: number,
	highestStep: number,
}
export type ShotResult = {
	fruits: { number },
	-- Energia inteira do disparo, mesmo a que passou da meta
	energy: number,
	percent: number,
	-- Parte da meta que este disparo cumpriu
	gainedPercent: number,
	crossedStages: { number },
	finished: boolean,
}
-- Tudo o que mudou em uma leitura vai junto, para a tela nunca mostrar metade da mudanca
export type FloorUpdate = {
	state: RunState?,
	spawned: { { id: number, position: Vector3, kind: number } },
	collected: { number },
	shot: ShotResult?,
	-- Disparo parcial de outro jogador: a parte da meta que ele cumpriu
	otherShot: number?,
	-- Frutas perdidas ao cair do predio ou resetar
	lost: number?,
	-- O servidor levou o jogador de volta a chegada
	returned: boolean?,
	-- Disparo final no teto de um jogador, vista por todos
	finalBlast: { owner: Player }?,
	launch: { player: Player, target: CFrame, seconds: number }?,
	-- O dono chegou ao proximo andar
	arrived: boolean?,
	restarted: boolean?,
}

function Remotes.floorUpdate(): RemoteEvent
	if RunService:IsClient() then
		return ReplicatedStorage:WaitForChild("FloorUpdate") :: RemoteEvent
	end
	local existing = ReplicatedStorage:FindFirstChild("FloorUpdate")
	if existing then
		return existing :: RemoteEvent
	end
	local remote = Instance.new("RemoteEvent")
	remote.Name = "FloorUpdate"
	remote.Parent = ReplicatedStorage
	return remote
end

return Remotes
