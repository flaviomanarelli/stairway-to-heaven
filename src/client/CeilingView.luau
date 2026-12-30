--!strict
-- Mostra o estagio do teto deste jogador. Stage0 continua solido mesmo invisivel.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClientMap = require(script.Parent.ClientMap)
local Config = require(ReplicatedStorage.Shared.Data.Config)

local CeilingView = {}

local ceiling: Instance

function CeilingView.start(map: ClientMap.ClientMap)
	ceiling = map.ceiling
end

function CeilingView.show(stage: number)
	-- 100% nao tem modelo: ate a explosao final, fica o ultimo estagio
	local visible = 0
	for _, value in Config.Ceiling.stages do
		if value <= stage and value < 100 then
			visible = value
		end
	end
	for _, model in ceiling:GetChildren() do
		local transparency = if model.Name == `Stage{visible}` then 0 else 1
		for _, part in model:GetChildren() do
			if part:IsA("BasePart") then
				part.Transparency = transparency
			end
		end
	end
end

return CeilingView
