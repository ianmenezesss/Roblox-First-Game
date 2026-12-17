-- Catálogo de cosméticos (comprados só com moedas ganhas jogando; sem sorteio).
-- slot: "title" (título acima da cabeça), "chair" (cor da cadeira quando senta),
--       "badge" (emblema que aparece ao lado das suas respostas).

local Cosmetics = {}

Cosmetics.ITEMS = {
	-- Títulos
	{ id = "title_thinker", slot = "title", price = 100, name = { pt = "Pensador", en = "Thinker", es = "Pensador" }, color = { 200, 200, 255 } },
	{ id = "title_curious", slot = "title", price = 300, name = { pt = "Curioso Nato", en = "Born Curious", es = "Curioso Nato" }, color = { 120, 220, 255 } },
	{ id = "title_walking_wiki", slot = "title", price = 800, name = { pt = "Enciclopédia Ambulante", en = "Walking Encyclopedia", es = "Enciclopedia Andante" }, color = { 120, 255, 160 } },
	{ id = "title_bright", slot = "title", price = 2000, name = { pt = "Mente Brilhante", en = "Bright Mind", es = "Mente Brillante" }, color = { 255, 210, 80 } },
	{ id = "title_nobody", slot = "title", price = 6000, name = { pt = "Ninguém Pensou Nisso", en = "Nobody Thought of That", es = "A Nadie se le Ocurrió" }, color = { 255, 110, 220 } },

	-- Cadeiras
	{ id = "chair_ocean", slot = "chair", price = 150, name = { pt = "Cadeira Oceano", en = "Ocean Chair", es = "Silla Océano" }, color = { 40, 120, 220 } },
	{ id = "chair_mint", slot = "chair", price = 300, name = { pt = "Cadeira Menta", en = "Mint Chair", es = "Silla Menta" }, color = { 110, 230, 170 } },
	{ id = "chair_candy", slot = "chair", price = 600, name = { pt = "Cadeira Algodão-Doce", en = "Cotton Candy Chair", es = "Silla Algodón de Azúcar" }, color = { 255, 150, 210 } },
	{ id = "chair_gold", slot = "chair", price = 2500, name = { pt = "Cadeira de Ouro", en = "Golden Chair", es = "Silla de Oro" }, color = { 255, 200, 40 }, material = "Foil" },
	{ id = "chair_lava", slot = "chair", price = 5000, name = { pt = "Cadeira de Lava", en = "Lava Chair", es = "Silla de Lava" }, color = { 255, 90, 20 }, material = "Neon" },
	{ id = "chair_galaxy", slot = "chair", price = 12000, name = { pt = "Cadeira Galáxia", en = "Galaxy Chair", es = "Silla Galaxia" }, color = { 120, 60, 255 }, material = "Neon" },

	-- Emblemas de resposta
	{ id = "badge_star", slot = "badge", price = 200, icon = "⭐", name = { pt = "Emblema Estrela", en = "Star Badge", es = "Insignia Estrella" } },
	{ id = "badge_bulb", slot = "badge", price = 500, icon = "💡", name = { pt = "Emblema Ideia", en = "Idea Badge", es = "Insignia Idea" } },
	{ id = "badge_fire", slot = "badge", price = 1200, icon = "🔥", name = { pt = "Emblema Fogo", en = "Fire Badge", es = "Insignia Fuego" } },
	{ id = "badge_gem", slot = "badge", price = 3000, icon = "💎", name = { pt = "Emblema Diamante", en = "Diamond Badge", es = "Insignia Diamante" } },
	{ id = "badge_crown", slot = "badge", price = 8000, icon = "👑", name = { pt = "Emblema Coroa", en = "Crown Badge", es = "Insignia Corona" } },
}

Cosmetics.BY_ID = {}
for _, item in ipairs(Cosmetics.ITEMS) do
	Cosmetics.BY_ID[item.id] = item
end

Cosmetics.SLOTS = { "title", "chair", "badge" }

-- Baú grátis
Cosmetics.CHEST_COOLDOWN = 4 * 60 * 60 -- 4 horas
Cosmetics.CHEST_MIN = 40
Cosmetics.CHEST_MAX = 120

-- Pergunta diária: moedas = pontos da resposta (sem penalidade de repetição)
Cosmetics.DAILY_MULTIPLIER = 1

return Cosmetics
