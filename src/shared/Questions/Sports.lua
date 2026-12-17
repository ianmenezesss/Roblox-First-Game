return {
	id = "sports",
	icon = "⚽",
	name = { pt = "Esportes", en = "Sports", es = "Deportes" },
	questions = {
		{
			id = "sports_sport",
			q = { pt = "Nomeie um esporte", en = "Name a sport", es = "Nombra un deporte" },
			a = {
				c = { "futebol|soccer/football|fútbol", "basquete|basketball|baloncesto/básquet", "vôlei|volleyball|vóley/voleibol" },
				u = { "tênis|tennis|tenis", "natação|swimming|natación", "boxe|boxing|boxeo", "futebol americano|american football|fútbol americano", "beisebol|baseball|béisbol" },
				r = { "handebol|handball|balonmano", "skate|skateboarding|skate", "surfe|surfing|surf", "golfe|golf|golf", "judô|judo|judo", "ciclismo|cycling|ciclismo", "atletismo|athletics/track and field|atletismo" },
				e = { "rugby|rugby|rugby", "hóquei|hockey|hockey", "esgrima|fencing|esgrima", "críquete|cricket|críquet", "polo aquático|water polo|waterpolo", "badminton|badminton|bádminton", "escalada|climbing|escalada", "remo|rowing|remo" },
				l = { "curling", "sepak takraw", "hurling", "lacrosse", "quadribol|quidditch|quidditch", "biatlo|biathlon|biatlón", "pelota basca|basque pelota/jai alai|pelota vasca", "kabaddi", "bocha|bocce|bochas", "tchoukball", "peteca|peteca|peteca" },
			},
		},
		{
			id = "sports_player",
			q = { pt = "Nomeie um jogador de futebol famoso", en = "Name a famous soccer player", es = "Nombra un futbolista famoso" },
			a = {
				c = { "messi/lionel messi", "cristiano ronaldo/cr7/ronaldo", "neymar" },
				u = { "pelé/pele", "mbappé/mbappe", "vinicius jr/vini jr/vinicius", "haaland", "maradona" },
				r = { "ronaldinho", "zidane", "ronaldo fenômeno/r9", "kaká/kaka", "salah", "lewandowski", "modric/modrić" },
				e = { "beckham", "romário/romario", "kane/harry kane", "bellingham", "de bruyne", "benzema", "ibrahimovic/zlatan", "suárez/suarez" },
				l = { "garrincha", "cruyff", "eusébio/eusebio", "puskás/puskas", "di stéfano/di stefano", "zico", "sócrates/socrates", "lev yashin/yashin", "george best", "marta", "sissi" },
			},
		},
		{
			id = "sports_equipment",
			q = { pt = "Nomeie um equipamento esportivo", en = "Name a piece of sports equipment", es = "Nombra un equipo deportivo" },
			a = {
				c = { "bola|ball|pelota/balón", "raquete|racket|raqueta", "chuteira|cleats/soccer shoes|botines/tacos" },
				u = { "rede|net|red", "luva|glove/gloves|guante", "capacete|helmet|casco", "taco|bat|bate", "skate|skateboard|patineta" },
				r = { "patins|skates/roller skates|patines", "prancha|surfboard|tabla de surf", "caneleira|shin guard|espinillera", "cesta|hoop/basket|aro/canasta", "bicicleta|bicycle/bike|bicicleta" },
				e = { "taco de golfe|golf club|palo de golf", "halter|dumbbell|mancuerna", "trave|goal post|poste/portería", "óculos de natação|goggles|gafas de natación", "apito|whistle|silbato", "esqui|ski/skis|esquí" },
				l = { "peteca|shuttlecock|volante", "florete|foil|florete", "disco de hóquei|puck|disco", "dardo|dart|dardo", "taco de sinuca|cue|taco de billar", "dardo de atletismo|javelin|jabalina", "boia|kickboard|tabla de natación", "quimono|gi/kimono|judogi" },
			},
		},
		{
			id = "sports_olympic",
			q = { pt = "Nomeie um esporte olímpico individual", en = "Name an individual Olympic sport", es = "Nombra un deporte olímpico individual" },
			a = {
				c = { "natação|swimming|natación", "atletismo|athletics/track|atletismo", "ginástica|gymnastics|gimnasia" },
				u = { "judô|judo|judo", "boxe|boxing|boxeo", "tênis|tennis|tenis", "skate|skateboarding|skate", "surfe|surfing|surf" },
				r = { "levantamento de peso|weightlifting|halterofilia", "esgrima|fencing|esgrima", "tiro com arco|archery|tiro con arco", "taekwondo", "ciclismo|cycling|ciclismo", "luta olímpica|wrestling|lucha" },
				e = { "saltos ornamentais|diving|clavados", "triatlo|triathlon|triatlón", "hipismo|equestrian|equitación", "tênis de mesa|table tennis/ping pong|tenis de mesa", "canoagem|canoeing|piragüismo", "tiro esportivo|shooting|tiro deportivo", "golfe|golf|golf" },
				l = { "pentatlo moderno|modern pentathlon|pentatlón moderno", "breaking/breakdance", "nado artístico|artistic swimming|natación artística", "trampolim|trampoline|trampolín", "escalada esportiva|sport climbing|escalada deportiva", "marcha atlética|race walking|marcha atlética", "luge", "skeleton", "esqui cross-country|cross-country skiing|esquí de fondo" },
			},
		},
		{
			id = "sports_team_club",
			q = { pt = "Nomeie um clube de futebol", en = "Name a soccer club", es = "Nombra un club de fútbol" },
			a = {
				c = { "real madrid", "barcelona/barça", "flamengo" },
				u = { "manchester united", "corinthians", "palmeiras", "boca juniors", "psg/paris saint-germain", "liverpool" },
				r = { "são paulo|sao paulo fc|são paulo", "bayern/bayern de munique|bayern munich|bayern múnich", "juventus", "chelsea", "manchester city", "river plate", "santos" },
				e = { "milan/ac milan", "inter de milão/inter|inter milan|inter de milán", "arsenal", "benfica", "grêmio|gremio|gremio", "internacional", "ajax", "porto/fc porto" },
				l = { "celtic", "galatasaray", "al ahly", "peñarol/penarol", "nacional", "estrela vermelha|red star belgrade|estrella roja", "club américa/america", "kashima antlers", "chapecoense", "athletic bilbao", "fluminense" },
			},
		},
		{
			id = "sports_martial",
			q = { pt = "Nomeie uma arte marcial ou luta", en = "Name a martial art or combat sport", es = "Nombra un arte marcial o deporte de combate" },
			a = {
				c = { "karatê|karate|karate", "judô|judo|judo", "boxe|boxing|boxeo" },
				u = { "jiu-jitsu", "taekwondo", "muay thai", "mma", "kung fu" },
				r = { "capoeira", "luta livre|wrestling|lucha libre", "sumô|sumo|sumo", "kickboxing", "aikidô|aikido|aikido" },
				e = { "kendô|kendo|kendo", "krav maga", "esgrima|fencing|esgrima", "wing chun", "sambo", "hapkido" },
				l = { "silat/pencak silat", "savate", "bartitsu", "lethwei", "kalaripayattu", "eskrima/arnis/kali", "systema", "huka-huka", "glima", "bokator" },
			},
		},
		{
			id = "sports_basketball",
			q = { pt = "Nomeie um jogador de basquete famoso", en = "Name a famous basketball player", es = "Nombra un basquetbolista famoso" },
			a = {
				c = { "michael jordan/jordan", "lebron/lebron james", "kobe/kobe bryant" },
				u = { "stephen curry/curry", "shaquille o'neal/shaq", "kevin durant/durant", "giannis/antetokounmpo" },
				r = { "magic johnson", "larry bird", "luka doncic/doncic", "wembanyama/wemby", "tim duncan", "dennis rodman/rodman" },
				e = { "kareem/kareem abdul-jabbar", "nikola jokic/jokic", "oscar schmidt/oscar", "dirk nowitzki/nowitzki", "allen iverson/iverson", "manu ginobili/ginobili", "yao ming" },
				l = { "bill russell", "wilt chamberlain", "hortência/hortencia", "paula/magic paula", "nenê/nene", "pau gasol/gasol", "hakeem olajuwon/olajuwon", "anderson varejão/varejao", "steve nash", "caitlin clark" },
			},
		},
	},
}
