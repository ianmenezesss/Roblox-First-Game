-- Regras da ranqueada (puras, testáveis fora do Roblox):
-- divisões e cálculo de pontos de ranque (RP) depois de cada partida.

local Config = require(script and script.Parent.Config or "Config")

local Ranked = {}

local R = Config.RANKED
local ROMAN = { "III", "II", "I" }

-- Divisão de um jogador a partir dos pontos.
-- Retorna { id, icon, color, division ("I".."III" ou ""), floor, ceil, progress (0..1) }
function Ranked.tierFor(rp)
	rp = math.max(0, rp or 0)
	local index = 1
	for i, tier in ipairs(R.TIERS) do
		if rp >= tier.min then
			index = i
		end
	end
	local tier = R.TIERS[index]
	local nextTier = R.TIERS[index + 1]
	if not nextTier then
		return { id = tier.id, icon = tier.icon, color = tier.color, division = "", floor = tier.min, ceil = nil, progress = 1, index = index }
	end
	local span = (nextTier.min - tier.min) / R.DIVISIONS
	local step = math.min(R.DIVISIONS - 1, math.floor((rp - tier.min) / span))
	local floor = tier.min + step * span
	local ceil = floor + span
	return {
		id = tier.id,
		icon = tier.icon,
		color = tier.color,
		division = ROMAN[step + 1],
		floor = math.floor(floor),
		ceil = math.floor(ceil),
		progress = (rp - floor) / span,
		index = index,
	}
end

-- Nome curto para comparar se subiu/caiu de divisão.
function Ranked.label(rp)
	local t = Ranked.tierFor(rp)
	return t.id .. " " .. t.division
end

local function expected(a, b)
	return 1 / (1 + 10 ^ ((b - a) / 400))
end

--[[
	Calcula a variação de pontos de cada jogador.
	players: lista de { id, rp, place (1 = primeiro; empates têm o mesmo place),
	                    matchesThisSeason, streak (vitórias seguidas antes desta partida) }
	Retorna mapa id -> { delta, won }
	"won" = ficou em 1º lugar sozinho ou empatado.
]]
function Ranked.computeDeltas(players)
	local n = #players
	local out = {}
	for _, p in ipairs(players) do
		local sum = 0
		for _, q in ipairs(players) do
			if q ~= p then
				local score = (p.place < q.place) and 1 or ((p.place == q.place) and 0.5 or 0)
				sum = sum + score - expected(p.rp, q.rp)
			end
		end
		local delta = R.K * sum / math.max(1, n - 1)
		local won = p.place == 1
		if (p.matchesThisSeason or 0) < R.PLACEMENT_MATCHES then
			delta = delta * R.PLACEMENT_MULTIPLIER
		end
		if won then
			local bonus = math.min(R.STREAK_BONUS_MAX, (p.streak or 0) * R.STREAK_BONUS)
			delta = math.max(R.MIN_WIN_GAIN, delta) + bonus
		else
			delta = math.max(-R.MAX_LOSS, delta)
		end
		delta = math.floor(delta + 0.5)
		-- ninguém cai abaixo de 0
		if p.rp + delta < 0 then
			delta = -p.rp
		end
		out[p.id] = { delta = delta, won = won }
	end
	return out
end

-- Colocações a partir das pontuações (maior pontuação = 1º). Quem saiu fica em último.
-- entries: lista de { id, score, left }
function Ranked.placements(entries)
	local sorted = {}
	for _, e in ipairs(entries) do
		table.insert(sorted, e)
	end
	table.sort(sorted, function(a, b)
		if a.left ~= b.left then
			return not a.left
		end
		return a.score > b.score
	end)
	local places = {}
	for i, e in ipairs(sorted) do
		local prev = sorted[i - 1]
		if prev and not e.left and not prev.left and prev.score == e.score then
			places[e.id] = places[prev.id]
		else
			places[e.id] = i
		end
	end
	return places
end

return Ranked
