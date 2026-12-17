-- Monta os modelos 3D das cadeiras com peças, um estilo por cadeira (Chairs.lua: campo style).
-- Usado nas mesas (em volta da Seat) e na Vitrine da Hora / Máquina de Cadeiras (modelo de enfeite).
--
-- Sistema de coordenadas: cf = centro do assento, olhando para a frente (LookVector).
-- O encosto fica atrás (+Z). Medidas em escala 1: assento 3 x 3, altura do assento 2,2 acima do chão.

local ChairBuilder = {}

local FIRE_TEX = "rbxasset://textures/particles/fire_main.dds"
local SPARKLE_TEX = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE_TEX = "rbxasset://textures/particles/smoke_main.dds"

ChairBuilder.DEFAULT = { id = "default", style = "wood", color = { 165, 110, 65 }, accent = { 120, 78, 45 }, material = "WoodPlanks" }

local rainbowParts = {} -- [part] = offset
local flickerLights = {} -- [light] = base brightness

local function rgb(t)
	return Color3.fromRGB(t[1], t[2], t[3])
end

local function mat(name, fallback)
	return (name and Enum.Material[name]) or fallback or Enum.Material.SmoothPlastic
end

-- cria um "construtor" que coloca peças relativas ao assento
local function builder(model, cf, s)
	local b = {}
	function b.add(name, size, offset, color, material, shape)
		local p = Instance.new("Part")
		p.Name = name
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Massless = true
		p.CastShadow = true
		p.TopSurface = Enum.SurfaceType.Smooth
		p.BottomSurface = Enum.SurfaceType.Smooth
		if shape == "ball" then
			p.Shape = Enum.PartType.Ball
		elseif shape == "cyl" then
			p.Shape = Enum.PartType.Cylinder
		elseif shape == "wedge" then
			p:Destroy()
			p = Instance.new("WedgePart")
			p.Name = name
			p.Anchored = true
			p.CanCollide = false
			p.CanQuery = false
			p.CanTouch = false
			p.Massless = true
		end
		p.Size = size * s
		local pos = offset.Position * s
		p.CFrame = cf * CFrame.new(pos) * (offset - offset.Position)
		p.Color = color
		p.Material = material or Enum.Material.SmoothPlastic
		p.Parent = model
		return p
	end
	return b
end

local function at(x, y, z, rx, ry, rz)
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

---------------------------------------------------------------------------
-- Partes comuns
---------------------------------------------------------------------------
local function legs4(b, color, material, thick, inset)
	thick = thick or 0.4
	inset = inset or 1.2
	for _, x in ipairs({ -inset, inset }) do
		for _, z in ipairs({ -inset, inset }) do
			b.add("Leg", Vector3.new(thick, 1.8, thick), at(x, -1.3, z), color, material)
		end
	end
end

local function cushion(b, color, material)
	b.add("Cushion", Vector3.new(3, 0.8, 3), at(0, 0, 0), color, material)
end

local function armrests(b, color, material, height)
	height = height or 1.6
	for _, x in ipairs({ -1.55, 1.55 }) do
		b.add("ArmPost", Vector3.new(0.35, height, 0.35), at(x, height / 2, -1), color, material)
		b.add("Arm", Vector3.new(0.5, 0.35, 2.8), at(x, height, 0), color, material)
	end
end

---------------------------------------------------------------------------
-- Estilos
---------------------------------------------------------------------------
local STYLES = {}

STYLES.wood = function(b, c, a, m)
	legs4(b, a, m)
	for _, x in ipairs({ -1.2, 1.2 }) do
		b.add("BackPost", Vector3.new(0.4, 4.2, 0.4), at(x, 2.3, 1.3), a, m)
	end
	b.add("TopRail", Vector3.new(3, 0.6, 0.45), at(0, 4.2, 1.3), c, m)
	b.add("MidRail", Vector3.new(2.2, 0.3, 0.3), at(0, 1.4, 1.3), a, m)
	for _, x in ipairs({ -0.6, 0, 0.6 }) do
		b.add("Slat", Vector3.new(0.3, 2.6, 0.25), at(x, 2.7, 1.3), c, m)
	end
	b.add("Stretcher", Vector3.new(2.4, 0.25, 0.25), at(0, -1.6, -1.2), a, m)
	b.add("Stretcher", Vector3.new(2.4, 0.25, 0.25), at(0, -1.6, 1.2), a, m)
end

STYLES.stool = function(b, c, a, m)
	for i = 0, 2 do
		local ang = i * 120
		local r = math.rad(ang)
		b.add("Leg", Vector3.new(0.4, 2, 0.4), at(math.cos(r) * 1, -1.2, math.sin(r) * 1, math.sin(r) * 10, 0, -math.cos(r) * 10), a, m)
	end
	b.add("Ring", Vector3.new(0.3, 2.6, 2.6), at(0, -1.4, 0, 0, 0, 90), a, m, "cyl")
	b.add("Top", Vector3.new(0.4, 3.4, 3.4), at(0, 0.25, 0, 0, 0, 90), c, m, "cyl")
end

STYLES.plastic = function(b, c, a, m)
	legs4(b, a, m, 0.35, 1.25)
	b.add("Back", Vector3.new(2.4, 2.6, 0.3), at(0, 2.6, 1.45, -8), c, m)
	b.add("BackL", Vector3.new(0.6, 2.6, 0.3), at(-1.4, 2.6, 1.25, -8, -35), c, m)
	b.add("BackR", Vector3.new(0.6, 2.6, 0.3), at(1.4, 2.6, 1.25, -8, 35), c, m)
	b.add("BackTop", Vector3.new(3.2, 0.4, 0.5), at(0, 3.95, 1.6, -8), c, m)
	for _, x in ipairs({ -0.6, 0, 0.6 }) do
		b.add("Hole", Vector3.new(0.35, 1.2, 0.32), at(x, 2.9, 1.42, -8), a, m)
	end
end

STYLES.school = function(b, c, a, m)
	local metal = Enum.Material.Metal
	legs4(b, a, metal, 0.3, 1.25)
	for _, x in ipairs({ -1.25, 1.25 }) do
		b.add("Tube", Vector3.new(0.3, 3.4, 0.3), at(x, 1.9, 1.35), a, metal)
		b.add("Skid", Vector3.new(0.3, 0.3, 2.8), at(x, -2.15, 0), a, metal)
	end
	b.add("Back", Vector3.new(2.8, 1.6, 0.3), at(0, 3, 1.45), c, m)
	b.add("Basket", Vector3.new(2.6, 0.2, 2.6), at(0, -1.6, 0), a, metal)
end

STYLES.bench = function(b, c, a, m)
	local wood = Enum.Material.WoodPlanks
	legs4(b, Color3.fromRGB(140, 95, 60), wood)
	for i = 0, 3 do
		b.add("Plank", Vector3.new(3.6, 0.5, 0.3), at(0, 1.4 + i * 0.75, 1.35), (i % 2 == 0) and c or a, m)
	end
	for _, x in ipairs({ -1.4, 1.4 }) do
		b.add("Post", Vector3.new(0.35, 3.6, 0.35), at(x, 2, 1.55), Color3.fromRGB(140, 95, 60), wood)
	end
end

STYLES.beanbag = function(b, c, a, m)
	b.add("Body", Vector3.new(4.6, 3, 4.6), at(0, -1, 0), c, m, "ball")
	b.add("Back", Vector3.new(4.4, 4.4, 2.6), at(0, 1.4, 1.5, -15), c, m, "ball")
	b.add("Seam", Vector3.new(0.3, 4.7, 4.7), at(0, -1, 0, 0, 0, 90), a, m, "cyl")
end

STYLES.gamer = function(b, c, a, m)
	local dark = a
	b.add("Pole", Vector3.new(0.5, 1.6, 0.5), at(0, -1.2, 0), dark, Enum.Material.Metal)
	for i = 0, 4 do
		local r = math.rad(i * 72)
		b.add("Arm", Vector3.new(0.35, 0.3, 1.6), CFrame.new(math.sin(r) * 0.8, -2, math.cos(r) * 0.8) * CFrame.Angles(0, r, 0), dark, Enum.Material.Metal)
		b.add("Wheel", Vector3.new(0.4, 0.4, 0.4), at(math.sin(r) * 1.55, -2.1, math.cos(r) * 1.55), Color3.fromRGB(20, 20, 20), nil, "ball")
	end
	b.add("Back", Vector3.new(2.8, 4.8, 0.6), at(0, 2.8, 1.45, -6), dark, Enum.Material.Fabric)
	b.add("Stripe", Vector3.new(0.5, 4.6, 0.1), at(-0.75, 2.8, 1.1, -6), c, m)
	b.add("Stripe", Vector3.new(0.5, 4.6, 0.1), at(0.75, 2.8, 1.1, -6), c, m)
	b.add("WingL", Vector3.new(0.5, 3.6, 0.8), at(-1.55, 2.4, 1.3, -6, -20), c, m)
	b.add("WingR", Vector3.new(0.5, 3.6, 0.8), at(1.55, 2.4, 1.3, -6, 20), c, m)
	b.add("Head", Vector3.new(1.6, 0.8, 0.5), at(0, 4.9, 1.1, -6), c, m)
	b.add("Pillow", Vector3.new(1.4, 0.9, 0.5), at(0, 1.4, 1.05), c, Enum.Material.Fabric)
	armrests(b, dark, Enum.Material.Metal, 1.3)
end

STYLES.beach = function(b, c, a, m)
	local wood = Color3.fromRGB(200, 150, 90)
	for _, x in ipairs({ -1.5, 1.5 }) do
		b.add("FrameA", Vector3.new(0.3, 3, 0.3), at(x, -0.9, -0.2, 35), wood, Enum.Material.Wood)
		b.add("FrameB", Vector3.new(0.3, 5.2, 0.3), at(x, 1.2, 0.6, -30), wood, Enum.Material.Wood)
	end
	for i = 0, 5 do
		b.add("Stripe", Vector3.new(2.8, 0.75, 0.15), at(0, 0.8 + i * 0.72, 0.7 + i * 0.42, -30), (i % 2 == 0) and c or a, m)
	end
	b.add("Umbrella", Vector3.new(0.3, 7, 7), at(0, 6, 1.5, 0, 0, 90), c, Enum.Material.Fabric, "cyl")
	b.add("UmbrellaPole", Vector3.new(0.25, 6, 0.25), at(1.9, 3, 1.5), wood, Enum.Material.Wood)
end

STYLES.candy = function(b, c, a, m)
	for _, x in ipairs({ -1.2, 1.2 }) do
		for _, z in ipairs({ -1.2, 1.2 }) do
			for k = 0, 3 do
				b.add("Cane", Vector3.new(0.45, 0.45, 0.45), at(x, -0.6 - k * 0.45, z), (k % 2 == 0) and c or a, nil, "cyl")
			end
		end
	end
	b.add("Stick", Vector3.new(0.4, 2, 0.4), at(0, 1.4, 1.4), a, m)
	local colors = { c, a, c, a, c }
	for i, col in ipairs(colors) do
		b.add("Lolly", Vector3.new(0.3, 4.4 - i * 0.7, 4.4 - i * 0.7), at(0, 3.7, 1.4 - i * 0.05, 0, 90, 0), col, Enum.Material.SmoothPlastic, "cyl")
	end
	for i = 1, 3 do
		b.add("Puff", Vector3.new(1.2, 1.2, 1.2), at(-1.6 + i * 0.8, 6, 1.4), Color3.fromRGB(255, 200, 230), Enum.Material.Fabric, "ball")
	end
end

STYLES.jungle = function(b, c, a, m)
	for _, x in ipairs({ -1.2, 1.2 }) do
		for _, z in ipairs({ -1.2, 1.2 }) do
			b.add("Log", Vector3.new(1.8, 0.6, 0.6), at(x, -1.3, z, 0, 0, 90), a, Enum.Material.Wood, "cyl")
		end
	end
	b.add("BackLog", Vector3.new(3.6, 0.7, 0.7), at(0, 1, 1.4), a, Enum.Material.Wood, "cyl")
	for i = -2, 2 do
		b.add("Leaf", Vector3.new(0.2, 4.2, 1.4), at(i * 0.65, 3.2, 1.5, -10, 0, i * 12), c, Enum.Material.Grass)
	end
	b.add("Flower", Vector3.new(0.8, 0.8, 0.8), at(-1.2, 4.6, 1.3), Color3.fromRGB(255, 90, 120), nil, "ball")
	b.add("Flower", Vector3.new(0.6, 0.6, 0.6), at(1.3, 4.1, 1.3), Color3.fromRGB(255, 210, 60), nil, "ball")
end

STYLES.cat = function(b, c, a, m)
	local white = Color3.fromRGB(250, 250, 250)
	for _, x in ipairs({ -1.2, 1.2 }) do
		for _, z in ipairs({ -1.2, 1.2 }) do
			b.add("Leg", Vector3.new(0.55, 1.6, 0.55), at(x, -1.2, z), c, m)
			b.add("Paw", Vector3.new(0.8, 0.6, 0.9), at(x, -2, z - 0.1), white, m, "ball")
			b.add("Bean", Vector3.new(0.3, 0.3, 0.3), at(x, -2, z - 0.5), a, m, "ball")
		end
	end
	b.add("Back", Vector3.new(3, 4, 0.6), at(0, 2.4, 1.3), c, m)
	b.add("Apron", Vector3.new(2, 2.4, 0.2), at(0, 2.2, 0.95), white, m)
	b.add("EarL", Vector3.new(0.5, 1.4, 1), at(-1, 4.9, 1.3, 0, 90, 0), c, m, "wedge")
	b.add("EarR", Vector3.new(0.5, 1.4, 1), at(1, 4.9, 1.3, 0, 90, 0), c, m, "wedge")
	b.add("EarInL", Vector3.new(0.3, 0.9, 0.6), at(-1, 4.75, 1.0, 0, 90, 0), a, m, "wedge")
	b.add("EarInR", Vector3.new(0.3, 0.9, 0.6), at(1, 4.75, 1.0, 0, 90, 0), a, m, "wedge")
	b.add("BowL", Vector3.new(0.9, 0.7, 0.3), at(-0.45, 4.3, 0.9, 0, 0, 20), a, m, "ball")
	b.add("BowR", Vector3.new(0.9, 0.7, 0.3), at(0.45, 4.3, 0.9, 0, 0, -20), a, m, "ball")
	b.add("BowKnot", Vector3.new(0.35, 0.35, 0.35), at(0, 4.3, 0.85), a, m, "ball")
	for i = 1, 6 do
		b.add("Tail", Vector3.new(0.55, 0.55, 0.55), at(1.3 + i * 0.15, 0.2 + i * 0.55, 1.9 + math.sin(i) * 0.4), (i == 6) and white or c, m, "ball")
	end
end

STYLES.bubble = function(b, c, a, m)
	b.add("Stand", Vector3.new(0.5, 1.6, 0.5), at(0, -1.3, 0), Color3.fromRGB(230, 230, 240), Enum.Material.Metal)
	b.add("Foot", Vector3.new(0.3, 2.6, 2.6), at(0, -2.1, 0, 0, 0, 90), Color3.fromRGB(230, 230, 240), Enum.Material.Metal, "cyl")
	local shell = b.add("Shell", Vector3.new(5.6, 5.6, 5.6), at(0, 1.6, 0.9), c, Enum.Material.Glass, "ball")
	shell.Transparency = 0.55
	b.add("Pad", Vector3.new(2.8, 3, 0.4), at(0, 2, 1.8), a, Enum.Material.Fabric)
end

STYLES.throne = function(b, c, a, m)
	b.add("Step", Vector3.new(4.4, 0.6, 4.4), at(0, -1.9, 0.2), a, m)
	b.add("Base", Vector3.new(3.2, 1.4, 3.2), at(0, -0.9, 0.1), c, m)
	b.add("Back", Vector3.new(3.4, 6, 0.8), at(0, 3, 1.5), c, m)
	b.add("Trim", Vector3.new(3.8, 0.4, 1), at(0, 5.9, 1.5), a, m)
	b.add("Arch", Vector3.new(0.8, 3.4, 3.4), at(0, 6, 1.5, 0, 90, 90), c, m, "cyl")
	for i, x in ipairs({ -1.4, 0, 1.4 }) do
		local h = (i == 2) and 2 or 1.3
		b.add("Spike", Vector3.new(0.5, h, 0.5), at(x, 7.3 + h / 2 - 0.6, 1.5), a, m)
		b.add("Gem", Vector3.new(0.6, 0.6, 0.6), at(x, 7.3 + h - 0.4, 1.5), a, Enum.Material.Neon, "ball")
	end
	b.add("BigGem", Vector3.new(0.9, 0.9, 0.9), at(0, 4.2, 1.05), a, Enum.Material.Neon, "ball")
	armrests(b, a, m, 1.4)
	for _, x in ipairs({ -1.55, 1.55 }) do
		b.add("ArmBall", Vector3.new(0.8, 0.8, 0.8), at(x, 1.4, -1.4), a, m, "ball")
	end
end

STYLES.cloud = function(b, c, a, m)
	local soft = Enum.Material.SmoothPlastic
	for i = 0, 7 do
		local r = math.rad(i * 45)
		b.add("Puff", Vector3.new(2, 1.8, 2), at(math.cos(r) * 1.4, -1 + (i % 2) * 0.3, math.sin(r) * 1.4), c, soft, "ball")
	end
	for i = -2, 2 do
		b.add("BackPuff", Vector3.new(2.2, 2.2, 2), at(i * 0.8, 2.2 + (2 - math.abs(i)) * 0.7, 1.5), c, soft, "ball")
	end
	b.add("Halo", Vector3.new(0.25, 2.6, 2.6), at(0, 5.6, 1.5, 0, 90, 0), a, Enum.Material.Neon, "cyl")
end

STYLES.crystal = function(b, c, a, m)
	b.add("Base", Vector3.new(3, 1.6, 3), at(0, -1.2, 0, 0, 45, 0), c, m)
	for i = -2, 2 do
		local h = 4.5 - math.abs(i) * 0.9
		local shard = b.add("Shard", Vector3.new(0.7, h, 0.7), at(i * 0.6, 1.2 + h / 2, 1.4, 0, 45, i * 8), (i % 2 == 0) and c or a, m)
		shard.Transparency = 0.15
	end
	for _, x in ipairs({ -1.6, 1.6 }) do
		b.add("Side", Vector3.new(0.6, 1.8, 0.6), at(x, 0.9, -0.5, 0, 45, x * 6), a, m)
	end
end

STYLES.samurai = function(b, c, a, m)
	local lacquer = Enum.Material.SmoothPlastic
	legs4(b, c, lacquer, 0.5)
	b.add("Back", Vector3.new(3, 4.6, 0.5), at(0, 2.6, 1.4), c, lacquer)
	b.add("Panel", Vector3.new(2.4, 3.6, 0.1), at(0, 2.6, 1.13), Color3.fromRGB(235, 225, 200), Enum.Material.Fabric)
	b.add("Sun", Vector3.new(0.12, 1.6, 1.6), at(0, 3.1, 1.06, 0, 90, 0), a, lacquer, "cyl")
	b.add("Roof", Vector3.new(4.2, 0.4, 1), at(0, 5.1, 1.4), c, lacquer)
	b.add("RoofTipL", Vector3.new(0.6, 0.5, 1), at(-2.2, 5.3, 1.4, 0, 0, 25), c, lacquer)
	b.add("RoofTipR", Vector3.new(0.6, 0.5, 1), at(2.2, 5.3, 1.4, 0, 0, -25), c, lacquer)
	for _, side in ipairs({ -1, 1 }) do
		b.add("Blade", Vector3.new(0.12, 4.6, 0.3), at(side * 0.3, 2.8, 1.85, 0, 0, side * 35), Color3.fromRGB(220, 225, 235), Enum.Material.Metal)
		b.add("Hilt", Vector3.new(0.25, 1.2, 0.35), at(side * 1.7, 4.6, 1.85, 0, 0, side * 35), a, Enum.Material.Fabric)
	end
	armrests(b, c, lacquer, 1.3)
	b.add("Cord", Vector3.new(3.1, 0.2, 0.2), at(0, 0.5, 1.15), a, Enum.Material.Fabric)
end

STYLES.galaxy = function(b, c, a, m)
	STYLES.throne(b, c, Color3.fromRGB(150, 110, 255), Enum.Material.SmoothPlastic)
	for i = 0, 15 do
		local r = math.rad(i * 22.5)
		b.add("Ring", Vector3.new(0.35, 0.35, 0.35), at(math.cos(r) * 3, 4 + math.sin(r) * 0.6, 1.5 + math.sin(r) * 2.2), a, Enum.Material.Neon, "ball")
	end
	b.add("Planet", Vector3.new(1.2, 1.2, 1.2), at(-2.4, 6.4, 1.5), Color3.fromRGB(255, 150, 60), Enum.Material.SmoothPlastic, "ball")
	b.add("Moon", Vector3.new(0.7, 0.7, 0.7), at(2.3, 7, 1.6), Color3.fromRGB(200, 220, 255), Enum.Material.SmoothPlastic, "ball")
end

STYLES.lightning = function(b, c, a, m)
	legs4(b, a, Enum.Material.Metal, 0.45)
	b.add("Back", Vector3.new(3, 4.4, 0.5), at(0, 2.5, 1.5), a, Enum.Material.Metal)
	b.add("Bolt1", Vector3.new(0.9, 2.2, 0.3), at(0.4, 3.9, 1.15, 0, 0, -25), c, Enum.Material.Neon)
	b.add("Bolt2", Vector3.new(2, 0.6, 0.3), at(0, 2.9, 1.15), c, Enum.Material.Neon)
	b.add("Bolt3", Vector3.new(0.9, 2.2, 0.3), at(-0.35, 1.9, 1.15, 0, 0, -25), c, Enum.Material.Neon)
	for _, x in ipairs({ -1.7, 1.7 }) do
		b.add("Rod", Vector3.new(0.3, 2.4, 0.3), at(x, 5.2, 1.5), c, Enum.Material.Metal)
		b.add("RodTip", Vector3.new(0.6, 0.6, 0.6), at(x, 6.5, 1.5), c, Enum.Material.Neon, "ball")
	end
	armrests(b, a, Enum.Material.Metal, 1.2)
end

STYLES.fireice = function(b, c, a, m)
	local fire, ice = c, a
	for _, x in ipairs({ -1.2, 1.2 }) do
		for _, z in ipairs({ -1.2, 1.2 }) do
			b.add("Leg", Vector3.new(0.5, 1.8, 0.5), at(x, -1.3, z), x < 0 and ice or fire, x < 0 and Enum.Material.Ice or Enum.Material.SmoothPlastic)
		end
	end
	b.add("BackIce", Vector3.new(1.5, 5, 0.7), at(-0.75, 2.8, 1.45), ice, Enum.Material.Ice)
	b.add("BackFire", Vector3.new(1.5, 5, 0.7), at(0.75, 2.8, 1.45), fire, Enum.Material.SmoothPlastic)
	for i = 0, 2 do
		b.add("IceSpike", Vector3.new(0.5, 1.4 - i * 0.3, 0.5), at(-1.3 + i * 0.4, 5.7 - i * 0.15, 1.45, 0, 45, 10), Color3.fromRGB(220, 245, 255), Enum.Material.Ice)
		b.add("Flame", Vector3.new(0.6, 1.5 - i * 0.3, 0.6), at(1.3 - i * 0.4, 5.75 - i * 0.15, 1.45, 0, 45, -10), Color3.fromRGB(255, 200, 40), Enum.Material.Neon)
	end
	b.add("ArmIce", Vector3.new(0.5, 0.4, 2.8), at(-1.6, 1.3, 0), ice, Enum.Material.Ice)
	b.add("ArmFire", Vector3.new(0.5, 0.4, 2.8), at(1.6, 1.3, 0), fire, Enum.Material.SmoothPlastic)
end

STYLES.brain = function(b, c, a, m)
	b.add("Base", Vector3.new(3.4, 1.6, 3.4), at(0, -1.2, 0), Color3.fromRGB(250, 250, 255), Enum.Material.Marble)
	local spots = {
		{ -0.8, 2.6 }, { -1.4, 3.4 }, { -0.7, 4.2 }, { -1.2, 5 }, { -0.4, 5.4 },
		{ 0.8, 2.6 }, { 1.4, 3.4 }, { 0.7, 4.2 }, { 1.2, 5 }, { 0.4, 5.4 },
		{ -1.6, 2.2 }, { 1.6, 2.2 },
	}
	for i, p in ipairs(spots) do
		b.add("Lobe", Vector3.new(1.6, 1.4, 1.4), at(p[1], p[2], 1.6 + (i % 2) * 0.2), c, Enum.Material.SmoothPlastic, "ball")
	end
	b.add("Split", Vector3.new(0.15, 3.6, 1.2), at(0, 4, 1.1), Color3.fromRGB(200, 90, 150), Enum.Material.SmoothPlastic)
	b.add("Crown", Vector3.new(2, 0.6, 1.4), at(0, 6.4, 1.6), a, Enum.Material.Foil)
	for _, x in ipairs({ -0.7, 0, 0.7 }) do
		b.add("CrownTip", Vector3.new(0.4, 0.8, 0.4), at(x, 7, 1.6), a, Enum.Material.Foil)
		b.add("CrownGem", Vector3.new(0.35, 0.35, 0.35), at(x, 7.5, 1.6), Color3.fromRGB(120, 220, 255), Enum.Material.Neon, "ball")
	end
	armrests(b, Color3.fromRGB(250, 250, 255), Enum.Material.Marble, 1.4)
end

local RAINBOW = {
	Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 160, 40), Color3.fromRGB(255, 230, 50),
	Color3.fromRGB(80, 220, 90), Color3.fromRGB(60, 150, 255), Color3.fromRGB(160, 80, 255),
}
STYLES.rainbow = function(b, c, a, m)
	legs4(b, Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, 0.5)
	for i, col in ipairs(RAINBOW) do
		local d = 7.2 - (i - 1) * 0.9
		b.add("Arc", Vector3.new(0.3, d, d), at(0, 1.4, 1.5 + i * 0.03, 0, 90, 0), col, Enum.Material.Neon, "cyl")
	end
	b.add("Inner", Vector3.new(0.4, 1.8, 1.8), at(0, 1.4, 1.75, 0, 90, 0), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, "cyl")
	for _, x in ipairs({ -3, 3 }) do
		for k = 0, 2 do
			b.add("Cloud", Vector3.new(1.6, 1.4, 1.4), at(x + (k - 1) * 0.6, 1.2 + (k % 2) * 0.5, 1.5), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, "ball")
		end
	end
end

STYLES.shadow = function(b, c, a, m)
	STYLES.throne(b, c, a, Enum.Material.SmoothPlastic)
	for _, x in ipairs({ -0.55, 0.55 }) do
		b.add("Eye", Vector3.new(0.6, 0.3, 0.2), at(x, 4.8, 1.05, 0, 0, x * -20), a, Enum.Material.Neon)
	end
	for i = 0, 3 do
		b.add("Horn", Vector3.new(0.4, 1.8, 0.4), at(-2 + i * (4 / 3), 6.4, 1.5, 0, 0, (i < 2) and 25 or -25), c, Enum.Material.SmoothPlastic)
	end
end

---------------------------------------------------------------------------
-- Efeitos
---------------------------------------------------------------------------
local function emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightEmission = 1
	e.Lifetime = NumberRange.new(1, 2)
	e.SpreadAngle = Vector2.new(180, 180)
	e.Texture = SPARKLE_TEX
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Parent = parent
	return e
end

local function size(a, b2)
	return NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, b2 or 0) })
end

local function addEffect(model, anchor, item, s)
	local a = rgb(item.accent or item.color)
	local effect = item.effect
	if effect == "sparkle" then
		emitter(anchor, { Color = ColorSequence.new(Color3.new(1, 1, 1), a), Rate = 10, Speed = NumberRange.new(1, 2), Size = size(0.5 * s) })
	elseif effect == "fire" then
		local f = Instance.new("Fire")
		f.Color = Color3.fromRGB(255, 120, 20)
		f.SecondaryColor = Color3.fromRGB(255, 220, 60)
		f.Size = 5 * s
		f.Heat = 8
		f.Parent = anchor
		emitter(anchor, { Texture = FIRE_TEX, Color = ColorSequence.new(Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 50, 0)), Rate = 20,
			Speed = NumberRange.new(2, 4), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(25, 25), Size = size(1.2 * s) })
	elseif effect == "ice" then
		emitter(anchor, { Color = ColorSequence.new(Color3.fromRGB(200, 240, 255), Color3.fromRGB(120, 200, 255)), Rate = 14, Speed = NumberRange.new(0.5, 1.5),
			Acceleration = Vector3.new(0, -2, 0), Size = size(0.5 * s) })
		emitter(anchor, { Texture = SMOKE_TEX, Color = ColorSequence.new(Color3.fromRGB(220, 245, 255)), Transparency = NumberSequence.new(0.6, 1), Rate = 4,
			Speed = NumberRange.new(0.3, 0.8), Size = size(2 * s, 3 * s), LightEmission = 0.3 })
	elseif effect == "fireice" then
		local left = anchor:Clone()
		left.Name = "FxLeft"
		left.CFrame = anchor.CFrame * CFrame.new(-1 * s, 0, 0)
		left.Parent = model
		local right = anchor
		right.CFrame = anchor.CFrame * CFrame.new(1 * s, 0, 0)
		emitter(left, { Color = ColorSequence.new(Color3.fromRGB(200, 240, 255), Color3.fromRGB(80, 180, 255)), Rate = 16, Speed = NumberRange.new(0.5, 2),
			EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(30, 30), Size = size(0.6 * s) })
		emitter(right, { Texture = FIRE_TEX, Color = ColorSequence.new(Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 60, 0)), Rate = 20,
			Speed = NumberRange.new(2, 4), EmissionDirection = Enum.NormalId.Top, SpreadAngle = Vector2.new(20, 20), Size = size(1 * s) })
	elseif effect == "lightning" then
		emitter(anchor, { Color = ColorSequence.new(Color3.fromRGB(255, 255, 160), Color3.fromRGB(255, 230, 40)), Rate = 30, Speed = NumberRange.new(6, 10),
			Lifetime = NumberRange.new(0.1, 0.25), Size = size(0.8 * s, 0.2 * s) })
		local l = Instance.new("PointLight")
		l.Color = Color3.fromRGB(255, 240, 120)
		l.Range = 14 * s
		l.Brightness = 3
		l.Parent = anchor
		flickerLights[l] = 3
	elseif effect == "shadow" then
		local f = Instance.new("Fire")
		f.Color = Color3.fromRGB(150, 40, 255)
		f.SecondaryColor = Color3.fromRGB(20, 0, 40)
		f.Size = 6 * s
		f.Heat = 6
		f.Parent = anchor
		emitter(anchor, { Texture = SMOKE_TEX, Color = ColorSequence.new(Color3.fromRGB(80, 0, 140), Color3.fromRGB(10, 0, 20)), Transparency = NumberSequence.new(0.3, 1),
			Rate = 8, Speed = NumberRange.new(0.5, 1.5), Size = size(2 * s, 4 * s), LightEmission = 0.2 })
	elseif effect == "stars" then
		emitter(anchor, { Color = ColorSequence.new(a, Color3.new(1, 1, 1)), Rate = 14, Speed = NumberRange.new(0.5, 1.5), Lifetime = NumberRange.new(2, 3), Size = size(0.7 * s) })
	elseif effect == "rainbow" then
		emitter(anchor, { Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, RAINBOW[1]), ColorSequenceKeypoint.new(0.33, RAINBOW[3]),
			ColorSequenceKeypoint.new(0.66, RAINBOW[5]), ColorSequenceKeypoint.new(1, RAINBOW[6]) }),
			Rate = 18, Speed = NumberRange.new(1, 3), Size = size(0.7 * s) })
	elseif effect == "hearts" then
		emitter(anchor, { Color = ColorSequence.new(Color3.fromRGB(255, 120, 180)), Rate = 4, Speed = NumberRange.new(0.5, 1), Acceleration = Vector3.new(0, 1, 0),
			Lifetime = NumberRange.new(2, 3), Size = size(0.6 * s) })
	elseif effect == "leaves" then
		emitter(anchor, { Color = ColorSequence.new(Color3.fromRGB(90, 200, 70)), Rate = 4, Speed = NumberRange.new(0.3, 0.8), Acceleration = Vector3.new(0, -1, 0),
			LightEmission = 0, Size = size(0.5 * s, 0.3 * s), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90) })
	elseif effect == "bubbles" then
		emitter(anchor, { Color = ColorSequence.new(Color3.fromRGB(200, 240, 255)), Transparency = NumberSequence.new(0.3, 1), Rate = 6, Speed = NumberRange.new(1, 2),
			Acceleration = Vector3.new(0, 2, 0), LightEmission = 0.4, Size = size(0.6 * s, 0.8 * s) })
	elseif effect == "petals" then
		emitter(anchor, { Color = ColorSequence.new(Color3.fromRGB(255, 180, 200)), Rate = 6, Speed = NumberRange.new(0.5, 1), Acceleration = Vector3.new(0.5, -1, 0),
			LightEmission = 0, Size = size(0.4 * s, 0.3 * s), Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-120, 120), Lifetime = NumberRange.new(2, 3) })
	end
	if effect and effect ~= "lightning" and effect ~= "leaves" and effect ~= "petals" then
		local l = Instance.new("PointLight")
		l.Color = (effect == "shadow") and Color3.fromRGB(170, 60, 255) or a
		l.Range = 10 * s
		l.Brightness = 1.2
		l.Parent = anchor
	end
	if effect == "rainbow" then
		for _, p in ipairs(model:GetChildren()) do
			if p.Name == "Arc" then
				rainbowParts[p] = (#RAINBOW - tonumber(p:GetAttribute("i") or 0)) / #RAINBOW
			end
		end
	end
end

--[[
	Monta o modelo de uma cadeira.
	item: entrada de Chairs.ITEMS (ou ChairBuilder.DEFAULT)
	cf: CFrame do centro do assento
	scale: tamanho (1 = mesa)
	opts.cushion: cria o assento como enfeite (vitrine). Nas mesas o assento é a própria Seat.
]]
function ChairBuilder.build(item, cf, scale, parent, opts)
	item = item or ChairBuilder.DEFAULT
	opts = opts or {}
	local s = scale or 1
	local model = Instance.new("Model")
	model.Name = "ChairDeco"
	local b = builder(model, cf, s)
	local c = rgb(item.color)
	local a = rgb(item.accent or item.color)
	local m = mat(item.material)
	if opts.cushion then
		cushion(b, c, m)
	end
	local style = STYLES[item.style or "wood"] or STYLES.wood
	style(b, c, a, m)
	if item.style == "rainbow" then
		local i = 0
		for _, p in ipairs(model:GetChildren()) do
			if p.Name == "Arc" then
				i += 1
				p:SetAttribute("i", i)
			end
		end
	end
	if item.effect then
		local anchor = Instance.new("Part")
		anchor.Name = "FxAnchor"
		anchor.Anchored = true
		anchor.CanCollide = false
		anchor.CanQuery = false
		anchor.CanTouch = false
		anchor.Transparency = 1
		anchor.Size = Vector3.new(2, 2, 2) * s
		anchor.CFrame = cf * CFrame.new(0, 2.5 * s, 1.2 * s)
		anchor.Parent = model
		addEffect(model, anchor, item, s)
	end
	model.Parent = parent
	return model
end

-- Cor e material do assento (a Seat) para combinar com a cadeira
function ChairBuilder.paintSeat(seat, item)
	item = item or ChairBuilder.DEFAULT
	seat.Color = rgb(item.color)
	seat.Material = mat(item.material, Enum.Material.SmoothPlastic)
	if item.style == "beanbag" or item.style == "cloud" or item.style == "bubble" then
		seat.Transparency = 1
	else
		seat.Transparency = 0
	end
end

-- animação do arco-íris e dos raios
task.spawn(function()
	local t = 0
	while true do
		task.wait(0.1)
		t += 0.1
		for p, offset in pairs(rainbowParts) do
			if p.Parent then
				p.Color = Color3.fromHSV((t * 0.15 + offset) % 1, 0.75, 1)
			else
				rainbowParts[p] = nil
			end
		end
		for l, base in pairs(flickerLights) do
			if l.Parent then
				l.Brightness = (math.random() < 0.25) and base * 2.5 or base * 0.4
			else
				flickerLights[l] = nil
			end
		end
	end
end)

return ChairBuilder
