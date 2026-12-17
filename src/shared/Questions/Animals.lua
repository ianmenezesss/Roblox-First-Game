-- Formato de cada resposta: "pt|en|es". Apelidos separados por "/".
-- Se não houver "|", o mesmo texto vale para todos os idiomas.
-- Tiers: c = comum, u = incomum, r = raro, e = épico, l = lendário, s = secreto
-- (sem lista "s", a última lendária vira a Secreta).
return {
	id = "animals",
	icon = "🐾",
	name = { pt = "Animais", en = "Animals", es = "Animales" },
	questions = {
		{
			id = "animals_pet",
			q = { pt = "Nomeie um animal de estimação", en = "Name a pet", es = "Nombra una mascota" },
			a = {
				c = { "cachorro/cão/cachorrinho|dog/puppy|perro/perrito", "gato/gatinho|cat/kitten|gato/gatito" },
				u = { "peixe/peixinho|fish/goldfish|pez/pececito", "hamster", "coelho|rabbit/bunny|conejo", "papagaio|parrot|loro" },
				r = { "tartaruga/jabuti|turtle/tortoise|tortuga", "porquinho-da-índia|guinea pig|cobaya/cuy", "calopsita|cockatiel|cacatúa ninfa", "periquito|parakeet/budgie|periquito", "furão|ferret|hurón" },
				e = { "chinchila|chinchilla|chinchilla", "iguana", "cobra|snake|serpiente", "lagarto/gecko|gecko|geco", "porco|pig|cerdo", "galinha|chicken|gallina" },
				l = { "axolote|axolotl|ajolote", "raposa-do-deserto/feneco|fennec fox|feneco", "ouriço|hedgehog|erizo", "tarântula|tarantula|tarántula", "petauro-do-açúcar|sugar glider|petauro del azúcar", "bicho-pau|stick insect|insecto palo", "camaleão|chameleon|camaleón" },
			},
		},
		{
			id = "animals_ocean",
			q = { pt = "Nomeie um animal do oceano", en = "Name an ocean animal", es = "Nombra un animal del océano" },
			a = {
				c = { "tubarão|shark|tiburón", "baleia|whale|ballena", "golfinho|dolphin|delfín" },
				u = { "polvo|octopus|pulpo", "água-viva|jellyfish|medusa", "tartaruga marinha|sea turtle|tortuga marina", "caranguejo|crab|cangrejo", "estrela-do-mar|starfish|estrella de mar" },
				r = { "lula|squid|calamar", "foca|seal|foca", "cavalo-marinho|seahorse|caballito de mar", "arraia/raia|stingray/ray|raya", "orca", "lagosta|lobster|langosta" },
				e = { "peixe-palhaço|clownfish|pez payaso", "baiacu|pufferfish|pez globo", "moreia|moray eel|morena", "peixe-espada|swordfish|pez espada", "narval|narwhal|narval", "leão-marinho|sea lion|león marino" },
				l = { "dragão-marinho|sea dragon|dragón de mar", "lula-gigante|giant squid|calamar gigante", "peixe-lua|sunfish/mola mola|pez luna", "tamboril|anglerfish|rape abisal", "dugongo|dugong|dugongo", "pepino-do-mar|sea cucumber|pepino de mar", "nudibrânquio|nudibranch|nudibranquio" },
			},
		},
		{
			id = "animals_farm",
			q = { pt = "Nomeie um animal de fazenda", en = "Name a farm animal", es = "Nombra un animal de granja" },
			a = {
				c = { "vaca|cow|vaca", "porco|pig|cerdo/chancho", "galinha|chicken/hen|gallina" },
				u = { "cavalo|horse|caballo", "ovelha|sheep|oveja", "cabra/bode|goat|cabra", "pato|duck|pato" },
				r = { "burro/jumento|donkey|burro", "peru|turkey|pavo", "galo|rooster|gallo", "boi/touro|ox/bull|buey/toro", "ganso|goose|ganso" },
				e = { "lhama|llama|llama", "alpaca", "coelho|rabbit|conejo", "codorna|quail|codorniz", "búfalo|buffalo|búfalo", "mula|mule|mula" },
				l = { "avestruz|ostrich|avestruz", "pavão|peacock|pavo real", "iaque|yak|yak", "galinha-d'angola|guinea fowl|gallina de Guinea", "bicho-da-seda|silkworm|gusano de seda", "abelha|bee|abeja" },
			},
		},
		{
			id = "animals_bird",
			q = { pt = "Nomeie uma ave", en = "Name a bird", es = "Nombra un ave" },
			a = {
				c = { "papagaio|parrot|loro", "pombo|pigeon|paloma", "águia|eagle|águila" },
				u = { "coruja|owl|búho", "pinguim|penguin|pingüino", "galinha|chicken|gallina", "arara|macaw|guacamayo", "beija-flor|hummingbird|colibrí" },
				r = { "tucano|toucan|tucán", "flamingo|flamingo|flamenco", "falcão|falcon/hawk|halcón", "pardal|sparrow|gorrión", "corvo|crow/raven|cuervo", "cisne|swan|cisne" },
				e = { "pelicano|pelican|pelícano", "avestruz|ostrich|avestruz", "urubu|vulture|buitre", "pica-pau|woodpecker|pájaro carpintero", "bem-te-vi|great kiskadee|bienteveo", "gaivota|seagull|gaviota", "emu|emu|emú" },
				l = { "albatroz|albatross|albatros", "kiwi", "casuar|cassowary|casuario", "quetzal", "martim-pescador|kingfisher|martín pescador", "dodô|dodo|dodo", "ave-lira|lyrebird|ave lira", "harpia/gavião-real|harpy eagle|águila harpía" },
			},
		},
		{
			id = "animals_insect",
			q = { pt = "Nomeie um inseto", en = "Name an insect", es = "Nombra un insecto" },
			a = {
				c = { "formiga|ant|hormiga", "abelha|bee|abeja", "mosca|fly|mosca", "barata|cockroach/roach|cucaracha" },
				u = { "borboleta|butterfly|mariposa", "mosquito/pernilongo|mosquito|mosquito/zancudo", "joaninha|ladybug|mariquita", "grilo|cricket|grillo" },
				r = { "gafanhoto|grasshopper|saltamontes", "besouro|beetle|escarabajo", "libélula|dragonfly|libélula", "vespa/marimbondo|wasp|avispa", "cupim|termite|termita" },
				e = { "louva-a-deus|praying mantis/mantis|mantis religiosa", "vagalume|firefly|luciérnaga", "cigarra|cicada|cigarra", "mariposa|moth|polilla", "pulga|flea|pulga", "piolho|louse/lice|piojo" },
				l = { "bicho-pau|stick insect|insecto palo", "besouro-hércules|hercules beetle|escarabajo hércules", "percevejo|stink bug|chinche", "tesourinha|earwig|tijereta", "esperança|katydid|esperanza", "bicho-da-seda|silkworm|gusano de seda", "barbeiro|kissing bug|vinchuca" },
			},
		},
		{
			id = "animals_jungle",
			q = { pt = "Nomeie um animal da selva", en = "Name a jungle animal", es = "Nombra un animal de la selva" },
			a = {
				c = { "macaco|monkey|mono", "leão|lion|león", "tigre|tiger|tigre" },
				u = { "onça/onça-pintada|jaguar|jaguar/yaguar", "cobra|snake|serpiente", "gorila|gorilla|gorila", "elefante|elephant|elefante", "papagaio|parrot|loro" },
				r = { "jacaré|alligator/caiman|caimán/yacaré", "sucuri/anaconda|anaconda|anaconda", "tucano|toucan|tucán", "preguiça|sloth|perezoso", "leopardo|leopard|leopardo", "chimpanzé|chimpanzee|chimpancé" },
				e = { "capivara|capybara|capibara/carpincho", "anta|tapir|tapir", "orangotango|orangutan|orangután", "sapo-flecha|poison dart frog|rana dardo", "tamanduá|anteater|oso hormiguero", "jiboia|boa|boa" },
				l = { "ocapi|okapi|okapi", "pirarucu|arapaima|arapaima/paiche", "boto-cor-de-rosa|pink river dolphin|delfín rosado", "társio|tarsier|tarsero", "pangolim|pangolin|pangolín", "mico-leão-dourado|golden lion tamarin|tití león dorado", "harpia|harpy eagle|águila harpía" },
			},
		},
		{
			id = "animals_cold",
			q = { pt = "Nomeie um animal que vive no frio", en = "Name an animal that lives in the cold", es = "Nombra un animal que vive en el frío" },
			a = {
				c = { "pinguim|penguin|pingüino", "urso-polar|polar bear|oso polar" },
				u = { "foca|seal|foca", "morsa|walrus|morsa", "raposa-do-ártico|arctic fox|zorro ártico", "lobo|wolf|lobo" },
				r = { "rena|reindeer|reno", "baleia|whale|ballena", "coruja-das-neves|snowy owl|búho nival", "orca", "alce|moose|alce" },
				e = { "leopardo-das-neves|snow leopard|leopardo de las nieves", "lebre-ártica|arctic hare|liebre ártica", "boi-almiscarado|musk ox|buey almizclero", "narval|narwhal|narval", "iaque|yak|yak" },
				l = { "beluga", "arminho|ermine/stoat|armiño", "carcaju|wolverine|glotón", "lemingue|lemming|lemming", "krill", "foca-leopardo|leopard seal|foca leopardo", "tardígrado|tardigrade/water bear|tardígrado" },
			},
		},
		{
			id = "animals_wings",
			q = { pt = "Nomeie um animal que voa mas NÃO é ave", en = "Name an animal that flies but is NOT a bird", es = "Nombra un animal que vuela pero NO es ave" },
			a = {
				c = { "morcego|bat|murciélago", "abelha|bee|abeja", "mosca|fly|mosca" },
				u = { "borboleta|butterfly|mariposa", "mosquito", "libélula|dragonfly|libélula", "joaninha|ladybug|mariquita" },
				r = { "vespa|wasp|avispa", "mariposa|moth|polilla", "barata|cockroach|cucaracha", "besouro|beetle|escarabajo" },
				e = { "esquilo-voador|flying squirrel|ardilla voladora", "peixe-voador|flying fish|pez volador", "raposa-voadora|flying fox|zorro volador", "cupim|termite|termita" },
				l = { "colugo|colugo/flying lemur|colugo", "dragão-voador|draco lizard/flying dragon|dragón volador", "cobra-voadora|flying snake|serpiente voladora", "lula-voadora|flying squid|calamar volador", "pterossauro|pterosaur/pterodactyl|pterosaurio" },
			},
		},
		{
			id = "animals_big",
			q = { pt = "Nomeie um animal gigante", en = "Name a huge animal", es = "Nombra un animal gigante" },
			a = {
				c = { "elefante|elephant|elefante", "baleia|whale|ballena", "girafa|giraffe|jirafa" },
				u = { "rinoceronte|rhino/rhinoceros|rinoceronte", "hipopótamo|hippo/hippopotamus|hipopótamo", "baleia-azul|blue whale|ballena azul", "tubarão-baleia|whale shark|tiburón ballena" },
				r = { "dinossauro|dinosaur|dinosaurio", "urso|bear|oso", "gorila|gorilla|gorila", "crocodilo|crocodile|cocodrilo", "mamute|mammoth|mamut" },
				e = { "lula-gigante|giant squid|calamar gigante", "alce|moose|alce", "bisão|bison|bisonte", "morsa|walrus|morsa", "anaconda/sucuri|anaconda|anaconda" },
				l = { "megalodon|megalodon|megalodón", "elefante-marinho|elephant seal|elefante marino", "tubarão-frade|basking shark|tiburón peregrino", "argentinossauro|argentinosaurus|argentinosaurio", "dragão-de-komodo|komodo dragon|dragón de komodo", "baleia-cachalote/cachalote|sperm whale|cachalote" },
			},
		},
		{
			id = "animals_extinct",
			q = { pt = "Nomeie um animal extinto", en = "Name an extinct animal", es = "Nombra un animal extinto" },
			a = {
				c = { "dinossauro|dinosaur|dinosaurio", "tiranossauro/t-rex|t-rex/tyrannosaurus|tiranosaurio" },
				u = { "mamute|mammoth|mamut", "dodô|dodo|dodo", "tigre-dente-de-sabre|saber-toothed tiger/smilodon|tigre dientes de sable" },
				r = { "megalodon|megalodon|megalodón", "velociraptor", "triceratops|triceratops|tricerátops", "pterodáctilo|pterodactyl|pterodáctilo" },
				e = { "tigre-da-tasmânia/tilacino|tasmanian tiger/thylacine|tigre de tasmania", "preguiça-gigante|giant sloth|perezoso gigante", "estegossauro|stegosaurus|estegosaurio", "braquiossauro|brachiosaurus|braquiosaurio" },
				l = { "moa", "auroque|aurochs|uro", "pombo-passageiro|passenger pigeon|paloma migratoria", "vaca-marinha-de-steller|steller's sea cow|vaca marina de steller", "quagga|quagga|cuaga", "arara-azul-pequena|glaucous macaw|guacamayo glauco", "alca-gigante|great auk|alca gigante" },
			},
		},
	},
}
