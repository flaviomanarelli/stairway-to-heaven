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

-- Poe uma fruta no inventario, mudando `counts`. Com espaco, toda fruta entra. Cheio, ela entra
-- no lugar da pior, se for melhor. O segundo valor e a raridade que saiu.
function Fruits.take(
	kinds: { Kind },
	counts: Counts,
	kind: number,
	slots: number
): (boolean, number?)
	if Fruits.count(counts) < slots then
		counts[kind] += 1
		return true, nil
	end
	local worst: number? = nil
	for index, amount in counts do
		if amount > 0 and (worst == nil or kinds[index].value < kinds[worst].value) then
			worst = index
		end
	end
	if worst == nil or kinds[kind].value <= kinds[worst].value then
		return false, nil
	end
	counts[worst] -= 1
	counts[kind] += 1
	return true, worst
end

return Fruits
