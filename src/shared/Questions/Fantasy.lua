return {
	id = "fantasy",
	icon = "🐉",
	name = { pt = "Mitologia e Fantasia", en = "Myths & Fantasy", es = "Mitología y Fantasía" },
	questions = {
		{
			id = "fantasy_creature",
			q = { pt = "Nomeie uma criatura mitológica ou fantástica", en = "Name a mythical or fantasy creature", es = "Nombra una criatura mitológica o fantástica" },
			a = {
				c = { "dragão|dragon|dragón", "unicórnio|unicorn|unicornio", "sereia|mermaid|sirena" },
				u = { "vampiro|vampire|vampiro", "lobisomem|werewolf|hombre lobo", "fada|fairy|hada", "fênix|phoenix|fénix", "zumbi|zombie|zombi" },
				r = { "centauro|centaur|centauro", "pégaso|pegasus|pegaso", "grifo|griffin|grifo", "minotauro|minotaur|minotauro", "medusa", "duende|goblin|duende", "elfo|elf|elfo" },
				e = { "hidra|hydra|hidra", "kraken", "ciclope|cyclops|cíclope", "quimera|chimera|quimera", "troll", "basilisco|basilisk|basilisco", "esfinge|sphinx|esfinge", "yeti/pé-grande|yeti/bigfoot|yeti/pie grande" },
				l = { "kitsune", "wendigo", "banshee", "golem|golem|gólem", "mapinguari", "boitatá|boitata|boitatá", "chupacabra", "leviatã|leviathan|leviatán", "tengu", "kappa", "nagual", "manticora|manticore|mantícora", "nuckelavee", "qilin" },
			},
		},
		{
			id = "fantasy_god",
			q = { pt = "Nomeie um deus ou deusa de alguma mitologia", en = "Name a god or goddess from any mythology", es = "Nombra un dios o diosa de alguna mitología" },
			a = {
				c = { "zeus", "thor", "poseidon/poseidon|poseidon|poseidón" },
				u = { "hades", "odin", "loki", "atena/athena|athena|atenea", "ares" },
				r = { "afrodite|aphrodite|afrodita", "apolo|apollo|apolo", "hermes", "anúbis|anubis|anubis", "rá|ra|ra", "cronos|kronos|cronos" },
				e = { "ártemis|artemis|artemisa", "hera", "freya/freyja", "osíris|osiris|osiris", "tupã|tupa|tupá", "shiva", "ganesha", "quetzalcóatl|quetzalcoatl|quetzalcóatl", "iemanjá|yemaya|yemayá" },
				l = { "amaterasu", "susanoo", "anansi", "huitzilopochtli", "inti", "pachamama", "tyr", "baldur", "xangô|shango|changó", "oxóssi|oxossi|oshosi", "hefesto|hephaestus|hefesto", "dionísio|dionysus|dioniso", "nut", "sekhmet", "hel" },
			},
		},
		{
			id = "fantasy_folk",
			q = { pt = "Nomeie um personagem de lenda ou folclore", en = "Name a character from a legend or folklore", es = "Nombra un personaje de leyenda o folclore" },
			a = {
				c = { "saci/saci-pererê|saci|saci", "papai noel|santa claus/santa|papá noel/santa claus", "curupira" },
				u = { "mula sem cabeça|headless mule|mula sin cabeza", "iara/sereia iara|iara|iara", "boto cor-de-rosa/boto|pink dolphin|boto rosado", "rei arthur|king arthur|rey arturo", "robin hood", "coelhinho da páscoa|easter bunny|conejo de pascua" },
				r = { "cuca", "lobisomem|werewolf|hombre lobo", "bicho-papão|boogeyman|el coco/el cuco", "chupacabra", "fada do dente|tooth fairy|ratoncito pérez/hada de los dientes", "la llorona", "drácula|dracula|drácula" },
				e = { "boitatá|boitata|boitatá", "caipora", "pé-grande|bigfoot|pie grande", "monstro do lago ness/nessie|loch ness monster|monstruo del lago ness", "krampus", "baba yaga", "anansi", "rumpelstiltskin" },
				l = { "matinta pereira/matinta", "negrinho do pastoreio", "el silbón/silbon", "la patasola", "pombero", "kuchisake-onna", "rusalka", "slender man", "momotaro", "sun wukong/rei macaco|monkey king/sun wukong|rey mono", "mothman/homem-mariposa", "pishtaco" },
			},
		},
		{
			id = "fantasy_hero",
			q = { pt = "Nomeie um herói da mitologia grega", en = "Name a hero from Greek mythology", es = "Nombra un héroe de la mitología griega" },
			a = {
				c = { "hércules|hercules/heracles|hércules", "aquiles|achilles|aquiles" },
				u = { "perseu|perseus|perseo", "ulisses/odisseu|odysseus/ulysses|ulises/odiseo", "teseu|theseus|teseo", "jasão|jason|jasón" },
				r = { "ícaro|icarus|ícaro", "orfeu|orpheus|orfeo", "heitor|hector|héctor", "páris|paris|paris", "belerofonte|bellerophon|belerofonte" },
				e = { "atalanta", "agamenon|agamemnon|agamenón", "ájax|ajax|áyax", "pátroclo|patroclus|patroclo", "dédalo|daedalus|dédalo", "eneias|aeneas|eneas" },
				l = { "meleagro|meleager|meleagro", "cadmo|cadmus|cadmo", "peleu|peleus|peleo", "hipólita|hippolyta|hipólita", "castor", "pólux|pollux|pólux", "télamo|telamon|telamón", "orestes", "diomedes", "penélope|penelope|penélope" },
			},
		},
		{
			id = "fantasy_magic_item",
			q = { pt = "Nomeie um objeto mágico", en = "Name a magical object", es = "Nombra un objeto mágico" },
			a = {
				c = { "varinha|wand|varita", "vassoura|broom/broomstick|escoba", "lâmpada mágica|magic lamp|lámpara mágica" },
				u = { "anel|ring|anillo", "bola de cristal|crystal ball|bola de cristal", "tapete voador|flying carpet|alfombra voladora", "poção|potion|poción", "espelho mágico|magic mirror|espejo mágico" },
				r = { "excalibur", "capa da invisibilidade|invisibility cloak|capa de invisibilidad", "chapéu de mago|wizard hat|sombrero de mago", "martelo do thor/mjolnir|mjolnir|mjolnir", "livro de feitiços|spellbook|libro de hechizos", "pedra filosofal|philosopher's stone|piedra filosofal" },
				e = { "manopla do infinito|infinity gauntlet|guantelete del infinito", "caixa de pandora|pandora's box|caja de pandora", "santo graal|holy grail|santo grial", "sapatinho de cristal|glass slipper|zapatilla de cristal", "feijões mágicos|magic beans|frijoles mágicos", "tridente|trident|tridente" },
				l = { "velocino de ouro|golden fleece|vellocino de oro", "egide|aegis|égida", "gungnir", "caldeirão|cauldron|caldero", "elmo de hades|helm of darkness|yelmo de hades", "sandálias aladas|winged sandals|sandalias aladas", "runa|rune|runa", "amuleto|amulet|amuleto", "ampulheta|hourglass|reloj de arena", "chave do tempo|time turner|giratiempo", "orbe|orb|orbe" },
			},
		},
	},
}
