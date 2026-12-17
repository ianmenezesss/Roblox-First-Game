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
	check(bank:match(q, "axolot") == nil, "sem correção automática: axolot não vale")
	check(bank:match(q, "chinchla") == nil, "sem correção automática: chinchla não vale")
	check(bank:match(q, "Gatos").id == "cat", "plural simples: gatos -> gato")
	check(bank:match(q, "axolotes").id == "axolotl", "plural: axolotes")
	check(bank:match(q, "cat").id == "cat", "cat")
	check(bank:match(q, "car") == nil, "car não deve virar cat (palavra curta)")
	check(bank:match(q, "dinossauro") == nil, "resposta fora do banco")
	check(bank:match(q, "") == nil, "vazio")

	-- 3. Pontuação e resposta repetida (nunca negativa)
	local subs = {
		{ playerId = 1, team = 1, text = "cachorro" },
		{ playerId = 2, team = 2, text = "dog" },
		{ playerId = 3, team = 3, text = "axolote" },
		{ playerId = 4, team = 4, text = "xyzabc" },
		{ playerId = 5, team = 5, text = "" },
	}
	local r, totals = Scoring.evaluate(bank, q, subs)
	check(r[1].sharedWith == 2 and r[2].sharedWith == 2, "duplicata detectada entre idiomas")
	check(r[1].points == 5, "comum repetido = 5 (obteve " .. tostring(r[1].points) .. ")")
	check(r[3].points == 100, "lendário sozinho = 100")
	check(r[4].invalid and r[4].points == 0, "inválida = 0")
	check(r[5].points == 0, "sem resposta = 0")

	local subs3 = {
		{ playerId = 1, team = 1, text = "axolote" },
		{ playerId = 2, team = 2, text = "axolotl" },
		{ playerId = 3, team = 3, text = "ajolote" },
	}
	local r3 = Scoring.evaluate(bank, q, subs3)
	check(r3[1].points == 60, "lendário x3 = 60 (obteve " .. r3[1].points .. ")")
	check(Scoring.applyDuplicate(25, 2) == 20, "incomum x2 = 20")
	check(Scoring.applyDuplicate(10, 8) == 5, "comum x8 = 5 (mínimo)")
	for _, base in ipairs({ 10, 25, 50, 75, 100, 150 }) do
		for n = 1, 8 do
			check(Scoring.applyDuplicate(base, n) > 0, "nunca negativo: " .. base .. " x" .. n)
		end
	end

	-- Secreta: a última lendária vira "s" e vale 150
	local secret = bank:match(q, "camaleão")
	check(secret and secret.tier == "s", "camaleão é Secreta")
	local rs = Scoring.evaluate(bank, q, { { playerId = 1, team = 1, text = "camaleao" } })
	check(rs[1].points == 150, "Secreta vale 150")
	check(Scoring.evaluate(bank, q, { { playerId = 1, team = 1, answerId = "axolotl" } })[1].points == 100, "confirmação por id")

	-- "você quis dizer"
	check(bank:match(q, "tarant") == nil, "tarant não é aceito direto")
	local sug = bank:suggest(q, "tarant")
	check(sug and sug.id == "tarantula", "tarant -> sugere tarântula")
	check(bank:suggest(q, "xyzqwk") == nil, "lixo não tem sugestão")
	check(bank:suggest(q, "ab") == nil, "curto demais não tem sugestão")

	-- times: colegas repetindo também são punidos
	local rt, tt = Scoring.evaluate(bank, q, {
		{ playerId = 1, team = 1, text = "gato" },
		{ playerId = 2, team = 1, text = "gato" },
		{ playerId = 3, team = 2, text = "ouriço" },
		{ playerId = 4, team = 2, text = "iguana" },
	})
	check(tt[1] == 2 * 5, "time 1 = 10 (obteve " .. tt[1] .. ")")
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

-- 5. Ranqueada
local Ranked = require("Ranked")
check(Ranked.tierFor(0).id == "bronze" and Ranked.tierFor(0).division == "III", "0 RP = Bronze III")
check(Ranked.tierFor(299).division == "I", "299 = Bronze I")
check(Ranked.tierFor(300).id == "silver", "300 = Prata")
check(Ranked.tierFor(5000).id == "legend", "5000 = Lenda")
local d = Ranked.computeDeltas({
	{ id = "a", rp = 500, place = 1, matchesThisSeason = 10, streak = 2 },
	{ id = "b", rp = 500, place = 2, matchesThisSeason = 10, streak = 0 },
})
check(d.a.delta == 20 + 8 and d.b.delta == -20, "1v1 igual: +28 (com sequência) / -20, obteve " .. d.a.delta .. "/" .. d.b.delta)
local d0 = Ranked.computeDeltas({
	{ id = "a", rp = 0, place = 2, matchesThisSeason = 0 },
	{ id = "b", rp = 0, place = 1, matchesThisSeason = 0 },
})
check(d0.a.delta == 0, "não fica negativo")
local pl = Ranked.placements({ { id = "x", score = 50 }, { id = "y", score = 80 }, { id = "z", score = 80 }, { id = "w", score = 999, left = true } })
check(pl.y == 1 and pl.z == 1 and pl.x == 3 and pl.w == 4, "colocações com empate e desistência")
local d4 = Ranked.computeDeltas({
	{ id = "1", rp = 800, place = 1, matchesThisSeason = 9 }, { id = "2", rp = 800, place = 2, matchesThisSeason = 9 },
	{ id = "3", rp = 800, place = 3, matchesThisSeason = 9 }, { id = "4", rp = 800, place = 4, matchesThisSeason = 9 },
})
check(d4["1"].delta > d4["2"].delta and d4["2"].delta > d4["3"].delta and d4["3"].delta > d4["4"].delta, "mesa de 4 ordenada")

-- 6. Cadeiras
local Chairs = require("Chairs")
local sum = 0
for _, o in ipairs(Chairs.odds()) do sum = sum + o.chance end
check(sum == 100, "chances somam 100%")
local seed = 1
local function nn() seed = (seed * 16807) % 2147483647; return seed / 2147483647 end
local function ri(a, b) return a + math.floor(nn() * (b - a + 1)) end
local pity, counts, maxGapEpic, gap = {}, {}, 0, 0
for i = 1, 20000 do
	local item = Chairs.roll(pity, nn, ri)
	counts[item.rarity] = (counts[item.rarity] or 0) + 1
	local order = Chairs.RARITY_BY_ID[item.rarity].order
	if order >= 3 then gap = 0 else gap = gap + 1 end
	if gap > maxGapEpic then maxGapEpic = gap end
end
check(maxGapEpic <= Chairs.PITY_EPIC - 1, "pity de Épico funciona (maior sequência sem: " .. maxGapEpic .. ")")
print(("Máquina (20 mil tiragens): comum %d, raro %d, épico %d, lendário %d, mítico %d"):format(counts.common or 0, counts.rare or 0, counts.epic or 0, counts.legendary or 0, counts.mythic or 0))
local offers, left = Chairs.hourlyShop(1765990800 + 100)
local offers2 = Chairs.hourlyShop(1765990800 + 200)
check(#offers == 4 and offers[1].id == offers2[1].id and left == 3500, "loja da hora estável dentro da hora")
local offers3 = Chairs.hourlyShop(1765990800 + 3700)
local changed = false
for i = 1, 4 do if offers3[i].id ~= offers[i].id then changed = true end end
print("Loja desta hora: " .. offers[1].id .. ", " .. offers[2].id .. ", " .. offers[3].id .. ", " .. offers[4].id .. (changed and " (muda na próxima hora)" or " (igual na próxima hora)"))

print(failures == 0 and "TODOS OS TESTES PASSARAM" or (failures .. " falha(s)"))
return failures
