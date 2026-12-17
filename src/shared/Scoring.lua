-- Pontuação de uma rodada, com o bônus negativo para respostas repetidas.

local Config = require(script and script.Parent.Config or "Config")
local QuestionBank = require(script and script.Parent.QuestionBank or "QuestionBank")

local Scoring = {}

local function lookup(tbl, n)
	local value = tbl[n]
	if value ~= nil then
		return value
	end
	local maxKey = 0
	for k in pairs(tbl) do
		if k > maxKey then
			maxKey = k
		end
	end
	return tbl[maxKey]
end

-- Pontos de uma resposta dada por `n` jogadores ao mesmo tempo.
function Scoring.applyDuplicate(basePoints, n)
	if n <= 1 then
		return basePoints
	end
	local mult = lookup(Config.DUPLICATE.MULTIPLIER, n)
	local penalty = lookup(Config.DUPLICATE.PENALTY, n)
	local points = math.floor(basePoints * mult + 0.5) + penalty
	return math.max(points, Config.DUPLICATE.MIN_ROUND_SCORE)
end

--[[
	Avalia uma rodada.
	bank        : QuestionBank
	question    : pergunta da rodada
	submissions : lista de { playerId = ..., team = número, text = "resposta digitada" }
	tierOverride: (opcional) mapa answerId -> tier, vindo da raridade dinâmica

	Retorna:
	results    : lista na mesma ordem, cada item com
	             playerId, team, answerId (ou nil), tier, basePoints, sharedWith, points
	teamTotals : mapa team -> pontos da rodada
]]
function Scoring.evaluate(bank, question, submissions, tierOverride)
	local results = {}
	-- conta quantos deram cada resposta (por time, se repetição entre colegas não for punida)
	local counts = {}
	for i, sub in ipairs(submissions) do
		local answer = nil
		if sub.text and sub.text ~= "" then
			answer = bank:match(question, sub.text)
		end
		local result = {
			playerId = sub.playerId,
			team = sub.team,
			answered = sub.text ~= nil and sub.text ~= "",
			answer = answer,
			answerId = answer and answer.id or nil,
		}
		results[i] = result
		if answer then
			counts[answer.id] = counts[answer.id] or { total = 0, teams = {} }
			local c = counts[answer.id]
			c.total = c.total + 1
			if not c.teams[sub.team] then
				c.teams[sub.team] = true
				c.distinctTeams = (c.distinctTeams or 0) + 1
			end
		end
	end

	local teamTotals = {}
	for _, result in ipairs(results) do
		local points
		if result.answer then
			local tierKey = (tierOverride and tierOverride[result.answerId]) or result.answer.tier
			local tier = QuestionBank.TIER_BY_KEY[tierKey]
			result.tier = tierKey
			result.basePoints = tier.points
			local c = counts[result.answerId]
			local n = Config.DUPLICATE.PUNISH_TEAMMATES and c.total or c.distinctTeams
			result.sharedWith = n
			points = Scoring.applyDuplicate(tier.points, n)
		elseif result.answered then
			result.invalid = true
			result.basePoints = Config.INVALID_POINTS
			result.sharedWith = 1
			points = Config.INVALID_POINTS
		else
			result.basePoints = Config.NO_ANSWER_POINTS
			result.sharedWith = 1
			points = Config.NO_ANSWER_POINTS
		end
		result.points = points
		teamTotals[result.team] = (teamTotals[result.team] or 0) + points
	end
	return results, teamTotals
end

-- Tier calculado pela frequência real (raridade dinâmica).
-- stats: mapa answerId -> quantas vezes foi respondida; total: total de respostas válidas.
function Scoring.dynamicTiers(stats, total)
	local cfg = Config.DYNAMIC_RARITY
	if not cfg.ENABLED or total < cfg.MIN_SAMPLES then
		return nil
	end
	local override = {}
	for answerId, count in pairs(stats) do
		local share = count / total
		for _, rule in ipairs(cfg.THRESHOLDS) do
			if share >= rule.minShare then
				override[answerId] = rule.tier
				break
			end
		end
	end
	return override
end

return Scoring
