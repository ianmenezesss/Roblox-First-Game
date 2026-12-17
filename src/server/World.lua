-- Constrói o mapa por código: ilhas tropicais flutuando num mar azul, de dia.
--   Praça das Ideias (chegada): Lâmpada das Ideias, Vitrine da Hora, Máquina de Cadeiras,
--     Barraca de Estilo, baú, pergunta diária e placar
--   Ilha das Mesas (leste): mesas de madeira em pátios, com o Coreto no centro
--   Arena Ranqueada (oeste): coliseu de arenito com as mesas ranqueadas e o placar global
--   Torre do Cérebro (sul): parkour em volta de uma pilha de livros gigantes
-- Para trocar por modelos feitos no Studio, mantenha a pasta Workspace.Tables com os atributos.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Chairs = require(ReplicatedStorage.Shared.Chairs)
local ChairBuilder = require(script.Parent.ChairBuilder)

local World = {}

local Y = 60 -- altura do gramado das ilhas

World.AREAS = {
	hub = Vector3.new(0, Y + 3, 22),
	tables = Vector3.new(100, Y + 3, 0),
	ranked = Vector3.new(-112, Y + 3, 0),
	parkour = Vector3.new(0, Y + 3, 132),
}

local P = {
	grass = Color3.fromRGB(104, 196, 84),
	grassDark = Color3.fromRGB(78, 160, 64),
	sand = Color3.fromRGB(242, 222, 165),
	cliff = Color3.fromRGB(214, 168, 116),
	cliffDark = Color3.fromRGB(176, 130, 88),
	path = Color3.fromRGB(236, 214, 178),
	stone = Color3.fromRGB(225, 222, 214),
	wood = Color3.fromRGB(176, 118, 70),
	woodDark = Color3.fromRGB(120, 78, 45),
	woodLight = Color3.fromRGB(214, 160, 105),
	white = Color3.fromRGB(255, 255, 255),
	red = Color3.fromRGB(235, 70, 70),
	orange = Color3.fromRGB(255, 150, 40),
	yellow = Color3.fromRGB(255, 214, 60),
	green = Color3.fromRGB(80, 200, 90),
	teal = Color3.fromRGB(40, 190, 180),
	blue = Color3.fromRGB(60, 140, 240),
	purple = Color3.fromRGB(150, 90, 230),
	pink = Color3.fromRGB(255, 120, 180),
	gold = Color3.fromRGB(255, 196, 40),
	leaf = Color3.fromRGB(60, 170, 70),
	team1 = Color3.fromRGB(70, 150, 255),
	team2 = Color3.fromRGB(255, 90, 100),
}
local FLOWER_COLORS = { P.red, P.yellow, P.pink, P.white, P.purple, P.orange }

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
		Color = color, Material = material or Enum.Material.SmoothPlastic, Parent = parent })
end

local function deco(p)
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	return p
end

local function light(parentPart, color, range, brightness)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = range or 16
	l.Brightness = brightness or 1
	l.Parent = parentPart
	return l
end

local function sparkles(parentPart, color, rate, sizeValue)
	local e = Instance.new("ParticleEmitter")
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(color)
	e.LightEmission = 1
	e.Rate = rate or 6
	e.Lifetime = NumberRange.new(1, 2)
	e.Speed = NumberRange.new(1, 3)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, sizeValue or 0.6), NumberSequenceKeypoint.new(1, 0) })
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

local function surfaceText(board, face, text, textColor, ppS)
	local gui = Instance.new("SurfaceGui")
	gui.Face = face
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = ppS or 40
	gui.Parent = board
	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.RichText = true
	label.Font = Enum.Font.LuckiestGuy
	label.TextColor3 = textColor or Color3.new(1, 1, 1)
	label.Text = text
	local s = Instance.new("UIStroke")
	s.Thickness = 3
	s.Color = Color3.fromRGB(40, 25, 15)
	s.Parent = label
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.PaddingTop = UDim.new(0.08, 0)
	pad.PaddingBottom = UDim.new(0.08, 0)
	pad.Parent = label
	label.Parent = gui
	return label
end

-- Placa de madeira com dois postes; texto dos dois lados
local function sign(parent, cframe, size, text, boardColor, textColor)
	local board = part({ Name = "Sign", Size = size, CFrame = cframe, Color = boardColor or P.wood, Material = Enum.Material.WoodPlanks, Parent = parent })
	part({ Name = "SignFrame", Size = size + Vector3.new(0.6, 0.6, -0.2), CFrame = cframe, Color = P.woodDark, Material = Enum.Material.Wood, Parent = parent })
	local h = cframe.Position.Y - (Y + 0)
	if h > 2 then
		for _, side in ipairs({ -1, 1 }) do
			part({ Name = "SignPost", Size = Vector3.new(0.7, h, 0.7), CFrame = cframe * CFrame.new(side * (size.X / 2 - 0.6), -h / 2, 0), Color = P.woodDark, Material = Enum.Material.Wood, Parent = parent })
		end
	end
	surfaceText(board, Enum.NormalId.Front, text, textColor)
	surfaceText(board, Enum.NormalId.Back, text, textColor)
	return board
end

---------------------------------------------------------------------------
-- Natureza
---------------------------------------------------------------------------
-- Ilha: gramado, faixa de areia e penhasco em camadas embaixo
local function island(parent, name, center, radius)
	local model = Instance.new("Model")
	model.Name = name
	disc(model, "Grass", Vector3.new(center.X, Y - 1.5, center.Z), radius * 2, 3, P.grass, Enum.Material.Grass)
	disc(model, "Sand", Vector3.new(center.X, Y - 2.2, center.Z), radius * 2 + 6, 3, P.sand, Enum.Material.Sand)
	disc(model, "GrassEdge", Vector3.new(center.X, Y - 3.4, center.Z), radius * 2 + 7, 1.2, P.grassDark, Enum.Material.Grass)
	local r, y = radius + 3, Y - 4
	for i = 1, 7 do
		r *= 0.8
		local h = 4 + i * 1.5
		disc(model, "Cliff", Vector3.new(center.X + math.sin(i) * 1.5, y - h / 2, center.Z + math.cos(i) * 1.5), r * 2, h, (i % 2 == 0) and P.cliff or P.cliffDark, Enum.Material.Sandstone)
		y -= h
	end
	-- pedrinhas flutuando em volta
	for i = 1, 6 do
		local a = i / 6 * math.pi * 2 + radius
		local dist = radius + 14 + (i % 3) * 5
		local pos = Vector3.new(center.X + math.cos(a) * dist, Y - 10 - (i % 4) * 6, center.Z + math.sin(a) * dist)
		part({ Name = "FloatingRock", Size = Vector3.new(5 + i % 3, 4, 5), Material = Enum.Material.Sandstone, Color = P.cliff,
			CFrame = CFrame.new(pos) * CFrame.Angles(0, a, 0), Parent = model })
		part({ Name = "FloatingRockTop", Size = Vector3.new(5.4 + i % 3, 1, 5.4), Material = Enum.Material.Grass, Color = P.grass,
			CFrame = CFrame.new(pos + Vector3.new(0, 2.4, 0)) * CFrame.Angles(0, a, 0), Parent = model })
	end
	model.Parent = parent
	return model
end

local function palm(parent, position, height, lean)
	height = height or 14
	lean = lean or 0
	local segs = 7
	local prev = Vector3.new(position.X, Y, position.Z)
	for i = 1, segs do
		local t = i / segs
		local nextPos = Vector3.new(position.X + math.sin(lean) * t * t * 4, Y + height * t, position.Z + math.cos(lean) * t * t * 4)
		local mid = (prev + nextPos) / 2
		part({ Name = "PalmTrunk", Size = Vector3.new(1.6 - t * 0.5, 1.6 - t * 0.5, (nextPos - prev).Magnitude + 0.3), CFrame = CFrame.lookAt(mid, nextPos),
			Color = (i % 2 == 0) and P.wood or P.woodLight, Material = Enum.Material.Wood, Parent = parent })
		prev = nextPos
	end
	for k = 0, 6 do
		local a = k / 7 * math.pi * 2
		local dir = Vector3.new(math.cos(a), 0, math.sin(a))
		local tip = prev + dir * 6 + Vector3.new(0, -2.5, 0)
		local mid = (prev + tip) / 2
		deco(part({ Name = "PalmLeaf", Size = Vector3.new(2.4, 0.25, 7), CFrame = CFrame.lookAt(mid, tip) * CFrame.Angles(0, 0, math.rad((k % 2 == 0) and 12 or -12)),
			Color = (k % 2 == 0) and P.leaf or P.grassDark, Material = Enum.Material.Grass, Parent = parent }))
	end
	for k = 0, 2 do
		local a = k * 2.1
		deco(ball(parent, "Coconut", prev + Vector3.new(math.cos(a) * 0.8, -0.9, math.sin(a) * 0.8), 1, P.woodDark))
	end
end

local function bush(parent, position, scale)
	scale = scale or 1
	for k = 0, 2 do
		local a = k * 2.1
		ball(parent, "Bush", Vector3.new(position.X + math.cos(a) * 1.3 * scale, Y + 1.2 * scale, position.Z + math.sin(a) * 1.3 * scale), 3 * scale,
			(k == 1) and P.grassDark or P.leaf, Enum.Material.Grass)
	end
	deco(ball(parent, "Berry", Vector3.new(position.X, Y + 2.6 * scale, position.Z), 0.6, P.red))
end

local function flowers(parent, position, count, spread)
	for i = 1, count do
		local a = i * 2.4
		local r = (i % 4 + 1) / 4 * spread
		local pos = Vector3.new(position.X + math.cos(a) * r, Y, position.Z + math.sin(a) * r)
		deco(part({ Name = "Stem", Size = Vector3.new(0.15, 1, 0.15), CFrame = CFrame.new(pos + Vector3.new(0, 0.5, 0)), Color = P.leaf, Parent = parent }))
		deco(ball(parent, "Flower", pos + Vector3.new(0, 1.1, 0), 0.7, FLOWER_COLORS[i % #FLOWER_COLORS + 1]))
	end
end

local function lantern(parent, position)
	part({ Name = "LanternPost", Size = Vector3.new(0.6, 8, 0.6), CFrame = CFrame.new(position.X, Y + 4, position.Z), Color = P.woodDark, Material = Enum.Material.Wood, Parent = parent })
	part({ Name = "LanternArm", Size = Vector3.new(2, 0.4, 0.4), CFrame = CFrame.new(position.X + 0.8, Y + 7.8, position.Z), Color = P.woodDark, Material = Enum.Material.Wood, Parent = parent })
	local l = deco(ball(parent, "Lantern", Vector3.new(position.X + 1.6, Y + 6.9, position.Z), 1.4, Color3.fromRGB(255, 220, 140), Enum.Material.Neon))
	light(l, Color3.fromRGB(255, 200, 120), 14, 0.8)
end

-- Balão de ar quente que sobe e desce devagar (decoração)
local function balloon(parent, position, colorA, colorB)
	local model = Instance.new("Model")
	model.Name = "Balloon"
	local parts = {}
	for i = 0, 5 do
		local a = i / 6 * math.pi * 2
		table.insert(parts, deco(part({ Name = "Envelope", Shape = Enum.PartType.Ball, Size = Vector3.new(12, 14, 12),
			CFrame = CFrame.new(position) * CFrame.Angles(0, a, 0) * CFrame.new(0.2, 0, 0), Color = (i % 2 == 0) and colorA or colorB, Parent = model })))
	end
	table.insert(parts, deco(part({ Name = "Basket", Size = Vector3.new(4, 3, 4), CFrame = CFrame.new(position + Vector3.new(0, -11, 0)), Color = P.wood, Material = Enum.Material.WoodPlanks, Parent = model })))
	for _, x in ipairs({ -1.6, 1.6 }) do
		for _, z in ipairs({ -1.6, 1.6 }) do
			table.insert(parts, deco(part({ Name = "Rope", Size = Vector3.new(0.15, 6, 0.15), CFrame = CFrame.new(position + Vector3.new(x, -7, z)), Color = P.woodDark, Parent = model })))
		end
	end
	model.Parent = parent
	for _, p in ipairs(parts) do
		TweenService:Create(p, TweenInfo.new(5 + (position.X % 3), Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = p.CFrame + Vector3.new(0, 5, 0) }):Play()
	end
end

-- Varal de bandeirinhas entre dois pontos
local function bunting(parent, from, to)
	local count = math.floor((to - from).Magnitude / 2)
	for i = 0, count do
		local t = i / count
		local sag = math.sin(t * math.pi) * 1.5
		local pos = from:Lerp(to, t) - Vector3.new(0, sag, 0)
		deco(part({ ClassName = "WedgePart", Name = "Flag", Size = Vector3.new(0.1, 1.2, 1), CFrame = CFrame.lookAt(pos, pos + (to - from)) * CFrame.Angles(0, math.rad(90), math.rad(180)),
			Color = FLOWER_COLORS[i % #FLOWER_COLORS + 1], Parent = parent }))
	end
end

-- Ponte de madeira com corrimão de corda
local function bridge(parent, from, to, width)
	local mid = (from + to) / 2
	local length = (to - from).Magnitude
	local cf = CFrame.lookAt(Vector3.new(mid.X, Y - 0.6, mid.Z), Vector3.new(to.X, Y - 0.6, to.Z))
	local n = math.floor(length / 1.5)
	for i = 0, n - 1 do
		part({ Name = "Plank", Size = Vector3.new(width, 0.6, 1.4), CFrame = cf * CFrame.new(0, 0, -length / 2 + 0.75 + i * 1.5),
			Color = (i % 3 == 0) and P.woodLight or P.wood, Material = Enum.Material.WoodPlanks, Parent = parent })
	end
	part({ Name = "BridgeBeam", Size = Vector3.new(width - 1, 0.8, length), CFrame = cf * CFrame.new(0, -0.7, 0), Color = P.woodDark, Material = Enum.Material.Wood, Parent = parent })
	for _, side in ipairs({ -1, 1 }) do
		part({ Name = "Rope", Size = Vector3.new(0.3, 0.3, length), CFrame = cf * CFrame.new(side * (width / 2 - 0.3), 3, 0), Color = Color3.fromRGB(220, 190, 140), Material = Enum.Material.Fabric, Parent = parent })
		for k = -length / 2 + 2, length / 2 - 2, 6 do
			part({ Name = "BridgePost", Size = Vector3.new(0.6, 3.6, 0.6), CFrame = cf * CFrame.new(side * (width / 2 - 0.3), 1.5, k), Color = P.woodDark, Material = Enum.Material.Wood, Parent = parent })
		end
	end
end

-- Caminho de lajotas
local function pathLine(parent, from, to, width)
	local mid = (from + to) / 2
	local length = (to - from).Magnitude
	part({ Name = "Path", Size = Vector3.new(width, 0.3, length), CFrame = CFrame.lookAt(Vector3.new(mid.X, Y + 0.05, mid.Z), Vector3.new(to.X, Y + 0.05, to.Z)),
		Color = P.path, Material = Enum.Material.Pavement, Parent = parent })
end

---------------------------------------------------------------------------
-- Mesas e cadeiras
---------------------------------------------------------------------------
local tableCount = 0

local function chair(model, index, cframe, team)
	local seat = part({ ClassName = "Seat", Name = "Seat" .. index, Size = Vector3.new(3, 0.8, 3), CFrame = cframe, Parent = model })
	seat:SetAttribute("Team", team)
	seat:SetAttribute("Scale", 1)
	ChairBuilder.paintSeat(seat, ChairBuilder.DEFAULT)
	ChairBuilder.build(ChairBuilder.DEFAULT, seat.CFrame, 1, seat)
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

local SEAT_HEIGHT = 2.2
local TABLE_HEIGHT = 3.6

-- Mesa redonda de madeira (cada cadeira é um time)
local function roundTable(folder, modeId, center, baseY, seats, topColor, material, extra)
	local model = newTableModel()
	local radius = math.max(2.8, seats * 0.8)
	local topY = baseY + TABLE_HEIGHT
	disc(model, "Top", Vector3.new(center.X, topY, center.Z), radius * 2, 0.6, topColor or P.wood, material or Enum.Material.WoodPlanks)
	disc(model, "TopEdge", Vector3.new(center.X, topY - 0.4, center.Z), radius * 2 + 0.5, 0.3, P.woodDark, Enum.Material.Wood)
	disc(model, "Foot", Vector3.new(center.X, (baseY + topY) / 2, center.Z), 1.4, topY - baseY, P.woodDark, Enum.Material.Wood)
	disc(model, "FootBase", Vector3.new(center.X, baseY + 0.2, center.Z), 4, 0.4, P.woodDark, Enum.Material.Wood)
	for i = 1, seats do
		local a = (i - 1) / seats * math.pi * 2
		local pos = Vector3.new(center.X + math.cos(a) * (radius + 2.4), baseY + SEAT_HEIGHT, center.Z + math.sin(a) * (radius + 2.4))
		chair(model, i, facing(pos, center), i)
	end
	return finishTable(folder, model, modeId, topY + 9, center, extra)
end

-- Mesa comprida de madeira: lado 1 = time 1 (azul), lado 2 = time 2 (vermelho)
local function teamTable(folder, modeId, center, baseY, perSide, topColor, extra)
	local model = newTableModel()
	local length = math.max(6, perSide * 4.4)
	local topY = baseY + TABLE_HEIGHT
	part({ Name = "Top", Size = Vector3.new(length, 0.6, 5.5), CFrame = CFrame.new(center.X, topY, center.Z), Color = topColor or P.wood, Material = Enum.Material.WoodPlanks, Parent = model })
	part({ Name = "TopEdge", Size = Vector3.new(length + 0.4, 0.3, 5.9), CFrame = CFrame.new(center.X, topY - 0.4, center.Z), Color = P.woodDark, Material = Enum.Material.Wood, Parent = model })
	for _, x in ipairs({ -1, 1 }) do
		for _, z in ipairs({ -1, 1 }) do
			part({ Name = "Leg", Size = Vector3.new(0.6, TABLE_HEIGHT, 0.6), CFrame = CFrame.new(center.X + x * (length / 2 - 0.6), baseY + TABLE_HEIGHT / 2, center.Z + z * 2.2),
				Color = P.woodDark, Material = Enum.Material.Wood, Parent = model })
		end
	end
	local index = 0
	for side = 1, 2 do
		local z = center.Z + (side == 1 and -5 or 5)
		for k = 1, perSide do
			index += 1
			local x = center.X - length / 2 + (k - 0.5) * (length / perSide)
			local pos = Vector3.new(x, baseY + SEAT_HEIGHT, z)
			chair(model, index, facing(pos, Vector3.new(x, 0, center.Z)), side)
			if perSide > 1 then
				-- tapetinho com a cor do time
				part({ Name = "TeamRug", Size = Vector3.new(3.6, 0.1, 3.6), CFrame = CFrame.new(x, baseY + 0.08, z), Color = side == 1 and P.team1 or P.team2,
					Material = Enum.Material.Fabric, CanCollide = false, Parent = model })
			end
		end
	end
	return finishTable(folder, model, modeId, topY + 9, center, extra)
end

-- Pátio redondo de pedra com borda colorida embaixo de cada mesa
local function patio(parent, center, radius, color)
	disc(parent, "Patio", Vector3.new(center.X, Y + 0.12, center.Z), radius * 2, 0.25, P.stone, Enum.Material.Pavement)
	disc(parent, "PatioRim", Vector3.new(center.X, Y + 0.08, center.Z), radius * 2 + 1.2, 0.2, color, Enum.Material.SmoothPlastic)
end

---------------------------------------------------------------------------
-- Ambiente
---------------------------------------------------------------------------
local function buildLighting()
	Lighting.ClockTime = 14.2
	Lighting.GeographicLatitude = 30
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(110, 110, 120)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 160)
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.GlobalShadows = true
	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("BloomEffect") or child:IsA("ColorCorrectionEffect") or child:IsA("Atmosphere") or child:IsA("SunRaysEffect") then
			child:Destroy()
		end
	end
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.22
	atmosphere.Offset = 0.1
	atmosphere.Color = Color3.fromRGB(205, 230, 255)
	atmosphere.Decay = Color3.fromRGB(120, 170, 230)
	atmosphere.Glare = 0.2
	atmosphere.Haze = 0.8
	atmosphere.Parent = Lighting
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.2
	cc.Contrast = 0.06
	cc.Brightness = 0.02
	cc.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Size = 20
	bloom.Threshold = 1.4
	bloom.Parent = Lighting
	local rays = Instance.new("SunRaysEffect")
	rays.Intensity = 0.05
	rays.Spread = 0.6
	rays.Parent = Lighting
	local terrain = Workspace:FindFirstChildOfClass("Terrain")
	if terrain and not terrain:FindFirstChildOfClass("Clouds") then
		local clouds = Instance.new("Clouds")
		clouds.Cover = 0.55
		clouds.Density = 0.6
		clouds.Color = Color3.fromRGB(255, 255, 255)
		clouds.Parent = terrain
	end
end

local function buildOcean(map)
	local base = Workspace:FindFirstChild("Baseplate")
	if base and base:IsA("BasePart") then
		base.Transparency = 1
		base.CanCollide = false
	end
	local ocean = part({ Name = "Ocean", Size = Vector3.new(2048, 2, 2048), CFrame = CFrame.new(0, -4, 0), Color = Color3.fromRGB(40, 165, 215),
		Material = Enum.Material.Glass, Transparency = 0.05, Parent = map })
	ocean:SetAttribute("Kill", true)
	-- ilhotas ao longe
	for i = 1, 14 do
		local a = i * 2.39996
		local d = 320 + (i * 53) % 300
		local pos = Vector3.new(math.cos(a) * d, -2, math.sin(a) * d)
		disc(map, "FarIsland", pos, 20 + (i % 4) * 8, 6, P.sand, Enum.Material.Sand)
		disc(map, "FarIslandGrass", pos + Vector3.new(0, 2.5, 0), 14 + (i % 4) * 6, 3, P.grass, Enum.Material.Grass)
	end
	balloon(map, Vector3.new(70, Y + 45, -70), P.red, P.yellow)
	balloon(map, Vector3.new(-90, Y + 55, 80), P.blue, P.white)
	balloon(map, Vector3.new(150, Y + 50, 110), P.purple, P.pink)
	balloon(map, Vector3.new(-60, Y + 40, -110), P.teal, P.orange)
end

---------------------------------------------------------------------------
-- Praça das Ideias (chegada)
---------------------------------------------------------------------------
local showcase = { slots = {}, hour = nil, timerLabel = nil }

local function buildShowcase(hub)
	-- Vitrine da Hora: plataforma comprida com 4 pedestais; as cadeiras trocam a cada hora
	local cz = -34
	part({ Name = "ShowcaseDeck", Size = Vector3.new(50, 1.4, 13), CFrame = CFrame.new(0, Y + 0.7, cz), Color = P.stone, Material = Enum.Material.Marble, Parent = hub })
	part({ Name = "ShowcaseTrim", Size = Vector3.new(51, 0.6, 14), CFrame = CFrame.new(0, Y + 0.3, cz), Color = P.gold, Material = Enum.Material.Foil, Parent = hub })
	for i = 1, 4 do
		local x = -18 + (i - 1) * 12
		local pedestal = disc(hub, "Pedestal" .. i, Vector3.new(x, Y + 2.2, cz), 8, 1.6, P.white, Enum.Material.Marble)
		local ring = disc(hub, "PedestalRing" .. i, Vector3.new(x, Y + 3.05, cz), 8.4, 0.2, P.gold, Enum.Material.Neon)
		addPrompt(pedestal, "chairshop", "🪑", 14)
		table.insert(showcase.slots, { x = x, z = cz, pedestal = pedestal, ring = ring })
	end
	-- painel grande com o relógio
	local board = part({ Name = "ShowcaseBoard", Size = Vector3.new(34, 9, 1), CFrame = CFrame.new(0, Y + 17, cz - 6), Color = Color3.fromRGB(40, 60, 120), Parent = hub })
	part({ Name = "ShowcaseBoardFrame", Size = Vector3.new(35.2, 10.2, 0.8), CFrame = CFrame.new(0, Y + 17, cz - 6.2), Color = P.gold, Material = Enum.Material.Foil, Parent = hub })
	for _, x in ipairs({ -16, 16 }) do
		part({ Name = "ShowcasePole", Size = Vector3.new(1, 14, 1), CFrame = CFrame.new(x, Y + 7, cz - 6.2), Color = P.gold, Material = Enum.Material.Foil, Parent = hub })
	end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.LightInfluence = 0
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.Parent = board
	local title = Instance.new("TextLabel")
	title.Size = UDim2.fromScale(1, 0.5)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.LuckiestGuy
	title.TextScaled = true
	title.TextColor3 = P.yellow
	title.Text = "🪑 VITRINE DA HORA 🪑"
	title.Parent = gui
	local timer = title:Clone()
	timer.Position = UDim2.fromScale(0, 0.48)
	timer.TextColor3 = Color3.new(1, 1, 1)
	timer.Text = "00:00"
	timer.Parent = gui
	for _, l in ipairs({ title, timer }) do
		local s = Instance.new("UIStroke")
		s.Thickness = 4
		s.Color = Color3.fromRGB(20, 20, 50)
		s.Parent = l
	end
	showcase.timerLabel = timer
	sparkles(board, P.yellow, 6, 1)
end

-- Atualiza a Vitrine (chamado pelo servidor a cada segundo)
function World.tickShowcase(now)
	if #showcase.slots == 0 then
		return
	end
	local offers, secondsLeft = Chairs.hourlyShop(now)
	local hour = math.floor(now / 3600)
	showcase.timerLabel.Text = string.format("TROCA EM / NEW IN  %02d:%02d", math.floor(secondsLeft / 60), secondsLeft % 60)
	if showcase.hour == hour then
		return
	end
	showcase.hour = hour
	for i, slot in ipairs(showcase.slots) do
		if slot.model then
			slot.model:Destroy()
		end
		if slot.label then
			slot.label:Destroy()
		end
		local offer = offers[i]
		local item = offer and Chairs.BY_ID[offer.id]
		if item then
			local scale = 1.45
			local cf = CFrame.new(slot.x, Y + 3.2 + SEAT_HEIGHT * scale, slot.z) * CFrame.Angles(0, math.rad(180), 0)
			slot.model = ChairBuilder.build(item, cf, scale, slot.pedestal.Parent, { cushion = true })
			slot.model.Name = "ShowcaseChair" .. i
			local rarity = Chairs.RARITY_BY_ID[item.rarity]
			local rc = Color3.fromRGB(rarity.color[1], rarity.color[2], rarity.color[3])
			slot.ring.Color = rc
			-- nome e preço (no idioma de quem olha: o cliente troca o texto pelo atributo)
			local bb = Instance.new("BillboardGui")
			bb.Name = "ShowcaseLabel"
			bb.Size = UDim2.fromOffset(220, 90)
			bb.StudsOffsetWorldSpace = Vector3.new(0, 13, 0)
			bb.MaxDistance = 90
			bb.Adornee = slot.pedestal
			bb:SetAttribute("ChairId", item.id)
			bb:SetAttribute("Price", offer.price)
			bb:SetAttribute("Discount", offer.discount)
			bb.Parent = slot.pedestal
			slot.label = bb
		end
	end
end

local function buildHub(map)
	local hub = island(map, "HubIsland", Vector3.new(0, 0, 0), 52)
	disc(hub, "Plaza", Vector3.new(0, Y + 0.1, 0), 40, 0.25, P.path, Enum.Material.Pavement)
	disc(hub, "PlazaRim", Vector3.new(0, Y + 0.06, 0), 42, 0.2, P.cliff, Enum.Material.Brick)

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

	-- Lâmpada das Ideias (estátua do centro), dentro de uma fonte
	disc(hub, "FountainRim", Vector3.new(0, Y + 1, 0), 16, 2, P.stone, Enum.Material.Marble)
	disc(hub, "FountainWater", Vector3.new(0, Y + 1.6, 0), 14, 1.4, Color3.fromRGB(80, 190, 240), Enum.Material.Glass).Transparency = 0.2
	disc(hub, "BulbBase", Vector3.new(0, Y + 4, 0), 4, 5, Color3.fromRGB(170, 175, 185), Enum.Material.Metal)
	for k = 0, 2 do
		disc(hub, "BulbThread", Vector3.new(0, Y + 5.2 + k * 0.9, 0), 4.6, 0.4, Color3.fromRGB(200, 205, 215), Enum.Material.Metal)
	end
	local bulb = ball(hub, "Bulb", Vector3.new(0, Y + 11, 0), 9, Color3.fromRGB(255, 245, 190), Enum.Material.Glass)
	bulb.Transparency = 0.25
	local filament = deco(ball(hub, "Filament", Vector3.new(0, Y + 11, 0), 3, P.yellow, Enum.Material.Neon))
	light(filament, P.yellow, 30, 1.5)
	sparkles(filament, P.yellow, 8, 0.8)
	TweenService:Create(filament, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = Vector3.new(3.8, 3.8, 3.8) }):Play()

	-- letreiro de boas-vindas
	sign(hub, CFrame.new(0, Y + 14, 44) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(30, 7, 1),
		'<font color="#FF5A5A">NIN</font><font color="#FFB830">GUÉM</font> <font color="#4FD06A">DIS</font><font color="#4FA8FF">SE!</font>', P.woodLight)

	-- Máquina de Cadeiras (máquina de cápsulas)
	local gx, gz = -30, -10
	local gcf = CFrame.new(gx, Y, gz) * CFrame.Angles(0, math.rad(-60), 0)
	part({ Name = "GachaBase", Size = Vector3.new(9, 6, 9), CFrame = gcf * CFrame.new(0, 3, 0), Color = P.red, Parent = hub })
	part({ Name = "GachaStripe", Size = Vector3.new(9.2, 1, 9.2), CFrame = gcf * CFrame.new(0, 4.5, 0), Color = P.white, Parent = hub })
	local dome = ball(hub, "GachaDome", (gcf * CFrame.new(0, 10.5, 0)).Position, 10, Color3.fromRGB(220, 240, 255), Enum.Material.Glass)
	dome.Transparency = 0.6
	for i = 1, 14 do
		local a = i * 1.7
		deco(ball(hub, "Capsule", (gcf * CFrame.new(math.cos(a) * 2.6, 7.8 + (i % 4) * 1, math.sin(a) * 2.6)).Position, 1.8,
			({ P.pink, P.teal, P.yellow, P.green, P.purple, P.orange })[i % 6 + 1]))
	end
	ball(hub, "GachaCap", (gcf * CFrame.new(0, 15.8, 0)).Position, 2.4, P.yellow, Enum.Material.Foil)
	local knob = part({ Name = "GachaKnob", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.8, 2.6, 2.6), CFrame = gcf * CFrame.new(0, 3.2, -4.8) * CFrame.Angles(0, math.rad(90), 0),
		Color = P.yellow, Material = Enum.Material.Foil, Parent = hub })
	part({ Name = "GachaChute", Size = Vector3.new(3, 2, 0.6), CFrame = gcf * CFrame.new(0, 1.2, -4.6), Color = Color3.fromRGB(40, 40, 50), Parent = hub })
	addPrompt(knob, "gacha", "🎰", 14)
	sparkles(dome, P.yellow, 4)
	sign(hub, gcf * CFrame.new(0, 21, 0) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(16, 3.6, 0.6), "🎰 MÁQUINA DE CADEIRAS", P.red)
	-- duas cadeiras raras de exemplo ao lado da máquina
	ChairBuilder.build(Chairs.BY_ID.chair_shadow, gcf * CFrame.new(-8, 4.2, 0) * CFrame.Angles(0, math.rad(180), 0), 1.2, hub, { cushion = true })
	ChairBuilder.build(Chairs.BY_ID.chair_fireice, gcf * CFrame.new(8, 4.2, 0) * CFrame.Angles(0, math.rad(180), 0), 1.2, hub, { cushion = true })
	for _, x in ipairs({ -8, 8 }) do
		part({ Name = "MiniPedestal", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.4, 6, 6), CFrame = gcf * CFrame.new(x, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)),
			Color = P.white, Material = Enum.Material.Marble, Parent = hub })
	end

	-- Vitrine da Hora
	buildShowcase(hub)

	-- Barraca de Estilo (toldo listrado)
	local sx, sz = 30, -10
	local scf = CFrame.new(sx, Y, sz) * CFrame.Angles(0, math.rad(60), 0)
	part({ Name = "StyleCounter", Size = Vector3.new(12, 4, 4), CFrame = scf * CFrame.new(0, 2, 0), Color = P.woodLight, Material = Enum.Material.WoodPlanks, Parent = hub })
	for i = 0, 5 do
		part({ Name = "Awning", Size = Vector3.new(2.1, 0.4, 6.5), CFrame = scf * CFrame.new(-5.25 + i * 2.1, 9, 0.5) * CFrame.Angles(math.rad(-12), 0, 0),
			Color = (i % 2 == 0) and P.pink or P.white, Material = Enum.Material.Fabric, Parent = hub })
	end
	for _, x in ipairs({ -5.6, 5.6 }) do
		part({ Name = "StylePole", Size = Vector3.new(0.6, 9, 0.6), CFrame = scf * CFrame.new(x, 4.5, -2.5), Color = P.woodDark, Material = Enum.Material.Wood, Parent = hub })
	end
	local counter = hub:FindFirstChild("StyleCounter")
	addPrompt(counter, "shop", "🛍️")
	sign(hub, scf * CFrame.new(0, 12, 0) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(12, 2.8, 0.5), "🛍️ ESTILO / STYLE", P.pink)
	deco(ball(hub, "Hat", (scf * CFrame.new(-3, 4.8, 0)).Position, 1.4, P.purple))
	deco(ball(hub, "Hat", (scf * CFrame.new(3, 4.8, 0)).Position, 1.4, P.teal))

	-- Baú grátis
	local chest = part({ Name = "FreeChest", Size = Vector3.new(5, 3.4, 3.6), CFrame = CFrame.new(-34, Y + 1.7, 16), Color = P.wood, Material = Enum.Material.WoodPlanks, Parent = hub })
	part({ Name = "ChestLid", Size = Vector3.new(5.2, 1.4, 3.8), CFrame = CFrame.new(-34, Y + 4, 16), Color = P.woodDark, Material = Enum.Material.Wood, Parent = hub })
	part({ Name = "ChestBand", Size = Vector3.new(5.3, 4.9, 0.5), CFrame = CFrame.new(-34, Y + 2.5, 16), Color = P.gold, Material = Enum.Material.Foil, Parent = hub })
	sparkles(chest, P.yellow, 5)
	addPrompt(chest, "chest", "🎁")
	sign(hub, CFrame.new(-34, Y + 8, 19) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(9, 2.2, 0.4), "🎁 BAÚ GRÁTIS", P.orange)

	-- Pergunta diária (poço dos desejos)
	disc(hub, "WellRim", Vector3.new(34, Y + 1.5, 16), 7, 3, P.stone, Enum.Material.Cobblestone)
	disc(hub, "WellWater", Vector3.new(34, Y + 2.6, 16), 5.6, 0.4, Color3.fromRGB(110, 90, 240), Enum.Material.Neon)
	for _, x in ipairs({ -3, 3 }) do
		part({ Name = "WellPost", Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(34 + x, Y + 4, 16), Color = P.woodDark, Material = Enum.Material.Wood, Parent = hub })
	end
	part({ Name = "WellRoof", Size = Vector3.new(8, 0.6, 5), CFrame = CFrame.new(34, Y + 7.2, 16), Color = P.red, Parent = hub })
	local well = hub:FindFirstChild("WellRim")
	sparkles(well, P.purple, 6)
	addPrompt(well, "daily", "❓")
	sign(hub, CFrame.new(34, Y + 10, 16) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(11, 2.2, 0.4), "❓ PERGUNTA DO DIA", P.purple)

	-- placar do top global (também aparece na Arena)
	local board = part({ Name = "HubBoard", Size = Vector3.new(16, 18, 1), CFrame = CFrame.new(-44, Y + 11, -22) * CFrame.Angles(0, math.rad(55), 0), Color = Color3.fromRGB(40, 60, 120), Parent = hub })
	part({ Name = "HubBoardFrame", Size = Vector3.new(17, 19, 0.8), CFrame = board.CFrame * CFrame.new(0, 0, 0.2), Color = P.woodDark, Material = Enum.Material.Wood, Parent = hub })
	for _, x in ipairs({ -7.5, 7.5 }) do
		part({ Name = "HubBoardPost", Size = Vector3.new(1, 4, 1), CFrame = board.CFrame * CFrame.new(x, -10.5, 0.2), Color = P.woodDark, Material = Enum.Material.Wood, Parent = hub })
	end
	local hubBoardText = surfaceText(board, Enum.NormalId.Back, "🏆", Color3.new(1, 1, 1), 25)
	hubBoardText.TextYAlignment = Enum.TextYAlignment.Top
	hubBoardText.Font = Enum.Font.FredokaOne

	-- placas das pontes
	sign(hub, CFrame.new(48, Y + 6, -9) * CFrame.Angles(0, math.rad(-90), 0), Vector3.new(14, 3, 0.5), "🎲 MESAS →", P.green)
	sign(hub, CFrame.new(-48, Y + 6, -10) * CFrame.Angles(0, math.rad(90), 0), Vector3.new(16, 3, 0.5), "⚔️ RANQUEADA", P.red)
	sign(hub, CFrame.new(-9, Y + 6, 48) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(14, 3, 0.5), "🧗 PARKOUR", P.blue)

	pathLine(hub, Vector3.new(20, 0, 0), Vector3.new(52, 0, 0), 9)
	pathLine(hub, Vector3.new(-20, 0, 0), Vector3.new(-52, 0, 0), 9)
	pathLine(hub, Vector3.new(0, 0, 20), Vector3.new(0, 0, 52), 9)

	for _, pos in ipairs({ { -42, -36 }, { 42, -38 }, { -44, 32 }, { 44, 34 }, { -20, 44 }, { 20, 44 }, { 50, 14 }, { -50, 18 } }) do
		palm(hub, Vector3.new(pos[1], 0, pos[2]), 13 + (pos[1] % 4), math.atan2(pos[1], pos[2]))
	end
	for _, pos in ipairs({ { -16, 28 }, { 16, 28 }, { -26, -26 }, { 26, -26 }, { 40, -2 }, { -40, 0 } }) do
		bush(hub, Vector3.new(pos[1], 0, pos[2]), 1)
		flowers(hub, Vector3.new(pos[1] + 3, 0, pos[2] + 2), 6, 2.5)
	end
	for _, pos in ipairs({ { -12, 20 }, { 12, 20 }, { -22, 8 }, { 22, 8 } }) do
		lantern(hub, Vector3.new(pos[1], 0, pos[2]))
	end
	bunting(hub, Vector3.new(-12, Y + 8.2, 20), Vector3.new(12, Y + 8.2, 20))
	bunting(hub, Vector3.new(-22, Y + 8.2, 8), Vector3.new(-12, Y + 8.2, 20))
	bunting(hub, Vector3.new(22, Y + 8.2, 8), Vector3.new(12, Y + 8.2, 20))
	return hubBoardText
end

---------------------------------------------------------------------------
-- Ilha das Mesas
---------------------------------------------------------------------------
local function buildTablesIsland(map, tables)
	local c = Vector3.new(160, 0, 0)
	local isl = island(map, "TablesIsland", c, 72)
	bridge(map, Vector3.new(52, 0, 0), Vector3.new(91, 0, 0), 12)
	pathLine(isl, Vector3.new(91, 0, 0), Vector3.new(c.X - 14, 0, 0), 8)

	-- Coreto (palco coberto) com a mesa de 8
	disc(isl, "Gazebo", Vector3.new(c.X, Y + 0.9, c.Z), 28, 1.8, P.woodLight, Enum.Material.WoodPlanks)
	disc(isl, "GazeboStep", Vector3.new(c.X, Y + 0.4, c.Z), 31, 0.8, P.stone, Enum.Material.Marble)
	roundTable(tables, "table8", c, Y + 1.8, 8, P.wood)
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		part({ Name = "GazeboColumn", Size = Vector3.new(1.2, 14, 1.2), CFrame = CFrame.new(c.X + math.cos(a) * 13, Y + 8.8, c.Z + math.sin(a) * 13), Color = P.white, Material = Enum.Material.Marble, Parent = isl })
	end
	disc(isl, "GazeboRoof", Vector3.new(c.X, Y + 16.2, c.Z), 30, 1.2, P.red, Enum.Material.SmoothPlastic)
	for k = 1, 4 do
		disc(isl, "GazeboRoofTier", Vector3.new(c.X, Y + 16.2 + k * 1.1, c.Z), 30 - k * 6.5, 1.1, (k % 2 == 0) and P.red or P.white, Enum.Material.SmoothPlastic)
	end
	ball(isl, "GazeboTop", Vector3.new(c.X, Y + 22.5, c.Z), 2, P.gold, Enum.Material.Foil)

	-- anel interno: mesas de 3 a 7 e duplas
	local inner = { "table3", "table4", "table5", "table6", "table7", "table4", "duo", "duo" }
	for i, modeId in ipairs(inner) do
		local a = (i - 1) / #inner * math.pi * 2 + math.rad(22.5)
		local pos = Vector3.new(c.X + math.cos(a) * 33, 0, c.Z + math.sin(a) * 33)
		local mode = Config.MODES[modeId]
		patio(isl, pos, 11, mode.teamSize > 1 and P.blue or P.orange)
		if mode.teamSize > 1 then
			teamTable(tables, modeId, pos, Y + 0.25, mode.teamSize, P.wood)
		else
			roundTable(tables, modeId, pos, Y + 0.25, mode.teams, P.wood)
		end
	end
	-- anel externo: duelos, times, batalha e treino (o lado oeste fica livre para a ponte)
	local outer = { "duel", "duel", "practice", "duel", "trio", "duel", "skip", "duel", "squad", "duel", "battle", "practice" }
	for i, modeId in ipairs(outer) do
		if modeId ~= "skip" then
			local a = (i - 1) / #outer * math.pi * 2 + math.rad(15)
			local pos = Vector3.new(c.X + math.cos(a) * 58, 0, c.Z + math.sin(a) * 58)
			local mode = Config.MODES[modeId]
			local color = modeId == "practice" and P.green or (modeId == "battle" and P.red or (mode.teamSize > 1 and P.purple or P.yellow))
			patio(isl, pos, modeId == "battle" and 13 or 10, color)
			if modeId == "practice" then
				roundTable(tables, modeId, pos, Y + 0.25, 1, P.woodLight)
			elseif modeId == "battle" then
				roundTable(tables, modeId, pos, Y + 0.25, 8, P.wood)
			else
				teamTable(tables, modeId, pos, Y + 0.25, mode.teamSize, P.wood)
			end
		end
	end
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2 + math.rad(11)
		lantern(isl, Vector3.new(c.X + math.cos(a) * 46, 0, c.Z + math.sin(a) * 46))
		if k % 2 == 0 then
			palm(isl, Vector3.new(c.X + math.cos(a + 0.2) * 68, 0, c.Z + math.sin(a + 0.2) * 68), 14, a)
		else
			bush(isl, Vector3.new(c.X + math.cos(a + 0.2) * 66, 0, c.Z + math.sin(a + 0.2) * 66), 1.2)
			flowers(isl, Vector3.new(c.X + math.cos(a) * 21, 0, c.Z + math.sin(a) * 21), 7, 2.5)
		end
	end
end

---------------------------------------------------------------------------
-- Arena Ranqueada
---------------------------------------------------------------------------
local function buildRankedArena(map, tables)
	local c = Vector3.new(-170, 0, 0)
	local isl = island(map, "RankedIsland", c, 64)
	bridge(map, Vector3.new(-52, 0, 0), Vector3.new(-106, 0, 0), 14)

	-- arquibancadas de arenito, com abertura para a ponte (lado leste)
	for i = 0, 35 do
		local a = i / 36 * math.pi * 2
		if math.cos(a) < 0.93 then
			for step = 0, 3 do
				local r = 47 + step * 3.5
				local h = 2.5 + step * 2.5
				part({ Name = "Stand", Size = Vector3.new(3.5, h, 8.6), CFrame = CFrame.new(c.X + math.cos(a) * r, Y + h / 2, c.Z + math.sin(a) * r) * CFrame.Angles(0, -a, 0),
					Color = (step % 2 == 0) and P.cliff or P.sand, Material = Enum.Material.Sandstone, Parent = isl })
			end
			if i % 3 == 0 then
				local pole = part({ Name = "FlagPole", Size = Vector3.new(0.5, 16, 0.5), CFrame = CFrame.new(c.X + math.cos(a) * 60, Y + 18, c.Z + math.sin(a) * 60), Color = P.woodDark, Parent = isl })
				part({ Name = "Flag", Size = Vector3.new(0.2, 4, 6), CFrame = pole.CFrame * CFrame.new(0, 5.5, 0) * CFrame.Angles(0, -a + math.rad(90), 0) * CFrame.new(0, 0, 3),
					Color = (i % 2 == 0) and P.red or P.gold, Material = Enum.Material.Fabric, Parent = isl })
			end
		end
	end
	disc(isl, "ArenaFloor", Vector3.new(c.X, Y + 0.12, c.Z), 84, 0.25, P.sand, Enum.Material.Sand)
	disc(isl, "ArenaRing", Vector3.new(c.X, Y + 0.16, c.Z), 70, 0.25, P.red, Enum.Material.SmoothPlastic)
	disc(isl, "ArenaInner", Vector3.new(c.X, Y + 0.2, c.Z), 67, 0.25, P.sand, Enum.Material.Sand)
	disc(isl, "ArenaCenter", Vector3.new(c.X, Y + 0.24, c.Z), 16, 0.25, P.gold, Enum.Material.Foil)

	-- mesas ranqueadas (a fila coloca você nelas)
	for _, dz in ipairs({ -15, 15 }) do
		local pos = Vector3.new(c.X, 0, c.Z + dz)
		roundTable(tables, "ranked4", pos, Y + 0.25, 4, Color3.fromRGB(245, 240, 235), Enum.Material.Marble, { Ranked = true })
	end
	for k = 0, 3 do
		local a = math.rad(45 + k * 90)
		teamTable(tables, "ranked1", Vector3.new(c.X + math.cos(a) * 30, 0, c.Z + math.sin(a) * 30), Y + 0.25, 1, Color3.fromRGB(150, 40, 50), { Ranked = true })
	end

	-- balcão da fila e placar global
	local qcf = CFrame.new(c.X + 52, Y, c.Z - 14) * CFrame.Angles(0, math.rad(90), 0)
	local console = part({ Name = "QueueConsole", Size = Vector3.new(10, 4, 3), CFrame = qcf * CFrame.new(0, 2, 0), Color = P.red, Parent = isl })
	part({ Name = "QueueTop", Size = Vector3.new(10.4, 0.5, 3.4), CFrame = qcf * CFrame.new(0, 4.2, 0), Color = P.gold, Material = Enum.Material.Foil, Parent = isl })
	addPrompt(console, "ranked", "⚔️", 14)
	sign(isl, qcf * CFrame.new(0, 9, 0), Vector3.new(15, 3.2, 0.5), "⚔️ RANQUEADA / RANKED", P.red)

	local board = part({ Name = "GlobalBoard", Size = Vector3.new(1, 26, 22), CFrame = CFrame.new(c.X - 42, Y + 20, c.Z), Color = Color3.fromRGB(40, 60, 120), Parent = isl })
	part({ Name = "GlobalBoardFrame", Size = Vector3.new(0.8, 27.4, 23.4), CFrame = CFrame.new(c.X - 42.5, Y + 20, c.Z), Color = P.gold, Material = Enum.Material.Foil, Parent = isl })
	local text = surfaceText(board, Enum.NormalId.Right, "🏆", Color3.new(1, 1, 1), 25)
	text.TextYAlignment = Enum.TextYAlignment.Top
	text.Font = Enum.Font.FredokaOne
	return text
end

---------------------------------------------------------------------------
-- Torre do Cérebro (parkour em volta de livros gigantes)
---------------------------------------------------------------------------
local function buildParkour(map)
	local c = Vector3.new(0, 0, 170)
	local isl = island(map, "ParkourIsland", c, 32)
	bridge(map, Vector3.new(0, 0, 52), Vector3.new(0, 0, 139), 10)

	local folder = Instance.new("Folder")
	folder.Name = "Parkour"
	folder.Parent = map

	local STAGES = 42
	local CHECKPOINT_EVERY = 7
	local STEP_Y = 3.8
	local height = STAGES * STEP_Y + 10
	-- pilha de livros
	local bookColors = { P.red, P.blue, P.green, P.yellow, P.purple, P.orange, P.teal, P.pink }
	local y = Y
	local i = 0
	while y < Y + height do
		i += 1
		local h = 4 + (i % 3)
		local cf = CFrame.new(c.X, y + h / 2, c.Z) * CFrame.Angles(0, math.rad(i * 37), 0)
		part({ Name = "Book", Size = Vector3.new(13, h, 10), CFrame = cf, Color = bookColors[i % #bookColors + 1], Parent = isl })
		part({ Name = "Pages", Size = Vector3.new(12.4, h - 0.8, 10.2), CFrame = cf * CFrame.new(0.4, 0, 0), Color = Color3.fromRGB(250, 245, 230), Parent = isl })
		y += h
	end

	local colors = { P.pink, P.teal, P.yellow, P.purple, P.orange, P.blue }
	for s = 1, STAGES do
		local a = s * math.rad(24)
		local r = 15 + (s % 3) * 1.5
		local pos = Vector3.new(c.X + math.cos(a) * r, Y + 2 + s * STEP_Y, c.Z + math.sin(a) * r)
		local isCheckpoint = s % CHECKPOINT_EVERY == 0
		local size = isCheckpoint and Vector3.new(7, 1.2, 7) or ((s % 5 == 0) and Vector3.new(2.8, 1.2, 2.8) or Vector3.new(4.6, 1.2, 4.6))
		local plat = part({ Name = "Stage" .. s, Size = size, CFrame = CFrame.new(pos) * CFrame.Angles(0, -a, 0),
			Color = isCheckpoint and P.green or colors[s % #colors + 1], Parent = folder })
		if isCheckpoint then
			plat:SetAttribute("Checkpoint", s / CHECKPOINT_EVERY)
			plat.Material = Enum.Material.Grass
			local pole = part({ Name = "FlagPole", Size = Vector3.new(0.3, 6, 0.3), CFrame = plat.CFrame * CFrame.new(2.8, 3.6, 2.8), Color = P.white, CanCollide = false, Parent = folder })
			part({ Name = "Flag", Size = Vector3.new(0.1, 1.8, 2.6), CFrame = pole.CFrame * CFrame.new(0, 2, 1.3), Color = P.green, Material = Enum.Material.Fabric, CanCollide = false, Parent = folder })
		end
		if s % 6 == 4 and not isCheckpoint then
			TweenService:Create(plat, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
				{ CFrame = plat.CFrame * CFrame.new(3.5, 0, 0) }):Play()
		end
		if s % 6 == 2 and not isCheckpoint then
			local spikes = part({ Name = "Spikes", Size = Vector3.new(4.6, 0.5, 1.2), CFrame = plat.CFrame * CFrame.new(0, 0.85, 0), Color = Color3.fromRGB(255, 70, 40),
				Material = Enum.Material.Neon, CanCollide = false, Parent = folder })
			spikes:SetAttribute("Kill", true)
		end
	end
	local topY = Y + 2 + (STAGES + 1) * STEP_Y
	local top = disc(folder, "Summit", Vector3.new(c.X, topY, c.Z), 18, 1.2, P.grass, Enum.Material.Grass)
	top:SetAttribute("Checkpoint", STAGES / CHECKPOINT_EVERY + 1)
	local trophy = ball(folder, "SummitTrophy", Vector3.new(c.X, topY + 5, c.Z), 3.4, P.gold, Enum.Material.Foil)
	trophy.CanCollide = false
	part({ Name = "TrophyBase", Size = Vector3.new(2, 2.4, 2), CFrame = CFrame.new(c.X, topY + 2.2, c.Z), Color = P.gold, Material = Enum.Material.Foil, Parent = folder })
	sparkles(trophy, P.yellow, 15)
	local summitChest = part({ Name = "SummitChest", Size = Vector3.new(4.4, 3, 3.2), CFrame = CFrame.new(c.X + 5, topY + 2.1, c.Z), Color = P.wood, Material = Enum.Material.WoodPlanks, Parent = folder })
	part({ Name = "SummitChestBand", Size = Vector3.new(4.6, 3.2, 0.4), CFrame = CFrame.new(c.X + 5, topY + 2.2, c.Z), Color = P.gold, Material = Enum.Material.Foil, Parent = folder })
	addPrompt(summitChest, "parkourReward", "🏆")

	local pad = disc(isl, "CheckpointPad", Vector3.new(c.X, Y + 0.2, c.Z - 24), 8, 0.4, P.green, Enum.Material.Grass)
	addPrompt(pad, "parkourCheckpoint", "🧗")
	sign(isl, CFrame.new(c.X, Y + 7, c.Z - 28) * CFrame.Angles(0, math.rad(180), 0), Vector3.new(16, 3, 0.5), "🧗 TORRE DO CÉREBRO", P.blue)
	for k = 0, 5 do
		local a = k / 6 * math.pi * 2 + 0.4
		palm(isl, Vector3.new(c.X + math.cos(a) * 27, 0, c.Z + math.sin(a) * 27), 12, a)
	end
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
	local hubBoard = buildHub(map)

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
		boards = { rankedBoard, hubBoard },
		parkour = parkour,
	}
end

return World
