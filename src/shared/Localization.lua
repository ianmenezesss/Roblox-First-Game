-- Textos da interface em cada idioma. Para adicionar um idioma:
-- 1) inclua o código em Config.SUPPORTED_LANGUAGES, 2) traduza a tabela abaixo,
-- 3) acrescente a tradução nas perguntas (opcional: sem tradução, usa inglês).

local Config = require(script and script.Parent.Config or "Config")

local Localization = {}

local STRINGS = {
	pt = {
		title = "Ninguém Disse!",
		tagline = "Pense no que ninguém pensou!",
		play = "Jogar",
		cancel = "Cancelar",
		searching = "Procurando jogadores... (%d/%d)",
		chooseMode = "Modo de jogo",
		chooseThemes = "Temas (escolha um ou mais)",
		language = "Idioma",
		round = "Rodada %d/%d",
		roundBattle = "Rodada %d",
		typeAnswer = "Digite UMA resposta...",
		submit = "Enviar",
		submitted = "Resposta enviada! Esperando os outros...",
		reveal = "Respostas",
		invalid = "Não vale",
		noAnswer = "Sem resposta",
		repeated = "REPETIDA x%d",
		eliminated = "%s foi eliminado!",
		final = "FINAL!",
		winner = "Vencedor: %s",
		teamWinner = "Time %d venceu!",
		draw = "Empate!",
		coins = "+%d moedas",
		team = "Time %d",
		bot = "Bot",
		tier_common = "Comum", tier_uncommon = "Incomum", tier_rare = "Raro", tier_epic = "Épico", tier_legendary = "Lendário",
		mode_duel = "Duelo 1v1", mode_duo = "Duplas 2v2", mode_trio = "Times 3v3", mode_squad = "Times 4v4",
		mode_table3 = "Mesa de 3", mode_table4 = "Mesa de 4", mode_table5 = "Mesa de 5", mode_table6 = "Mesa de 6",
		mode_table7 = "Mesa de 7", mode_table8 = "Mesa de 8", mode_battle = "Batalha (eliminação)", mode_practice = "Treino contra bots",
		rules = "Respostas raras valem mais. Se alguém der a mesma resposta que você, os dois perdem pontos!",
	},
	en = {
		title = "Nobody Said It!",
		tagline = "Think of what nobody thought of!",
		play = "Play",
		cancel = "Cancel",
		searching = "Finding players... (%d/%d)",
		chooseMode = "Game mode",
		chooseThemes = "Themes (pick one or more)",
		language = "Language",
		round = "Round %d/%d",
		roundBattle = "Round %d",
		typeAnswer = "Type ONE answer...",
		submit = "Submit",
		submitted = "Answer sent! Waiting for the others...",
		reveal = "Answers",
		invalid = "Doesn't count",
		noAnswer = "No answer",
		repeated = "REPEATED x%d",
		eliminated = "%s was eliminated!",
		final = "FINAL!",
		winner = "Winner: %s",
		teamWinner = "Team %d wins!",
		draw = "Draw!",
		coins = "+%d coins",
		team = "Team %d",
		bot = "Bot",
		tier_common = "Common", tier_uncommon = "Uncommon", tier_rare = "Rare", tier_epic = "Epic", tier_legendary = "Legendary",
		mode_duel = "Duel 1v1", mode_duo = "Duos 2v2", mode_trio = "Teams 3v3", mode_squad = "Teams 4v4",
		mode_table3 = "Table of 3", mode_table4 = "Table of 4", mode_table5 = "Table of 5", mode_table6 = "Table of 6",
		mode_table7 = "Table of 7", mode_table8 = "Table of 8", mode_battle = "Battle (elimination)", mode_practice = "Practice vs bots",
		rules = "Rare answers score more. If someone gives the same answer as you, you both lose points!",
	},
	es = {
		title = "¡Nadie lo Dijo!",
		tagline = "¡Piensa en lo que nadie pensó!",
		play = "Jugar",
		cancel = "Cancelar",
		searching = "Buscando jugadores... (%d/%d)",
		chooseMode = "Modo de juego",
		chooseThemes = "Temas (elige uno o más)",
		language = "Idioma",
		round = "Ronda %d/%d",
		roundBattle = "Ronda %d",
		typeAnswer = "Escribe UNA respuesta...",
		submit = "Enviar",
		submitted = "¡Respuesta enviada! Esperando a los demás...",
		reveal = "Respuestas",
		invalid = "No vale",
		noAnswer = "Sin respuesta",
		repeated = "REPETIDA x%d",
		eliminated = "¡%s fue eliminado!",
		final = "¡FINAL!",
		winner = "Ganador: %s",
		teamWinner = "¡Ganó el equipo %d!",
		draw = "¡Empate!",
		coins = "+%d monedas",
		team = "Equipo %d",
		bot = "Bot",
		tier_common = "Común", tier_uncommon = "Poco común", tier_rare = "Raro", tier_epic = "Épico", tier_legendary = "Legendario",
		mode_duel = "Duelo 1v1", mode_duo = "Dúos 2v2", mode_trio = "Equipos 3v3", mode_squad = "Equipos 4v4",
		mode_table3 = "Mesa de 3", mode_table4 = "Mesa de 4", mode_table5 = "Mesa de 5", mode_table6 = "Mesa de 6",
		mode_table7 = "Mesa de 7", mode_table8 = "Mesa de 8", mode_battle = "Batalla (eliminación)", mode_practice = "Práctica contra bots",
		rules = "Las respuestas raras valen más. ¡Si alguien da la misma respuesta que tú, ambos pierden puntos!",
	},
}

-- "pt-br" -> "pt"; idiomas não suportados caem no padrão (inglês).
function Localization.fromLocaleId(localeId)
	local code = string.lower(string.sub(localeId or "", 1, 2))
	for _, lang in ipairs(Config.SUPPORTED_LANGUAGES) do
		if lang == code then
			return lang
		end
	end
	return Config.DEFAULT_LANGUAGE
end

function Localization.get(lang, key, ...)
	local tbl = STRINGS[lang] or STRINGS[Config.DEFAULT_LANGUAGE]
	local text = tbl[key] or STRINGS[Config.DEFAULT_LANGUAGE][key] or key
	if select("#", ...) > 0 then
		return string.format(text, ...)
	end
	return text
end

Localization.STRINGS = STRINGS
return Localization
