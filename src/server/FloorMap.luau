--!strict
-- Localiza as pecas do mapa pelos nomes do GDD. Falha ao iniciar, listando tudo o que falta.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Data.Config)

local FloorMap = {}

export type FloorMap = {
	steps: { BasePart },
	detonator: BasePart,
	slide: BasePart,
	arrival: BasePart,
	explosiveArea: BasePart,
	-- Um modelo por estagio do teto; a chave e a porcentagem
	ceiling: { [number]: Model },
	nextArrival: BasePart,
	restart: BasePart,
}

function FloorMap.load(): FloorMap
	local problems: { string } = {}

	-- Depois de anotar um problema, devolve uma peca solta so para a busca continuar:
	-- com qualquer problema, load termina em erro e ela nunca e usada.
	local function find(path: string, className: string): Instance
		local current: Instance = Workspace
		for _, name in string.split(path, "/") do
			local child = current:FindFirstChild(name)
			if child == nil then
				table.insert(problems, `falta Workspace/{path}`)
				return Instance.new("Folder")
			end
			current = child
		end
		if not current:IsA(className) then
			table.insert(
				problems,
				`Workspace/{path} deve ser {className}, mas e {current.ClassName}`
			)
		end
		return current
	end
	local function part(path: string): BasePart
		return find(path, "BasePart") :: BasePart
	end

	local steps: { BasePart } = {}
	for index = 1, Config.Floors[1].stepCount do
		table.insert(steps, part(string.format("Tower/Floor01/Steps/Step%02d", index)))
	end

	local ceiling: { [number]: Model } = {
		[0] = find("Tower/Floor01/Ceiling/Stage0", "Model") :: Model,
	}
	for _, stage in Config.Ceiling.stages do
		-- Em 100% o teto explode, entao nao ha modelo
		if stage < 100 then
			ceiling[stage] = find(`Tower/Floor01/Ceiling/Stage{stage}`, "Model") :: Model
		end
	end

	local map: FloorMap = {
		steps = steps,
		detonator = part("Tower/Floor01/Detonator"),
		slide = part("Tower/Floor01/Slide/Ramp"),
		arrival = part("Tower/Floor01/Arrival"),
		explosiveArea = part("Tower/Floor01/ExplosiveArea"),
		ceiling = ceiling,
		nextArrival = part("Tower/Floor02/Arrival"),
		restart = part("Tower/Floor02/Restart"),
	}
	find("Base/SpawnLocation", "SpawnLocation")

	if #problems > 0 then
		error(`Mapa incompleto:\n- {table.concat(problems, "\n- ")}`, 0)
	end
	return map
end

return FloorMap
