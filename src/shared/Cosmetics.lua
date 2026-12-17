-- Catálogo de cosméticos (comprados só com moedas ganhas jogando; sem sorteio).
-- slot: "title" (título acima da cabeça) ou "badge" (emblema ao lado das suas respostas).
-- As cadeiras ficam em Chairs.lua (Máquina de Cadeiras e Loja da Hora).

local Cosmetics = {}

Cosmetics.ITEMS = {
	-- Títulos
	{ id = "title_thinker", slot = "title", price = 100, name = { pt = "Pensador", en = "Thinker", es = "Pensador" }, color = { 200, 200, 255 } },
	{ id = "title_curious", slot = "title", price = 300, name = { pt = "Curioso Nato", en = "Born Curious", es = "Curioso Nato" }, color = { 120, 220, 255 } },
	{ id = "title_walking_wiki", slot = "title", price = 800, name = { pt = "Enciclopédia Ambulante", en = "Walking Encyclopedia", es = "Enciclopedia Andante" }, color = { 120, 255, 160 } },
	{ id = "title_bright", slot = "title", price = 2000, name = { pt = "Mente Brilhante", en = "Bright Mind", es = "Mente Brillante" }, color = { 255, 210, 80 } },
	{ id = "title_nobody", slot = "title", price = 6000, name = { pt = "Ninguém Pensou Nisso", en = "Nobody Thought of That", es = "A Nadie se le Ocurrió" }, color = { 255, 110, 220 } },

	-- Títulos de recompensa (não vendem na loja)
	{ id = "title_climber", slot = "title", reward = true, name = { pt = "Escalador do Cérebro", en = "Brain Climber", es = "Escalador del Cerebro" }, color = { 90, 255, 200 } },
	{ id = "title_ranked_gold", slot = "title", reward = true, name = { pt = "Ouro Ranqueado", en = "Ranked Gold", es = "Oro Clasificatorio" }, color = { 255, 200, 40 } },
	{ id = "title_ranked_diamond", slot = "title", reward = true, name = { pt = "Diamante Ranqueado", en = "Ranked Diamond", es = "Diamante Clasificatorio" }, color = { 110, 170, 255 } },
	{ id = "title_ranked_legend", slot = "title", reward = true, name = { pt = "Lenda Ranqueada", en = "Ranked Legend", es = "Leyenda Clasificatoria" }, color = { 255, 80, 120 } },

	-- Emblemas de resposta
	{ id = "badge_star", slot = "badge", price = 200, icon = "⭐", name = { pt = "Emblema Estrela", en = "Star Badge", es = "Insignia Estrella" } },
	{ id = "badge_bulb", slot = "badge", price = 500, icon = "💡", name = { pt = "Emblema Ideia", en = "Idea Badge", es = "Insignia Idea" } },
	{ id = "badge_fire", slot = "badge", price = 1200, icon = "🔥", name = { pt = "Emblema Fogo", en = "Fire Badge", es = "Insignia Fuego" } },
	{ id = "badge_gem", slot = "badge", price = 3000, icon = "💎", name = { pt = "Emblema Diamante", en = "Diamond Badge", es = "Insignia Diamante" } },
	{ id = "badge_crown", slot = "badge", price = 8000, icon = "👑", name = { pt = "Emblema Coroa", en = "Crown Badge", es = "Insignia Corona" } },
}

local Chairs = require(script and script.Parent.Chairs or "Chairs")

Cosmetics.BY_ID = {}
for _, item in ipairs(Cosmetics.ITEMS) do
	Cosmetics.BY_ID[item.id] = item
end
-- cadeiras também podem ser equipadas
for _, item in ipairs(Chairs.ITEMS) do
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
