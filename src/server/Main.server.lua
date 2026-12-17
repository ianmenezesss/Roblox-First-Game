-- Servidor principal: monta o mapa, liga as mesas, a economia e o ranking.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local QuestionBank = require(Shared.QuestionBank)
local Localization = require(Shared.Localization)
local Cosmetics = require(Shared.Cosmetics)
local themes = require(Shared.Questions)

local PlayerData = require(script.Parent.PlayerData)
local RarityStats = require(script.Parent.RarityStats)
local World = require(script.Parent.World)
local Tables = require(script.Parent.Tables)
local Economy = require(script.Parent.Economy)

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
			name = item.name[lang] or item.name.en,
		})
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

Tables.init(world.tables, {
	bank = bank,
	send = send,
	languageOf = languageOf,
	recentQuestions = { list = {}, set = {} },
	themesOf = Economy.themesOf,
	badgeOf = function(player)
		local item = Economy.equippedItem(player, "badge")
		return item and item.icon or nil
	end,
	chairOf = function(player)
		return Economy.equippedItem(player, "chair")
	end,
})

remotes.SubmitAnswer.OnServerEvent:Connect(function(player, text)
	local match = Tables.matchOf(player)
	if match then
		match:submit(player, text)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	languages[player] = nil
end)

---------------------------------------------------------------------------
-- Quadro de ranking (top 10 em vitórias)
---------------------------------------------------------------------------
local nameCache = {}
local function nameOf(userId)
	if nameCache[userId] == nil then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		nameCache[userId] = ok and name or ("#" .. userId)
	end
	return nameCache[userId]
end

task.spawn(function()
	while true do
		local top = PlayerData.top("wins", 10)
		local lines = { "🏆 TOP 10" }
		for i, entry in ipairs(top) do
			table.insert(lines, ("%d. %s — %d"):format(i, nameOf(entry.userId), entry.value))
		end
		if #top == 0 then
			table.insert(lines, "...")
		end
		world.leaderboardLabel.Text = table.concat(lines, "\n")
		task.wait(60)
	end
end)
