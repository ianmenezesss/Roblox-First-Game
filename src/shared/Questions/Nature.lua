return {
	id = "nature",
	icon = "🌿",
	name = { pt = "Natureza e Plantas", en = "Nature & Plants", es = "Naturaleza y Plantas" },
	questions = {
		{
			id = "nature_flower",
			q = { pt = "Nomeie uma flor", en = "Name a flower", es = "Nombra una flor" },
			a = {
				c = { "rosa|rose|rosa", "girassol|sunflower|girasol", "margarida|daisy|margarita" },
				u = { "tulipa|tulip|tulipán", "orquídea|orchid|orquídea", "lírio|lily|lirio", "cravo|carnation|clavel" },
				r = { "violeta|violet|violeta", "hortênsia|hydrangea|hortensia", "lótus/flor de lótus|lotus|loto", "jasmim|jasmine|jazmín", "lavanda|lavender|lavanda", "dente-de-leão|dandelion|diente de león" },
				e = { "flor de cerejeira/sakura|cherry blossom/sakura|flor de cerezo", "copo-de-leite|calla lily|cala", "azaleia|azalea|azalea", "papoula|poppy|amapola", "begônia|begonia|begonia", "crisântemo|chrysanthemum|crisantemo", "ipê|ipe/trumpet tree|lapacho" },
				l = { "vitória-régia|victoria water lily|victoria regia", "flor-cadáver|corpse flower/rafflesia|flor cadáver", "edelvaisse|edelweiss|edelweiss", "estrelítzia/ave-do-paraíso|bird of paradise|ave del paraíso", "camélia|camellia|camelia", "gardênia|gardenia|gardenia", "magnólia|magnolia|magnolia", "protea", "flor-de-maracujá|passion flower|pasionaria", "gérbera|gerbera|gerbera", "dália|dahlia|dalia" },
			},
		},
		{
			id = "nature_tree",
			q = { pt = "Nomeie uma árvore", en = "Name a tree", es = "Nombra un árbol" },
			a = {
				c = { "pinheiro|pine|pino", "coqueiro/palmeira|palm tree/coconut tree|palmera", "mangueira|mango tree|árbol de mango" },
				u = { "carvalho|oak|roble", "eucalipto|eucalyptus|eucalipto", "macieira|apple tree|manzano", "ipê|ipe|lapacho", "laranjeira|orange tree|naranjo" },
				r = { "bambu|bamboo|bambú", "cerejeira|cherry tree|cerezo", "salgueiro|willow|sauce", "jabuticabeira|jabuticaba tree|jabuticabeira", "baobá|baobab|baobab", "pau-brasil|brazilwood|palo brasil" },
				e = { "sequoia|sequoia/redwood|secuoya", "bordo|maple|arce", "araucária|araucaria/monkey puzzle|araucaria", "oliveira|olive tree|olivo", "cedro|cedar|cedro", "jacarandá|jacaranda|jacarandá", "figueira|fig tree|higuera" },
				l = { "ginkgo", "sumaúma|kapok|ceiba", "dragoeiro|dragon tree|drago", "bétula|birch|abedul", "teixo|yew|tejo", "faia|beech|haya", "mogno|mahogany|caoba", "pau-ferro|ironwood|palo de hierro", "jequitibá|jequitiba|jequitibá", "castanheira|brazil nut tree|castaño de brasil", "sobreiro|cork oak|alcornoque" },
			},
		},
		{
			id = "nature_landscape",
			q = { pt = "Nomeie um tipo de paisagem ou lugar natural", en = "Name a type of landscape or natural place", es = "Nombra un tipo de paisaje o lugar natural" },
			a = {
				c = { "praia|beach|playa", "floresta|forest|bosque/selva", "montanha|mountain|montaña" },
				u = { "deserto|desert|desierto", "cachoeira|waterfall|cascada/catarata", "rio|river|río", "lago|lake|lago", "ilha|island|isla" },
				r = { "vulcão|volcano|volcán", "caverna|cave|cueva", "vale|valley|valle", "savana|savanna|sabana", "pântano|swamp|pantano", "geleira|glacier|glaciar" },
				e = { "cânion|canyon|cañón", "tundra", "recife de coral|coral reef|arrecife de coral", "mangue|mangrove|manglar", "oásis|oasis|oasis", "duna|dune|duna", "cerrado" },
				l = { "fiorde|fjord|fiordo", "atol|atoll|atolón", "estepe|steppe|estepa", "taiga", "pampa", "chapada|plateau/mesa|meseta", "restinga", "caatinga", "delta", "lagoa salgada|salt flat|salar", "turfeira|peat bog|turbera", "cenote" },
			},
		},
		{
			id = "nature_garden",
			q = { pt = "Nomeie algo que você encontra num jardim", en = "Name something you find in a garden", es = "Nombra algo que encuentras en un jardín" },
			a = {
				c = { "flor|flower/flowers|flor", "grama|grass|césped/pasto", "árvore|tree|árbol" },
				u = { "mangueira|hose|manguera", "pá|shovel|pala", "terra|dirt/soil|tierra", "borboleta|butterfly|mariposa", "planta|plant|planta" },
				r = { "regador|watering can|regadera", "minhoca|earthworm/worm|lombriz", "vaso|pot/flower pot|maceta", "cerca|fence|cerca/valla", "banco|bench|banco", "abelha|bee|abeja" },
				e = { "anão de jardim|garden gnome|gnomo de jardín", "caracol|snail|caracol", "cortador de grama|lawn mower|cortacésped", "espantalho|scarecrow|espantapájaros", "fonte|fountain|fuente", "sementes|seeds|semillas", "rastelo/ancinho|rake|rastrillo" },
				l = { "composteira|compost bin|compostador", "treliça|trellis|enrejado", "tesoura de poda|pruning shears|tijeras de podar", "bebedouro de pássaros|bird bath|bebedero para pájaros", "carriola/carrinho de mão|wheelbarrow|carretilla", "aspersor|sprinkler|aspersor", "estufa|greenhouse|invernadero", "lesma|slug|babosa", "joaninha|ladybug|mariquita", "pérgola|pergola|pérgola" },
			},
		},
		{
			id = "nature_gem",
			q = { pt = "Nomeie uma pedra preciosa ou mineral", en = "Name a gemstone or mineral", es = "Nombra una piedra preciosa o mineral" },
			a = {
				c = { "diamante|diamond|diamante", "esmeralda|emerald|esmeralda", "rubi|ruby|rubí" },
				u = { "safira|sapphire|zafiro", "ouro|gold|oro", "ametista|amethyst|amatista", "quartzo|quartz|cuarzo", "pérola|pearl|perla" },
				r = { "topázio|topaz|topacio", "jade", "turmalina|tourmaline|turmalina", "opala|opal|ópalo", "cristal|crystal|cristal", "obsidiana|obsidian|obsidiana" },
				e = { "água-marinha|aquamarine|aguamarina", "turquesa|turquoise|turquesa", "ônix|onyx|ónix", "granada|garnet|granate", "citrino|citrine|citrino", "lápis-lazúli|lapis lazuli|lapislázuli", "âmbar|amber|ámbar" },
				l = { "alexandrita|alexandrite|alejandrita", "tanzanita|tanzanite|tanzanita", "malaquita|malachite|malaquita", "pirita|pyrite|pirita", "olho de tigre|tiger's eye|ojo de tigre", "rodocrosita|rhodochrosite|rodocrosita", "peridoto|peridot|peridoto", "morganita|morganite|morganita", "paraíba/turmalina paraíba|paraiba tourmaline|turmalina paraíba", "geodo|geode|geoda", "fluorita|fluorite|fluorita" },
			},
		},
		{
			id = "nature_vehicle",
			q = { pt = "Nomeie um meio de transporte", en = "Name a means of transportation", es = "Nombra un medio de transporte" },
			a = {
				c = { "carro|car|carro/coche/auto", "ônibus|bus|autobús/colectivo/camión", "avião|airplane/plane|avión", "moto|motorcycle/motorbike|moto" },
				u = { "bicicleta|bicycle/bike|bicicleta", "trem|train|tren", "metrô|subway/metro|metro/subte", "barco|boat|barco", "navio|ship|barco/buque" },
				r = { "helicóptero|helicopter|helicóptero", "caminhão|truck|camión", "skate|skateboard|patineta", "táxi|taxi|taxi", "patinete|scooter|patinete/monopatín", "foguete|rocket|cohete" },
				e = { "balão|hot air balloon|globo aerostático", "submarino|submarine|submarino", "teleférico|cable car|teleférico", "jet ski|jet ski|moto acuática", "canoa|canoe|canoa", "trator|tractor|tractor", "iate|yacht|yate" },
				l = { "zepelim/dirigível|zeppelin/airship|zepelín/dirigible", "aerobarco|hovercraft|aerodeslizador", "tuk-tuk/tuk tuk", "gôndola|gondola|góndola", "riquixá|rickshaw|rickshaw", "trenó|sled/sleigh|trineo", "monociclo|unicycle|monociclo", "segway", "carroça|cart/wagon|carreta", "bonde|tram/streetcar|tranvía", "jangada|raft|balsa", "camelo|camel|camello" },
			},
		},
	},
}
