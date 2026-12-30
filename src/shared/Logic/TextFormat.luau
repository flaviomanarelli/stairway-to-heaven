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

return TextFormat
