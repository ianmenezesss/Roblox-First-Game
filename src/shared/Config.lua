--!strict
-- Mente Rara: configuração central do jogo.
-- Mude os números aqui para balancear sem mexer na lógica.

local Config = {}

Config.SUPPORTED_LANGUAGES = { "pt", "en", "es" }
Config.DEFAULT_LANGUAGE = "en"

-- Raridades: da mais comum à mais rara.
-- "key" é o código usado no banco de perguntas.
Config.TIERS = {
	{ key = "c", name = "common", points = 10, color = { 170, 170, 170 } },
	{ key = "u", name = "uncommon", points = 25, color = { 90, 200, 90 } },
	{ key = "r", name = "rare", points = 50, color = { 70, 140, 255 } },
	{ key = "e", name = "epic", points = 75, color = { 180, 80, 255 } },
	{ key = "l", name = "legendary", points = 100, color = { 255, 190, 40 } },
}

-- Resposta que não está no banco (ou não tem a ver com a pergunta).
Config.INVALID_POINTS = 0
-- Jogador que não respondeu a tempo.
Config.NO_ANSWER_POINTS = 0

-- BÔNUS NEGATIVO POR RESPOSTA REPETIDA
-- Quando 2 ou mais jogadores da mesma mesa dão a mesma resposta,
-- cada um deles recebe: pontos_base * MULTIPLIER[n] + PENALTY[n]
-- (n = quantos deram a mesma resposta). Se n passar da tabela, usa o último valor.
Config.DUPLICATE = {
	MULTIPLIER = { [1] = 1, [2] = 0.5, [3] = 0.35, [4] = 0.25 },
	PENALTY = { [1] = 0, [2] = -10, [3] = -20, [4] = -30 },
	-- Menor pontuação possível em uma rodada por causa da repetição.
	MIN_ROUND_SCORE = -30,
	-- Repetição entre colegas do mesmo time também é punida
	-- (incentiva o time a combinar respostas diferentes).
	PUNISH_TEAMMATES = true,
}

-- Erros de digitação: distância de edição máxima aceita conforme o tamanho da palavra.
Config.TYPO = {
	{ maxLength = 3, maxDistance = 0 },
	{ maxLength = 6, maxDistance = 1 },
	{ maxLength = 99, maxDistance = 2 },
}

-- Tempos (segundos).
Config.ANSWER_TIME = 25
Config.REVEAL_TIME = 7
Config.INTERMISSION = 5
Config.QUEUE_BOT_FILL_AFTER = 20 -- depois disso, completa a mesa com bots (só em modos casuais)

-- Modos de jogo. teams = número de times; teamSize = jogadores por time.
-- Em modos sem times, teams = jogadores e teamSize = 1.
Config.MODES = {
	duel = { id = "duel", rounds = 7, teams = 2, teamSize = 1, ranked = true },
	duo = { id = "duo", rounds = 7, teams = 2, teamSize = 2, ranked = true },
	trio = { id = "trio", rounds = 7, teams = 2, teamSize = 3, ranked = false },
	squad = { id = "squad", rounds = 7, teams = 2, teamSize = 4, ranked = false },
	table3 = { id = "table3", rounds = 7, teams = 3, teamSize = 1 },
	table4 = { id = "table4", rounds = 7, teams = 4, teamSize = 1 },
	table5 = { id = "table5", rounds = 7, teams = 5, teamSize = 1 },
	table6 = { id = "table6", rounds = 7, teams = 6, teamSize = 1 },
	table7 = { id = "table7", rounds = 7, teams = 7, teamSize = 1 },
	table8 = { id = "table8", rounds = 7, teams = 8, teamSize = 1 },
	-- Batalha eliminatória: 8 jogadores; a cada rodada (a partir da 2ª)
	-- o último colocado no total sai, até sobrarem 2 numa final.
	battle = { id = "battle", rounds = 0, teams = 8, teamSize = 1, elimination = true, finalRounds = 3 },
	-- Treino contra bots (1 jogador + bots).
	practice = { id = "practice", rounds = 5, teams = 4, teamSize = 1, bots = true },
	-- Ranqueadas (só na Arena Ranqueada, sem bots, valem pontos de ranque)
	ranked1 = { id = "ranked1", rounds = 7, teams = 2, teamSize = 1, ranked = true, rankedQueue = true },
	ranked4 = { id = "ranked4", rounds = 7, teams = 4, teamSize = 1, ranked = true, rankedQueue = true },
}

-- Ordem em que os modos aparecem no menu.
Config.MODE_ORDER = {
	"duel", "duo", "trio", "squad",
	"table3", "table4", "table5", "table6", "table7", "table8",
	"battle", "practice", "ranked1", "ranked4",
}

-- RANQUEADA
Config.RANKED = {
	SEASON = 1,
	START_RP = 0,
	K = 40, -- quanto um resultado mexe nos pontos
	PLACEMENT_MATCHES = 5, -- primeiras partidas da temporada valem 1,5x
	PLACEMENT_MULTIPLIER = 1.5,
	STREAK_BONUS = 4, -- +4 por vitória seguida
	STREAK_BONUS_MAX = 16,
	MIN_WIN_GAIN = 8, -- vencer sempre dá pelo menos isso
	MAX_LOSS = 30,
	-- matchmaking: diferença de pontos aceita cresce com o tempo na fila
	MATCH_RANGE_START = 150,
	MATCH_RANGE_GROWTH = 25, -- por segundo
	-- divisões: a partir de quantos pontos
	TIERS = {
		{ id = "bronze", min = 0, icon = "🥉", color = { 205, 127, 50 } },
		{ id = "silver", min = 300, icon = "🥈", color = { 200, 210, 225 } },
		{ id = "gold", min = 700, icon = "🥇", color = { 255, 200, 40 } },
		{ id = "platinum", min = 1200, icon = "💠", color = { 90, 230, 210 } },
		{ id = "diamond", min = 1800, icon = "💎", color = { 110, 170, 255 } },
		{ id = "master", min = 2500, icon = "🔮", color = { 190, 90, 255 } },
		{ id = "legend", min = 3300, icon = "👑", color = { 255, 80, 120 } },
	},
	DIVISIONS = 3, -- cada divisão (menos Lenda) tem III, II e I
	WIN_COINS = 40,
	PLAY_COINS = 15,
}

-- Quantas perguntas recentes cada servidor evita repetir.
Config.RECENT_QUESTION_MEMORY = 60
-- Quantas perguntas cada jogador já viu ficam salvas para evitar repetição.
Config.PLAYER_SEEN_MEMORY = 300

-- Raridade dinâmica: com dados suficientes, a raridade passa a vir
-- da frequência real das respostas no mundo todo.
Config.DYNAMIC_RARITY = {
	ENABLED = true,
	MIN_SAMPLES = 200, -- respostas mínimas na pergunta antes de usar dados reais
	-- frequência (fração das respostas) -> tier
	THRESHOLDS = {
		{ minShare = 0.15, tier = "c" },
		{ minShare = 0.06, tier = "u" },
		{ minShare = 0.02, tier = "r" },
		{ minShare = 0.005, tier = "e" },
		{ minShare = 0, tier = "l" },
	},
}

return Config
