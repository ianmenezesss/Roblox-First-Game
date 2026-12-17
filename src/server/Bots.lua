-- Bots para o modo treino e para completar mesas vazias.
-- Eles respondem mais vezes coisas comuns, igual a um jogador iniciante.

local Bots = {}

local NAMES = { "Noobinho", "Cerebrito", "QuizBot", "Pensador", "Sabichão", "Curioso", "Nerdola", "Chutador" }

-- chance de cada tier ser escolhido pelo bot
local TIER_WEIGHTS = { c = 45, u = 25, r = 15, e = 10, l = 5, s = 1 }
local NO_ANSWER_CHANCE = 0.08

function Bots.makeName(index)
	return NAMES[((index - 1) % #NAMES) + 1] .. " (Bot)"
end

-- Retorna o texto que o bot "digita" (ou nil se não responder).
function Bots.pickAnswer(bank, question, rng)
	rng = rng or Random.new()
	if rng:NextNumber() < NO_ANSWER_CHANCE then
		return nil
	end
	local total = 0
	for _, a in ipairs(question.answers) do
		total += TIER_WEIGHTS[a.tier] or 1
	end
	local roll = rng:NextNumber() * total
	for _, a in ipairs(question.answers) do
		roll -= TIER_WEIGHTS[a.tier] or 1
		if roll <= 0 then
			return bank:getAnswerName(a, "en")
		end
	end
	return bank:getAnswerName(question.answers[1], "en")
end

-- Tempo que o bot "pensa" antes de responder.
function Bots.thinkTime(rng, maxTime)
	rng = rng or Random.new()
	return math.min(maxTime - 1, 3 + rng:NextNumber() * 12)
end

return Bots
