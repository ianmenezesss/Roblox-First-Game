-- Constrói o mapa por código: praça de chegada, caminhos, cerca, mesas de cada modo,
-- palco, arena de batalha, loja, baú grátis, pedestal da pergunta diária e quadro de ranking.
-- Depois, quem quiser pode trocar as peças por modelos feitos no Studio: basta manter
-- a pasta Workspace.Tables com os mesmos atributos e assentos.

local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local World = {}

local GROUND_TOP = 1

local PALETTE = {
	grass = Color3.fromRGB(96, 196, 92),
	grass2 = Color3.fromRGB(84, 180, 82),
	path = Color3.fromRGB(235, 228, 210),
	plaza = Color3.fromRGB(250, 245, 235),
	wood = Color3.fromRGB(150, 98, 60),
	woodDark = Color3.fromRGB(110, 70, 42),
	chair = Color3.fromRGB(225, 80, 70),
	stage = Color3.fromRGB(140, 80, 220),
	arena = Color3.fromRGB(200, 50, 60),
	practice = Color3.fromRGB(80, 170, 240),
	team1 = Color3.fromRGB(70, 130, 255),
	team2 = Color3.fromRGB(255, 90, 90),
	gold = Color3.fromRGB(255, 200, 40),
}

local function part(props)
	local p = Instance.new(props.ClassName or "Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for k, v in pairs(props) do
		if k ~= "ClassName" and k ~= "Parent" then
			p[k] = v
		end
	end
	p.Parent = props.Parent
	return p
end

local function cylinder(parent, name, position, diameter, height, color, material)
	-- cilindro em pé: o eixo do cilindro no Roblox é X, então gira 90° em Z
	return part({
		Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, diameter, diameter),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color, Material = material or Enum.Material.SmoothPlastic, Parent = parent,
	})
end

local function addPrompt(parentPart, action, text)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = text
	prompt.ObjectText = ""
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Action", action)
	prompt.Parent = parentPart
	return prompt
end

local function signBoard(parent, position, size, text, color)
	local board = part({ Name = "Sign", Size = size, CFrame = CFrame.new(position), Color = color or PALETTE.woodDark, Parent = parent })
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.Text = text
		label.Parent = gui
	end
	return board
end

---------------------------------------------------------------------------
-- Cadeiras e mesas
---------------------------------------------------------------------------
local function chair(model, index, cframe, team)
	-- cframe: posição do assento, olhando para a mesa
	local seat = part({
		ClassName = "Seat", Name = "Seat" .. index, Size = Vector3.new(2, 1, 2), CFrame = cframe,
		Color = PALETTE.chair, Material = Enum.Material.SmoothPlastic, Parent = model,
	})
	seat:SetAttribute("Team", team)
	seat:SetAttribute("DefaultColor", PALETTE.chair)
	part({ Name = "Back" .. index, Size = Vector3.new(2, 2.4, 0.4), CFrame = cframe * CFrame.new(0, 1.6, 0.9), Color = PALETTE.woodDark, Parent = model })
	part({ Name = "Leg" .. index, Size = Vector3.new(0.6, cframe.Position.Y - GROUND_TOP, 0.6),
		CFrame = CFrame.new(cframe.Position.X, (cframe.Position.Y + GROUND_TOP) / 2 - 0.25, cframe.Position.Z), Color = PALETTE.woodDark, Parent = model })
	return seat
end

local function seatFacing(position, target)
	local flatTarget = Vector3.new(target.X, position.Y, target.Z)
	return CFrame.lookAt(position, flatTarget)
end

local tableCount = 0

-- Mesa redonda com N cadeiras em volta (cada jogador é um time).
local function roundTable(parent, modeId, center, seats, topColor, baseY)
	tableCount += 1
	baseY = baseY or GROUND_TOP
	local model = Instance.new("Model")
	model.Name = "Table" .. tableCount
	local radius = 2.5 + seats * 0.55
	local topY = baseY + 3
	cylinder(model, "Top", Vector3.new(center.X, topY, center.Z), radius * 2, 0.6, topColor or PALETTE.wood, Enum.Material.Wood)
	cylinder(model, "Foot", Vector3.new(center.X, (baseY + topY) / 2, center.Z), 1.2, topY - baseY, PALETTE.woodDark)
	for i = 1, seats do
		local angle = (i - 1) / seats * math.pi * 2
		local pos = Vector3.new(center.X + math.cos(angle) * (radius + 2), baseY + 1.6, center.Z + math.sin(angle) * (radius + 2))
		chair(model, i, seatFacing(pos, center), i)
	end
	return model, topY
end

-- Mesa comprida com dois lados (times): lado 1 = time 1, lado 2 = time 2.
local function longTable(parent, modeId, center, perSide, topColor)
	tableCount += 1
	local model = Instance.new("Model")
	model.Name = "Table" .. tableCount
	local length = math.max(5, perSide * 3)
	local topY = GROUND_TOP + 3
	part({ Name = "Top", Size = Vector3.new(length, 0.6, 5), CFrame = CFrame.new(center.X, topY, center.Z), Color = topColor or PALETTE.wood, Material = Enum.Material.Wood, Parent = model })
	part({ Name = "Foot", Size = Vector3.new(length - 1, topY - GROUND_TOP, 1), CFrame = CFrame.new(center.X, (GROUND_TOP + topY) / 2, center.Z), Color = PALETTE.woodDark, Parent = model })
	local index = 0
	for side = 1, 2 do
		local z = center.Z + (side == 1 and -4.2 or 4.2)
		for k = 1, perSide do
			index += 1
			local x = center.X - length / 2 + (k - 0.5) * (length / perSide)
			local pos = Vector3.new(x, GROUND_TOP + 1.6, z)
			local seat = chair(model, index, seatFacing(pos, Vector3.new(x, 0, center.Z)), side)
			seat.Color = side == 1 and PALETTE.team1 or PALETTE.team2
			seat:SetAttribute("DefaultColor", seat.Color)
		end
	end
	return model, topY
end

local function registerTable(folder, model, modeId, topY, center)
	local mode = Config.MODES[modeId]
	local needed = mode.bots and 1 or mode.teams * mode.teamSize
	model:SetAttribute("Mode", modeId)
	model:SetAttribute("Needed", needed)
	model:SetAttribute("Count", 0)
	model:SetAttribute("State", "waiting")
	model:SetAttribute("Round", 0)
	model:SetAttribute("TotalRounds", mode.rounds)
	model:SetAttribute("Countdown", 0)
	local anchor = part({ Name = "SignAnchor", Size = Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false, CanQuery = false,
		CFrame = CFrame.new(center.X, topY + 6, center.Z), Parent = model })
	anchor.CanTouch = false
	model.PrimaryPart = anchor
	model.Parent = folder
	return model
end

---------------------------------------------------------------------------
-- Cenário
---------------------------------------------------------------------------
local function palm(parent, position)
	local height = 10 + math.random() * 5
	for i = 0, 4 do
		part({ Name = "Trunk", Size = Vector3.new(1.4, height / 5, 1.4),
			CFrame = CFrame.new(position.X + i * 0.25, GROUND_TOP + height / 10 + i * height / 5, position.Z), Color = PALETTE.wood, Parent = parent })
	end
	local top = Vector3.new(position.X + 1.25, GROUND_TOP + height + 0.5, position.Z)
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		part({ Name = "Leaf", Size = Vector3.new(7, 0.4, 2), Color = Color3.fromRGB(60, 170, 70),
			CFrame = CFrame.new(top) * CFrame.Angles(0, a, math.rad(-20)) * CFrame.new(3, 0, 0), Parent = parent })
	end
end

local function bush(parent, position)
	part({ Name = "Bush", Shape = Enum.PartType.Ball, Size = Vector3.new(5, 5, 5), CFrame = CFrame.new(position.X, GROUND_TOP + 1.5, position.Z),
		Color = Color3.fromRGB(70, 175, 80), Material = Enum.Material.Grass, Parent = parent })
end

function World.build()
	local old = Workspace:FindFirstChild("NinguemDisseMap")
	if old then
		old:Destroy()
	end
	local map = Instance.new("Folder")
	map.Name = "NinguemDisseMap"
	map.Parent = Workspace

	local SIZE = 240
	-- chão xadrez de grama
	local tiles = 8
	local tile = SIZE / tiles
	for i = 0, tiles - 1 do
		for j = 0, tiles - 1 do
			part({ Name = "Grass", Size = Vector3.new(tile, 1, tile),
				CFrame = CFrame.new(-SIZE / 2 + (i + 0.5) * tile, GROUND_TOP - 0.5, -SIZE / 2 + (j + 0.5) * tile),
				Color = ((i + j) % 2 == 0) and PALETTE.grass or PALETTE.grass2, Material = Enum.Material.SmoothPlastic, Parent = map })
		end
	end

	-- cerca
	for side = 0, 3 do
		for k = -SIZE / 2 + 4, SIZE / 2 - 4, 8 do
			local x, z
			if side == 0 then x, z = k, -SIZE / 2 + 1 elseif side == 1 then x, z = k, SIZE / 2 - 1
			elseif side == 2 then x, z = -SIZE / 2 + 1, k else x, z = SIZE / 2 - 1, k end
			part({ Name = "Post", Size = Vector3.new(1, 4, 1), CFrame = CFrame.new(x, GROUND_TOP + 2, z), Color = PALETTE.wood, Parent = map })
		end
		local along = side < 2
		local fixed = (side == 0 or side == 2) and -SIZE / 2 + 1 or SIZE / 2 - 1
		for _, h in ipairs({ 1.5, 3 }) do
			part({ Name = "Rail", Size = along and Vector3.new(SIZE, 0.5, 0.4) or Vector3.new(0.4, 0.5, SIZE),
				CFrame = along and CFrame.new(0, GROUND_TOP + h, fixed) or CFrame.new(fixed, GROUND_TOP + h, 0), Color = PALETTE.wood, Parent = map })
		end
	end

	-- praça de chegada
	cylinder(map, "Plaza", Vector3.new(0, GROUND_TOP + 0.1, 80), 50, 0.4, PALETTE.plaza, Enum.Material.Concrete)
	cylinder(map, "PlazaCenter", Vector3.new(0, GROUND_TOP + 0.25, 80), 16, 0.4, Color3.fromRGB(255, 220, 120), Enum.Material.SmoothPlastic)
	local spawn = Workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(8, 1, 8)
	spawn.CFrame = CFrame.new(0, GROUND_TOP + 0.5, 80)
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Parent = Workspace
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end

	-- caminhos
	part({ Name = "Path", Size = Vector3.new(14, 0.3, 160), CFrame = CFrame.new(0, GROUND_TOP + 0.05, 0), Color = PALETTE.path, Material = Enum.Material.Concrete, Parent = map })
	part({ Name = "Path", Size = Vector3.new(200, 0.3, 10), CFrame = CFrame.new(0, GROUND_TOP + 0.05, 45), Color = PALETTE.path, Material = Enum.Material.Concrete, Parent = map })

	-- arco de entrada
	for _, x in ipairs({ -10, 10 }) do
		part({ Name = "ArchPillar", Size = Vector3.new(3, 16, 3), CFrame = CFrame.new(x, GROUND_TOP + 8, 30), Color = PALETTE.stage, Parent = map })
		part({ Name = "ArchBall", Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4), CFrame = CFrame.new(x, GROUND_TOP + 18, 30), Color = PALETTE.gold, Material = Enum.Material.Neon, Parent = map })
	end
	signBoard(map, Vector3.new(0, GROUND_TOP + 14, 30), Vector3.new(20, 4, 1), "🧠 NINGUÉM DISSE! 🧠", Color3.fromRGB(255, 120, 60))

	-- árvores e arbustos
	for _, pos in ipairs({ { -105, 100 }, { 105, 100 }, { -105, -100 }, { 105, -100 }, { -105, 10 }, { 105, 10 }, { -40, 105 }, { 40, 105 } }) do
		palm(map, Vector3.new(pos[1], 0, pos[2]))
	end
	for _, pos in ipairs({ { -30, 70 }, { 30, 70 }, { -95, 60 }, { 95, 60 }, { 0, -105 }, { -50, 100 }, { 50, 100 } }) do
		bush(map, Vector3.new(pos[1], 0, pos[2]))
	end

	-- Mesas
	local tables = Instance.new("Folder")
	tables.Name = "Tables"
	tables.Parent = Workspace

	local function add(modeId, model, topY, center)
		return registerTable(tables, model, modeId, topY, center)
	end
	local function round(modeId, x, z, seats, color, baseY)
		local center = Vector3.new(x, 0, z)
		local model, topY = roundTable(tables, modeId, center, seats, color, baseY)
		add(modeId, model, topY, center)
	end
	local function long(modeId, x, z, perSide)
		local center = Vector3.new(x, 0, z)
		local model, topY = longTable(tables, modeId, center, perSide)
		add(modeId, model, topY, center)
	end

	-- Duelos (lado esquerdo)
	for _, pos in ipairs({ { -90, 15 }, { -70, 15 }, { -50, 15 }, { -90, -5 }, { -70, -5 }, { -50, -5 } }) do
		long("duel", pos[1], pos[2], 1)
	end
	-- Duplas e times
	long("duo", -85, -28, 2)
	long("duo", -60, -28, 2)
	long("trio", -85, -50, 3)
	long("squad", -55, -50, 4)
	-- Mesas de 3 a 7 (lado direito)
	round("table3", 35, 15, 3)
	round("table4", 60, 15, 4)
	round("table5", 88, 15, 5)
	round("table6", 35, -15, 6)
	round("table7", 65, -15, 7)
	round("table4", 92, -15, 4)
	-- Treino contra bots (perto da entrada)
	for _, x in ipairs({ -30, -20 }) do
		round("practice", x, 62, 1, PALETTE.practice)
	end
	for _, x in ipairs({ 20, 30 }) do
		round("practice", x, 62, 1, PALETTE.practice)
	end
	signBoard(map, Vector3.new(-25, GROUND_TOP + 6, 55), Vector3.new(14, 2.5, 0.6), "🤖 TREINO / PRACTICE", PALETTE.practice)
	signBoard(map, Vector3.new(25, GROUND_TOP + 6, 55), Vector3.new(14, 2.5, 0.6), "🤖 TREINO / PRACTICE", PALETTE.practice)

	-- Palco principal: mesa de 8
	local stageY = GROUND_TOP + 2
	cylinder(map, "Stage", Vector3.new(0, GROUND_TOP + 1, -75), 36, 2, PALETTE.stage, Enum.Material.SmoothPlastic)
	cylinder(map, "StageRing", Vector3.new(0, GROUND_TOP + 2.05, -75), 30, 0.1, Color3.fromRGB(180, 120, 255), Enum.Material.Neon)
	round("table8", 0, -75, 8, PALETTE.gold, stageY)
	part({ Name = "StageStep", Size = Vector3.new(10, 1, 4), CFrame = CFrame.new(0, GROUND_TOP + 0.5, -55), Color = PALETTE.stage, Parent = map })
	signBoard(map, Vector3.new(0, GROUND_TOP + 16, -95), Vector3.new(24, 5, 1), "⭐ PALCO PRINCIPAL ⭐", PALETTE.stage)

	-- Arena de batalha
	cylinder(map, "Arena", Vector3.new(70, GROUND_TOP + 0.6, -70), 34, 1.2, PALETTE.arena, Enum.Material.SmoothPlastic)
	for k = 0, 11 do
		local a = k / 12 * math.pi * 2
		part({ Name = "ArenaTorch", Size = Vector3.new(1, 6, 1), CFrame = CFrame.new(70 + math.cos(a) * 16, GROUND_TOP + 3, -70 + math.sin(a) * 16), Color = PALETTE.woodDark, Parent = map })
		part({ Name = "Flame", Shape = Enum.PartType.Ball, Size = Vector3.new(1.6, 1.6, 1.6), CFrame = CFrame.new(70 + math.cos(a) * 16, GROUND_TOP + 6.6, -70 + math.sin(a) * 16),
			Color = Color3.fromRGB(255, 140, 30), Material = Enum.Material.Neon, Parent = map })
	end
	round("battle", 70, -70, 8, Color3.fromRGB(60, 30, 30), GROUND_TOP + 1.2)
	signBoard(map, Vector3.new(70, GROUND_TOP + 14, -90), Vector3.new(22, 5, 1), "⚔️ BATALHA ⚔️", PALETTE.arena)

	-- Loja
	local shop = Instance.new("Model")
	shop.Name = "Shop"
	part({ Name = "Counter", Size = Vector3.new(12, 4, 4), CFrame = CFrame.new(-60, GROUND_TOP + 2, 75), Color = PALETTE.wood, Material = Enum.Material.Wood, Parent = shop })
	for _, x in ipairs({ -65.5, -54.5 }) do
		part({ Name = "Pole", Size = Vector3.new(1, 9, 1), CFrame = CFrame.new(x, GROUND_TOP + 4.5, 75), Color = PALETTE.woodDark, Parent = shop })
	end
	for k = 0, 5 do
		part({ Name = "Awning", Size = Vector3.new(2, 0.5, 7), CFrame = CFrame.new(-65 + k * 2, GROUND_TOP + 9.2, 74) * CFrame.Angles(math.rad(-15), 0, 0),
			Color = (k % 2 == 0) and Color3.fromRGB(240, 70, 70) or Color3.new(1, 1, 1), Parent = shop })
	end
	local shopSign = signBoard(shop, Vector3.new(-60, GROUND_TOP + 11.5, 75), Vector3.new(12, 3, 0.6), "🛒 LOJA / SHOP")
	addPrompt(shop.Counter, "shop", "🛒")
	shop.Parent = map
	shopSign.Name = "ShopSign"

	-- Baú grátis
	local chest = part({ Name = "FreeChest", Size = Vector3.new(4, 3, 3), CFrame = CFrame.new(-35, GROUND_TOP + 1.5, 85), Color = PALETTE.gold, Material = Enum.Material.Foil, Parent = map })
	part({ Name = "ChestLid", Size = Vector3.new(4.2, 1, 3.2), CFrame = CFrame.new(-35, GROUND_TOP + 3.5, 85), Color = Color3.fromRGB(200, 120, 30), Parent = map })
	cylinder(map, "ChestGlow", Vector3.new(-35, GROUND_TOP + 0.15, 85), 9, 0.1, Color3.fromRGB(255, 240, 150), Enum.Material.Neon)
	addPrompt(chest, "chest", "🎁")

	-- Pergunta diária
	local pedestal = cylinder(map, "DailyPedestal", Vector3.new(35, GROUND_TOP + 2, 85), 4, 4, Color3.fromRGB(150, 90, 255), Enum.Material.SmoothPlastic)
	local orb = part({ Name = "DailyOrb", Shape = Enum.PartType.Ball, Size = Vector3.new(3, 3, 3), CFrame = CFrame.new(35, GROUND_TOP + 5.6, 85),
		Color = Color3.fromRGB(190, 140, 255), Material = Enum.Material.Neon, Parent = map })
	addPrompt(pedestal, "daily", "❓")
	orb.CanCollide = false

	-- Quadro de ranking
	local board = part({ Name = "Leaderboard", Size = Vector3.new(16, 20, 1), CFrame = CFrame.new(80, GROUND_TOP + 11, 75) * CFrame.Angles(0, math.rad(-30), 0),
		Color = Color3.fromRGB(30, 34, 60), Parent = map })
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BoardGui"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.Parent = board
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.Text = "🏆 TOP"
	text.Parent = gui

	return {
		tables = tables,
		leaderboardLabel = text,
	}
end

return World
