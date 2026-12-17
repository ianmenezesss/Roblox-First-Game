-- Banco de perguntas: lê os temas, monta o índice de respostas (em todos os idiomas)
-- e escolhe perguntas sem repetir. Não depende de serviços do Roblox, então dá para
-- testar fora do Studio.

local TextNormalizer = require(script and script.Parent.TextNormalizer or "TextNormalizer")
local Config = require(script and script.Parent.Config or "Config")

local QuestionBank = {}
QuestionBank.__index = QuestionBank

local TIER_ORDER = {}
local TIER_BY_KEY = {}
for i, tier in ipairs(Config.TIERS) do
	TIER_ORDER[i] = tier.key
	TIER_BY_KEY[tier.key] = tier
end
QuestionBank.TIER_BY_KEY = TIER_BY_KEY

local function trim(s)
	return (string.gsub(s, "^%s+", ""):gsub("%s+$", ""))
end

local function split(s, sep)
	local parts = {}
	local start = 1
	while true do
		local i = string.find(s, sep, start, true)
		if not i then
			table.insert(parts, trim(string.sub(s, start)))
			break
		end
		table.insert(parts, trim(string.sub(s, start, i - 1)))
		start = i + #sep
	end
	return parts
end

-- "cachorro/cão|dog/puppy|perro" -> { pt = {"cachorro","cão"}, en = {"dog","puppy"}, es = {"perro"} }
local function parseAnswer(raw)
	local langs = Config.SUPPORTED_LANGUAGES
	local parts = split(raw, "|")
	local names = {}
	if #parts == 1 then
		local aliases = split(parts[1], "/")
		for _, lang in ipairs(langs) do
			names[lang] = aliases
		end
	else
		for i, lang in ipairs(langs) do
			local part = parts[i]
			if part == nil or part == "" then
				-- sem tradução: usa inglês, ou português se o inglês também faltar
				part = (parts[2] ~= nil and parts[2] ~= "") and parts[2] or parts[1]
			end
			names[lang] = split(part, "/")
		end
	end
	return names
end

-- Sem lista "s", a última lendária vira a resposta Secreta da pergunta.
local function tierLists(a)
	if a.s or not a.l or #a.l < 2 then
		return a
	end
	local lists = {}
	for k, v in pairs(a) do
		lists[k] = v
	end
	local legendary = {}
	for i = 1, #a.l - 1 do
		legendary[i] = a.l[i]
	end
	lists.l = legendary
	lists.s = { a.l[#a.l] }
	return lists
end

local function buildQuestion(themeId, q)
	local question = {
		id = q.id,
		theme = themeId,
		text = q.q,
		answers = {},
		answerById = {},
		keyIndex = {},
		keys = {},
	}
	local lists = tierLists(q.a)
	for _, tierKey in ipairs(TIER_ORDER) do
		local list = lists[tierKey]
		if list then
			for _, raw in ipairs(list) do
				local names = parseAnswer(raw)
				local answer = {
					id = TextNormalizer.key(names.en[1]),
					tier = tierKey,
					names = names,
				}
				table.insert(question.answers, answer)
				question.answerById[answer.id] = question.answerById[answer.id] or answer
				for _, aliases in pairs(names) do
					for _, alias in ipairs(aliases) do
						local key = TextNormalizer.key(alias)
						if key ~= "" then
							local existing = question.keyIndex[key]
							if existing and existing ~= answer then
								-- Mesma palavra em duas respostas: fica a primeira (mais comum).
								question.collisions = question.collisions or {}
								table.insert(question.collisions, key)
							elseif not existing then
								question.keyIndex[key] = answer
								table.insert(question.keys, key)
							end
						end
					end
				end
			end
		end
	end
	return question
end

-- themes: lista de tabelas de tema (os módulos da pasta Questions).
function QuestionBank.new(themes)
	local self = setmetatable({}, QuestionBank)
	self.themes = {}
	self.themeById = {}
	self.questions = {}
	self.byId = {}
	for _, theme in ipairs(themes) do
		local entry = { id = theme.id, icon = theme.icon, name = theme.name, questions = {} }
		for _, q in ipairs(theme.questions) do
			local question = buildQuestion(theme.id, q)
			assert(self.byId[question.id] == nil, "id de pergunta repetido: " .. tostring(question.id))
			self.byId[question.id] = question
			table.insert(entry.questions, question)
			table.insert(self.questions, question)
		end
		table.insert(self.themes, entry)
		self.themeById[theme.id] = entry
	end
	return self
end

-- Lista de temas para o menu (o tema "general" mistura todos).
function QuestionBank:listThemes(lang)
	local list = { { id = "general", icon = "🌍", name = ({ pt = "Geral", en = "General", es = "General" })[lang] or "General", count = #self.questions } }
	for _, theme in ipairs(self.themes) do
		table.insert(list, {
			id = theme.id,
			icon = theme.icon,
			name = theme.name[lang] or theme.name.en,
			count = #theme.questions,
		})
	end
	return list
end

function QuestionBank:getQuestionText(question, lang)
	return question.text[lang] or question.text.en
end

function QuestionBank:getAnswerName(answer, lang)
	local names = answer.names[lang] or answer.names.en
	return names[1]
end

-- Encontra a resposta correspondente ao texto digitado (aceita erros pequenos).
-- Retorna answer, distancia  ou  nil se não for uma resposta válida.
function QuestionBank:match(question, rawText)
	local key = TextNormalizer.key(rawText)
	if key == "" then
		return nil
	end
	local exact = question.keyIndex[key]
	if exact then
		return exact, 0
	end
	-- plural simples: "gatos" -> "gato", "leões"/"leoes" -> "leao" não, mas "flores" -> "flor"
	if #key > 3 and string.sub(key, -1) == "s" then
		local single = question.keyIndex[string.sub(key, 1, -2)] or question.keyIndex[string.sub(key, 1, -3)]
		if single then
			return single, 0
		end
	end
	local allowed = TextNormalizer.allowedTypos(key, Config.TYPO)
	if allowed == 0 then
		return nil
	end
	local best, bestDist = nil, allowed + 1
	for _, candidate in ipairs(question.keys) do
		-- a palavra do banco também precisa ser longa o bastante para aceitar o erro
		local candAllowed = TextNormalizer.allowedTypos(candidate, Config.TYPO)
		local limit = math.min(allowed, candAllowed)
		if limit > 0 then
			local d = TextNormalizer.distance(key, candidate, limit)
			if d <= limit and d < bestDist then
				best, bestDist = question.keyIndex[candidate], d
			end
		end
	end
	if best then
		return best, bestDist
	end
	return nil
end

-- "Você quis dizer...?": a resposta do banco mais parecida com o texto, quando ele
-- não foi aceito por match() (erro maior que o tolerado, ou palavra incompleta).
-- Retorna answer, distancia  ou  nil.
function QuestionBank:suggest(question, rawText)
	local key = TextNormalizer.key(rawText)
	local len = utf8.len(key) or #key
	if len < 3 then
		return nil
	end
	local limit = len <= 4 and 1 or (len <= 8 and 3 or 4)
	local best, bestDist = nil, limit + 1
	for _, candidate in ipairs(question.keys) do
		local candLen = utf8.len(candidate) or #candidate
		local d
		if len >= 4 and candLen > len and string.sub(candidate, 1, #key) == key then
			d = 1 -- digitou só o começo: "purpur" -> "purpura"
		else
			d = TextNormalizer.distance(key, candidate, limit)
		end
		if d <= limit and d < bestDist then
			best, bestDist = question.keyIndex[candidate], d
		end
	end
	if best then
		return best, bestDist
	end
	return nil
end

-- Escolhe uma pergunta dos temas pedidos que não esteja em `avoid` (conjunto de ids).
-- Se todas já foram vistas, ignora `avoid`.
function QuestionBank:pickQuestion(themeIds, avoid, random)
	local pool = {}
	local useAll = false
	for _, id in ipairs(themeIds or {}) do
		if id == "general" then
			useAll = true
		end
	end
	if useAll or themeIds == nil or #themeIds == 0 then
		pool = self.questions
	else
		for _, id in ipairs(themeIds) do
			local theme = self.themeById[id]
			if theme then
				for _, q in ipairs(theme.questions) do
					table.insert(pool, q)
				end
			end
		end
		if #pool == 0 then
			pool = self.questions
		end
	end
	local fresh = {}
	for _, q in ipairs(pool) do
		if not (avoid and avoid[q.id]) then
			table.insert(fresh, q)
		end
	end
	if #fresh == 0 then
		fresh = pool
	end
	local roll = random and random(1, #fresh) or math.random(1, #fresh)
	return fresh[roll]
end

return QuestionBank
