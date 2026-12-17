-- Perguntas "de tudo um pouco": costumam ser as mais divertidas.
return {
	id = "things",
	icon = "🎲",
	name = { pt = "Coisas Aleatórias", en = "Random Things", es = "Cosas Aleatorias" },
	questions = {
		{
			id = "things_round",
			q = { pt = "Nomeie algo redondo", en = "Name something round", es = "Nombra algo redondo" },
			a = {
				c = { "bola|ball|pelota/balón", "pizza", "roda|wheel|rueda" },
				u = { "moeda|coin|moneda", "relógio|clock|reloj", "laranja|orange|naranja", "prato|plate|plato", "sol|sun|sol" },
				r = { "pneu|tire/tyre|neumático/llanta", "biscoito|cookie|galleta", "anel|ring|anillo", "botão|button|botón", "planeta|planet|planeta", "donut|donut|dona" },
				e = { "cd/disco|cd/disc|cd/disco", "bambolê|hula hoop|hula hula", "olho|eye|ojo", "bolha|bubble|burbuja", "volante|steering wheel|volante", "frisbee", "bússola|compass|brújula" },
				l = { "tampa de bueiro|manhole cover|tapa de alcantarilla", "rolamento|ball bearing|rodamiento", "tambor|drum|tambor", "pérola|pearl|perla", "lente|lens|lente", "ioiô|yo-yo|yoyó", "globo de neve|snow globe|bola de nieve", "melão|melon|melón", "almôndega|meatball|albóndiga", "bola de gude|marble|canica", "hamster ball|hamster ball|bola de hámster" },
			},
		},
		{
			id = "things_yellow",
			q = { pt = "Nomeie algo amarelo", en = "Name something yellow", es = "Nombra algo amarillo" },
			a = {
				c = { "banana|banana|plátano/banana", "sol|sun|sol", "limão siciliano|lemon|limón" },
				u = { "girassol|sunflower|girasol", "queijo|cheese|queso", "milho|corn|maíz", "táxi|taxi|taxi", "pintinho|chick|pollito" },
				r = { "ovo/gema|egg yolk|yema", "pikachu", "bob esponja|spongebob|bob esponja", "abelha|bee|abeja", "ônibus escolar|school bus|autobús escolar", "minion/minions" },
				e = { "canário|canary|canario", "patinho de borracha|rubber duck|patito de goma", "mostarda|mustard|mostaza", "lápis|pencil|lápiz", "manteiga|butter|mantequilla", "post-it|sticky note|nota adhesiva", "bandeira do brasil|brazilian flag|bandera de brasil" },
				l = { "enxofre|sulfur|azufre", "maracujá|passion fruit|maracuyá", "ipê-amarelo|yellow ipe|lapacho amarillo", "carambola|starfruit|carambola", "açafrão|turmeric|cúrcuma", "piu-piu|tweety|piolín", "vagem amarela|wax bean|judía amarilla", "sinal amarelo|yellow light|luz amarilla", "cartão amarelo|yellow card|tarjeta amarilla", "submarino amarelo|yellow submarine|submarino amarillo" },
			},
		},
		{
			id = "things_beach",
			q = { pt = "Nomeie algo que você leva para a praia", en = "Name something you bring to the beach", es = "Nombra algo que llevas a la playa" },
			a = {
				c = { "protetor solar|sunscreen|protector solar/bloqueador", "toalha|towel|toalla", "óculos de sol|sunglasses|gafas de sol/lentes de sol" },
				u = { "guarda-sol|beach umbrella|sombrilla", "biquíni/sunga|swimsuit/bikini|traje de baño/bikini", "chinelo|flip-flops/sandals|chanclas/ojotas", "boné/chapéu|hat/cap|gorra/sombrero", "água|water|agua" },
				r = { "cadeira de praia|beach chair|silla de playa", "cooler/caixa térmica|cooler|nevera portátil/hielera", "bola|ball|pelota", "balde e pá|bucket and spade|cubo y pala", "prancha|surfboard|tabla de surf", "boia|float/pool float|flotador" },
				e = { "canga|sarong|pareo", "frescobol|beach paddle ball|paletas de playa", "caixinha de som|bluetooth speaker|bocina/altavoz", "pipa|kite|cometa/papalote", "snorkel|snorkel|esnórquel", "livro|book|libro", "pá|shovel|pala" },
				l = { "detector de metais|metal detector|detector de metales", "repelente|bug spray|repelente", "esteira|beach mat|esterilla", "binóculo|binoculars|binoculares", "pé de pato|flippers/fins|aletas", "barraca|tent|tienda de campaña", "rede de vôlei|volleyball net|red de vóley", "picolé|popsicle|paleta helada", "baralho|deck of cards|baraja", "babosa/aloe vera|aloe vera|aloe vera" },
			},
		},
		{
			id = "things_backpack",
			q = { pt = "Nomeie algo que se encontra numa mochila", en = "Name something found in a backpack", es = "Nombra algo que hay en una mochila" },
			a = {
				c = { "caderno|notebook|cuaderno", "lápis|pencil|lápiz", "livro|book|libro", "estojo|pencil case|estuche/cartuchera" },
				u = { "garrafa de água/garrafinha|water bottle|botella de agua", "lanche|snack|merienda/bocadillo", "celular|phone|celular/móvil", "caneta|pen|bolígrafo", "carregador|charger|cargador" },
				r = { "fone de ouvido|headphones/earbuds|audífonos/auriculares", "chave|keys|llaves", "carteira|wallet|cartera/billetera", "notebook/laptop|laptop|portátil/laptop", "guarda-chuva|umbrella|paraguas", "casaco|jacket|chaqueta/campera" },
				e = { "chiclete|gum|chicle", "papel amassado|crumpled paper|papel arrugado", "álcool em gel|hand sanitizer|gel antibacterial", "lenço|tissues|pañuelos", "power bank|power bank|batería portátil", "agenda|planner|agenda", "moedas|coins|monedas" },
				l = { "banana amassada|squashed banana|plátano aplastado", "bilhete|note|nota/papelito", "chaveiro|keychain|llavero", "band-aid/curativo|band-aid/bandage|curita/tirita", "protetor labial|lip balm|bálsamo labial", "pen drive|usb drive|memoria usb", "cubo mágico|rubik's cube|cubo de rubik", "figurinhas|stickers|estampas/figuritas", "meia perdida|lost sock|calcetín perdido", "baralho|deck of cards|baraja" },
			},
		},
		{
			id = "things_cold",
			q = { pt = "Nomeie algo gelado", en = "Name something cold", es = "Nombra algo frío" },
			a = {
				c = { "gelo|ice|hielo", "sorvete|ice cream|helado", "neve|snow|nieve" },
				u = { "geladeira|fridge/refrigerator|refrigerador/nevera", "picolé|popsicle|paleta/polo", "freezer/congelador|freezer|congelador", "inverno|winter|invierno", "água gelada|cold water|agua fría" },
				r = { "polo norte/polo sul|north pole/south pole/antarctica|polo norte/polo sur", "refrigerante|soda|refresco", "pinguim|penguin|pingüino", "iceberg", "boneco de neve|snowman|muñeco de nieve", "geleira|glacier|glaciar" },
				e = { "ar-condicionado|air conditioner|aire acondicionado", "granizo|hail|granizo", "raspadinha|slushie/slush|granizado/raspado", "milkshake|milkshake|batido", "cubo de gelo|ice cube|cubito de hielo", "açaí|acai|asaí", "chuva|rain|lluvia" },
				l = { "nitrogênio líquido|liquid nitrogen|nitrógeno líquido", "gelo seco|dry ice|hielo seco", "plutão|pluto|plutón", "espaço sideral|outer space|espacio exterior", "câmara frigorífica|walk-in freezer|cámara frigorífica", "pé de quem dorme sem meia|cold feet|pies fríos", "iglu|igloo|iglú", "permafrost", "sorvete de nitrogênio|nitro ice cream|helado de nitrógeno", "bolsa de gelo|ice pack|bolsa de hielo" },
			},
		},
		{
			id = "things_hobby",
			q = { pt = "Nomeie um hobby", en = "Name a hobby", es = "Nombra un pasatiempo" },
			a = {
				c = { "jogar videogame/jogar|gaming/video games|videojuegos", "ler|reading|leer", "desenhar|drawing|dibujar" },
				u = { "cozinhar|cooking|cocinar", "pintar|painting|pintar", "dançar|dancing|bailar", "cantar|singing|cantar", "fotografia|photography|fotografía" },
				r = { "pescar|fishing|pescar", "jardinagem|gardening|jardinería", "tocar violão|playing guitar|tocar guitarra", "colecionar|collecting|coleccionar", "xadrez|chess|ajedrez", "andar de bicicleta|cycling|andar en bici" },
				e = { "tricô/crochê|knitting/crochet|tejer/crochet", "origami", "skate|skateboarding|skate", "escalada|climbing|escalada", "cubo mágico|rubik's cube/cubing|cubo de rubik", "lego", "observar pássaros|birdwatching|observación de aves" },
				l = { "caligrafia|calligraphy|caligrafía", "astronomia|stargazing/astronomy|astronomía", "marcenaria|woodworking|carpintería", "beatbox", "falcoaria|falconry|cetrería", "bonsai", "taxidermia|taxidermy|taxidermia", "aeromodelismo|model aircraft|aeromodelismo", "geocaching", "malabarismo|juggling|malabarismo", "cosplay", "apicultura|beekeeping|apicultura", "ferromodelismo|model trains|modelismo ferroviario" },
			},
		},
		{
			id = "things_smell",
			q = { pt = "Nomeie algo que tem cheiro forte", en = "Name something with a strong smell", es = "Nombra algo con olor fuerte" },
			a = {
				c = { "perfume|perfume|perfume", "lixo|garbage/trash|basura", "chulé/meia|smelly socks/feet|calcetines/pies" },
				u = { "alho|garlic|ajo", "cebola|onion|cebolla", "café|coffee|café", "peixe|fish|pescado", "gasolina|gasoline/gas|gasolina" },
				r = { "gambá|skunk|zorrillo/mofeta", "queijo|cheese|queso", "esgoto|sewer|alcantarilla", "ovo podre|rotten egg|huevo podrido", "pum|fart|pedo", "cigarro|cigarette|cigarro" },
				e = { "durião|durian|durián", "água sanitária|bleach|lejía/cloro", "vinagre|vinegar|vinagre", "incenso|incense|incienso", "esmalte|nail polish|esmalte", "tinta|paint|pintura", "pipoca|popcorn|palomitas" },
				l = { "flor-cadáver|corpse flower|flor cadáver", "surströmming", "natto", "tofu fedido|stinky tofu|tofu apestoso", "enxofre|sulfur|azufre", "chorume|landfill leachate|lixiviado", "amônia|ammonia|amoníaco", "borracha queimada|burnt rubber|goma quemada", "cheiro de chuva/petricor|petrichor|petricor", "bacalhau|salt cod|bacalao", "querosene|kerosene|queroseno" },
			},
		},
		{
			id = "things_birthday",
			q = { pt = "Nomeie algo de uma festa de aniversário", en = "Name something at a birthday party", es = "Nombra algo de una fiesta de cumpleaños" },
			a = {
				c = { "bolo|cake|pastel/torta", "balão/bexiga|balloon/balloons|globo", "presente|gift/present|regalo" },
				u = { "vela|candle|vela", "brigadeiro", "parabéns/cantar parabéns|happy birthday song|cumpleaños feliz", "refrigerante|soda|refresco", "convidados|guests|invitados", "docinhos|sweets/candy|dulces" },
				r = { "chapéu de festa|party hat|gorro de fiesta", "piñata|pinata|piñata", "decoração|decorations|decoración", "salgadinhos|snacks|bocadillos", "música|music|música", "palhaço|clown|payaso" },
				e = { "cartão|card|tarjeta", "língua de sogra|party blower|matasuegras/espantasuegras", "confete|confetti|confeti", "pula-pula|bouncy castle|castillo inflable", "lembrancinha|party favor|recuerdo/sorpresita", "mágico|magician|mago" },
				l = { "pinhata de unicórnio|unicorn pinata|piñata de unicornio", "fotógrafo|photographer|fotógrafo", "karaokê|karaoke|karaoke", "fondue", "algodão-doce|cotton candy|algodón de azúcar", "toalha de mesa|tablecloth|mantel", "guardanapo|napkin|servilleta", "pirulito|lollipop|chupetín/paleta", "garçom|waiter|mesero/camarero", "bolo de pote|cake jar|torta en frasco" },
			},
		},
		{
			id = "things_scary",
			q = { pt = "Nomeie algo que dá medo", en = "Name something scary", es = "Nombra algo que da miedo" },
			a = {
				c = { "fantasma|ghost|fantasma", "aranha|spider|araña", "escuro|the dark/darkness|la oscuridad", "palhaço|clown|payaso" },
				u = { "barata|cockroach|cucaracha", "cobra|snake|serpiente", "altura|heights|las alturas", "tubarão|shark|tiburón", "monstro|monster|monstruo" },
				r = { "agulha/injeção|needle/shot|aguja/inyección", "dentista|dentist|dentista", "trovão|thunder|trueno", "zumbi|zombie|zombi", "boneca|doll/creepy doll|muñeca", "prova|exam/test|examen" },
				e = { "palhaço assassino|killer clown|payaso asesino", "cemitério|cemetery/graveyard|cementerio", "porão|basement|sótano", "abismo|abyss|abismo", "solidão|loneliness|soledad", "falar em público|public speaking|hablar en público" },
				l = { "boletim|report card|boletín de notas", "bateria 1%|1% battery|batería al 1%", "mãe chamando pelo nome completo|mom using your full name|mamá diciendo tu nombre completo", "silêncio total|total silence|silencio total", "espelho à noite|mirror at night|espejo de noche", "manequim|mannequin|maniquí", "boneco de ventríloquo|ventriloquist dummy|muñeco de ventrílocuo", "oceano profundo|deep ocean|océano profundo", "segunda-feira|monday|lunes", "pé debaixo da cama|monster under the bed|monstruo debajo de la cama" },
			},
		},
		{
			id = "things_sound",
			q = { pt = "Nomeie algo que faz muito barulho", en = "Name something very loud", es = "Nombra algo muy ruidoso" },
			a = {
				c = { "trovão|thunder|trueno", "avião|airplane|avión", "bebê chorando/bebê|crying baby|bebé llorando" },
				u = { "sirene|siren|sirena", "moto|motorcycle|moto", "fogos de artifício|fireworks|fuegos artificiales", "buzina|horn/car horn|bocina/claxon", "bateria|drums|batería" },
				r = { "liquidificador|blender|licuadora", "britadeira|jackhammer|martillo neumático", "cachorro latindo|barking dog|perro ladrando", "alarme|alarm|alarma", "show|concert|concierto", "trem|train|tren" },
				e = { "secador de cabelo|hair dryer|secador", "aspirador|vacuum cleaner|aspiradora", "furadeira|drill|taladro", "galo|rooster|gallo", "vizinho|neighbor|vecino", "estádio|stadium|estadio" },
				l = { "baleia-cachalote|sperm whale|cachalote", "camarão-pistola|pistol shrimp|camarón pistola", "vuvuzela", "foguete|rocket launch|cohete", "vulcão|volcano|volcán", "macaco-uivador/bugio|howler monkey|mono aullador", "cigarra|cicada|cigarra", "gongo|gong|gong", "explosão sônica|sonic boom|estampido sónico", "panelaço|pots and pans|cacerolazo" },
			},
		},
	},
}
