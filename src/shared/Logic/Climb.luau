--!strict
-- Regras da escada. O servidor usa para dar forca; o cliente, so para acender o degrau na hora.
local Climb = {}

export type Box = {
	read minX: number,
	read maxX: number,
	read minZ: number,
	read maxZ: number,
	read topY: number,
}

-- `y` e a altura do centro do personagem. Vale tambem logo acima, durante um pulo.
function Climb.isAbove(box: Box, x: number, y: number, z: number, maxHeight: number): boolean
	return x >= box.minX
		and x <= box.maxX
		and z >= box.minZ
		and z <= box.maxZ
		and y >= box.topY
		and y <= box.topY + maxHeight
end

-- Numero do degrau sob o personagem, ou 0
function Climb.stepAt(steps: { Box }, x: number, y: number, z: number, maxHeight: number): number
	for index, box in steps do
		if Climb.isAbove(box, x, y, z, maxHeight) then
			return index
		end
	end
	return 0
end

-- Quantos degraus novos `step` rende. Conta os pulados entre duas leituras.
-- A subida so comeca pelos primeiros degraus: quem acabou de depositar esta no topo, e pisar
-- no ultimo degrau nao pode render a escada inteira.
function Climb.newSteps(highest: number, step: number, count: number, startWithin: number): number
	if step <= highest or step > count then
		return 0
	end
	if highest == 0 and step > startWithin then
		return 0
	end
	return step - highest
end

return Climb
