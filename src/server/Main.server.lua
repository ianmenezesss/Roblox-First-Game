-- Servidor principal: monta o mapa (ilhas), liga as mesas, a ranqueada, o parkour,
-- a economia (loja, Máquina de Cadeiras, Loja da Hora) e o top global.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ProximityPromptService = game:GetService("ProximityPromptService")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local QuestionBank = require(Shared.QuestionBank)
local Localization = require(Shared.Localization)
local Cosmetics = require(Shared.Cosmetics)
local Chairs = require(Shared.Chairs)
local Ranked = require(Shared.Ranked)
local themes = require(Shared.Questions)

local PlayerData = require(script.Parent.PlayerData)
local RarityStats = require(script.Parent.RarityStats)
local World = require(script.Parent.World)
local Tables = require(script.Parent.Tables)
local Economy = require(script.Parent.Economy)
local RankedService = require(script.Parent.RankedService)
local Parkour = require(script.Parent.Parkour)
local ChairFx = require(script.Parent.ChairFx)

local bank = QuestionBank.new(themes)
print(("[NinguemDisse] %d temas, %d perguntas carregadas"):format(#bank.themes, #bank.questions))

---------------------------------------------------------------------------
-- Remotes (o folder só entra no ReplicatedStorage com todos os remotes dentro)
---------------------------------------------------------------------------
local remotesFolder = Instance.new("Folder")
remotesFolder.Name = "Remotes"
local remotes = {}
local function remote(className, name)
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotesFolder
	remotes[name] = r
	return r
end
remote("RemoteFunction", "GetLobbyData")
remote("RemoteEvent", "SetLanguage")
remote("RemoteEvent", "SubmitAnswer")
remote("RemoteEvent", "MatchEvent")
remote("RemoteFunction", "GetProfile")
remote("RemoteEvent", "ProfileChanged")
remote("RemoteFunction", "BuyItem")
remote("RemoteFunction", "EquipItem")
remote("RemoteFunction", "ClaimChest")
remote("RemoteFunction", "GetDaily")
remote("RemoteFunction", "AnswerDaily")
remote("RemoteEvent", "SetThemes")
remote("RemoteEvent", "JoinRanked")
remote("RemoteEvent", "LeaveRanked")
remote("RemoteFunction", "GetRankedInfo")
remote("RemoteFunction", "SpinGacha")
remote("RemoteFunction", "GetChairShop")
remote("RemoteFunction", "BuyChair")
remote("RemoteFunction", "Teleport")
remote("RemoteEvent", "TableAction")
remotesFolder.Parent = ReplicatedStorage

---------------------------------------------------------------------------
-- Idioma (detectado pelo Roblox, pode ser trocado nas Configurações)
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

remotes.SetLanguage.OnServerEvent:Connect(function(player, lang)
	if table.find(Config.SUPPORTED_LANGUAGES, lang) then
		languages[player] = lang
		Economy.applyTitle(player)
	end
end)

remotes.GetLobbyData.OnServerInvoke = function(player)
	local lang = languageOf(player)
	local items = {}
	for _, item in ipairs(Cosmetics.ITEMS) do
		table.insert(items, {
			id = item.id, slot = item.slot, price = item.price, icon = item.icon, color = item.color,
			reward = item.reward, name = item.name[lang] or item.name.en,
		})
	end
	for _, item in ipairs(Chairs.ITEMS) do
		table.insert(items, {
			id = item.id, slot = "chair", rarity = item.rarity, color = item.color, effect = item.effect,
			name = item.name[lang] or item.name.en,
		})
	end
	local rarities = {}
	for _, r in ipairs(Chairs.RARITIES) do
		table.insert(rarities, { id = r.id, chance = r.chance, color = r.color, refund = r.refund })
	end
	local modes = {}
	for _, id in ipairs(Config.MODE_ORDER) do
		modes[id] = Localization.get(lang, "mode_" .. id)
	end
	return {
		language = lang,
		languages = Config.SUPPORTED_LANGUAGES,
		strings = Localization.STRINGS[lang],
		modes = modes,
		themes = bank:listThemes(lang),
		items = items,
		rarities = rarities,
		rankedTiers = Config.RANKED.TIERS,
		placementMatches = Config.RANKED.PLACEMENT_MATCHES,
	}
end

---------------------------------------------------------------------------
-- Sistemas
---------------------------------------------------------------------------
PlayerData.init()
RarityStats.init()

local world = World.build()

local function send(player, eventName, payload)
	if player.Parent == Players then
		remotes.MatchEvent:FireClient(player, eventName, payload)
	end
end

Economy.init({
	bank = bank,
	languageOf = languageOf,
	remotes = remotes,
	onChairChanged = function(player)
		Tables.refreshChair(player)
	end,
})

local recentQuestions = { list = {}, set = {} }
local function badgeOf(player)
	local item = Economy.equippedItem(player, "badge")
	return item and item.icon or nil
end
local function chairOf(player)
	return Economy.equippedItem(player, "chair")
end

Tables.init(world.tables, {
	bank = bank,
	send = send,
	languageOf = languageOf,
	recentQuestions = recentQuestions,
	themesOf = Economy.themesOf,
	badgeOf = badgeOf,
	chairOf = chairOf,
	onSeated = function(player)
		-- sentou numa mesa normal: sai da fila ranqueada
		RankedService.leaveQueue(player)
	end,
})

---------------------------------------------------------------------------
-- Top global (pontos de ranque) com nomes
---------------------------------------------------------------------------
local nameCache = {}
local function nameOf(userId)
	if nameCache[userId] == nil then
		local player = Players:GetPlayerByUserId(userId)
		if player then
			nameCache[userId] = player.DisplayName
		else
			local ok, name = pcall(function()
				return Players:GetNameFromUserIdAsync(userId)
			end)
			nameCache[userId] = ok and name or ("#" .. userId)
		end
	end
	return nameCache[userId]
end

local topCache, topCacheAt = {}, -math.huge
local function topRp()
	if os.clock() - topCacheAt > 30 then
		topCacheAt = os.clock()
		local list = {}
		for _, entry in ipairs(PlayerData.top("rp", 50)) do
			table.insert(list, { userId = entry.userId, name = nameOf(entry.userId), value = entry.value })
		end
		topCache = list
	end
	return topCache
end

RankedService.init({
	bank = bank,
	send = send,
	languageOf = languageOf,
	recentQuestions = recentQuestions,
	badgeOf = badgeOf,
	tablesFolder = world.tables,
	remotes = remotes,
	arenaReturn = World.AREAS.ranked,
	isBusyElsewhere = function(player)
		return Tables.matchOf(player) ~= nil
	end,
	topRp = topRp,
	paintSeat = function(seat, player)
		ChairFx.paint(seat, player and chairOf(player) or nil)
	end,
})

remotes.SubmitAnswer.OnServerEvent:Connect(function(player, text)
	local match = Tables.matchOf(player) or RankedService.matchOf(player)
	if match then
		match:submit(player, text)
	end
end)

---------------------------------------------------------------------------
-- Parkour (Torre do Cérebro)
---------------------------------------------------------------------------
Parkour.init(world.parkour, function(player, cp)
	send(player, "toast", { key = "parkour_checkpoint", value = cp })
end)

ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
	local action = prompt:GetAttribute("Action")
	if action == "parkourReward" then
		local ok, result = Parkour.claimReward(player)
		if ok then
			send(player, "toast", { key = "parkour_reward", value = result })
		else
			send(player, "toast", { key = "parkour_" .. tostring(result) })
		end
	elseif action == "parkourCheckpoint" then
		if not Parkour.teleportToCheckpoint(player) then
			send(player, "toast", { key = "parkour_nocheckpoint" })
		end
	end
end)

---------------------------------------------------------------------------
-- Teleporte entre as ilhas (botão Áreas na HUD)
---------------------------------------------------------------------------
remotes.Teleport.OnServerInvoke = function(player, areaId)
	local target = World.AREAS[areaId]
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not target or not humanoid or humanoid.Health <= 0 then
		return false
	end
	if Tables.matchOf(player) or RankedService.matchOf(player) then
		return false, "inMatch"
	end
	if humanoid.SeatPart then
		humanoid.Sit = false
		task.wait(0.1)
	end
	character:PivotTo(CFrame.new(target + Vector3.new(math.random(-4, 4), 0, math.random(-4, 4))))
	return true
end

Players.PlayerRemoving:Connect(function(player)
	languages[player] = nil
end)

-- Painel da mesa (quando a pessoa está sentada)
remotes.TableAction.OnServerEvent:Connect(function(player, action, arg)
	if action == "bots" then
		Tables.playWithBots(player)
	elseif action == "themes" then
		Tables.setThemes(player, arg)
	elseif action == "ready" then
		Tables.setReady(player)
	end
end)

-- Vitrine da Hora: relógio e cadeiras que trocam a cada hora
task.spawn(function()
	while true do
		local ok, err = pcall(World.tickShowcase, os.time())
		if not ok then
			warn("[NinguemDisse] vitrine: " .. tostring(err))
		end
		task.wait(1)
	end
end)

---------------------------------------------------------------------------
-- Placar gigante na Arena Ranqueada (top 10 da temporada)
---------------------------------------------------------------------------
task.spawn(function()
	while true do
		local top = topRp()

		local lines = { ("🏆 TOP GLOBAL — S%d"):format(Config.RANKED.SEASON) }
		for i = 1, math.min(10, #top) do
			local entry = top[i]
			local tier = Ranked.tierFor(entry.value)
			table.insert(lines, ("%d. %s %s — %d"):format(i, tier.icon, entry.name, entry.value))
		end
		if #top == 0 then
			table.insert(lines, "...")
		end
		for _, board in ipairs(world.boards) do
			board.Text = table.concat(lines, "\n")
		end
		task.wait(30)
	end
end)
