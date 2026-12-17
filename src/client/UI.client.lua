-- HUD do jogador: moedas, botões (Loja, Inventário, Estatísticas, Configurações, Temas),
-- baú grátis, pergunta diária, placas das mesas e a tela da partida.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {}
for _, name in ipairs({ "GetLobbyData", "SetLanguage", "SubmitAnswer", "MatchEvent", "GetProfile", "ProfileChanged",
	"BuyItem", "EquipItem", "ClaimChest", "GetDaily", "AnswerDaily", "SetThemes" }) do
	Remotes[name] = RemotesFolder:WaitForChild(name)
end

local player = Players.LocalPlayer
local myId = tostring(player.UserId)
local lobby = Remotes.GetLobbyData:InvokeServer()
local S = lobby.strings
local profile
repeat
	profile = Remotes.GetProfile:InvokeServer()
	if not profile then
		task.wait(1)
	end
until profile

local signUpdaters = {} -- placas das mesas (redesenhadas ao trocar de idioma)
local inMatch = false
local seated = false
local currentMode = nil

local TIER_COLORS = {}
for _, t in ipairs(Config.TIERS) do
	TIER_COLORS[t.name] = Color3.fromRGB(t.color[1], t.color[2], t.color[3])
end

local C = {
	bg = Color3.fromRGB(24, 26, 38),
	panel = Color3.fromRGB(40, 44, 66),
	accent = Color3.fromRGB(255, 196, 0),
	good = Color3.fromRGB(70, 200, 110),
	bad = Color3.fromRGB(230, 70, 70),
	text = Color3.fromRGB(245, 245, 255),
	muted = Color3.fromRGB(160, 165, 185),
	selected = Color3.fromRGB(80, 120, 255),
	purple = Color3.fromRGB(140, 80, 230),
	blue = Color3.fromRGB(40, 70, 170),
}

local function t(key, ...)
	local text = S[key] or key
	if select("#", ...) > 0 then
		return string.format(text, ...)
	end
	return text
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function make(className, props, children)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			obj[k] = v
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = obj
	end
	obj.Parent = props and props.Parent
	return obj
end

local function corner(r)
	return make("UICorner", { CornerRadius = UDim.new(0, r or 12) })
end

local function stroke(color, thickness)
	return make("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function label(props)
	local maxText = props.MaxText or 28
	props.MaxText = nil
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.TextColor3 = props.TextColor3 or C.text
	props.Font = props.Font or Enum.Font.FredokaOne
	props.TextScaled = true
	props.TextWrapped = true
	return make("TextLabel", props, { make("UITextSizeConstraint", { MaxTextSize = maxText }) })
end

local function button(props)
	local maxText = props.MaxText or 22
	props.MaxText = nil
	props.BackgroundColor3 = props.BackgroundColor3 or C.panel
	props.TextColor3 = props.TextColor3 or C.text
	props.Font = props.Font or Enum.Font.FredokaOne
	props.TextScaled = true
	props.AutoButtonColor = true
	return make("TextButton", props, {
		corner(12),
		make("UITextSizeConstraint", { MaxTextSize = maxText }),
		make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
	})
end

local function clear(container)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function formatCoins(n)
	local s = tostring(math.floor(n))
	while true do
		local k
		s, k = s:gsub("^(-?%d+)(%d%d%d)", "%1.%2")
		if k == 0 then
			break
		end
	end
	return s
end

local function formatTime(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d:%02d", seconds // 3600, (seconds % 3600) // 60, seconds % 60)
end

local gui = make("ScreenGui", { Name = "NinguemDisseHUD", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })

---------------------------------------------------------------------------
-- HUD fixa
---------------------------------------------------------------------------
local coinPill = make("Frame", { Size = UDim2.fromOffset(240, 54), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = C.blue, Parent = gui },
	{ corner(27), stroke(Color3.fromRGB(10, 20, 60), 3) })
label({ Size = UDim2.fromOffset(54, 54), Text = "🪙", MaxText = 40, Parent = coinPill })
local coinLabel = label({ Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(58, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 34, Text = "0", Parent = coinPill })

local hintLabel = label({ Size = UDim2.fromOffset(520, 30), Position = UDim2.new(0.5, 0, 0, 74), AnchorPoint = Vector2.new(0.5, 0), MaxText = 22,
	TextStrokeTransparency = 0.3, Text = "", Parent = gui })

-- coluna da direita
local rightCol = make("Frame", { Size = UDim2.fromOffset(230, 230), Position = UDim2.new(1, -14, 0, 70), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Parent = gui },
	{ make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
local dailyButton = button({ LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = C.purple, MaxText = 20, Parent = rightCol })
stroke(Color3.fromRGB(60, 20, 110), 3).Parent = dailyButton
local chestButton = button({ LayoutOrder = 2, Size = UDim2.new(1, 0, 0, 64), BackgroundColor3 = Color3.fromRGB(230, 150, 30), MaxText = 20, Parent = rightCol })
stroke(Color3.fromRGB(120, 70, 10), 3).Parent = chestButton
local themesButton = button({ LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = Color3.fromRGB(40, 150, 140), MaxText = 20, Parent = rightCol })
stroke(Color3.fromRGB(10, 70, 60), 3).Parent = themesButton

-- barra de baixo
local bottomBar = make("Frame", { Size = UDim2.fromOffset(520, 96), Position = UDim2.new(0.5, 0, 1, -14), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Parent = gui },
	{ make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 12) }) })

local function bigButton(icon, color)
	local b = make("TextButton", { Size = UDim2.fromOffset(118, 96), BackgroundColor3 = color, Text = "", AutoButtonColor = true, Parent = bottomBar },
		{ corner(18), stroke(Color3.new(0, 0, 0), 3) })
	label({ Size = UDim2.new(1, 0, 0.6, 0), Text = icon, MaxText = 44, Parent = b })
	local l = label({ Name = "Caption", Size = UDim2.new(1, -6, 0.36, 0), Position = UDim2.new(0, 3, 0.62, 0), MaxText = 18, TextStrokeTransparency = 0.4, Parent = b })
	return b, l
end
local shopButton, shopCaption = bigButton("🛒", Color3.fromRGB(230, 70, 70))
local invButton, invCaption = bigButton("🎒", Color3.fromRGB(240, 140, 40))
local statsButton, statsCaption = bigButton("📊", Color3.fromRGB(60, 150, 240))
local settingsButton, settingsCaption = bigButton("⚙️", Color3.fromRGB(90, 100, 130))

---------------------------------------------------------------------------
-- Janela central (uma por vez)
---------------------------------------------------------------------------
local modal = make("Frame", { Size = UDim2.fromScale(0.5, 0.66), Position = UDim2.fromScale(0.5, 0.48), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = C.bg, Visible = false, ZIndex = 20, Parent = gui }, { corner(18), stroke(C.accent, 3),
	make("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }) })
local modalTitle = label({ Size = UDim2.new(1, -50, 0, 40), TextColor3 = C.accent, MaxText = 32, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21, Parent = modal })
local closeButton = button({ Size = UDim2.fromOffset(40, 40), Position = UDim2.new(1, -40, 0, 0), Text = "✕", BackgroundColor3 = C.bad, ZIndex = 21, Parent = modal })
local modalBody = make("Frame", { Size = UDim2.new(1, 0, 1, -50), Position = UDim2.fromOffset(0, 50), BackgroundTransparency = 1, ZIndex = 21, Parent = modal })

local function openModal(title)
	clear(modalBody)
	modalTitle.Text = title
	modal.Visible = true
	return modalBody
end
local function closeModal()
	modal.Visible = false
	clear(modalBody)
end
closeButton.Activated:Connect(closeModal)

local function scrollGrid(parent, cellHeight, columns)
	return make("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(), ZIndex = 21, Parent = parent }, {
		make("UIGridLayout", { CellSize = UDim2.new(1 / columns, -8, 0, cellHeight), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
end

---------------------------------------------------------------------------
-- Banner
---------------------------------------------------------------------------
local banner = label({ Size = UDim2.fromScale(0.6, 0.16), Position = UDim2.fromScale(0.5, 0.42), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0.1,
	BackgroundColor3 = C.bg, TextColor3 = C.accent, MaxText = 52, Visible = false, ZIndex = 30, Parent = gui })
corner(18).Parent = banner

local function showBanner(text, seconds)
	banner.Text = text
	banner.Visible = true
	task.delay(seconds or 2.5, function()
		if banner.Text == text then
			banner.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- Telas: Loja, Inventário, Estatísticas, Configurações, Temas, Diária
---------------------------------------------------------------------------
local function itemCard(parent, item, order, mode)
	local owned = profile.owned[item.id]
	local equipped = profile.equipped[item.slot] == item.id
	local card = make("Frame", { LayoutOrder = order, BackgroundColor3 = C.panel, ZIndex = 21, Parent = parent }, { corner(12) })
	local preview = item.icon or (item.slot == "title" and "🏷️" or "🪑")
	local swatch = make("Frame", { Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(8, 8), ZIndex = 22,
		BackgroundColor3 = item.color and Color3.fromRGB(item.color[1], item.color[2], item.color[3]) or C.bg, Parent = card }, { corner(10) })
	label({ Size = UDim2.fromScale(1, 1), Text = preview, MaxText = 28, ZIndex = 23, Parent = swatch })
	label({ Size = UDim2.new(1, -66, 0, 46), Position = UDim2.fromOffset(60, 8), Text = item.name, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20, ZIndex = 22, Parent = card })
	local action = button({ Size = UDim2.new(1, -16, 0, 36), Position = UDim2.new(0, 8, 1, -44), MaxText = 18, ZIndex = 22, Parent = card })
	if equipped then
		action.Text = "✅ " .. (mode == "inventory" and t("unequip") or t("equipped"))
		action.BackgroundColor3 = mode == "inventory" and C.bad or C.muted
	elseif owned then
		action.Text = t("equip")
		action.BackgroundColor3 = C.selected
	else
		action.Text = "🪙 " .. formatCoins(item.price)
		action.BackgroundColor3 = profile.coins >= item.price and C.good or C.muted
	end
	action.Activated:Connect(function()
		if equipped and mode == "inventory" then
			Remotes.EquipItem:InvokeServer(item.slot, nil)
		elseif owned then
			Remotes.EquipItem:InvokeServer(item.slot, item.id)
		else
			local ok, reason = Remotes.BuyItem:InvokeServer(item.id)
			if not ok and reason == "noCoins" then
				showBanner(t("noCoins"), 1.5)
			end
		end
	end)
end

local openShop, openInventory

local function slotTabs(body, current, onPick)
	local tabs = make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 21, Parent = body },
		{ make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
	for _, slot in ipairs({ "title", "chair", "badge" }) do
		local b = button({ Size = UDim2.new(1 / 3, -6, 1, 0), Text = t("slot_" .. slot), MaxText = 18, ZIndex = 21,
			BackgroundColor3 = slot == current and C.selected or C.panel, Parent = tabs })
		b.Activated:Connect(function()
			onPick(slot)
		end)
	end
	local area = make("Frame", { Size = UDim2.new(1, 0, 1, -50), Position = UDim2.fromOffset(0, 50), BackgroundTransparency = 1, ZIndex = 21, Parent = body })
	return area
end

local shopSlot, invSlot = "title", "title"
local openPanel = nil -- nome da janela aberta (para redesenhar quando o perfil muda)

openShop = function()
	openPanel = "shop"
	local body = openModal("🛒 " .. t("shop"))
	local area = slotTabs(body, shopSlot, function(slot)
		shopSlot = slot
		openShop()
	end)
	local grid = scrollGrid(area, 110, 3)
	for i, item in ipairs(lobby.items) do
		if item.slot == shopSlot then
			itemCard(grid, item, i, "shop")
		end
	end
end

openInventory = function()
	openPanel = "inventory"
	local body = openModal("🎒 " .. t("inventory"))
	local area = slotTabs(body, invSlot, function(slot)
		invSlot = slot
		openInventory()
	end)
	local grid = scrollGrid(area, 110, 3)
	local any = false
	for i, item in ipairs(lobby.items) do
		if item.slot == invSlot and profile.owned[item.id] then
			itemCard(grid, item, i, "inventory")
			any = true
		end
	end
	if not any then
		label({ Size = UDim2.new(1, 0, 0, 60), Text = t("emptyInventory"), MaxText = 22, TextColor3 = C.muted, ZIndex = 22, Parent = area })
	end
end

local function openStats()
	openPanel = "stats"
	local body = openModal("📊 " .. t("stats"))
	local list = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 21, Parent = body },
		{ make("UIListLayout", { Padding = UDim.new(0, 8) }) })
	for _, row in ipairs({
		{ "🏆", "stat_wins", profile.wins },
		{ "🎮", "stat_matches", profile.matches },
		{ "🔥", "stat_streak", profile.streak },
		{ "⚡", "stat_bestStreak", profile.bestStreak },
		{ "⭐", "stat_bestScore", profile.bestScore },
		{ "🪙", "coins", nil },
	}) do
		local text = row[3] ~= nil and (row[1] .. "  " .. t(row[2]) .. ": " .. formatCoins(row[3])) or (row[1] .. "  " .. formatCoins(profile.coins))
		local f = make("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = C.panel, ZIndex = 21, Parent = list }, { corner(10) })
		label({ Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), Text = text, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, ZIndex = 22, Parent = f })
	end
end

local refreshTexts -- definido mais abaixo

local function openSettings()
	openPanel = "settings"
	local body = openModal("⚙️ " .. t("settings"))
	label({ Size = UDim2.new(1, 0, 0, 36), Text = "🌐 " .. t("language"), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 24, ZIndex = 22, Parent = body })
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 44), BackgroundTransparency = 1, ZIndex = 21, Parent = body },
		{ make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }) })
	local names = { pt = "🇧🇷 Português", en = "🇺🇸 English", es = "🇪🇸 Español" }
	for _, lang in ipairs(lobby.languages) do
		local b = button({ Size = UDim2.new(1 / 3, -8, 1, 0), Text = names[lang] or lang, ZIndex = 22,
			BackgroundColor3 = lang == lobby.language and C.selected or C.panel, Parent = row })
		b.Activated:Connect(function()
			Remotes.SetLanguage:FireServer(lang)
			task.wait(0.3)
			lobby = Remotes.GetLobbyData:InvokeServer()
			S = lobby.strings
			refreshTexts()
			openSettings()
		end)
	end
	label({ Size = UDim2.new(1, 0, 0, 80), Position = UDim2.fromOffset(0, 120), Text = t("rules"), MaxText = 20, TextColor3 = C.muted, ZIndex = 22, Parent = body })
end

local function openThemes()
	openPanel = "themes"
	local body = openModal("🧩 " .. t("chooseThemes"))
	local selected = {}
	for _, id in ipairs(profile.themes or { "general" }) do
		selected[id] = true
	end
	local area = make("Frame", { Size = UDim2.new(1, 0, 1, -60), BackgroundTransparency = 1, ZIndex = 21, Parent = body })
	local grid = scrollGrid(area, 50, 3)
	local buttons = {}
	local function paint()
		for id, b in pairs(buttons) do
			b.BackgroundColor3 = selected[id] and C.selected or C.panel
		end
	end
	for i, th in ipairs(lobby.themes) do
		local b = button({ LayoutOrder = i, Text = th.icon .. " " .. th.name .. " (" .. th.count .. ")", MaxText = 18, ZIndex = 22, Parent = grid })
		buttons[th.id] = b
		b.Activated:Connect(function()
			if th.id == "general" then
				selected = { general = true }
			else
				selected.general = nil
				selected[th.id] = not selected[th.id] or nil
				if next(selected) == nil then
					selected = { general = true }
				end
			end
			paint()
		end)
	end
	paint()
	local save = button({ Size = UDim2.new(0.4, 0, 0, 48), Position = UDim2.new(0.3, 0, 1, -48), Text = "✅ OK", BackgroundColor3 = C.good, ZIndex = 22, Parent = body })
	save.Activated:Connect(function()
		local list = {}
		for id in pairs(selected) do
			table.insert(list, id)
		end
		Remotes.SetThemes:FireServer(list)
		showBanner(t("saved"), 1.2)
		closeModal()
	end)
end

local function openDaily()
	openPanel = "daily"
	local body = openModal("❓ " .. t("daily"))
	local daily = Remotes.GetDaily:InvokeServer()
	label({ Size = UDim2.new(1, 0, 0, 90), Text = daily.text, MaxText = 34, ZIndex = 22, Parent = body })
	if daily.done then
		label({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.fromOffset(0, 110), Text = "✅ " .. t("dailyDone"), TextColor3 = C.good, MaxText = 26, ZIndex = 22, Parent = body })
		return
	end
	local box = make("TextBox", { Size = UDim2.new(0.7, 0, 0, 56), Position = UDim2.fromOffset(0, 110), BackgroundColor3 = C.panel, TextColor3 = C.text, PlaceholderText = t("typeAnswer"),
		PlaceholderColor3 = C.muted, Font = Enum.Font.FredokaOne, TextScaled = true, ClearTextOnFocus = false, Text = "", ZIndex = 22, Parent = body },
		{ corner(10), make("UITextSizeConstraint", { MaxTextSize = 26 }), make("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
	local send = button({ Size = UDim2.new(0.28, 0, 0, 56), Position = UDim2.new(0.72, 0, 0, 110), Text = t("submit"), BackgroundColor3 = C.good, ZIndex = 22, Parent = body })
	local result = label({ Size = UDim2.new(1, 0, 0, 60), Position = UDim2.fromOffset(0, 180), Text = "", MaxText = 26, ZIndex = 22, Parent = body })
	local sent = false
	local function submit()
		if sent or box.Text:match("^%s*$") then
			return
		end
		sent = true
		local r = Remotes.AnswerDaily:InvokeServer(box.Text)
		if r and r.answer then
			result.TextColor3 = TIER_COLORS[r.tier] or C.text
			result.Text = t("dailyResult", r.answer .. " (" .. t("tier_" .. r.tier) .. ")", r.coins)
		else
			result.TextColor3 = C.bad
			result.Text = "❌ " .. t("invalid")
		end
	end
	send.Activated:Connect(submit)
	box.FocusLost:Connect(function(enter)
		if enter then
			submit()
		end
	end)
end

local function claimChest()
	local ok, value = Remotes.ClaimChest:InvokeServer()
	if ok then
		showBanner("🎁 " .. t("chestGot", value), 2.5)
	else
		showBanner("⏳ " .. t("chestWait", formatTime(value or 0)), 2)
	end
end

shopButton.Activated:Connect(openShop)
invButton.Activated:Connect(openInventory)
statsButton.Activated:Connect(openStats)
settingsButton.Activated:Connect(openSettings)
themesButton.Activated:Connect(openThemes)
dailyButton.Activated:Connect(openDaily)
chestButton.Activated:Connect(claimChest)

ProximityPromptService.PromptTriggered:Connect(function(prompt)
	local action = prompt:GetAttribute("Action")
	if action == "shop" then
		openShop()
	elseif action == "chest" then
		claimChest()
	elseif action == "daily" then
		openDaily()
	end
end)

---------------------------------------------------------------------------
-- Atualização da HUD
---------------------------------------------------------------------------
local chestReadyAt = os.clock() + profile.chestWait

local function updateHint()
	if inMatch then
		hintLabel.Text = ""
	elseif seated then
		hintLabel.Text = "🪑 " .. t("leaveHint")
	else
		hintLabel.Text = "👉 " .. t("sitHint")
	end
end

refreshTexts = function()
	shopCaption.Text = t("shop")
	invCaption.Text = t("inventory")
	statsCaption.Text = t("stats")
	settingsCaption.Text = t("settings")
	themesButton.Text = "🧩 " .. t("themes")
	dailyButton.Text = "❓ " .. t("daily") .. "\n" .. (profile.dailyDone and t("dailyDone") or t("dailyAnswerNow"))
	coinLabel.Text = formatCoins(profile.coins)
	updateHint()
	for _, update in ipairs(signUpdaters) do
		update()
	end
end

Remotes.ProfileChanged.OnClientEvent:Connect(function(p)
	local before = profile.coins
	profile = p
	chestReadyAt = os.clock() + p.chestWait
	refreshTexts()
	if p.coins > before then
		local pop = TweenService:Create(coinPill, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, true), { Size = UDim2.fromOffset(264, 60) })
		pop:Play()
	end
	if modal.Visible then
		if openPanel == "shop" then
			openShop()
		elseif openPanel == "inventory" then
			openInventory()
		elseif openPanel == "stats" then
			openStats()
		end
	end
end)

task.spawn(function()
	while true do
		local left = chestReadyAt - os.clock()
		chestButton.Text = "🎁 " .. t("chest") .. "\n" .. (left <= 0 and t("chestReady") or formatTime(left))
		task.wait(1)
	end
end)

---------------------------------------------------------------------------
-- Placas das mesas (criadas no cliente para aparecerem no idioma de cada um)
---------------------------------------------------------------------------
local function setupTableSign(model)
	local anchor = model:WaitForChild("SignAnchor", 10)
	if not anchor then
		return
	end
	local bb = make("BillboardGui", { Name = "TableSign", Adornee = anchor, Size = UDim2.fromOffset(200, 90), MaxDistance = 110, AlwaysOnTop = false, Parent = gui })
	local title = label({ Size = UDim2.new(1, 0, 0.36, 0), MaxText = 26, TextStrokeTransparency = 0, TextColor3 = C.accent, Parent = bb })
	local count = label({ Size = UDim2.new(1, 0, 0.36, 0), Position = UDim2.fromScale(0, 0.34), MaxText = 30, TextStrokeTransparency = 0, Parent = bb })
	local status = label({ Size = UDim2.new(1, 0, 0.3, 0), Position = UDim2.fromScale(0, 0.7), MaxText = 18, TextStrokeTransparency = 0.2, TextColor3 = C.text, Font = Enum.Font.GothamBold, Parent = bb })
	local function update()
		local modeId = model:GetAttribute("Mode")
		title.Text = lobby.modes[modeId] or modeId
		local needed = model:GetAttribute("Needed") or 0
		local n = model:GetAttribute("Count") or 0
		count.Text = ("%d/%d"):format(n, needed)
		count.TextColor3 = n >= needed and C.good or C.text
		local state = model:GetAttribute("State")
		if state == "playing" then
			local total = model:GetAttribute("TotalRounds") or 0
			local round = model:GetAttribute("Round") or 0
			status.Text = total > 0 and t("round", round, total) or t("roundBattle", round)
			status.TextColor3 = C.good
		elseif state == "countdown" then
			status.Text = t("startingIn", model:GetAttribute("Countdown") or 0)
			status.TextColor3 = C.accent
		elseif (model:GetAttribute("BotsIn") or 0) > 0 and n > 0 then
			status.Text = t("botsIn", model:GetAttribute("BotsIn"))
			status.TextColor3 = C.muted
		else
			status.Text = t("waiting")
			status.TextColor3 = C.muted
		end
	end
	update()
	model.AttributeChanged:Connect(update)
	table.insert(signUpdaters, update)
end

local tablesFolder = Workspace:WaitForChild("Tables", 30)
if tablesFolder then
	for _, model in ipairs(tablesFolder:GetChildren()) do
		task.spawn(setupTableSign, model)
	end
	tablesFolder.ChildAdded:Connect(setupTableSign)
end

---------------------------------------------------------------------------
-- Tela da partida
---------------------------------------------------------------------------
local matchFrame = make("Frame", { Size = UDim2.new(0.56, 0, 0, 190), Position = UDim2.new(0.5, 0, 0, 80), AnchorPoint = Vector2.new(0.5, 0),
	BackgroundColor3 = C.bg, BackgroundTransparency = 0.08, Visible = false, Parent = gui }, { corner(18), stroke(C.accent, 3),
	make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }) })
local roundLabel = label({ Size = UDim2.new(0.5, 0, 0, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = C.muted, MaxText = 20, Parent = matchFrame })
local themeLabel = label({ Size = UDim2.new(0.5, 0, 0, 24), Position = UDim2.fromScale(0.5, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = C.muted, MaxText = 20, Parent = matchFrame })
local questionLabel = label({ Size = UDim2.new(1, 0, 0, 60), Position = UDim2.fromOffset(0, 26), MaxText = 38, Parent = matchFrame })
local timerBack = make("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 90), BackgroundColor3 = C.panel, Parent = matchFrame }, { corner(4) })
local timerBar = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.accent, Parent = timerBack }, { corner(4) })
local inputBox = make("TextBox", { Size = UDim2.new(0.74, 0, 0, 50), Position = UDim2.fromOffset(0, 106), BackgroundColor3 = C.panel, TextColor3 = C.text,
	PlaceholderColor3 = C.muted, Font = Enum.Font.FredokaOne, TextScaled = true, ClearTextOnFocus = false, Text = "", Parent = matchFrame },
	{ corner(10), make("UITextSizeConstraint", { MaxTextSize = 28 }), make("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
local submitButton = button({ Size = UDim2.new(0.24, 0, 0, 50), Position = UDim2.new(0.76, 0, 0, 106), BackgroundColor3 = C.good, Parent = matchFrame })
local statusLabel = label({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 160), Font = Enum.Font.GothamBold, TextColor3 = C.accent, MaxText = 18, Text = "", Parent = matchFrame })

local revealList = make("ScrollingFrame", { Size = UDim2.new(0.42, 0, 0.5, 0), Position = UDim2.new(1, -14, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = C.bg, BackgroundTransparency = 0.1, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = gui },
	{ corner(14), make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
		make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }) })

local scoreList = make("ScrollingFrame", { Size = UDim2.new(0.2, 0, 0.42, 0), Position = UDim2.new(0, 14, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = C.bg, BackgroundTransparency = 0.1, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = gui },
	{ corner(14), make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
		make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })

local function setMatchVisible(visible)
	inMatch = visible
	matchFrame.Visible = visible
	scoreList.Visible = visible
	revealList.Visible = visible
	bottomBar.Visible = not visible
	rightCol.Visible = not visible
	if visible then
		closeModal()
	end
	updateHint()
end

local canAnswer = false
local function submit()
	if not canAnswer or inputBox.Text:match("^%s*$") then
		return
	end
	canAnswer = false
	Remotes.SubmitAnswer:FireServer(inputBox.Text)
	inputBox.TextEditable = false
	statusLabel.Text = t("submitted")
end
submitButton.Activated:Connect(submit)
inputBox.FocusLost:Connect(function(enter)
	if enter then
		submit()
	end
end)

local function renderScores(roster)
	clear(scoreList)
	local sorted = table.clone(roster)
	table.sort(sorted, function(a, b)
		return a.total > b.total
	end)
	local teamMode = currentMode and Config.MODES[currentMode] and Config.MODES[currentMode].teamSize > 1
	for i, p in ipairs(sorted) do
		local prefix = p.alive == false and "💀 " or ((p.badge and p.badge .. " ") or "")
		local team = teamMode and (" [" .. t("team", p.team) .. "]") or ""
		label({ LayoutOrder = i, Size = UDim2.new(1, 0, 0, 26), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, MaxText = 18,
			Text = ("%s%s%s — %d"):format(prefix, p.name, team, p.total),
			TextColor3 = p.id == myId and C.accent or (p.alive == false and C.muted or C.text), Parent = scoreList })
	end
end

local function revealRow(row, order)
	local frame = make("Frame", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = row.isYou and C.blue or C.panel, Parent = revealList }, { corner(10) })
	local tierColor = row.tier and TIER_COLORS[row.tier] or C.muted
	make("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = tierColor, Parent = frame }, { corner(4) })
	local answerText
	if row.answer and not row.invalid then
		answerText = row.answer
	elseif row.invalid then
		answerText = (row.answer and (row.answer .. " ") or "") .. "❌ " .. t("invalid")
	else
		answerText = "⏳ " .. t("noAnswer")
	end
	label({ Size = UDim2.new(0.6, 0, 1, 0), Position = UDim2.fromOffset(16, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20,
		Text = (row.badge and (row.badge .. " ") or "") .. row.name .. ": " .. answerText, Parent = frame })
	local detail = row.tier and t("tier_" .. row.tier) or ""
	if row.sharedWith and row.sharedWith > 1 then
		detail = detail .. "\n⚠️ " .. t("repeated", row.sharedWith)
	end
	label({ Size = UDim2.new(0.24, 0, 1, 0), Position = UDim2.fromScale(0.6, 0), TextColor3 = tierColor, Font = Enum.Font.GothamBold, MaxText = 15, Text = detail, Parent = frame })
	local pts = row.points or 0
	label({ Size = UDim2.new(0.14, 0, 1, 0), Position = UDim2.fromScale(0.85, 0), MaxText = 24,
		TextColor3 = pts > 0 and C.good or (pts < 0 and C.bad or C.muted), Text = (pts > 0 and "+" or "") .. pts, Parent = frame })
	frame.BackgroundTransparency = 1
	TweenService:Create(frame, TweenInfo.new(0.3), { BackgroundTransparency = 0 }):Play()
end

local timerTween
Remotes.MatchEvent.OnClientEvent:Connect(function(eventName, data)
	if eventName == "seated" then
		seated = true
		currentMode = data.mode
		updateHint()
	elseif eventName == "leftTable" then
		seated = false
		setMatchVisible(false)
	elseif eventName == "start" then
		currentMode = data.mode
		setMatchVisible(true)
		clear(revealList)
		renderScores(data.roster)
		questionLabel.Text = "..."
		statusLabel.Text = t("rules")
		inputBox.PlaceholderText = t("typeAnswer")
		submitButton.Text = t("submit")
	elseif eventName == "question" then
		clear(revealList)
		roundLabel.Text = data.totalRounds > 0 and t("round", data.round, data.totalRounds) or t("roundBattle", data.round)
		if data.final then
			roundLabel.Text = "🏆 " .. t("final") .. " " .. roundLabel.Text
		end
		themeLabel.Text = data.themeIcon .. " " .. data.themeName
		questionLabel.Text = data.text
		inputBox.Text = ""
		canAnswer = data.canAnswer
		inputBox.TextEditable = data.canAnswer
		statusLabel.Text = ""
		if data.canAnswer then
			inputBox:CaptureFocus()
		end
		if timerTween then
			timerTween:Cancel()
		end
		timerBar.Size = UDim2.fromScale(1, 1)
		timerTween = TweenService:Create(timerBar, TweenInfo.new(data.time, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
		timerTween:Play()
	elseif eventName == "reveal" then
		canAnswer = false
		inputBox.TextEditable = false
		statusLabel.Text = t("reveal")
		clear(revealList)
		for i, row in ipairs(data.rows) do
			task.delay(0.35 * i, function()
				revealRow(row, -i)
			end)
		end
	elseif eventName == "scores" or eventName == "final" then
		renderScores(data.roster)
		if eventName == "final" then
			showBanner("🏆 " .. t("final"), 3)
		end
	elseif eventName == "eliminated" then
		showBanner("💀 " .. t("eliminated", data.name), 2)
	elseif eventName == "finished" then
		renderScores(data.roster)
		local text
		if data.winnerTeam == nil then
			text = t("draw")
		elseif data.teamMode then
			text = t("teamWinner", data.winnerTeam)
		else
			local winnerName = "?"
			for _, p in ipairs(data.roster) do
				if p.team == data.winnerTeam then
					winnerName = p.name
				end
			end
			text = t("winner", winnerName)
		end
		showBanner((data.youWon and "🎉 " or "") .. text .. "\n" .. t("coins", data.coins), 5)
		task.delay(5, function()
			setMatchVisible(false)
			seated = false
			updateHint()
		end)
	elseif eventName == "aborted" then
		setMatchVisible(false)
	end
end)

-- levantou da cadeira (pulo): volta a dica normal
local function watchCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.Seated:Connect(function(active)
		if not active then
			seated = false
			updateHint()
		end
	end)
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	task.spawn(watchCharacter, player.Character)
end

refreshTexts()
