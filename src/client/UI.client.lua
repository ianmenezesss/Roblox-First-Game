-- Interface do jogador: menu (idioma, modo, temas), rodada, revelação e resultado.
-- Toda a UI é criada por código para funcionar logo de cara; depois dá para trocar
-- por uma UI feita no Studio mantendo os mesmos eventos.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {}
for _, name in ipairs({ "GetLobbyData", "SetLanguage", "JoinQueue", "LeaveQueue", "SubmitAnswer", "MatchEvent" }) do
	Remotes[name] = RemotesFolder:WaitForChild(name)
end

local player = Players.LocalPlayer
local lobby -- dados vindos do servidor
local S = {} -- textos no idioma atual
local selectedMode = "duel"
local selectedThemes = { general = true }
local inQueue = false

local TIER_COLORS = {}
for _, t in ipairs(Config.TIERS) do
	TIER_COLORS[t.name] = Color3.fromRGB(t.color[1], t.color[2], t.color[3])
end

local COLORS = {
	bg = Color3.fromRGB(24, 26, 38),
	panel = Color3.fromRGB(36, 40, 58),
	accent = Color3.fromRGB(255, 196, 0),
	good = Color3.fromRGB(70, 200, 110),
	bad = Color3.fromRGB(230, 70, 70),
	text = Color3.fromRGB(240, 240, 250),
	muted = Color3.fromRGB(150, 155, 175),
	selected = Color3.fromRGB(80, 120, 255),
}

local function t(key, ...)
	local text = S[key] or key
	if select("#", ...) > 0 then
		return string.format(text, ...)
	end
	return text
end

---------------------------------------------------------------------------
-- Helpers de UI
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

local function label(props)
	local maxText = props.MaxText or 28
	props.MaxText = nil
	props.BackgroundTransparency = props.BackgroundTransparency or 1
	props.TextColor3 = props.TextColor3 or COLORS.text
	props.Font = props.Font or Enum.Font.GothamBold
	props.TextScaled = props.TextScaled ~= false
	props.TextWrapped = true
	return make("TextLabel", props, { make("UITextSizeConstraint", { MaxTextSize = maxText }) })
end

local function button(props)
	local maxText = props.MaxText or 22
	props.MaxText = nil
	props.BackgroundColor3 = props.BackgroundColor3 or COLORS.panel
	props.TextColor3 = props.TextColor3 or COLORS.text
	props.Font = props.Font or Enum.Font.GothamBold
	props.TextScaled = true
	props.AutoButtonColor = true
	return make("TextButton", props, { corner(10), make("UITextSizeConstraint", { MaxTextSize = maxText }), make("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }) })
end

local gui = make("ScreenGui", { Name = "MenteRaraUI", ResetOnSpawn = false, IgnoreGuiInset = true, Parent = player:WaitForChild("PlayerGui") })

---------------------------------------------------------------------------
-- Menu
---------------------------------------------------------------------------
local lobbyFrame = make("Frame", {
	Name = "Lobby", Size = UDim2.fromScale(0.62, 0.86), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = COLORS.bg, Parent = gui,
}, { corner(18), make("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }) })

local titleLabel = label({ Size = UDim2.new(1, 0, 0.09, 0), TextColor3 = COLORS.accent, MaxText = 48, Parent = lobbyFrame })
local taglineLabel = label({ Size = UDim2.new(1, 0, 0.05, 0), Position = UDim2.fromScale(0, 0.09), Font = Enum.Font.Gotham, TextColor3 = COLORS.muted, Parent = lobbyFrame })
local rulesLabel = label({ Size = UDim2.new(1, 0, 0.06, 0), Position = UDim2.fromScale(0, 0.14), Font = Enum.Font.Gotham, MaxText = 18, Parent = lobbyFrame })

local langRow = make("Frame", { Size = UDim2.new(1, 0, 0.06, 0), Position = UDim2.fromScale(0, 0.21), BackgroundTransparency = 1, Parent = lobbyFrame }, {
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8) }),
})

local modeTitle = label({ Size = UDim2.new(1, 0, 0.04, 0), Position = UDim2.fromScale(0, 0.28), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20, Parent = lobbyFrame })
local modeGrid = make("Frame", { Size = UDim2.new(1, 0, 0.22, 0), Position = UDim2.fromScale(0, 0.32), BackgroundTransparency = 1, Parent = lobbyFrame }, {
	make("UIGridLayout", { CellSize = UDim2.new(0.24, -6, 0.31, -6), CellPadding = UDim2.fromOffset(6, 6) }),
})

local themeTitle = label({ Size = UDim2.new(1, 0, 0.04, 0), Position = UDim2.fromScale(0, 0.55), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20, Parent = lobbyFrame })
local themeGrid = make("ScrollingFrame", {
	Size = UDim2.new(1, 0, 0.27, 0), Position = UDim2.fromScale(0, 0.59), BackgroundTransparency = 1, ScrollBarThickness = 6,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = lobbyFrame,
}, { make("UIGridLayout", { CellSize = UDim2.new(0.24, -6, 0, 44), CellPadding = UDim2.fromOffset(6, 6) }) })

local playButton = button({ Size = UDim2.new(0.4, 0, 0.08, 0), Position = UDim2.fromScale(0.3, 0.9), BackgroundColor3 = COLORS.good, MaxText = 30, Parent = lobbyFrame })
local queueLabel = label({ Size = UDim2.new(0.28, 0, 0.08, 0), Position = UDim2.fromScale(0.72, 0.9), Font = Enum.Font.Gotham, MaxText = 16, TextColor3 = COLORS.muted, Text = "", Parent = lobbyFrame })

---------------------------------------------------------------------------
-- Partida
---------------------------------------------------------------------------
local matchFrame = make("Frame", {
	Name = "Match", Size = UDim2.fromScale(0.7, 0.9), Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = COLORS.bg, Visible = false, Parent = gui,
}, { corner(18), make("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 16) }) })

local roundLabel = label({ Size = UDim2.new(0.5, 0, 0.05, 0), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = COLORS.muted, MaxText = 20, Parent = matchFrame })
local themeLabel = label({ Size = UDim2.new(0.5, 0, 0.05, 0), Position = UDim2.fromScale(0.5, 0), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = COLORS.muted, MaxText = 20, Parent = matchFrame })
local questionLabel = label({ Size = UDim2.new(1, 0, 0.14, 0), Position = UDim2.fromScale(0, 0.06), MaxText = 40, Parent = matchFrame })
local timerBack = make("Frame", { Size = UDim2.new(1, 0, 0.015, 0), Position = UDim2.fromScale(0, 0.21), BackgroundColor3 = COLORS.panel, Parent = matchFrame }, { corner(6) })
local timerBar = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = COLORS.accent, Parent = timerBack }, { corner(6) })

local inputBox = make("TextBox", {
	Size = UDim2.new(0.74, 0, 0.08, 0), Position = UDim2.fromScale(0, 0.24), BackgroundColor3 = COLORS.panel, TextColor3 = COLORS.text,
	PlaceholderColor3 = COLORS.muted, Font = Enum.Font.GothamBold, TextScaled = true, ClearTextOnFocus = false, Text = "", Parent = matchFrame,
}, { corner(10), make("UITextSizeConstraint", { MaxTextSize = 28 }), make("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
local submitButton = button({ Size = UDim2.new(0.24, 0, 0.08, 0), Position = UDim2.fromScale(0.76, 0.24), BackgroundColor3 = COLORS.good, Parent = matchFrame })
local statusLabel = label({ Size = UDim2.new(1, 0, 0.05, 0), Position = UDim2.fromScale(0, 0.33), Font = Enum.Font.Gotham, TextColor3 = COLORS.accent, MaxText = 20, Text = "", Parent = matchFrame })

local revealList = make("ScrollingFrame", {
	Size = UDim2.new(0.64, 0, 0.6, 0), Position = UDim2.fromScale(0, 0.39), BackgroundColor3 = COLORS.panel, ScrollBarThickness = 6,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = matchFrame,
}, { corner(12), make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }), make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })

local scoreList = make("ScrollingFrame", {
	Size = UDim2.new(0.34, 0, 0.6, 0), Position = UDim2.fromScale(0.66, 0.39), BackgroundColor3 = COLORS.panel, ScrollBarThickness = 6,
	AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = matchFrame,
}, { corner(12), make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }), make("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }) })

local banner = label({ Size = UDim2.fromScale(0.8, 0.16), Position = UDim2.fromScale(0.5, 0.45), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 0.1, BackgroundColor3 = COLORS.bg, TextColor3 = COLORS.accent, MaxText = 56, Visible = false, ZIndex = 10, Parent = gui })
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

local function clear(container)
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

---------------------------------------------------------------------------
-- Montagem do menu com os dados do servidor
---------------------------------------------------------------------------
local refreshLobby

local function paintModes()
	for _, b in ipairs(modeGrid:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = (b.Name == selectedMode) and COLORS.selected or COLORS.panel
		end
	end
end

local function paintThemes()
	for _, b in ipairs(themeGrid:GetChildren()) do
		if b:IsA("TextButton") then
			b.BackgroundColor3 = selectedThemes[b.Name] and COLORS.selected or COLORS.panel
		end
	end
end

local function buildLobby()
	S = lobby.strings
	titleLabel.Text = "🧠 " .. t("title") .. " 🧠"
	taglineLabel.Text = t("tagline")
	rulesLabel.Text = t("rules")
	modeTitle.Text = t("chooseMode")
	themeTitle.Text = t("chooseThemes")
	playButton.Text = inQueue and t("cancel") or t("play")
	inputBox.PlaceholderText = t("typeAnswer")
	submitButton.Text = t("submit")

	clear(langRow)
	local flags = { pt = "🇧🇷 Português", en = "🇺🇸 English", es = "🇪🇸 Español" }
	for _, lang in ipairs(lobby.languages) do
		local b = button({ Name = lang, Size = UDim2.new(0.2, 0, 1, 0), Text = flags[lang] or lang, MaxText = 18,
			BackgroundColor3 = lang == lobby.language and COLORS.selected or COLORS.panel, Parent = langRow })
		b.Activated:Connect(function()
			Remotes.SetLanguage:FireServer(lang)
			task.wait(0.2)
			refreshLobby()
		end)
	end

	clear(modeGrid)
	for i, m in ipairs(lobby.modes) do
		local b = button({ Name = m.id, LayoutOrder = i, Text = m.label, MaxText = 18, Parent = modeGrid })
		b.Activated:Connect(function()
			selectedMode = m.id
			paintModes()
		end)
	end
	paintModes()

	clear(themeGrid)
	for i, th in ipairs(lobby.themes) do
		local b = button({ Name = th.id, LayoutOrder = i, Text = th.icon .. " " .. th.name .. " (" .. th.count .. ")", MaxText = 16, Parent = themeGrid })
		b.Activated:Connect(function()
			if th.id == "general" then
				selectedThemes = { general = true }
			else
				selectedThemes.general = nil
				selectedThemes[th.id] = not selectedThemes[th.id] or nil
				if next(selectedThemes) == nil then
					selectedThemes = { general = true }
				end
			end
			paintThemes()
		end)
	end
	paintThemes()
end

refreshLobby = function()
	lobby = Remotes.GetLobbyData:InvokeServer()
	buildLobby()
end

playButton.Activated:Connect(function()
	if inQueue then
		Remotes.LeaveQueue:FireServer()
		inQueue = false
		queueLabel.Text = ""
	else
		local list = {}
		for id in pairs(selectedThemes) do
			table.insert(list, id)
		end
		Remotes.JoinQueue:FireServer(selectedMode, list)
		inQueue = true
	end
	playButton.Text = inQueue and t("cancel") or t("play")
	playButton.BackgroundColor3 = inQueue and COLORS.bad or COLORS.good
end)

---------------------------------------------------------------------------
-- Envio de resposta
---------------------------------------------------------------------------
local canAnswer = false

local function submit()
	if not canAnswer then
		return
	end
	local text = inputBox.Text
	if text:match("^%s*$") then
		return
	end
	canAnswer = false
	Remotes.SubmitAnswer:FireServer(text)
	inputBox.TextEditable = false
	statusLabel.Text = t("submitted")
end

submitButton.Activated:Connect(submit)
inputBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		submit()
	end
end)

---------------------------------------------------------------------------
-- Placar e revelação
---------------------------------------------------------------------------
local function renderScores(roster)
	clear(scoreList)
	local sorted = table.clone(roster)
	table.sort(sorted, function(a, b)
		return a.total > b.total
	end)
	for i, p in ipairs(sorted) do
		local prefix = p.alive == false and "💀 " or ""
		local team = (#roster > 1 and lobby and selectedMode and Config.MODES[selectedMode] and Config.MODES[selectedMode].teamSize > 1) and (" [" .. t("team", p.team) .. "]") or ""
		label({ LayoutOrder = i, Size = UDim2.new(1, 0, 0, 26), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, MaxText = 18,
			Text = ("%s%s%s — %d"):format(prefix, p.name, team, p.total), TextColor3 = p.alive == false and COLORS.muted or COLORS.text, Parent = scoreList })
	end
end

local function revealRow(row, order)
	local frame = make("Frame", { LayoutOrder = order, Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = COLORS.bg, Parent = revealList }, { corner(10) })
	local tierColor = row.tier and TIER_COLORS[row.tier] or COLORS.muted
	make("Frame", { Size = UDim2.new(0, 8, 1, 0), BackgroundColor3 = tierColor, Parent = frame }, { corner(4) })
	local answerText
	if row.answer and not row.invalid then
		answerText = row.answer
	elseif row.invalid then
		answerText = (row.answer and (row.answer .. " — ") or "") .. "❌ " .. t("invalid")
	else
		answerText = "⏳ " .. t("noAnswer")
	end
	label({ Size = UDim2.new(0.62, 0, 1, 0), Position = UDim2.fromOffset(16, 0), TextXAlignment = Enum.TextXAlignment.Left, MaxText = 20,
		Text = row.name .. ": " .. answerText, Parent = frame })
	local detail = row.tier and t("tier_" .. row.tier) or ""
	if row.sharedWith and row.sharedWith > 1 then
		detail = detail .. "  ⚠️ " .. t("repeated", row.sharedWith)
	end
	label({ Size = UDim2.new(0.22, 0, 1, 0), Position = UDim2.fromScale(0.6, 0), TextColor3 = tierColor, Font = Enum.Font.Gotham, MaxText = 16, Text = detail, Parent = frame })
	local pts = row.points or 0
	label({ Size = UDim2.new(0.14, 0, 1, 0), Position = UDim2.fromScale(0.85, 0), MaxText = 24,
		TextColor3 = pts > 0 and COLORS.good or (pts < 0 and COLORS.bad or COLORS.muted), Text = (pts > 0 and "+" or "") .. pts, Parent = frame })
	-- pequeno efeito de entrada
	frame.BackgroundTransparency = 1
	TweenService:Create(frame, TweenInfo.new(0.3), { BackgroundTransparency = 0 }):Play()
end

---------------------------------------------------------------------------
-- Eventos da partida
---------------------------------------------------------------------------
local timerTween

Remotes.MatchEvent.OnClientEvent:Connect(function(eventName, data)
	if eventName == "queue" then
		queueLabel.Text = t("searching", data.count, data.needed)
	elseif eventName == "queueLeft" then
		queueLabel.Text = ""
	elseif eventName == "start" then
		inQueue = false
		queueLabel.Text = ""
		lobbyFrame.Visible = false
		matchFrame.Visible = true
		clear(revealList)
		renderScores(data.roster)
		questionLabel.Text = "..."
		statusLabel.Text = ""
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
				revealRow(row, -i) -- a mais rara aparece por último e fica no topo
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
		showBanner((data.youWon and "🎉 " or "") .. text .. "\n" .. t("coins", data.coins), 6)
		task.wait(6)
		matchFrame.Visible = false
		lobbyFrame.Visible = true
		playButton.Text = t("play")
		playButton.BackgroundColor3 = COLORS.good
	elseif eventName == "aborted" then
		matchFrame.Visible = false
		lobbyFrame.Visible = true
		inQueue = false
		playButton.Text = t("play")
		playButton.BackgroundColor3 = COLORS.good
	end
end)

refreshLobby()
