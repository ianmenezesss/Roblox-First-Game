return {
	id = "everyday",
	icon = "🏠",
	name = { pt = "Casa e Dia a Dia", en = "Home & Everyday", es = "Casa y Día a Día" },
	questions = {
		{
			id = "home_kitchen",
			q = { pt = "Nomeie algo que fica na cozinha", en = "Name something in a kitchen", es = "Nombra algo que hay en la cocina" },
			a = {
				c = { "geladeira|fridge/refrigerator|refrigerador/nevera/heladera", "fogão|stove|estufa/cocina", "panela|pot/pan|olla" },
				u = { "pia|sink|fregadero", "micro-ondas|microwave|microondas", "faca|knife|cuchillo", "prato|plate|plato", "colher|spoon|cuchara", "garfo|fork|tenedor" },
				r = { "liquidificador|blender|licuadora", "forno|oven|horno", "copo|glass/cup|vaso", "armário|cabinet/cupboard|armario/alacena", "frigideira|frying pan|sartén", "torradeira|toaster|tostadora" },
				e = { "air fryer/fritadeira|air fryer|freidora de aire", "lava-louças|dishwasher|lavavajillas", "escorredor|colander/dish rack|colador/escurridor", "espátula|spatula|espátula", "chaleira|kettle|tetera/hervidor", "ralador|grater|rallador", "concha|ladle|cucharón" },
				l = { "abridor de latas|can opener|abrelatas", "pilão|mortar and pestle|mortero", "rolo de massa|rolling pin|rodillo", "descascador|peeler|pelador", "fouet/batedor|whisk|batidor", "panela de pressão|pressure cooker|olla a presión", "coador|strainer/coffee filter|colador", "porta-temperos|spice rack|especiero", "luva térmica|oven mitt|guante de cocina", "saleiro|salt shaker|salero" },
			},
		},
		{
			id = "home_bathroom",
			q = { pt = "Nomeie algo que fica no banheiro", en = "Name something in a bathroom", es = "Nombra algo que hay en el baño" },
			a = {
				c = { "vaso sanitário/privada|toilet|inodoro/váter", "chuveiro|shower|ducha/regadera", "pia|sink|lavabo/lavamanos" },
				u = { "espelho|mirror|espejo", "toalha|towel|toalla", "sabonete|soap|jabón", "escova de dente|toothbrush|cepillo de dientes", "papel higiênico|toilet paper|papel higiénico" },
				r = { "pasta de dente|toothpaste|pasta de dientes", "xampu|shampoo|champú", "banheira|bathtub|bañera/tina", "tapete|bath mat|tapete", "secador|hair dryer|secador" },
				e = { "fio dental|dental floss|hilo dental", "desodorante|deodorant|desodorante", "pente|comb|peine", "cotonete|cotton swab/q-tip|hisopo/bastoncillo", "balança|scale|báscula/balanza", "condicionador|conditioner|acondicionador", "lixeira|trash can|papelera" },
				l = { "desentupidor|plunger|desatascador/destapacaños", "bidê|bidet|bidé", "cortina de box|shower curtain|cortina de baño", "porta-escova|toothbrush holder|portacepillos", "sais de banho|bath salts|sales de baño", "pedra-pomes|pumice stone|piedra pómez", "ralo|drain|desagüe", "esponja|sponge|esponja", "cortador de unha|nail clipper|cortaúñas", "patinho de borracha|rubber duck|patito de goma" },
			},
		},
		{
			id = "home_school",
			q = { pt = "Nomeie um material escolar", en = "Name a school supply", es = "Nombra un útil escolar" },
			a = {
				c = { "lápis|pencil|lápiz", "caneta|pen|bolígrafo/lapicera", "caderno|notebook|cuaderno", "borracha|eraser|goma/borrador" },
				u = { "mochila|backpack|mochila", "régua|ruler|regla", "estojo|pencil case|estuche/cartuchera", "apontador|sharpener|sacapuntas", "livro|book|libro" },
				r = { "tesoura|scissors|tijeras", "cola|glue|pegamento", "lápis de cor|colored pencils|lápices de colores", "marca-texto|highlighter|resaltador/marcador", "calculadora|calculator|calculadora" },
				e = { "compasso|compass|compás", "transferidor|protractor|transportador", "corretivo|correction fluid/white-out|corrector", "fichário|binder|carpeta", "giz de cera|crayon/crayons|crayón", "lapiseira|mechanical pencil|portaminas", "agenda|planner|agenda" },
				l = { "esquadro|set square|escuadra", "grampeador|stapler|engrapadora/grapadora", "clipe|paper clip|clip", "post-it/bloquinho adesivo|sticky notes/post-it|notas adhesivas", "perfurador|hole punch|perforadora", "pincel|paintbrush|pincel", "massinha|play-doh/modeling clay|plastilina", "papel milimetrado|graph paper|papel milimetrado", "lancheira|lunchbox|lonchera/fiambrera", "globo|globe|globo terráqueo" },
			},
		},
		{
			id = "home_jobs",
			q = { pt = "Nomeie uma profissão", en = "Name a job or profession", es = "Nombra una profesión" },
			a = {
				c = { "médico|doctor|médico", "professor|teacher|profesor/maestro", "policial|police officer/cop|policía", "bombeiro|firefighter|bombero" },
				u = { "advogado|lawyer|abogado", "dentista|dentist|dentista", "enfermeiro|nurse|enfermero", "engenheiro|engineer|ingeniero", "cozinheiro/chef|chef/cook|cocinero/chef" },
				r = { "veterinário|veterinarian/vet|veterinario", "programador|programmer/developer|programador", "piloto|pilot|piloto", "motorista|driver|conductor/chofer", "astronauta|astronaut|astronauta", "youtuber" },
				e = { "arquiteto|architect|arquitecto", "padeiro|baker|panadero", "carteiro|mail carrier/postman|cartero", "eletricista|electrician|electricista", "encanador|plumber|plomero/fontanero", "jornalista|journalist|periodista", "farmacêutico|pharmacist|farmacéutico" },
				l = { "taxidermista|taxidermist|taxidermista", "sommelier/sommelière|sommelier|sumiller", "luthier", "apicultor|beekeeper|apicultor", "ourives|goldsmith|orfebre", "agrimensor|surveyor|agrimensor", "ferreiro|blacksmith|herrero", "atuário|actuary|actuario", "paleontólogo|paleontologist|paleontólogo", "sapateiro|cobbler/shoemaker|zapatero", "relojoeiro|watchmaker|relojero", "cartógrafo|cartographer|cartógrafo" },
			},
		},
		{
			id = "home_clothes",
			q = { pt = "Nomeie uma peça de roupa", en = "Name a piece of clothing", es = "Nombra una prenda de ropa" },
			a = {
				c = { "camiseta/camisa|t-shirt/shirt|camiseta/camisa/remera", "calça|pants/trousers|pantalón", "short/bermuda|shorts|short/pantalón corto" },
				u = { "vestido|dress|vestido", "saia|skirt|falda/pollera", "jaqueta|jacket|chaqueta/campera", "meia|socks|calcetines/medias", "boné|cap|gorra" },
				r = { "moletom|hoodie/sweatshirt|sudadera/buzo", "casaco|coat|abrigo", "pijama|pajamas|pijama", "cueca/calcinha|underwear|ropa interior", "blusa|blouse|blusa", "terno|suit|traje" },
				e = { "gravata|tie|corbata", "cachecol|scarf|bufanda", "luva|gloves|guantes", "colete|vest|chaleco", "macacão|overalls/jumpsuit|overol/mono", "sutiã|bra|sostén/brasier", "touca/gorro|beanie|gorro" },
				l = { "kimono|kimono|kimono", "sári|sari|sari", "poncho", "kilt", "suspensório|suspenders|tirantes", "polaina|leg warmers/gaiters|polainas", "fraque|tailcoat|frac", "kaftan/cafetã|kaftan|caftán", "cardigã|cardigan|cárdigan", "balaclava|balaclava|pasamontañas", "smoking|tuxedo|esmoquin" },
			},
		},
		{
			id = "home_color",
			q = { pt = "Nomeie uma cor", en = "Name a color", es = "Nombra un color" },
			a = {
				c = { "azul|blue|azul", "vermelho|red|rojo", "verde|green|verde", "preto|black|negro" },
				u = { "amarelo|yellow|amarillo", "rosa|pink|rosa", "roxo|purple|morado", "branco|white|blanco", "laranja|orange|naranja" },
				r = { "marrom|brown|marrón/café", "cinza|gray/grey|gris", "lilás|lilac|lila", "bege|beige|beige", "dourado|gold|dorado", "prata|silver|plateado" },
				e = { "turquesa|turquoise|turquesa", "ciano|cyan|cian", "magenta", "vinho/bordô|burgundy/maroon|burdeos/granate", "salmão|salmon|salmón", "creme|cream|crema", "verde-limão|lime|verde lima", "anil/índigo|indigo|índigo/añil" },
				l = { "carmim|carmine|carmín", "ocre|ochre|ocre", "fúcsia|fuchsia|fucsia", "sépia|sepia|sepia", "chartreuse", "escarlate|scarlet|escarlata", "verde-oliva|olive|verde oliva", "malva|mauve|malva", "cerúleo|cerulean|cerúleo", "terracota|terracotta|terracota", "periwinkle/pervinca|periwinkle|vincapervinca", "âmbar|amber|ámbar" },
			},
		},
	},
}
