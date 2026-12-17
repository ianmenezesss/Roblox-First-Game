-- Moedas, loja de cosméticos, inventário, baú grátis, pergunta diária,
-- temas preferidos e título acima da cabeça.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Cosmetics = require(Shared.Cosmetics)
local TextNormalizer = require(ReplicatedStorage.Shared.TextNormalizer)
local Scoring = require(Shared.Scoring)
local Chairs = require(Shared.Chairs)

local PlayerData = require(script.Parent.PlayerData)

local Economy = {}

local bank, languageOf, remotes, onChairChanged

local function profileOf(player)
	local data = PlayerData.get(player)
	if not data then
		return nil
	end
	local chestWait = math.max(0, (data.lastChest or 0) + Cosmetics.CHEST_COOLDOWN - os.time())
	return {
		coins = data.coins,
		wins = data.wins,
		matches = data.matches,
		streak = data.streak,
		bestStreak = data.bestStreak,
		bestScore = data.bestScore,
		owned = data.owned,
		equipped = data.equipped,
		chestWait = chestWait,
		dailyDone = data.dailyKey == os.date("!%Y-%m-%d"),
		themes = data.themes,
		rp = data.rp,
		rankedMatches = data.rankedMatches,
		rankedWins = data.rankedWins,
		rankedStreak = data.rankedStreak,
		pity = data.pity,
		parkourCheckpoint = data.parkourCheckpoint,
	}
end

local function push(player)
	local profile = profileOf(player)
	if profile then
		remotes.ProfileChanged:FireClient(player, profile)
	end
end

function Economy.equippedItem(player, slot)
	local data = PlayerData.get(player)
	local id = data and data.equipped[slot]
	return id and Cosmetics.BY_ID[id] or nil
end

function Economy.themesOf(player)
	local data = PlayerData.get(player)
	return (data and data.themes) or { "general" }
end

---------------------------------------------------------------------------
-- Título acima da cabeça
---------------------------------------------------------------------------
local function applyTitle(player)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	local old = head:FindFirstChild("TitleGui")
	if old then
		old:Destroy()
	end
	local item = Economy.equippedItem(player, "title")
	if not item then
		return
	end
	local gui = Instance.new("BillboardGui")
	gui.Name = "TitleGui"
	gui.Size = UDim2.fromOffset(220, 30)
	gui.StudsOffset = Vector3.new(0, 2.6, 0)
	gui.MaxDistance = 80
	gui.AlwaysOnTop = false
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextStrokeTransparency = 0.2
	label.TextColor3 = Color3.fromRGB(item.color[1], item.color[2], item.color[3])
	-- o título aparece no idioma de quem está usando
	label.Text = item.name[languageOf(player)] or item.name.en
	label.Parent = gui
	gui.Parent = head
end

---------------------------------------------------------------------------
-- Pergunta diária (a mesma para o mundo todo no mesmo dia UTC)
---------------------------------------------------------------------------
local function dailyQuestion()
	local key = os.date("!%Y-%m-%d")
	local y, m, d = key:match("(%d+)-(%d+)-(%d+)")
	local seed = tonumber(y) * 372 + tonumber(m) * 31 + tonumber(d)
	local index = (seed * 7919) % #bank.questions + 1
	return bank.questions[index], key
end

function Economy.init(deps)
	bank = deps.bank
	languageOf = deps.languageOf
	remotes = deps.remotes
	onChairChanged = deps.onChairChanged

	remotes.GetProfile.OnServerInvoke = profileOf

	remotes.BuyItem.OnServerInvoke = function(player, itemId)
		local data = PlayerData.get(player)
		local item = Cosmetics.BY_ID[itemId]
		-- cadeiras saem na Máquina ou na Loja da Hora; títulos de recompensa não se compram
		if not data or not item or item.reward or item.slot == "chair" or not item.price then
			return false, "invalid"
		end
		if data.owned[itemId] then
			return false, "owned"
		end
		if data.coins < item.price then
			return false, "noCoins"
		end
		data.coins -= item.price
		data.owned[itemId] = true
		data.equipped[item.slot] = itemId
		PlayerData.updateLeaderstats(player)
		if item.slot == "title" then
			applyTitle(player)
		elseif item.slot == "chair" then
			onChairChanged(player)
		end
		push(player)
		return true
	end

	remotes.EquipItem.OnServerInvoke = function(player, slot, itemId)
		local data = PlayerData.get(player)
		if not data or not table.find(Cosmetics.SLOTS, slot) then
			return false
		end
		if itemId == nil then
			data.equipped[slot] = nil
		else
			local item = Cosmetics.BY_ID[itemId]
			if not item or item.slot ~= slot or not data.owned[itemId] then
				return false
			end
			data.equipped[slot] = itemId
		end
		if slot == "title" then
			applyTitle(player)
		elseif slot == "chair" then
			onChairChanged(player)
		end
		push(player)
		return true
	end

	remotes.ClaimChest.OnServerInvoke = function(player)
		local data = PlayerData.get(player)
		if not data then
			return false
		end
		local wait = (data.lastChest or 0) + Cosmetics.CHEST_COOLDOWN - os.time()
		if wait > 0 then
			return false, wait
		end
		local coins = Random.new():NextInteger(Cosmetics.CHEST_MIN, Cosmetics.CHEST_MAX)
		data.lastChest = os.time()
		data.coins += coins
		PlayerData.updateLeaderstats(player)
		push(player)
		return true, coins
	end

	remotes.GetDaily.OnServerInvoke = function(player)
		local q, key = dailyQuestion()
		local data = PlayerData.get(player)
		return {
			text = bank:getQuestionText(q, languageOf(player)),
			done = data ~= nil and data.dailyKey == key,
		}
	end

	remotes.AnswerDaily.OnServerInvoke = function(player, text)
		local data = PlayerData.get(player)
		local q, key = dailyQuestion()
		if not data or data.dailyKey == key or type(text) ~= "string" then
			return nil
		end
		text = TextNormalizer.clip(text, 40)
		local results = Scoring.evaluate(bank, q, { { playerId = "me", team = 1, text = text } })
		local r = results[1]
		local coins = math.max(0, math.floor(r.points * Cosmetics.DAILY_MULTIPLIER))
		data.dailyKey = key
		data.coins += coins
		PlayerData.updateLeaderstats(player)
		push(player)
		local tierName
		for _, t in ipairs(Config.TIERS) do
			if t.key == r.tier then
				tierName = t.name
			end
		end
		return {
			answer = r.answer and bank:getAnswerName(r.answer, languageOf(player)) or nil,
			tier = tierName,
			coins = coins,
		}
	end

	remotes.SetThemes.OnServerEvent:Connect(function(player, list)
		local data = PlayerData.get(player)
		if not data or type(list) ~= "table" then
			return
		end
		local clean = {}
		for _, id in ipairs(list) do
			if type(id) == "string" and (id == "general" or bank.themeById[id]) and not table.find(clean, id) then
				table.insert(clean, id)
			end
			if #clean >= 20 then
				break
			end
		end
		if #clean == 0 or table.find(clean, "general") then
			clean = { "general" }
		end
		data.themes = clean
		push(player)
	end)

	-------------------------------------------------------------------
	-- Máquina de Cadeiras (gacha só com moedas do jogo; chances visíveis)
	-------------------------------------------------------------------
	local rng = Random.new()
	local function nextNumber()
		return rng:NextNumber()
	end
	local function randInt(a, b)
		return rng:NextInteger(a, b)
	end

	remotes.SpinGacha.OnServerInvoke = function(player, count)
		local data = PlayerData.get(player)
		count = (count == 10) and 10 or 1
		local cost = count == 10 and Chairs.SPIN10_COST or Chairs.SPIN_COST
		if not data then
			return false, "invalid"
		end
		if data.coins < cost then
			return false, "noCoins"
		end
		data.coins -= cost
		data.pity = data.pity or { sinceEpic = 0, sinceLegendary = 0 }
		local results = {}
		local refund = 0
		for _ = 1, count do
			local item = Chairs.roll(data.pity, nextNumber, randInt)
			local duplicate = data.owned[item.id] == true
			local coins = 0
			if duplicate then
				coins = Chairs.RARITY_BY_ID[item.rarity].refund
				refund += coins
			end
			data.owned[item.id] = true
			table.insert(results, { id = item.id, rarity = item.rarity, duplicate = duplicate, coins = coins })
		end
		data.coins += refund
		PlayerData.updateLeaderstats(player)
		push(player)
		return true, results
	end

	remotes.GetChairShop.OnServerInvoke = function(player)
		local offers, secondsLeft = Chairs.hourlyShop(os.time())
		local data = PlayerData.get(player)
		for _, offer in ipairs(offers) do
			offer.owned = data ~= nil and data.owned[offer.id] == true
			offer.rarity = Chairs.BY_ID[offer.id].rarity
		end
		return {
			offers = offers,
			secondsLeft = secondsLeft,
			odds = Chairs.odds(),
			spinCost = Chairs.SPIN_COST,
			spin10Cost = Chairs.SPIN10_COST,
			pityEpic = Chairs.PITY_EPIC,
			pityLegendary = Chairs.PITY_LEGENDARY,
		}
	end

	remotes.BuyChair.OnServerInvoke = function(player, itemId)
		local data = PlayerData.get(player)
		if not data then
			return false, "invalid"
		end
		local offers = Chairs.hourlyShop(os.time())
		local offer
		for _, o in ipairs(offers) do
			if o.id == itemId then
				offer = o
			end
		end
		if not offer then
			return false, "expired"
		end
		if data.owned[itemId] then
			return false, "owned"
		end
		if data.coins < offer.price then
			return false, "noCoins"
		end
		data.coins -= offer.price
		data.owned[itemId] = true
		data.equipped.chair = itemId
		PlayerData.updateLeaderstats(player)
		onChairChanged(player)
		push(player)
		return true
	end

	PlayerData.changed.Event:Connect(push)

	local function onCharacter(player)
		player.CharacterAdded:Connect(function()
			task.wait(1)
			applyTitle(player)
		end)
		if player.Character then
			applyTitle(player)
		end
	end
	Players.PlayerAdded:Connect(onCharacter)
	for _, p in ipairs(Players:GetPlayers()) do
		onCharacter(p)
	end
end

Economy.applyTitle = applyTitle

return Economy
