return {
	id = "science",
	icon = "🔬",
	name = { pt = "Ciência e Espaço", en = "Science & Space", es = "Ciencia y Espacio" },
	questions = {
		{
			id = "sci_planet",
			q = { pt = "Nomeie algo que existe no espaço", en = "Name something found in space", es = "Nombra algo que existe en el espacio" },
			a = {
				c = { "sol|sun|sol", "lua|moon|luna", "estrela|star|estrella", "terra|earth|tierra" },
				u = { "marte|mars|marte", "planeta|planet|planeta", "saturno|saturn|saturno", "júpiter|jupiter|júpiter", "cometa|comet|cometa" },
				r = { "buraco negro|black hole|agujero negro", "asteroide|asteroid|asteroide", "galáxia|galaxy|galaxia", "meteoro|meteor|meteoro", "satélite|satellite|satélite", "netuno|neptune|neptuno" },
				e = { "nebulosa|nebula|nebulosa", "via láctea|milky way|vía láctea", "plutão|pluto|plutón", "supernova", "estação espacial|space station/iss|estación espacial", "constelação|constellation|constelación" },
				l = { "quasar|quasar|cuásar", "pulsar|pulsar|púlsar", "anã branca|white dwarf|enana blanca", "matéria escura|dark matter|materia oscura", "nuvem de oort|oort cloud|nube de oort", "europa", "titã|titan|titán", "magnetar", "exoplaneta|exoplanet|exoplaneta", "lixo espacial|space junk/space debris|basura espacial" },
			},
		},
		{
			id = "sci_element",
			q = { pt = "Nomeie um elemento químico", en = "Name a chemical element", es = "Nombra un elemento químico" },
			a = {
				c = { "oxigênio|oxygen|oxígeno", "ferro|iron|hierro", "ouro|gold|oro", "hidrogênio|hydrogen|hidrógeno" },
				u = { "carbono|carbon|carbono", "prata|silver|plata", "cobre|copper|cobre", "hélio|helium|helio", "nitrogênio|nitrogen|nitrógeno" },
				r = { "sódio|sodium|sodio", "cálcio|calcium|calcio", "urânio|uranium|uranio", "alumínio|aluminum/aluminium|aluminio", "chumbo|lead|plomo", "zinco|zinc|zinc", "mercúrio|mercury|mercurio" },
				e = { "potássio|potassium|potasio", "platina|platinum|platino", "neônio|neon|neón", "cloro|chlorine|cloro", "flúor|fluorine|flúor", "silício|silicon|silicio", "titânio|titanium|titanio", "enxofre|sulfur|azufre" },
				l = { "tungstênio|tungsten|wolframio", "bismuto|bismuth|bismuto", "plutônio|plutonium|plutonio", "oganessônio|oganesson|oganesón", "promécio|promethium|prometio", "nióbio|niobium|niobio", "gálio|gallium|galio", "ósmio|osmium|osmio", "európio|europium|europio", "astato|astatine|astato" },
			},
		},
		{
			id = "sci_body_organ",
			q = { pt = "Nomeie um órgão do corpo humano", en = "Name an organ of the human body", es = "Nombra un órgano del cuerpo humano" },
			a = {
				c = { "coração|heart|corazón", "cérebro|brain|cerebro", "pulmão|lung/lungs|pulmón" },
				u = { "estômago|stomach|estómago", "fígado|liver|hígado", "rim|kidney|riñón", "pele|skin|piel", "intestino|intestine/gut|intestino" },
				r = { "pâncreas|pancreas|páncreas", "bexiga|bladder|vejiga", "olho|eye|ojo", "baço|spleen|bazo", "língua|tongue|lengua" },
				e = { "vesícula|gallbladder|vesícula", "tireoide|thyroid|tiroides", "apêndice|appendix|apéndice", "esôfago|esophagus|esófago", "útero|uterus|útero", "laringe|larynx|laringe" },
				l = { "timo|thymus|timo", "hipotálamo|hypothalamus|hipotálamo", "glândula pineal|pineal gland|glándula pineal", "hipófise/pituitária|pituitary gland|hipófisis", "suprarrenal|adrenal gland|glándula suprarrenal", "cerebelo|cerebellum|cerebelo", "mesentério|mesentery|mesenterio", "diafragma|diaphragm|diafragma" },
			},
		},
		{
			id = "sci_scientist",
			q = { pt = "Nomeie um cientista famoso", en = "Name a famous scientist", es = "Nombra un científico famoso" },
			a = {
				c = { "einstein/albert einstein", "isaac newton/newton", "galileu|galileo|galileo" },
				u = { "marie curie/curie", "darwin/charles darwin", "nikola tesla/tesla", "stephen hawking/hawking", "thomas edison/edison" },
				r = { "pitágoras|pythagoras|pitágoras", "arquimedes|archimedes|arquímedes", "copérnico|copernicus|copérnico", "mendel", "pasteur", "da vinci/leonardo da vinci" },
				e = { "kepler", "faraday", "bohr/niels bohr", "oppenheimer", "santos dumont/santos-dumont", "alan turing/turing", "carl sagan/sagan", "mendeleev/mendeleiev" },
				l = { "rosalind franklin", "ada lovelace", "lavoisier", "oswaldo cruz", "cesar lattes", "hipátia|hypatia|hipatia", "ramanujan", "al-khwarizmi", "tycho brahe", "emmy noether/noether", "carlos chagas", "lise meitner" },
			},
		},
		{
			id = "sci_dino",
			q = { pt = "Nomeie um dinossauro", en = "Name a dinosaur", es = "Nombra un dinosaurio" },
			a = {
				c = { "tiranossauro/t-rex|tyrannosaurus/t-rex|tiranosaurio", "velociraptor/raptor" },
				u = { "triceratops|triceratops|tricerátops", "estegossauro|stegosaurus|estegosaurio", "braquiossauro|brachiosaurus|braquiosaurio", "pterodáctilo|pterodactyl|pterodáctilo" },
				r = { "espinossauro|spinosaurus|espinosaurio", "anquilossauro|ankylosaurus|anquilosaurio", "diplodoco|diplodocus|diplodocus", "parassaurolofo|parasaurolophus|parasaurolophus", "dilofossauro|dilophosaurus|dilofosaurio" },
				e = { "alossauro|allosaurus|alosaurio", "carnotauro|carnotaurus|carnotaurus", "iguanodonte|iguanodon|iguanodonte", "giganotossauro|giganotosaurus|giganotosaurio", "paquicefalossauro|pachycephalosaurus|paquicefalosaurio", "argentinossauro|argentinosaurus|argentinosaurio" },
				l = { "terizinossauro|therizinosaurus|therizinosaurus", "oviraptor", "compsognato|compsognathus|compsognathus", "microraptor", "staurikossauro|staurikosaurus|staurikosaurus", "irritator", "amargassauro|amargasaurus|amargasaurus", "quetzalcoatlus", "utahraptor", "mapussauro|mapusaurus|mapusaurus" },
			},
		},
		{
			id = "sci_invention",
			q = { pt = "Nomeie uma invenção que mudou o mundo", en = "Name an invention that changed the world", es = "Nombra un invento que cambió el mundo" },
			a = {
				c = { "internet", "celular|cell phone/smartphone/phone|celular/móvil", "lâmpada|light bulb|bombilla/foco", "roda|wheel|rueda" },
				u = { "computador|computer|computadora/ordenador", "avião|airplane/plane|avión", "carro|car|carro/coche", "televisão|television/tv|televisión", "eletricidade|electricity|electricidad" },
				r = { "telefone|telephone|teléfono", "rádio|radio|radio", "fogo|fire|fuego", "prensa|printing press|imprenta", "vacina|vaccine|vacuna", "máquina a vapor|steam engine|máquina de vapor" },
				e = { "penicilina|penicillin|penicilina", "bússola|compass|brújula", "papel|paper|papel", "relógio|clock|reloj", "geladeira|refrigerator/fridge|refrigerador/nevera", "pólvora|gunpowder|pólvora", "telescópio|telescope|telescopio" },
				l = { "microscópio|microscope|microscopio", "transistor/transístor|transistor|transistor", "anestesia|anesthesia|anestesia", "óculos|eyeglasses/glasses|gafas/anteojos", "arado|plow/plough|arado", "concreto|concrete|hormigón", "gps", "escrita|writing|escritura", "ar-condicionado|air conditioning|aire acondicionado", "códigos de barras/código de barras|barcode|código de barras" },
			},
		},
		{
			id = "sci_weather",
			q = { pt = "Nomeie um fenômeno da natureza ou do clima", en = "Name a weather or natural phenomenon", es = "Nombra un fenómeno natural o del clima" },
			a = {
				c = { "chuva|rain|lluvia", "raio|lightning|rayo", "arco-íris|rainbow|arcoíris", "neve|snow|nieve" },
				u = { "tornado", "furacão|hurricane|huracán", "terremoto|earthquake|terremoto/sismo", "vulcão|volcano|volcán", "trovão|thunder|trueno" },
				r = { "tsunami", "granizo|hail|granizo", "neblina|fog|niebla", "eclipse", "aurora boreal|northern lights/aurora|aurora boreal", "tempestade|storm|tormenta" },
				e = { "avalanche|avalanche|avalancha", "seca|drought|sequía", "geada|frost|helada", "maremoto|tidal wave|maremoto", "redemoinho|whirlwind/dust devil|remolino", "enchente|flood|inundación" },
				l = { "bioluminescência|bioluminescence|bioluminiscencia", "fogo de santelmo|st. elmo's fire|fuego de san telmo", "chuva de sangue|blood rain|lluvia de sangre", "tromba d'água|waterspout|tromba marina", "pororoca|tidal bore|macareo", "halo solar|sun halo|halo solar", "nuvem mammatus|mammatus clouds|nubes mammatus", "gêiser|geyser|géiser", "raio globular|ball lightning|rayo globular" },
			},
		},
	},
}
