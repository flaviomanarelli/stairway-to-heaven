--!strict
-- Troca trechos como {atual} pelos valores. Trecho sem valor fica como esta, para o erro aparecer.
local TextFormat = {}

function TextFormat.fill(template: string, values: { [string]: string | number }): string
	local filled = string.gsub(template, "{(%w+)}", function(key: string): string
		local value = values[key]
		return if value == nil then `\{{key}}` else tostring(value)
	end)
	return filled
end

export type Units = { read thousand: string, read million: string }

-- Inteiro ate 9.999; depois, uma casa decimal, sempre para baixo, para nunca mostrar a mais.
function TextFormat.short(value: number, units: Units): string
	value = math.floor(value)
	if value < 1000 then
		return tostring(value)
	elseif value < 10000 then
		return string.format("%d.%03d", value // 1000, value % 1000)
	end
	local size, unit = 1000, units.thousand
	if value >= 1e6 then
		size, unit = 1e6, units.million
	end
	local tenths = value * 10 // size
	local whole, decimal = tenths // 10, tenths % 10
	return if decimal == 0 then `{whole}{unit}` else `{whole},{decimal}{unit}`
end

return TextFormat
