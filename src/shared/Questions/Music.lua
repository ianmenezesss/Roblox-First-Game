return {
	id = "music",
	icon = "🎵",
	name = { pt = "Música", en = "Music", es = "Música" },
	questions = {
		{
			id = "music_instrument",
			q = { pt = "Nomeie um instrumento musical", en = "Name a musical instrument", es = "Nombra un instrumento musical" },
			a = {
				c = { "violão|acoustic guitar|guitarra acústica", "guitarra|guitar/electric guitar|guitarra", "piano", "bateria|drums/drum kit|batería" },
				u = { "violino|violin|violín", "flauta|flute|flauta", "baixo|bass|bajo", "teclado|keyboard|teclado", "saxofone|saxophone/sax|saxofón" },
				r = { "trompete|trumpet|trompeta", "ukulele|ukulele|ukelele", "gaita|harmonica|armónica", "violoncelo|cello|violonchelo", "pandeiro|tambourine/pandeiro|pandereta", "harpa|harp|arpa", "clarinete|clarinet|clarinete" },
				e = { "sanfona/acordeão|accordion|acordeón", "cavaquinho", "xilofone|xylophone|xilófono", "trombone|trombone|trombón", "tuba", "berimbau", "banjo", "órgão|organ|órgano" },
				l = { "theremin", "didgeridoo", "sitar", "gaita de foles|bagpipes|gaita", "kalimba", "alaúde|lute|laúd", "oboé|oboe|oboe", "fagote|bassoon|fagot", "cuíca|cuica|cuíca", "shamisen", "erhu", "charango", "koto", "hang/handpan|handpan|handpan" },
			},
		},
		{
			id = "music_genre",
			q = { pt = "Nomeie um gênero musical", en = "Name a music genre", es = "Nombra un género musical" },
			a = {
				c = { "funk", "rock", "pop", "sertanejo" },
				u = { "rap|rap|rap", "hip hop", "samba", "pagode", "trap", "reggaeton|reggaeton|reguetón" },
				r = { "jazz", "eletrônica/eletrônico|electronic/edm|electrónica", "k-pop/kpop", "mpb", "reggae", "forró|forro|forró", "metal/heavy metal" },
				e = { "blues", "música clássica/clássica|classical|música clásica", "country", "bossa nova", "axé|axe|axé", "salsa", "punk", "gospel", "lo-fi/lofi" },
				l = { "frevo", "fado", "tango", "cumbia", "flamenco", "bachata", "afrobeat", "dubstep", "j-pop/jpop", "ska", "grunge", "vaporwave", "maracatu", "piseiro", "zouk" },
			},
		},
		{
			id = "music_singer",
			q = { pt = "Nomeie um cantor ou cantora famosa", en = "Name a famous singer", es = "Nombra un cantante famoso" },
			a = {
				c = { "michael jackson", "taylor swift", "anitta" },
				u = { "billie eilish", "the weeknd/weeknd", "bruno mars", "ariana grande", "justin bieber", "beyoncé/beyonce", "bad bunny" },
				r = { "rihanna", "ed sheeran", "lady gaga", "shakira", "drake", "dua lipa", "freddie mercury", "elvis/elvis presley" },
				e = { "adele", "eminem", "madonna", "marília mendonça/marilia mendonca", "luan santana", "roberto carlos", "ivete sangalo/ivete", "rosalía/rosalia", "karol g" },
				l = { "elis regina", "tim maia", "cazuza", "cássia eller/cassia eller", "édith piaf/edith piaf", "nina simone", "caetano veloso/caetano", "gilberto gil", "björk/bjork", "frank sinatra/sinatra", "celia cruz" },
			},
		},
		{
			id = "music_band",
			q = { pt = "Nomeie uma banda ou grupo musical", en = "Name a band or music group", es = "Nombra una banda o grupo musical" },
			a = {
				c = { "beatles/the beatles", "bts", "queen" },
				u = { "blackpink", "coldplay", "imagine dragons", "linkin park", "nirvana", "metallica" },
				r = { "acdc", "guns n' roses/guns n roses", "maroon 5", "one direction", "red hot chili peppers/rhcp", "legião urbana/legiao urbana", "mamonas assassinas" },
				e = { "pink floyd", "led zeppelin", "rolling stones/the rolling stones", "arctic monkeys", "abba", "twice", "stray kids", "paralamas do sucesso/paralamas", "titãs/titas" },
				l = { "sepultura", "daft punk", "radiohead", "kraftwerk", "gorillaz", "babymetal", "os mutantes/mutantes", "soda stereo", "maneskin/måneskin", "the strokes", "tame impala", "ramones" },
			},
		},
		{
			id = "music_word",
			q = { pt = "Nomeie algo que você encontra num show", en = "Name something you find at a concert", es = "Nombra algo que encuentras en un concierto" },
			a = {
				c = { "palco|stage|escenario", "microfone|microphone/mic|micrófono", "cantor|singer|cantante" },
				u = { "luzes|lights|luces", "caixa de som|speaker/speakers|bocina/altavoz", "público|crowd/audience|público", "ingresso|ticket|entrada/boleto", "guitarra|guitar|guitarra" },
				r = { "telão|big screen|pantalla gigante", "segurança|security guard|seguridad", "fumaça|smoke/fog machine|humo", "camiseta|t-shirt/merch|camiseta", "bebida|drinks|bebidas", "fila|line/queue|fila" },
				e = { "confete|confetti|confeti", "pulseira|wristband|pulsera", "laser|laser|láser", "setlist", "roadie", "fogos|fireworks|fuegos artificiales", "camarote|vip box|palco vip" },
				l = { "mesa de som|mixing desk/soundboard|mesa de mezclas", "retorno|monitor/stage monitor|monitor", "pirotecnia|pyrotechnics|pirotecnia", "palheta|guitar pick|púa", "mosh pit/roda punk|mosh pit|mosh", "protetor auricular|earplugs|tapones para los oídos", "lightstick", "grade|barricade|valla" },
			},
		},
		{
			id = "music_dance",
			q = { pt = "Nomeie um tipo de dança", en = "Name a type of dance", es = "Nombra un tipo de baile" },
			a = {
				c = { "balé|ballet|ballet", "funk", "samba" },
				u = { "hip hop", "forró|forro|forró", "salsa", "tango", "valsa|waltz|vals" },
				r = { "breakdance/break", "frevo", "zumba", "sapateado|tap dance|claqué", "dança do ventre|belly dance|danza del vientre", "k-pop|kpop dance|baile kpop" },
				e = { "flamenco", "bachata", "zouk", "axé|axe|axé", "quadrilha|square dance|cuadrilla", "lambada", "jazz" },
				l = { "haka", "kathak", "bharatanatyam", "polca|polka|polca", "lindy hop", "voguing/vogue", "krump", "carimbó/carimbo", "cueca", "sirtaki", "kizomba", "dança irlandesa|irish dance|danza irlandesa" },
			},
		},
	},
}
