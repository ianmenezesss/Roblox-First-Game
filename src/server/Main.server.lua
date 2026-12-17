-- Servidor principal: filas de cada modo, votação de temas, bots e início das partidas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local QuestionBank = require(Shared.QuestionBank)
local Localization = require(Shared.Localization)
local themes = require(Shared.Questions)

local PlayerData = require(script.Parent.PlayerData)
local RarityStats = require(script.Parent.RarityStats)
local Bots = require(script.Parent.Bots)
local Match = require(script.Parent.Match)

local bank = QuestionBank.new(themes)
print(("[MenteRara] %d temas, %d perguntas carregadas"):format(#bank.themes, #bank.questions))

PlayerData.init()
RarityStats.init()

---------------------------------------------------------------------------
-- Remotes
---------------------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
-- o folder só vai para o ReplicatedStorage depois de ter todos os remotes dentro (ver abaixo)

local function remote(className, name)
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotes
	return r
end

local GetLobbyData = remote("RemoteFunction", "GetLobbyData")
local SetLanguage = remote("RemoteEvent", "SetLanguage")
local JoinQueue = remote("RemoteEvent", "JoinQueue")
local LeaveQueue = remote("RemoteEvent", "LeaveQueue")
local SubmitAnswer = remote("RemoteEvent", "SubmitAnswer")
local MatchEvent = remote("RemoteEvent", "MatchEvent")
remotes.Parent = ReplicatedStorage

---------------------------------------------------------------------------
-- Idioma de cada jogador (detectado pelo Roblox, pode ser trocado no menu)
---------------------------------------------------------------------------
local languages = {}

local function languageOf(player)
	local lang = languages[player]
	if not lang then
		lang = Localization.fromLocaleId(player.LocaleId)
		languages[player] = lang
	end
	return lang
end

SetLanguage.OnServerEvent:Connect(function(player, lang)
	if table.find(Config.SUPPORTED_LANGUAGES, lang) then
		languages[player] = lang
	end
end)

GetLobbyData.OnServerInvoke = function(player)
	local lang = languageOf(player)
	local modes = {}
	for _, id in ipairs(Config.MODE_ORDER) do
		local m = Config.MODES[id]
		table.insert(modes, {
			id = id,
			label = Localization.get(lang, "mode_" .. id),
			players = m.bots and 1 or m.teams * m.teamSize,
		})
	end
	return {
		language = lang,
		languages = Config.SUPPORTED_LANGUAGES,
		strings = Localization.STRINGS[lang],
		modes = modes,
		themes = bank:listThemes(lang),
	}
end

---------------------------------------------------------------------------
-- Filas
---------------------------------------------------------------------------
local queues = {} -- [modeId] = lista de { player, themes, joinedAt }
for id in pairs(Config.MODES) do
	queues[id] = {}
end
local matchOf = {} -- [player] = Match
local recentQuestions = { list = {}, set = {} }

local function send(player, eventName, payload)
	if player.Parent == Players then
		MatchEvent:FireClient(player, eventName, payload)
	end
end

local function removeFromQueues(player)
	for _, queue in pairs(queues) do
		for i = #queue, 1, -1 do
			if queue[i].player == player then
				table.remove(queue, i)
			end
		end
	end
end

local function sanitizeThemes(list)
	local clean = {}
	if type(list) == "table" then
		for _, id in ipairs(list) do
			if type(id) == "string" and (id == "general" or bank.themeById[id]) and not table.find(clean, id) then
				table.insert(clean, id)
			end
			if #clean >= 20 then
				break
			end
		end
	end
	if #clean == 0 then
		clean = { "general" }
	end
	return clean
end

-- Votação: os temas mais escolhidos pelos jogadores da mesa vencem.
local function voteThemes(entries)
	local votes, best = {}, 0
	for _, e in ipairs(entries) do
		for _, id in ipairs(e.themes) do
			votes[id] = (votes[id] or 0) + 1
			best = math.max(best, votes[id])
		end
	end
	local chosen = {}
	for id, n in pairs(votes) do
		if n == best then
			table.insert(chosen, id)
		end
	end
	if table.find(chosen, "general") then
		return { "general" }
	end
	table.sort(chosen)
	return chosen
end

local function startMatch(modeId, entries, botCount)
	local mode = Config.MODES[modeId]
	local participants = {}
	for _, e in ipairs(entries) do
		table.insert(participants, { player = e.player, name = e.player.DisplayName, isBot = false })
	end
	for i = 1, botCount do
		table.insert(participants, { name = Bots.makeName(i), isBot = true })
	end
	-- times: distribui em sequência (1,2,1,2...) para equilibrar quem entrou primeiro
	for i, p in ipairs(participants) do
		p.team = ((i - 1) % mode.teams) + 1
	end

	local match
	match = Match.new({
		bank = bank,
		send = send,
		languageOf = languageOf,
		recentQuestions = recentQuestions,
		onFinished = function()
			for player, m in pairs(matchOf) do
				if m == match then
					matchOf[player] = nil
				end
			end
		end,
	}, modeId, participants, voteThemes(entries))

	for _, e in ipairs(entries) do
		matchOf[e.player] = match
	end
	task.spawn(function()
		local ok, err = pcall(function()
			match:run()
		end)
		if not ok then
			warn("[MenteRara] erro na partida: " .. tostring(err))
			for _, e in ipairs(entries) do
				matchOf[e.player] = nil
				send(e.player, "aborted", {})
			end
		end
	end)
end

JoinQueue.OnServerEvent:Connect(function(player, modeId, themeList)
	if matchOf[player] or type(modeId) ~= "string" or not Config.MODES[modeId] then
		return
	end
	removeFromQueues(player)
	local entry = { player = player, themes = sanitizeThemes(themeList), joinedAt = os.clock() }
	local mode = Config.MODES[modeId]
	if mode.bots then
		startMatch(modeId, { entry }, mode.teams * mode.teamSize - 1)
		return
	end
	table.insert(queues[modeId], entry)
end)

LeaveQueue.OnServerEvent:Connect(function(player)
	removeFromQueues(player)
	send(player, "queueLeft", {})
end)

SubmitAnswer.OnServerEvent:Connect(function(player, text)
	local match = matchOf[player]
	if match then
		match:submit(player, text)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	removeFromQueues(player)
	local match = matchOf[player]
	if match then
		match:playerLeft(player)
		matchOf[player] = nil
	end
	languages[player] = nil
end)

-- Laço do matchmaking
task.spawn(function()
	while true do
		task.wait(1)
		for modeId, queue in pairs(queues) do
			local mode = Config.MODES[modeId]
			local needed = mode.teams * mode.teamSize
			while #queue >= needed do
				local group = {}
				for _ = 1, needed do
					table.insert(group, table.remove(queue, 1))
				end
				startMatch(modeId, group, 0)
			end
			if #queue > 0 and os.clock() - queue[1].joinedAt >= Config.QUEUE_BOT_FILL_AFTER then
				-- pouca gente no servidor: completa com bots (essa partida não conta no ranking)
				local group = {}
				while #queue > 0 do
					table.insert(group, table.remove(queue, 1))
				end
				startMatch(modeId, group, needed - #group)
			end
			for _, e in ipairs(queue) do
				send(e.player, "queue", { count = #queue, needed = needed, mode = modeId })
			end
		end
	end
end)
