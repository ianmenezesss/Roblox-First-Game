-- Uma partida: rodadas, coleta de respostas, revelação, eliminação (modo batalha) e resultado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Scoring = require(Shared.Scoring)
local TextNormalizer = require(Shared.TextNormalizer)

local Bots = require(script.Parent.Bots)
local PlayerData = require(script.Parent.PlayerData)
local RarityStats = require(script.Parent.RarityStats)

local MAX_ANSWER_LENGTH = 40

local Match = {}
Match.__index = Match

local TIER_NAME = {}
for _, t in ipairs(Config.TIERS) do
	TIER_NAME[t.key] = t.name
end

--[[
	deps = {
		bank = QuestionBank,
		send = function(player, eventName, payload),
		languageOf = function(player) -> "pt"/"en"/"es",
		recentQuestions = { list = {}, set = {} } (compartilhado pelo servidor),
		onFinished = function(match),
	}
	participants = lista de { player = Player|nil, name = string, isBot = bool, team = number }
]]
function Match.new(deps, modeId, participants, themeIds)
	local mode = Config.MODES[modeId]
	assert(mode, "modo inválido: " .. tostring(modeId))
	local self = setmetatable({}, Match)
	self.deps = deps
	self.bank = deps.bank
	self.mode = mode
	self.modeId = modeId
	self.themeIds = themeIds
	self.participants = {}
	self.byPlayer = {}
	self.rng = Random.new()
	self.round = 0
	self.finalStage = false
	self.hasBots = false
	for i, p in ipairs(participants) do
		local entry = {
			id = p.player and tostring(p.player.UserId) or ("bot" .. i),
			player = p.player,
			name = p.name,
			isBot = p.isBot,
			team = p.team,
			badge = p.badge,
			total = 0,
			alive = true,
			left = false,
		}
		if p.isBot then
			self.hasBots = true
		end
		table.insert(self.participants, entry)
		if p.player then
			self.byPlayer[p.player] = entry
		end
	end
	return self
end

function Match:humans()
	local list = {}
	for _, p in ipairs(self.participants) do
		if p.player and not p.left then
			table.insert(list, p)
		end
	end
	return list
end

function Match:alive()
	local list = {}
	for _, p in ipairs(self.participants) do
		if p.alive then
			table.insert(list, p)
		end
	end
	return list
end

function Match:broadcast(eventName, buildPayload)
	for _, p in ipairs(self:humans()) do
		local lang = self.deps.languageOf(p.player)
		local payload = type(buildPayload) == "function" and buildPayload(lang, p) or buildPayload
		self.deps.send(p.player, eventName, payload)
	end
end

function Match:roster()
	local list = {}
	for _, p in ipairs(self.participants) do
		table.insert(list, { id = p.id, name = p.name, team = p.team, isBot = p.isBot, total = p.total, alive = p.alive, badge = p.badge, isYou = false })
	end
	return list
end

function Match:totalRoundsLabel()
	if self.mode.elimination then
		return 0 -- desconhecido: depende das eliminações
	end
	return self.mode.rounds
end

-- Chamado pelo servidor quando o jogador envia uma tentativa.
-- data: texto digitado, ou { text = "..." }, { confirm = answerId } ("você quis dizer") ou { skip = true }.
-- Resposta fora da lista não trava: o jogador recebe "notfound" (ou uma sugestão) e tenta de novo.
function Match:submit(player, data)
	local entry = self.byPlayer[player]
	if not entry or not entry.alive or not self.accepting or not self.question then
		return
	end
	if self.answers[entry.id] ~= nil then
		return -- já travou a resposta desta rodada
	end
	local now = os.clock()
	if entry.lastTry and now - entry.lastTry < Config.ATTEMPTS.MIN_INTERVAL then
		return
	end
	entry.lastTry = now
	entry.tries = (entry.tries or 0) + 1
	if entry.tries > Config.ATTEMPTS.MAX_PER_ROUND then
		return
	end
	if type(data) == "string" then
		data = { text = data }
	end
	if type(data) ~= "table" then
		return
	end
	local question = self.question
	local lang = self.deps.languageOf(player)

	if data.skip == true then
		self.answers[entry.id] = { text = "", skipped = true }
		self.deps.send(player, "attempt", { status = "skipped" })
		self:broadcast("locked", { id = entry.id })
		return
	end

	local answer
	if type(data.confirm) == "string" then
		answer = question.answerById[data.confirm]
		-- só aceita a confirmação da sugestão que o servidor mandou para este jogador
		if not answer or entry.suggested ~= answer.id then
			return
		end
	elseif type(data.text) == "string" then
		local text = TextNormalizer.clip(data.text, MAX_ANSWER_LENGTH)
		if string.match(text, "^%s*$") then
			return
		end
		answer = self.bank:match(question, text)
		if not answer then
			local suggestion = Config.SUGGESTIONS and self.bank:suggest(question, text) or nil
			if suggestion then
				entry.suggested = suggestion.id
				self.deps.send(player, "attempt", {
					status = "suggest",
					text = text,
					suggestion = self.bank:getAnswerName(suggestion, lang),
					answerId = suggestion.id,
				})
			else
				self.deps.send(player, "attempt", { status = "notfound", text = text })
			end
			return
		end
	else
		return
	end

	self.answers[entry.id] = { answerId = answer.id }
	self.deps.send(player, "attempt", { status = "locked", answer = self.bank:getAnswerName(answer, lang) })
	self:broadcast("locked", { id = entry.id })
end

function Match:playerLeft(player)
	local entry = self.byPlayer[player]
	if entry then
		entry.left = true
		entry.alive = false
	end
end

function Match:pickQuestion()
	local avoid = {}
	for id in pairs(self.deps.recentQuestions.set) do
		avoid[id] = true
	end
	for _, p in ipairs(self:humans()) do
		for id in pairs(PlayerData.seenSet(p.player)) do
			avoid[id] = true
		end
	end
	for id in pairs(self.usedThisMatch or {}) do
		avoid[id] = true
	end
	local question = self.bank:pickQuestion(self.themeIds, avoid, function(a, b)
		return self.rng:NextInteger(a, b)
	end)
	-- memória do servidor
	local recent = self.deps.recentQuestions
	table.insert(recent.list, question.id)
	recent.set[question.id] = true
	while #recent.list > Config.RECENT_QUESTION_MEMORY do
		recent.set[table.remove(recent.list, 1)] = nil
	end
	self.usedThisMatch = self.usedThisMatch or {}
	self.usedThisMatch[question.id] = true
	return question
end

function Match:playRound()
	self.round += 1
	if self.deps.onRound then
		self.deps.onRound(self.round, self:totalRoundsLabel())
	end
	local question = self:pickQuestion()
	local okOverride, tierOverride = pcall(RarityStats.tierOverride, question.id)
	if not okOverride then
		tierOverride = nil
	end

	self.answers = {}
	self.question = question
	for _, p in ipairs(self.participants) do
		p.tries, p.lastTry, p.suggested = 0, nil, nil
	end
	self.accepting = true
	local alive = self:alive()
	local theme = self.bank.themeById[question.theme]

	self:broadcast("question", function(lang, viewer)
		return {
			round = self.round,
			totalRounds = self:totalRoundsLabel(),
			final = self.finalStage,
			text = self.bank:getQuestionText(question, lang),
			themeIcon = theme and theme.icon or "",
			themeName = theme and (theme.name[lang] or theme.name.en) or "",
			time = Config.ANSWER_TIME,
			canAnswer = viewer.alive,
		}
	end)

	for _, p in ipairs(alive) do
		if p.player then
			PlayerData.markSeen(p.player, question.id)
		elseif p.isBot then
			task.delay(Bots.thinkTime(self.rng, Config.ANSWER_TIME), function()
				if self.accepting and self.answers[p.id] == nil then
					local text = Bots.pickAnswer(self.bank, question, self.rng)
					self.answers[p.id] = { text = text or "", skipped = text == nil }
					self:broadcast("locked", { id = p.id })
				end
			end)
		end
	end

	-- espera todos responderem ou o tempo acabar
	local deadline = os.clock() + Config.ANSWER_TIME
	while os.clock() < deadline do
		local everyone = true
		for _, p in ipairs(alive) do
			if not p.left and self.answers[p.id] == nil then
				everyone = false
				break
			end
		end
		if everyone then
			break
		end
		task.wait(0.25)
	end
	self.accepting = false
	self.question = nil

	-- pontuação
	local submissions = {}
	for _, p in ipairs(alive) do
		local a = self.answers[p.id]
		table.insert(submissions, { playerId = p.id, team = p.team, text = a and a.text, answerId = a and a.answerId })
	end
	local results = Scoring.evaluate(self.bank, question, submissions, tierOverride)
	local byId = {}
	for _, p in ipairs(self.participants) do
		byId[p.id] = p
	end
	local humanAnswers = {}
	for _, r in ipairs(results) do
		local p = byId[r.playerId]
		p.total += r.points
		r.total = p.total
		if r.answerId and p.player then
			table.insert(humanAnswers, r.answerId)
		end
	end
	RarityStats.record(question.id, humanAnswers)

	-- revelação (o nome mostrado é o do banco, no idioma de quem vê;
	-- texto digitado só aparece para o próprio autor, então não precisa de filtro de chat)
	self:broadcast("reveal", function(lang, viewer)
		local rows = {}
		for _, r in ipairs(results) do
			local p = byId[r.playerId]
			local shown
			if r.answer then
				shown = self.bank:getAnswerName(r.answer, lang)
			elseif r.invalid and viewer.id == r.playerId then
				shown = self.answers[r.playerId] and self.answers[r.playerId].text
			end
			local given = self.answers[r.playerId]
			table.insert(rows, {
				id = r.playerId,
				name = p.name,
				team = p.team,
				badge = p.badge,
				isYou = viewer.id == r.playerId,
				answer = shown,
				invalid = r.invalid or false,
				answered = r.answered,
				tier = r.tier and TIER_NAME[r.tier] or nil,
				skipped = given ~= nil and given.skipped == true,
				basePoints = r.basePoints,
				sharedWith = r.sharedWith,
				points = r.points,
				total = r.total,
			})
		end
		-- mais raras primeiro (como numa revelação de cartas)
		table.sort(rows, function(a, b)
			return (a.basePoints or 0) < (b.basePoints or 0)
		end)
		return { round = self.round, question = self.bank:getQuestionText(question, lang), rows = rows }
	end)
	task.wait(Config.REVEAL_TIME)
end

function Match:eliminateLowest()
	local alive = self:alive()
	table.sort(alive, function(a, b)
		if a.total ~= b.total then
			return a.total < b.total
		end
		return self.rng:NextNumber() < 0.5
	end)
	local out = alive[1]
	out.alive = false
	self:broadcast("eliminated", { id = out.id, name = out.name })
	task.wait(2)
end

function Match:isOver()
	if #self:humans() == 0 then
		return true
	end
	if self.mode.elimination then
		return self.finalStage and self.finalRoundsPlayed >= self.mode.finalRounds
	end
	return self.round >= self.mode.rounds
end

function Match:teamTotals()
	local totals = {}
	for _, p in ipairs(self.participants) do
		if not self.mode.elimination or p.alive then
			totals[p.team] = (totals[p.team] or 0) + p.total
		end
	end
	return totals
end

function Match:finish()
	local totals = self:teamTotals()
	local bestTeam, bestScore, tie = nil, -math.huge, false
	for team, score in pairs(totals) do
		if score > bestScore then
			bestTeam, bestScore, tie = team, score, false
		elseif score == bestScore then
			tie = true
		end
	end
	local winnerTeam = (not tie) and bestTeam or nil

	-- vitórias contra bots não entram no ranking (evita farm)
	local countsForRanking = not self.hasBots
	for _, p in ipairs(self:humans()) do
		local won = winnerTeam ~= nil and p.team == winnerTeam
		local coins = 5 + math.max(0, math.floor(p.total / 20)) + (won and 20 or 0)
		PlayerData.recordMatch(p.player, won and countsForRanking, countsForRanking and p.total or 0, coins)
		p.coins = coins
		p.won = won
	end

	local teamMode = self.mode.teamSize > 1
	self:broadcast("finished", function(_, viewer)
		return {
			winnerTeam = winnerTeam,
			teamMode = teamMode,
			totals = totals,
			roster = self:roster(),
			youWon = viewer.won,
			coins = viewer.coins or 0,
		}
	end)
end

function Match:run()
	self:broadcast("start", function()
		return { mode = self.modeId, themes = self.themeIds, roster = self:roster() }
	end)
	task.wait(Config.INTERMISSION)
	self.finalRoundsPlayed = 0
	while not self:isOver() do
		self:playRound()
		if self.mode.elimination then
			if self.finalStage then
				self.finalRoundsPlayed += 1
			elseif self.round >= 2 then
				self:eliminateLowest()
				if #self:alive() <= 2 then
					self.finalStage = true
					-- a final começa do zero entre os 2 que sobraram
					for _, p in ipairs(self:alive()) do
						p.total = 0
					end
					self:broadcast("final", { roster = self:roster() })
					task.wait(3)
				end
			end
		end
		self:broadcast("scores", { roster = self:roster() })
		task.wait(1)
	end
	if #self:humans() > 0 then
		self:finish()
	end
	if self.deps.onFinished then
		self.deps.onFinished(self)
	end
end

return Match
