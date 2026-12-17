-- Normaliza o texto digitado para comparar respostas em qualquer idioma:
-- minúsculas, sem acentos, sem pontuação, sem artigo no começo e sem espaços.
-- Escrito em Luau compatível com Lua 5.1/5.4 para poder ser testado fora do Roblox.

local TextNormalizer = {}

-- Letras acentuadas (maiúsculas e minúsculas) -> letra base em minúscula.
local ACCENTS = {
	["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["ä"] = "a", ["å"] = "a",
	["Á"] = "a", ["À"] = "a", ["Â"] = "a", ["Ã"] = "a", ["Ä"] = "a", ["Å"] = "a",
	["é"] = "e", ["è"] = "e", ["ê"] = "e", ["ë"] = "e",
	["É"] = "e", ["È"] = "e", ["Ê"] = "e", ["Ë"] = "e",
	["í"] = "i", ["ì"] = "i", ["î"] = "i", ["ï"] = "i",
	["Í"] = "i", ["Ì"] = "i", ["Î"] = "i", ["Ï"] = "i",
	["ó"] = "o", ["ò"] = "o", ["ô"] = "o", ["õ"] = "o", ["ö"] = "o", ["ø"] = "o",
	["Ó"] = "o", ["Ò"] = "o", ["Ô"] = "o", ["Õ"] = "o", ["Ö"] = "o", ["Ø"] = "o",
	["ú"] = "u", ["ù"] = "u", ["û"] = "u", ["ü"] = "u",
	["Ú"] = "u", ["Ù"] = "u", ["Û"] = "u", ["Ü"] = "u",
	["ç"] = "c", ["Ç"] = "c", ["ñ"] = "n", ["Ñ"] = "n",
	["ý"] = "y", ["ÿ"] = "y", ["Ý"] = "y", ["ß"] = "ss",
}

-- Artigos ignorados no começo da resposta ("o cachorro", "the dog", "el perro").
local LEADING_ARTICLES = {
	o = true, a = true, os = true, as = true, um = true, uma = true,
	the = true, an = true,
	el = true, la = true, los = true, las = true, un = true, una = true,
}

-- Caracteres tratados como separador de palavras.
local SEPARATORS = "[%s%-_%.,;:!%?'\"/\\%(%)%[%]{}#%*&%+]+"

-- Corta o texto em `maxChars` letras sem quebrar acentos no meio.
-- Texto com UTF-8 inválido (só chega de cliente modificado) vira "".
function TextNormalizer.clip(text, maxChars)
	if type(text) ~= "string" or utf8.len(text) == nil then
		return ""
	end
	local stop = utf8.offset(text, maxChars + 1)
	if stop then
		return string.sub(text, 1, stop - 1)
	end
	return text
end

function TextNormalizer.foldAccents(text)
	if utf8.len(text) == nil then
		return string.lower(text)
	end
	local out = {}
	for _, code in utf8.codes(text) do
		local ch = utf8.char(code)
		local mapped = ACCENTS[ch]
		if mapped then
			table.insert(out, mapped)
		elseif code < 128 then
			table.insert(out, string.lower(ch))
		else
			-- Outros alfabetos (japonês, russo, etc.) passam como estão.
			table.insert(out, ch)
		end
	end
	return table.concat(out)
end

-- Retorna a lista de palavras normalizadas.
function TextNormalizer.words(text)
	if type(text) ~= "string" then
		return {}
	end
	local folded = TextNormalizer.foldAccents(text)
	folded = string.gsub(folded, SEPARATORS, " ")
	local words = {}
	for word in string.gmatch(folded, "%S+") do
		table.insert(words, word)
	end
	if #words > 1 and LEADING_ARTICLES[words[1]] then
		table.remove(words, 1)
	end
	return words
end

-- Forma compacta usada na comparação: "Raposa-do-Deserto" -> "raposadodeserto".
function TextNormalizer.key(text)
	return table.concat(TextNormalizer.words(text), "")
end

local function toCodepoints(text)
	local list = {}
	for _, code in utf8.codes(text) do
		table.insert(list, code)
	end
	return list
end

-- Distância de Levenshtein entre duas strings UTF-8 (com limite para sair cedo).
function TextNormalizer.distance(a, b, limit)
	local ca, cb = toCodepoints(a), toCodepoints(b)
	local la, lb = #ca, #cb
	limit = limit or math.huge
	if math.abs(la - lb) > limit then
		return limit + 1
	end
	local prev = {}
	for j = 0, lb do
		prev[j] = j
	end
	for i = 1, la do
		local cur = { [0] = i }
		local rowMin = i
		for j = 1, lb do
			local cost = (ca[i] == cb[j]) and 0 or 1
			local v = math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost)
			cur[j] = v
			if v < rowMin then
				rowMin = v
			end
		end
		if rowMin > limit then
			return limit + 1
		end
		prev = cur
	end
	return prev[lb]
end

-- Quantos erros de digitação são aceitos para uma palavra desse tamanho.
function TextNormalizer.allowedTypos(key, typoTable)
	local len = utf8.len(key) or #key
	for _, rule in ipairs(typoTable) do
		if len <= rule.maxLength then
			return rule.maxDistance
		end
	end
	return 0
end

return TextNormalizer
