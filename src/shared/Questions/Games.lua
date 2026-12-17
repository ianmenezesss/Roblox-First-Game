return {
	id = "games",
	icon = "🎮",
	name = { pt = "Videogames", en = "Video Games", es = "Videojuegos" },
	questions = {
		{
			id = "games_title",
			q = { pt = "Nomeie um videogame", en = "Name a video game", es = "Nombra un videojuego" },
			a = {
				c = { "minecraft", "fortnite", "free fire" },
				u = { "gta/grand theft auto", "fifa/ea fc/ea sports fc", "mario/super mario", "call of duty/cod", "among us", "pokemon/pokémon" },
				r = { "league of legends/lol", "valorant", "zelda/the legend of zelda", "the sims/sims", "god of war", "counter-strike/cs/csgo/cs2", "rocket league" },
				e = { "elden ring", "hollow knight", "stardew valley", "terraria", "the last of us", "red dead redemption/red dead", "overwatch", "undertale" },
				l = { "celeste", "outer wilds", "disco elysium", "hades", "katamari", "okami", "shadow of the colossus", "cuphead", "dwarf fortress", "baba is you", "return of the obra dinn", "inscryption" },
			},
		},
		{
			id = "games_character",
			q = { pt = "Nomeie um personagem de videogame", en = "Name a video game character", es = "Nombra un personaje de videojuego" },
			a = {
				c = { "mario", "sonic", "pikachu" },
				u = { "luigi", "link", "steve", "kratos", "pac-man/pacman" },
				r = { "zelda", "bowser", "donkey kong", "kirby", "lara croft", "master chief", "yoshi", "creeper" },
				e = { "peach/princesa peach|princess peach|princesa peach", "samus", "geralt", "crash/crash bandicoot", "ellie", "megaman/mega man", "cloud", "sans" },
				l = { "waluigi", "ganondorf/ganon", "sly cooper", "rayman", "spyro", "isaac", "madeline", "hornet", "toad", "dr. eggman/eggman/robotnik", "kazooie", "agent 47" },
			},
		},
		{
			id = "games_console",
			q = { pt = "Nomeie um videogame/console", en = "Name a game console", es = "Nombra una consola" },
			a = {
				c = { "playstation/ps", "xbox", "nintendo switch/switch" },
				u = { "playstation 2/ps2", "ps5/playstation 5", "ps4/playstation 4", "nintendo 64/n64", "wii" },
				r = { "game boy/gameboy", "super nintendo/snes", "mega drive/genesis", "nintendo ds/ds", "psp", "xbox 360", "atari" },
				e = { "game cube/gamecube", "3ds/nintendo 3ds", "wii u", "dreamcast", "steam deck", "playstation vita/ps vita/vita", "nes/nintendinho" },
				l = { "virtual boy", "neo geo", "master system", "sega saturn/saturn", "game gear", "ouya", "turbografx", "3do", "atari jaguar/jaguar", "polystation", "odyssey/magnavox odyssey", "wonderswan" },
			},
		},
		{
			id = "games_item",
			q = { pt = "Nomeie um item ou bloco do Minecraft", en = "Name a Minecraft item or block", es = "Nombra un ítem o bloque de Minecraft" },
			a = {
				c = { "diamante|diamond|diamante", "terra|dirt|tierra", "madeira|wood|madera", "picareta|pickaxe|pico" },
				u = { "pedra|stone|piedra", "espada|sword|espada", "tnt", "ferro|iron|hierro", "carvão|coal|carbón", "tocha|torch|antorcha" },
				r = { "obsidiana|obsidian|obsidiana", "netherite", "esmeralda|emerald|esmeralda", "cama|bed|cama", "bancada|crafting table|mesa de crafteo", "fornalha|furnace|horno", "baú|chest|cofre" },
				e = { "redstone", "pérola do ender|ender pearl|perla de ender", "elytra/élitros", "totem da imortalidade|totem of undying|tótem de la inmortalidad", "maçã dourada|golden apple|manzana dorada", "bigorna|anvil|yunque", "beacon/sinalizador" },
				l = { "esponja|sponge|esponja", "bloco de slime|slime block|bloque de slime", "observador|observer|observador", "tridente|trident|tridente", "concha do náutilo|nautilus shell|caparazón de nautilo", "ovo do dragão|dragon egg|huevo de dragón", "lanterna das almas|soul lantern|farol de almas", "luneta|spyglass|catalejo", "bloco de musgo|moss block|bloque de musgo", "deepslate/ardósia" },
			},
		},
		{
			id = "games_genre",
			q = { pt = "Nomeie um gênero de jogo", en = "Name a video game genre", es = "Nombra un género de videojuego" },
			a = {
				c = { "tiro|shooter/fps|disparos/shooter", "corrida|racing|carreras", "luta|fighting|pelea", "terror|horror|terror" },
				u = { "rpg", "battle royale", "plataforma|platformer|plataformas", "aventura|adventure|aventura", "esporte|sports|deportes" },
				r = { "simulação|simulation|simulación", "estratégia|strategy|estrategia", "puzzle/quebra-cabeça|puzzle|rompecabezas", "moba", "sandbox", "mundo aberto|open world|mundo abierto", "obby/parkour" },
				e = { "metroidvania", "roguelike/roguelite", "survival/sobrevivência|survival|supervivencia", "mmorpg/mmo", "ritmo|rhythm|ritmo", "tycoon", "stealth/furtivo" },
				l = { "soulslike", "visual novel", "point and click", "bullet hell", "tower defense", "idle/incremental", "metroid-like", "walking simulator", "deckbuilder", "beat 'em up/beat em up", "immersive sim", "4x" },
			},
		},
		{
			id = "games_roblox",
			q = { pt = "Nomeie uma palavra que todo jogador de Roblox conhece", en = "Name a word every Roblox player knows", es = "Nombra una palabra que todo jugador de Roblox conoce" },
			a = {
				c = { "robux", "noob", "avatar" },
				u = { "obby", "oof", "admin", "tycoon", "lag" },
				r = { "game pass/gamepass", "skin", "bacon hair", "studio/roblox studio", "premium", "badge/insígnia|badge|insignia" },
				e = { "ugc", "trade/troca|trade|intercambio", "afk", "speedrun", "checkpoint", "server/servidor|server|servidor", "spawn" },
				l = { "luau", "datastore", "part", "baseplate", "workspace", "humanoid", "tix", "builderman", "hitbox", "remote event/remoteevent", "kill brick/killbrick", "billboardgui" },
			},
		},
	},
}
