return {
	id = "geography",
	icon = "🗺️",
	name = { pt = "Países e Lugares", en = "Countries & Places", es = "Países y Lugares" },
	questions = {
		{
			id = "geo_country",
			q = { pt = "Nomeie um país", en = "Name a country", es = "Nombra un país" },
			a = {
				c = { "brasil|brazil|brasil", "estados unidos/eua|united states/usa/america|estados unidos/eeuu", "japão|japan|japón" },
				u = { "frança|france|francia", "china", "argentina", "portugal", "alemanha|germany|alemania", "méxico|mexico|méxico", "canadá|canada|canadá" },
				r = { "itália|italy|italia", "espanha|spain|españa", "inglaterra|england|inglaterra", "rússia|russia|rusia", "índia|india|india", "austrália|australia|australia", "coreia do sul|south korea|corea del sur" },
				e = { "egito|egypt|egipto", "grécia|greece|grecia", "noruega|norway|noruega", "nigéria|nigeria|nigeria", "peru|peru|perú", "turquia|turkey/turkiye|turquía", "vietnã|vietnam|vietnam", "islândia|iceland|islandia" },
				l = { "butão|bhutan|bután", "tuvalu", "liechtenstein", "eswatini/suazilândia|eswatini/swaziland|esuatini", "quirguistão|kyrgyzstan|kirguistán", "nauru", "djibuti|djibouti|yibuti", "suriname|suriname|surinam", "moldávia|moldova|moldavia", "comores|comoros|comoras", "vanuatu", "palau" },
			},
		},
		{
			id = "geo_capital",
			q = { pt = "Nomeie uma capital de país", en = "Name a country's capital city", es = "Nombra una capital de país" },
			a = {
				c = { "paris|paris|parís", "londres|london|londres", "tóquio|tokyo|tokio" },
				u = { "brasília|brasilia|brasilia", "washington", "roma|rome|roma", "madri|madrid|madrid", "buenos aires", "lisboa|lisbon|lisboa" },
				r = { "berlim|berlin|berlín", "pequim|beijing|pekín", "moscou|moscow|moscú", "cidade do méxico|mexico city|ciudad de méxico", "seul|seoul|seúl", "ottawa", "santiago" },
				e = { "cairo|cairo|el cairo", "atenas|athens|atenas", "camberra|canberra|canberra", "bogotá|bogota|bogotá", "lima", "oslo", "nova délhi|new delhi|nueva delhi", "montevidéu|montevideo|montevideo" },
				l = { "ulaanbaatar/ulan bator", "reiquiavique|reykjavik|reikiavik", "timbu|thimphu|timbu", "katmandu|kathmandu|katmandú", "ouagadougou/uagadugu", "astana", "bishkek", "windhoek", "paramaribo", "vaduz", "tbilisi" },
			},
		},
		{
			id = "geo_city_br_world",
			q = { pt = "Nomeie uma cidade famosa que NÃO é capital", en = "Name a famous city that is NOT a capital", es = "Nombra una ciudad famosa que NO es capital" },
			a = {
				c = { "nova york/nova iorque|new york|nueva york", "rio de janeiro/rio", "são paulo|sao paulo|san pablo" },
				u = { "los angeles", "barcelona", "dubai|dubai|dubái", "las vegas", "miami", "xangai|shanghai|shanghái" },
				r = { "veneza|venice|venecia", "sydney|sydney|sídney", "istambul|istanbul|estambul", "milão|milan|milán", "chicago", "toronto", "osaka" },
				e = { "salvador", "marrakech/marraquexe|marrakesh|marrakech", "kyoto/quioto|kyoto|kioto", "hong kong", "cancún|cancun|cancún", "medellín|medellin|medellín", "florença|florence|florencia" },
				l = { "petra", "cusco/cuzco", "chefchaouen", "valparaíso|valparaiso|valparaíso", "zanzibar|zanzibar|zanzíbar", "samarcanda|samarkand|samarcanda", "ushuaia", "hallstatt", "dubrovnik", "manaus", "busan" },
			},
		},
		{
			id = "geo_landmark",
			q = { pt = "Nomeie um ponto turístico famoso", en = "Name a famous landmark", es = "Nombra un monumento famoso" },
			a = {
				c = { "torre eiffel|eiffel tower|torre eiffel", "cristo redentor|christ the redeemer|cristo redentor", "estátua da liberdade|statue of liberty|estatua de la libertad" },
				u = { "coliseu|colosseum|coliseo", "pirâmides|pyramids|pirámides", "muralha da china|great wall/great wall of china|gran muralla", "big ben", "torre de pisa|leaning tower of pisa|torre de pisa" },
				r = { "taj mahal", "machu picchu", "pão de açúcar|sugarloaf mountain|pan de azúcar", "stonehenge", "ópera de sydney|sydney opera house|ópera de sídney", "burj khalifa", "esfinge|sphinx|esfinge" },
				e = { "chichén itzá|chichen itza|chichén itzá", "sagrada família|sagrada familia|sagrada familia", "monte rushmore|mount rushmore|monte rushmore", "ilha de páscoa|easter island/moai|isla de pascua", "acrópole/partenon|acropolis/parthenon|acrópolis/partenón", "golden gate", "alhambra" },
				l = { "angkor wat", "petra", "neuschwanstein", "borobudur", "cappadocia/capadócia|cappadocia|capadocia", "mont saint-michel", "salar de uyuni", "meteora", "bagan", "lençóis maranhenses|lencois maranhenses|lençóis maranhenses", "kremlin" },
			},
		},
		{
			id = "geo_river_mountain",
			q = { pt = "Nomeie um rio famoso", en = "Name a famous river", es = "Nombra un río famoso" },
			a = {
				c = { "amazonas|amazon|amazonas", "nilo|nile|nilo", "tietê|tiete|tieté" },
				u = { "são francisco|sao francisco river|río san francisco", "mississipi|mississippi|misisipi", "tâmisa|thames|támesis", "sena|seine|sena", "paraná|parana|paraná" },
				r = { "danúbio|danube|danubio", "ganges", "yangtzé|yangtze|yangtsé", "reno|rhine|rin", "volga", "rio da prata|rio de la plata|río de la plata" },
				e = { "tigre|tigris|tigris", "eufrates|euphrates|éufrates", "mekong|mekong|mekong", "congo", "orinoco", "colorado", "jordão|jordan river|río jordán" },
				l = { "zambeze|zambezi|zambeze", "yukon", "níger|niger|níger", "lena", "ob", "indo|indus|indo", "murray", "tocantins", "xingu", "araguaia|araguaia|araguaya", "negro|rio negro|río negro" },
			},
		},
		{
			id = "geo_island",
			q = { pt = "Nomeie uma ilha", en = "Name an island", es = "Nombra una isla" },
			a = {
				c = { "havaí|hawaii|hawái", "groenlândia|greenland|groenlandia", "madagascar|madagascar|madagascar" },
				u = { "fernando de noronha", "cuba", "japão|japan|japón", "islândia|iceland|islandia", "bali", "sicília|sicily|sicilia" },
				r = { "maldivas|maldives|maldivas", "galápagos|galapagos|galápagos", "tasmânia|tasmania|tasmania", "creta|crete|creta", "ilha de páscoa|easter island|isla de pascua", "porto rico|puerto rico|puerto rico" },
				e = { "bora bora", "santorini", "ibiza", "sardenha|sardinia|cerdeña", "bornéu|borneo|borneo", "sri lanka", "jamaica", "ilha do marajó/marajó|marajo island|isla de marajó" },
				l = { "socotra", "svalbard", "tristão da cunha|tristan da cunha|tristán de acuña", "zanzibar|zanzibar|zanzíbar", "komodo", "ilhabela", "nauru", "ilha de man|isle of man|isla de man", "tonga", "ilha norte sentinela|north sentinel island|isla sentinel del norte" },
			},
		},
		{
			id = "geo_language",
			q = { pt = "Nomeie um idioma", en = "Name a language", es = "Nombra un idioma" },
			a = {
				c = { "inglês|english|inglés", "português|portuguese|portugués", "espanhol|spanish|español" },
				u = { "francês|french|francés", "japonês|japanese|japonés", "chinês/mandarim|chinese/mandarin|chino/mandarín", "alemão|german|alemán", "italiano|italian|italiano" },
				r = { "russo|russian|ruso", "coreano|korean|coreano", "árabe|arabic|árabe", "hindi", "latim|latin|latín", "libras/língua de sinais|sign language|lengua de señas" },
				e = { "grego|greek|griego", "holandês|dutch|neerlandés", "turco|turkish|turco", "hebraico|hebrew|hebreo", "sueco|swedish|sueco", "tupi/tupi-guarani|tupi|tupí", "polonês|polish|polaco", "esperanto" },
				l = { "suaíli|swahili|suajili", "basco|basque/euskara|euskera/vasco", "quíchua|quechua|quechua", "tagalo|tagalog|tagalo", "islandês|icelandic|islandés", "zulu|zulu|zulú", "galês|welsh|galés", "náuatle|nahuatl|náhuatl", "klingon", "yorubá|yoruba|yoruba", "guarani|guarani|guaraní" },
			},
		},
		{
			id = "geo_flag_red",
			q = { pt = "Nomeie um país que tem vermelho na bandeira", en = "Name a country with red on its flag", es = "Nombra un país con rojo en su bandera" },
			a = {
				c = { "japão|japan|japón", "estados unidos/eua|united states/usa|estados unidos", "china", "canadá|canada|canadá" },
				u = { "portugal", "espanha|spain|españa", "inglaterra|england|inglaterra", "frança|france|francia", "méxico|mexico|méxico" },
				r = { "turquia|turkey|turquía", "suíça|switzerland|suiza", "chile", "peru|peru|perú", "itália|italy|italia", "rússia|russia|rusia", "coreia do sul|south korea|corea del sur" },
				e = { "dinamarca|denmark|dinamarca", "áustria|austria|austria", "vietnã|vietnam|vietnam", "indonésia|indonesia|indonesia", "polônia|poland|polonia", "marrocos|morocco|marruecos", "noruega|norway|noruega" },
				l = { "butão|bhutan|bután", "nepal", "quirguistão|kyrgyzstan|kirguistán", "barein|bahrain|baréin", "malta", "albânia|albania|albania", "letônia|latvia|letonia", "tonga", "qatar/catar|qatar|catar", "sri lanka" },
			},
		},
	},
}
