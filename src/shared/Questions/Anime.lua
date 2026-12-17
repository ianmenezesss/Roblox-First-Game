-- Nomes próprios (personagens, obras) valem igual em todos os idiomas.
return {
	id = "anime",
	icon = "🍥",
	name = { pt = "Anime", en = "Anime", es = "Anime" },
	questions = {
		{
			id = "anime_title",
			q = { pt = "Nomeie um anime", en = "Name an anime", es = "Nombra un anime" },
			a = {
				c = { "naruto", "one piece", "dragon ball/dragon ball z/dbz" },
				u = { "demon slayer/kimetsu no yaiba", "attack on titan/shingeki no kyojin/ataque dos titas", "jujutsu kaisen", "pokemon/pokémon", "death note" },
				r = { "my hero academia/boku no hero", "bleach", "hunter x hunter", "one punch man", "spy x family", "chainsaw man", "fullmetal alchemist" },
				e = { "tokyo ghoul", "sword art online/sao", "haikyuu", "black clover", "cavaleiros do zodiaco/saint seiya/caballeros del zodiaco", "sailor moon", "dr. stone/dr stone", "blue lock" },
				l = { "mob psycho 100/mob psycho", "vinland saga", "frieren", "steins;gate/steins gate", "cowboy bebop", "neon genesis evangelion/evangelion", "made in abyss", "monster", "dororo", "mushishi", "odd taxi" },
			},
		},
		{
			id = "anime_character",
			q = { pt = "Nomeie um personagem de anime", en = "Name an anime character", es = "Nombra un personaje de anime" },
			a = {
				c = { "goku", "naruto", "luffy/monkey d. luffy" },
				u = { "sasuke", "pikachu", "tanjiro", "light yagami/light", "gojo/satoru gojo", "vegeta" },
				r = { "zoro/roronoa zoro", "itachi", "nezuko", "eren/eren yeager", "levi", "kakashi", "deku/izuku midoriya" },
				e = { "killua", "saitama", "edward elric", "anya", "denji", "sukuna", "rengoku", "all might", "kurama" },
				l = { "spike spiegel", "shinji ikari", "reigen", "thorfinn", "himmel", "okabe", "ginko", "johan liebert", "mugen", "ryuk", "hyakkimaru" },
			},
		},
		{
			id = "anime_villain",
			q = { pt = "Nomeie um vilão de anime", en = "Name an anime villain", es = "Nombra un villano de anime" },
			a = {
				c = { "freeza/frieza/freezer", "madara", "muzan" },
				u = { "sukuna", "orochimaru", "pain/nagato", "cell", "majin boo/buu/boo", "aizen" },
				r = { "all for one", "akainu", "dio/dio brando", "meruem", "doflamingo", "kaido", "griffith" },
				e = { "hisoka", "kira/yoshikage kira", "shigaraki", "zeref", "father", "kenjaku", "makima" },
				l = { "johan liebert", "isaac netero", "gendo ikari", "shou tucker", "envy", "pride", "esdeath", "kyubey", "dabi" },
			},
		},
		{
			id = "anime_power",
			q = { pt = "Nomeie um golpe ou técnica de anime", en = "Name an anime attack or technique", es = "Nombra un ataque o técnica de anime" },
			a = {
				c = { "kamehameha", "rasengan", "chidori" },
				u = { "genki dama/spirit bomb", "kage bunshin/shadow clone", "gomu gomu", "final flash", "sharingan" },
				r = { "amaterasu", "susanoo", "respiração da água|water breathing|respiración del agua", "rasenshuriken", "galick gun/galick ho", "makankosappo/special beam cannon" },
				e = { "domain expansion/expansao de dominio|domain expansion|expansión de dominio", "hollow purple/vazio roxo", "getsuga tensho", "one for all", "bankai", "gear 5/gear fifth", "kaioken" },
				l = { "hinokami kagura", "jajanken", "gate of babylon", "kamui", "ora ora", "za warudo/the world", "pegasus ryu sei ken/meteoro de pegaso", "nen", "zanka no tachi" },
			},
		},
		{
			id = "anime_studio_manga",
			q = { pt = "Nomeie um mangá", en = "Name a manga", es = "Nombra un manga" },
			a = {
				c = { "one piece", "naruto", "dragon ball" },
				u = { "berserk", "jujutsu kaisen", "chainsaw man", "attack on titan/shingeki no kyojin", "demon slayer/kimetsu no yaiba" },
				r = { "vagabond", "tokyo ghoul", "jojo/jojo's bizarre adventure", "solo leveling", "slam dunk", "my hero academia/boku no hero" },
				e = { "vinland saga", "dandadan", "kagurabachi", "blue lock", "oyasumi punpun/punpun", "20th century boys", "akira" },
				l = { "uzumaki", "blame!", "monster", "pluto", "dorohedoro", "real", "golden kamuy", "billy bat", "nana", "yotsuba" },
			},
		},
		{
			id = "anime_movie",
			q = { pt = "Nomeie um filme de anime", en = "Name an anime movie", es = "Nombra una película de anime" },
			a = {
				c = { "a viagem de chihiro/viagem de chihiro|spirited away|el viaje de chihiro", "your name/kimi no na wa" },
				u = { "meu amigo totoro/totoro|my neighbor totoro|mi vecino totoro", "o castelo animado|howl's moving castle|el castillo ambulante", "a voz do silencio|a silent voice|una voz silenciosa", "suzume" },
				r = { "princesa mononoke|princess mononoke|la princesa mononoke", "akira", "ponyo", "o serviço de entregas da kiki|kiki's delivery service|nicky la aprendiz de bruja", "o menino e a garça|the boy and the heron|el chico y la garza", "mugen train|demon slayer mugen train" },
				e = { "ghost in the shell", "o tumulo dos vagalumes|grave of the fireflies|la tumba de las luciérnagas", "perfect blue", "weathering with you/o tempo com voce", "wolf children/crianças lobo", "the first slam dunk", "nausicaa/nausicaä" },
				l = { "paprika", "tokyo godfathers", "millennium actress", "o conto da princesa kaguya|the tale of the princess kaguya|el cuento de la princesa kaguya", "redline", "summer wars", "jin-roh", "belle", "porco rosso" },
			},
		},
		{
			id = "anime_food",
			q = { pt = "Nomeie uma comida japonesa", en = "Name a Japanese food", es = "Nombra una comida japonesa" },
			a = {
				c = { "sushi", "lámen/ramen|ramen|ramen", "temaki" },
				u = { "sashimi", "yakisoba", "gyoza/guioza", "onigiri", "tempurá/tempura|tempura|tempura" },
				r = { "udon", "missô/misoshiru|miso soup|sopa de miso", "mochi", "takoyaki", "dorayaki", "teriyaki", "karaage" },
				e = { "okonomiyaki", "katsudon", "soba", "tonkatsu", "yakitori", "taiyaki", "dango", "edamame" },
				l = { "natto", "omurice", "okinawa soba", "unagi", "chawanmushi", "shabu-shabu", "sukiyaki", "melonpan/melon pan", "oden", "monjayaki" },
			},
		},
		{
			id = "anime_pokemon",
			q = { pt = "Nomeie um Pokémon", en = "Name a Pokémon", es = "Nombra un Pokémon" },
			a = {
				c = { "pikachu", "charizard", "mewtwo" },
				u = { "eevee", "bulbasaur", "squirtle", "charmander", "lucario", "gengar", "snorlax" },
				r = { "jigglypuff", "psyduck", "greninja", "mew", "rayquaza", "gyarados", "lugia", "dragonite" },
				e = { "magikarp", "togepi", "umbreon", "sylveon", "garchomp", "blaziken", "arceus", "ditto", "meowth" },
				l = { "wooper", "feebas", "spinda", "klefki", "stunfisk", "dhelmise", "garbodor", "bidoof", "sobble", "shuckle", "lechonk", "tinkaton" },
			},
		},
	},
}
