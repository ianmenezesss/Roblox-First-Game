-- Testes da lógica (rodam fora do Roblox com Lua 5.4: `lua tests/run_tests.lua` na raiz do projeto).
package.path = "src/shared/?.lua;" .. package.path
local QuestionBank = require("QuestionBank")
local Scoring = require("Scoring")
local Config = require("Config")

local THEMES = dofile("tests/theme_list.lua")
local themes = {}
for _, name in ipairs(THEMES) do
	table.insert(themes, dofile("src/shared/Questions/" .. name .. ".lua"))
end
local bank = QuestionBank.new(themes)

local failures = 0
local function check(cond, msg)
	if not cond then
		failures = failures + 1
		print("FALHOU: " .. msg)
	end
end

-- 1. Integridade do banco
local totalAnswers, collisions = 0, 0
for _, q in ipairs(bank.questions) do
	totalAnswers = totalAnswers + #q.answers
	check(q.text.pt and q.text.en and q.text.es, q.id .. ": falta tradução da pergunta")
	check(#q.answers >= 12, q.id .. ": poucas respostas (" .. #q.answers .. ")")
	local tiers = {}
	for _, a in ipairs(q.answers) do tiers[a.tier] = true end
	for _, t in ipairs(Config.TIERS) do check(tiers[t.key], q.id .. ": sem respostas no tier " .. t.key) end
	if q.collisions then
		collisions = collisions + #q.collisions
		print("aviso: " .. q.id .. " tem palavra repetida em duas respostas: " .. table.concat(q.collisions, ", "))
	end
end
print(("Temas: %d | Perguntas: %d | Respostas: %d"):format(#bank.themes, #bank.questions, totalAnswers))

-- 2. Correspondência de respostas
if bank.byId.animals_pet then
	local q = bank.byId.animals_pet
	check(bank:match(q, "Cachorro").id == "dog", "cachorro -> dog")
	check(bank:match(q, "PERRO").id == "dog", "perro -> dog")
	check(bank:match(q, "  o cão ").id == "dog", "o cão -> dog")
	check(bank:match(q, "raposa do deserto").tier == "l", "raposa do deserto lendário")
	check(bank:match(q, "axolot").id == "axolotl", "erro de digitação axolot")
	check(bank:match(q, "chinchla").id == "chinchilla", "erro chinchla")
	check(bank:match(q, "cat").id == "cat", "cat")
	check(bank:match(q, "car") == nil, "car não deve virar cat (palavra curta)")
	check(bank:match(q, "dinossauro") == nil, "resposta fora do banco")
	check(bank:match(q, "") == nil, "vazio")

	-- 3. Pontuação e bônus negativo
	local subs = {
		{ playerId = 1, team = 1, text = "cachorro" },
		{ playerId = 2, team = 2, text = "dog" },
		{ playerId = 3, team = 3, text = "axolote" },
		{ playerId = 4, team = 4, text = "xyzabc" },
		{ playerId = 5, team = 5, text = "" },
	}
	local r, totals = Scoring.evaluate(bank, q, subs)
	check(r[1].sharedWith == 2 and r[2].sharedWith == 2, "duplicata detectada entre idiomas")
	check(r[1].points == 10 * 0.5 + -10, "comum repetido = -5 (obteve " .. tostring(r[1].points) .. ")")
	check(r[3].points == 100, "lendário sozinho = 100")
	check(r[4].invalid and r[4].points == 0, "inválida = 0")
	check(r[5].points == 0, "sem resposta = 0")

	local subs3 = {
		{ playerId = 1, team = 1, text = "axolote" },
		{ playerId = 2, team = 2, text = "axolotl" },
		{ playerId = 3, team = 3, text = "ajolote" },
	}
	local r3 = Scoring.evaluate(bank, q, subs3)
	check(r3[1].points == math.floor(100 * 0.35 + 0.5) - 20, "lendário x3 = 15 (obteve " .. r3[1].points .. ")")

	-- times: colegas repetindo também são punidos
	local rt, tt = Scoring.evaluate(bank, q, {
		{ playerId = 1, team = 1, text = "gato" },
		{ playerId = 2, team = 1, text = "gato" },
		{ playerId = 3, team = 2, text = "ouriço" },
		{ playerId = 4, team = 2, text = "iguana" },
	})
	check(tt[1] == 2 * (5 - 10), "time 1 = -10 (obteve " .. tt[1] .. ")")
	check(tt[2] == 100 + 75, "time 2 = 175")

	-- raridade dinâmica
	local stats = { dog = 500, cat = 300, axolotl = 1 }
	local ov = Scoring.dynamicTiers(stats, 801)
	check(ov.dog == "c" and ov.axolotl == "l", "raridade dinâmica")
	check(Scoring.dynamicTiers(stats, 50) == nil, "poucos dados -> sem raridade dinâmica")
end

-- 4. Escolha de perguntas sem repetir
local seen = {}
for i = 1, #bank.questions do
	local q = bank:pickQuestion({ "general" }, seen)
	check(not seen[q.id], "pergunta repetida antes de esgotar: " .. q.id)
	seen[q.id] = true
end
for _, t in ipairs(bank.themes) do
	local q = bank:pickQuestion({ t.id }, {})
	check(q.theme == t.id, "seletor de tema " .. t.id)
end

print(failures == 0 and "TODOS OS TESTES PASSARAM" or (failures .. " falha(s)"))
return failures
