class_name Fase4
extends Fase
## Fase 4 do Modo História: "A festa de sábado". As provas da Fase 3 vêm junto: o
## livro da Suélen, os discos de vozes e o "sim" colado. No baile da Fundação, o
## barulho gasta a clareza do detetive, e só a tenda da Zaíra devolve. Pessoas,
## empresa e lugares são inventados; o que é real está em REAL, com as fontes.

enum {CONVITE, PALAVRA, PORTARIA, SALAO, SENHA, BASTIDOR, TENDA, PLANO, PALCO, FUGA, DANCA, FIM}

const TOTAL := 12
const HERANCA := {
	"gravacao": ["Do caso anterior: o \"sim\" colado", "O \"sim\" da Dona Lourdes, cortado de uma pergunta e colado em outra."],
	"visitas": ["Do caso anterior: o livro da Suélen", "Toda sexta, às 17h, o motorista da Fundação N. A. saía da central com uma pasta cheia."],
	"vozes": ["Do caso anterior: três discos", "O Botelho tinha VOZES 1, 2 e 3. A polícia só achou dois. O terceiro tinha comprador."],
}
const PROVAS_DO_BASTIDOR := ["disco", "teste", "contrato"]

const PAPEIS := {
	"convite": {
		"titulo": "BAILE DA FUNDAÇÃO",
		"cor": Color(0.97, 0.94, 0.86),
		"linhas": ["Ao melhor programador de COBOL de Nova Aurora", "Sábado, 20h, no Teatro do Lago", "Ao entrar, você autoriza o uso da sua voz", "Traje: gala. Leilão beneficente às 21h"],
		"certa": 2,
		"erradas": {0: "Elogio antes da armadilha. Clássico.", 3: "Gala eu resolvo: gravata por cima, cachecol por cima da gravata. Mas tem coisa pior."},
		"nota": ["O convite", "Entrar numa festa não é dar a voz. Autorização escondida em letra miúda, sem dizer para quê, não é consentimento."],
	},
	"cadastro": {
		"titulo": "FICHA DO CONVIDADO",
		"cor": Color(0.88, 0.94, 1.0),
		"linhas": ["Nome completo", "Mesa preferida", "Leia em voz alta, por três minutos: \"Era uma vez...\"", "Restrição alimentar, se quiser informar"],
		"certa": 2,
		"erradas": {0: "O nome basta para achar na lista. Justo.", 3: "\"Se quiser.\" Essa linha foi bem-educada.", 1: "Perto da porta. Sempre perto da porta. Mas siga lendo."},
		"nota": ["A ficha da portaria", "Três minutos de leitura em voz alta para entrar num baile. Não é simpatia, é coleta de voz."],
	},
	"catalogo": {
		"titulo": "CATÁLOGO DO LEILÃO",
		"cor": Color(0.98, 0.93, 0.80),
		"linhas": ["Lote 1: vaso azul, com uma rachadura discreta", "Lote 2: \"Pôr do sol\", óleo sobre tela", "Lote 3: \"Coro de Nova Aurora\", 14 mil vozes", "Toda a renda será bem cuidada"],
		"certa": 2,
		"erradas": {0: "A rachadura não é discreta. Mas não é crime.", 3: "\"Bem cuidada.\" Por quem, não diz. Olhe o lote mais caro."},
		"nota": ["Lote 3", "Quatorze mil nomes na lista, quatorze mil vozes no \"coro\". Estão vendendo o disco que sumiu, disfarçado de arte."],
	},
	"disco": {
		"titulo": "ETIQUETA DO DISCO",
		"cor": Color(0.92, 0.92, 0.95),
		"linhas": ["VOZES 3 · letra do Botelho", "Conteúdo: 14 mil pessoas, sem aviso a elas", "Por cima, colado: \"Coro de Nova Aurora\"", "Frágil"],
		"certa": 2,
		"erradas": {0: "A letra é dele. Até o farelo de coxinha é dele. Mas o que fizeram com a etiqueta?", 1: "Sem aviso. Isso a gente já sabia. Olhe o que puseram por cima."},
		"nota": ["O disco VOZES 3", "A etiqueta nova foi colada por cima da velha. O \"coro\" é o disco roubado da central."],
	},
	"teste": {
		"titulo": "IMITADOR 3000 · PRÓXIMA TAREFA",
		"cor": Color(0.80, 0.95, 0.90),
		"linhas": ["Demonstração ao vivo para o comprador", "Voz a imitar: o detetive de cachecol", "Ligar às 21h para: Maria de Lourdes", "Pedir: um \"sim\" e o número do cartão"],
		"certa": 2,
		"erradas": {1: "A minha voz. Falei demais nesta vida. Mas para quem ela vai falar?", 3: "O de sempre. A questão é de quem eles vão pedir."},
		"nota": ["A próxima ligação", "Às nove, a máquina vai ligar para a Dona Lourdes com a minha voz. Ainda bem que a gente combinou uma palavra."],
	},
	"contrato": {
		"titulo": "CONTRATO DE VENDA",
		"linhas": ["Objeto: 14 mil vozes e uma máquina", "Comprador: grupo estrangeiro, por telefone", "Vendedor: Norberto Albuquerque, em nome próprio", "Entrega: depois do brinde"],
		"certa": 2,
		"erradas": {1: "Sem nome, sem rosto. Esse vai dar trabalho. Mas o vendedor tem nome.", 3: "Eles brindam antes. Classe."},
		"nota": ["O contrato", "N. A. assinou com nome e sobrenome. Não é a Fundação que vende: é ele, para o bolso dele."],
	},
}

const REAL := "ACONTECEU DE VERDADE\n• Criminosos já usam inteligência artificial para imitar a voz de parentes e pedir dinheiro. Poucos segundos de áudio podem bastar.\n• A dica que mais se repete: combinar em família uma palavra-chave que não esteja na internet. Na dúvida, desligue e ligue você para o número de sempre.\n• A voz é dado pessoal. Usada para identificar alguém, pode ser dado biométrico, que a LGPD trata como sensível.\n• Em 2026, um golpe com voz clonada tirou quase R$ 28 mil na falsa venda de um carro.\n\nÉ INVENÇÃO DO JOGO\nTodas as pessoas, a Fundação, o teatro, o leilão e o Imitador 3000.\nFontes: Folha Vitória (set/2026), Band (26/1/2026), Click Petróleo e Gás (set/2026), ANPD (2025) e Migalhas."

const QUADRO := {
	"centros": {
		"lista": ["As vozes", 92, 196, Color(1.0, 0.6, 0.35)],
		"central": ["A central", 128, 94, Color(0.45, 0.95, 1.0)],
		"festa": ["A festa", 246, 72, Color(1.0, 0.86, 0.5)],
		"leilao": ["O leilão", 394, 72, Color(0.55, 0.85, 0.65)],
		"maquina": ["A máquina", 512, 94, Color(0.5, 1.0, 0.88)],
		"na": ["Norberto", 548, 196, Color(0.78, 0.55, 1.0)],
	},
	"ligacoes": {
		"gravacao": ["O \"sim\"", "lista", "é uma das", "Começou com um \"sim\" roubado. O da Dona Lourdes."],
		"vozes": ["Discos", "central", "guardados na", "Três discos numa gaveta com farelo. Um deles saiu antes da polícia."],
		"motorista": ["Motorista", "central", "buscava a pasta na", "Ele nunca perguntou o que tinha dentro. Hoje ele se pergunta."],
		"convite": ["Convite", "festa", "porta da", "Entrou, autorizou. A armadilha vinha em papel caro."],
		"cadastro": ["Ficha", "festa", "pedida na", "Três minutos de voz para comer um canapé."],
		"catalogo": ["Catálogo", "leilao", "é do", "Lote 3: quatorze mil vozes chamadas de coro."],
		"cartao": ["Cartão", "leilao", "convidado do", "O Dr. Couto, dono do conveniado07. A senha vendida tinha dono."],
		"disco": ["Disco", "maquina", "alimenta a", "VOZES 3, com etiqueta nova por cima da velha."],
		"teste": ["Tarefa", "maquina", "ordem para a", "Às nove, com a minha voz, para a Dona Lourdes."],
		"palavra": ["Palavra", "maquina", "derruba a", "A máquina copia a voz. Não copia o que só nós dois sabemos."],
		"visitas": ["Visitas", "na", "levavam até", "Toda sexta, às cinco. A Suélen anotou."],
		"contrato": ["Contrato", "na", "assinado por", "Em nome próprio. Nem a Fundação ele poupou."],
	},
	"volta": {
		"gravacao": Vector2(-54, 28), "vozes": Vector2(-50, -32), "motorista": Vector2(6, -54), "convite": Vector2(-32, -46), "cadastro": Vector2(32, -46),
		"catalogo": Vector2(-34, -44), "cartao": Vector2(34, -44), "disco": Vector2(-24, -52), "teste": Vector2(36, -48), "palavra": Vector2(70, 2), "visitas": Vector2(58, -28), "contrato": Vector2(64, 18),
	},
	"caminho": [
		["lista", "central", "roubadas pela", ["vozes"]],
		["central", "festa", "trazidas para a", ["visitas"]],
		["festa", "leilao", "disfarçou", ["catalogo"]],
		["leilao", "maquina", "vende a", ["disco"]],
		["maquina", "na", "obedece a", ["contrato"]],
	],
	"rotulos": {0: Vector2(34, 4), 4: Vector2(-34, 4)},
	"conclusao": "As vozes da central viraram o Lote 3 e alimentam a máquina. Quem vende é o Norberto.",
}

## [mentira, prova certa, o que o detetive responde, o que Norberto diz depois]
const MENTIRAS := [
	["Central de robôs? Nunca ouvi falar desse lugar.", "visitas", [["Detetive", "Toda sexta, às cinco. O seu motorista, o seu carro, a sua pasta. A Suélen anotou até a placa."], ["Suélen", "Com caneta azul, meu bem. Não apaga."], ["Norberto", "Motoristas... passeiam."]]],
	["O Lote 3 é arte! Um coro da nossa gente!", "disco", [["Detetive", "Puxe a etiqueta nova. Embaixo está a velha: VOZES 3. O disco que sumiu da gaveta do Botelho."], ["Violeta", "Eu ia pagar por isso achando que era música!"], ["Norberto", "Um... engano da gráfica."]]],
	["Todas essas pessoas autorizaram. Elas disseram \"sim\"!", "gravacao", [["Detetive", "Disseram \"sim\" para \"a senhora me ouve?\". O resto vocês colaram. Ouçam o corte."], ["Seu Gilberto", "O meu \"sim\" também está aí. Eu respondi se estava chovendo."], ["Norberto", "Detalhes técnicos!"]]],
	["E quem disse que sou EU que estou vendendo?", "contrato", [["Detetive", "O senhor disse. Com firma reconhecida: \"Norberto Albuquerque, em nome próprio\"."], ["Delegada Helena", "Letra bonita. Dá para ler daqui."], ["Norberto", "Isso... isso é particular!"]]],
]
const NOMES := {
	"visitas": "Livro de visitas da Suélen", "disco": "Etiqueta do disco VOZES 3", "gravacao": "O \"sim\" colado", "contrato": "Contrato de venda",
	"convite": "Convite da festa", "catalogo": "Catálogo do leilão",
}
const ERROS := {
	"visitas": "O livro mostra quem ia à central. Não responde a isso.", "disco": "A etiqueta fala do disco. A mentira agora é outra.", "gravacao": "A gravação mostra como roubaram o \"sim\". Não é isso que ele disse.",
	"contrato": "O contrato mostra quem vende. Guarde para quando ele fugir da assinatura.", "convite": "O convite é feio, mas não derruba essa.", "catalogo": "O catálogo é o que ele quer que a gente leia.",
}

const LOURDES := Vector3(3.85, 0.16, -90.6)
const DANCAM := Vector3(6.4, 0, -109.2)  # o pedaço de grama do baile, na beira do lago
const RODGERS := Vector3(5.05, 0.06, -122.5)
const LOURDES_NA_MESA := Vector3(-2.35, 0.02, 1.75)

var papos: Array = []
var sabe_senha := false
var protegido := false            # depois da tenda, o barulho não gasta mais a clareza
var tenda_vista := false
var falou_ajudantes := false
var conhece_capivara := false
var _par: Boneco3D                # a Dona Lourdes de pé, na dança
var _giro_da_danca := 1.1
var _rapaz: Boneco3D              # o Wellington, quando traz o fone
var _tarefa_da_maquina := false
var medidor := {}
var _mostra := 0.0
var _bicho_da_agua: Node3D


func _init() -> void:
	numero = 4
	titulo = "FASE 4 · A FESTA DE SÁBADO"
	convite = "Um disco cheio de vozes roubadas sumiu. E a Fundação mandou um convite.\n\nAs provas do caso anterior vieram com você. Use tudo: o livro da Suélen, os discos, o \"sim\" colado.\n\nCuidado com o barulho do baile: ele gasta a sua clareza, e as letras começam a dançar. Quando a cabeça pesar, procure a tenda da Zaíra."
	papeis = PAPEIS
	total = TOTAL
	fim = FIM
	quadro = QUADRO
	salas = ["salao", "bastidor", "tenda"]
	portas = {"salao": "teatro", "bastidor": "teatro", "tenda": "tenda"}
	entradas = {"salao": Vector3(-8.9, 0, 2.3), "salao<bastidor": Vector3(3.85, 0, 1.6), "bastidor": Vector3(-4.4, 0, 1.5), "tenda": Vector3(1.0, 0, 0.8)}
	moto_em = [Vector3(-3.0, 0.16, -84.9), Vector3(0.5, 0, -1)]
	inicio = [Vector3(0.3, 0, -85.6), Vector3(0.05, 0, -1)]
	meias = {"salao": 9.6, "bastidor": 5.0, "tenda": 3.35}
	meias_camera = {"salao": 6.9, "bastidor": 2.3, "tenda": 0.7}
	pisos = {"salao": "madeira", "bastidor": "madeira", "tenda": "madeira"}
	chove = false
	ceu = [Color(0.06, 0.07, 0.17), Color(0.10, 0.11, 0.24), 0.006]
	luz_geral = [Color(0.8, 0.82, 1.0), 0.9]
	luz_da_rua = "parque"
	som_da_rua = -40.0
	pensar_em = {"pos": Vector3(0, 0, 1.42), "olha": Vector3(0, 0, 1), "fixa": [Vector3(0.0, 1.5, 4.0), Vector3(0.0, 1.34, 1.45)], "volta": Vector3(0.9, 0, 1.5), "virado": Vector3(0.6, 0, 1), "alma": Vector3(0.72, 0, 0.75), "alma_olha": Vector3(-0.35, 0, 1)}


func criar_rua() -> Quadra3D:
	return Parque3D.new()


func guardar() -> Dictionary:
	return super().merged({"papos": papos, "senha": sabe_senha, "protegido": protegido, "tenda": tenda_vista, "ajudantes": falou_ajudantes, "capivara": conhece_capivara})


func recuperar(ler: Callable) -> void:
	super(ler)
	papos = ler.call("papos", [])
	sabe_senha = ler.call("senha", false)
	protegido = ler.call("protegido", false)
	tenda_vista = ler.call("tenda", false)
	falou_ajudantes = ler.call("ajudantes", false)
	conhece_capivara = ler.call("capivara", false)


func trilha_de(lugar: String) -> String:
	return "zaira" if lugar == "tenda" else "ultima_ficha"


# ---------------------------------------------------------------- gente e bichos

func enfeitar() -> void:
	var cf := ConfigFile.new()
	if cf.load(Historia.ARQ) == OK:
		for f in 3:
			caramelo = caramelo or cf.get_value("fase%d" % (f + 1), "caramelo", false)
	for b in [["caramelo", Vector3(-1.8, 0.16, -92.0), Vector3(0.3, 0, 1)], ["gato_preto", Vector3(-6.3, 0.16, -99.3), Vector3(1, 0, 0.3)]]:
		var no := Node3D.new()
		no.position = b[1]
		h.rua.add_child(no)
		h.rua.sombra(no, 0.5)
		var f := Bicho3D.criar(b[0])
		no.add_child(f)
		f.ambiente(luz_da_rua)
		f.encarar(b[2])
		h._bichos[b[0]] = {"no": no, "fig": f, "v": 0.0, "casa": b[1], "medo": 0.0}
	for p in [["pedestre_c", -2.9, 99.0, 88.0, 107.0, 1.0], ["pedestre_d", 2.7, 101.0, 92.5, 107.0, -1.0]]:
		var no := Node3D.new()
		h.rua.add_child(no)
		h.rua.sombra(no, 0.9)
		var fig := h._boneco(no, p[0])
		fig.ambiente(luz_da_rua)
		h._passeio.append({"no": no, "fig": fig, "x": p[1], "s": p[2], "de": p[3], "ate": p[4], "dir": p[5]})
	_bicho_da_agua = load("res://assets/bichos/capivara.glb").instantiate()
	h.rua.add_child(_bicho_da_agua)
	_bicho_da_agua.position = Parque3D.CAPIVARA
	for m in _bicho_da_agua.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Bicho3D.material_de("parque")


func mover(dt: float, _quem: String) -> void:
	if _par != null and h.boneco.danca != "":
		_dancar(dt)
	elif _par != null:
		_par.mover(dt, 0.0)
		_rapaz.mover(dt, 0.0)
	h._mover_caramelo(dt)
	var g: Dictionary = h._bichos["gato_preto"]
	g["fig"].mover(dt, 0.0, Vector3.ZERO, g["no"].position.distance_to(h.pos))
	h._ver_bichos()
	_bicho_da_agua.scale = Vector3(1, 1.0 + 0.012 * sin(h.tempo_real() * 1.8), 1)


func mover_dentro(dt: float, casa: Quadra3D) -> void:
	_mostra = lerpf(_mostra, float(medidor.get("valor", 0.0)), 1.0 - exp(-5.0 * dt))
	(casa as Parque3D).animar(h.lugar, h.tempo_real())
	# música alta, taças e conversa fiada: a cabeça vai enchendo
	if not protegido and etapa < TENDA and h.jogando and not h._ocupado and Jogo.pode_agir():
		var antes := h.clareza
		h.clareza = maxf(18.0, h.clareza - 0.55 * dt) if h.clareza > 18.0 else h.clareza
		if antes >= 35.0 and h.clareza < 35.0:
			h.pensa("Este barulho... As letras estão dançando mais do que os convidados. A tenda da Zaíra faria bem.", 6.0)


func desenhar(ci: CanvasItem) -> void:
	if medidor.is_empty():
		return
	var c: Color = medidor["cor"]
	h._texto(ci, Vector2(220, 22), medidor["nome"], 11, c, 200, HORIZONTAL_ALIGNMENT_CENTER)
	ci.draw_rect(Rect2(219, 27, 202, 11), Color(0.03, 0.04, 0.08, 0.9))
	ci.draw_rect(Rect2(220, 28, 200.0 * clampf(_mostra, 0.0, 100.0) / 100.0, 9), c)


func _medir(nome: String, valor: float, cor: Color) -> void:
	if medidor.is_empty():
		_mostra = 0.0
	medidor = {"nome": nome, "valor": clampf(valor, 0.0, 100.0), "cor": cor}


# ---------------------------------------------------------------- andamento

func objetivo() -> String:
	match etapa:
		CONVITE:
			return "Leia o convite, no banco da Dona Lourdes"
		PALAVRA:
			return "Combine algo com a Dona Lourdes"
		PORTARIA:
			return "Apresente-se na recepção, antes da passarela"
		SALAO:
			return "Veja o que está à venda no leilão" if h.lugar == "salao" else "Atravesse a passarela e entre no teatro"
		SENHA:
			return "Abra a porta PRIVATIVO" if sabe_senha else "Descubra a senha da porta PRIVATIVO"
		BASTIDOR:
			return "Procure provas nos bastidores (%d de 3)" % _tem()
		TENDA:
			return "Sente na almofada e recarregue a cabeça" if h.lugar == "tenda" else "Vá à tenda da Zaíra, na praça do parque"
		PLANO:
			return "Combine o plano com a delegada, no salão"
		PALCO:
			return "Peça o microfone para a Priscila"
		FUGA:
			return "Vá atrás do Norberto, lá fora"
		DANCA:
			return "A Dona Lourdes está esperando na praça"
	return "Fase concluída"


func _tem() -> int:
	return PROVAS_DO_BASTIDOR.filter(func(p): return pistas.has(p)).size()


func alvo(lugar: String) -> Vector3:
	var destino := "rua"
	var ponto := Vector3.INF
	match etapa:
		CONVITE, PALAVRA, DANCA:
			ponto = LOURDES
		PORTARIA:
			ponto = Vector3(-2.9, 0, -109.0)
		SALAO, SENHA, PLANO, PALCO:
			destino = "salao"
		BASTIDOR:
			destino = "bastidor"
		TENDA:
			destino = "tenda"
		FUGA, FIM:
			if lugar == "rua":
				return Vector3.INF
	if lugar == "rua":
		return ponto if destino == "rua" else h.rua.portas["tenda" if destino == "tenda" else "teatro"]
	if lugar != destino and not (lugar == "salao" and destino == "bastidor"):
		return {"salao": Vector3(-9.3, 0, 0.4), "bastidor": Vector3(-4.6, 0, 0.4), "tenda": Vector3(1.05, 0, 0.35)}[lugar]
	match etapa:
		SALAO:
			return Vector3(1.6, 0, 0.9)
		SENHA:
			return Vector3(3.85, 0, 0.4) if sabe_senha else Vector3.INF
		BASTIDOR:
			return Vector3(3.85, 0, 0.4) if lugar == "salao" else Vector3.INF
		TENDA:
			return Vector3(0, 0, 1.45)
		PLANO:
			return Vector3(4.6, 0, 3.0)
		PALCO:
			return Vector3(6.0, 0, 1.9)
	return Vector3.INF


func pontos(lugar: String) -> Array:
	var l: Array = []
	match lugar:
		"rua":
			l = [
				{"id": "p_teatro", "pos": h.rua.portas["teatro"], "texto": "Entrar no teatro", "acao": h.entrar.bind("salao"), "alto": 2.2},
				{"id": "p_tenda", "pos": h.rua.portas["tenda"], "texto": "Entrar na tenda", "acao": h.entrar.bind("tenda"), "alto": 1.8},
				{"id": "suelen", "boneco": "suelen", "vira": Vector3(0.3, 0, 1), "pos": Vector3(-2.9, 0.16, -110.3), "texto": "Falar com a Suélen", "acao": _suelen, "ao_lado": Vector3(-2.6, 0, -108.2), "alto": 1.9, "raio": 2.5, "peso": -0.3},
				{"id": "vigia", "boneco": "vigia", "vira": Vector3(-0.2, 0, 1), "pos": Vector3(1.95, 0.16, -109.9), "texto": "Falar com o Seu Jair", "acao": _vigia, "ao_lado": Vector3(1.7, 0, -108.3), "alto": 1.95, "raio": 1.9},
				{"id": "motorista", "boneco": "porteiro", "vira": Vector3(-1, 0, -0.2), "pos": Vector3(6.9, 0.16, -87.4), "texto": "Falar com o motorista", "acao": _motorista, "ao_lado": Vector3(5.4, 0, -87.9), "alto": 1.9, "raio": 1.9},
				{"id": "cida", "boneco": "cida", "vira": Vector3(-1, 0, 0.3), "pos": Vector3(6.1, 0.16, -100.5), "texto": "Falar com a Dona Cida", "acao": _cida, "ao_lado": Vector3(4.7, 0, -100.2), "alto": 1.85, "raio": 2.0},
				{"id": "rodgers", "boneco": "rodgers", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": RODGERS, "texto": "Pedir uma dica ao Rodgers" if conhece_rodgers else "Falar com o Rodgers", "acao": _rodgers, "ao_lado": Vector3(1.15, 0, -122.3), "alto": 1.5, "raio": 4.2, "peso": 2.0},
				{"id": "ajudante_a", "boneco": "ajudante_a", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": RODGERS + Vector3(0, 0, 0.95), "texto": "Falar com os ajudantes", "acao": _ajudantes, "ao_lado": Vector3(1.15, 0, -121.0), "alto": 1.3, "raio": 4.6, "peso": 2.0},
				{"id": "ajudante_b", "boneco": "ajudante_b", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": RODGERS + Vector3(1.0, 0, 0.4), "texto": "Falar com os ajudantes", "acao": _ajudantes, "ao_lado": Vector3(1.15, 0, -121.0), "alto": 1.3, "raio": 5.4, "peso": 3.0},
				{"id": "capivara", "pos": Vector3(8.0, 0, -109.9), "texto": "Cumprimentar a capivara", "acao": _ver_capivara, "alto": 1.1, "raio": 2.0},
				_olhar(Vector3(3.3, 1.2, -109.6), "Olhar o cartaz da festa", ["\"Cuidando de quem cuidou de nós.\" Da última vez que ele cuidou, sumiram quatorze mil vozes."]),
				_olhar(Vector3(0, 1.0, -129.0), "Olhar o teatro", ["Arame e vidro. Todo mundo vê o que acontece lá dentro. Por isso escondem nos fundos."]),
				_olhar(Vector3(-9.2, 1.0, -106.6), "Olhar o ipê", ["Está florido fora de época. Como a minha paciência."]),
			]
			if etapa in [CONVITE, PALAVRA, PORTARIA, SALAO] or etapa >= DANCA:
				l.append({"id": "lourdes", "boneco": "lourdes", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": LOURDES, "texto": "Falar com a Dona Lourdes", "acao": _lourdes, "ao_lado": Vector3(2.6, 0, -89.9), "alto": 1.5, "raio": 2.0, "peso": -0.35})
				l.append(_papel("convite", LOURDES + Vector3(-0.04, 0.5, -0.95), "Ler o convite"))
			if not caramelo:
				l.append({"id": "caramelo", "bicho": "caramelo", "pos": Vector3(-1.8, 0.4, -92.0), "texto": "Fazer carinho", "acao": _fazer_carinho, "alto": 0.5, "raio": 1.6, "peso": 0.2})
			if etapa == PORTARIA or pistas.has("cadastro"):
				l.append(_papel("cadastro", Vector3(-2.35, 1.05, -109.2), "Ler a ficha do tablet").merged({"peso": -0.3}))
		"salao":
			l = _no_salao()
		"bastidor":
			l = [
				{"id": "sai", "pos": Vector3(-4.6, 0, 0.3), "texto": "Voltar ao salão", "acao": h.entrar.bind("salao"), "alto": 2.1},
				{"id": "wellington", "boneco": "wellington", "fone": true, "vira": Vector3(0.1, 0, 1), "pos": Vector3(1.9, 0, 0.42), "texto": "Falar com o Wellington", "acao": _wellington, "ao_lado": Vector3(1.6, 0, 2.5), "alto": 1.95, "raio": 1.8},
				_papel("contrato", Vector3(-2.2, 0.82, 0.62), "Ver o envelope do espelho"),
				_papel("disco", Vector3(4.5, 0.95, 0.85), "Ver a etiqueta do disco"),
				_papel("teste", Vector3(3.7, 1.25, 0.85), "Ler a tela da máquina"),
				_olhar(Vector3(-0.3, 1.2, 0.6), "Olhar as fantasias", ["Pirata, rei, palhaço. O Norberto só usa uma: a de gente boa."]),
			]
		"tenda":
			l = [
				{"id": "sai", "pos": Vector3(1.05, 0, 0.25), "texto": "Sair para o parque", "acao": h.entrar.bind("rua"), "alto": 2.0, "raio": 1.2},
				{"id": "pensar", "pos": Vector3(0, 0, 1.45), "texto": "Sentar e pensar no caso", "acao": _pensar, "alto": 0.5, "raio": 1.6},
				{"id": "computador", "pos": Vector3(2.3, 1.0, 0.95), "texto": "Mexer no computador", "acao": _computador, "alto": 0.75},
				_olhar(Vector3(0, 0.74, 2.75), "Olhar a bola de cristal", ["Hoje ela mostra um velho de gravata e cachecol. O cachecol está ganhando."]),
				_olhar(Vector3(-0.95, 1.6, 0.1), "Olhar o retrato", ["Zaíra. Você odiava festa. Ia só pelos docinhos e pela saída à francesa."]),
				_olhar(Vector3(-2.5, 0.75, 0.85), "Ouvir o radinho", ["O mantra dela. Um minuto disto vale mais que uma noite de sono.", "\"A máquina até imita a voz da gente.\" Você avisou, Zaíra. Há quatro anos."]),
			]
	return l


func _no_salao() -> Array:
	var l: Array = [
		{"id": "sai", "pos": Vector3(-9.3, 0, 0.5), "texto": "Sair para o parque", "acao": _sair_do_salao, "alto": 2.3, "raio": 2.0},
		{"id": "anselmo", "boneco": "anselmo", "pos": Vector3(-7.5, 0, 0.8), "texto": "Falar com o Seu Anselmo", "acao": _anselmo, "ao_lado": Vector3(-7.7, 0, 2.9), "alto": 1.95, "raio": 2.1, "peso": -0.8},
		{"id": "louro", "pos": Vector3(-6.45, 1.5, 1.6), "texto": "Falar com o papagaio", "acao": _louro, "alto": 0.5, "raio": 1.6, "peso": -0.3},
		{"id": "neide", "boneco": "neide", "pos": Vector3(-4.6, 0, 0.75), "texto": "Falar com a Neide", "acao": _neide, "ao_lado": Vector3(-4.6, 0, 2.8), "alto": 1.95, "raio": 2.1},
		{"id": "couto", "boneco": "couto", "vira": Vector3(0.5, 0, 1), "pos": Vector3(0.2, 0, 2.2), "texto": "Conversar com o Dr. Couto", "acao": _couto, "ao_lado": Vector3(0.9, 0, 3.5), "alto": 1.95, "raio": 1.7},
		_papel("catalogo", Vector3(2.0, 0.98, 0.95), "Ver o catálogo do leilão"),
		{"id": "p_vip", "pos": Vector3(3.85, 0, 0.35), "texto": "Abrir a porta PRIVATIVO", "acao": _porta_vip, "alto": 2.2, "raio": 1.6, "peso": 0.1},
		{"id": "priscila", "boneco": "priscila", "vira": Vector3(0, 0, 1), "pos": Vector3(5.85, 0.35, 1.25), "texto": "Falar com a Priscila", "acao": _priscila, "ao_lado": Vector3(5.7, 0, 2.9), "alto": 1.9, "raio": 1.9, "peso": -0.3},
	]
	for g in [["nestor", -2.75, 0.35], ["ivone", -1.95, -0.35]]:
		l.append({"id": g[0], "boneco": g[0], "vira": Vector3(g[2], 0, 1), "pos": Vector3(g[1], 0, 0.72), "texto": "Cumprimentar o pessoal do bar", "acao": _pessoal_do_bar, "ao_lado": Vector3(-2.9, 0, 2.7), "alto": 1.95, "raio": 1.5, "peso": 0.5})
	if etapa < FUGA:
		l.append({"id": "norberto", "boneco": "norberto", "vira": Vector3(-0.15, 0, 1), "pos": Vector3(7.5, 0.35, 1.25), "texto": "Falar com o Norberto", "acao": _norberto, "ao_lado": Vector3(7.3, 0, 2.95), "alto": 1.95, "raio": 1.9, "peso": -0.3})
	l.append({"id": "gilberto", "boneco": "gilberto", "sentado": true, "rotina": ["papo", "bebendo", "sentado_fala"], "vira": Vector3(-1, 0, 0.3), "pos": Vector3(-0.65, 0.02, 1.75), "texto": "Falar com o Seu Gilberto", "acao": _gilberto, "ao_lado": Vector3(-1.0, 0, 3.1), "alto": 1.55, "raio": 1.6, "peso": -0.6})
	if etapa in [SENHA, BASTIDOR, TENDA, PLANO, PALCO]:
		l.append({"id": "lourdes", "boneco": "lourdes", "sentado": true, "vira": Vector3(1, 0, 0.3), "pos": LOURDES_NA_MESA, "texto": "Falar com a Dona Lourdes", "acao": _lourdes, "ao_lado": Vector3(-2.3, 0, 3.1), "alto": 1.5, "raio": 1.6})
	if etapa >= PLANO:
		l.append({"id": "helena", "boneco": "helena", "vira": Vector3(-0.4, 0, 1), "pos": Vector3(4.3, 0, 2.7), "texto": "Falar com a delegada", "acao": _helena, "ao_lado": Vector3(3.2, 0, 3.6), "alto": 1.9, "raio": 1.9, "peso": -0.2})
	else:
		l.append({"id": "violeta", "boneco": "violeta", "vira": Vector3(-0.4, 0, 1), "pos": Vector3(4.4, 0, 2.7), "texto": "Falar com a convidada", "acao": _violeta, "ao_lado": Vector3(3.2, 0, 3.6), "alto": 1.9, "raio": 1.9, "peso": -0.1})
	return l


func _sair_do_salao() -> void:
	if etapa == PALCO:
		await _falar([["Detetive", "Faltam minutos para as nove. Daqui eu não saio."]])
		return
	h.entrar("rua")


# ---------------------------------------------------------------- na praça

func abertura() -> void:
	for p in HERANCA:
		pistas.append(p)
		Jogo.anotar(p, HERANCA[p][0], HERANCA[p][1], true)
	await _falar([
		["Narrador", "Sábado, sete e meia da noite. Parque do Lago. Gravata no pescoço, cachecol por cima da gravata."],
		["Detetive", "No bolso, o que sobrou do caso da central: um livro de visitas, um \"sim\" colado e a lembrança de três discos."],
		["Pensamento", "A polícia achou dois. Alguém aqui dentro tem o terceiro."],
		["Detetive", "A Dona Lourdes fez questão de vir. Disse que baile sem ela é reunião."],
	])
	h.hud.objetivo(objetivo())


func entrou(lugar: String) -> void:
	if lugar == "rua" and etapa == FUGA:
		await _fuga()
	elif lugar == "salao" and etapa == SALAO and not pistas.has("catalogo"):
		h.pensa("Lustre, taça, sorriso. Gente demais falando ao mesmo tempo.")
	elif lugar == "bastidor" and etapa == BASTIDOR and _tem() == 0:
		h.pensa("Uma máquina com microfone. Nunca gostei de máquina que escuta.")
	elif lugar == "tenda" and not tenda_vista:
		tenda_vista = true
		await _falar([
			["Detetive", "Esta tenda ficava num terreno baldio, do outro lado da cidade."],
			["Pensamento", "Melhor não perguntar. Com a Zaíra, a resposta sempre demorava um café."],
			["Narrador", "Lá dentro, o barulho da festa sumiu. Até o lago ficou quieto."],
		])


func _examinar(id: String) -> void:
	await super(id)
	if id == "convite" and etapa == CONVITE:
		_avancar(PALAVRA)
		await _falar([["Detetive", "Eles querem a nossa voz na entrada. Dona Lourdes, nós dois precisamos combinar uma coisa."]])
	elif id == "cadastro" and etapa == PORTARIA:
		await _recusar_ficha()
	elif id == "catalogo" and etapa == SALAO:
		_avancar(SENHA)
		await _falar([
			["Detetive", "Quatorze mil vozes. O mesmo número da lista. Achei o meu disco."],
			["Pensamento", "Mas este aqui é de enfeite. O verdadeiro está atrás daquela porta."],
			["Detetive", "Porta com teclado. Em festa, sempre tem alguém que fala a senha alto demais."],
		])
	elif id in PROVAS_DO_BASTIDOR and etapa == BASTIDOR and _tem() == 3:
		await _microfonia()


func _lourdes() -> void:
	match etapa:
		CONVITE:
			await _falar([["Dona Lourdes", "Está elegante, menino! Só falta tirar esse cachecol. O convite está aqui no banco, lê para mim a letra miúda."]])
		PALAVRA:
			await _combinar_palavra()
		PORTARIA, SALAO:
			await _falar([["Dona Lourdes", "Vai indo. Eu entro com o Seu Gilberto, que ele prometeu me guardar cadeira."]])
		DANCA:
			await _danca()
		_:
			await _falar([["Dona Lourdes", "O canapé é pequeno, mas a Neide me deu oito. Aquele homem de sorriso grande já me perguntou duas vezes se o meu telefone está ligado."], ["Pensamento", "Duas vezes."]])


func _combinar_palavra() -> void:
	await _falar([
		["Detetive", "Dona Lourdes, se alguém ligar com a minha voz, como a senhora sabe que sou eu?"],
		["Dona Lourdes", "Ora. Pela voz."],
		["Detetive", "E se a voz for copiada?"],
		["Dona Lourdes", "...Que mundo, menino."],
		["Detetive", "Vamos combinar uma palavra. Só nós dois. Quem não souber, não sou eu."],
	])
	await _pergunta("Dona Lourdes", "E que palavra a gente usa?",
		["O nome do seu gato, que a senhora põe em toda foto.", "Jabuticaba. Aquela que eu roubei do vizinho e a senhora nunca contou a ninguém.", "1, 2, 3, 4."], 1,
		["Se está na internet, o golpista também sabe.", "", "Essa o golpista tenta antes do bom-dia."])
	await _falar([
		["Dona Lourdes", "Você ficou roxo até o domingo! Eu disse para a vizinha que era caxumba."],
		["Detetive", "E é por isso que serve. Se eu ligar com pressa, pergunte a palavra."],
		["Dona Lourdes", "Jabuticaba. Não esqueço."],
	])
	h.achou("palavra", "A palavra combinada", "Uma lembrança que nunca foi para a internet. Combine a sua em família. Se a pessoa não souber, desligue e ligue você para o número de sempre.")
	_avancar(PORTARIA)


func _suelen() -> void:
	match etapa:
		CONVITE, PALAVRA:
			await _falar([["Suélen", "Seu Dorival! Quer dizer... detetive. Já já eu atendo. Resolve a sua mãezinha primeiro."]])
		PORTARIA:
			await _falar([
				["Suélen", "Boa noite, bem-vindo ao Baile da Fundação! Nome, convite e signo?"],
				["Detetive", "Suélen! O que você faz aqui?"],
				["Suélen", "Bico, meu bem. O buffet me chamou, chamou a Neide, chamou todo mundo. Aplique não se paga sozinho."],
				["Pensamento", "A equipe inteira. Não sei se é coincidência ou reforço. Aceito os dois."],
				["Suélen", "Só que tem uma ficha esquisita no tablet. Lê antes de assinar. Aprendi com o senhor."],
			])
		_:
			await _falar([["Suélen", "Trouxe o meu livro de visitas na bolsa. Mulher prevenida vale por duas testemunhas."]])


func _recusar_ficha() -> void:
	h.roda = {"Suélen": h._gente.get("suelen"), "Seu Jair": h._gente.get("vigia")}
	h._foco = h._gente.get("suelen")
	await _pergunta("Suélen", "E aí, detetive? O que eu faço com esta ficha?",
		["Eu leio os três minutos. É só um \"Era uma vez\".", "Põe só o meu nome. Para entrar numa festa, o nome basta.", "Assina por mim."], 1,
		["Era uma vez um detetive que deu a própria voz de presente. Não.", "", "Assinatura emprestada foi o começo deste caso."])
	await _falar([
		["Suélen", "Só o nome! E sabe do que mais? Vou oferecer assim para todo mundo."],
		["Seu Jair", "Pode passar, detetive. Do banco para o baile, e o mesmo par de sapatos."],
		["Pensamento", "Coletar só o necessário. A secretária entendeu antes da Fundação."],
	])
	h.roda = {}
	h._foco = null
	_avancar(SALAO)


func _vigia() -> void:
	await _falar([["Seu Jair", "Sem passar na recepção, não entra. Nem o senhor. Principalmente o senhor."]] if etapa < SALAO else [["Seu Jair", "Hoje só barrei um penetra: um pato. Estava sem convite e com muita opinião."]])


func _motorista() -> void:
	if "motorista" in papos:
		await _falar([["Motorista", "Se alguém perguntar, eu conto. Mas alguém tem que perguntar."]])
		return
	_medir("ABERTURA: MOTORISTA", 15, Color(1.0, 0.82, 0.45))
	await _falar([
		["Motorista", "Boa noite. O carro é da Fundação, o senhor não encosta."],
		["Pensamento", "Motorista de sexta, cinco da tarde. Sapato gasto, carro caro. Está em pé há horas, e ninguém trouxe um copo d'água."],
	])
	while true:
		var r: int = await Jogo.dialogo.escolher("Motorista", "Precisa de alguma coisa?", ["Você buscava pastas na Rua do Comércio Velho, não é?", "Quer uma água? Festa é ruim para quem espera do lado de fora.", "Bonito carro. Quanto custou?"])
		if r == 1:
			break
		Jogo.som("erro", -4.0)
		h.clareza = maxf(0.0, h.clareza - 5.0)
		await _falar([["Motorista", "Não sei de pasta nenhuma."], ["Pensamento", "Fui direto demais. Assustado, ninguém lembra de nada."]] if r == 0 else [["Motorista", "Mais do que eu ganho em dez anos."], ["Pensamento", "Ótimo, velho. Agora ele está triste."]])
	Jogo.som("acerto", -4.0)
	_medir(medidor["nome"], 100, medidor["cor"])
	await _falar([
		["Motorista", "...Poxa. É o primeiro que pergunta. Aceito, sim."],
		["Motorista", "Doze anos dirigindo para o doutor. Toda sexta era a mesma coisa: pasta vazia na ida, pasta cheia na volta."],
		["Detetive", "E o que tinha dentro?"],
		["Motorista", "Diziam que era cadastro de doação. Semana passada não foi pasta. Foi um disco, embrulhado em guardanapo de coxinha."],
		["Pensamento", "VOZES 3. Embalagem original."],
		["Motorista", "Minha mãe é aposentada, moço. Parou de atender telefone. Será que...?"],
		["Detetive", "Guarde essa pergunta. Hoje à noite alguém vai querer ouvir."],
	])
	medidor = {}
	papos.append("motorista")
	h.achou("motorista", "O motorista de sexta", "Ele levou o disco VOZES 3 da central para a Fundação, sem saber o que era. Confere com o livro da Suélen, dia e hora.")


func _cida() -> void:
	await _falar([
		["Dona Cida", "De dia é café, de noite é pipoca, sábado é baile. Eu sou a única empresa desta cidade que funciona."],
		["Dona Cida", "Essa tenda roxa apareceu hoje cedo. Não pediu alvará, não fez barulho. Até o gato entrou."],
	])


func _rodgers() -> void:
	h.roda = {"Rodgers": h._gente.get("rodgers"), "Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b")}
	if not conhece_rodgers:
		conhece_rodgers = true
		h.plano(Vector3(0.2, 2.1, -120.4), Vector3(4.9, 0.85, -122.2))
		await _falar([
			["Detetive", "O criador do nosso mundo, à deriva num cisne."],
			["Rodgers", "Boa noite, detetive! Não é deriva. É navegação exploratória."],
			["Ajudante nº 2", "A gente está parado aqui faz meia hora."],
			["Rodgers", "Eu criei o lago, criei o pedalinho e esqueci de criar a marcha a ré."],
			["Ajudante nº 1", "Eu pedalo, ele manobra. Por isso a gente roda."],
			["Pensamento", "Três pessoas, um cisne e nenhum plano. Parece a minha juventude."],
			["Rodgers", "Mas daqui se vê a festa inteira. Precisando de dica, é só gritar da ponte."],
		])
		h.plano()
		for p in h.pontos:
			if p["id"] == "rodgers":
				p["texto"] = "Pedir uma dica ao Rodgers"
	await _falar([["Rodgers", dica()]])
	h.roda = {}


func dica() -> String:
	match etapa:
		CONVITE:
			return "O convite está no banco, do lado da Dona Lourdes. Leia a letra miúda: é lá que mora o problema."
		PALAVRA:
			return "Combine uma palavra com a Dona Lourdes. Tem que ser uma lembrança que nunca foi para a internet."
		PORTARIA:
			return "A recepção fica antes da passarela. Leia a ficha do tablet antes de aceitar qualquer coisa."
		SALAO:
			return "No salão, olhe o catálogo do leilão, perto dos pedestais. Repare no lote mais estranho."
		SENHA:
			return "Papagaio de chapelaria ouve tudo o que dizem ao lado dele. Fica a dica. E o Dr. Couto adora falar de si."
		BASTIDOR:
			return "Nos bastidores são três provas: o disco, a tela da máquina e um envelope no espelho."
		TENDA:
			return "Você está com a cara de quem leu cem contratos. Vai à tenda da Zaíra, a roxa, na praça. Lá a cabeça recarrega e as provas se ligam."
		PLANO:
			return "A delegada já chegou: terno escuro, perto do palco. Combine com ela antes de subir."
		PALCO:
			return "Peça o microfone à Priscila. E, para cada mentira, escolha a prova que fala daquilo, não a mais barulhenta."
		FUGA:
			return "Ele saiu correndo para o lago! Olhe para cá quando chegar na ponte."
		DANCA:
			return "O caso está resolvido. Agora tem uma senhora na praça que não veio só pelos canapés."
	return "Fase resolvida! E achamos a marcha a ré: é só virar o cisne."


func _ajudantes() -> void:
	h.roda = {"Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b"), "Rodgers": h._gente.get("rodgers")}
	if falou_ajudantes:
		await _falar([["Ajudante nº 2", "O pato passou por nós três vezes. Ele está rindo."]])
	else:
		falou_ajudantes = true
		await _falar([
			["Ajudante nº 1", "Detetive! Lá em casa a gente também tem palavra secreta!"],
			["Detetive", "Muito bem. E qual é?"],
			["Ajudante nº 2", "Se a gente contar, deixa de ser secreta."],
			["Ajudante nº 1", "Era um teste, né?"],
			["Detetive", "Era. Vocês passaram. Muito adulto de gravata não passaria."],
		])
	h.roda = {}


func _ver_capivara() -> void:
	if conhece_capivara:
		await _falar([["Detetive", "Ela continua aí. É a única que não quer vender nada hoje."]])
		return
	conhece_capivara = true
	h.plano(Parque3D.CAPIVARA + Vector3(-1.4, 1.2, 2.3), Parque3D.CAPIVARA + Vector3(0, 0.55, 0))
	await _falar([
		["Detetive", "A capivara do largo. Com a mesma laranja. Ela também recebeu convite?"],
		["Narrador", "Ela piscou devagar, como quem já leu a letra miúda e recusou."],
	])
	h.plano()


# ---------------------------------------------------------------- no salão

func _anselmo() -> void:
	await _falar([
		["Seu Anselmo", "Chapelaria é igual portaria, só que os casacos não reclamam do elevador."],
		["Seu Anselmo", "O Louro veio de gravata. Repete tudo o que os engravatados cochicham aqui. Já pedi desculpa três vezes."],
	])


func _louro() -> void:
	if etapa < SENHA:
		await _falar([["Louro", "CUIDANDO DE QUEM CUIDOU! GORJETA, NÃO! CURRÚPACO!"], ["Pensamento", "Resumiu a Fundação em duas frases."]])
		return
	sabe_senha = true
	await _falar([
		["Louro", "CASACO AZUL! CASACO AZUL! NÃO PERDE O TICKET!"],
		["Louro", "A SENHA DOS FUNDOS É ARARA QUARENTA E UM! FALA BAIXO, NORBERTO!"],
		["Seu Anselmo", "Louro! Isso é segredo!"],
		["Pensamento", "Senha dita em voz alta é senha de todo mundo. Inclusive do papagaio."],
	])


func _neide() -> void:
	if etapa >= PLANO:
		await _falar([["Neide", "O senhor voltou com outra cara! Descansado. Vai lá. A gente está aqui."]])
		return
	await _falar([
		["Neide", "Detetive! Canapé? São pequenos, mas a minha filha diz que comida de festa não conta."],
		["Detetive", "E o depoimento?"],
		["Neide", "Falei tudo para a delegada. Dormi a noite inteira, pela primeira vez em meses."],
		["Neide", "O senhor é que está abatido. Este barulho acaba com qualquer um. Se precisar, sai um pouco, respira."],
	])


func _couto() -> void:
	if "couto" in papos:
		await _falar([["Dr. Couto", "Guardou o meu cartão? Abro qualquer porta. Abri tantas que nem lembro."], ["Pensamento", "Eu lembro de uma."]])
		return
	_medir("VAIDADE DO DR. COUTO", 30, Color(0.70, 0.80, 1.0))
	await _falar([
		["Dr. Couto", "Doutor Couto, consultor. Conheço todo mundo na Previdência. E o senhor, quem é?"],
		["Pensamento", "Relógio de dois salários. Cartão de visita na mão antes do aperto de mão. Quer plateia."],
	])
	while true:
		var r: int = await Jogo.dialogo.escolher("Dr. Couto", "Já nos conhecemos?", ["O senhor vendeu a senha do convênio.", "Ouvi dizer que ninguém entende de sistema como o senhor.", "Não. E pretendo manter assim."])
		if r == 1:
			break
		Jogo.som("erro", -4.0)
		h.clareza = maxf(0.0, h.clareza - 5.0)
		await _falar([["Dr. Couto", "Como disse?"], ["Detetive", "Que o senhor VENCEU na área do convênio!"], ["Pensamento", "Preciso parar de pensar com a boca."]] if r == 0 else [["Dr. Couto", "Grosseiro."], ["Pensamento", "Verdade. Mas assim ele não fala."]])
	Jogo.som("acerto", -4.0)
	_medir(medidor["nome"], 100, medidor["cor"])
	await _falar([
		["Dr. Couto", "Ah! Um homem bem informado! Eu montei o acesso dos convênios. Número 07. O número sou eu que escolho, dá sorte."],
		["Dr. Couto", "Fique com o meu cartão. Está até impresso: \"conveniado07\". Chique, não?"],
		["Pensamento", "Conveniado07. A senha que abriu o cadastro da Dona Lourdes. Ele pôs no cartão de visita."],
		["Detetive", "Muito chique. Vou guardar com carinho."],
	])
	medidor = {}
	papos.append("couto")
	h.achou("cartao", "O cartão do Dr. Couto", "O dono da senha conveniado07, vendida por quinze mil reais. Vaidade vaza mais do que sistema.")


func _violeta() -> void:
	await _falar([
		["Violeta", "Vim pelo Lote 3. Um coro de idosos, que delicadeza! Vou tocar no meu jardim."],
		["Detetive", "A senhora ouviu uma amostra?"],
		["Violeta", "Um pedacinho. Só diziam \"sim\". Sim, sim, sim. Achei moderno."],
		["Violeta", "Mas não vou levar. Tem alguém por telefone, de fora, que cobre qualquer lance. E não quer dizer o nome."],
	])


func _gilberto() -> void:
	await _falar([
		["Seu Gilberto", "Me deram uma medalha: \"Aposentado do Ano\". É de chocolate."],
		["Seu Gilberto", "E pediram um depoimento gravado. Três minutos, falando bem devagar. Eu disse que só falo depressa."],
		["Pensamento", "Aprendeu rápido. Merecia a medalha de verdade."],
	])


func _pessoal_do_bar() -> void:
	h.roda = {"Seu Nestor": h._gente.get("nestor"), "Ivone": h._gente.get("ivone")}
	await _falar([
		["Seu Nestor", "Detetive! O Bar Noir veio em peso. Peso é comigo, a elegância é com a Ivone."],
		["Ivone", "Pediram para eu ler uma historinha no tablet. A Suélen não deixou. Disse que aqui quem fala é o dono da voz."],
		["Pensamento", "A notícia está correndo. Devagar, mas do lado certo."],
	])
	h.roda = {}


func _priscila() -> void:
	if etapa == PALCO:
		await _palco()
		return
	await _falar([
		["Priscila", "Detetive! Sou a apresentadora! Meu primeiro trabalho com a minha voz e o meu nome."],
		["Priscila", "Só que no roteiro está escrito que às nove entra uma \"gravação minha\". Eu não gravei nada."],
		["Pensamento", "A máquina veio à festa."],
	])


func _norberto() -> void:
	if etapa == PALCO:
		await _falar([["Norberto", "Com licença, meu caro. O palco me chama."], ["Pensamento", "Vai. Eu chego já."]])
		await _palco()
		return
	await _falar([
		["Norberto", "O nosso programador! Que honra. Norberto Albuquerque. Cuidando de quem cuidou de nós."],
		["Pensamento", "O sorriso do cartaz. De perto, tem mais dente."],
		["Norberto", "Soube que o senhor esteve numa... empresa de telefonia. Uma pena o que houve lá."],
		["Detetive", "O senhor conhecia?"],
		["Norberto", "Nunca ouvi falar. Experimente o canapé."],
		["Pensamento", "Mentiu com a boca cheia. Até para mentir falta educação."],
	])


func _porta_vip() -> void:
	if etapa < SENHA:
		await _falar([["Detetive", "\"Privativo.\" Em festa beneficente. Antes de mexer aí, quero saber o que eles vendem."]])
		return
	if etapa > SENHA:
		h.entrar("bastidor")
		return
	if not sabe_senha:
		await _falar([["Detetive", "Teclado com senha. Alguém nesta festa já disse em voz alta. Sempre dizem."]])
		return
	await _pergunta("Teclado", "DIGITE A SENHA",
		["CASACO AZUL", "GORJETA NÃO", "ARARA 41"], 2,
		["Isso era o ticket da chapelaria.", "Isso era o Norberto sendo o Norberto.", ""])
	_avancar(BASTIDOR)
	h.entrar("bastidor")


# ---------------------------------------------------------------- bastidores

func _wellington() -> void:
	if etapa == BASTIDOR and not "wellington" in papos:
		papos.append("wellington")
		await _falar([
			["Wellington", "Tio! Me chamaram para cuidar do som. Só que esta máquina aqui é do Botelho. Eu reconheço os parafusos."],
			["Detetive", "O que ela faz?"],
			["Wellington", "Você põe um disco de vozes e escreve um texto. Ela fala com a voz que você escolher. Qualquer uma."],
			["Pensamento", "Qualquer uma. Inclusive a de quem já morreu, Zaíra."],
			["Wellington", "Programaram uma ligação para as nove. Não deixaram eu ver para quem."],
		])
	elif etapa == TENDA:
		await _falar([["Wellington", "Vai respirar, tio. Eu fico de olho na máquina até as nove."]])
	elif etapa >= PLANO:
		await _falar([["Wellington", "Microfone do palco aberto, gravando com aviso na tela. Tudo certinho, com consentimento."]])
	else:
		await _falar([["Wellington", "O disco está na máquina, e a tela mostra a próxima tarefa. Ah, e tem um envelope no espelho."]])


func _microfonia() -> void:
	h.roda = {"Wellington": h._gente.get("wellington")}
	await _falar([
		["Pensamento", "Com a minha voz. Eles vão ligar para ela com a MINHA voz."],
		["Wellington", "Tio, cuidado com esse botão!"],
	])
	Jogo.som("chiado", 2.0)
	h._tremor = 0.8
	h.clareza = 8.0
	await _falar([
		["Narrador", "A caixa de som gritou. Depois, o mundo inteiro zuniu."],
		["Detetive", "Não enxergo nem o meu pensamento."],
		["Pensamento", "Música, taça, sorriso, contrato, microfonia. Tenho todas as peças e nenhuma se encaixa."],
		["Wellington", "Você está branco, tio. Sai um pouco. Eu seguro a máquina."],
		["Detetive", "Tem uma tenda roxa na praça. Eu conheço aquela tenda."],
	])
	h.roda = {}
	_avancar(TENDA)


# ---------------------------------------------------------------- a tenda

func _computador() -> void:
	await _falar([["Detetive", "Ligado. Sempre ligado. Nem sei onde ela arrumou tomada no meio do parque."]])
	var c := Computador.new()
	h.add_child(c)
	c.abrir([
		"ZAIRA-DOS 3.1    640K LIVRES",
		"",
		"C:\\> ULTIMO ACESSO",
		"",
		"USUARIO ......... ZAIRA",
		"DATA ............ HOJE, 18H02",
		"",
		"RECADO PARA: VOCE SABE QUEM",
		"\"VOZ SE COPIA. LEMBRANCA, NAO.",
		"  E TIRA ESSE CACHECOL NO BAILE.\"",
		"",
	])
	await c.fechou
	await _falar([["Detetive", "Hoje. Às seis e dois."], ["Pensamento", "Relógio de computador velho atrasa. É isso. Tem que ser isso."]])


func _pensar() -> void:
	var completo: bool = await h.pensar()
	if completo and etapa == TENDA:
		Jogo.liberar()
		await h.aparicao(true)
		await _falar([
			["Zaíra", "Chegou com a cabeça cheia e o estômago vazio. Igualzinho ao nosso casamento."],
			["Detetive", "Eles têm a minha voz, Zaíra."],
			["Zaíra", "Têm o som. A voz é outra coisa. A voz é o que você escolhe dizer."],
			["Zaíra", "Esse homem ganha dinheiro falando pelos outros. Então faz o contrário: deixa cada um falar por si."],
			["Detetive", "No palco. Com o microfone aberto."],
			["Zaíra", "E leva o que você já tem no bolso. Prova boa não estraga de um caso para o outro."],
		])
		await h.aparicao(false)
		Jogo.bloquear()
	await h.acordar()
	if completo and etapa == TENDA:
		protegido = true
		_avancar(PLANO)
		await _falar([
			["Detetive", "Limpo. Cada prova no seu lugar. O barulho pode tocar à vontade."],
			["Pensamento", "O livro da Suélen, o \"sim\" colado, o disco, o contrato. Quatro mentiras, quatro respostas."],
		])
	elif etapa < TENDA:
		await _falar([["Detetive", "Melhor. As letras pararam de dançar."]])


# ---------------------------------------------------------------- o palco

func _helena() -> void:
	if etapa != PLANO:
		await _falar([["Delegada Helena", "Estou de serviço. O canapé é disfarce."]])
		return
	await _falar([
		["Delegada Helena", "Você de gravata. Agora já vi de tudo."],
		["Detetive", "Helena. O disco está lá atrás. O Norberto assinou a venda em nome próprio."],
		["Delegada Helena", "Ótimo. O mandado do juiz está na bolsa. O que eu faço?"],
	])
	await _pergunta("Delegada Helena", "Entro agora ou espero?",
		["Entra agora, quebrando a porta.", "Espera as nove. Ele vai se entregar no microfone, e as vítimas vão ouvir.", "Deixa comigo, eu roubo o disco."], 1,
		["Sem barulho. Barulho eu já tive demais hoje.", "", "Prova roubada não vale nada. Ela tem mandado, eu tenho juízo."])
	await _falar([
		["Delegada Helena", "Nove em ponto. Se ele correr, tem gente minha na rua e um lago em volta."],
		["Detetive", "Ninguém foge de um lago."],
		["Pensamento", "Espero não me arrepender dessa frase."],
	])
	_avancar(PALCO)


func _palco() -> void:
	h._colocar_perto(Vector3(3.0, 0, 3.4), Vector3(1, 0, -0.5))
	h.roda = {}
	for n in [["Norberto", "norberto"], ["Priscila", "priscila"], ["Dona Lourdes", "lourdes"], ["Seu Gilberto", "gilberto"], ["Delegada Helena", "helena"], ["Neide", "neide"], ["Dr. Couto", "couto"]]:
		h.roda[n[0]] = h._gente.get(n[1])
	h.plano(Vector3(4.0, 1.75, 6.4), Vector3(7.0, 1.45, 1.2))
	await _falar([
		["Narrador", "Nove da noite. A luz baixou. O salão inteiro olhou para o palco."],
		["Priscila", "Com vocês, o presidente da Fundação... Norberto Albuquerque."],
		["Norberto", "Amigos! Hoje vamos ouvir o futuro. Uma demonstração, ao vivo, para um comprador muito especial."],
	])
	# a ligação com a voz copiada
	h.plano(Vector3(-4.3, 1.35, 3.9), Vector3(-2.2, 1.0, 1.7))
	Jogo.som("telefone", 0.0)
	await _falar([
		["Narrador", "No meio do salão, um telefone tocou. Era o da Dona Lourdes."],
		["Dona Lourdes", "Alô?"],
		["Voz igual à sua", "Mãe? Sou eu. Deu um problema. Preciso que a senhora diga \"sim\" e leia o número do cartão. Rápido."],
	])
	h.plano(Vector3(1.6, 1.7, 5.6), Vector3(3.0, 1.5, 3.4))
	await _falar([["Pensamento", "É a minha voz. É a minha voz, e eu estou de boca fechada."]])
	h.plano(Vector3(-4.0, 1.3, 3.5), Vector3(-2.3, 1.05, 1.75))
	await _falar([
		["Dona Lourdes", "Menino... você está com tanta pressa."],
		["Voz igual à sua", "Muita, mãe! Não dá tempo de explicar!"],
		["Dona Lourdes", "Então me diz a palavra."],
		["Voz igual à sua", "...Que palavra, mãe?"],
		["Narrador", "O salão prendeu a respiração."],
		["Dona Lourdes", "JABUTICABA, SEU SEM-VERGONHA!"],
		["Narrador", "Ela desligou. Alguém aplaudiu. Depois, todo mundo."],
	])
	Jogo.som("vitoria", -4.0)
	# ele sobe ao palco
	h._colocar_perto(Vector3(8.0, 0, 2.75), Vector3(-0.35, 0, -1))
	h.plano(Vector3(4.6, 1.9, 5.6), Vector3(7.1, 1.35, 1.4))
	await _falar([
		["Detetive", "Boa noite. Eu sou o original."],
		["Norberto", "Seguranças! Este homem está... estragando a arte!"],
		["Priscila", "O microfone é dele agora. E está ligado."],
		["Pensamento", "Ele vai mentir. Para cada mentira, uma prova. Está tudo no lugar."],
	])
	_medir("A PLATEIA", 30, Color(1.0, 0.86, 0.5))
	for i in MENTIRAS.size():
		await _rodada(i)
	_medir(medidor["nome"], 100, medidor["cor"])
	await _falar([
		["Neide", "O robô falava. A gente acalmava. E o senhor mandava o motorista buscar."],
		["Dr. Couto", "Eu só emprestei uma senha! Quer dizer... eu não estava aqui!"],
		["Delegada Helena", "Estava, sim, doutor. Está até no cartão. Ninguém sai."],
		["Norberto", "Cuidando de... cuidando de mim! Com licença!"],
		["Narrador", "Ele largou o microfone e correu para a porta do lago. De sapato de verniz."],
	])
	h.plano()
	h.roda = {}
	medidor = {}
	_avancar(FUGA)
	h._ao_chegar()


func _rodada(i: int) -> void:
	var m: Array = MENTIRAS[i]
	await _falar([["Norberto", m[0]]])
	while true:
		var mostra: Array = NOMES.keys().map(func(id): return [id, NOMES[id], h.rua.lisa("historia/" + id)])
		var c := Confronto.new()
		h.add_child(c)
		c.abrir("NORBERTO", m[0], mostra, i + 1, MENTIRAS.size())
		var id: String = await c.escolheu
		if id == m[1]:
			break
		Jogo.som("erro", -4.0)
		h.clareza = maxf(0.0, h.clareza - 6.0)
		_medir(medidor["nome"], medidor["valor"] - 8.0, medidor["cor"])
		await _falar([["Pensamento", ERROS[id]]])
	Jogo.som("acerto", 0.0)
	h._tremor = 0.25
	_medir(medidor["nome"], medidor["valor"] + 17.0, medidor["cor"])
	await _falar(m[2])


# ---------------------------------------------------------------- a fuga e a dança

func _fuga() -> void:
	var r := h.rua as Parque3D
	h._ocupado = true
	h._colocar_perto(Vector3(0.2, 0, -128.0), Vector3(-1, 0, 0.4))
	r.fuga.visible = true
	r.fuga.position = Vector3(-4.6, -0.18, -131.0)
	r.fuga.rotation.y = PI
	var ele := h._boneco(r.fuga, "norberto")
	ele.ambiente(luz_da_rua)
	ele.sentado = true
	ele.position = Vector3(0, 0.3, 0.35)
	ele.encarar(Vector3(0, 0, -1))
	ele.mover(0.0, 0.0)
	var dona := h._boneco(r, "helena")
	dona.ambiente(luz_da_rua)
	dona.position = Vector3(-0.6, 0.16, -125.6)
	dona.encarar(Vector3(-1, 0, -0.3))
	dona.mover(0.0, 0.0)
	h.roda = {"Norberto": ele, "Delegada Helena": dona}
	# o pedalinho do Rodgers dá a volta e fecha o caminho
	r.bloqueio.visible = true
	r.bloqueio.position = Vector3(-4.75, -0.18, -117.9)
	for g in [["Rodgers", "rodgers", Vector3(-0.42, 0.24, 0.3)], ["Ajudante nº 1", "ajudante_a", Vector3(0.45, 0.24, 0.3)], ["Ajudante nº 2", "ajudante_b", Vector3(0.1, 0.24, 1.3)]]:
		var b := h._boneco(r.bloqueio, g[1])
		b.ambiente(luz_da_rua)
		b.sentado = true
		b.position = g[2]
		b.encarar(Vector3(0, 0, -1))
		b.mover(0.0, 0.0)
		h.roda[g[0]] = b
	h.plano(Vector3(1.1, 2.3, -123.2), Vector3(-4.4, 0.7, -128.0))
	var nada := h.create_tween()
	nada.tween_property(r.fuga, "position:z", -124.6, 26.0)
	h._ocupado = false
	await _falar([
		["Narrador", "No lago, um cisne branco fugia da polícia. A dois quilômetros por hora."],
		["Norberto", "Vocês nunca vão me alcançar!"],
		["Delegada Helena", "Estou andando do seu lado, doutor."],
		["Norberto", "Então eu vou... mais rápido!"],
		["Narrador", "Não foi."],
	])
	nada.kill()
	r.fuga.position.z = minf(r.fuga.position.z, -126.5)
	h.plano(Vector3(0.9, 2.5, -117.6), Vector3(-4.5, 0.7, -122.0))
	nada = h.create_tween()
	nada.tween_property(r.bloqueio, "position:z", -119.3, 7.0)
	await _falar([
		["Rodgers", "Ei! Eu criei este lago! Aqui é contramão!"],
		["Ajudante nº 1", "Pai, pedala! Fecha ele!"],
		["Ajudante nº 2", "É agora que a gente roda!"],
	])
	nada.kill()
	h._ocupado = true
	Jogo.bloquear()
	nada = h.create_tween().set_parallel()
	nada.tween_property(r.fuga, "position:z", -124.3, 0.9)
	nada.tween_property(r.bloqueio, "position:z", -120.5, 0.9)
	await nada.finished
	Jogo.liberar()
	h._ocupado = false
	Jogo.som("lata", 2.0)
	h._tremor = 0.5
	await _falar([
		["Narrador", "Os dois cisnes se encontraram com um \"toc\". O Norberto ficou olhando para o próprio reflexo. Não gostou."],
		["Delegada Helena", "Norberto Albuquerque, o senhor está preso. Pode descer. Ou pedalar até mim, eu espero."],
		["Motorista", "Delegada? Eu dirigi doze anos para ele. Hoje eu levo os senhores. E conto tudo no caminho."],
		["Detetive", "Ninguém foge de um lago. Eu sabia."],
		["Pensamento", "Não sabia, não."],
	])
	h._ocupado = true
	Jogo.bloquear()
	await h.create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.5).finished
	h.roda = {}
	h._foco = null
	ele.queue_free()
	dona.queue_free()
	r.fuga.visible = false
	r.bloqueio.visible = false
	for b in r.bloqueio.find_children("*", "Boneco3D", false, false):
		b.queue_free()
	h.plano()
	h._colocar_perto(Vector3(0.0, 0, -107.0), Vector3(0, 0, 1))
	_avancar(DANCA)
	h._ao_chegar()
	await h.create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.5).finished
	Jogo.liberar()
	h._ocupado = false
	await _falar([
		["Narrador", "Onze da noite. As viaturas foram embora. A música, não: a Priscila achou o microfone de novo."],
		["Detetive", "A Dona Lourdes está no banco da praça. Com uma cadeira de canapés."],
	])
	h._salvar()


## Um giro lento: cada um de um lado do centro, sempre de frente para o outro.
func _dancar(dt: float) -> void:
	_giro_da_danca += dt * 0.5
	var lado := Vector3(sin(_giro_da_danca), 0, cos(_giro_da_danca)) * 0.25
	h.pos = DANCAM + lado
	h._corpo.position = Vector3(h.pos.x, h._altura(), h.pos.z)
	_par.position = Vector3(DANCAM.x - lado.x, h._altura(), DANCAM.z - lado.z)
	h.olhando = -lado.normalized()
	h.boneco.encarar(h.olhando)
	_par.encarar(lado)
	h.boneco.mover(dt, 0.3)
	_par.mover(dt, 0.3)


func _apagar(escuro: float) -> void:
	h._ocupado = true
	Jogo.bloquear()
	await h.create_tween().tween_property(Jogo._fade, "color:a", escuro, 0.5).finished
	Jogo.liberar()
	h._ocupado = false


func _danca() -> void:
	await _falar([
		["Dona Lourdes", "Acabou, menino?"],
		["Detetive", "Acabou. O disco está com a polícia. As pessoas vão ser avisadas, uma por uma, pelo caminho certo."],
		["Dona Lourdes", "E a sua voz, que eles copiaram?"],
	])
	await _pergunta("Dona Lourdes", "Como eu vou saber que é você, da próxima vez?",
		["Pela voz, como sempre.", "Pela palavra. E a senhora pode desligar e me ligar de volta.", "Não atenda mais ninguém."], 1,
		["A voz eles copiam em segundos. Hoje a senhora viu.", "", "Aí o golpista ganhou: deixou a senhora sozinha."])
	await _falar([
		["Dona Lourdes", "Jabuticaba. ...Você ainda me deve uma dança. Desde a formatura."],
		["Detetive", "Eu não fui à formatura. Estava consertando um programa."],
		["Dona Lourdes", "Eu sei. Eu guardei o lugar."],
	])
	await _apagar(1.0)
	_par = h._boneco(h.rua, "lourdes")
	_par.ambiente(luz_da_rua)
	_par.danca = "segue"
	h._andando_so = true
	h.boneco.soltar()
	h.boneco.danca = "conduz"
	h.hud.visible = false
	h.plano(Vector3(7.6, 1.5, -105.0), Vector3(5.9, 1.15, -109.4))
	var cao: Dictionary = h._bichos["caramelo"]
	cao["no"].position = Vector3(DANCAM.x - 1.25, 0.16, DANCAM.z + 0.7)
	cao["casa"] = cao["no"].position
	await _apagar(0.0)
	await _falar([
		["Narrador", "Na beira do lago, um velho de cachecol e uma senhora de cabelo branco dançaram devagar. O caramelo marcou o compasso com o rabo."],
		["Pensamento", "Setenta anos para aprender. Dois para lá, dois para cá."],
	])
	var rapaz := h._boneco(h.rua, "wellington")
	rapaz.ambiente(luz_da_rua)
	rapaz.position = DANCAM + Vector3(1.5, 0.16, 1.1)
	rapaz.encarar(DANCAM - rapaz.position)
	rapaz.mover(0.0, 0.0)
	_rapaz = rapaz
	_par.danca = ""
	h.boneco.danca = ""
	h._andando_so = false
	h._colocar_perto(DANCAM + Vector3(0.05, 0, 0.35), rapaz.position - DANCAM)
	_par.position = Vector3(DANCAM.x - 0.45, h._altura(), DANCAM.z - 0.35)
	_par.encarar(rapaz.position - _par.position)
	_par.mover(0.0, 0.0)
	h.roda = {"Wellington": rapaz, "Dona Lourdes": _par}
	h.plano(Vector3(6.0, 1.6, -105.7), Vector3(7.1, 1.25, -108.8))
	await _falar([
		["Narrador", "Foi quando o Wellington apareceu, com um fone na mão."],
		["Wellington", "Tio, desculpa. A delegada pediu para eu conferir o disco. A faixa 1 não é de aposentado. É antiga, de quatro anos atrás."],
		["Wellington", "É uma moça. Ela diz assim: \"para de pagar essa luz, velho teimoso\"."],
	])
	(h.rua as Parque3D).sumir_tenda()
	h.plano(Vector3(-2.2, 1.7, -92.6), Vector3(-8.6, 0.9, -98.0))
	await _falar([["Narrador", "O mantra parou no radinho. Do outro lado da praça, no lugar da tenda, só havia grama."]])
	h.plano(Vector3(7.0, 1.65, -107.0), Vector3(6.4, 1.45, -108.8))
	await _falar([
		["Detetive", "...Zaíra."],
	])
	_avancar(FIM)
	h._salvar()
	h.jogando = false
	Jogo.som("vitoria")
	h.janela("O QUE É REAL NESTA HISTÓRIA", REAL, [["Continuar", encerrar]], 10)


func encerrar() -> void:
	h.fechar_janela()
	Jogo.som("blip")
	h.janela("FIM DA FASE 4", "Pistas encontradas: %d de %d\n%s\n\nPontas soltas: quem gravou a voz da Zaíra há quatro anos? Quem era o comprador do telefone? E de quem é a mão que move a tenda?\n\nAs respostas estão na Fase 5: a faixa 1." % [pistas.size(), TOTAL, "Você achou tudo. Até o pato ficou sem opinião." if pistas.size() == TOTAL else "Ainda ficou coisa para achar na praça ou no salão."], [
		["Ir ao museu: Fase 5", func(): h.trocar_fase(5)],
		["Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn")],
		["Jogar de novo", func(): h.trocar_fase(4)], ["Rever a Fase 3", func(): h.trocar_fase(3)]])
