class_name Fase5
extends Fase
## Fase 5 do Modo História: "A faixa 1". A primeira faixa do disco é a voz da
## Zaíra, gravada há quatro anos para uma exposição. O detetive descobre como uma
## voz doada para uma coisa foi parar em outra. Pessoas, museu e empresa são
## inventados; o que é real está em REAL, com as fontes.

enum {FAIXA, MUSEU, ONDAS, LOGIN, PROVAS, EMBARCAR, CONVERSA, PENSAR, DESCER, FIM}

const TOTAL := 10
const HERANCA := {
	"teste": ["Do caso anterior: a tarefa da máquina", "O Imitador 3000 copiou a minha voz para ligar para a Dona Lourdes."],
	"contrato": ["Do caso anterior: o contrato", "O Norberto vendia as vozes. O comprador só aparecia por telefone, sem nome."],
}
const PROVAS_DO_ACERVO := ["termo", "acessos", "pedido"]

const PAPEIS := {
	"faixa": {
		"titulo": "FICHA DO DISCO VOZES 3",
		"cor": Color(0.95, 0.93, 0.86),
		"linhas": ["Faixa 1: voz feminina, nove segundos", "Origem: Museu do Olhar, cabine 3", "Data: quatro anos antes das outras", "Qualidade: limpa, sem chiado de telefone"],
		"certa": 1,
		"erradas": {0: "Nove segundos. Eu conheço essa voz há cinquenta anos. Mas de onde tiraram?", 2: "Antes de todas. Ela foi a primeira. Falta saber onde.", 3: "Sem chiado. Então não foi ligação. Foi microfone bom, em lugar bom."},
		"nota": ["A faixa 1", "A voz da Zaíra não foi roubada num telefonema. Foi gravada num museu, com microfone e hora marcada."],
	},
	"exposicao": {
		"titulo": "VOZES DA CIDADE",
		"cor": Color(0.90, 0.88, 1.0),
		"linhas": ["Trezentos moradores contam uma lembrança", "Cada pessoa doou a própria voz", "As vozes só podem ser ouvidas aqui dentro", "Apoio: Fundação de Apoio ao Idoso"],
		"certa": 2,
		"erradas": {0: "Trezentas lembranças. Uma delas é minha também.", 1: "Doou. Doar não é vender. Mas doou para quê?", 3: "A Fundação do Norberto. Ele farejou as vozes aqui primeiro. Mas olhe a regra da casa."},
		"nota": ["A exposição", "As vozes foram doadas para serem ouvidas dentro do museu. Só para isso. Quem pagava o cafezinho era a Fundação do Norberto."],
	},
	"termo": {
		"titulo": "TERMO DE DOAÇÃO DE VOZ",
		"linhas": ["Doadora: Zaíra, tarô e aconselhamento", "Autorizo: ouvir a minha voz nesta exposição", "NÃO autorizo: copiar, vender ou imitar", "Assinado, com uma estrela no lugar do pingo do i"],
		"certa": 2,
		"erradas": {1: "Isso ela deixou. Com gosto. E o que ela não deixou?", 3: "A estrela. Quarenta anos de estrela no lugar do pingo.", 0: "Ela sempre se apresentou assim. Até para o dentista."},
		"nota": ["O termo da Zaíra", "Ela disse sim para uma coisa e não para as outras. Usar um dado para um fim que a pessoa não aceitou se chama desvio de finalidade."],
	},
	"acessos": {
		"titulo": "REGISTRO DE ACESSOS · CÓPIA EM PAPEL",
		"cor": Color(0.86, 0.93, 0.98),
		"linhas": ["irene · ouviu 2 vozes · 14h10", "visitante07 · copiou 300 vozes · 23h47", "visitante07 · apagou o registro · 23h59", "irene · imprimiu tudo, por via das dúvidas · 8h00"],
		"certa": 1,
		"erradas": {0: "A dona da casa, de tarde, duas vozes. Normal.", 2: "Apagou o rastro. Mas antes do rastro tem o crime.", 3: "Abençoado seja quem desconfia de computador."},
		"nota": ["O registro em papel", "visitante07 copiou as trezentas vozes de madrugada e apagou o rastro. A Irene tinha impresso. De novo um acesso emprestado, de novo um 07."],
	},
	"pedido": {
		"titulo": "PEDIDO DE PARCERIA",
		"cor": Color(0.96, 0.92, 1.0),
		"linhas": ["De: Instituto Eterna, último andar da Torre", "Assunto: \"estudar sotaques da região\"", "Plano: vender conversas com quem já se foi", "Resposta do museu: NÃO, com três carimbos"],
		"certa": 2,
		"erradas": {1: "Sotaque. Ninguém copia trezentas vozes à meia-noite por causa de sotaque.", 3: "A Irene disse não. Eles ouviram \"volte mais tarde\".", 0: "Um endereço. Guarde. Mas o que eles querem com as vozes?"},
		"nota": ["O Instituto Eterna", "Eles querem vender conversas com pessoas que já morreram. O museu recusou. As vozes foram copiadas mesmo assim."],
	},
	"cracha_torre": {
		"titulo": "CRACHÁ DE PRESTADOR",
		"cor": Color(0.94, 0.94, 0.99),
		"linhas": ["Torre da Telefonia · elevador de serviço", "Nome: a preencher", "Vale só para segunda-feira, às 6h", "Entregar a encomenda para: V."],
		"certa": 3,
		"erradas": {1: "\"A preencher.\" Nem o nome do rapaz eles quiseram saber.", 2: "Amanhã cedo. Guarde a hora. Mas quem recebe?", 0: "Aquela torre que se vê de qualquer esquina. Escondida no lugar mais alto."},
		"nota": ["O crachá da torre", "O rapaz de capuz entregava tudo para alguém que assina só V., no último andar da Torre da Telefonia."],
	},
}

const REAL := "ACONTECEU DE VERDADE\n• Para a LGPD, um dado só pode ser usado para o fim que foi informado à pessoa. É o princípio da finalidade.\n• Em março de 2023, a área de fiscalização da ANPD concluiu que a LGPD não se aplica a dados de pessoas falecidas. Há juristas que discordam.\n• Mesmo assim existe proteção: o Código Civil (artigo 20) deixa o cônjuge, os pais e os filhos pedirem na Justiça que parem de usar a imagem ou a palavra de quem morreu.\n\nÉ INVENÇÃO DO JOGO\nO museu, a exposição, o Instituto Eterna e todas as pessoas.\nFontes: Lei 13.709/2018 (art. 6º), Nota Técnica 3/2023 da ANPD, Teletime (17/3/2023), Migalhas e Código Civil."

const QUADRO := {
	"centros": {
		"voz": ["A voz dela", 92, 196, Color(0.82, 0.62, 1.0)],
		"museu": ["O museu", 128, 94, Color(0.55, 0.80, 1.0)],
		"copia": ["A cópia", 246, 72, Color(1.0, 0.60, 0.40)],
		"maquina": ["A máquina", 394, 72, Color(0.5, 1.0, 0.88)],
		"eterna": ["Eterna", 512, 94, Color(1.0, 0.72, 0.90)],
		"v": ["V.", 548, 196, Color(0.95, 0.45, 0.50)],
	},
	"ligacoes": {
		"onda": ["A gravação", "voz", "é", "Três minutos e doze. Eles ficaram com nove segundos e jogaram fora o resto."],
		"exposicao": ["Exposição", "museu", "regra do", "Só aqui dentro. Estava escrito na parede."],
		"termo": ["Termo", "museu", "entregue ao", "Sim para ouvir. Não para copiar, vender ou imitar."],
		"acessos": ["Registro", "copia", "prova a", "Meia-noite menos treze. Trezentas vozes de uma vez."],
		"faixa": ["Faixa 1", "copia", "saiu da", "A primeira cobaia da máquina foi a voz da Zaíra."],
		"teste": ["Tarefa", "maquina", "ordem para a", "Primeiro ela, depois eu. A máquina aprendeu a falar com a nossa casa."],
		"contrato": ["Contrato", "eterna", "comprador era a", "O comprador sem nome tinha endereço: o último andar."],
		"pedido": ["Pedido", "eterna", "veio da", "Conversa com quem já se foi, com mensalidade."],
		"cracha_torre": ["Crachá", "v", "leva até", "Uma letra só. Da última vez eram duas."],
	},
	"volta": {
		"onda": Vector2(-54, 28), "exposicao": Vector2(-58, -22), "termo": Vector2(-14, -54), "acessos": Vector2(-34, -46), "faixa": Vector2(34, -46),
		"teste": Vector2(0, -50), "contrato": Vector2(8, -56), "pedido": Vector2(56, -30), "cracha_torre": Vector2(60, 6),
	},
	"caminho": [
		["voz", "museu", "doada ao", ["termo"]],
		["museu", "copia", "traído por uma", ["acessos"]],
		["copia", "maquina", "ensinou", ["faixa", "teste"]],
		["maquina", "eterna", "comprada pela", ["contrato", "pedido"]],
		["eterna", "v", "obedece a", ["cracha_torre"]],
	],
	"rotulos": {0: Vector2(34, 4), 4: Vector2(-34, 4)},
	"conclusao": "A voz doada ao museu foi copiada, ensinou a máquina e virou mercadoria da Eterna.",
}

const WELLINGTON := Vector3(-5.2, 0.16, -88.3)
const BANCO_DO_ONIBUS := Vector3(2.45, 0, 0.5)

var papos: Array = []
var falou_ajudantes := false
var viu_salao := false
var _sombra: MeshInstance3D


func _init() -> void:
	numero = 5
	titulo = "FASE 5 · A FAIXA 1"
	convite = "A tenda sumiu. Ficou um disco, e na primeira faixa a voz da Zaíra.\n\nDescubra onde ela foi gravada, quem copiou e para quê. Uma voz doada para uma coisa não pode virar outra.\n\nDesta vez não tem tenda para descansar. Se a cabeça pesar, procure um banco de ônibus."
	papeis = PAPEIS
	total = TOTAL
	fim = FIM
	quadro = QUADRO
	salas = ["olho", "acervo", "onibus"]
	portas = {"olho": "olho", "acervo": "olho", "onibus": "onibus"}
	entradas = {"olho": Vector3(-8.4, 0, 2.2), "olho<acervo": Vector3(8.5, 0, 1.6), "acervo": Vector3(-4.7, 0, 1.6), "onibus": Vector3(0.2, 0, 1.8)}
	moto_em = [Vector3(-0.9, 0.16, -85.2), Vector3(0.7, 0, -1)]
	inicio = [Vector3(-4.0, 0, -84.6), Vector3(0.5, 0, -1)]
	meias = {"olho": 9.6, "acervo": 5.7, "onibus": 6.7}
	meias_camera = {"olho": 6.9, "acervo": 3.0, "onibus": 3.9}
	pisos = {"olho": "piso", "acervo": "piso", "onibus": "piso"}
	chove = false
	ceu = [Color(0.62, 0.68, 0.76), Color(0.78, 0.82, 0.87), 0.002]
	luz_geral = [Color(0.95, 0.97, 1.0), 1.0]
	luz_da_rua = "praca"
	som_da_rua = -40.0
	longe = 420.0
	pensar_em = {"pos": BANCO_DO_ONIBUS, "olha": Vector3(0, 0, 1), "fixa": [Vector3(2.75, 1.5, 3.5), Vector3(2.7, 1.25, 0.5)], "volta": Vector3(2.4, 0, 1.6), "virado": Vector3(-0.6, 0, 1), "alma": Vector3(3.65, 0, 0.85), "alma_olha": Vector3(-0.5, 0, 1)}


func criar_rua() -> Quadra3D:
	return Museu3D.new()


func guardar() -> Dictionary:
	return super().merged({"papos": papos, "ajudantes": falou_ajudantes, "salao": viu_salao})


func recuperar(ler: Callable) -> void:
	super(ler)
	papos = ler.call("papos", [])
	falou_ajudantes = ler.call("ajudantes", false)
	viu_salao = ler.call("salao", false)


func trilha_de(lugar: String) -> String:
	return "zaira" if lugar == "onibus" and etapa >= PENSAR else "ultima_ficha"


# ---------------------------------------------------------------- gente e bichos

func enfeitar() -> void:
	_trazer_caramelo(4)
	_soltar_bichos([["caramelo", Vector3(2.0, 0.16, -92.5), Vector3(0.3, 0, 1)], ["malhado", Vector3(5.2, 0.16, -101.8), Vector3(-1, 0, 0.4)]])
	_soltar_passeio([["pedestre_d", -2.3, 100.0, 92.0, 110.0, 1.0], ["pedestre_c", 2.3, 97.0, 88.0, 110.0, -1.0]])


func mover(dt: float, _quem: String) -> void:
	_mover_bichos_soltos(dt)


func mover_dentro(_dt: float, casa: Quadra3D) -> void:
	(casa as Museu3D).correndo = etapa < DESCER
	(casa as Museu3D).animar(h.lugar, h.tempo_real())


# ---------------------------------------------------------------- andamento

func objetivo() -> String:
	match etapa:
		FAIXA:
			return "Leia a ficha do disco com o Wellington"
		MUSEU:
			return "Leia o texto da exposição" if h.lugar == "olho" else "Suba a rampa e entre no museu"
		ONDAS:
			return "Compare a faixa 1 com as cabines de escuta"
		LOGIN:
			return "Consiga entrar no acervo do jeito certo"
		PROVAS:
			return "Procure provas no acervo (%d de 3)" % _tem()
		EMBARCAR:
			return "Corra até a estação-tubo: o ônibus das cinco"
		CONVERSA:
			return "Fale com o rapaz de capuz"
		PENSAR:
			return "Sente num banco e ligue as provas"
		DESCER:
			return "Desça na estação"
	return "Fase concluída"


func _tem() -> int:
	return PROVAS_DO_ACERVO.filter(func(p): return pistas.has(p)).size()


func alvo(lugar: String) -> Vector3:
	var destino := "rua"
	match etapa:
		MUSEU, ONDAS, LOGIN:
			destino = "olho"
		PROVAS:
			destino = "acervo"
		CONVERSA, PENSAR:
			destino = "onibus"
	if lugar == "rua":
		match etapa:
			FAIXA:
				return WELLINGTON
			EMBARCAR, CONVERSA, PENSAR:
				return h.rua.portas["onibus"]
			DESCER, FIM:
				return Vector3.INF
		return h.rua.portas["olho"]
	if lugar != destino and not (lugar == "olho" and destino == "acervo"):
		return {"olho": Vector3(-9.0, 0, 0.5), "acervo": Vector3(-5.2, 0, 0.5), "onibus": Vector3(0, 0, 0.5)}[lugar]
	match etapa:
		MUSEU:
			return Vector3(-0.95, 0, 0.7)
		ONDAS:
			return Vector3(5.5, 0, 0.8)
		LOGIN:
			return Vector3(8.7, 0, 0.5)
		PROVAS:
			return Vector3(8.7, 0, 0.5) if lugar == "olho" else Vector3.INF
		CONVERSA:
			return Vector3(-4.75, 0, 0.6)
		PENSAR:
			return BANCO_DO_ONIBUS
	return Vector3.INF


func pontos(lugar: String) -> Array:
	var l: Array = []
	match lugar:
		"rua":
			l = [
				{"id": "p_olho", "pos": Vector3(0, 1.6, -Museu3D.PORTA_DO_OLHO), "texto": "Entrar no museu", "acao": h.entrar.bind("olho"), "alto": 2.2, "raio": 2.4},
				{"id": "p_onibus", "pos": h.rua.portas["onibus"], "texto": "Entrar na estação-tubo", "acao": _estacao, "alto": 2.2, "raio": 1.8},
				{"id": "cida", "boneco": "cida", "vira": Vector3(-1, 0, 0.3), "pos": Vector3(6.9, 0.16, -91.3), "texto": "Falar com a Dona Cida", "acao": _cida, "ao_lado": Vector3(5.4, 0, -91.0), "alto": 1.85, "raio": 2.0},
				{"id": "amina", "boneco": "amina", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": Vector3(3.6, 0.16, -88.0), "texto": "Falar com a estudante", "acao": _amina, "ao_lado": Vector3(2.2, 0, -87.4), "alto": 1.5, "raio": 2.0},
				_olhar(Vector3(7.6, 1.6, -99.0), "Olhar a escultura", ["Três aros, um dentro do outro. Podia ser a órbita de um planeta ou o resto de uma mola de colchão.", "Arte boa é assim. Deixa a pessoa trabalhar."]).merged({"raio": 2.6}),
				_olhar(Vector3(-2.75, 1.4, -109.6), "Ver o cartaz da exposição", ["\"Trezentas lembranças para ouvir.\" Ela vinha aqui todo domingo. Eu ficava no banco, lendo manual de impressora."]),
				_olhar(Vector3(3.4, 1.0, -111.2), "Olhar a torre no horizonte", ["A Torre da Telefonia. No meu tempo, todo telefonema da cidade passava por ali.", "Hoje só tem mirante. Dizem."]),
			]
			if etapa == FAIXA or etapa == MUSEU:
				l.append({"id": "wellington", "boneco": "wellington", "fone": true, "vira": Vector3(1, 0, 0.3), "pos": WELLINGTON, "texto": "Falar com o Wellington", "acao": _wellington, "ao_lado": Vector3(-3.6, 0, -87.9), "alto": 1.95, "raio": 2.0, "peso": -0.6})
				l.append(_papel("faixa", WELLINGTON + Vector3(0.62, 0.95, 0.55), "Ler a ficha do disco").merged({"peso": 0.4}))
			if not caramelo:
				l.append({"id": "caramelo", "bicho": "caramelo", "pos": Vector3(2.0, 0.4, -92.5), "texto": "Fazer carinho", "acao": _fazer_carinho, "alto": 0.5, "raio": 1.6, "peso": 0.2})
			l.append({"id": "malhado", "pos": Vector3(5.2, 0.4, -101.8), "texto": "Cumprimentar o gato", "acao": _gato, "alto": 0.5, "raio": 1.5, "peso": 0.2})
		"olho":
			l = [
				{"id": "sai", "pos": Vector3(-9.2, 0, 0.5), "texto": "Sair para a rampa", "acao": h.entrar.bind("rua"), "alto": 2.3, "raio": 1.5},
				{"id": "rodgers", "boneco": "rodgers", "vira": Vector3(0.15, 0, -1), "pos": Vector3(-6.3, 0, 1.75), "texto": "Pedir uma dica ao Rodgers" if conhece_rodgers else "Falar com o Rodgers", "acao": _rodgers, "ao_lado": Vector3(-5.1, 0, 2.6), "alto": 1.95, "raio": 1.9, "peso": -0.2},
				{"id": "ajudante_a", "boneco": "ajudante_a", "vira": Vector3(0.3, 0, -1), "pos": Vector3(-7.15, 0, 1.55), "texto": "Falar com os ajudantes", "acao": _ajudantes, "ao_lado": Vector3(-7.6, 0, 2.7), "alto": 1.5, "raio": 1.6},
				{"id": "ajudante_b", "boneco": "ajudante_b", "vira": Vector3(-0.3, 0, -1), "pos": Vector3(-5.45, 0, 1.4), "texto": "Falar com os ajudantes", "acao": _ajudantes, "ao_lado": Vector3(-4.5, 0, 2.4), "alto": 1.45, "raio": 1.5, "peso": 0.3},
				_papel("exposicao", Vector3(-0.95, 1.35, 0.62), "Ler o texto da exposição"),
				{"id": "cabine_1", "pos": Vector3(0.9, 1.3, 0.6), "texto": "Ouvir a cabine 1", "acao": _cabine.bind(1), "alto": 1.0},
				{"id": "cabine_2", "pos": Vector3(3.2, 1.3, 0.6), "texto": "Ouvir a cabine 2", "acao": _cabine.bind(2), "alto": 1.0},
				{"id": "cabine_3", "pos": Vector3(5.5, 1.3, 0.6), "texto": "Ouvir a cabine 3", "acao": _cabine.bind(3), "alto": 1.0},
				{"id": "p_acervo", "pos": Vector3(8.7, 0, 0.4), "texto": "Chamar o elevador do acervo", "acao": _elevador, "alto": 2.3, "raio": 1.5},
				_olhar(Vector3(-2.9, 1.2, 0.9), "Olhar o pinhão gigante", ["\"Pinhão nº 1, bronze.\" Um pinhão do meu tamanho. Ia dar trabalho para descascar."]),
			]
			if etapa < EMBARCAR:
				l.append({"id": "violeta", "boneco": "violeta", "vira": Vector3(-0.3, 0, 1), "pos": Vector3(7.1, 0, 1.3), "texto": "Falar com a Violeta", "acao": _violeta, "ao_lado": Vector3(6.6, 0, 2.9), "alto": 1.9, "raio": 1.7, "peso": -0.1})
		"acervo":
			l = [
				{"id": "sai", "pos": Vector3(-5.3, 0, 0.4), "texto": "Voltar ao salão", "acao": h.entrar.bind("olho"), "alto": 2.1, "raio": 1.5},
				{"id": "irene", "boneco": "irene", "vira": Vector3(0.1, 0, 1), "pos": Vector3(-0.7, 0, 0.42), "texto": "Falar com a Irene", "acao": _irene, "ao_lado": Vector3(-0.8, 0, 2.5), "alto": 1.85, "raio": 2.2, "peso": -0.8},
				_olhar(Vector3(1.5, 1.3, 0.5), "Olhar o gravador de rolo", ["Ele gira devagar, sem pressa de chegar a lugar nenhum.", "Este grava e esquece que gravou. Os novos gravam e vendem."]),
			]
			if etapa >= PROVAS and "viuvo" in papos:
				l.append(_papel("termo", Vector3(-1.1, 0.86, 1.15), "Ler o termo de doação").merged({"peso": 0.2 if pistas.has("termo") else -0.3}))
				l.append(_papel("acessos", Vector3(3.1, 0.95, 0.78), "Ler o registro em papel"))
				l.append(_papel("pedido", Vector3(0.42, 1.72, 0.2), "Ler o pedido no mural").merged({"peso": -0.25}))
		"onibus":
			l = [
				{"id": "sai", "pos": Vector3(0, 0, 0.35), "texto": "Descer", "acao": _descer, "alto": 2.1, "raio": 1.3},
				{"id": "ademir", "boneco": "ademir", "sentado": true, "vira": Vector3(1, 0, 0.12), "pos": Vector3(5.75, 0.02, 1.0), "texto": "Falar com o motorista", "acao": _ademir, "ao_lado": Vector3(4.5, 0, 2.5), "alto": 1.5, "raio": 2.2},
				{"id": "passageira", "boneco": "pedestre_a", "sentado": true, "vira": Vector3(0.2, 0, 1), "pos": Vector3(-2.35, 0.02, 0.5), "texto": "Falar com a passageira", "acao": _passageira, "ao_lado": Vector3(-2.2, 0, 2.2), "alto": 1.5, "raio": 1.7},
			]
			if etapa >= CONVERSA:
				var cara := "davi" if "davi" in papos else "capuz"
				l.append({"id": "davi", "boneco": cara, "sentado": true, "vira": Vector3(0.25, 0, 1), "pos": Vector3(-4.75, 0.02, 0.5), "texto": "Falar com o Davi" if "davi" in papos else "Sentar ao lado do rapaz de capuz", "acao": _davi, "ao_lado": Vector3(-4.4, 0, 2.1), "alto": 1.5, "raio": 1.8, "peso": -0.7})
				if "davi" in papos:
					l.append(_papel("cracha_torre", Vector3(-3.95, 0.62, 0.62), "Ler o crachá").merged({"peso": -0.3}))
			if etapa >= PENSAR:
				l.append({"id": "pensar", "pos": BANCO_DO_ONIBUS + Vector3(0, 0.5, 0.1), "texto": "Sentar e pensar no caso", "acao": _pensar, "alto": 0.7, "raio": 1.6})
	return l


# ---------------------------------------------------------------- na praça

func abertura() -> void:
	for p in HERANCA:
		pistas.append(p)
		Jogo.anotar(p, HERANCA[p][0], HERANCA[p][1], true)
	await _falar([
		["Narrador", "Domingo, três da tarde. Estação Museu. O céu da cor de sempre."],
		["Detetive", "A tenda sumiu ontem à noite. Não deixou rastro nem na grama."],
		["Pensamento", "Uma tenda de quatro metros. Nem eu perco uma tenda de quatro metros."],
		["Detetive", "Mas o disco ficou. E na primeira faixa está a voz da minha mulher."],
	])
	h.hud.objetivo(objetivo())


func entrou(lugar: String) -> void:
	if lugar == "olho" and not viu_salao:
		viu_salao = true
		h.pensa("Ela me trouxe aqui uma vez. Eu reclamei do preço do café. Ela gostou de tudo.", 5.5)
	elif lugar == "onibus" and etapa == EMBARCAR:
		_avancar(CONVERSA)
		h._ao_chegar()
		await _falar([
			["Narrador", "A porta fechou com um suspiro. O biarticulado saiu de novo, comprido e vermelho."],
			["Pensamento", "No fundo. Capuz, mochila, cara de quem não quer ser visto. Eu já corri atrás dele numa noite de chuva."],
		])
	elif lugar == "rua" and etapa == DESCER:
		await _ligacao()


func _examinar(id: String) -> void:
	await super(id)
	if id == "faixa" and etapa == FAIXA and pistas.has(id):
		_avancar(MUSEU)
		h._ao_chegar()
		await _falar([
			["Detetive", "Cabine 3. Museu do Olhar. É ali, no fim da rampa."],
			["Wellington", "Eu limpei o som, mas não mexi em nada. Cópia da cópia, com o original guardado com a delegada."],
			["Detetive", "Você está aprendendo, rapaz."],
		])
	elif id == "exposicao" and etapa == MUSEU and pistas.has(id):
		_avancar(ONDAS)
		await _falar([["Detetive", "Três cabines no salão, e um corte de nove segundos no bolso. Vamos ver onde ele encaixa."]])
	elif id in PROVAS_DO_ACERVO and etapa == PROVAS and _tem() == 3:
		await _pista_do_rapaz()
	elif id == "cracha_torre" and etapa == CONVERSA and pistas.has(id):
		_avancar(PENSAR)
		Jogo.trilha("zaira", 0.0)
		h._ao_chegar()
		await _falar([
			["Davi", "Posso ligar o radinho? É do meu avô. Só pega uma estação."],
			["Narrador", "O radinho chiou e achou uma música mansa. O detetive conhecia aquela música."],
			["Pensamento", "O mantra dela. Numa linha de ônibus. Está bem, Zaíra. Eu sento."],
		])


func _wellington() -> void:
	if etapa == FAIXA:
		await _falar([
			["Wellington", "Tio, ouvi a faixa 1 quarenta vezes. Não é voz de telefone. É voz de estúdio."],
			["Wellington", "Atrás dela tem eco de sala grande e um barulhinho de água."],
			["Detetive", "Água."],
			["Wellington", "A ficha do disco está aqui comigo. Tem uma linha que explica tudo, acho."],
		])
	else:
		await _falar([["Wellington", "Vou ficar por aqui com o fone. Se ouvir alguma coisa esquisita, eu aviso."], ["Pensamento", "Há uma semana ele fazia robô ligar para os outros. Gente muda. Devagar, mas muda."]])


func _cida() -> void:
	await _falar([
		["Dona Cida", "Pipoca de museu é igual à outra, só que a pessoa come pensando."],
		["Dona Cida", "Soube da tenda, meu filho. Que coisa. Sumiu mesmo?"],
		["Detetive", "Sumiu. A senhora viu alguma coisa?"],
		["Dona Cida", "Eu? Imagina. Não vi nada. Ninguém viu nada. Quer pipoca?"],
		["Pensamento", "Ela me deu a pipoca sem cobrar. Suspeito."],
	])


func _amina() -> void:
	await _falar([
		["Amina", "Estou estudando engenharia de som. Vim ouvir as cabines para um trabalho."],
		["Amina", "Sabia que dá para reconhecer um corte só olhando o desenho da onda? É comparar os picos e os silêncios."],
		["Detetive", "Então é como digital de dedo."],
		["Amina", "Quase isso. Por isso voz também pede cuidado. Ela diz quem você é, mesmo sem dizer o nome."],
	])


func _gato() -> void:
	Jogo.som("miado", -4.0)
	await _falar([["Detetive", "Um gato de museu. Passa o dia olhando quadro e não dá opinião."], ["Pensamento", "O crítico perfeito."]])


func _estacao() -> void:
	if etapa < EMBARCAR:
		await _falar([["Detetive", "O biarticulado. Passa de minuto em minuto, mas o meu assunto é do outro lado da água."]])
		return
	if etapa >= FIM:
		await _falar([["Detetive", "Amanhã, às seis. Hoje eu já rodei a cidade inteira."]])
		return
	if etapa == EMBARCAR and not "alcancou" in papos:
		await _atras_do_onibus()
	h.entrar("onibus")


## O ônibus das cinco fecha a porta na cara dele. A moto está ali do lado.
func _atras_do_onibus() -> void:
	Jogo.som("porta")
	await _falar([
		["Narrador", "A porta fechou a um palmo do nariz dele. O biarticulado saiu às cinco em ponto."],
		["Detetive", "Pontual. Logo hoje."],
		["Narrador", "No vidro de trás, um vulto de capuz olhou a praça ficar para longe."],
		["Pensamento", "Vinte e dois metros de ônibus. Eu tenho dois metros de moto. Deve dar."],
	])
	await h.pilotar({
		"tipo": "seguir", "alvo": "onibus", "esquinas": [[1, 4], [2, 4], [2, 3], [3, 3], [3, 2], [2, 2], [2, 1], [1, 1], [1, 2], [0, 2], [0, 3], [0, 4]], "frente": 62.0,
		"inicio": Cidade3D.saida_de(5),
		"titulo": "SIGA O ÔNIBUS DAS CINCO", "texto": "O rapaz de capuz está no biarticulado. Alcance o ônibus e fique perto dele até o motorista ver você.\n\nO mapa mostra o ônibus em vermelho.",
		"perdeu": "O ônibus sumiu entre os prédios. Olhe o ponto vermelho no mapa: cortar caminho pelas praças é permitido. Pela calçada, nem tanto.",
		"falas": {"perto": ["Motorista! Aqui! O velho da moto!", "Encosta! Encosta!"], "longe": ["Vinte e dois metros e some na esquina!", "Volta aqui, jiboia!"]},
		"cena": _parar_o_onibus,
	})
	papos.append("alcancou")


func _parar_o_onibus(p: Pilotagem) -> void:
	var d: Vector3 = p.alvo["dir"]
	var lado := Vector3(-d.z, 0, d.x)
	p.fixa = [p.pos - d * 5.5 + lado * 3.2 + Vector3(0, 2.3, 0), p.pos + d * 7.0 + Vector3(0, 1.2, 0)]
	await _falar([
		["Ademir", "Doutor! Ponto de ônibus é lá atrás!"],
		["Detetive", "Eu perdi o ônibus."],
		["Ademir", "Deu para notar. Sobe, sobe. A moto o meu cunhado leva."],
		["Pensamento", "Setenta anos. Oitenta por hora. A Zaíra não vai ficar sabendo. Ela sempre fica."],
	])


# ---------------------------------------------------------------- no salão

func _rodgers() -> void:
	h.roda = {"Rodgers": h._gente.get("rodgers"), "Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b")}
	if not conhece_rodgers:
		conhece_rodgers = true
		h.plano(Vector3(-8.7, 1.75, 4.3), Vector3(-5.9, 1.2, 0.8))
		await _falar([
			["Detetive", "O criador do nosso mundo. Diante de uma obra de arte."],
			["Rodgers", "Shhh. Estamos há vinte minutos aqui. Repare na força deste vermelho."],
			["Rodgers", "É um grito. Um grito contido, esperando a hora certa."],
			["Ajudante nº 2", "Pai, é o extintor."],
			["Rodgers", "..."],
			["Ajudante nº 1", "A plaquinha diz \"não mexa\"."],
			["Rodgers", "Viram? Até o título é forte."],
			["Pensamento", "Mestre em computação. Eu confio nele."],
		])
		h.plano()
		for p in h.pontos:
			if p["id"] == "rodgers":
				p["texto"] = "Pedir uma dica ao Rodgers"
	await _falar([["Rodgers", dica()]])
	h.roda = {}


func dica() -> String:
	match etapa:
		FAIXA:
			return "O Wellington está lá fora, na estação, com a ficha do disco. Comece por ela."
		MUSEU:
			return "Antes de ouvir, leia o texto da exposição, no cavalete. Ele diz para que as vozes foram doadas."
		ONDAS:
			return "São três cabines. Compare os picos da faixa 1 com os de cada uma. A da direita tem um retrato que você conhece."
		LOGIN:
			return "O acervo fica atrás do elevador. Não aceite senha emprestada: peça para chamar quem é responsável."
		PROVAS:
			return "No acervo são três papéis: o termo na mesa da Irene, o registro perto do computador e o pedido no mural."
		EMBARCAR:
			return "O rapaz de capuz pega o ônibus das cinco. A estação-tubo é aquela de vidro, lá na entrada da praça."
		CONVERSA:
			return "Ele está no fundo do ônibus. Não assuste o rapaz. Quem carrega a caixa nem sempre sabe o que tem dentro."
		PENSAR:
			return "Banco de ônibus também serve para pensar. Sente e ligue cada prova ao lugar dela."
		DESCER:
			return "Hora de descer. E, se o telefone tocar, pergunte alguma coisa que só ela saberia."
	return "Fase resolvida! E eu comprei um cartão-postal do extintor."


func _ajudantes() -> void:
	h.roda = {"Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b"), "Rodgers": h._gente.get("rodgers")}
	falou_ajudantes = true
	await _falar([
		["Ajudante nº 1", "A gente já viu o pinhão gigante, o extintor e a porta do banheiro. Ele explicou as três."],
		["Ajudante nº 2", "Eu gravei a minha voz na brincadeira do museu. Mas antes perguntei para que era."],
		["Detetive", "E o que responderam?"],
		["Ajudante nº 2", "Que era só para ouvir hoje e apagar de noite. Aí eu deixei."],
		["Pensamento", "Tem diretor de empresa que não faz essa pergunta."],
	])
	h.roda = {}


func _cabine(n: int) -> void:
	if etapa == ONDAS:
		var o := Ondas.new()
		h.add_child(o)
		o.errou.connect(func(): h.clareza = maxf(0.0, h.clareza - 5.0))
		o.abrir()
		if await o.fechou:
			await _ouvir_zaira()
		return
	match n:
		1:
			await _falar([["Narrador", "Na cabine 1, a voz do Tião contava da enchente em que ele carregou uma geladeira nas costas."], ["Detetive", "Era um fogão. Mas a história melhora todo ano."]])
		2:
			await _falar([["Narrador", "Na cabine 2, a Dona Lourdes ensinava a sopa."], ["Detetive", "Ela não conta o segredo. Diz \"e aí vai aquilo\". Mulher prevenida."]])
		3:
			if etapa < ONDAS:
				await _falar([["Detetive", "É ela. No retrato, de blusa roxa."], ["Pensamento", "Primeiro eu leio o texto. Depois eu ouço. Nesta ordem, senão eu não leio mais nada."]])
			else:
				await _falar([["Narrador", "\"...mas para de pagar essa luz, velho teimoso. Vem me buscar mais cedo, que dá no mesmo.\""], ["Detetive", "Mais uma vez. Só mais uma."]])


func _ouvir_zaira() -> void:
	h._colocar_perto(Vector3(5.5, 0, 1.25), Vector3(0, 0, -1))
	h.plano(Vector3(3.7, 1.65, 2.9), Vector3(5.6, 1.5, 0.6))
	Jogo.volume_trilha(14.0, 1.0)
	await _falar([
		["Narrador", "Ele pôs o fone. Três minutos e doze segundos."],
		["Zaíra, na cabine", "Pode falar? Está gravando? Bom. O meu nome é Zaíra, e a minha lembrança é uma lâmpada."],
		["Zaíra, na cabine", "Toda noite eu deixo a luz da tenda acesa. O meu marido trabalha até tarde, com aquelas máquinas dele, e volta no escuro."],
		["Zaíra, na cabine", "Ele reclama da conta. Reclama e paga. Faz trinta anos que reclama e paga."],
		["Zaíra, na cabine", "Um dia ele vai ouvir isto e vai bufar. Então vai um recado: para de pagar essa luz, velho teimoso. Vem me buscar mais cedo, que dá no mesmo."],
		["Narrador", "Depois vinha uma risada. Depois, só o barulho da água lá fora."],
		["Detetive", "Não era bronca."],
		["Pensamento", "Quatro anos achando que era bronca."],
		["Detetive", "Eles cortaram a risada. Ficaram com nove segundos e jogaram fora o resto."],
	])
	Jogo.volume_trilha(0.0, 1.5)
	h.plano()
	h.achou("onda", "A gravação inteira", "A faixa 1 é um corte da cabine 3. Inteira, a fala da Zaíra é um recado de amor. Um corte muda o sentido de qualquer voz.")
	_avancar(LOGIN)
	h._ao_chegar()
	await _falar([["Detetive", "Agora eu quero saber quem copiou. O original fica no acervo, atrás daquele elevador."]])


func _violeta() -> void:
	if etapa < LOGIN:
		if "violeta" in papos:
			await _falar([["Violeta", "Ouça à vontade, detetive. Voz bonita a gente não esquece."], ["Pensamento", "Foi o que ela disse do coro também."]])
			return
		papos.append("violeta")
		await _falar([
			["Violeta", "Detetive! Nos vimos no baile. Eu quase levei aquele coro horrível, lembra?"],
			["Detetive", "Lembro. A senhora trabalha aqui?"],
			["Violeta", "Sou amiga do museu. Voluntária. Adoro vozes. Uma voz não envelhece, já reparou?"],
			["Pensamento", "Reparei. Também não atende quando a gente chama."],
		])
		return
	await _elevador()


func _elevador() -> void:
	if etapa < LOGIN:
		await _falar([["Detetive", "\"Acervo. Só com crachá.\" Ainda não tenho motivo para descer."]])
		return
	if etapa > LOGIN:
		h.entrar("acervo")
		return
	h.roda = {"Violeta": h._gente.get("violeta")}
	h.plano(Vector3(5.2, 1.7, 3.9), Vector3(7.7, 1.35, 0.9))
	await _falar([
		["Violeta", "Quer descer? Eu quebro o seu galho. Use o meu acesso: visitante07. A senha é a mesma para todo mundo."],
		["Pensamento", "Sete. Da última vez, esse número custou quatorze mil nomes."],
	])
	await _pergunta("Violeta", "Então? Ninguém vai saber.",
		["Obrigado, aceito.", "Não uso senha dos outros. Chame a responsável pelo acervo.", "Me empresta, que eu devolvo."], 1,
		["Se eu entro com o nome dela, tudo o que eu fizer lá embaixo foi ela quem fez. E o contrário também.", "", "Senha não é guarda-chuva. E guarda-chuva também ninguém devolve."])
	await _falar([
		["Violeta", "Que homem antigo."],
		["Detetive", "Setenta anos. Alguma coisa eu tinha que aprender."],
		["Narrador", "O elevador abriu sozinho. Lá dentro, uma mulher de casaco claro, com um molho de chaves."],
		["Irene", "Eu ouvi. Sou a Irene, do acervo. Há sete anos espero alguém recusar essa senha. Desça."],
	])
	h.plano()
	h.roda = {}
	_avancar(PROVAS)
	h.entrar("acervo")


# ---------------------------------------------------------------- no acervo

func _irene() -> void:
	if etapa == PROVAS and not "viuvo" in papos:
		await _falar([
			["Irene", "Aqui tem trezentas pessoas guardadas. Antes de abrir uma gaveta, eu pergunto sempre a mesma coisa."],
		])
		await _pergunta("Irene", "O senhor quer ver o termo da Zaíra. O que o senhor é dela?",
			["Detetive. É uma investigação.", "Viúvo.", "Ninguém. Só curiosidade."], 1,
			["Com essa resposta eu preciso de um papel do juiz. E não foi por isso que eu vim.", "", "Mentira feia. E ela saberia."])
		papos.append("viuvo")
		h._ao_chegar()
		h._foco = h._gente.get("irene")
		await _falar([
			["Irene", "Agora sim. A lei reconhece o senhor: marido, pais e filhos podem defender a voz de quem já se foi."],
			["Irene", "Ela vinha aos domingos. Dizia que tinha um marido lá fora, no banco, brigando com um manual."],
			["Detetive", "Era de impressora."],
			["Irene", "O termo está na minha mesa. O registro de acessos, junto do computador. E no mural tem um pedido que eu nunca engoli."],
		])
		return
	if etapa == PROVAS:
		await _falar([["Irene", "O termo na mesa, o registro perto do computador, o pedido no mural. Leia com calma. Papel não foge."]])
	else:
		await _falar([["Irene", "Mudei todas as senhas hoje. Uma por pessoa. Devia ter feito isso há quatro anos."], ["Detetive", "O melhor dia era aquele. O segundo melhor é hoje."]])


func _pista_do_rapaz() -> void:
	_avancar(EMBARCAR)
	h._ao_chegar()
	h.roda = {"Irene": h._gente.get("irene")}
	h._foco = h._gente.get("irene")
	await _falar([
		["Detetive", "Instituto Eterna. Conversas com quem já se foi."],
		["Pensamento", "Com mensalidade."],
		["Irene", "Eu disse não. Três carimbos. Uma semana depois as vozes estavam copiadas."],
		["Irene", "E tem um rapaz. Toda semana vem um rapaz de capuz buscar uma caixa na portaria. Sem remetente. Ele pega o ônibus das cinco, na estação-tubo."],
		["Detetive", "Que horas são?"],
		["Irene", "Dez para as cinco."],
		["Detetive", "O meu joelho vai reclamar."],
	])
	h.roda = {}


# ---------------------------------------------------------------- no ônibus

func _descer() -> void:
	if etapa < DESCER:
		await _falar([["Detetive", "Andando, não. Já caí de um bonde em 1974. Uma vez basta."]])
		return
	h.entrar("rua")


func _ademir() -> void:
	await _falar([
		["Ademir", "Não pode falar com o motorista. Mas pode falar que o motorista é bom."],
		["Detetive", "O motorista é bom."],
		["Ademir", "Vinte e dois metros e duas sanfonas, doutor. É como passear com uma jiboia educada."],
	])


func _passageira() -> void:
	await _falar([
		["Passageira", "Gravei um áudio de onze minutos para a minha irmã. Ela respondeu \"ok\"."],
		["Pensamento", "Existe coisa pior do que roubarem a nossa voz. É ninguém ouvir."],
	])


func _davi() -> void:
	if "davi" in papos:
		await _falar([["Davi", "Eu vou com o senhor na delegada. Amanhã. Hoje eu preciso contar para a minha avó."], ["Detetive", "Conte tudo. Avó sabe quando falta pedaço."]])
		return
	h.roda = {"Sujeito de capuz": h._gente.get("davi")}
	await _falar([
		["Detetive", "Este lugar está vago?"],
		["Sujeito de capuz", "...O senhor! Da chuva! Eu não fiz nada!"],
		["Detetive", "Calma. O ônibus está andando. Você não tem para onde correr, e eu não tenho joelho para ir atrás."],
	])
	await _pergunta("Detetive", "O que dizer para ele?",
		["Abre essa mochila agora!", "Você sabe o que tem nas caixas que entrega?", "Eu pago o dobro do que eles pagam."], 1,
		["Ele se encolheu. Medo fecha a boca, não abre.", "", "Comprar resposta é o método deles. O meu é perguntar."])
	await _falar([
		["Sujeito de capuz", "Não. Ninguém nunca perguntou."],
		["Sujeito de capuz", "É por aplicativo. Aparece um endereço, eu busco. Aparece outro, eu entrego. Nunca vi a cara de ninguém."],
		["Detetive", "São vozes. De gente que não deixou. Tem quatorze mil pessoas nessas caixas."],
		["Narrador", "O rapaz ficou olhando a mochila. Depois puxou o capuz para trás. Devia ter dezenove anos."],
	])
	papos.append("davi")
	h._ao_chegar()
	h.roda = {"Davi": h._gente.get("davi")}
	h._foco = h._gente.get("davi")
	await _falar([
		["Davi", "Davi. O meu nome é Davi. A minha avó é aposentada. Ligaram para ela no mês passado."],
		["Detetive", "Então ela também está na caixa."],
		["Davi", "Eu carreguei a voz da minha avó nas costas."],
		["Pensamento", "Não tenho resposta para isso. Ofereci pipoca."],
		["Davi", "Amanhã eu tenho a última entrega. Mandaram até crachá. Fica com o senhor. Está aqui no banco."],
	])
	h.roda = {}


## De olhos fechados, a tarde lá fora apaga: só ela tem luz.
func _escurecer() -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.05, 0.03, 0.13, 0.0)
	_sombra = h.rua.placa(h._salas["onibus"], Vector2(14.3, 2.7), Vector3(0, 1.35, 0.26), m)
	h.create_tween().tween_property(m, "albedo_color:a", 0.86, 1.6)


func _pensar() -> void:
	var completo: bool = await h.pensar()
	if completo and etapa == PENSAR:
		Jogo.liberar()
		_escurecer()
		await h.aparicao(true)
		await _falar([
			["Zaíra", "De ônibus, velho? Você enjoava até em escada rolante."],
			["Detetive", "Não era bronca. A história da luz."],
			["Zaíra", "Claro que não era. Eu ri no fim. Cortaram a melhor parte."],
			["Detetive", "Cadê a tenda, Zaíra?"],
			["Zaíra", "Uma pergunta de cada vez. Primeiro: amanhã vão te oferecer uma coisa que você quer muito."],
			["Zaíra", "Quando oferecerem, lembra do bolo."],
		])
		await h.aparicao(false)
		Jogo.bloquear()
	await h.acordar()
	if is_instance_valid(_sombra):
		_sombra.queue_free()
	if completo and etapa == PENSAR:
		_avancar(DESCER)
		h._ao_chegar()
		await _falar([
			["Ademir", "Estação Museu! Demos a volta inteira, doutor. O senhor cochilou."],
			["Detetive", "Não cochilei. Estava em reunião."],
		])


# ---------------------------------------------------------------- a ligação

func _ligacao() -> void:
	h._colocar_perto(Vector3(-4.6, 0, -86.4), Vector3(1, 0, -0.5))
	h.plano(Vector3(-2.6, 1.75, -88.6), Vector3(-4.9, 1.5, -85.9))
	Jogo.som("telefone", 0.0)
	await _falar([
		["Narrador", "Seis da tarde. O celular tocou. Número desconhecido."],
		["Detetive", "Alô."],
		["Voz igual à dela", "Velho? Sou eu."],
		["Narrador", "Era a voz da Zaíra. Igual. Até o jeito de puxar o \"e\"."],
		["Voz igual à dela", "Estou com saudade. Larga esse caso. Vai para casa, que eu te ligo toda noite. Quer?"],
		["Pensamento", "Quero."],
		["Pensamento", "Quero, sim. É por isso que é perigoso."],
	])
	h.plano(Vector3(-5.9, 1.7, -88.0), Vector3(-4.5, 1.55, -86.2))
	await _pergunta("Detetive", "Uma pergunta, antes:",
		["Que horas são aí?", "Qual é o meu nome completo?", "O que aconteceu com o bolo do nosso casamento?"], 2,
		["Qualquer relógio responde isso.", "O meu nome está em toda lista vazada desta cidade. Tem que ser coisa que nunca virou dado.", ""])
	await _falar([
		["Voz igual à dela", "O bolo... estava lindo, meu amor. Estava delicioso."],
		["Detetive", "Queimou. Ela serviu preto, com cobertura, olhando nos olhos de cada convidado. E disse que era receita de família."],
		["Detetive", "Você tem a voz dela. Não tem a vergonha que ela não tinha."],
		["Narrador", "Silêncio na linha. Depois a mesma voz, sem a doçura."],
		["Voz igual à dela", "Então venha conversar pessoalmente, detetive. Amanhã. No lugar mais alto da cidade."],
	])
	h.plano(Vector3(-1.0, 1.9, -82.0), Vector3(9.0, 9.0, -112.0))
	await _falar([["Narrador", "Desligaram. No horizonte, a luz da torre acendeu."]])
	h.achou("ligacao", "A voz que errou o bolo", "Copiaram a voz da Zaíra. Mas uma lembrança que nunca virou dado ninguém copia. Na dúvida, pergunte o que só a pessoa saberia.")
	await _falar([
		["Detetive", "Segunda-feira, seis da manhã. Crachá eu já tenho."],
		["Pensamento", "E, Zaíra... obrigado pelo bolo."],
	])
	_avancar(FIM)
	h._salvar()
	h.jogando = false
	Jogo.som("vitoria")
	h.janela("O QUE É REAL NESTA HISTÓRIA", REAL, [["Continuar", encerrar]], 10)


func encerrar() -> void:
	h.fechar_janela()
	Jogo.som("blip")
	h.janela("FIM DA FASE 5", "Pistas encontradas: %d de %d\n%s\n\nPontas soltas: quem é V.? O que existe no alto da torre? E onde foi parar a tenda?\n\nAs respostas estão na Fase 6, o final da história." % [pistas.size(), TOTAL, "Você achou tudo. A Irene carimbou três vezes." if pistas.size() == TOTAL else "Ainda ficou coisa para achar no museu."], [
		["Ir ao final: Fase 6", func(): h.trocar_fase(6)],
		["Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn")],
		["Jogar de novo", func(): h.trocar_fase(5)]])
