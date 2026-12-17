-- Cadeiras: catálogo com raridade, Máquina de Cadeiras (gacha só com moedas do jogo,
-- chances sempre visíveis) e a Loja da Hora (4 cadeiras que mudam a cada hora).
-- Puro Lua: dá para testar fora do Roblox.

local Chairs = {}

Chairs.RARITIES = {
	{ id = "common", chance = 55, color = { 180, 185, 195 }, refund = 40, shopPrice = 300 },
	{ id = "rare", chance = 28, color = { 70, 150, 255 }, refund = 100, shopPrice = 900 },
	{ id = "epic", chance = 12, color = { 180, 80, 255 }, refund = 250, shopPrice = 2500 },
	{ id = "legendary", chance = 4, color = { 255, 190, 40 }, refund = 700, shopPrice = 7500 },
	{ id = "mythic", chance = 1, color = { 255, 70, 140 }, refund = 2000, shopPrice = 22000 },
}
Chairs.RARITY_BY_ID = {}
for i, r in ipairs(Chairs.RARITIES) do
	r.order = i
	Chairs.RARITY_BY_ID[r.id] = r
end

-- Preço da máquina (só moedas ganhas jogando; nada de Robux no sorteio).
Chairs.SPIN_COST = 250
Chairs.SPIN10_COST = 2250
-- Garantias ("pity"): sem sorte por muito tempo, a máquina garante algo melhor.
Chairs.PITY_EPIC = 10 -- 10ª tiragem sem Épico ou melhor = Épico garantido
Chairs.PITY_LEGENDARY = 60 -- 60ª sem Lendário ou melhor = Lendário garantido

-- style = modelo 3D montado por ChairBuilder (servidor); color/accent = cores; material = material do Roblox;
-- effect = partículas ("sparkle", "fire", "ice", "fireice", "lightning", "shadow", "stars", "rainbow", "hearts", "leaves", "bubbles")
-- Todas são criações originais do jogo (nada de personagens ou marcas de outros jogos/animes).
Chairs.ITEMS = {
	-- Comuns
	{ id = "chair_stool", rarity = "common", style = "stool", color = { 190, 130, 80 }, accent = { 120, 80, 50 }, name = { pt = "Banquinho de Madeira", en = "Wooden Stool", es = "Banquito de Madera" } },
	{ id = "chair_plastic", rarity = "common", style = "plastic", color = { 245, 245, 245 }, accent = { 210, 210, 215 }, name = { pt = "Cadeira de Plástico", en = "Plastic Chair", es = "Silla de Plástico" } },
	{ id = "chair_school", rarity = "common", style = "school", color = { 60, 120, 220 }, accent = { 170, 175, 185 }, name = { pt = "Cadeira Escolar", en = "School Chair", es = "Silla Escolar" } },
	{ id = "chair_beanbag", rarity = "common", style = "beanbag", color = { 255, 150, 60 }, accent = { 230, 110, 30 }, material = "Fabric", name = { pt = "Pufe Laranja", en = "Orange Beanbag", es = "Puf Naranja" } },
	{ id = "chair_mint", rarity = "common", style = "wood", color = { 120, 225, 175 }, accent = { 70, 170, 125 }, name = { pt = "Cadeira Menta", en = "Mint Chair", es = "Silla Menta" } },
	{ id = "chair_picnic", rarity = "common", style = "bench", color = { 220, 60, 60 }, accent = { 255, 255, 255 }, name = { pt = "Banco de Piquenique", en = "Picnic Bench", es = "Banco de Picnic" } },

	-- Raras
	{ id = "chair_gamer", rarity = "rare", style = "gamer", color = { 230, 40, 60 }, accent = { 30, 30, 36 }, name = { pt = "Cadeira Gamer", en = "Gamer Chair", es = "Silla Gamer" } },
	{ id = "chair_beach", rarity = "rare", style = "beach", color = { 60, 200, 230 }, accent = { 255, 255, 255 }, material = "Fabric", name = { pt = "Cadeira de Praia", en = "Beach Chair", es = "Silla de Playa" } },
	{ id = "chair_candy", rarity = "rare", style = "candy", color = { 255, 150, 210 }, accent = { 255, 255, 255 }, effect = "hearts", name = { pt = "Cadeira Algodão-Doce", en = "Cotton Candy Chair", es = "Silla Algodón de Azúcar" } },
	{ id = "chair_jungle", rarity = "rare", style = "jungle", color = { 70, 160, 60 }, accent = { 120, 80, 40 }, effect = "leaves", name = { pt = "Cadeira da Selva", en = "Jungle Chair", es = "Silla de la Selva" } },
	{ id = "chair_kitty", rarity = "rare", style = "cat", color = { 40, 40, 55 }, accent = { 255, 170, 210 }, effect = "hearts", name = { pt = "Cadeira Gatinha", en = "Kitty Chair", es = "Silla Gatita" } },
	{ id = "chair_bubble", rarity = "rare", style = "bubble", color = { 120, 200, 255 }, accent = { 255, 255, 255 }, material = "Glass", effect = "bubbles", name = { pt = "Poltrona Bolha", en = "Bubble Armchair", es = "Sillón Burbuja" } },

	-- Épicas
	{ id = "chair_ice", rarity = "epic", style = "throne", color = { 160, 220, 255 }, accent = { 230, 250, 255 }, material = "Ice", effect = "ice", name = { pt = "Trono de Gelo", en = "Ice Throne", es = "Trono de Hielo" } },
	{ id = "chair_cloud", rarity = "epic", style = "cloud", color = { 250, 250, 255 }, accent = { 255, 230, 120 }, effect = "sparkle", name = { pt = "Cadeira de Nuvem", en = "Cloud Chair", es = "Silla de Nube" } },
	{ id = "chair_crystal", rarity = "epic", style = "crystal", color = { 200, 120, 255 }, accent = { 255, 200, 255 }, material = "Glass", effect = "sparkle", name = { pt = "Cadeira de Cristal", en = "Crystal Chair", es = "Silla de Cristal" } },
	{ id = "chair_neon", rarity = "epic", style = "gamer", color = { 0, 255, 200 }, accent = { 20, 20, 40 }, material = "Neon", effect = "sparkle", name = { pt = "Poltrona Neon", en = "Neon Armchair", es = "Sillón Neón" } },
	{ id = "chair_samurai", rarity = "epic", style = "samurai", color = { 40, 30, 30 }, accent = { 200, 30, 40 }, effect = "petals", name = { pt = "Cadeira Samurai", en = "Samurai Chair", es = "Silla Samurái" } },

	-- Lendárias
	{ id = "chair_lava", rarity = "legendary", style = "throne", color = { 60, 30, 30 }, accent = { 255, 90, 20 }, effect = "fire", name = { pt = "Trono de Lava", en = "Lava Throne", es = "Trono de Lava" } },
	{ id = "chair_gold", rarity = "legendary", style = "throne", color = { 255, 200, 40 }, accent = { 200, 30, 60 }, material = "Foil", effect = "sparkle", name = { pt = "Trono de Ouro", en = "Golden Throne", es = "Trono de Oro" } },
	{ id = "chair_galaxy", rarity = "legendary", style = "galaxy", color = { 70, 40, 160 }, accent = { 255, 255, 255 }, effect = "stars", name = { pt = "Cadeira Galáxia", en = "Galaxy Chair", es = "Silla Galaxia" } },
	{ id = "chair_lightning", rarity = "legendary", style = "lightning", color = { 255, 225, 40 }, accent = { 40, 50, 90 }, effect = "lightning", name = { pt = "Cadeira Relâmpago", en = "Lightning Chair", es = "Silla Relámpago" } },
	{ id = "chair_fireice", rarity = "legendary", style = "fireice", color = { 255, 80, 30 }, accent = { 120, 210, 255 }, effect = "fireice", name = { pt = "Cadeira de Gelo e Fogo", en = "Fire and Ice Chair", es = "Silla de Hielo y Fuego" } },

	-- Míticas
	{ id = "chair_brain", rarity = "mythic", style = "brain", color = { 255, 140, 200 }, accent = { 255, 220, 80 }, effect = "stars", name = { pt = "Trono do Cérebro Supremo", en = "Supreme Brain Throne", es = "Trono del Cerebro Supremo" } },
	{ id = "chair_rainbow", rarity = "mythic", style = "rainbow", color = { 255, 80, 80 }, accent = { 255, 255, 255 }, effect = "rainbow", name = { pt = "Trono Arco-Íris", en = "Rainbow Throne", es = "Trono Arcoíris" } },
	{ id = "chair_shadow", rarity = "mythic", style = "shadow", color = { 25, 15, 40 }, accent = { 170, 60, 255 }, effect = "shadow", name = { pt = "Trono das Sombras", en = "Shadow Throne", es = "Trono de las Sombras" } },
}
Chairs.BY_ID = {}
Chairs.BY_RARITY = {}
for _, item in ipairs(Chairs.ITEMS) do
	item.slot = "chair"
	Chairs.BY_ID[item.id] = item
	Chairs.BY_RARITY[item.rarity] = Chairs.BY_RARITY[item.rarity] or {}
	table.insert(Chairs.BY_RARITY[item.rarity], item)
end

-- Chances em % por raridade e por cadeira (para mostrar na máquina).
function Chairs.odds()
	local list = {}
	for _, r in ipairs(Chairs.RARITIES) do
		local count = #(Chairs.BY_RARITY[r.id] or {})
		table.insert(list, { rarity = r.id, chance = r.chance, perItem = count > 0 and r.chance / count or 0 })
	end
	return list
end

local function pickRarity(roll, minOrder)
	-- roll em [0,100); minOrder força uma raridade mínima (pity)
	local total = 0
	for _, r in ipairs(Chairs.RARITIES) do
		if r.order >= minOrder then
			total = total + r.chance
		end
	end
	local x = roll / 100 * total
	for _, r in ipairs(Chairs.RARITIES) do
		if r.order >= minOrder then
			x = x - r.chance
			if x < 0 then
				return r
			end
		end
	end
	return Chairs.RARITIES[#Chairs.RARITIES]
end

--[[
	Uma tiragem.
	pity: { sinceEpic = n, sinceLegendary = n } (é atualizado)
	rng: function(a, b) -> inteiro em [a, b]; nextNumber: function() -> [0,1)
	Retorna o item sorteado.
]]
function Chairs.roll(pity, nextNumber, randInt)
	pity.sinceEpic = (pity.sinceEpic or 0) + 1
	pity.sinceLegendary = (pity.sinceLegendary or 0) + 1
	local minOrder = 1
	if pity.sinceLegendary >= Chairs.PITY_LEGENDARY then
		minOrder = Chairs.RARITY_BY_ID.legendary.order
	elseif pity.sinceEpic >= Chairs.PITY_EPIC then
		minOrder = Chairs.RARITY_BY_ID.epic.order
	end
	local rarity = pickRarity(nextNumber() * 100, minOrder)
	if rarity.order >= Chairs.RARITY_BY_ID.epic.order then
		pity.sinceEpic = 0
	end
	if rarity.order >= Chairs.RARITY_BY_ID.legendary.order then
		pity.sinceLegendary = 0
	end
	local pool = Chairs.BY_RARITY[rarity.id]
	return pool[randInt(1, #pool)]
end

-- Loja da Hora: as mesmas 4 cadeiras para o mundo todo durante a hora (UTC).
-- Retorna lista de { id, price } e quantos segundos faltam para trocar.
function Chairs.hourlyShop(now)
	local hour = math.floor(now / 3600)
	local secondsLeft = (hour + 1) * 3600 - now
	-- gerador simples e determinístico (mesmo resultado em qualquer servidor)
	local state = (hour * 7919) % 2147483646 + 1
	local function nextNumber()
		state = (state * 16807) % 2147483647 -- Park-Miller: exato em double
		return state / 2147483647
	end
	nextNumber()
	local slots = { "common", "rare", "epic", nextNumber() < 0.15 and "mythic" or "legendary" }
	local offers = {}
	for _, rarityId in ipairs(slots) do
		local pool = Chairs.BY_RARITY[rarityId]
		local item = pool[math.floor(nextNumber() * #pool) + 1]
		-- 0 a 25% de desconto
		local discount = math.floor(nextNumber() * 6) * 5
		local base = Chairs.RARITY_BY_ID[rarityId].shopPrice
		table.insert(offers, { id = item.id, price = math.floor(base * (100 - discount) / 100), discount = discount })
	end
	return offers, secondsLeft
end

return Chairs
