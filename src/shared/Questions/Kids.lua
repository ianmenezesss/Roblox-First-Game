-- Tema leve para todas as idades: desenhos, brinquedos e brincadeiras.
return {
	id = "kids",
	icon = "🧸",
	name = { pt = "Desenhos e Brinquedos", en = "Cartoons & Toys", es = "Dibujos y Juguetes" },
	questions = {
		{
			id = "kids_cartoon",
			q = { pt = "Nomeie um desenho animado", en = "Name a cartoon", es = "Nombra una caricatura" },
			a = {
				c = { "bob esponja|spongebob|bob esponja", "peppa pig/peppa", "tom e jerry|tom and jerry|tom y jerry" },
				u = { "os simpsons/simpsons|the simpsons|los simpson", "patrulha canina|paw patrol|paw patrol", "bluey", "scooby-doo", "pica-pau|woody woodpecker|el pájaro loco" },
				r = { "turma da mônica|monica and friends|mónica y sus amigos", "hora de aventura|adventure time|hora de aventura", "gumball/o incrível mundo de gumball|the amazing world of gumball|el increíble mundo de gumball", "phineas e ferb|phineas and ferb|phineas y ferb", "galinha pintadinha" },
				e = { "ben 10", "as meninas superpoderosas|the powerpuff girls|las chicas superpoderosas", "doug", "o laboratório de dexter|dexter's laboratory|el laboratorio de dexter", "irmão do jorel", "masha e o urso|masha and the bear|masha y el oso", "padrinhos mágicos|the fairly oddparents|los padrinos mágicos" },
				l = { "coragem, o cão covarde|courage the cowardly dog|coraje el perro cobarde", "du, dudu e edu|ed, edd n eddy|ed, edd y eddy", "castelo rá-tim-bum", "o show da luna", "kenan e kel|kenan and kel|kenan y kel", "steven universo|steven universe|steven universe", "gravity falls", "avatar: a lenda de aang|avatar: the last airbender|avatar: la leyenda de aang", "os jetsons|the jetsons|los supersónicos", "pinky e cérebro|pinky and the brain|pinky y cerebro" },
			},
		},
		{
			id = "kids_toy",
			q = { pt = "Nomeie um brinquedo", en = "Name a toy", es = "Nombra un juguete" },
			a = {
				c = { "boneca|doll|muñeca", "bola|ball|pelota", "carrinho|toy car|carrito" },
				u = { "lego", "pipa|kite|cometa/papalote", "pião|spinning top|trompo", "ioiô|yo-yo|yoyó", "urso de pelúcia/pelúcia|teddy bear/plushie|osito de peluche" },
				r = { "cubo mágico|rubik's cube|cubo de rubik", "massinha|play-doh|plastilina", "bicicleta|bike|bicicleta", "patinete|scooter|patinete", "bambolê|hula hoop|hula hula", "quebra-cabeça|puzzle|rompecabezas" },
				e = { "bolinha de gude|marbles|canicas", "slime", "fidget spinner", "pop it", "beyblade", "hot wheels", "nerf" },
				l = { "tamagotchi", "furby", "cama elástica|trampoline|cama elástica", "pula-pula|pogo stick|saltarín", "cavalinho de pau|hobby horse|caballito de palo", "boneco de ação|action figure|figura de acción", "corda de pular|jump rope|cuerda para saltar", "kendama", "dominó|dominoes|dominó", "labubu" },
			},
		},
		{
			id = "kids_game",
			q = { pt = "Nomeie uma brincadeira de criança", en = "Name a kids' playground game", es = "Nombra un juego de niños" },
			a = {
				c = { "pega-pega|tag|las traes/pilla pilla", "esconde-esconde|hide and seek|escondidas", "amarelinha|hopscotch|rayuela" },
				u = { "pular corda|jump rope|saltar la cuerda", "queimada|dodgeball|quemados", "polícia e ladrão|cops and robbers|policías y ladrones", "estátua|freeze tag/statues|estatuas", "dança das cadeiras|musical chairs|sillas musicales" },
				r = { "batata quente|hot potato|papa caliente", "cabra-cega|blind man's buff|gallinita ciega", "elefante colorido|color tag|elefante colorido", "passa anel|pass the ring|pasa el anillo", "corrida de saco|sack race|carrera de sacos" },
				e = { "telefone sem fio|telephone/chinese whispers|teléfono descompuesto", "mímica|charades|mímica", "vivo ou morto|simon says|simón dice", "adedonha/stop|scattergories|basta/stop", "pique-bandeira|capture the flag|captura la bandera" },
				l = { "taco/bets|street cricket|bets", "bolinha de gude|marbles|canicas", "pião|spinning top|trompo", "cinco marias|jacks|payana", "peteca|shuttlecock|peteca", "mamãe da rua|red light green light|luz roja luz verde", "barra-manteiga|british bulldog|barra manteca", "lenço atrás|duck duck goose|pato pato ganso" },
			},
		},
		{
			id = "kids_princess",
			q = { pt = "Nomeie uma princesa ou personagem de conto de fadas", en = "Name a princess or fairy tale character", es = "Nombra una princesa o personaje de cuento de hadas" },
			a = {
				c = { "cinderela|cinderella|cenicienta", "branca de neve|snow white|blancanieves", "elsa" },
				u = { "rapunzel", "bela adormecida/aurora|sleeping beauty/aurora|la bella durmiente/aurora", "chapeuzinho vermelho|little red riding hood|caperucita roja", "ariel/pequena sereia|ariel/little mermaid|ariel/la sirenita", "moana" },
				r = { "bela|belle|bella", "jasmine", "anna", "peter pan", "pinóquio|pinocchio|pinocho", "mulan" },
				e = { "tiana", "merida", "pocahontas", "joão e maria|hansel and gretel|hansel y gretel", "os três porquinhos|three little pigs|los tres cerditos", "lobo mau|big bad wolf|lobo feroz" },
				l = { "rumpelstiltskin", "polegarzinha|thumbelina|pulgarcita", "o gato de botas|puss in boots|el gato con botas", "cachinhos dourados|goldilocks|ricitos de oro", "o patinho feio|the ugly duckling|el patito feo", "alice", "aladdin/aladim|aladdin|aladino", "o flautista de hamelin|pied piper|el flautista de hamelín", "raya", "asha" },
			},
		},
		{
			id = "kids_candy",
			q = { pt = "Nomeie um doce ou guloseima", en = "Name a candy or sweet treat", es = "Nombra un dulce o golosina" },
			a = {
				c = { "chocolate", "pirulito|lollipop|chupetín/paleta", "bala|candy|caramelo" },
				u = { "chiclete|chewing gum|chicle", "algodão-doce|cotton candy|algodón de azúcar", "brigadeiro", "jujuba|gummy bears|gomitas", "sorvete|ice cream|helado" },
				r = { "paçoca", "pé de moleque|peanut brittle|crocante de maní", "marshmallow|marshmallow|malvavisco", "bombom|bonbon|bombón", "pipoca doce|sweet popcorn|palomitas dulces", "cocada" },
				e = { "maria-mole|marshmallow cake|merengue", "suspiro|meringue|merengue seco", "bala de goma|gummies|gomita", "chokito", "cajuzinho", "beijinho" },
				l = { "goiabada|guava paste|bocadillo de guayaba", "rapadura|panela|panela", "doce de abóbora|pumpkin candy|dulce de calabaza", "bananada|banana candy|dulce de plátano", "quebra-queixo", "maçã do amor|candy apple|manzana caramelizada", "mochi", "turrón", "alfajor", "fios de ovos|angel hair|huevo hilado" },
			},
		},
		{
			id = "kids_pet_name",
			q = { pt = "Nomeie um personagem animal de desenho ou filme", en = "Name an animal character from a cartoon or movie", es = "Nombra un personaje animal de caricatura o película" },
			a = {
				c = { "mickey", "pikachu", "simba" },
				u = { "pato donald/donald|donald duck|pato donald", "pernalonga|bugs bunny|bugs bunny", "scooby-doo/scooby", "nemo", "garfield" },
				r = { "dory", "pateta|goofy|goofy", "patolino|daffy duck|pato lucas", "snoopy", "stitch", "puss/gato de botas|puss in boots|gato con botas", "rei julien|king julien|rey julien" },
				e = { "papa-léguas|road runner|correcaminos", "coiote|wile e. coyote|coyote", "piu-piu|tweety|piolín", "frajola|sylvester|silvestre", "tigrão|tigger|tigger", "ursinho pooh|winnie the pooh|winnie pooh", "baloo" },
				l = { "zé carioca|jose carioca|josé carioca", "mufasa", "rafiki", "abu", "sebastião|sebastian|sebastián", "pumba|pumbaa|pumba", "timão|timon|timón", "dumbo", "bambi", "gromit", "puro osso|grim|puro hueso" },
			},
		},
	},
}
