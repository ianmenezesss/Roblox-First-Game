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

-- color = cor da cadeira; material = material do Roblox; effect = partículas ("sparkle", "fire", "stars", "rainbow")
Chairs.ITEMS = {
	{ id = "chair_stool", rarity = "common", color = { 170, 120, 80 }, name = { pt = "Banquinho de Madeira", en = "Wooden Stool", es = "Banquito de Madera" } },
	{ id = "chair_plastic", rarity = "common", color = { 240, 240, 240 }, name = { pt = "Cadeira de Plástico", en = "Plastic Chair", es = "Silla de Plástico" } },
	{ id = "chair_school", rarity = "common", color = { 60, 110, 200 }, name = { pt = "Cadeira Escolar", en = "School Chair", es = "Silla Escolar" } },
	{ id = "chair_beanbag", rarity = "common", color = { 255, 150, 60 }, material = "Fabric", name = { pt = "Pufe Laranja", en = "Orange Beanbag", es = "Puf Naranja" } },
	{ id = "chair_mint", rarity = "common", color = { 110, 230, 170 }, name = { pt = "Cadeira Menta", en = "Mint Chair", es = "Silla Menta" } },

	{ id = "chair_gamer", rarity = "rare", color = { 230, 40, 60 }, name = { pt = "Cadeira Gamer", en = "Gamer Chair", es = "Silla Gamer" } },
	{ id = "chair_beach", rarity = "rare", color = { 60, 200, 230 }, material = "Fabric", name = { pt = "Cadeira de Praia", en = "Beach Chair", es = "Silla de Playa" } },
	{ id = "chair_candy", rarity = "rare", color = { 255, 150, 210 }, name = { pt = "Cadeira Algodão-Doce", en = "Cotton Candy Chair", es = "Silla Algodón de Azúcar" } },
	{ id = "chair_jungle", rarity = "rare", color = { 50, 150, 60 }, material = "Grass", name = { pt = "Cadeira da Selva", en = "Jungle Chair", es = "Silla de la Selva" } },

	{ id = "chair_ice", rarity = "epic", color = { 160, 220, 255 }, material = "Ice", effect = "sparkle", name = { pt = "Trono de Gelo", en = "Ice Throne", es = "Trono de Hielo" } },
	{ id = "chair_cloud", rarity = "epic", color = { 250, 250, 255 }, material = "SmoothPlastic", effect = "sparkle", name = { pt = "Cadeira de Nuvem", en = "Cloud Chair", es = "Silla de Nube" } },
	{ id = "chair_crystal", rarity = "epic", color = { 200, 120, 255 }, material = "Glass", effect = "sparkle", name = { pt = "Cadeira de Cristal", en = "Crystal Chair", es = "Silla de Cristal" } },
	{ id = "chair_neon", rarity = "epic", color = { 0, 255, 200 }, material = "Neon", name = { pt = "Poltrona Neon", en = "Neon Armchair", es = "Sillón Neón" } },

	{ id = "chair_lava", rarity = "legendary", color = { 255, 90, 20 }, material = "Neon", effect = "fire", name = { pt = "Trono de Lava", en = "Lava Throne", es = "Trono de Lava" } },
	{ id = "chair_gold", rarity = "legendary", color = { 255, 200, 40 }, material = "Foil", effect = "sparkle", name = { pt = "Trono de Ouro", en = "Golden Throne", es = "Trono de Oro" } },
	{ id = "chair_galaxy", rarity = "legendary", color = { 120, 60, 255 }, material = "Neon", effect = "stars", name = { pt = "Cadeira Galáxia", en = "Galaxy Chair", es = "Silla Galaxia" } },

	{ id = "chair_brain", rarity = "mythic", color = { 255, 120, 200 }, material = "Neon", effect = "stars", name = { pt = "Trono do Cérebro Supremo", en = "Supreme Brain Throne", es = "Trono del Cerebro Supremo" } },
	{ id = "chair_rainbow", rarity = "mythic", color = { 255, 0, 0 }, material = "Neon", effect = "rainbow", name = { pt = "Trono Arco-Íris", en = "Rainbow Throne", es = "Trono Arcoíris" } },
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
