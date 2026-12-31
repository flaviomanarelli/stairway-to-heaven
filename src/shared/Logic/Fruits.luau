--!strict
-- Raridade e valor das frutas. Uma raridade e o indice dela em `kinds`: 1 baixa, 2 media, 3 alta.
-- Um inventario e a quantidade de cada raridade, na mesma ordem. `random` devolve de 0 a 1.
local Fruits = {}

export type Kind = { read chance: number, read value: number, read initial: number }
export type Counts = { number }

function Fruits.empty(kinds: { Kind }): Counts
	return table.create(#kinds, 0)
end

function Fruits.roll(kinds: { Kind }, random: () -> number): number
	local total = 0
	for _, kind in kinds do
		total += kind.chance
	end
	local pick = random() * total
	for index, kind in kinds do
		pick -= kind.chance
		if pick < 0 then
			return index
		end
	end
	return #kinds
end

-- Raridades do comeco do andar, nas quantidades fixas de `initial`, em ordem sorteada
function Fruits.initial(kinds: { Kind }, random: () -> number): { number }
	local list = {}
	for index, kind in kinds do
		for _ = 1, kind.initial do
			table.insert(list, index)
		end
	end
	for index = #list, 2, -1 do
		local other = math.min(math.floor(random() * index) + 1, index)
		list[index], list[other] = list[other], list[index]
	end
	return list
end

-- Espacos ocupados
function Fruits.count(counts: Counts): number
	local total = 0
	for _, amount in counts do
		total += amount
	end
	return total
end

function Fruits.load(kinds: { Kind }, counts: Counts): number
	local load = 0
	for index, amount in counts do
		load += amount * kinds[index].value
	end
	return load
end

return Fruits
