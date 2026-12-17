return {
	id = "food",
	icon = "🍔",
	name = { pt = "Comida", en = "Food", es = "Comida" },
	questions = {
		{
			id = "food_fruit",
			q = { pt = "Nomeie uma fruta", en = "Name a fruit", es = "Nombra una fruta" },
			a = {
				c = { "maçã|apple|manzana", "banana|banana|plátano/banana", "laranja|orange|naranja" },
				u = { "morango|strawberry|fresa/frutilla", "uva|grape|uva", "abacaxi|pineapple|piña/ananá", "melancia|watermelon|sandía", "manga|mango|mango" },
				r = { "pera|pear|pera", "kiwi", "limão|lemon/lime|limón", "pêssego|peach|durazno/melocotón", "mamão|papaya|papaya", "cereja|cherry|cereza" },
				e = { "maracujá|passion fruit|maracuyá", "goiaba|guava|guayaba", "caqui|persimmon|caqui", "figo|fig|higo", "romã|pomegranate|granada", "coco|coconut|coco", "ameixa|plum|ciruela" },
				l = { "pitaia/pitaya|dragon fruit/pitaya|pitahaya", "lichia|lychee|lichi", "jabuticaba", "carambola|starfruit|carambola", "durião|durian|durián", "rambutã|rambutan|rambután", "cupuaçu", "seriguela|red mombin|ciruela mexicana", "tamarindo|tamarind|tamarindo" },
			},
		},
		{
			id = "food_vegetable",
			q = { pt = "Nomeie um legume ou verdura", en = "Name a vegetable", es = "Nombra una verdura" },
			a = {
				c = { "alface|lettuce|lechuga", "cenoura|carrot|zanahoria", "batata|potato|papa/patata", "tomate|tomato|tomate" },
				u = { "brócolis|broccoli|brócoli", "cebola|onion|cebolla", "pepino|cucumber|pepino", "abóbora|pumpkin/squash|calabaza/zapallo" },
				r = { "beterraba|beet/beetroot|remolacha/betabel", "espinafre|spinach|espinaca", "couve-flor|cauliflower|coliflor", "pimentão|bell pepper|pimiento/morrón", "berinjela|eggplant/aubergine|berenjena", "milho|corn|maíz/choclo" },
				e = { "abobrinha|zucchini/courgette|calabacín", "rabanete|radish|rábano", "couve|kale/collard greens|col rizada", "chuchu|chayote|chayote", "aspargo|asparagus|espárrago", "quiabo|okra|quimbombó/okra" },
				l = { "alcachofra|artichoke|alcachofa", "maxixe|west indian gherkin|pepinillo", "inhame|yam|ñame", "nabo|turnip|nabo", "jiló|scarlet eggplant|berenjena escarlata", "couve-de-bruxelas|brussels sprouts|coles de bruselas", "aipo/salsão|celery|apio", "alho-poró|leek|puerro" },
			},
		},
		{
			id = "food_dessert",
			q = { pt = "Nomeie uma sobremesa", en = "Name a dessert", es = "Nombra un postre" },
			a = {
				c = { "sorvete|ice cream|helado", "bolo|cake|pastel/torta", "chocolate" },
				u = { "pudim|flan/pudding|flan", "brigadeiro", "torta|pie|tarta", "cookie/biscoito|cookie|galleta", "brownie" },
				r = { "mousse", "cheesecake", "pavê|trifle|", "gelatina|jelly/jello|gelatina", "churros", "donut/rosquinha|donut/doughnut|dona/rosquilla" },
				e = { "tiramisu|tiramisu|tiramisú", "petit gâteau|lava cake|volcán de chocolate", "crème brûlée|creme brulee|crema catalana", "macaron", "banoffee", "quindim", "arroz-doce|rice pudding|arroz con leche" },
				l = { "baklava", "mochi", "panna cotta", "pastel de nata", "cannoli", "tres leches|tres leches cake|pastel de tres leches", "doce de leite|dulce de leche|dulce de leche", "cocada", "alfajor" },
			},
		},
		{
			id = "food_pizza",
			q = { pt = "Nomeie um sabor ou cobertura de pizza", en = "Name a pizza topping", es = "Nombra un ingrediente de pizza" },
			a = {
				c = { "queijo/muçarela|cheese/mozzarella|queso/mozzarella", "calabresa/pepperoni|pepperoni|pepperoni", "presunto|ham|jamón" },
				u = { "frango|chicken|pollo", "cogumelo|mushroom|champiñón", "azeitona|olive|aceituna", "tomate|tomato|tomate", "cebola|onion|cebolla" },
				r = { "bacon|bacon|tocino/panceta", "milho|corn|maíz", "atum|tuna|atún", "abacaxi|pineapple|piña", "pimentão|bell pepper|pimiento", "manjericão|basil|albahaca" },
				e = { "catupiry|cream cheese|queso crema", "rúcula|arugula/rocket|rúcula", "salame|salami|salami", "ovo|egg|huevo", "palmito|heart of palm|palmito", "brócolis|broccoli|brócoli" },
				l = { "anchova/aliche|anchovy|anchoa", "alcachofra|artichoke|alcachofa", "gorgonzola", "camarão|shrimp|camarón", "jalapeño", "figo|fig|higo", "trufa|truffle|trufa", "chocolate" },
			},
		},
		{
			id = "food_breakfast",
			q = { pt = "Nomeie algo que se come no café da manhã", en = "Name a breakfast food", es = "Nombra algo de desayuno" },
			a = {
				c = { "pão|bread|pan", "ovo|egg/eggs|huevo", "café|coffee|café", "leite|milk|leche" },
				u = { "cereal", "panqueca|pancake|panqueque/hotcake", "torrada|toast|tostada", "iogurte|yogurt|yogur", "fruta|fruit|fruta" },
				r = { "tapioca", "bacon|bacon|tocino", "waffle|waffle|wafle", "manteiga|butter|mantequilla", "suco|juice|jugo", "pão de queijo|cheese bread|pan de queso" },
				e = { "aveia|oatmeal/oats|avena", "croissant|croissant|cruasán", "cuscuz|couscous|cuscús", "granola", "mingau|porridge|papilla", "bolo|cake|bizcocho" },
				l = { "bagel", "tamal/pamonha|tamale|tamal", "arepa", "congee", "natto", "shakshuka", "chilaquiles", "beiju", "açaí|acai|asaí" },
			},
		},
		{
			id = "food_country",
			q = { pt = "Nomeie um prato típico de algum país", en = "Name a traditional dish from any country", es = "Nombra un plato típico de algún país" },
			a = {
				c = { "pizza", "sushi", "hambúrguer|hamburger/burger|hamburguesa" },
				u = { "lasanha|lasagna|lasaña", "taco", "feijoada", "macarrão|pasta/spaghetti|pasta/espagueti", "lámen/ramen|ramen|ramen" },
				r = { "paella", "burrito", "churrasco|barbecue/bbq|asado", "curry", "croissant|croissant|cruasán", "kebab" },
				e = { "ceviche", "pad thai", "moqueca", "goulash|goulash|gulash", "pierogi", "fish and chips", "dim sum", "falafel" },
				l = { "pho", "biryani", "kimchi", "bibimbap", "poutine", "haggis", "moussaka", "jollof", "injera", "acarajé", "khachapuri", "borscht|borscht|borsch" },
			},
		},
		{
			id = "food_drink",
			q = { pt = "Nomeie uma bebida sem álcool", en = "Name a non-alcoholic drink", es = "Nombra una bebida sin alcohol" },
			a = {
				c = { "água|water|agua", "refrigerante|soda/soft drink|refresco/gaseosa", "suco|juice|jugo/zumo" },
				u = { "leite|milk|leche", "café|coffee|café", "chá|tea|té", "limonada|lemonade|limonada" },
				r = { "chocolate quente|hot chocolate|chocolate caliente", "milkshake|milkshake|batido", "água de coco|coconut water|agua de coco", "achocolatado|chocolate milk|leche con chocolate", "energético|energy drink|bebida energética" },
				e = { "chimarrão/mate|mate/yerba mate|mate", "vitamina/smoothie|smoothie|licuado/batido", "kombucha", "guaraná|guarana|guaraná", "chá gelado|iced tea|té helado", "caldo de cana|sugarcane juice|jugo de caña" },
				l = { "horchata", "lassi", "bubble tea|bubble tea/boba|té de burbujas", "matcha", "kefir", "tereré", "ayran", "tamarindo|tamarind water|agua de tamarindo", "chá de hibisco|hibiscus tea|agua de jamaica" },
			},
		},
		{
			id = "food_snack",
			q = { pt = "Nomeie um salgadinho ou lanche", en = "Name a snack", es = "Nombra un snack o bocadillo" },
			a = {
				c = { "batata frita|fries/french fries|papas fritas", "pipoca|popcorn|palomitas/pochoclo", "salgadinho/chips|chips/crisps|papitas" },
				u = { "coxinha", "pastel|pastry/empanada|empanada", "cachorro-quente|hot dog|perrito caliente/pancho", "sanduíche|sandwich|sándwich", "biscoito|cracker|galleta" },
				r = { "pão de queijo|cheese bread|pan de queso", "esfirra|sfiha|esfiha", "nachos", "pretzel", "empada|pie|pastelito", "amendoim|peanuts|cacahuetes/maní" },
				e = { "kibe|kibbeh|quibe", "nugget/nuggets|nuggets|nuggets", "onion rings|onion rings|aros de cebolla", "torresmo|pork rinds|chicharrón", "samosa", "bolinho de bacalhau|cod fritter|buñuelo de bacalao" },
				l = { "edamame", "takoyaki", "onigiri", "spring roll/rolinho primavera|spring roll|rollito primavera", "arancini", "pão de alho|garlic bread|pan de ajo", "beef jerky|jerky|cecina", "dadinho de tapioca|tapioca cubes|dados de tapioca" },
			},
		},
		{
			id = "food_spice",
			q = { pt = "Nomeie um tempero ou especiaria", en = "Name a spice or seasoning", es = "Nombra una especia o condimento" },
			a = {
				c = { "sal|salt|sal", "pimenta|pepper|pimienta", "alho|garlic|ajo" },
				u = { "orégano|oregano|orégano", "cebola|onion|cebolla", "canela|cinnamon|canela", "açúcar|sugar|azúcar" },
				r = { "páprica/colorau|paprika|pimentón", "cominho|cumin|comino", "salsinha|parsley|perejil", "manjericão|basil|albahaca", "gengibre|ginger|jengibre", "louro|bay leaf|laurel" },
				e = { "açafrão|saffron/turmeric|azafrán/cúrcuma", "noz-moscada|nutmeg|nuez moscada", "cravo|clove|clavo", "alecrim|rosemary|romero", "coentro|cilantro/coriander|cilantro", "curry" },
				l = { "cardamomo|cardamom|cardamomo", "anis-estrelado|star anise|anís estrellado", "sumagre|sumac|zumaque", "estragão|tarragon|estragón", "feno-grego|fenugreek|fenogreco", "za'atar", "garam masala", "baunilha|vanilla|vainilla" },
			},
		},
		{
			id = "food_cheese",
			q = { pt = "Nomeie um tipo de queijo", en = "Name a type of cheese", es = "Nombra un tipo de queso" },
			a = {
				c = { "muçarela/mussarela|mozzarella|mozzarella", "parmesão|parmesan|parmesano", "cheddar" },
				u = { "prato|", "minas|minas cheese|queso minas", "gorgonzola", "provolone", "requeijão|cream cheese|queso crema" },
				r = { "brie", "suíço|swiss|suizo", "ricota|ricotta|ricota", "coalho|grilling cheese|queso de freír", "gouda" },
				e = { "camembert", "roquefort", "feta", "emmental", "mascarpone", "burrata", "edam" },
				l = { "gruyère|gruyere|gruyère", "manchego", "halloumi", "pecorino", "raclette", "stilton", "oaxaca", "paneer", "serra da estrela" },
			},
		},
	},
}
