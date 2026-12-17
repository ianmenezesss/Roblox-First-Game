-- Constrói o mapa por código: ilhas flutuantes à noite, com neon, ligadas por pontes.
--   Ilha Central (chegada): Máquina de Cadeiras, Loja da Hora, Loja de estilo, baú e pergunta diária
--   Ilha das Mesas (leste): mesas casuais em anéis, com o Palco no centro
--   Arena Ranqueada (oeste): coliseu com as mesas ranqueadas e o placar global
--   Torre do Cérebro (sul): parkour em espiral com checkpoints
-- Para trocar por modelos feitos no Studio, mantenha a pasta Workspace.Tables com os atributos.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local World = {}

local Y = 60 -- altura do chão das ilhas

World.AREAS = {
	hub = Vector3.new(0, Y + 3, 8),
	tables = Vector3.new(100, Y + 3, 0),
	ranked = Vector3.new(-115, Y + 3, 0),
	parkour = Vector3.new(0, Y + 3, 136),
}

local P = {
	rock = Color3.fromRGB(58, 44, 82),
	rockDark = Color3.fromRGB(38, 28, 56),
	floor = Color3.fromRGB(46, 50, 78),
	floorLight = Color3.fromRGB(70, 76, 112),
	pink = Color3.fromRGB(255, 70, 190),
	cyan = Color3.fromRGB(0, 230, 255),
	purple = Color3.fromRGB(160, 80, 255),
	gold = Color3.fromRGB(255, 200, 40),
	green = Color3.fromRGB(60, 255, 140),
	red = Color3.fromRGB(255, 60, 70),
	orange = Color3.fromRGB(255, 140, 30),
	white = Color3.fromRGB(245, 245, 255),
	wood = Color3.fromRGB(120, 80, 60),
	team1 = Color3.fromRGB(60, 140, 255),
	team2 = Color3.fromRGB(255, 80, 100),
}

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function part(props)
	local p = Instance.new(props.ClassName or "Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in pairs(props) do
		if k ~= "ClassName" and k ~= "Parent" then
			p[k] = v
		end
	end
	p.Parent = props.Parent
	return p
end

local function disc(parent, name, position, diameter, height, color, material)
	return part({ Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, diameter, diameter),
		CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)), Color = color, Material = material or Enum.Material.SmoothPlastic, Parent = parent })
end

local function ball(parent, name, position, size, color, material)
	return part({ Name = name, Shape = Enum.PartType.Ball, Size = Vector3.new(size, size, size), CFrame = CFrame.new(position),
		Color = color, Material = material or Enum.Material.Neon, Parent = parent })
end

local function light(parentPart, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range or 16
	l.Brightness = brightness or 2
	l.Parent = parentPart
	return l
end

local function sparkles(parentPart, color, rate)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(color)
	e.LightEmission = 1
	e.Rate = rate or 6
	e.Lifetime = NumberRange.new(1, 2)
	e.Speed = NumberRange.new(1, 3)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) })
	e.Parent = parentPart
	return e
end

local function addPrompt(parentPart, action, text, distance)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = text
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = distance or 12
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Action", action)
	prompt.Parent = parentPart
	return prompt
end

-- Placa com texto fixo nos dois lados
local function sign(parent, cframe, size, text, color, textColor)
	local board = part({ Name = "Sign", Size = size, CFrame = cframe, Color = color or P.rockDark, Parent = parent })
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.LightInfluence = 0
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 40
		gui.Parent = board
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = textColor or Color3.new(1, 1, 1)
		label.TextStrokeTransparency = 0
		label.Text = text
		label.Parent = gui
	end
	return board
end

-- Ilha flutuante: tampo com borda neon e "raiz" de pedra embaixo
local function island(parent, name, center, radius, trimColor)
	local model = Instance.new("Model")
	model.Name = name
	disc(model, "Floor", Vector3.new(center.X, Y - 2, center.Z), radius * 2, 4, P.floor, Enum.Material.Slate)
	disc(model, "Trim", Vector3.new(center.X, Y - 1.2, center.Z), radius * 2 + 1.5, 1.2, trimColor, Enum.Material.Neon)
	local r, y = radius, Y - 4
	for i = 1, 6 do
		r *= 0.78
		local h = 5 + i
		disc(model, "Rock", Vector3.new(center.X, y - h / 2, center.Z), r * 2, h, (i % 2 == 0) and P.rock or P.rockDark, Enum.Material.Rock)
		y -= h
	end
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2 + radius
		local dist = radius + 10 + (i % 3) * 4
		part({ Name = "FloatingRock", Size = Vector3.new(4 + i % 3, 3, 4), Material = Enum.Material.Rock, Color = P.rock,
			CFrame = CFrame.new(center.X + math.cos(a) * dist, Y - 8 - (i % 4) * 5, center.Z + math.sin(a) * dist) * CFrame.Angles(a, a * 2, 0), Parent = model })
	end
	model.Parent = parent
	return model
end

local function bridge(parent, from, to, width, color)
	local mid = (from + to) / 2
	local length = (to - from).Magnitude
	local cf = CFrame.lookAt(Vector3.new(mid.X, Y - 0.5, mid.Z), Vector3.new(to.X, Y - 0.5, to.Z))
	part({ Name = "Bridge", Size = Vector3.new(width, 1, length), CFrame = cf, Color = P.floorLight, Material = Enum.Material.Slate, Parent = parent })
	for _, side in ipairs({ -1, 1 }) do
		part({ Name = "BridgeRail", Size = Vector3.new(0.6, 0.6, length), CFrame = cf * CFrame.new(side * (width / 2 - 0.3), 3, 0), Color = color, Material = Enum.Material.Neon, Parent = parent })
		local count = 0
		for k = -length / 2 + 4, length / 2 - 4, 8 do
			count += 1
			local post = part({ Name = "BridgePost", Size = Vector3.new(0.6, 3, 0.6), CFrame = cf * CFrame.new(side * (width / 2 - 0.3), 1.5, k), Color = P.rockDark, Parent = parent })
			if count % 2 == 0 then
				light(post, color, 10, 1)
			end
		end
	end
end

local function lamp(parent, position, color)
	part({ Name = "LampPost", Size = Vector3.new(0.8, 10, 0.8), CFrame = CFrame.new(position.X, Y + 5, position.Z), Color = P.rockDark, Parent = parent })
	local bulb = ball(parent, "LampBulb", Vector3.new(position.X, Y + 10.5, position.Z), 2, color)
	light(bulb, color, 24, 1.5)
end

local function neonTree(parent, position, color)
	part({ Name = "Trunk", Size = Vector3.new(1.4, 9, 1.4), CFrame = CFrame.new(position.X, Y + 4.5, position.Z), Color = P.wood, Parent = parent })
	for i, s in ipairs({ 8, 6, 4 }) do
		local leaf = part({ Name = "Crown", Shape = Enum.PartType.Ball, Size = Vector3.new(s, s, s), CFrame = CFrame.new(position.X, Y + 8 + i * 2.2, position.Z),
			Color = color, Material = (i == 3) and Enum.Material.Neon or Enum.Material.SmoothPlastic, Parent = parent })
		if i == 3 then
			light(leaf, color, 14, 1)
		end
	end
end

---------------------------------------------------------------------------
-- Cadeiras e mesas
---------------------------------------------------------------------------
local tableCount = 0

local function chair(model, index, cframe, team, color)
	local seat = part({ ClassName = "Seat", Name = "Seat" .. index, Size = Vector3.new(2.2, 1, 2.2), CFrame = cframe, Color = color, Parent = model })
	seat:SetAttribute("Team", team)
	seat:SetAttribute("DefaultColor", color)
	part({ Name = "Back" .. index, Size = Vector3.new(2.2, 2.6, 0.4), CFrame = cframe * CFrame.new(0, 1.7, 1), Color = P.rockDark, Parent = model })
	part({ Name = "Leg" .. index, Size = Vector3.new(0.6, 1.6, 0.6), CFrame = cframe * CFrame.new(0, -1.2, 0), Color = P.rockDark, Parent = model })
	return seat
end

local function facing(position, target)
	return CFrame.lookAt(position, Vector3.new(target.X, position.Y, target.Z))
end

local function newTableModel()
	tableCount += 1
	local model = Instance.new("Model")
	model.Name = "Table" .. tableCount
	return model
end

local function finishTable(folder, model, modeId, signY, center, extra)
	local mode = Config.MODES[modeId]
	model:SetAttribute("Mode", modeId)
	model:SetAttribute("Needed", mode.bots and 1 or mode.teams * mode.teamSize)
	model:SetAttribute("Count", 0)
	model:SetAttribute("State", "waiting")
	model:SetAttribute("Round", 0)
	model:SetAttribute("TotalRounds", mode.rounds)
	model:SetAttribute("Countdown", 0)
	for k, v in pairs(extra or {}) do
		model:SetAttribute(k, v)
	end
	local anchor = part({ Name = "SignAnchor", Size = Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false,
		CFrame = CFrame.new(center.X, signY, center.Z), Parent = model })
	model.PrimaryPart = anchor
	model.Parent = folder
	return model
end

-- Mesa redonda (cada cadeira é um time)
local function roundTable(folder, modeId, center, baseY, seats, topColor, extra)
	local model = newTableModel()
	local radius = 2.4 + seats * 0.55
	local topY = baseY + 3
	disc(model, "Top", Vector3.new(center.X, topY, center.Z), radius * 2, 0.6, topColor)
	disc(model, "TopGlow", Vector3.new(center.X, topY - 0.35, center.Z), radius * 2 + 0.6, 0.15, topColor, Enum.Material.Neon)
	disc(model, "Foot", Vector3.new(center.X, (baseY + topY) / 2, center.Z), 1.4, topY - baseY, P.rockDark)
	for i = 1, seats do
		local a = (i - 1) / seats * math.pi * 2
		local pos = Vector3.new(center.X + math.cos(a) * (radius + 2.2), baseY + 1.8, center.Z + math.sin(a) * (radius + 2.2))
		chair(model, i, facing(pos, center), i, P.white)
	end
	return finishTable(folder, model, modeId, topY + 7, center, extra)
end

-- Mesa comprida: lado 1 = time 1 (azul), lado 2 = time 2 (vermelho)
local function teamTable(folder, modeId, center, baseY, perSide, topColor, extra)
	local model = newTableModel()
	local length = math.max(5, perSide * 3.2)
	local topY = baseY + 3
	part({ Name = "Top", Size = Vector3.new(length, 0.6, 5), CFrame = CFrame.new(center.X, topY, center.Z), Color = topColor, Parent = model })
	part({ Name = "TopGlow", Size = Vector3.new(length + 0.6, 0.15, 5.6), CFrame = CFrame.new(center.X, topY - 0.35, center.Z), Color = topColor, Material = Enum.Material.Neon, Parent = model })
	part({ Name = "Foot", Size = Vector3.new(length - 1, topY - baseY, 1), CFrame = CFrame.new(center.X, (baseY + topY) / 2, center.Z), Color = P.rockDark, Parent = model })
	local index = 0
	for side = 1, 2 do
		local z = center.Z + (side == 1 and -4.4 or 4.4)
		for k = 1, perSide do
			index += 1
			local x = center.X - length / 2 + (k - 0.5) * (length / perSide)
			local pos = Vector3.new(x, baseY + 1.8, z)
			chair(model, index, facing(pos, Vector3.new(x, 0, center.Z)), side, side == 1 and P.team1 or P.team2)
		end
	end
	return finishTable(folder, model, modeId, topY + 7, center, extra)
end

-- Plataforma redonda com anel neon em volta de cada mesa
local function pod(parent, center, radius, color)
	disc(parent, "Pod", Vector3.new(center.X, Y + 0.25, center.Z), radius * 2, 0.5, P.floorLight)
	local ring = disc(parent, "PodRing", Vector3.new(center.X, Y + 0.55, center.Z), radius * 2 + 0.8, 0.12, color, Enum.Material.Neon)
	light(ring, color, radius * 2, 1)
end

---------------------------------------------------------------------------
-- Áreas
---------------------------------------------------------------------------
local function buildLighting()
	Lighting.ClockTime = 20.6
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(70, 55, 110)
	Lighting.OutdoorAmbient = Color3.fromRGB(95, 80, 150)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.EnvironmentSpecularScale = 0.6
	local function ensure(className)
		local obj = Lighting:FindFirstChildOfClass(className) or Instance.new(className)
		obj.Parent = Lighting
		return obj
	end
	local atmosphere = ensure("Atmosphere")
	atmosphere.Density = 0.32
	atmosphere.Offset = 0.2
	atmosphere.Color = Color3.fromRGB(150, 110, 220)
	atmosphere.Decay = Color3.fromRGB(90, 60, 150)
	atmosphere.Glare = 0.4
	atmosphere.Haze = 1.5
	local bloom = ensure("BloomEffect")
	bloom.Intensity = 0.9
	bloom.Size = 28
	bloom.Threshold = 0.9
	local cc = ensure("ColorCorrectionEffect")
	cc.Saturation = 0.18
	cc.Contrast = 0.08
end

local function buildOcean(map)
	local base = Workspace:FindFirstChild("Baseplate")
	if base and base:IsA("BasePart") then
		base.Transparency = 1
		base.CanCollide = false
	end
	local ocean = part({ Name = "Ocean", Size = Vector3.new(2048, 2, 2048), CFrame = CFrame.new(0, -4, 0), Color = Color3.fromRGB(25, 20, 70),
		Material = Enum.Material.Glass, Transparency = 0.1, Parent = map })
	ocean:SetAttribute("Kill", true)
	for i = 1, 40 do
		local a = i * 2.39996
		local d = 260 + (i * 37) % 400
		ball(map, "FarLight", Vector3.new(math.cos(a) * d, 0, math.sin(a) * d), 3 + (i % 3), (i % 2 == 0) and P.pink or P.cyan)
	end
end

local function buildHub(map)
	local hub = island(map, "HubIsland", Vector3.new(0, 0, 0), 48, P.pink)
	disc(hub, "HubInner", Vector3.new(0, Y + 0.1, 0), 34, 0.2, P.floorLight, Enum.Material.Slate)
	disc(hub, "HubInnerRing", Vector3.new(0, Y + 0.25, 0), 36, 0.1, P.cyan, Enum.Material.Neon)

	local spawn = Workspace:FindFirstChildOfClass("SpawnLocation") or Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(10, 1, 10)
	spawn.CFrame = CFrame.new(World.AREAS.hub - Vector3.new(0, 2.5, 0))
	spawn.Transparency = 1
	spawn.CanCollide = false
	spawn.Neutral = true
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
	spawn.Parent = Workspace

	-- escultura do cérebro com anel girando
	disc(hub, "BrainBase", Vector3.new(0, Y + 1.5, -6), 8, 3, P.rockDark)
	local core = ball(hub, "BrainCore", Vector3.new(0, Y + 8, -6), 7, P.pink)
	light(core, P.pink, 40, 2)
	sparkles(core, P.pink, 10)
	local ring = part({ Name = "BrainRing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.4, 12, 12), CFrame = CFrame.new(0, Y + 8, -6),
		Color = P.cyan, Material = Enum.Material.Neon, Transparency = 0.3, CanCollide = false, Parent = hub })
	TweenService:Create(ring, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { CFrame = ring.CFrame * CFrame.Angles(0, math.rad(180), math.rad(180)) }):Play()

	-- arco de boas-vindas
	for _, x in ipairs({ -9, 9 }) do
		part({ Name = "ArchPillar", Size = Vector3.new(2, 14, 2), CFrame = CFrame.new(x, Y + 7, 26), Color = P.rockDark, Parent = hub })
		part({ Name = "ArchNeon", Size = Vector3.new(2.3, 14, 0.4), CFrame = CFrame.new(x, Y + 7, 27.1), Color = P.cyan, Material = Enum.Material.Neon, Parent = hub })
	end
	sign(hub, CFrame.new(0, Y + 15, 26), Vector3.new(22, 4.5, 1), "🧠 NINGUÉM DISSE! 🧠", P.purple)

	-- Máquina de Cadeiras (gacha)
	local gx, gz = 0, -32
	part({ Name = "GachaBase", Size = Vector3.new(9, 5, 9), CFrame = CFrame.new(gx, Y + 2.5, gz), Color = P.red, Parent = hub })
	part({ Name = "GachaTrim", Size = Vector3.new(9.4, 0.5, 9.4), CFrame = CFrame.new(gx, Y + 5.1, gz), Color = P.gold, Material = Enum.Material.Neon, Parent = hub })
	local dome = ball(hub, "GachaDome", Vector3.new(gx, Y + 9.5, gz), 9, Color3.fromRGB(200, 230, 255), Enum.Material.Glass)
	dome.Transparency = 0.55
	for i = 1, 10 do
		local a = i * 1.9
		ball(hub, "Capsule", Vector3.new(gx + math.cos(a) * 2.2, Y + 7 + (i % 4) * 0.9, gz + math.sin(a) * 2.2), 1.6,
			({ P.pink, P.cyan, P.gold, P.green, P.purple })[i % 5 + 1], Enum.Material.SmoothPlastic)
	end
	ball(hub, "GachaTop", Vector3.new(gx, Y + 14.3, gz), 2, P.gold)
	local slot = part({ Name = "GachaSlot", Size = Vector3.new(3, 2, 0.6), CFrame = CFrame.new(gx, Y + 2.5, gz + 4.6), Color = P.gold, Material = Enum.Material.Neon, Parent = hub })
	addPrompt(slot, "gacha", "🎰", 14)
	light(dome, P.gold, 22, 1.5)
	sparkles(dome, P.gold, 4)
	sign(hub, CFrame.new(gx, Y + 18, gz), Vector3.new(16, 3, 0.6), "🎰 CADEIRAS / CHAIRS", P.red)

	-- Loja da Hora (cadeiras) e Loja de Estilo (títulos e emblemas)
	local function kiosk(name, x, z, angle, baseColor, roofColor, action, icon, text)
		local rot = CFrame.Angles(0, math.rad(angle), 0)
		local counter = part({ Name = name, Size = Vector3.new(10, 4, 4), CFrame = CFrame.new(x, Y + 2, z) * rot, Color = baseColor, Parent = hub })
		local roof = part({ Name = name .. "Roof", Size = Vector3.new(12, 0.6, 6), CFrame = CFrame.new(x, Y + 8, z) * rot, Color = roofColor, Material = Enum.Material.Neon, Parent = hub })
		for _, off in ipairs({ -5, 5 }) do
			part({ Name = name .. "Pole", Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(x, Y + 5, z) * rot * CFrame.new(off, 0, 0), Color = P.rockDark, Parent = hub })
		end
		light(roof, roofColor, 18, 1.5)
		addPrompt(counter, action, icon)
		sign(hub, CFrame.new(x, Y + 10.5, z) * rot, Vector3.new(11, 2.2, 0.5), text, baseColor)
	end
	kiosk("HourShop", 22, -22, -45, P.purple, P.cyan, "chairshop", "⏰", "⏰ LOJA DA HORA")
	kiosk("StyleShop", -22, -22, 45, P.orange, P.pink, "shop", "🛍️", "🛍️ ESTILO / STYLE")

	-- Baú grátis
	local chest = part({ Name = "FreeChest", Size = Vector3.new(4, 3, 3), CFrame = CFrame.new(-26, Y + 1.5, 14), Color = P.gold, Material = Enum.Material.Foil, Parent = hub })
	part({ Name = "ChestLid", Size = Vector3.new(4.2, 1, 3.2), CFrame = CFrame.new(-26, Y + 3.5, 14), Color = P.orange, Parent = hub })
	disc(hub, "ChestGlow", Vector3.new(-26, Y + 0.2, 14), 9, 0.1, P.gold, Enum.Material.Neon)
	sparkles(chest, P.gold, 5)
	light(chest, P.gold, 14, 1.5)
	addPrompt(chest, "chest", "🎁")

	-- Pergunta diária
	local pedestal = disc(hub, "DailyPedestal", Vector3.new(26, Y + 2, 14), 4, 4, P.purple)
	local orb = ball(hub, "DailyOrb", Vector3.new(26, Y + 5.6, 14), 3, Color3.fromRGB(200, 150, 255))
	orb.CanCollide = false
	light(orb, P.purple, 16, 2)
	sparkles(orb, P.purple, 5)
	addPrompt(pedestal, "daily", "❓")

	-- placas das pontes
	sign(hub, CFrame.new(44, Y + 7, -9) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(14, 3, 0.5), "🎲 MESAS →", P.cyan)
	sign(hub, CFrame.new(-44, Y + 7, -10) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(16, 3, 0.5), "← ⚔️ RANQUEADA", P.red)
	sign(hub, CFrame.new(-9, Y + 7, 44), Vector3.new(14, 3, 0.5), "🧗 PARKOUR", P.green)

	for _, pos in ipairs({ { -36, -30 }, { 36, -30 }, { -38, 30 }, { 38, 30 } }) do
		neonTree(hub, Vector3.new(pos[1], 0, pos[2]), (pos[1] < 0) and P.pink or P.cyan)
	end
	for _, pos in ipairs({ { -14, 24 }, { 14, 24 }, { -32, -6 }, { 32, -6 } }) do
		lamp(hub, Vector3.new(pos[1], 0, pos[2]), P.cyan)
	end
end

local function buildTablesIsland(map, tables)
	local c = Vector3.new(160, 0, 0)
	local isl = island(map, "TablesIsland", c, 70, P.cyan)
	bridge(map, Vector3.new(46, 0, 0), Vector3.new(92, 0, 0), 12, P.cyan)

	-- Palco central com a mesa de 8
	disc(isl, "Stage", Vector3.new(c.X, Y + 1, c.Z), 26, 2, P.purple)
	disc(isl, "StageRing", Vector3.new(c.X, Y + 2.05, c.Z), 22, 0.1, P.pink, Enum.Material.Neon)
	roundTable(tables, "table8", c, Y + 2, 8, P.gold)
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2
		local beam = part({ Name = "StageBeam", Size = Vector3.new(0.6, 16, 0.6), CFrame = CFrame.new(c.X + math.cos(a) * 12.5, Y + 10, c.Z + math.sin(a) * 12.5),
			Color = P.pink, Material = Enum.Material.Neon, Parent = isl })
		light(beam, P.pink, 14, 1)
	end
	sign(isl, CFrame.new(c.X, Y + 22, c.Z), Vector3.new(16, 3, 0.5), "⭐ PALCO / STAGE ⭐", P.purple)

	-- anel interno: mesas de 3 a 7 e duplas
	local inner = { "table3", "table4", "table5", "table6", "table7", "table4", "duo", "duo" }
	for i, modeId in ipairs(inner) do
		local a = (i - 1) / #inner * math.pi * 2 + math.rad(22.5)
		local pos = Vector3.new(c.X + math.cos(a) * 30, 0, c.Z + math.sin(a) * 30)
		local mode = Config.MODES[modeId]
		pod(isl, pos, 9, mode.teamSize > 1 and P.team1 or P.cyan)
		if mode.teamSize > 1 then
			teamTable(tables, modeId, pos, Y + 0.5, mode.teamSize, P.floorLight)
		else
			roundTable(tables, modeId, pos, Y + 0.5, mode.teams, P.floorLight)
		end
	end
	-- anel externo: duelos, times, batalha e treino (o lado oeste fica livre para a ponte)
	local outer = { "duel", "duel", "practice", "duel", "trio", "duel", "skip", "duel", "squad", "duel", "battle", "practice" }
	for i, modeId in ipairs(outer) do
		if modeId ~= "skip" then
			local a = (i - 1) / #outer * math.pi * 2 + math.rad(15)
			local pos = Vector3.new(c.X + math.cos(a) * 54, 0, c.Z + math.sin(a) * 54)
			local mode = Config.MODES[modeId]
			local color = modeId == "practice" and P.green or (modeId == "battle" and P.red or (mode.teamSize > 1 and P.team2 or P.purple))
			pod(isl, pos, modeId == "battle" and 11 or 8, color)
			if modeId == "practice" then
				roundTable(tables, modeId, pos, Y + 0.5, 1, P.green)
			elseif modeId == "battle" then
				roundTable(tables, modeId, pos, Y + 0.5, 8, P.red)
			else
				teamTable(tables, modeId, pos, Y + 0.5, mode.teamSize, P.floorLight)
			end
		end
	end
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2 + math.rad(11)
		lamp(isl, Vector3.new(c.X + math.cos(a) * 42, 0, c.Z + math.sin(a) * 42), (k % 2 == 0) and P.pink or P.cyan)
	end
end

local function buildRankedArena(map, tables)
	local c = Vector3.new(-170, 0, 0)
	local isl = island(map, "RankedIsland", c, 62, P.red)
	bridge(map, Vector3.new(-46, 0, 0), Vector3.new(-110, 0, 0), 14, P.red)

	-- arquibancadas do coliseu, com abertura para a ponte (lado leste)
	for i = 0, 35 do
		local a = i / 36 * math.pi * 2
		if math.cos(a) < 0.93 then
			for step = 0, 3 do
				local r = 46 + step * 3.5
				local h = 2.5 + step * 2.5
				part({ Name = "Stand", Size = Vector3.new(3.5, h, 8.6), CFrame = CFrame.new(c.X + math.cos(a) * r, Y + h / 2, c.Z + math.sin(a) * r) * CFrame.Angles(0, -a, 0),
					Color = (step % 2 == 0) and P.rock or P.rockDark, Material = Enum.Material.Slate, Parent = isl })
			end
			if i % 3 == 0 then
				local banner = part({ Name = "Banner", Size = Vector3.new(0.4, 10, 4), CFrame = CFrame.new(c.X + math.cos(a) * 60, Y + 16, c.Z + math.sin(a) * 60) * CFrame.Angles(0, -a, 0),
					Color = (i % 2 == 0) and P.red or P.gold, Material = Enum.Material.Neon, Parent = isl })
				light(banner, banner.Color, 18, 1)
			end
		end
	end
	disc(isl, "ArenaFloor", Vector3.new(c.X, Y + 0.15, c.Z), 80, 0.3, Color3.fromRGB(60, 30, 40), Enum.Material.Slate)
	disc(isl, "ArenaRing", Vector3.new(c.X, Y + 0.35, c.Z), 82, 0.1, P.red, Enum.Material.Neon)
	disc(isl, "ArenaCenter", Vector3.new(c.X, Y + 0.4, c.Z), 14, 0.1, P.gold, Enum.Material.Neon)

	-- mesas ranqueadas (a fila coloca você nelas)
	for _, dz in ipairs({ -14, 14 }) do
		roundTable(tables, "ranked4", Vector3.new(c.X, 0, c.Z + dz), Y + 0.4, 4, P.gold, { Ranked = true })
	end
	for k = 0, 3 do
		local a = math.rad(45 + k * 90)
		teamTable(tables, "ranked1", Vector3.new(c.X + math.cos(a) * 28, 0, c.Z + math.sin(a) * 28), Y + 0.4, 1, Color3.fromRGB(80, 40, 50), { Ranked = true })
	end

	-- painel da fila e placar global
	local console = part({ Name = "QueueConsole", Size = Vector3.new(8, 4, 2), CFrame = CFrame.new(c.X + 50, Y + 2, c.Z - 12) * CFrame.Angles(0, math.rad(90), 0), Color = P.rockDark, Parent = isl })
	local screen = part({ Name = "QueueScreen", Size = Vector3.new(8, 4, 0.4), CFrame = CFrame.new(c.X + 50, Y + 6, c.Z - 12) * CFrame.Angles(0, math.rad(90), 0),
		Color = P.red, Material = Enum.Material.Neon, Parent = isl })
	light(screen, P.red, 20, 2)
	addPrompt(console, "ranked", "⚔️", 14)
	sign(isl, CFrame.new(c.X + 50, Y + 11, c.Z - 12) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(14, 3, 0.5), "⚔️ RANQUEADA / RANKED", P.red)

	local board = part({ Name = "GlobalBoard", Size = Vector3.new(1, 26, 22), CFrame = CFrame.new(c.X - 40, Y + 22, c.Z), Color = Color3.fromRGB(20, 18, 40), Parent = isl })
	part({ Name = "GlobalBoardFrame", Size = Vector3.new(0.6, 27, 23), CFrame = CFrame.new(c.X - 40.6, Y + 22, c.Z), Color = P.gold, Material = Enum.Material.Neon, Parent = isl })
	local gui = Instance.new("SurfaceGui")
	gui.Name = "BoardGui"
	gui.Face = Enum.NormalId.Right
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 25
	gui.Parent = board
	local text = Instance.new("TextLabel")
	text.Name = "Text"
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Font = Enum.Font.FredokaOne
	text.TextScaled = true
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.Text = "🏆"
	text.Parent = gui
	return text
end

local function buildParkour(map)
	local c = Vector3.new(0, 0, 170)
	local isl = island(map, "ParkourIsland", c, 30, P.green)
	bridge(map, Vector3.new(0, 0, 46), Vector3.new(0, 0, 141), 10, P.green)

	local folder = Instance.new("Folder")
	folder.Name = "Parkour"
	folder.Parent = map

	local STAGES = 42
	local CHECKPOINT_EVERY = 7
	local STEP_Y = 3.8
	local height = STAGES * STEP_Y + 10
	part({ Name = "Pillar", Shape = Enum.PartType.Cylinder, Size = Vector3.new(height, 10, 10), CFrame = CFrame.new(c.X, Y + height / 2, c.Z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = P.rockDark, Material = Enum.Material.Slate, Parent = isl })
	for h = 10, height, 20 do
		disc(isl, "PillarRing", Vector3.new(c.X, Y + h, c.Z), 10.6, 0.8, P.green, Enum.Material.Neon)
	end

	local colors = { P.cyan, P.pink, P.purple, P.gold }
	for i = 1, STAGES do
		local a = i * math.rad(24)
		local r = 15 + (i % 3) * 1.5
		local pos = Vector3.new(c.X + math.cos(a) * r, Y + 2 + i * STEP_Y, c.Z + math.sin(a) * r)
		local isCheckpoint = i % CHECKPOINT_EVERY == 0
		local size = isCheckpoint and Vector3.new(7, 1, 7) or ((i % 5 == 0) and Vector3.new(2.5, 1, 2.5) or Vector3.new(4.5, 1, 4.5))
		local plat = part({ Name = "Stage" .. i, Size = size, CFrame = CFrame.new(pos) * CFrame.Angles(0, -a, 0),
			Color = isCheckpoint and P.green or colors[i % #colors + 1], Material = Enum.Material.Neon, Parent = folder })
		if isCheckpoint then
			plat:SetAttribute("Checkpoint", i / CHECKPOINT_EVERY)
			light(plat, P.green, 14, 1.5)
		end
		if i % 6 == 4 and not isCheckpoint then
			TweenService:Create(plat, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ CFrame = plat.CFrame * CFrame.new(3.5, 0, 0) }):Play()
		end
		if i % 6 == 2 and not isCheckpoint then
			local lava = part({ Name = "Lava", Size = Vector3.new(4.5, 0.3, 1.2), CFrame = plat.CFrame * CFrame.new(0, 0.65, 0), Color = P.red, Material = Enum.Material.Neon,
				CanCollide = false, Parent = folder })
			lava:SetAttribute("Kill", true)
		end
	end
	local topY = Y + 2 + (STAGES + 1) * STEP_Y
	local top = disc(folder, "Summit", Vector3.new(c.X, topY, c.Z), 16, 1.2, P.gold, Enum.Material.Neon)
	top:SetAttribute("Checkpoint", STAGES / CHECKPOINT_EVERY + 1)
	local trophy = ball(folder, "SummitTrophy", Vector3.new(c.X, topY + 4, c.Z), 3, P.gold)
	trophy.CanCollide = false
	sparkles(trophy, P.gold, 15)
	light(trophy, P.gold, 30, 3)
	local summitChest = part({ Name = "SummitChest", Size = Vector3.new(4, 3, 3), CFrame = CFrame.new(c.X + 4, topY + 2.1, c.Z), Color = P.gold, Material = Enum.Material.Foil, Parent = folder })
	addPrompt(summitChest, "parkourReward", "🏆")

	local pad = disc(isl, "CheckpointPad", Vector3.new(c.X, Y + 0.3, c.Z - 22), 8, 0.4, P.green, Enum.Material.Neon)
	addPrompt(pad, "parkourCheckpoint", "🧗")
	sign(isl, CFrame.new(c.X, Y + 8, c.Z - 26), Vector3.new(16, 3, 0.5), "🧗 TORRE DO CÉREBRO", P.green)
	return folder
end

function World.build()
	local old = Workspace:FindFirstChild("NinguemDisseMap")
	if old then
		old:Destroy()
	end
	local map = Instance.new("Folder")
	map.Name = "NinguemDisseMap"
	map.Parent = Workspace

	buildLighting()
	buildOcean(map)
	buildHub(map)

	local tables = Instance.new("Folder")
	tables.Name = "Tables"
	tables.Parent = Workspace

	buildTablesIsland(map, tables)
	local rankedBoard = buildRankedArena(map, tables)
	local parkour = buildParkour(map)

	return {
		map = map,
		tables = tables,
		rankedBoard = rankedBoard,
		parkour = parkour,
	}
end

return World
