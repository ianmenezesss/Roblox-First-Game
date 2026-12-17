-- Dados salvos de cada jogador: moedas, vitórias, sequência, recorde e perguntas já vistas.
-- Também alimenta os rankings (OrderedDataStore).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local SafeDataStore = require(script.Parent.SafeDataStore)

local PlayerData = {}

local STORE_NAME = "MenteRara_Players_v1"
local store = SafeDataStore.get(STORE_NAME)
local boards = {
	wins = SafeDataStore.getOrdered("MenteRara_Wins_v1"),
	bestStreak = SafeDataStore.getOrdered("MenteRara_Streak_v1"),
	bestScore = SafeDataStore.getOrdered("MenteRara_Score_v1"),
	rp = SafeDataStore.getOrdered("NinguemDisse_RP_S" .. Config.RANKED.SEASON),
}

local cache = {} -- [userId] = data

local function defaultData()
	return {
		coins = 0,
		wins = 0,
		matches = 0,
		streak = 0,
		bestStreak = 0,
		bestScore = 0,
		seen = {}, -- lista dos ids das últimas perguntas vistas
		owned = {}, -- [itemId] = true
		equipped = {}, -- [slot] = itemId
		lastChest = 0, -- os.time() do último baú
		dailyKey = "", -- data (UTC) da última pergunta diária respondida
		themes = { "general" }, -- temas preferidos (votam quando a partida começa)
		-- ranqueada
		rp = Config.RANKED.START_RP,
		rankedSeason = Config.RANKED.SEASON,
		rankedMatches = 0, -- partidas ranqueadas nesta temporada
		rankedWins = 0,
		rankedStreak = 0,
		rankedBestRp = 0,
		rankedPending = 0, -- penalidade guardada se sair no meio de uma ranqueada
		-- cadeiras
		pity = { sinceEpic = 0, sinceLegendary = 0 },
		-- parkour
		parkourCheckpoint = 0,
		parkourRewardDay = "",
	}
end

local function withRetries(fn)
	for attempt = 1, 3 do
		local ok, result = pcall(fn)
		if ok then
			return true, result
		end
		warn("[PlayerData] tentativa " .. attempt .. " falhou: " .. tostring(result))
		task.wait(attempt)
	end
	return false
end

function PlayerData.load(player)
	local ok, saved = withRetries(function()
		return store:GetAsync(tostring(player.UserId))
	end)
	local data = defaultData()
	if ok and type(saved) == "table" then
		for k, v in pairs(saved) do
			data[k] = v
		end
	end
	data._loaded = ok -- se falhou, não salva por cima de dados bons
	-- nova temporada: zera a ranqueada
	if data.rankedSeason ~= Config.RANKED.SEASON then
		data.rankedSeason = Config.RANKED.SEASON
		data.rp = Config.RANKED.START_RP
		data.rankedMatches = 0
		data.rankedWins = 0
		data.rankedStreak = 0
		data.rankedPending = 0
	end
	-- saiu no meio de uma ranqueada da última vez: aplica a penalidade agora
	if (data.rankedPending or 0) > 0 then
		data.rp = math.max(0, data.rp - data.rankedPending)
		data.rankedStreak = 0
		data.rankedPending = 0
	end
	cache[player.UserId] = data
	PlayerData.updateLeaderstats(player)
	return data
end

function PlayerData.get(player)
	return cache[player.UserId]
end

function PlayerData.save(player)
	local data = cache[player.UserId]
	if not data or not data._loaded then
		return
	end
	local copy = table.clone(data)
	copy._loaded = nil
	withRetries(function()
		store:SetAsync(tostring(player.UserId), copy)
	end)
	for key, board in pairs(boards) do
		local value = data[key]
		if type(value) == "number" and value > 0 then
			pcall(function()
				board:SetAsync(tostring(player.UserId), value)
			end)
		end
	end
end

-- Avisado quando moedas/estatísticas mudam (Economy usa para atualizar a HUD).
PlayerData.changed = Instance.new("BindableEvent")

function PlayerData.updateLeaderstats(player)
	local data = cache[player.UserId]
	if not data then
		return
	end
	local stats = player:FindFirstChild("leaderstats")
	if not stats then
		stats = Instance.new("Folder")
		stats.Name = "leaderstats"
		stats.Parent = player
		for _, name in ipairs({ "Wins", "Streak", "Coins" }) do
			local v = Instance.new("IntValue")
			v.Name = name
			v.Parent = stats
		end
	end
	stats.Wins.Value = data.wins
	stats.Streak.Value = data.streak
	stats.Coins.Value = data.coins
	PlayerData.changed:Fire(player)
end

function PlayerData.seenSet(player)
	local data = cache[player.UserId]
	local set = {}
	if data then
		for _, id in ipairs(data.seen) do
			set[id] = true
		end
	end
	return set
end

function PlayerData.markSeen(player, questionId)
	local data = cache[player.UserId]
	if not data then
		return
	end
	table.insert(data.seen, questionId)
	while #data.seen > Config.PLAYER_SEEN_MEMORY do
		table.remove(data.seen, 1)
	end
end

-- Chamado no fim da partida.
function PlayerData.recordMatch(player, won, score, coins)
	local data = cache[player.UserId]
	if not data then
		return
	end
	data.matches += 1
	data.coins += coins
	if won then
		data.wins += 1
		data.streak += 1
		data.bestStreak = math.max(data.bestStreak, data.streak)
	else
		data.streak = 0
	end
	data.bestScore = math.max(data.bestScore, score)
	PlayerData.updateLeaderstats(player)
end

-- Top N de um ranking ("wins", "bestStreak" ou "bestScore").
function PlayerData.top(boardName, count)
	local board = boards[boardName]
	if not board then
		return {}
	end
	local ok, pages = pcall(function()
		return board:GetSortedAsync(false, count or 10)
	end)
	if not ok then
		return {}
	end
	local list = {}
	for _, entry in ipairs(pages:GetCurrentPage()) do
		table.insert(list, { userId = tonumber(entry.key), value = entry.value })
	end
	return list
end

function PlayerData.init()
	Players.PlayerAdded:Connect(PlayerData.load)
	for _, p in ipairs(Players:GetPlayers()) do
		task.spawn(PlayerData.load, p)
	end
	Players.PlayerRemoving:Connect(function(player)
		PlayerData.save(player)
		cache[player.UserId] = nil
	end)
	game:BindToClose(function()
		for _, p in ipairs(Players:GetPlayers()) do
			PlayerData.save(p)
		end
	end)
	-- autosave
	task.spawn(function()
		while true do
			task.wait(120)
			for _, p in ipairs(Players:GetPlayers()) do
				PlayerData.save(p)
			end
		end
	end)
end

return PlayerData
