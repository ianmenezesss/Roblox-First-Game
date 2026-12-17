return {
	id = "movies",
	icon = "🎬",
	name = { pt = "Filmes e Séries", en = "Movies & TV", es = "Cine y Series" },
	questions = {
		{
			id = "movies_superhero",
			q = { pt = "Nomeie um super-herói", en = "Name a superhero", es = "Nombra un superhéroe" },
			a = {
				c = { "homem-aranha|spider-man/spiderman|hombre araña", "batman", "superman/super-homem" },
				u = { "homem de ferro|iron man|iron man/hombre de hierro", "mulher-maravilha|wonder woman|mujer maravilla", "hulk", "capitão américa|captain america|capitán américa", "thor" },
				r = { "pantera negra|black panther|pantera negra", "flash", "wolverine", "deadpool", "viúva negra|black widow|viuda negra", "aquaman" },
				e = { "doutor estranho|doctor strange|doctor strange", "lanterna verde|green lantern|linterna verde", "homem-formiga|ant-man|hombre hormiga", "capitã marvel|captain marvel|capitana marvel", "ciclope|cyclops|cíclope", "robin", "shazam" },
				l = { "blue beetle/besouro azul", "moon knight/cavaleiro da lua", "demolidor|daredevil|daredevil", "she-hulk/mulher-hulk", "senhor fantástico|mister fantastic|señor fantástico", "caçador de marte|martian manhunter|detective marciano", "nightcrawler/noturno", "ms. marvel/kamala khan", "chapolin colorado/chapolin|el chapulin colorado|el chapulín colorado", "hellboy", "gavião arqueiro|hawkeye|ojo de halcón" },
			},
		},
		{
			id = "movies_animation",
			q = { pt = "Nomeie um filme de animação", en = "Name an animated movie", es = "Nombra una película animada" },
			a = {
				c = { "toy story", "shrek", "frozen" },
				u = { "procurando nemo|finding nemo|buscando a nemo", "rei leão/o rei leão|the lion king|el rey león", "carros|cars|cars", "divertida mente|inside out|intensamente/del revés", "moana" },
				r = { "up/up altas aventuras", "ratatouille", "monstros s.a.|monsters inc|monsters inc", "os incríveis|the incredibles|los increíbles", "encanto", "kung fu panda", "madagascar" },
				e = { "wall-e/wall e", "coco/viva a vida é uma festa|coco|coco", "zootopia", "meu malvado favorito|despicable me|mi villano favorito", "homem-aranha no aranhaverso/aranhaverso|spider-verse/into the spider-verse|spider-man: un nuevo universo", "como treinar o seu dragão|how to train your dragon|cómo entrenar a tu dragón", "a era do gelo|ice age|la era de hielo" },
				l = { "coraline", "o gigante de ferro|the iron giant|el gigante de hierro", "wolfwalkers", "flow", "klaus", "persepolis", "fantastic mr fox|o fantástico sr. raposo", "o menino e o mundo|boy and the world|el niño y el mundo", "a fuga das galinhas|chicken run|pollitos en fuga", "anomalisa", "o estranho mundo de jack|the nightmare before christmas|el extraño mundo de jack", "robô selvagem|the wild robot|robot salvaje" },
			},
		},
		{
			id = "movies_series",
			q = { pt = "Nomeie uma série de TV ou streaming", en = "Name a TV or streaming series", es = "Nombra una serie de TV o streaming" },
			a = {
				c = { "stranger things", "friends", "la casa de papel/money heist" },
				u = { "round 6|squid game|el juego del calamar", "wandinha/wednesday|wednesday|merlina", "breaking bad", "game of thrones/got", "the walking dead" },
				r = { "chaves|chaves|el chavo/el chavo del ocho", "the office", "os simpsons/simpsons|the simpsons|los simpson", "dark", "the boys", "the last of us", "bob esponja|spongebob|bob esponja" },
				e = { "peaky blinders", "the witcher", "sherlock", "the mandalorian/mandalorian", "arcane", "succession", "the bear/o urso", "one piece live action", "lost" },
				l = { "twin peaks", "the wire", "fleabag", "chernobyl", "severance/ruptura", "shogun/xógum", "atlanta", "sintonia", "cidade invisível|invisible city|ciudad invisible", "black mirror", "how to with john wilson" },
			},
		},
		{
			id = "movies_horror",
			q = { pt = "Nomeie um vilão de filme de terror", en = "Name a horror movie villain", es = "Nombra un villano de película de terror" },
			a = {
				c = { "freddy krueger/freddy", "jason/jason voorhees", "chucky" },
				u = { "it/pennywise", "ghostface/pânico", "annabelle", "valak/a freira", "michael myers" },
				r = { "jigsaw/jogos mortais", "samara/sadako", "leatherface", "hannibal lecter/hannibal", "drácula|dracula|drácula", "slender man/slenderman" },
				e = { "pinhead", "frankenstein", "art the clown/art", "m3gan/megan", "pazuzu", "candyman", "o grinch|the grinch|el grinch" },
				l = { "babadook", "kayako", "pearl", "nosferatu/conde orlok", "zé do caixão|coffin joe|josé mojica marins", "the tall man", "pyramid head", "regan", "damien", "xenomorfo|xenomorph|xenomorfo" },
			},
		},
		{
			id = "movies_wizard",
			q = { pt = "Nomeie um personagem mágico (bruxo, mago ou feiticeiro)", en = "Name a magical character (witch, wizard or sorcerer)", es = "Nombra un personaje mágico (brujo, mago o hechicero)" },
			a = {
				c = { "harry potter/harry", "gandalf", "merlin/merlim" },
				u = { "dumbledore", "hermione", "voldemort", "doutor estranho|doctor strange|doctor strange", "malévola|maleficent|maléfica" },
				r = { "feiticeira escarlate/wanda|scarlet witch/wanda|bruja escarlata", "saruman", "elsa", "snape", "mickey (aprendiz de feiticeiro)|mickey|mickey", "sabrina" },
				e = { "rincewind", "howl", "jafar", "úrsula|ursula|úrsula", "zatanna", "rasputin|rasputin|rasputín", "frieren" },
				l = { "prospero|prospero|próspero", "elminster", "radagast", "baba yaga", "circe", "medeia|medea|medea", "morgana", "yubaba", "raistlin", "tim, o encantador|tim the enchanter|tim el encantador" },
			},
		},
		{
			id = "movies_director",
			q = { pt = "Nomeie um diretor de cinema", en = "Name a movie director", es = "Nombra un director de cine" },
			a = {
				c = { "steven spielberg/spielberg", "christopher nolan/nolan", "quentin tarantino/tarantino" },
				u = { "james cameron/cameron", "tim burton/burton", "martin scorsese/scorsese", "george lucas/lucas", "hayao miyazaki/miyazaki" },
				r = { "alfred hitchcock/hitchcock", "stanley kubrick/kubrick", "peter jackson", "guillermo del toro/del toro", "wes anderson", "denis villeneuve/villeneuve" },
				e = { "akira kurosawa/kurosawa", "greta gerwig/gerwig", "bong joon-ho/bong joon ho", "fernando meirelles/meirelles", "jordan peele/peele", "alfonso cuarón/cuaron", "sofia coppola" },
				l = { "andrei tarkovsky/tarkovsky", "agnès varda/agnes varda", "glauber rocha", "satyajit ray", "ingmar bergman/bergman", "federico fellini/fellini", "wong kar-wai/wong kar wai", "kleber mendonça filho/kleber mendonca", "chantal akerman", "abbas kiarostami/kiarostami", "lucrecia martel" },
			},
		},
	},
}
