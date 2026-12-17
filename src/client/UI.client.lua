-- HUD do jogador: moedas, botões (Loja, Inventário, Estatísticas, Configurações),
-- baú grátis, pergunta diária, placas das mesas e a tela da partida.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Ranked = require(ReplicatedStorage.Shared:WaitForChild("Ranked"))
local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {}
for _, name in ipairs({ "GetLobbyData", "SetLanguage", "SubmitAnswer", "MatchEvent", "GetProfile", "ProfileChanged",
	"BuyItem", "EquipItem", "ClaimChest", "GetDaily", "AnswerDaily", "SetThemes",
	"JoinRanked", "LeaveRanked", "GetRankedInfo", "SpinGacha", "GetChairShop", "BuyChair", "Teleport", "TableAction" }) do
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
local postVisible = false -- tela de espera entre partidas
local seated = false
local currentMode = nil

local TIER_COLORS = {}
for _, t in ipairs(Config.TIERS) do
	TIER_COLORS[t.name] = Color3.fromRGB(t.color[1], t.color[2], t.color[3])
end

local RARITY = {} -- [id] = { color, chance, order }
for i, r in ipairs(lobby.rarities or {}) do
	RARITY[r.id] = { color = Color3.fromRGB(r.color[1], r.color[2], r.color[3]), chance = r.chance, order = i, refund = r.refund }
end
local ITEM_BY_ID = {}
for _, item in ipairs(lobby.items) do
	ITEM_BY_ID[item.id] = item
end

local C = {
	bg = Color3.fromRGB(36, 74, 160),
	panel = Color3.fromRGB(58, 108, 205),
	accent = Color3.fromRGB(255, 196, 0),
	good = Color3.fromRGB(70, 200, 110),
	bad = Color3.fromRGB(230, 70, 70),
	text = Color3.fromRGB(245, 245, 255),
	muted = Color3.fromRGB(160, 165, 185),
	selected = Color3.fromRGB(80, 120, 255),
	purple = Color3.fromRGB(140, 80, 230),
	blue = Color3.fromRGB(30, 60, 140),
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
	props.TextStrokeColor3 = props.TextStrokeColor3 or Color3.fromRGB(15, 20, 45)
	props.TextStrokeTransparency = props.TextStrokeTransparency or 0.55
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
	props.TextStrokeColor3 = Color3.fromRGB(15, 20, 45)
	props.TextStrokeTransparency = props.TextStrokeTransparency or 0.4
	return make("TextButton", props, {
		corner(12),
		make("UIStroke", { Color = Color3.fromRGB(15, 20, 45), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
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
-- HUD fixa (estilo neon: cartão de perfil no canto, grade de botões à esquerda)
---------------------------------------------------------------------------
local function gradient(a, b, rotation)
	return make("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rotation or 90 })
end

-- cartão de perfil (canto superior esquerdo): foto, nome, divisão e barra de pontos
local profileCard = make("Frame", { Size = UDim2.fromOffset(300, 92), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = C.bg, BackgroundTransparency = 0.1, Parent = gui },
	{ corner(18), stroke(Color3.fromRGB(20, 30, 70), 3), gradient(Color3.fromRGB(90, 160, 255), Color3.fromRGB(40, 80, 190)) })
local avatar = make("ImageLabel", { Size = UDim2.fromOffset(72, 72), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = C.panel, Parent = profileCard }, { corner(36), stroke(C.accent, 2) })
task.spawn(function()
	local ok, image = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok then
		avatar.Image = image
	end
end)
label({ Size = UDim2.new(1, -96, 0, 26), Position = UDim2.fromOffset(92, 8), Text = player.DisplayName, TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, Parent = profileCard })
local rankLabel = label({ Size = UDim2.new(1, -96, 0, 24), Position = UDim2.fromOffset(92, 36), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20, Parent = profileCard })
local rpBack = make("Frame", { Size = UDim2.new(1, -104, 0, 12), Position = UDim2.fromOffset(92, 66), BackgroundColor3 = Color3.fromRGB(10, 10, 20), Parent = profileCard }, { corner(6) })
local rpBar = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, Parent = rpBack }, { corner(6) })
local rpText = label({ Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, -15), TextXAlignment = Enum.TextXAlignment.Right, MaxText = 12, TextColor3 = C.muted, Font = Enum.Font.GothamBold, Parent = rpBack })

-- moedas (topo, centro)
local coinPill = make("Frame", { Size = UDim2.fromOffset(240, 54), Position = UDim2.new(0.5, 0, 0, 14), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), Parent = gui },
	{ corner(27), stroke(Color3.fromRGB(255, 230, 120), 2), gradient(Color3.fromRGB(255, 170, 0), Color3.fromRGB(200, 90, 0)) })
label({ Size = UDim2.fromOffset(54, 54), Text = "🪙", MaxText = 40, Parent = coinPill })
local coinLabel = label({ Size = UDim2.new(1, -64, 1, 0), Position = UDim2.fromOffset(58, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 34, Text = "0", TextStrokeTransparency = 0.4, Parent = coinPill })

local hintLabel = label({ Size = UDim2.fromOffset(620, 30), Position = UDim2.new(0.5, 0, 1, -20), AnchorPoint = Vector2.new(0.5, 1), MaxText = 22,
	TextStrokeTransparency = 0.3, Text = "", Parent = gui })

-- painel da mesa (aparece quando você senta numa mesa casual)
local seatPanel = make("Frame", { Size = UDim2.fromOffset(560, 150), Position = UDim2.new(0.5, 0, 1, -56), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1,
	Visible = false, Parent = gui })
local function seatButton(text, pos, size, a, b)
	local btn = make("TextButton", { Size = size, Position = pos, BackgroundColor3 = Color3.new(1, 1, 1), Text = text, Font = Enum.Font.LuckiestGuy, TextScaled = true,
		TextColor3 = Color3.new(1, 1, 1), TextStrokeTransparency = 0, TextStrokeColor3 = Color3.fromRGB(15, 20, 45), AutoButtonColor = true, Parent = seatPanel },
		{ corner(14), make("UIStroke", { Color = Color3.fromRGB(15, 20, 45), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
			make("UIGradient", { Color = ColorSequence.new(a, b), Rotation = 90 }), make("UITextSizeConstraint", { MaxTextSize = 26 }),
			make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })
	return btn
end
local seatBotsHint = label({ Size = UDim2.new(0.42, 0, 0, 26), Position = UDim2.new(0.58, 0, 0, 0), MaxText = 20, TextStrokeTransparency = 0, Parent = seatPanel })
local seatBots = seatButton("", UDim2.new(0.58, 0, 0, 28), UDim2.new(0.42, 0, 0, 64), Color3.fromRGB(120, 230, 90), Color3.fromRGB(40, 160, 40))
local seatThemes = seatButton("", UDim2.new(0, 0, 0, 0), UDim2.new(0.55, 0, 0, 44), Color3.fromRGB(90, 170, 255), Color3.fromRGB(30, 90, 210))
local seatInvite = seatButton("", UDim2.new(0, 0, 0, 52), UDim2.new(0.55, 0, 0, 44), Color3.fromRGB(255, 220, 70), Color3.fromRGB(240, 160, 0))
local seatLeave = seatButton("", UDim2.new(0, 0, 0, 104), UDim2.new(0.55, 0, 0, 44), Color3.fromRGB(255, 100, 110), Color3.fromRGB(200, 30, 60))

-- fila ranqueada (aparece embaixo das moedas)
local queueBar = make("Frame", { Size = UDim2.fromOffset(380, 48), Position = UDim2.new(0.5, 0, 0, 76), AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, Parent = gui },
	{ corner(24), stroke(Color3.fromRGB(255, 120, 120), 2), gradient(Color3.fromRGB(200, 30, 60), Color3.fromRGB(110, 10, 40), 0) })
local queueLabel = label({ Size = UDim2.new(1, -130, 1, 0), Position = UDim2.fromOffset(16, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20, Parent = queueBar })
local queueLeave = button({ Size = UDim2.fromOffset(110, 36), Position = UDim2.new(1, -116, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = C.bg, MaxText = 16, Parent = queueBar })

-- grade de botões (esquerda)
local leftGrid = make("Frame", { Size = UDim2.fromOffset(222, 520), Position = UDim2.new(0, 14, 0, 118), BackgroundTransparency = 1, Parent = gui },
	{ make("UIGridLayout", { CellSize = UDim2.fromOffset(104, 104), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })

local function gridButton(order, icon, colorA, colorB)
	local b = make("TextButton", { LayoutOrder = order, BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = true, Parent = leftGrid },
		{ corner(22), stroke(Color3.fromRGB(20, 20, 45), 4), gradient(colorA, colorB) })
	label({ Size = UDim2.new(1, 0, 0.58, 0), Position = UDim2.fromScale(0, 0.03), Text = icon, MaxText = 48, Parent = b })
	local caption = label({ Name = "Caption", Size = UDim2.new(1, -8, 0.34, 0), Position = UDim2.new(0, 4, 0.62, 0), MaxText = 17, Font = Enum.Font.LuckiestGuy,
		TextStrokeTransparency = 0, Parent = b })
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.12), { Rotation = -4 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.12), { Rotation = 0 }):Play()
	end)
	return b, caption
end
local rankedButton, rankedCaption = gridButton(1, "⚔️", Color3.fromRGB(255, 70, 90), Color3.fromRGB(150, 10, 50))
local areasButton, areasCaption = gridButton(2, "🗺️", Color3.fromRGB(60, 210, 255), Color3.fromRGB(20, 90, 200))
local gachaButton, gachaCaption = gridButton(3, "🎰", Color3.fromRGB(200, 90, 255), Color3.fromRGB(90, 20, 180))
local chairShopButton, chairShopCaption = gridButton(4, "⏰", Color3.fromRGB(255, 200, 60), Color3.fromRGB(220, 100, 0))
local shopButton, shopCaption = gridButton(5, "🛒", Color3.fromRGB(255, 120, 180), Color3.fromRGB(190, 40, 120))
local invButton, invCaption = gridButton(6, "🎒", Color3.fromRGB(120, 230, 140), Color3.fromRGB(20, 140, 80))
local statsButton, statsCaption = gridButton(7, "📊", Color3.fromRGB(110, 160, 255), Color3.fromRGB(40, 60, 190))
local settingsButton, settingsCaption = gridButton(8, "⚙️", Color3.fromRGB(150, 160, 190), Color3.fromRGB(60, 66, 100))

-- o botão da ranqueada pulsa para chamar atenção
task.spawn(function()
	local s = rankedButton:FindFirstChildOfClass("UIStroke")
	while true do
		TweenService:Create(s, TweenInfo.new(0.8), { Color = Color3.fromRGB(255, 230, 0), Thickness = 4 }):Play()
		task.wait(0.8)
		TweenService:Create(s, TweenInfo.new(0.8), { Color = Color3.fromRGB(20, 20, 45), Thickness = 4 }):Play()
		task.wait(0.8)
	end
end)

-- coluna da direita (diária, baú, temas)
local rightCol = make("Frame", { Size = UDim2.fromOffset(230, 230), Position = UDim2.new(1, -14, 0, 70), AnchorPoint = Vector2.new(1, 0), BackgroundTransparency = 1, Parent = gui },
	{ make("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
local function sideButton(order, height, a, b)
	local btn = button({ LayoutOrder = order, Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = Color3.new(1, 1, 1), MaxText = 22, TextStrokeTransparency = 0,
		Font = Enum.Font.LuckiestGuy, Parent = rightCol })
	gradient(a, b).Parent = btn
	return btn
end
local dailyButton = sideButton(1, 64, Color3.fromRGB(170, 100, 255), Color3.fromRGB(80, 30, 170))
local chestButton = sideButton(2, 64, Color3.fromRGB(255, 190, 60), Color3.fromRGB(210, 110, 10))
local bottomBar = leftGrid -- escondida durante a partida

---------------------------------------------------------------------------
-- Janela central (uma por vez)
---------------------------------------------------------------------------
local modal = make("Frame", { Size = UDim2.fromScale(0.58, 0.72), Position = UDim2.fromScale(0.53, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 20, Parent = gui }, { corner(22), stroke(Color3.fromRGB(20, 30, 70), 4),
	gradient(Color3.fromRGB(80, 150, 250), Color3.fromRGB(36, 74, 170)),
	make("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }) })
local modalTitle = label({ Size = UDim2.new(1, -50, 0, 40), TextColor3 = C.accent, MaxText = 34, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.LuckiestGuy,
	TextStrokeTransparency = 0, ZIndex = 21, Parent = modal })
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
	banner.TextColor3 = C.accent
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
	if item.rarity and RARITY[item.rarity] then
		stroke(RARITY[item.rarity].color, 3).Parent = card
	end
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
	elseif item.price then
		action.Text = "🪙 " .. formatCoins(item.price)
		action.BackgroundColor3 = profile.coins >= item.price and C.good or C.muted
	else
		action.Text = "🔒"
		action.BackgroundColor3 = C.muted
	end
	action.Activated:Connect(function()
		if equipped and mode == "inventory" then
			Remotes.EquipItem:InvokeServer(item.slot, nil)
		elseif owned then
			Remotes.EquipItem:InvokeServer(item.slot, item.id)
		elseif item.price then
			local ok, reason = Remotes.BuyItem:InvokeServer(item.id)
			if not ok and reason == "noCoins" then
				showBanner(t("noCoins"), 1.5)
			end
		end
	end)
end

local openShop, openInventory

local function slotTabs(body, current, onPick, slots)
	slots = slots or { "title", "chair", "badge" }
	local tabs = make("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 21, Parent = body },
		{ make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }) })
	for _, slot in ipairs(slots) do
		local b = button({ Size = UDim2.new(1 / #slots, -6, 1, 0), Text = t("slot_" .. slot), MaxText = 18, ZIndex = 21,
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
	local body = openModal("🛒 " .. t("style"))
	local area = slotTabs(body, shopSlot, function(slot)
		shopSlot = slot
		openShop()
	end, { "title", "badge" })
	local grid = scrollGrid(area, 110, 3)
	for i, item in ipairs(lobby.items) do
		if item.slot == shopSlot and item.price then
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

local tableInfo = { leader = "", isLeader = false, themes = { "general" } }

local THEME_BY_ID = {}
for _, th in ipairs(lobby.themes) do
	THEME_BY_ID[th.id] = th
end
local function themeNames(list)
	local names = {}
	for _, id in ipairs(list or {}) do
		local th = THEME_BY_ID[id]
		if th then
			table.insert(names, th.icon .. " " .. th.name)
		end
	end
	return table.concat(names, ", ")
end

-- Só o líder da mesa (o primeiro que sentou) escolhe os temas da partida.
local function openThemes()
	if not tableInfo.isLeader then
		showBanner(t("themes_onlyLeader", tableInfo.leader) .. "\n" .. t("themes_current", themeNames(tableInfo.themes)), 3)
		return
	end
	openPanel = "themes"
	local body = openModal("👑 " .. t("chooseThemes"))
	local selected = {}
	for _, id in ipairs(tableInfo.themes or { "general" }) do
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
		Remotes.TableAction:FireServer("themes", list)
		Remotes.SetThemes:FireServer(list) -- lembra a escolha para a próxima mesa
		profile.themes = list
		showBanner(t("themes_current", themeNames(list)), 2)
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

---------------------------------------------------------------------------
-- Ranqueada, Áreas, Máquina de Cadeiras e Loja da Hora
---------------------------------------------------------------------------
local function tierColor(tier)
	return Color3.fromRGB(tier.color[1], tier.color[2], tier.color[3])
end

local function tierText(rp)
	local tier = Ranked.tierFor(rp)
	return tier.icon .. " " .. t("rank_" .. tier.id) .. (tier.division ~= "" and (" " .. tier.division) or ""), tier
end

local function updateRankCard()
	local text, tier = tierText(profile.rp or 0)
	rankLabel.Text = text
	rankLabel.TextColor3 = tierColor(tier)
	rpBar.BackgroundColor3 = tierColor(tier)
	TweenService:Create(rpBar, TweenInfo.new(0.4), { Size = UDim2.fromScale(math.clamp(tier.progress or 0, 0, 1), 1) }):Play()
	rpText.Text = t("ranked_rp", profile.rp or 0)
end

local function panelBox(parent, props)
	props.BackgroundColor3 = props.BackgroundColor3 or Color3.fromRGB(30, 62, 140)
	props.ZIndex = props.ZIndex or 21
	props.Parent = parent
	return make("Frame", props, { corner(14), stroke(Color3.fromRGB(80, 90, 160), 1) })
end

local function openRanked()
	openPanel = "ranked"
	local body = openModal("⚔️ " .. t("ranked"))
	local info = Remotes.GetRankedInfo:InvokeServer()
	local text, tier = tierText(info.rp)

	-- lado esquerdo: sua divisão e botões de fila
	local left = panelBox(body, { Size = UDim2.new(0.5, -6, 1, 0) })
	make("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = left })
	label({ Size = UDim2.new(1, 0, 0, 22), Text = t("ranked_season", info.season), TextColor3 = C.muted, MaxText = 18, ZIndex = 22, Parent = left })
	label({ Size = UDim2.new(1, 0, 0, 64), Position = UDim2.fromOffset(0, 22), Text = tier.icon, MaxText = 60, ZIndex = 22, Parent = left })
	label({ Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 86), Text = text:gsub("^%S+ ", ""), TextColor3 = tierColor(tier), MaxText = 30, ZIndex = 22, Parent = left })
	local back = make("Frame", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 126), BackgroundColor3 = Color3.fromRGB(10, 10, 20), ZIndex = 22, Parent = left }, { corner(8) })
	make("Frame", { Size = UDim2.fromScale(math.clamp(tier.progress or 0, 0, 1), 1), BackgroundColor3 = tierColor(tier), ZIndex = 23, Parent = back }, { corner(8) })
	label({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 144), Text = t("ranked_rp", info.rp), MaxText = 18, ZIndex = 22, Parent = left })
	local lines = {
		t("ranked_wins", info.wins) .. "   " .. t("ranked_matches", info.matches),
		t("ranked_streak", info.streak) .. "   " .. t("ranked_best", info.best),
	}
	if info.placementLeft > 0 then
		table.insert(lines, "🎯 " .. t("ranked_placement", info.placementLeft))
	end
	label({ Size = UDim2.new(1, 0, 0, 22 * #lines), Position = UDim2.fromOffset(0, 168), Text = table.concat(lines, "\n"), Font = Enum.Font.GothamBold,
		TextColor3 = C.text, MaxText = 15, ZIndex = 22, Parent = left })

	local play1 = button({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.new(0, 0, 1, -170), Text = "⚔️ " .. t("ranked_play1") .. " (" .. (info.queueSizes.ranked1 or 0) .. ")",
		BackgroundColor3 = Color3.fromRGB(220, 50, 70), ZIndex = 22, Parent = left })
	local play4 = button({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.new(0, 0, 1, -112), Text = "👑 " .. t("ranked_play4") .. " (" .. (info.queueSizes.ranked4 or 0) .. ")",
		BackgroundColor3 = Color3.fromRGB(150, 60, 220), ZIndex = 22, Parent = left })
	label({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.new(0, 0, 1, -56), Text = t("ranked_how"), TextColor3 = C.muted, Font = Enum.Font.GothamBold, MaxText = 14, ZIndex = 22, Parent = left })
	play1.Activated:Connect(function()
		Remotes.JoinRanked:FireServer("ranked1")
		closeModal()
	end)
	play4.Activated:Connect(function()
		Remotes.JoinRanked:FireServer("ranked4")
		closeModal()
	end)

	-- lado direito: top global
	local right = panelBox(body, { Size = UDim2.new(0.5, -6, 1, 0), Position = UDim2.new(0.5, 6, 0, 0) })
	label({ Size = UDim2.new(1, 0, 0, 34), Text = "🏆 " .. t("ranked_top"), TextColor3 = C.accent, MaxText = 24, ZIndex = 22, Parent = right })
	local list = make("ScrollingFrame", { Size = UDim2.new(1, -12, 1, -42), Position = UDim2.fromOffset(6, 38), BackgroundTransparency = 1, ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 22, Parent = right }, { make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) })
	if #info.top == 0 then
		label({ Size = UDim2.new(1, 0, 0, 30), Text = "...", ZIndex = 23, Parent = list })
	end
	local medals = { "🥇", "🥈", "🥉" }
	for _, row in ipairs(info.top) do
		local rowTier = Ranked.tierFor(row.rp)
		local f = make("Frame", { LayoutOrder = row.rank, Size = UDim2.new(1, -6, 0, 32), BackgroundColor3 = row.isYou and C.blue or Color3.fromRGB(70, 120, 215), ZIndex = 23, Parent = list }, { corner(8) })
		label({ Size = UDim2.new(0.7, 0, 1, 0), Position = UDim2.fromOffset(8, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 16, ZIndex = 24, Font = Enum.Font.GothamBold,
			Text = (medals[row.rank] or ("#" .. row.rank)) .. " " .. row.name, Parent = f })
		label({ Size = UDim2.new(0.3, -12, 1, 0), Position = UDim2.fromScale(0.7, 0), TextXAlignment = Enum.TextXAlignment.Right, MaxText = 16, ZIndex = 24,
			Text = rowTier.icon .. " " .. row.rp, TextColor3 = tierColor(rowTier), Parent = f })
	end
end

local AREAS = {
	{ id = "hub", icon = "🏠", a = Color3.fromRGB(60, 210, 255), b = Color3.fromRGB(20, 90, 200) },
	{ id = "tables", icon = "🪑", a = Color3.fromRGB(120, 230, 140), b = Color3.fromRGB(20, 140, 80) },
	{ id = "ranked", icon = "⚔️", a = Color3.fromRGB(255, 70, 90), b = Color3.fromRGB(150, 10, 50) },
	{ id = "parkour", icon = "🧗", a = Color3.fromRGB(255, 200, 60), b = Color3.fromRGB(220, 100, 0) },
}

local function openAreas()
	openPanel = "areas"
	local body = openModal("🗺️ " .. t("areas"))
	local grid = scrollGrid(body, 150, 2)
	for i, area in ipairs(AREAS) do
		local b = make("TextButton", { LayoutOrder = i, BackgroundColor3 = Color3.new(1, 1, 1), Text = "", ZIndex = 22, Parent = grid },
			{ corner(18), stroke(Color3.new(1, 1, 1), 2), gradient(area.a, area.b) })
		label({ Size = UDim2.new(1, 0, 0.6, 0), Text = area.icon, MaxText = 60, ZIndex = 23, Parent = b })
		label({ Size = UDim2.new(1, -10, 0.36, 0), Position = UDim2.new(0, 5, 0.6, 0), Text = t("area_" .. area.id), MaxText = 26, TextStrokeTransparency = 0.3, ZIndex = 23, Parent = b })
		b.Activated:Connect(function()
			local ok, reason = Remotes.Teleport:InvokeServer(area.id)
			if ok then
				closeModal()
			elseif reason == "inMatch" then
				showBanner(t("ranked_inMatch"), 1.5)
			end
		end)
	end
end

-- Cartão de uma cadeira (usado na máquina e na loja da hora)
local function chairCard(parent, itemId, order, extra)
	local item = ITEM_BY_ID[itemId]
	local rarity = RARITY[item.rarity]
	local card = make("Frame", { LayoutOrder = order, BackgroundColor3 = Color3.fromRGB(30, 62, 140), ZIndex = 22, Parent = parent }, { corner(14), stroke(rarity.color, 4) })
	local swatch = make("Frame", { Size = UDim2.new(1, -16, 0, 56), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = Color3.fromRGB(item.color[1], item.color[2], item.color[3]), ZIndex = 23, Parent = card },
		{ corner(10) })
	label({ Size = UDim2.fromScale(1, 1), Text = item.effect == "fire" and "🔥🪑" or (item.effect == "rainbow" and "🌈🪑" or (item.effect and "✨🪑" or "🪑")), MaxText = 34, ZIndex = 24, Parent = swatch })
	label({ Size = UDim2.new(1, -8, 0, 22), Position = UDim2.fromOffset(4, 68), Text = item.name, MaxText = 16, ZIndex = 23, Parent = card })
	label({ Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 90), Text = t("rarity_" .. item.rarity), TextColor3 = rarity.color, Font = Enum.Font.GothamBold, MaxText = 14, ZIndex = 23, Parent = card })
	if extra then
		extra(card)
	end
	return card
end

local function openGacha(lastResults)
	openPanel = "gacha"
	local body = openModal("🎰 " .. t("gacha"))
	local shop = Remotes.GetChairShop:InvokeServer()

	-- chances (sempre visíveis)
	local oddsBox = panelBox(body, { Size = UDim2.new(0.36, -6, 1, 0) })
	label({ Size = UDim2.new(1, 0, 0, 30), Text = "📜 " .. t("gacha_odds"), TextColor3 = C.accent, MaxText = 20, ZIndex = 22, Parent = oddsBox })
	for i, o in ipairs(shop.odds) do
		local r = RARITY[o.rarity]
		local row = make("Frame", { Size = UDim2.new(1, -16, 0, 34), Position = UDim2.fromOffset(8, 30 + i * 38), BackgroundColor3 = Color3.fromRGB(70, 120, 215), ZIndex = 22, Parent = oddsBox }, { corner(8) })
		make("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = r.color, ZIndex = 23, Parent = row }, { corner(4) })
		label({ Size = UDim2.new(0.62, 0, 1, 0), Position = UDim2.fromOffset(14, 0), Text = t("rarity_" .. o.rarity), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = r.color, MaxText = 18, ZIndex = 23, Parent = row })
		label({ Size = UDim2.new(0.34, -6, 1, 0), Position = UDim2.fromScale(0.64, 0), Text = o.chance .. "%", TextXAlignment = Enum.TextXAlignment.Right, MaxText = 18, ZIndex = 23, Parent = row })
	end
	local pity = profile.pity or { sinceEpic = 0, sinceLegendary = 0 }
	label({ Size = UDim2.new(1, -16, 0, 60), Position = UDim2.new(0, 8, 0, 30 + (#shop.odds + 1) * 38), Font = Enum.Font.GothamBold, TextColor3 = C.text, MaxText = 14, ZIndex = 22, Parent = oddsBox,
		Text = "🛡️ " .. t("gacha_pity", math.max(1, shop.pityEpic - (pity.sinceEpic or 0)), math.max(1, shop.pityLegendary - (pity.sinceLegendary or 0))) })
	label({ Size = UDim2.new(1, -16, 0, 40), Position = UDim2.new(0, 8, 1, -46), Text = "✅ " .. t("gacha_note"), Font = Enum.Font.GothamBold, TextColor3 = C.good, MaxText = 14, ZIndex = 22, Parent = oddsBox })

	-- máquina e resultado
	local machine = panelBox(body, { Size = UDim2.new(0.64, -6, 1, 0), Position = UDim2.new(0.36, 6, 0, 0) })
	local results = make("ScrollingFrame", { Size = UDim2.new(1, -16, 1, -84), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1, ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 22, Parent = machine },
		{ make("UIGridLayout", { CellSize = UDim2.new(0.2, -8, 0, 130), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	if lastResults then
		for i, r in ipairs(lastResults) do
			task.delay(0.12 * i, function()
				if not results.Parent then
					return
				end
				chairCard(results, r.id, i, function(c)
					label({ Size = UDim2.new(1, -8, 0, 18), Position = UDim2.fromOffset(4, 108), Font = Enum.Font.GothamBold, MaxText = 13, ZIndex = 23, Parent = c,
						Text = r.duplicate and ("+" .. r.coins .. " 🪙") or ("🆕 " .. t("gacha_new")), TextColor3 = r.duplicate and C.muted or C.accent })
				end)
			end)
		end
	else
		-- vitrine: uma cadeira de cada raridade
		local shown = {}
		for _, item in ipairs(lobby.items) do
			if item.rarity and not shown[item.rarity] then
				shown[item.rarity] = true
				chairCard(results, item.id, RARITY[item.rarity].order)
			end
		end
	end
	local spin1 = button({ Size = UDim2.new(0.5, -12, 0, 60), Position = UDim2.new(0, 8, 1, -68), BackgroundColor3 = Color3.fromRGB(150, 70, 240), MaxText = 20, ZIndex = 22, Parent = machine,
		Text = "🎰 " .. t("gacha_spin1") .. "\n🪙 " .. formatCoins(shop.spinCost) })
	local spin10 = button({ Size = UDim2.new(0.5, -12, 0, 60), Position = UDim2.new(0.5, 4, 1, -68), BackgroundColor3 = Color3.fromRGB(255, 160, 20), MaxText = 20, ZIndex = 22, Parent = machine,
		Text = "🎰 " .. t("gacha_spin10") .. "\n🪙 " .. formatCoins(shop.spin10Cost) })
	local spinning = false
	local function spin(count)
		if spinning then
			return
		end
		spinning = true
		local ok, res = Remotes.SpinGacha:InvokeServer(count)
		spinning = false
		if not ok then
			showBanner(t("noCoins"), 1.5)
			return
		end
		local best = res[1]
		for _, r in ipairs(res) do
			if RARITY[r.rarity].order > RARITY[best.rarity].order then
				best = r
			end
		end
		if RARITY[best.rarity].order >= 3 then
			showBanner("✨ " .. t("rarity_" .. best.rarity) .. "! " .. ITEM_BY_ID[best.id].name, 2.5)
			banner.TextColor3 = RARITY[best.rarity].color
		end
		openGacha(res)
	end
	spin1.Activated:Connect(function()
		spin(1)
	end)
	spin10.Activated:Connect(function()
		spin(10)
	end)
end

local chairShopToken = 0
local function openChairShop()
	openPanel = "chairshop"
	chairShopToken += 1
	local token = chairShopToken
	local body = openModal("⏰ " .. t("chairshop"))
	local shop = Remotes.GetChairShop:InvokeServer()
	local timer = label({ Size = UDim2.new(1, 0, 0, 30), TextColor3 = C.accent, MaxText = 22, ZIndex = 22, Parent = body })
	local endsAt = os.clock() + shop.secondsLeft
	task.spawn(function()
		while chairShopToken == token and modal.Visible and openPanel == "chairshop" do
			local left = endsAt - os.clock()
			timer.Text = "⏳ " .. t("chairshop_changes", formatTime(left))
			if left <= 0 then
				openChairShop()
				return
			end
			task.wait(1)
		end
	end)
	local area = make("Frame", { Size = UDim2.new(1, 0, 1, -40), Position = UDim2.fromOffset(0, 40), BackgroundTransparency = 1, ZIndex = 21, Parent = body })
	local grid = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 21, Parent = area },
		{ make("UIGridLayout", { CellSize = UDim2.new(0.25, -8, 1, -10), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
	for i, offer in ipairs(shop.offers) do
		chairCard(grid, offer.id, i, function(card)
			if offer.discount > 0 then
				label({ Size = UDim2.fromOffset(60, 26), Position = UDim2.new(1, -64, 0, 4), BackgroundTransparency = 0, BackgroundColor3 = C.bad, Text = "-" .. offer.discount .. "%",
					MaxText = 16, ZIndex = 25, Parent = card })
			end
			local owned = profile.owned[offer.id]
			local buy = button({ Size = UDim2.new(1, -16, 0, 44), Position = UDim2.new(0, 8, 1, -52), MaxText = 18, ZIndex = 23, Parent = card,
				Text = owned and ("✅ " .. t("owned")) or ("🪙 " .. formatCoins(offer.price)),
				BackgroundColor3 = owned and C.muted or (profile.coins >= offer.price and C.good or C.panel) })
			buy.Activated:Connect(function()
				if owned then
					return
				end
				local ok, reason = Remotes.BuyChair:InvokeServer(offer.id)
				if ok then
					showBanner("🪑 " .. ITEM_BY_ID[offer.id].name, 2)
					openChairShop()
				elseif reason == "noCoins" then
					showBanner(t("noCoins"), 1.5)
				elseif reason == "expired" then
					showBanner(t("expired"), 1.5)
					openChairShop()
				end
			end)
		end)
	end
end

-- Resultado da ranqueada (cartão grande com os pontos subindo/descendo)
local rankedResultFrame = make("Frame", { Size = UDim2.fromOffset(440, 300), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
	Visible = false, ZIndex = 40, Parent = gui }, { corner(24), stroke(C.accent, 4), gradient(Color3.fromRGB(40, 30, 90), Color3.fromRGB(12, 12, 30)) })
local rrTitle = label({ Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 12), MaxText = 48, ZIndex = 41, Parent = rankedResultFrame })
local rrTier = label({ Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 74), MaxText = 32, ZIndex = 41, Parent = rankedResultFrame })
local rrDelta = label({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.fromOffset(0, 118), MaxText = 44, ZIndex = 41, Parent = rankedResultFrame })
local rrBack = make("Frame", { Size = UDim2.new(1, -60, 0, 18), Position = UDim2.fromOffset(30, 176), BackgroundColor3 = Color3.fromRGB(10, 10, 20), ZIndex = 41, Parent = rankedResultFrame }, { corner(9) })
local rrBar = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.accent, ZIndex = 42, Parent = rrBack }, { corner(9) })
local rrInfo = label({ Size = UDim2.new(1, -20, 0, 80), Position = UDim2.fromOffset(10, 204), Font = Enum.Font.GothamBold, MaxText = 18, ZIndex = 41, Parent = rankedResultFrame })

local function showRankedResult(r)
	rrTitle.Text = (r.won and "🏆 " .. t("ranked_win") or "💔 " .. t("ranked_loss"))
	rrTitle.TextColor3 = r.won and C.accent or C.bad
	local beforeText, beforeTier = tierText(r.before)
	rrTier.Text = beforeText
	rrTier.TextColor3 = tierColor(beforeTier)
	rrDelta.Text = (r.delta >= 0 and "+" or "") .. r.delta
	rrDelta.TextColor3 = r.delta >= 0 and C.good or C.bad
	rrBar.Size = UDim2.fromScale(math.clamp(beforeTier.progress or 0, 0, 1), 1)
	rrBar.BackgroundColor3 = tierColor(beforeTier)
	local extra = { t("ranked_place", r.place) .. "   " .. t("coins", r.coins) }
	if r.won and r.streak > 1 then
		table.insert(extra, t("ranked_streak", r.streak))
	end
	if r.newTitle then
		table.insert(extra, t("ranked_newTitle"))
	end
	rrInfo.Text = table.concat(extra, "\n")
	rankedResultFrame.Visible = true
	rankedResultFrame.Size = UDim2.fromOffset(0, 0)
	TweenService:Create(rankedResultFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(440, 300) }):Play()
	task.delay(1.2, function()
		local afterText, afterTier = tierText(r.after)
		rrTier.Text = afterText
		rrTier.TextColor3 = tierColor(afterTier)
		rrBar.BackgroundColor3 = tierColor(afterTier)
		TweenService:Create(rrBar, TweenInfo.new(0.8, Enum.EasingStyle.Quad), { Size = UDim2.fromScale(math.clamp(afterTier.progress or 0, 0, 1), 1) }):Play()
		if r.promoted then
			rrTitle.Text = t("ranked_promoted")
			rrTitle.TextColor3 = tierColor(afterTier)
		elseif r.demoted then
			rrTitle.Text = t("ranked_demoted")
		end
	end)
	task.delay(7, function()
		rankedResultFrame.Visible = false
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

rankedButton.Activated:Connect(openRanked)
areasButton.Activated:Connect(openAreas)
gachaButton.Activated:Connect(function()
	openGacha(nil)
end)
chairShopButton.Activated:Connect(openChairShop)
queueLeave.Activated:Connect(function()
	Remotes.LeaveRanked:FireServer()
	queueBar.Visible = false
end)
shopButton.Activated:Connect(openShop)
invButton.Activated:Connect(openInventory)
statsButton.Activated:Connect(openStats)
settingsButton.Activated:Connect(openSettings)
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
	elseif action == "gacha" then
		openGacha(nil)
	elseif action == "chairshop" then
		openChairShop()
	elseif action == "ranked" then
		openRanked()
	end
end)

---------------------------------------------------------------------------
-- Atualização da HUD
---------------------------------------------------------------------------
local chestReadyAt = os.clock() + profile.chestWait

local function updateHint()
	seatPanel.Visible = seated and not inMatch and not postVisible
	seatBots.Visible = currentMode ~= "practice"
	seatBotsHint.Visible = seatBots.Visible
	if inMatch then
		hintLabel.Text = ""
	elseif seated then
		hintLabel.Text = "🧩 " .. t("themes_current", themeNames(tableInfo.themes))
	else
		hintLabel.Text = "👉 " .. t("sitHint")
	end
end

seatBots.Activated:Connect(function()
	Remotes.TableAction:FireServer("bots")
end)
seatThemes.Activated:Connect(openThemes)
local function refreshSeatThemes()
	if tableInfo.isLeader then
		seatThemes.Text = "👑 " .. t("themes_pick")
	else
		seatThemes.Text = "🧩 " .. t("themes_leaderIs", tableInfo.leader ~= "" and tableInfo.leader or "?")
	end
	updateHint()
end
seatInvite.Activated:Connect(function()
	local SocialService = game:GetService("SocialService")
	local ok, can = pcall(function()
		return SocialService:CanSendGameInviteAsync(player)
	end)
	if ok and can then
		pcall(function()
			SocialService:PromptGameInvite(player)
		end)
	else
		showBanner(t("table_inviteOff"), 2)
	end
end)
seatLeave.Activated:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
		humanoid.Jump = true
	end
end)

refreshTexts = function()
	shopCaption.Text = t("style")
	rankedCaption.Text = t("ranked")
	areasCaption.Text = t("areas")
	gachaCaption.Text = t("gacha")
	chairShopCaption.Text = t("chairshop")
	queueLeave.Text = t("ranked_leave")
	updateRankCard()
	invCaption.Text = t("inventory")
	statsCaption.Text = t("stats")
	settingsCaption.Text = t("settings")
	seatBotsHint.Text = t("table_botsHint")
	seatBots.Text = "🤖 " .. t("table_bots")
	refreshSeatThemes()
	seatInvite.Text = "💌 " .. t("table_invite")
	seatLeave.Text = "🚪 " .. t("table_leave")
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
	-- placa grande flutuando sobre a mesa (tamanho em studs: cresce de perto, diminui de longe)
	local bb = make("BillboardGui", { Name = "TableSign", Adornee = anchor, Size = UDim2.fromScale(12, 6.5), MaxDistance = 140, AlwaysOnTop = false, LightInfluence = 0, Parent = gui })
	local title = label({ Size = UDim2.new(1, 0, 0.3, 0), MaxText = 60, TextStrokeTransparency = 0, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.LuckiestGuy, Parent = bb })
	local count = label({ Size = UDim2.new(1, 0, 0.42, 0), Position = UDim2.fromScale(0, 0.28), MaxText = 110, TextStrokeTransparency = 0, Font = Enum.Font.LuckiestGuy, Parent = bb })
	local status = label({ Size = UDim2.new(1, 0, 0.26, 0), Position = UDim2.fromScale(0, 0.72), MaxText = 44, TextStrokeTransparency = 0, TextColor3 = C.text, Font = Enum.Font.LuckiestGuy, Parent = bb })
	local function update()
		local modeId = model:GetAttribute("Mode")
		title.Text = lobby.modes[modeId] or modeId
		if model:GetAttribute("Ranked") then
			-- mesas da arena: só a fila ranqueada coloca gente aqui
			title.TextColor3 = C.bad
			local playing = model:GetAttribute("State") == "playing"
			count.Text = "⚔️"
			status.Text = playing and t("round", model:GetAttribute("Round") or 0, model:GetAttribute("TotalRounds") or 0) or t("ranked")
			status.TextColor3 = playing and C.good or C.muted
			return
		end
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

-- Etiquetas da Vitrine da Hora (nome, raridade e preço no idioma de cada um)
local function setupShowcaseLabel(bb)
	if not bb:IsA("BillboardGui") or bb.Name ~= "ShowcaseLabel" then
		return
	end
	local item = ITEM_BY_ID[bb:GetAttribute("ChairId")]
	if not item then
		return
	end
	local rarity = RARITY[item.rarity]
	local discount = bb:GetAttribute("Discount") or 0
	-- placa com fundo escuro e borda da cor da raridade (o texto encolhe para caber, nunca corta)
	local plate = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(24, 20, 60), BackgroundTransparency = 0.15, Parent = bb },
		{ make("UICorner", { CornerRadius = UDim.new(0.18, 0) }), stroke(rarity and rarity.color or C.accent, 3),
			make("UIPadding", { PaddingTop = UDim.new(0.06, 0), PaddingBottom = UDim.new(0.06, 0), PaddingLeft = UDim.new(0.05, 0), PaddingRight = UDim.new(0.05, 0) }) })
	label({ Size = UDim2.new(1, 0, 0.42, 0), Text = item.name, Font = Enum.Font.LuckiestGuy, MaxText = 40, TextStrokeTransparency = 0, Parent = plate })
	label({ Size = UDim2.new(1, 0, 0.26, 0), Position = UDim2.fromScale(0, 0.42), Text = t("rarity_" .. item.rarity), TextColor3 = rarity and rarity.color or C.text,
		Font = Enum.Font.LuckiestGuy, MaxText = 30, TextStrokeTransparency = 0, Parent = plate })
	label({ Size = UDim2.new(1, 0, 0.32, 0), Position = UDim2.fromScale(0, 0.68), Font = Enum.Font.LuckiestGuy, MaxText = 34, TextStrokeTransparency = 0, TextColor3 = C.accent, Parent = plate,
		Text = "🪙 " .. formatCoins(bb:GetAttribute("Price") or 0) .. (discount > 0 and ("  -" .. discount .. "%") or "") })
end
for _, d in ipairs(Workspace:GetDescendants()) do
	setupShowcaseLabel(d)
end
Workspace.DescendantAdded:Connect(function(d)
	task.defer(setupShowcaseLabel, d)
end)

local tablesFolder = Workspace:WaitForChild("Tables", 30)
if tablesFolder then
	for _, model in ipairs(tablesFolder:GetChildren()) do
		task.spawn(setupTableSign, model)
	end
	tablesFolder.ChildAdded:Connect(setupTableSign)
end

---------------------------------------------------------------------------
-- Tela da partida: jogadores à esquerda, pergunta grande em cima com relógio,
-- respostas reveladas embaixo da pergunta e barra de resposta grande no rodapé.
-- Cores próprias do Ninguém Disse! (roxo-índigo com dourado).
local M = {
	panel = Color3.fromRGB(58, 46, 140),
	panelDark = Color3.fromRGB(34, 26, 92),
	line = Color3.fromRGB(16, 12, 44),
	ink = Color3.fromRGB(28, 22, 70),
	card = Color3.fromRGB(255, 255, 255),
	soft = Color3.fromRGB(236, 234, 250),
	gray = Color3.fromRGB(176, 170, 214),
	red = Color3.fromRGB(255, 92, 102),
	redSoft = Color3.fromRGB(255, 228, 230),
	green = Color3.fromRGB(80, 205, 95),
	yellow = Color3.fromRGB(255, 206, 60),
	skip = Color3.fromRGB(128, 122, 168),
}
local TEAM_COLORS = { Color3.fromRGB(60, 130, 255), Color3.fromRGB(255, 90, 90), Color3.fromRGB(60, 200, 120), Color3.fromRGB(255, 170, 40),
	Color3.fromRGB(170, 90, 255), Color3.fromRGB(40, 200, 220), Color3.fromRGB(255, 110, 200), Color3.fromRGB(150, 150, 150) }
local TIER_ICON = { common = "●", uncommon = "◆", rare = "★", epic = "★★", legendary = "👑", secret = "🔮" }

local function inkLabel(props)
	props.TextColor3 = props.TextColor3 or M.card
	props.TextStrokeTransparency = props.TextStrokeTransparency or 1
	return label(props)
end

-- painel roxo com degradê e borda escura
local function panel(props, extra)
	local children = { corner(props.Radius or 18), stroke(M.line, props.Stroke or 3),
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(M.panel, M.panelDark) }) }
	for _, c in ipairs(extra or {}) do
		table.insert(children, c)
	end
	props.Radius, props.Stroke = nil, nil
	props.BackgroundColor3 = Color3.new(1, 1, 1)
	return make("Frame", props, children)
end

local function pill(parent, props)
	local f = make("Frame", { Size = props.Size, Position = props.Position, AnchorPoint = props.AnchorPoint, BackgroundColor3 = props.Color, Parent = parent }, { corner(16) })
	local l = label({ Size = UDim2.fromScale(1, 1), Text = props.Text or "", MaxText = props.MaxText or 18, Font = Enum.Font.FredokaOne, TextStrokeTransparency = 0.6,
		TextColor3 = props.TextColor or Color3.new(1, 1, 1), Parent = f })
	make("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }).Parent = f
	return f, l
end

local function bigLabel(props)
	props.Font = props.Font or Enum.Font.LuckiestGuy
	props.TextColor3 = props.TextColor3 or M.card
	props.TextStrokeTransparency = 0
	props.TextStrokeColor3 = M.line
	return label(props)
end

local matchRoot = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = gui })

-- Cartão da pergunta (em cima, no centro)
local qCard = panel({ Size = UDim2.new(0.5, 0, 0, 160), Position = UDim2.new(0.5, 0, 0, 12), AnchorPoint = Vector2.new(0.5, 0), Parent = matchRoot, Radius = 22 },
	{ make("UISizeConstraint", { MinSize = Vector2.new(360, 0), MaxSize = Vector2.new(820, 999) }) })
local roundLabel = bigLabel({ Size = UDim2.new(0.4, 0, 0, 26), Position = UDim2.fromOffset(18, 12), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 22, TextColor3 = M.yellow, Parent = qCard })
local themeLabel = inkLabel({ Size = UDim2.new(0.5, 0, 0, 24), Position = UDim2.new(1, -18, 0, 12), AnchorPoint = Vector2.new(1, 0), TextXAlignment = Enum.TextXAlignment.Right,
	Font = Enum.Font.FredokaOne, MaxText = 20, TextColor3 = M.gray, Parent = qCard })
local questionLabel = bigLabel({ Size = UDim2.new(1, -36, 0, 80), Position = UDim2.fromOffset(18, 42), MaxText = 44, Parent = qCard })
local timerBack = make("Frame", { Size = UDim2.new(1, -36, 0, 12), Position = UDim2.new(0, 18, 1, -26), BackgroundColor3 = M.line, Parent = qCard }, { corner(6) })
local timerBar = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = M.green, Parent = timerBack }, { corner(6) })

-- Relógio redondo à direita da pergunta
local clock = make("Frame", { Size = UDim2.fromOffset(104, 104), Position = UDim2.new(1, 16, 0, 8), BackgroundColor3 = M.panelDark, Parent = qCard }, { corner(52) })
local clockRing = stroke(M.green, 7)
clockRing.Parent = clock
local clockLabel = bigLabel({ Size = UDim2.new(1, -20, 1, -20), Position = UDim2.fromOffset(10, 10), MaxText = 44, Text = "", Parent = clock })

-- Jogadores (cartões à esquerda)
local playerStrip = make("Frame", { Size = UDim2.new(0, 290, 0.7, 0), Position = UDim2.fromOffset(14, 70), BackgroundTransparency = 1, Parent = matchRoot },
	{ make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
local chips = {} -- [id] = { frame, status, score }

-- Respostas reveladas (embaixo da pergunta)
local revealList = make("Frame", { Size = UDim2.new(0.5, 0, 0, 0), Position = UDim2.new(0.5, 0, 0, 186), AnchorPoint = Vector2.new(0.5, 0), AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1, Parent = matchRoot },
	{ make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = Enum.HorizontalAlignment.Center }),
		make("UISizeConstraint", { MinSize = Vector2.new(360, 0), MaxSize = Vector2.new(820, 9999) }) })

-- Barra de resposta (rodapé)
local dock = panel({ Size = UDim2.new(0.58, 0, 0, 150), Position = UDim2.new(0.5, 0, 1, -14), AnchorPoint = Vector2.new(0.5, 1), Parent = matchRoot, Radius = 22 },
	{ make("UISizeConstraint", { MinSize = Vector2.new(360, 0), MaxSize = Vector2.new(860, 999) }) })
local statusLabel = inkLabel({ Size = UDim2.new(1, -36, 0, 24), Position = UDim2.fromOffset(18, 10), Font = Enum.Font.FredokaOne, MaxText = 20, TextColor3 = M.card, Text = "", Parent = dock })
local INPUT_POS = UDim2.fromOffset(18, 40)
local inputBox = make("TextBox", { Size = UDim2.new(0.74, -26, 0, 66), Position = INPUT_POS, BackgroundColor3 = M.card, TextColor3 = M.ink,
	PlaceholderColor3 = Color3.fromRGB(150, 146, 180), Font = Enum.Font.FredokaOne, TextScaled = true, ClearTextOnFocus = false, Text = "", TextXAlignment = Enum.TextXAlignment.Left, Parent = dock },
	{ corner(16), make("UITextSizeConstraint", { MaxTextSize = 34 }), make("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 10) }) })
local inputStroke = stroke(M.line, 3)
inputStroke.Parent = inputBox
local submitButton = button({ Size = UDim2.new(0.26, -18, 0, 66), Position = UDim2.new(0.74, 0, 0, 40), BackgroundColor3 = M.green, Font = Enum.Font.LuckiestGuy, MaxText = 32, Parent = dock })
local skipButton = button({ Size = UDim2.new(0.18, 0, 0, 30), Position = UDim2.new(1, -18, 1, -10), AnchorPoint = Vector2.new(1, 1), BackgroundColor3 = M.skip, MaxText = 18, Parent = dock })
local footLabel = inkLabel({ Size = UDim2.new(0.7, 0, 0, 20), Position = UDim2.new(0, 18, 1, -14), AnchorPoint = Vector2.new(0, 1), TextXAlignment = Enum.TextXAlignment.Left,
	Font = Enum.Font.GothamMedium, MaxText = 14, TextColor3 = M.gray, Text = "", Parent = dock })
local lockedView = make("Frame", { Size = UDim2.new(1, -36, 0, 66), Position = INPUT_POS, BackgroundColor3 = M.green, Visible = false, Parent = dock }, { corner(16), stroke(M.line, 3) })
local lockedLabel = bigLabel({ Size = UDim2.new(1, -16, 1, 0), Position = UDim2.fromOffset(8, 0), MaxText = 32, Parent = lockedView })

-- Tentativas erradas (em vermelho, em cima da barra) e "você quis dizer" (desligado por padrão)
local wrongTray = make("Frame", { Size = UDim2.new(1, 0, 0, 32), Position = UDim2.new(0, 0, 0, -42), BackgroundTransparency = 1, Parent = dock },
	{ make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local suggestCard = make("Frame", { Size = UDim2.new(1, 0, 0, 64), Position = UDim2.new(0, 0, 0, -82), BackgroundColor3 = M.panelDark, Visible = false, Parent = dock },
	{ corner(18), stroke(M.yellow, 4) })
local suggestLabel = inkLabel({ Size = UDim2.new(0.56, -16, 1, 0), Position = UDim2.fromOffset(16, 0), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.FredokaOne, MaxText = 24, Parent = suggestCard })
local suggestYes = button({ Size = UDim2.new(0.24, -8, 0, 44), Position = UDim2.new(0.56, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = M.green, MaxText = 20, Parent = suggestCard })
local suggestNo = button({ Size = UDim2.new(0.2, -12, 0, 44), Position = UDim2.new(0.8, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), BackgroundColor3 = M.skip, MaxText = 20, Parent = suggestCard })

local function setMatchVisible(visible)
	inMatch = visible
	matchRoot.Visible = visible
	bottomBar.Visible = not visible
	rightCol.Visible = not visible
	profileCard.Visible = not visible
	coinPill.Visible = not visible
	if visible then
		closeModal()
		queueBar.Visible = false
	end
	updateHint()
end

local canAnswer = false
local pendingSuggestion = nil
local wrongCount = 0
local sendCooldown = 0

local function setDockLocked(text, color)
	canAnswer = false
	inputBox.TextEditable = false
	inputBox.Visible = false
	submitButton.Visible = false
	skipButton.Visible = false
	suggestCard.Visible = false
	lockedView.Visible = true
	lockedView.BackgroundColor3 = color or M.green
	lockedLabel.Text = text
	statusLabel.TextColor3 = M.card
	statusLabel.Text = t("att_waiting")
	footLabel.Text = ""
end

local function setDockOpen(open)
	canAnswer = open
	inputBox.Visible = true
	submitButton.Visible = true
	skipButton.Visible = true
	lockedView.Visible = false
	suggestCard.Visible = false
	pendingSuggestion = nil
	inputBox.TextEditable = open
	inputBox.Text = ""
	inputStroke.Color = M.line
	statusLabel.TextColor3 = M.card
	statusLabel.Text = open and t("att_hint") or ""
	footLabel.Text = open and t("att_foot") or ""
end

local function clearWrong()
	wrongCount = 0
	clear(wrongTray)
end

local function addWrong(text)
	wrongCount += 1
	local items = {}
	for _, c in ipairs(wrongTray:GetChildren()) do
		if c:IsA("GuiObject") then
			table.insert(items, c)
		end
	end
	if #items >= 5 then
		table.sort(items, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		items[1]:Destroy()
	end
	local chip = make("Frame", { LayoutOrder = wrongCount, Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = M.redSoft, Parent = wrongTray },
		{ corner(15), stroke(M.red, 2), make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }) })
	make("TextLabel", { Size = UDim2.fromOffset(0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Text = "✖ " .. text, TextColor3 = M.red,
		Font = Enum.Font.FredokaOne, TextSize = 18, Parent = chip })
	local scale = make("UIScale", { Scale = 0.4, Parent = chip })
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

local function shakeInput()
	inputStroke.Color = M.red
	local base = INPUT_POS
	task.spawn(function()
		for _, dx in ipairs({ -10, 9, -7, 5, -3, 0 }) do
			inputBox.Position = base + UDim2.fromOffset(dx, 0)
			task.wait(0.035)
		end
		inputBox.Position = base
	end)
end

local function submit()
	if not canAnswer or inputBox.Text:match("^%s*$") or os.clock() < sendCooldown then
		return
	end
	sendCooldown = os.clock() + 0.35
	suggestCard.Visible = false
	Remotes.SubmitAnswer:FireServer({ text = inputBox.Text })
end
submitButton.Activated:Connect(submit)
inputBox.FocusLost:Connect(function(enter)
	if enter then
		submit()
	end
end)
inputBox:GetPropertyChangedSignal("Text"):Connect(function()
	if inputStroke.Color == M.red then
		inputStroke.Color = M.line
	end
end)
skipButton.Activated:Connect(function()
	if canAnswer then
		Remotes.SubmitAnswer:FireServer({ skip = true })
	end
end)
suggestYes.Activated:Connect(function()
	if canAnswer and pendingSuggestion then
		Remotes.SubmitAnswer:FireServer({ confirm = pendingSuggestion })
	end
end)
suggestNo.Activated:Connect(function()
	suggestCard.Visible = false
	pendingSuggestion = nil
	if canAnswer then
		inputBox.Text = ""
		inputBox:CaptureFocus()
	end
end)

-- Jogadores
local function chipStatus(id, text, color)
	local c = chips[id]
	if c then
		c.status.Text = text
		c.status.TextColor3 = color or M.gray
	end
end

local function renderScores(roster)
	local teamMode = currentMode and Config.MODES[currentMode] and Config.MODES[currentMode].teamSize > 1
	local sorted = table.clone(roster)
	table.sort(sorted, function(a, b)
		return a.total > b.total
	end)
	local seen = {}
	for i, p in ipairs(sorted) do
		seen[p.id] = true
		local c = chips[p.id]
		if not c then
			local frame = panel({ Size = UDim2.new(1, 0, 0, 72), Parent = playerStrip, Radius = 18 })
			if p.id == myId then
				frame:FindFirstChildOfClass("UIStroke").Color = M.yellow
			end
			local face = make("ImageLabel", { Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = M.soft, Parent = frame }, { corner(28), stroke(M.line, 2) })
			if p.isBot then
				inkLabel({ Size = UDim2.fromScale(1, 1), Text = "🤖", MaxText = 32, Parent = face })
			elseif tonumber(p.id) then
				task.spawn(function()
					local ok, img = pcall(function()
						return Players:GetUserThumbnailAsync(tonumber(p.id), Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)
					end)
					if ok then
						face.Image = img
					end
				end)
			end
			local nameL = bigLabel({ Size = UDim2.new(1, -140, 0, 26), Position = UDim2.fromOffset(72, 10), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.FredokaOne, MaxText = 20,
				Text = (p.badge and (p.badge .. " ") or "") .. p.name, Parent = frame })
			local status = inkLabel({ Size = UDim2.new(1, -140, 0, 20), Position = UDim2.fromOffset(72, 40), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium, MaxText = 15,
				TextColor3 = M.gray, Text = "", Parent = frame })
			local score = bigLabel({ Size = UDim2.new(0, 60, 1, -16), Position = UDim2.new(1, -12, 0, 8), AnchorPoint = Vector2.new(1, 0), TextXAlignment = Enum.TextXAlignment.Right,
				MaxText = 34, TextColor3 = M.yellow, Parent = frame })
			if teamMode then
				make("Frame", { Size = UDim2.new(0, 6, 1, -20), Position = UDim2.new(0, 2, 0, 10), BackgroundColor3 = TEAM_COLORS[((p.team - 1) % #TEAM_COLORS) + 1], BorderSizePixel = 0, Parent = frame }, { corner(3) })
			end
			c = { frame = frame, status = status, score = score, name = nameL, face = face }
			chips[p.id] = c
		end
		c.frame.LayoutOrder = i
		c.score.Text = tostring(p.total)
		if p.alive == false then
			c.frame.BackgroundTransparency = 0.5
			c.status.Text = "💀 " .. t("att_out")
		end
	end
	for id, c in pairs(chips) do
		if not seen[id] then
			c.frame:Destroy()
			chips[id] = nil
		end
	end
end

-- Comemoração de resposta Épica, Lendária ou Secreta
local celebrateQueue = {}
local celebrating = false
local CONFETTI = { Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 200, 40), Color3.fromRGB(70, 200, 120), Color3.fromRGB(60, 140, 255), Color3.fromRGB(190, 90, 255), Color3.fromRGB(255, 120, 200) }

local function playSound(id, volume, pitch)
	local s = make("Sound", { SoundId = id, Volume = volume or 0.6, PlaybackSpeed = pitch or 1, Parent = gui })
	s:Play()
	task.delay(4, function()
		s:Destroy()
	end)
end

local function runCelebration(job)
	local tierName, color = job.tier, TIER_COLORS[job.tier] or M.yellow
	local big = tierName ~= "epic"
	local secret = tierName == "secret"
	local layer = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 40, Parent = gui })
	local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = secret and color or Color3.new(1, 1, 1), BackgroundTransparency = big and 0.25 or 0.6, ZIndex = 40, Parent = layer })
	TweenService:Create(flash, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()

	-- raios girando atrás do texto
	local rays
	if big then
		rays = make("Frame", { Size = UDim2.fromOffset(900, 900), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 41, Parent = layer })
		for i = 1, 12 do
			make("Frame", { Size = UDim2.fromOffset(70, 900), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Rotation = i * 15,
				BackgroundColor3 = color, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 41, Parent = rays },
				{ make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }) }) })
		end
		local scaleR = make("UIScale", { Scale = 0.2, Parent = rays })
		TweenService:Create(scaleR, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(rays, TweenInfo.new(3, Enum.EasingStyle.Linear), { Rotation = 90 }):Play()
	end

	-- texto grande
	local title = make("TextLabel", { Size = UDim2.new(0.8, 0, 0, big and 120 or 80), Position = UDim2.fromScale(0.5, 0.42), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
		Text = (TIER_ICON[tierName] or "") .. " " .. t("celebrate_" .. tierName) .. " " .. (TIER_ICON[tierName] or ""), Font = Enum.Font.LuckiestGuy, TextScaled = true,
		TextColor3 = secret and Color3.new(1, 1, 1) or color, ZIndex = 43, Parent = layer },
		{ make("UIStroke", { Color = M.ink, Thickness = 5 }), make("UITextSizeConstraint", { MaxTextSize = big and 110 or 70 }) })
	local gradient
	if secret then
		gradient = make("UIGradient", { Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 190)), ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 210, 60)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 230, 255)), ColorSequenceKeypoint.new(0.75, Color3.fromRGB(170, 90, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 190)) }), Parent = title })
	end
	local tScale = make("UIScale", { Scale = 0.1, Parent = title })
	TweenService:Create(tScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local sub = make("TextLabel", { Size = UDim2.new(0.7, 0, 0, 40), Position = UDim2.new(0.5, 0, 0.42, big and 78 or 56), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1,
		Text = job.who .. " • " .. (job.answer or "") .. "  +" .. tostring(job.points or 0), Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 43, Parent = layer },
		{ make("UIStroke", { Color = M.ink, Thickness = 3 }), make("UITextSizeConstraint", { MaxTextSize = 34 }) })

	-- confete
	local pieces = big and (secret and 70 or 45) or 20
	local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	for _ = 1, pieces do
		local x = math.random()
		local p = make("Frame", { Size = UDim2.fromOffset(math.random(8, 16), math.random(10, 20)), Position = UDim2.new(x, 0, 0, -30), Rotation = math.random(0, 360),
			BackgroundColor3 = CONFETTI[math.random(1, #CONFETTI)], BorderSizePixel = 0, ZIndex = 42, Parent = layer })
		local fall = 1.4 + math.random() * 1.4
		TweenService:Create(p, TweenInfo.new(fall, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Position = UDim2.new(x + (math.random() - 0.5) * 0.2, 0, 0, vp.Y + 40), Rotation = p.Rotation + math.random(-540, 540) }):Play()
	end

	if secret then
		playSound("rbxasset://sounds/electronicpingshort.wav", 0.8, 0.8)
		task.delay(0.15, playSound, "rbxasset://sounds/electronicpingshort.wav", 0.8, 1.2)
		task.delay(0.3, playSound, "rbxasset://sounds/electronicpingshort.wav", 0.8, 1.6)
	elseif big then
		playSound("rbxasset://sounds/electronicpingshort.wav", 0.7, 1)
		task.delay(0.15, playSound, "rbxasset://sounds/electronicpingshort.wav", 0.7, 1.4)
	else
		playSound("rbxasset://sounds/electronicpingshort.wav", 0.5, 1.2)
	end

	-- brilho pulsando / arco-íris girando / tremidinha
	local duration = big and 2.6 or 1.6
	local started = os.clock()
	while os.clock() - started < duration do
		local e = os.clock() - started
		if gradient then
			gradient.Offset = Vector2.new(math.sin(e * 3) * 0.5, 0)
			gradient.Rotation = (e * 120) % 360
		end
		title.Rotation = (big and e < 1) and math.sin(e * 40) * (1 - e) * 6 or 0
		task.wait()
	end
	TweenService:Create(tScale, TweenInfo.new(0.25), { Scale = 0 }):Play()
	TweenService:Create(sub, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
	if rays then
		TweenService:Create(rays:FindFirstChildOfClass("UIScale"), TweenInfo.new(0.25), { Scale = 0 }):Play()
	end
	task.wait(0.3)
	layer:Destroy()
end

local function celebrate(job)
	table.insert(celebrateQueue, job)
	if celebrating then
		return
	end
	celebrating = true
	task.spawn(function()
		while #celebrateQueue > 0 do
			runCelebration(table.remove(celebrateQueue, 1))
		end
		celebrating = false
	end)
end

local function revealRow(row, order)
	local tierColor = row.tier and TIER_COLORS[row.tier] or M.gray
	local special = row.tier == "legendary" or row.tier == "secret"
	local card = panel({ LayoutOrder = order, Size = UDim2.new(1, 0, 0, 74), Parent = revealList, Radius = 18 })
	if row.isYou or special then
		local st = card:FindFirstChildOfClass("UIStroke")
		st.Color = special and tierColor or M.yellow
		st.Thickness = 4
	end
	local face = make("ImageLabel", { Size = UDim2.fromOffset(56, 56), Position = UDim2.fromOffset(9, 9), BackgroundColor3 = M.soft, Parent = card }, { corner(28), stroke(M.line, 2) })
	local chip = chips[row.id]
	if chip and chip.face.Image ~= "" then
		face.Image = chip.face.Image
	else
		inkLabel({ Size = UDim2.fromScale(1, 1), Text = "🤖", MaxText = 30, Parent = face })
	end
	bigLabel({ Size = UDim2.new(0.22, 0, 1, 0), Position = UDim2.fromOffset(72, 0), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.FredokaOne, MaxText = 18,
		Text = (row.badge and (row.badge .. " ") or "") .. row.name, Parent = card })
	local answerText, answerColor = row.answer, M.card
	if row.invalid then
		answerText, answerColor = "✖ " .. (row.answer or t("invalid")), M.red
	elseif row.skipped then
		answerText, answerColor = t("att_skipped"), M.gray
	elseif not row.answer then
		answerText, answerColor = t("noAnswer"), M.gray
	end
	bigLabel({ Size = UDim2.new(0.34, 0, 1, -16), Position = UDim2.new(0.22, 82, 0, 8), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 32,
		TextColor3 = answerColor, Text = answerText or "", Parent = card })
	if row.tier then
		local text = (TIER_ICON[row.tier] or "") .. " " .. t("tier_" .. row.tier)
		if row.sharedWith and row.sharedWith > 1 then
			text = text .. "  ×" .. row.sharedWith
		end
		pill(card, { Size = UDim2.new(0.22, 0, 0, 34), Position = UDim2.new(0.84, -10, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5), Color = tierColor, Text = text, MaxText = 17 })
	end
	local pts = row.points or 0
	bigLabel({ Size = UDim2.new(0.14, 0, 1, 0), Position = UDim2.new(1, -14, 0, 0), AnchorPoint = Vector2.new(1, 0), TextXAlignment = Enum.TextXAlignment.Right,
		MaxText = 38, TextColor3 = pts > 0 and M.yellow or M.gray, Text = "+" .. pts, Parent = card })
	if row.sharedWith and row.sharedWith > 1 and row.basePoints then
		inkLabel({ Size = UDim2.new(0.3, 0, 0, 16), Position = UDim2.new(1, -14, 1, -4), AnchorPoint = Vector2.new(1, 1), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBold,
			MaxText = 12, TextColor3 = M.red, Text = t("att_repeated", row.basePoints), Parent = card })
	end
	local scale = make("UIScale", { Scale = 0.5, Parent = card })
	TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	chipStatus(row.id, "", M.gray)
	if row.tier == "epic" or special then
		celebrate({ tier = row.tier, who = row.name, answer = row.answer, points = row.points })
	end
end

-- Tela de espera entre partidas (jogo contínuo): Pronto / Sair / Temas (líder)
local postCard = panel({ Size = UDim2.fromOffset(460, 400), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Parent = gui, Radius = 26 })
local postTitle = bigLabel({ Size = UDim2.new(1, -40, 0, 44), Position = UDim2.fromOffset(20, 16), MaxText = 36, TextColor3 = M.yellow, Parent = postCard })
local postSub = inkLabel({ Size = UDim2.new(1, -40, 0, 24), Position = UDim2.fromOffset(20, 62), Font = Enum.Font.FredokaOne, MaxText = 20, TextColor3 = M.gray, Parent = postCard })
local spinner = make("Frame", { Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0.5, 0, 0, 108), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Parent = postCard })
for i = 1, 8 do
	local a = math.rad(i * 45)
	make("Frame", { Size = UDim2.fromOffset(7, 7), Position = UDim2.new(0.5 + math.cos(a) * 0.45, 0, 0.5 + math.sin(a) * 0.45, 0), AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = M.yellow, BackgroundTransparency = (i - 1) / 9, Parent = spinner }, { corner(4) })
end
local postList = make("Frame", { Size = UDim2.new(1, -40, 0, 150), Position = UDim2.fromOffset(20, 134), BackgroundTransparency = 1, Parent = postCard },
	{ make("UIGridLayout", { CellSize = UDim2.new(0.5, -4, 0, 30), CellPadding = UDim2.fromOffset(8, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
local postReady = button({ Size = UDim2.new(0.6, -6, 0, 60), Position = UDim2.new(0, 20, 1, -84), BackgroundColor3 = M.green, Font = Enum.Font.LuckiestGuy, MaxText = 28, Parent = postCard })
local postLeave = button({ Size = UDim2.new(0.4, -34, 0, 60), Position = UDim2.new(1, -20, 1, -84), AnchorPoint = Vector2.new(1, 0), BackgroundColor3 = M.red, Font = Enum.Font.LuckiestGuy, MaxText = 26, Parent = postCard })
local postThemes = button({ Size = UDim2.new(1, -40, 0, 0), Position = UDim2.new(0, 20, 1, -16), AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = M.skip, MaxText = 16, Parent = postCard })
postThemes.Size = UDim2.new(1, -40, 0, 0)
postThemes.Visible = false

local function hidePost()
	postVisible = false
	postCard.Visible = false
	updateHint()
end

task.spawn(function()
	while true do
		if postVisible then
			spinner.Rotation = (spinner.Rotation + 12) % 360
		end
		task.wait(0.05)
	end
end)

local function showPost(data)
	closeModal()
	postVisible = true
	postCard.Visible = true
	seatPanel.Visible = false
	postTitle.Text = t("post_title")
	postSub.Text = t("post_waiting", data.readyCount or 0, data.total or 1)
	clear(postList)
	for i, p in ipairs(data.players or {}) do
		local row = make("Frame", { LayoutOrder = i, BackgroundColor3 = M.panelDark, Parent = postList }, { corner(10) })
		inkLabel({ Size = UDim2.new(1, -12, 1, 0), Position = UDim2.fromOffset(8, 0), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.FredokaOne, MaxText = 17,
			TextColor3 = p.ready and M.green or M.gray, Text = (p.ready and "✔ " or "⏳ ") .. p.name, Parent = row })
	end
	if data.youReady then
		postReady.Text = t("post_readyDone")
		postReady.BackgroundColor3 = M.skip
	else
		postReady.Text = "✔ " .. t("post_ready") .. " (" .. (data.readyCount or 0) .. "/" .. (data.total or 1) .. ")"
		postReady.BackgroundColor3 = M.green
	end
	postLeave.Text = t("post_leave")
	postThemes.Visible = tableInfo.isLeader
	postThemes.Size = UDim2.new(1, -40, 0, tableInfo.isLeader and 34 or 0)
	postThemes.Text = "👑 " .. t("themes_pick") .. " · " .. themeNames(tableInfo.themes)
	postCard.Size = UDim2.fromOffset(460, tableInfo.isLeader and 420 or 384)
	updateHint()
end

postReady.Activated:Connect(function()
	Remotes.TableAction:FireServer("ready")
end)
postLeave.Activated:Connect(function()
	hidePost()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
		humanoid.Jump = true
	end
end)
postThemes.Activated:Connect(function()
	openThemes()
end)

local timerTween
local questionEndsAt = 0
task.spawn(function()
	while true do
		if inMatch and questionEndsAt > 0 then
			local left = math.max(0, math.ceil(questionEndsAt - os.clock()))
			clockLabel.Text = tostring(left)
			clockLabel.TextColor3 = left <= 5 and M.red or M.card
			clockRing.Color = left <= 5 and M.red or (left <= 12 and M.yellow or M.green)
		end
		task.wait(0.2)
	end
end)

Remotes.MatchEvent.OnClientEvent:Connect(function(eventName, data)
	if eventName == "seated" then
		seated = true
		currentMode = data.mode
		updateHint()
	elseif eventName == "tableInfo" then
		tableInfo = data
		refreshSeatThemes()
	elseif eventName == "leftTable" then
		hidePost()
		seated = false
		setMatchVisible(false)
	elseif eventName == "start" then
		hidePost()
		currentMode = data.mode
		for id, c in pairs(chips) do
			c.frame:Destroy()
			chips[id] = nil
		end
		setMatchVisible(true)
		dock.Visible = true
		clear(revealList)
		clearWrong()
		renderScores(data.roster)
		questionLabel.Text = t("att_getReady")
		themeLabel.Text = ""
		roundLabel.Text = ""
		clockLabel.Text = ""
		questionEndsAt = 0
		setDockOpen(false)
		statusLabel.Text = t("rules")
		inputBox.PlaceholderText = t("typeAnswer")
		submitButton.Text = t("att_lock")
		skipButton.Text = t("att_skip")
		suggestYes.Text = t("att_yes")
		suggestNo.Text = t("att_no")
	elseif eventName == "question" then
		table.clear(celebrateQueue)
		clear(revealList)
		clearWrong()
		roundLabel.Text = data.totalRounds > 0 and (data.round .. "/" .. data.totalRounds) or t("roundBattle", data.round)
		if data.final then
			roundLabel.Text = "🏆 " .. roundLabel.Text
		end
		themeLabel.Text = data.themeIcon .. " " .. data.themeName
		questionLabel.Text = data.text
		dock.Visible = true
		setDockOpen(data.canAnswer)
		for id, c in pairs(chips) do
			if c.frame.BackgroundTransparency < 0.4 then
				chipStatus(id, "💭 " .. t("att_thinking"), M.gray)
			end
		end
		if data.canAnswer then
			inputBox:CaptureFocus()
		else
			statusLabel.Text = t("att_spectating")
		end
		if timerTween then
			timerTween:Cancel()
		end
		questionEndsAt = os.clock() + data.time
		timerBar.Size = UDim2.fromScale(1, 1)
		timerBar.BackgroundColor3 = M.green
		timerTween = TweenService:Create(timerBar, TweenInfo.new(data.time, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1), BackgroundColor3 = M.red })
		timerTween:Play()
	elseif eventName == "attempt" then
		if data.status == "notfound" then
			addWrong(data.text or "?")
			shakeInput()
			statusLabel.TextColor3 = M.red
			statusLabel.Text = t("att_notfound", data.text or "")
			inputBox.Text = ""
			if canAnswer then
				inputBox:CaptureFocus()
			end
		elseif data.status == "suggest" then
			pendingSuggestion = data.answerId
			suggestLabel.Text = t("att_suggest", data.suggestion or "?")
			suggestCard.Visible = true
			local sc = suggestCard:FindFirstChildOfClass("UIScale") or make("UIScale", { Parent = suggestCard })
			sc.Scale = 0.7
			TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			statusLabel.TextColor3 = M.gray
			statusLabel.Text = t("att_suggestHint")
		elseif data.status == "locked" then
			setDockLocked("🔒 " .. (data.answer or ""), M.green)
		elseif data.status == "skipped" then
			setDockLocked("⏭ " .. t("att_skipped"), M.gray)
		end
	elseif eventName == "locked" then
		chipStatus(data.id, "✔ " .. t("att_ready"), M.green)
	elseif eventName == "reveal" then
		canAnswer = false
		inputBox.TextEditable = false
		dock.Visible = false
		questionEndsAt = 0
		clockLabel.Text = "👀"
		clear(revealList)
		for i, row in ipairs(data.rows) do
			task.delay(0.5 * i, function()
				revealRow(row, i)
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
		local ranked = currentMode and Config.MODES[currentMode] and Config.MODES[currentMode].rankedQueue
		task.delay(5, function()
			setMatchVisible(false)
			if ranked then
				seated = false
			end
			updateHint()
		end)
	elseif eventName == "postMatch" then
		setMatchVisible(false)
		seated = true
		showPost(data)
	elseif eventName == "aborted" then
		setMatchVisible(false)
	elseif eventName == "rankedQueue" then
		queueBar.Visible = data.inQueue == true and not inMatch
		if data.inQueue then
			queueLabel.Text = "⚔️ " .. t("ranked_queue", data.waited or 0) .. " (" .. (data.size or 1) .. "/" .. (data.needed or 2) .. ")"
		end
	elseif eventName == "rankedFound" then
		queueBar.Visible = false
		closeModal()
		showBanner(t("ranked_found"), 2)
	elseif eventName == "rankedResult" then
		task.delay(5.2, function()
			showRankedResult(data)
		end)
	elseif eventName == "toast" then
		showBanner(t(data.key, data.value), 2.5)
	end
end)

-- levantou da cadeira (pulo): volta a dica normal
local function watchCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.Seated:Connect(function(active)
		if not active then
			seated = false
			hidePost()
		end
	end)
end
player.CharacterAdded:Connect(watchCharacter)
if player.Character then
	task.spawn(watchCharacter, player.Character)
end

refreshTexts()
