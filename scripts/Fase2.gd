class_name Fase2
extends Fase
## Fase 2 do Modo História: "O dinheiro tem pressa". Na manhã seguinte, o detetive
## segue um Pix pelo calçadão. Pessoas, banco, empresas e fundação são inventados;
## o que aconteceu de verdade está em REAL, com as fontes.

enum {CHEGAR, PIX, BANCO, CONTRATO, RASTRO, PENSAO, CELULAR, SALA, BRIGA, PENSAR, CONTAR, FIM}

const TOTAL := 12
const ESSENCIAIS := {CELULAR: ["celular", "selfie"], SALA: ["lista", "recibo"]}

const PAPEIS := {
	"pix": {
		"titulo": "COMPROVANTE DE PIX",
		"cor": Color(0.88, 0.95, 0.93),
		"linhas": ["Valor: R$ 320,00", "Descrição: taxa de urgência", "Para: Jéferson A. da Silva · CPF ***.482.109-**", "Feito às 12h47, onze minutos depois da ligação"],
		"certa": 2,
		"erradas": {0: "Mais um pedaço da aposentadoria. Mas para quem?", 3: "Onze minutos. É a pressa que eles vendem. Falta o nome."},
		"nota": ["Comprovante do Pix", "Desta vez o dinheiro caiu na conta de uma pessoa, o Jéferson, e não na da NA Cobranças. O CPF vem mascarado: dá para conferir sem expor o resto."],
	},
	"contrato": {
		"titulo": "EMPRÉSTIMO Nº 0047",
		"linhas": ["Valor: R$ 8.000,00 em 84 vezes de R$ 212,00", "Vendido por: NA Cobranças Digitais", "Assinado com vídeo do rosto, às 3h12 da manhã", "Dinheiro enviado para: conta de terceiro"],
		"certa": 2,
		"erradas": {1: "A NA de novo. Mas como ela conseguiu a assinatura?", 3: "O dinheiro nem passou pela mão dela. Grave. Só que alguém assinou. Como?"},
		"nota": ["Contrato do empréstimo", "Assinaram com o rosto dela, de madrugada. Ela dorme às nove. Biometria do rosto é dado sensível para a LGPD (art. 5º) e pede cuidado dobrado."],
	},
	"cartaz_med": {
		"titulo": "CAIU NUM GOLPE POR PIX?",
		"cor": Color(0.86, 0.92, 0.97),
		"linhas": ["Guarde as conversas e o comprovante", "Avise o seu banco na hora", "O pedido de devolução pode ser feito em até 80 dias", "O banco nunca pede a sua senha"],
		"certa": 2,
		"erradas": {1: "Na hora, sim: o dinheiro corre. Mas e se a pessoa só descobrir depois?"},
		"nota": ["Devolução do Pix (MED)", "Quem caiu em golpe por Pix pode pedir a devolução ao próprio banco em até 80 dias. Só volta o que ainda houver nas contas, então avise logo. Boleto não entra nessa regra."],
	},
	"renda": {
		"titulo": "RENDA EXTRA SEM SAIR DE CASA",
		"cor": Color(1.0, 0.91, 0.55),
		"linhas": ["Ganhe R$ 50 por dia", "Só precisa ter conta em banco", "O dinheiro entra, você repassa e fica com a sua parte", "Vagas limitadas!"],
		"certa": 2,
		"erradas": {0: "Cinquenta por dia para não fazer nada? Leia o que é esse nada.", 1: "Querem quem tem conta. Para fazer o quê com ela?"},
		"nota": ["Panfleto do poste", "Emprestar a conta é entrar no golpe. O nome que aparece é o do dono da conta, não o de quem manda."],
	},
	"celular": {
		"titulo": "MENSAGENS DO JÉFERSON",
		"cor": Color(0.86, 0.94, 0.86),
		"linhas": ["RH NA: Bem-vindo ao time!", "RH NA: Caiu 320. Repassa para a firma em 5 minutos", "Jéferson: Quero sair. Isso está estranho", "RH NA: Sair? A gente tem o seu rosto e o seu endereço"],
		"certa": 3,
		"erradas": {1: "Cinco minutos. É assim que o dinheiro some. Mas por que ele não parou?", 2: "Ele desconfiou. E o que responderam?"},
		"nota": ["Mensagens do Jéferson", "O dinheiro ficava cinco minutos na conta dele e voltava para a NA. Quando ele quis sair, os dados que entregou viraram ameaça."],
	},
	"selfie": {
		"titulo": "FICHA DE CONTRATAÇÃO",
		"linhas": ["Vaga: relacionamento com aposentados", "Anexo: RG, frente e verso", "Anexo: comprovante de endereço", "Anexo: vídeo virando o rosto e piscando"],
		"certa": 3,
		"erradas": {1: "Documento se pede para contratar. Depois de contratar. O que mais tem aí?"},
		"nota": ["Ficha da vaga", "Pediram a ele o mesmo que um banco pede para abrir conta. Antes de mandar vídeo do rosto, pergunte para que serve e confirme se a empresa existe."],
	},
	"placas": {
		"titulo": "EMPRESAS DESTE EDIFÍCIO",
		"cor": Color(0.90, 0.88, 0.82),
		"linhas": ["Sala 12: NA Cobranças Digitais", "Sala 12: NA Recadastramento", "Sala 12: NA Saúde e Benefícios", "Sala 12: Instituto NA de Apoio ao Idoso"],
		"certa": 1,
		"erradas": {0: "Essa eu já conheço. Qual delas explica o vídeo do rosto?", 3: "Apoio ao idoso. Que gracinha. Mas quem foi até a casa dela?"},
		"nota": ["Placas da sala 12", "Quatro empresas na mesma porta. Foi a do \"recadastramento\" que filmou o rosto da Dona Lourdes. Ninguém precisa piscar para a câmera de um desconhecido."],
	},
	"lista": {
		"titulo": "PLANILHA IMPRESSA",
		"linhas": ["Maria de Lourdes, 78, viúva, mora sozinha", "Benefício: R$ 1.890,00 · Banco Aurora", "Origem dos dados: conveniado07", "Situação: FEITA. Tentar de novo em 30 dias"],
		"certa": 2,
		"erradas": {0: "Sabem até que ela mora sozinha. De onde tiraram isso?", 3: "Tentar de novo. Ah, não vão mesmo. Mas de onde veio esta lista?"},
		"nota": ["A lista", "Os dados dela saíram do acesso conveniado07. Dado vazado não se usa uma vez só: vira lista, e a lista volta."],
	},
	"recibo": {
		"titulo": "RECIBO DE GAVETA",
		"cor": Color(0.97, 0.92, 0.74),
		"linhas": ["Pago em dinheiro, em duas vezes", "Primeira: R$ 5.000, pela senha 07", "Segunda: R$ 10.000, para deixar a porta aberta", "Visto: N. A."],
		"certa": 1,
		"erradas": {3: "N. A. Duas letras. Guarde isso, velho. Mas o que ele comprou?", 2: "Que porta? A resposta está uma linha acima."},
		"nota": ["Recibo da gaveta", "Ninguém invadiu nada: compraram a senha de alguém do convênio. Um acesso só abriu a porta de milhares de pessoas."],
	},
	"mochila": {
		"titulo": "CADERNO DA MOCHILA",
		"linhas": ["Conta do Jéferson, conta da Bia, conta do Davi", "Cada parada: cinco minutos", "Fim da linha: N. A., em mãos, em dinheiro", "Próxima entrega: festa da Fundação, sábado"],
		"certa": 2,
		"erradas": {0: "O dinheiro pula de conta em conta. Onde ele para?", 3: "Uma festa. Bom saber. Mas quem recebe?"},
		"nota": ["Caderno do capanga", "NA não é Nova Aurora. São as iniciais de uma pessoa, e é na mão dela que todo o dinheiro termina."],
	},
}

const REAL := "ACONTECEU DE VERDADE\n• Em julho de 2025, criminosos desviaram centenas de milhões de reais por meio da C&M Software, empresa que liga instituições menores ao sistema do Pix. Segundo a polícia, um funcionário terceirizado recebeu R$ 15 mil: 5 mil pela própria senha e 10 mil para executar comandos. A defesa disse que ele foi manipulado.\n• O Pix tem um pedido de devolução para golpes, o MED. A vítima tem até 80 dias. Desde 2 de fevereiro de 2026, os bancos são obrigados a seguir o dinheiro também pelas contas seguintes.\n\nÉ INVENÇÃO DO JOGO\nTodas as pessoas, o Banco Aurora, a NA e a Fundação. A senha do convênio foi inspirada no caso real, mas não conta o que houve nele.\n\nFontes: Correio Braziliense (5/7/2025), InfoMoney (7/7/2025), TecMundo (2/2/2026) e Agência Brasil (1/9/2026)."

const QUADRO := {
	"centros": {
		"senha": ["A senha vendida", 92, 196, Color(1.0, 0.82, 0.4)],
		"lista": ["A lista", 128, 94, Color(1.0, 0.6, 0.35)],
		"lourdes": ["Dona Lourdes", 246, 72, Color(1.0, 0.68, 0.74)],
		"jeferson": ["Jéferson", 394, 72, Color(0.55, 0.85, 0.65)],
		"na": ["NA Cobranças", 512, 94, Color(0.95, 0.4, 0.4)],
		"chefe": ["N. A.", 548, 196, Color(0.78, 0.55, 1.0)],
	},
	"ligacoes": {
		"pix": ["Pix", "jeferson", "caiu na conta do", "Não foi para a empresa. Foi para a conta de um rapaz que ela nunca viu."],
		"contrato": ["Empréstimo", "lourdes", "assinado com o rosto de", "Às três da manhã, o rosto dela assinou sem ela."],
		"cartaz_med": ["Aviso do banco", "lourdes", "direito da", "Oitenta dias para pedir o Pix de volta. Ela tinha esse direito e ninguém contou."],
		"caderneta": ["Caderneta", "lourdes", "guardada por", "Não é prova. É o motivo."],
		"cida": ["Dona Cida", "jeferson", "conhece o", "Um entregador que sumiu de vergonha. Bandido não costuma ter vergonha."],
		"renda": ["Panfleto", "na", "isca da", "\"O dinheiro entra, você repassa.\" Alugam a conta dos outros para esconder a deles."],
		"celular": ["Mensagens", "na", "ameaçado pela", "Cinco minutos para repassar. E, se parasse, tinham o rosto e o endereço dele."],
		"selfie": ["Ficha", "jeferson", "entregue pelo", "Ele achou que era emprego. Entregou tudo o que um banco pede."],
		"placas": ["Placas", "na", "fachada da", "Quatro nomes, uma porta. O \"recadastramento\" é que filmou a Dona Lourdes."],
		"lista": ["Planilha", "lista", "é a própria", "Nome, idade, benefício, e quem mora sozinha. Veio do conveniado07."],
		"recibo": ["Recibo", "senha", "pagou pela", "Cinco mil pela senha, dez mil pela porta aberta. Ninguém precisou invadir."],
		"mochila": ["Caderno", "chefe", "termina em", "N. A. é uma pessoa. E tem festa no sábado."],
	},
	"volta": {
		"recibo": Vector2(-54, 28), "lista": Vector2(-44, -40), "contrato": Vector2(-46, -36), "caderneta": Vector2(0, -50), "cartaz_med": Vector2(46, -36),
		"pix": Vector2(-46, -36), "cida": Vector2(0, -50), "selfie": Vector2(44, -38), "celular": Vector2(4, -54), "renda": Vector2(52, -40), "placas": Vector2(68, 4), "mochila": Vector2(56, -8),
	},
	"caminho": [
		["senha", "lista", "virou", ["recibo", "lista"]],
		["lista", "lourdes", "apontou", ["lista", "contrato"]],
		["lourdes", "jeferson", "Pix de 320", ["pix"]],
		["jeferson", "na", "repassou", ["celular"]],
		["na", "chefe", "entrega a", ["mochila"]],
	],
	"rotulos": {0: Vector2(34, 4), 4: Vector2(-34, 4)},
	"conclusao": "Uma senha vendida virou lista. A lista achou a Dona Lourdes, o Pix passou pela conta do Jéferson, pela NA, e terminou nas mãos de N. A.",
}

const BANQUINHO := Vector3(5.7, 0.16, -101.0)     # onde a Dona Lourdes espera
const CIDA := Vector3(5.1, 0.16, -141.5)
const CAPIVARA := Vector3(-1.1, 0.24, -132.75)
const ARENA := Vector3(-0.6, 0, -111.0)            # onde a briga acontece
const MOCHILA := Vector3(-2.6, 0.2, -112.6)
const PENSANDO := Vector3(0, 0, -130.2)

var conhece_capivara := false
var falou_ajudantes := false
var _brigou := false
var _pombos: Array = []           # {no, asas, casa, vel, voa, t}
var _capivara: Node3D


func _init() -> void:
	numero = 2
	titulo = "FASE 2 · O DINHEIRO TEM PRESSA"
	convite = "Manhã seguinte. Parou de chover, e a neblina ficou.\n\nA Dona Lourdes marcou na frente do banco: tem uma coisa que ela não contou ontem. Siga o dinheiro pelo calçadão e descubra em que mão ele termina.\n\nDesta vez tem briga. Quando ele correr na sua direção, desvie para o lado da seta."
	papeis = PAPEIS
	total = TOTAL
	fim = FIM
	quadro = QUADRO
	salas = ["banco", "pensao", "escritorio"]
	portas = {"banco": "banco", "pensao": "pensao", "escritorio": "escritorio"}
	entradas = {"banco": Vector3(4.8, 0, 1.5), "pensao": Vector3(-3.0, 0, 1.5), "escritorio": Vector3(-4.0, 0, 1.5)}
	moto_em = [Vector3(3.4, 0.16, -84.9), Vector3(-0.5, 0, -1)]
	inicio = [Vector3(0.6, 0, -86.2), Vector3(-0.1, 0, -1)]
	meias = {"banco": 6.1, "pensao": 3.9, "escritorio": 4.9}
	meias_camera = {"banco": 3.1, "pensao": 1.1, "escritorio": 2.3}
	pisos = {"banco": "piso", "pensao": "madeira", "escritorio": "piso"}
	chove = false
	ceu = [Color(0.80, 0.83, 0.86), Color(0.80, 0.83, 0.86), 0.011]
	luz_geral = [Color.WHITE, 1.0]
	luz_da_rua = "praca"
	som_da_rua = -44.0
	pensar_em = {"pos": PENSANDO, "olha": Vector3(0, 0, 1), "fixa": [Vector3(0.0, 1.75, -126.8), Vector3(0.0, 1.45, -130.2)], "volta": Vector3(0, 0, -129.2), "virado": Vector3(0, 0, 1), "alma": Vector3(0.95, 0.16, -130.85), "alma_olha": Vector3(-0.35, 0, 1)}


func criar_rua() -> Quadra3D:
	return Calcadao3D.new()


func guardar() -> Dictionary:
	return super().merged({"capivara": conhece_capivara, "ajudantes": falou_ajudantes, "brigou": _brigou})


func recuperar(ler: Callable) -> void:
	super(ler)
	conhece_capivara = ler.call("capivara", false)
	falou_ajudantes = ler.call("ajudantes", false)
	_brigou = ler.call("brigou", false)


# ---------------------------------------------------------------- gente e bichos

func enfeitar() -> void:
	# quem fez amizade com o caramelo na Fase 1 já começa com ele
	var cf := ConfigFile.new()
	if cf.load(Historia.ARQ) == OK:
		caramelo = cf.get_value("fase1", "caramelo", false)
	for b in [["caramelo", Vector3(3.4, 0.16, -139.6), Vector3(0.6, 0, -1)], ["gato_laranja", Vector3(6.05, 0.62, -131.6), Vector3(-1, 0, 0.3)], ["malhado", Vector3(8.3, 0.16, -124.0), Vector3(0, 0, 1)]]:
		var no := Node3D.new()
		no.position = b[1]
		h.rua.add_child(no)
		h.rua.sombra(no, 0.5)
		var f := Bicho3D.criar(b[0])
		no.add_child(f)
		f.ambiente("praca")
		f.encarar(b[2])
		h._bichos[b[0]] = {"no": no, "fig": f, "v": 0.0, "casa": b[1], "medo": 0.0}
	h._guia = h.rua.caixa(h.rua, Vector3(0.012, 0.012, 1.0), Vector3.ZERO, h.rua.cor(Color(0.8, 0.2, 0.2), 0.6))
	for p in [["pedestre_a", -5.8, 108.0, 99.5, 111.0, 1.0], ["pedestre_b", -8.5, 131.0, 123.0, 140.0, -1.0], ["pedestre_c", 2.9, 124.0, 121.5, 129.5, 1.0], ["pedestre_d", 7.9, 134.0, 123.0, 146.0, 1.0]]:
		var no := Node3D.new()
		h.rua.add_child(no)
		h.rua.sombra(no, 0.9)
		var fig := h._boneco(no, p[0])
		fig.ambiente("praca")
		h._passeio.append({"no": no, "fig": fig, "x": p[1], "s": p[2], "de": p[3], "ate": p[4], "dir": p[5]})
	_capivara = load("res://assets/bichos/capivara.glb").instantiate()
	h.rua.add_child(_capivara)
	_capivara.position = CAPIVARA
	for m in _capivara.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Bicho3D.material_de("praca")
	_soltar_pombos()


func _soltar_pombos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var r := h.rua
	for i in 14:
		var peca := Node3D.new()
		var tom: Color = [Color(0.56, 0.60, 0.68), Color(0.48, 0.52, 0.60), Color(0.78, 0.76, 0.74)][i % 3]
		var corpo := r.bola(peca, 0.1, Vector3(0, 0.13, 0.01), r.cor(tom))
		corpo.scale = Vector3(0.72, 0.78, 1.25)
		r.bola(peca, 0.05, Vector3(0, 0.235, -0.1), r.cor(Color(0.30, 0.42, 0.42)))
		r.caixa(peca, Vector3(0.02, 0.016, 0.04), Vector3(0, 0.23, -0.155), r.cor(Color(0.25, 0.22, 0.2)))
		r.caixa(peca, Vector3(0.09, 0.012, 0.13), Vector3(0, 0.13, 0.17), r.cor(tom.darkened(0.35)))
		for x in [-0.03, 0.03]:
			r.caixa(peca, Vector3(0.012, 0.07, 0.012), Vector3(x, 0.035, 0), r.cor(Color(0.85, 0.42, 0.35)))
		var no := r.fundir(peca)
		peca.free()
		r.add_child(no)
		var asas := []
		for l in [-1.0, 1.0]:
			var a := Node3D.new()
			a.position = Vector3(l * 0.05, 0.16, 0)
			no.add_child(a)
			r.caixa(a, Vector3(0.24, 0.012, 0.14), Vector3(l * 0.12, 0, 0.02), r.cor(tom.lightened(0.12), 1.0))
			a.visible = false
			asas.append(a)
		var g := rng.randf() * TAU
		var casa := Vector3(2.2, 0.16, -138.0) + Vector3(sin(g), 0, cos(g)) * sqrt(rng.randf()) * 2.0
		no.position = casa
		no.rotation.y = rng.randf() * TAU
		_pombos.append({"no": no, "asas": asas, "casa": casa, "vel": Vector3.ZERO, "voa": 0.0, "t": rng.randf() * 9.0})


func mover(dt: float, _quem: String) -> void:
	h._mover_caramelo(dt)
	var dona: Dictionary = h._passeio[3]
	var m: Dictionary = h._bichos["malhado"]
	var quer: Vector3 = dona["no"].position + Vector3(0.45, 0, -dona["dir"] * 0.95)
	var anda: Vector3 = quer - m["no"].position
	anda.y = 0.0
	var vel := clampf(anda.length() * 4.0, 0.0, 3.0)
	if anda.length() > 0.03:
		m["no"].position += anda.normalized() * minf(anda.length(), vel * dt)
	m["fig"].mover(dt, vel if anda.length() > 0.05 else 0.0, anda if anda.length() > 0.15 else Vector3.ZERO, m["no"].position.distance_to(h.pos))
	var mao: Vector3 = dona["no"].position + Vector3(0.24, 0.86, -dona["dir"] * 0.12)
	var coleira: Vector3 = m["no"].position + Vector3(0, 0.42, 0) - m["fig"].global_basis.z * 0.2
	h._guia.look_at_from_position((mao + coleira) / 2.0, coleira, Vector3.UP)
	h._guia.scale = Vector3(1, 1, mao.distance_to(coleira))
	h._guia.visible = dona["no"].visible
	var g: Dictionary = h._bichos["gato_laranja"]
	g["fig"].mover(dt, 0.0, Vector3.ZERO, g["no"].position.distance_to(h.pos))
	h._ver_bichos()
	var t := h.tempo_real()
	_capivara.scale = Vector3(1, 1.0 + 0.012 * sin(t * 1.8), 1)
	_mover_pombos(dt)


## Os pombos ciscam perto da pipoca e levantam voo quando alguém chega correndo.
func _mover_pombos(dt: float) -> void:
	var susto := false
	for p in _pombos:
		var no: Node3D = p["no"]
		p["t"] += dt
		var longe := no.position.distance_to(h.pos)
		no.visible = longe < (26.0 if h._leve else 40.0)
		if p["voa"] <= 0.0:
			no.rotation.x = 0.55 * maxf(0.0, sin(p["t"] * 5.0)) * float(sin(p["t"] * 0.9) > 0.2)
			if longe < 2.3 and h._ritmo > 0.8:
				p["voa"] = 7.0 + fmod(p["t"], 2.0)
				var fora: Vector3 = (no.position - h.pos).normalized()
				p["vel"] = Vector3(fora.x * 2.6, 2.7 + fmod(p["t"], 0.9), fora.z * 2.6 - 0.8)
				no.rotation = Vector3(0.1, atan2(-p["vel"].x, -p["vel"].z), 0)
				susto = true
		else:
			p["voa"] -= dt
			if p["voa"] > 2.0:
				no.position += p["vel"] * dt
				p["vel"].y *= 1.0 - 0.35 * dt
			else:  # volta planando
				no.position = no.position.lerp(p["casa"], 1.0 - exp(-3.2 * dt))
				if p["voa"] <= 0.0:
					no.position = p["casa"]
		for i in 2:
			p["asas"][i].visible = p["voa"] > 0.0
			p["asas"][i].rotation.z = (1.0 if i else -1.0) * sin(p["t"] * 32.0) * 0.9
	if susto:
		Jogo.som("asas", -5.0)


# ---------------------------------------------------------------- andamento

func objetivo() -> String:
	match etapa:
		CHEGAR:
			return "Fale com a Dona Lourdes, na frente do banco"
		PIX:
			return "Veja o comprovante no banquinho"
		BANCO:
			return "Fale com o gerente" if h.lugar == "banco" else "Entre no Banco Aurora"
		CONTRATO:
			return "Leia o contrato na mesa do gerente"
		RASTRO:
			return "Pergunte pelo Jéferson no largo da fonte"
		PENSAO:
			return "Fale com o Jéferson" if h.lugar == "pensao" else "Vá à Pensão da Aurora"
		CELULAR:
			return "Veja o que o Jéferson guardou (%d de 2)" % _tem(CELULAR)
		SALA:
			return "Procure provas na sala 12 (%d de 2)" % _tem(SALA) if h.lugar == "escritorio" else "Vá ao Edifício Aurora, sala 12"
		BRIGA:
			return "Pegue o que o capanga deixou cair" if _brigou else "Saia do prédio"
		PENSAR:
			return "Sente no banco da fonte e junte as provas"
		CONTAR:
			return "Conte tudo à Dona Lourdes"
	return "Fase concluída"


func _tem(e: int) -> int:
	return ESSENCIAIS[e].filter(func(p): return pistas.has(p)).size()


func alvo(lugar: String) -> Vector3:
	var destino := "rua"
	var ponto := Vector3.INF
	match etapa:
		CHEGAR, PIX, CONTAR:
			ponto = BANQUINHO
		BANCO, CONTRATO:
			destino = "banco"
		RASTRO:
			ponto = CIDA
		PENSAO, CELULAR:
			destino = "pensao"
		SALA:
			destino = "escritorio"
		BRIGA:
			ponto = MOCHILA if _brigou else Vector3.INF
		PENSAR:
			ponto = PENSANDO
		FIM:
			return Vector3.INF
	if lugar == "rua":
		return ponto if destino == "rua" else h.rua.portas[destino]
	if lugar != destino:
		return {"banco": Vector3(5.2, 0, 0.4), "pensao": Vector3(-3.3, 0, 0.4), "escritorio": Vector3(-4.3, 0, 0.4)}[lugar]
	if etapa in [BANCO, CONTRATO]:
		return Vector3(2.7, 0, 1.9)
	return Vector3(2.0, 0, 1.2) if etapa == PENSAO else Vector3.INF  # procurar é a graça


func pontos(lugar: String) -> Array:
	var l: Array = []
	match lugar:
		"rua":
			l = [
				{"id": "p_banco", "pos": h.rua.portas["banco"], "texto": "Entrar no banco", "acao": _porta.bind("banco", BANCO, "Antes de falar com banco, quero ouvir a Dona Lourdes."), "alto": 1.7},
				{"id": "p_pensao", "pos": h.rua.portas["pensao"], "texto": "Entrar na pensão", "acao": _porta.bind("pensao", PENSAO, "Pensão da Aurora. Não conheço ninguém aí. Ainda."), "alto": 1.7},
				{"id": "p_escritorio", "pos": h.rua.portas["escritorio"], "texto": "Entrar no edifício", "acao": _porta.bind("escritorio", SALA, "Edifício comercial. Sem saber a sala, eu vou só cansar o joelho."), "alto": 1.7},
				{"id": "rodgers", "boneco": "rodgers", "vira": Vector3(-0.75, 0, -1), "pos": Vector3(-1.95, 0, -89.05), "texto": "Pedir uma dica ao Rodgers" if conhece_rodgers else "Falar com o Rodgers", "acao": _rodgers, "ao_lado": Vector3(-0.35, 0, -87.75), "alto": 1.95, "raio": 2.5},
				{"id": "ajudante_a", "boneco": "ajudante_a", "pose": ["agachar", 0.85], "vira": Vector3(-1, 0, 0.1), "pos": Vector3(-1.45, 0, -90.75), "texto": "Falar com o ajudante", "acao": _ajudantes, "ao_lado": Vector3(0.3, 0, -90.9), "alto": 1.2, "raio": 1.9},
				{"id": "ajudante_b", "boneco": "ajudante_b", "vira": Vector3(0.7, 0, -1), "pos": Vector3(-4.25, 0, -89.1), "texto": "Falar com a ajudante", "acao": _ajudantes, "ao_lado": Vector3(-4.3, 0, -87.7), "alto": 1.5, "raio": 1.5},
				_olhar(Vector3(-3.0, 0.9, -88.9), "Olhar o motor", ["De gente eu entendo. De motor, eu só sei balançar a cabeça e dizer: \"é a rebimboca\".", "Hoje o carro também guarda dado: por onde andou, quem ligou, o que tocou. Vendeu o carro? Apague antes."]),
				{"id": "vigia", "boneco": "vigia", "vira": Vector3(-1, 0, 0.1), "pos": Vector3(6.75, 0.16, h.rua.portas["banco"].z + 2.6), "texto": "Falar com o vigia", "acao": _vigia, "ao_lado": Vector3(5.5, 0, h.rua.portas["banco"].z + 2.9), "alto": 1.95, "raio": 1.7},
				{"id": "cida", "boneco": "cida", "vira": Vector3(-1, 0, 0.35), "pos": CIDA, "texto": "Falar com a Dona Cida", "acao": _cida, "ao_lado": Vector3(3.85, 0, -141.0), "alto": 1.85, "raio": 2.0},
				{"id": "capivara", "pos": Vector3(-1.5, 0, -131.9), "texto": "Cumprimentar a capivara", "acao": _ver_capivara, "alto": 1.1, "raio": 1.7, "peso": 0.3},
				_papel("renda", Vector3(-4.78, 1.35, -117.4), "Ler o panfleto"),
				_papel("placas", Vector3(7.1, 1.45, h.rua.portas["escritorio"].z + 1.9), "Ler as placas"),
				_olhar(Vector3(-6.8, 1.3, -127.0), "Olhar o cartaz grande", ["\"Fundação Norberto Albuquerque. Cuidando de quem cuidou de nós.\"", "Sorriso caro. Nunca confiei em quem sorri com todos os dentes."]),
				_olhar(Vector3(8.7, 1.0, -129.0), "Olhar o bondinho", ["Bondinho da Leitura. Pegue um livro, deixe um livro.", "E olha só: ninguém pede CPF para emprestar um romance. Coletar só o necessário. Até um bonde entende."]),
				_olhar(Vector3(-4.6, 0.9, -114.6), "Olhar as flores", ["Ela gostava de cravo. Eu sempre trazia rosa. Anos depois me contaram."]),
				_olhar(Vector3(-13.6, 1.0, -147.6), "Olhar a igreja", ["O relógio da torre está oito minutos adiantado. Nesta cidade, até a fé tem pressa."]),
				_olhar(Vector3(0.0, 1.0, -154.6), "Olhar a estufa", ["Uma casa inteira de vidro. Todo mundo vê tudo, e ninguém finge que não.", "Devia ser assim com quem guarda os nossos dados."]),
				{"id": "gato_laranja", "bicho": "gato_laranja", "pos": Vector3(6.05, 0.4, -131.6), "texto": "Olhar o gato", "acao": func(): await _falar([["Detetive", "O dono da mesa três do Bar Noir. Mudou de endereço e não avisou ninguém. Direito dele."]]), "alto": 0.5, "raio": 1.5, "peso": 0.4},
			]
			if etapa < BANCO or etapa > CONTRATO:
				l.append({"id": "lourdes", "boneco": "lourdes", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": BANQUINHO, "texto": "Falar com a Dona Lourdes", "acao": _lourdes, "ao_lado": Vector3(4.45, 0, -100.3), "alto": 1.5, "raio": 2.0})
			if etapa >= PIX:
				l.append(_papel("pix", Vector3(5.66, 0.66, -101.95), "Ver o comprovante"))
			if etapa in [PENSAR, CONTAR]:
				l.append({"id": "pensar", "pos": PENSANDO, "texto": "Sentar e pensar no caso", "acao": _pensar, "alto": 1.1, "raio": 1.5})
			if etapa >= PENSAR:
				l.append({"id": "jeferson", "boneco": "jeferson", "vira": Vector3(-0.8, 0, 0.6), "pos": Vector3(5.5, 0.16, -103.1), "texto": "Falar com o Jéferson", "acao": _jeferson, "ao_lado": Vector3(4.4, 0, -103.9), "alto": 1.9, "raio": 1.5})
			if not caramelo:
				l.append({"id": "caramelo", "bicho": "caramelo", "pos": Vector3(3.4, 0.4, -139.6), "texto": "Fazer carinho", "acao": _fazer_carinho, "alto": 0.5, "raio": 1.6, "peso": 0.2})
			if _brigou and not pistas.has("mochila"):
				l.append(_papel("mochila", MOCHILA, "Abrir a mochila"))
		"banco":
			l = [
				{"id": "sai", "pos": Vector3(5.2, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.0},
				{"id": "gerente", "boneco": "gerente", "pos": Vector3(2.65, 0, 0.85), "texto": "Falar com o gerente", "acao": _gerente, "ao_lado": Vector3(2.5, 0, 2.95), "alto": 1.95, "raio": 2.5},
				_papel("cartaz_med", Vector3(-0.55, 1.14, 1.3), "Ler o aviso do balcão"),
				{"id": "caderneta", "img": "caderneta", "pos": Vector3(5.85, 0.5, 3.35), "texto": "Ver a caderneta", "acao": _caderneta, "item": true},
				_olhar(Vector3(-5.5, 1.0, 2.0), "Usar o caixa eletrônico", ["Cubro o teclado com a mão. O sujeito de trás está perto demais.", "Não é falta de educação. É senha."]),
				_olhar(Vector3(-4.9, 1.2, 0.5), "Olhar o cofre", ["Meio metro de aço para guardar papel. E a senha do sistema, aposto, num bilhete."]),
			]
			if etapa in [BANCO, CONTRATO]:
				l.append({"id": "lourdes", "boneco": "lourdes", "sentado": true, "vira": Vector3(-1, 0, 0.2), "pos": Vector3(5.85, 0, 2.55), "texto": "Falar com a Dona Lourdes", "acao": _lourdes, "ao_lado": Vector3(4.6, 0, 3.0), "alto": 1.5, "raio": 1.6})
			if etapa >= CONTRATO:
				l.append(_papel("contrato", Vector3(2.5, 0.8, 1.95), "Ler o contrato"))
		"pensao":
			l = [
				{"id": "sai", "pos": Vector3(-3.3, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.0},
				_olhar(Vector3(-2.15, 0.6, 1.0), "Olhar a bolsa de entrega", ["Ainda morna. Ele trabalha de verdade. Isso conta."]),
				_olhar(Vector3(-0.1, 1.5, 1.9), "Olhar pela janela", ["Daqui dá para ver a porta do Edifício Aurora. Ele passou dias olhando para lá."]).merged({"peso": 0.3}),
			]
			if etapa < PENSAR:
				l.append({"id": "jeferson", "boneco": "jeferson", "sentado": true, "pos": Vector3(2.0, 0.05, 1.1), "texto": "Falar com o Jéferson", "acao": _jeferson, "ao_lado": Vector3(1.0, 0, 2.45), "alto": 1.5, "raio": 2.2, "peso": -0.5})
			if etapa >= CELULAR:
				l += [_papel("celular", Vector3(-0.3, 0.78, 0.72), "Ver o celular"), _papel("selfie", Vector3(0.62, 0.5, 1.02), "Ver a ficha")]
		"escritorio":
			l = [
				{"id": "sai", "pos": Vector3(-4.3, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.0},
				_papel("lista", Vector3(-0.75, 0.78, 0.95), "Ver a planilha"),
				_papel("recibo", Vector3(3.3, 1.06, 1.02), "Ver a gaveta aberta"),
				{"id": "telefone", "pos": Vector3(1.55, 0.9, 0.95), "texto": "Atender o telefone", "acao": _telefone, "alto": 0.5},
				_olhar(Vector3(4.5, 0.6, 1.5), "Olhar a trituradora", ["Quebrada, entupida de papel. Vinte mil nomes salvos por um clipe.", "Triturar é o certo quando o dado não serve mais. Aqui era só para esconder."]),
				_olhar(Vector3(0.35, 1.8, 1.9), "Ler o quadro", ["\"Quem chora liga de novo.\" Tem gente que escreve a própria sentença na parede."]),
			]
	return l


func _porta(qual: String, desde: int, antes: String) -> void:
	if etapa < desde:
		await _falar([["Detetive", antes]])
		return
	h.entrar(qual)


func _examinar(id: String) -> void:
	await super(id)
	if id == "pix" and etapa == PIX:
		_avancar(BANCO)
		await _falar([
			["Detetive", "Jéferson. Quem é você, rapaz?"],
			["Detetive", "Vamos entrar, Dona Lourdes. O Pix tem um pedido de devolução, mas quem pede é a senhora."],
			["Dona Lourdes", "Então me dá o braço, menino."],
		])
	elif id == "contrato" and etapa == CONTRATO:
		_avancar(RASTRO)
		h.roda = {"Dona Lourdes": h._gente.get("lourdes"), "Otávio": h._gente.get("gerente")}
		await _falar([
			["Detetive", "Dona Lourdes, alguém filmou o seu rosto?"],
			["Dona Lourdes", "Veio um moço lá em casa, de crachá. \"Recadastramento dos aposentados.\" Pediu para eu olhar para o telefone e piscar."],
			["Otávio", "É a prova de vida. Com esse vídeo, abrem conta e assinam contrato no nome dela."],
			["Detetive", "Ele não roubou uma senha. Roubou a cara da senhora."],
			["Detetive", "Agora eu quero achar esse Jéferson. Gente de praça sabe o nome de todo mundo."],
		])
		h.roda = {}
	elif etapa == CELULAR and _tem(CELULAR) == 2:
		_avancar(SALA)
		await _falar([
			["Jéferson", "O escritório é aqui em frente. Edifício Aurora, sala 12. Nunca vi ninguém importante lá."],
			["Detetive", "Você vai ter que contar isso na delegacia. Eu vou junto."],
			["Jéferson", "Eu vou preso?"],
			["Detetive", "Isso é com a Justiça. Mas quem conta antes, ajuda. E você também foi enganado."],
		])
	elif etapa == SALA and _tem(SALA) == 2:
		_avancar(BRIGA)
		await _falar([
			["Detetive", "Então ninguém invadiu nada. Alguém do convênio vendeu a chave."],
			["Narrador", "No corredor, passos. Alguém assobia, muito desafinado."],
			["Detetive", "Hora de ir embora."],
		])
	elif id == "mochila" and etapa == BRIGA:
		_avancar(PENSAR)
		await h.sumir_vilao()
		await _falar([
			["Narrador", "A viatura levou o Conta Corrente, três vasos de margarida e meia calça mostarda."],
			["Detetive", "N. A. Não é o nome da cidade. É gente."],
			["Detetive", "Preciso sentar. O banco da fonte serve."],
		])


# ---------------------------------------------------------------- cenas

func abertura() -> void:
	await _falar([
		["Narrador", "Nova Aurora, dez da manhã. A chuva foi embora. A neblina, não."],
		["Detetive", "Duas horas de sono e três cafés. Já resolvi caso com menos."],
		["Detetive", "A Dona Lourdes marcou na frente do banco. Disse que tem uma coisa para me contar. Essa voz eu conheço: é voz de quem quebrou o vaso."],
	])
	h.hud.objetivo(objetivo())


func entrou(lugar: String) -> void:
	if lugar == "rua" and etapa == BRIGA and not _brigou:
		await _briga()
	elif lugar == "escritorio" and etapa == SALA and _tem(SALA) == 0:
		await _falar([["Detetive", "Quatro empresas na placa. Três mesas, ninguém sentado e um telefone tocando."]])


func _briga() -> void:
	var onde := ARENA + Vector3(0.2, 0, -5.0)
	h.por_vilao("corrente", onde, Vector3(0, 0, 1))
	h._colocar("rua", ARENA, Vector3(0, 0, -1))
	h._foco = h._vilao["fig"]
	await _falar([
		["Conta Corrente", "Ô, vovô! Essa papelada aí é da firma."],
		["Detetive", "E o senhor, quem seria?"],
		["Conta Corrente", "Conta Corrente. Porque eu corro atrás do que é da firma."],
		["Detetive", "Com esse nome, devia vir com tarifa."],
		["Conta Corrente", "Devolve por bem. Ou devolve por taco."],
		["Detetive", "Quarenta anos de profissão e ninguém me ameaçou de camisa tão feia."],
	])
	h._foco = null
	var tomou: int = await h.duelo(ARENA)
	Jogo.som("latido", -2.0)
	h._vilao["no"].position = Vector3(-4.0, 0.16, -112.4)
	h._vilao["fig"].encarar(Vector3(0.9, 0, 0.5))
	h._vilao["fig"].posar("agachar", 0.9)
	h._bichos["caramelo"]["no"].position = Vector3(-3.35, 0.16, -111.9)
	h._bichos["caramelo"]["fig"].encarar(Vector3(-0.8, 0, -0.5))
	h._colocar_perto(Vector3(-1.5, 0, -113.3), Vector3(-1, 0, 0.3))
	h.plano(Vector3(-1.9, 1.35, -109.0), Vector3(-3.3, 0.75, -112.5))
	_brigou = true
	h.hud.objetivo(objetivo())
	await _falar([
		["Narrador", "Na terceira investida, o caramelo agarrou a barra da calça mostarda. O resto foi com a banca de flores."],
		["Conta Corrente", "Tira esse bicho daqui! Eu só carrego a mochila! Quem manda é o N. A.!"],
		["Detetive", "Não encostei um dedo em você, rapaz. Foi a pressa." if tomou == 0 else "Você bate bem. Mas cachorro não lê ameaça."],
		["Seu Jair", "Deixa comigo, detetive. Segurança do banco. A viatura já está vindo."],
	])
	h.plano()
	caramelo = true
	h._ao_chegar()
	h._salvar()


func _rodgers() -> void:
	h.roda = {"Rodgers": h._gente.get("rodgers"), "Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b")}
	var ele: Boneco3D = h._gente.get("rodgers")
	if ele:
		ele.encarar(h.pos - ele.position)
	if not conhece_rodgers:
		conhece_rodgers = true
		h.apresenta = true
		await _falar([["Detetive", "O criador do nosso mundo, de cabeça dentro do capô."]])
		h.apresenta = false
		await _falar([
			["Rodgers", "Bom dia, detetive! Eu criei a rua, criei a neblina, e esqueci de criar água no radiador."],
			["Ajudante nº 2", "Eu falei para olhar antes de sair, pai."],
			["Ajudante nº 1", "Posso apertar este parafuso?"],
			["Rodgers", "Esse não! ...Esse também não."],
			["Detetive", "Belos ajudantes. Como se chamam?"],
			["Rodgers", "Isso eu não conto nem para você. Dado de criança tem proteção especial na LGPD."],
			["Detetive", "Artigo 14. Agora eu sei quem ensinou o criador."],
			["Rodgers", "Enquanto o motor esfria, eu dou dica. Precisando, é só chamar."],
		])
		for p in h.pontos:
			if p["id"] == "rodgers":
				p["texto"] = "Pedir uma dica ao Rodgers"
	var falas := [["Rodgers", dica()]]
	var extra := dica_extra()
	if extra != "":
		falas.append(["Rodgers", extra])
	await _falar(falas)
	h.roda = {}


func dica() -> String:
	match etapa:
		CHEGAR:
			return "A Dona Lourdes está sentada na frente do banco, à direita. Vá com calma: quem cai em golpe sente vergonha de contar."
		PIX:
			return "O comprovante ficou no banquinho, do lado dela. Veja quem recebeu, não só quanto."
		BANCO:
			return "Entre no banco e fale com o gerente. O pedido de devolução do Pix é ela quem faz: a conta é dela."
		CONTRATO:
			return "O contrato está na mesa do gerente. Repare no jeito que assinaram, e a que horas."
		RASTRO:
			return "Siga até o largo da fonte e fale com a Dona Cida, da pipoca. Ela conhece a cidade inteira."
		PENSAO:
			return "A Pensão da Aurora fica do lado esquerdo do calçadão. Chegue perguntando, não acusando."
		CELULAR:
			return "O Jéferson deixou você olhar. Veja o celular na mesinha e a ficha em cima da cadeira."
		SALA:
			return "Edifício Aurora, do lado direito, sala 12. Veja a planilha na mesa e a gaveta do arquivo."
		BRIGA:
			return "Ele deixou a mochila perto das flores. Olhe o caderno." if _brigou else "Saia do prédio. E, se vier alguém correndo, desvie para o lado da seta!"
		PENSAR:
			return "Sente no banco da fonte e ligue as provas. Dinheiro também é grafo: cada conta é um nó, cada Pix é uma linha com direção."
		CONTAR:
			return "Volte à Dona Lourdes e explique o caminho. Quem entende o golpe não cai de novo."
	return "Fase resolvida! E olha: o motor pegou. Milagre ou água no radiador, nunca saberemos."


func dica_extra() -> String:
	for d in [["renda", "E de bônus: tem um panfleto amarelo num poste do calçadão.", CHEGAR], ["placas", "E de bônus: leia as placas na porta do Edifício Aurora.", CHEGAR], ["cartaz_med", "E de bônus: no balcão do banco tem um aviso que pouca gente lê.", BANCO], ["caderneta", "E de bônus: a Dona Lourdes deixou uma caderneta na cadeira do banco.", BANCO]]:
		if not pistas.has(d[0]) and etapa >= d[2]:
			return d[1]
	return ""


func _ajudantes() -> void:
	h.roda = {"Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b"), "Rodgers": h._gente.get("rodgers")}
	if falou_ajudantes:
		await _falar([["Ajudante nº 2", "O senhor já achou o bandido? A gente ainda não achou a vareta do óleo."]])
	else:
		falou_ajudantes = true
		await _falar([
			["Ajudante nº 1", "O senhor é detetive de verdade? Cadê a lupa?"],
			["Detetive", "Aposentou antes de mim. Hoje a pista mora no telefone."],
			["Ajudante nº 2", "Nosso pai diz para não mandar foto nem vídeo para quem a gente não conhece."],
			["Ajudante nº 1", "Nem se prometer skin de graça!"],
			["Detetive", "Seu pai está certo. Tem muita gente grande precisando ouvir vocês dois."],
		])
	h.roda = {}


func _vigia() -> void:
	await _falar([["Seu Jair", "Bom dia. Chave, moeda e guarda-chuva na bandeja. Mágoa pode entrar."]] if etapa < BRIGA else [["Seu Jair", "Aquele da camisa florida pediu advogado e um vaso novo. Nessa ordem."]])


func _ver_capivara() -> void:
	if conhece_capivara:
		await _falar([["Detetive", "Ela continua aí. Sem conta, sem senha e sem pressa."]])
		return
	conhece_capivara = true
	h.plano(CAPIVARA + Vector3(0.9, 1.05, 2.2), CAPIVARA + Vector3(0.1, 0.62, 0))
	await _falar([
		["Detetive", "Uma capivara. Na fonte. Com uma laranja na cabeça."],
		["Narrador", "Ela olhou para você como quem já leu os termos de uso inteiros."],
		["Detetive", "Ninguém nesta praça acha estranho. Então eu também não."],
	])
	h.plano()


func _cida() -> void:
	if etapa < RASTRO:
		await _falar([["Dona Cida", "Pipoca doce ou salgada, meu bem? Cuidado com os pombos, eles cobram pedágio."]])
		return
	if etapa > RASTRO:
		await _falar([["Dona Cida", "Trata bem o menino, viu? Ele me devia duas pipocas e veio pagar."]])
		return
	await _falar([
		["Detetive", "A senhora conhece um Jéferson?"],
		["Dona Cida", "Conheço dois. Um é ruim de bola, o outro é ruim de conta. Por que quer saber?"],
		["Detetive", "Boa pergunta. Acho que ele se meteu numa encrenca. Quero conversar, não quero prender."],
		["Dona Cida", "Então é o das entregas. Mora na Pensão da Aurora, ali no calçadão. Anda sumido, com vergonha de olhar para a gente."],
		["Dona Cida", "Estou contando porque o senhor disse para quê. Se fosse só curiosidade, eu vendia pipoca."],
		["Detetive", "A senhora entende de finalidade, Dona Cida."],
	])
	h.achou("cida", "Conversa com a Dona Cida", "O Jéferson é entregador e mora na Pensão da Aurora. Ela só contou depois de saber para que era. Com dado pessoal, a pergunta é essa mesma: para quê?")
	_avancar(PENSAO)


func _caderneta() -> void:
	await _falar([
		["Detetive", "Uma caderneta de poupança. De papel. Está no meu nome."],
		["Narrador", "Primeiro depósito: dois cruzeiros. Eu tinha oito anos."],
		["Narrador", "Tem um depósito por mês, durante dez anos. Nenhuma retirada."],
		["Detetive", "Ela lavava roupa para fora. Dois cruzeiros eram uma semana."],
	])
	h.achou("caderneta", "A caderneta", "A Dona Lourdes guardou dinheiro para mim a vida inteira e nunca contou. Levaram o dela em onze minutos. Isso não vai ficar assim.")


func _lourdes() -> void:
	match etapa:
		CHEGAR:
			await _falar([
				["Dona Lourdes", "Bom dia, menino. Você comeu?"],
				["Detetive", "Comi. Três cafés."],
				["Dona Lourdes", "Café não é comida. Senta. ...Eu não te contei tudo ontem."],
				["Dona Lourdes", "Depois do boleto, o moço ligou de novo. Disse que faltava uma taxa de urgência. Por Pix."],
				["Dona Lourdes", "E eu fiz. Fiquei com vergonha de te falar."],
				["Detetive", "Vergonha é para quem engana. Obrigado por me contar."],
				["Dona Lourdes", "O papel está aqui no banquinho. Pode olhar."],
			])
			_avancar(PIX)
		BANCO:
			await _falar([["Dona Lourdes", "O gerente é aquele de colete. Vá falando, que eu confirmo daqui."]])
		CONTAR:
			await _final()
		_:
			await _falar([["Dona Lourdes", "Trouxe bolo na bolsa. Quando você parar quieto, eu corto."]])


func _gerente() -> void:
	h.roda = {"Otávio": h._gente.get("gerente"), "Dona Lourdes": h._gente.get("lourdes")}
	match etapa:
		BANCO:
			await _falar([
				["Otávio", "Bom dia. Otávio, gerente. O senhor é o titular da conta?"],
				["Detetive", "Eu, não. É ela."],
				["Dona Lourdes", "Sou eu, moço. Pode falar tudo na frente dele. Ele é meu menino."],
				["Otávio", "Com a senhora autorizando, perfeito. O Pix eu contesto agora: a senhora tem até 80 dias, mas quanto antes, melhor."],
				["Otávio", "O pedido segue o dinheiro também pelas contas seguintes. Só que ele corre, e só volta o que ainda estiver lá."],
				["Detetive", "E o boleto?"],
				["Otávio", "Boleto não entra nessa regra. Abro uma contestação, e a senhora junta o boletim de ocorrência."],
				["Detetive", "E quem é esse Jéferson?"],
				["Otávio", "Isso eu não posso dizer. O sigilo protege todo mundo, até quem não merece. Quem pode pedir é a Justiça."],
				["Detetive", "Ontem foi a moça da agência, hoje o senhor. Estou começando a gostar desta cidade."],
				["Otávio", "Mas o contrato do empréstimo está no nome dela. Esse a senhora pode ler inteiro. Está aqui na mesa."],
			])
			_avancar(CONTRATO)
		CONTRATO:
			await _falar([["Otávio", "O contrato está na mesa. Leia com calma: eu também achei o horário esquisito."]])
		_:
			await _falar([["Otávio", "O pedido de devolução já foi. Qualquer novidade, eu ligo. Quer dizer: a senhora é que liga, no número do cartão."]])
	h.roda = {}


func _jeferson() -> void:
	match etapa:
		PENSAO:
			await _falar([
				["Jéferson", "Quem é? Se for da NA, eu já falei que não quero mais!"],
				["Detetive", "Não sou da NA. Sou o filho de criação de uma senhora que te mandou um Pix."],
				["Jéferson", "Eu nem sei quem ela é. O dinheiro cai e eu passo adiante. Era esse o trabalho."],
				["Detetive", "Trabalho."],
				["Jéferson", "Eu vi uma vaga num cartaz. Pediram documento, endereço, um vídeo do meu rosto. Achei que era emprego."],
				["Detetive", "Filho, não te contrataram. Alugaram a sua conta."],
				["Jéferson", "Quando eu entendi, quis sair. Aí vieram as mensagens. Pode olhar o celular. Eu deixo."],
				["Detetive", "Obrigado por deixar. Faz diferença."],
			])
			_avancar(CELULAR)
		CELULAR:
			await _falar([["Jéferson", "O celular está na mesinha. A ficha que eu preenchi está ali na cadeira."]])
		SALA, BRIGA:
			await _falar([["Jéferson", "Cuidado lá. Tem um de camisa florida que não sai de perto."]])
		_:
			await _falar([["Jéferson", "Eu trouxe tudo: as mensagens, a ficha, o extrato. Vou contar do começo."]])


func _telefone() -> void:
	Jogo.som("telefone", -4.0)
	await _falar([
		["Voz no telefone", "Alô, central? Já são dez e meia. Quantos velhos vocês fecharam hoje?"],
		["Detetive", "Um. E ele acabou de atender."],
		["Voz no telefone", "...tu, tu, tu, tu."],
	])


func _pensar() -> void:
	var completo: bool = await h.pensar()
	if completo and etapa == PENSAR:
		Jogo.liberar()
		await h.aparicao(true)
		await _falar([
			["Zaíra", "Banco de praça? Você sempre disse que a minha tenda era desconfortável."],
			["Detetive", "Era. Eu ia mesmo assim."],
			["Zaíra", "Duas letras, velho. Você já leu esse nome hoje. Em letras bem grandes."],
			["Detetive", "Zaíra... onde?"],
			["Zaíra", "Se eu contar, perde a graça. E o emprego."],
		])
		await h.aparicao(false)
		Jogo.bloquear()
	await h.acordar()
	if completo and etapa == PENSAR:
		_avancar(CONTAR)
		await _falar([["Detetive", "O caminho está inteiro. Só falta o dono das duas letras. Antes, a Dona Lourdes."]])


func _final() -> void:
	h.roda = {"Dona Lourdes": h._gente.get("lourdes"), "Jéferson": h._gente.get("jeferson")}
	await _falar([["Dona Lourdes", "É esse o moço do Pix? Tão novinho..."]])
	await _pergunta("Dona Lourdes", "Então foi ele que me roubou?",
		["Foi. O nome dele está no comprovante.", "Ele emprestou a conta, mas também foi enganado. Quem manda é outro.", "Não. Ele não teve nada com isso."], 1,
		["O nome no comprovante é só a primeira parada do dinheiro.", "", "Ele repassou o dinheiro e vai ter que contar isso. Enganado, sim. Sem responsabilidade, não."])
	await _pergunta("Dona Lourdes", "E como assinaram por mim, se eu estava dormindo?",
		["Imitaram a sua letra.", "Adivinharam a sua senha.", "Com o vídeo que o moço do \"recadastramento\" fez do seu rosto."], 2,
		["Não teve caneta. Foi às 3h12, pelo telefone.", "O contrato não fala em senha. Fala em rosto.", ""])
	await _pergunta("Dona Lourdes", "E quem contou para eles que eu existo?",
		["A lista telefônica.", "Alguém do convênio vendeu a senha, e a senha abriu o seu cadastro.", "Um gênio invadiu o computador."], 1,
		["Lista telefônica não diz quanto a senhora ganha.", "", "Não precisou de gênio. Precisou de quinze mil reais."])
	await _falar([
		["Detetive", "O Pix está contestado, o empréstimo também. E o Jéferson vem com a gente à delegacia, contar tudo."],
		["Jéferson", "Dona... me desculpa. Eu devia ter perguntado de quem era o dinheiro."],
		["Dona Lourdes", "...Você comeu hoje, menino?"],
		["Narrador", "Ela abriu a bolsa e cortou o bolo em três pedaços. O maior não foi o meu."],
		["Detetive", "Enquanto eles comiam, olhei para o largo. Aquele cartaz. Aquele sorriso."],
		["Detetive", "Norberto Albuquerque. N. A."],
		["Detetive", "Sábado tem festa na Fundação. Mas antes tem outro endereço no caderno: Rua do Comércio Velho, 88."],
		["Detetive", "É de lá que eles ligam. E, olha só: estão contratando."],
	])
	h.roda = {}
	_avancar(FIM)
	h._salvar()
	h.jogando = false
	Jogo.som("vitoria")
	h.janela("O QUE É REAL NESTA HISTÓRIA", REAL, [["Continuar", encerrar]], 11)


func encerrar() -> void:
	h.fechar_janela()
	Jogo.som("blip")
	h.janela("FIM DA FASE 2", "Pistas encontradas: %d de %d\n%s\n\nNa Fase 3, \"Temos vagas\", o detetive consegue emprego na central dos golpistas." % [pistas.size(), TOTAL, "Você achou tudo. Até a capivara ficou impressionada." if pistas.size() == TOTAL else "Ainda ficou coisa para achar no calçadão, no banco ou na sala 12."], [
		["Pedir emprego: Fase 3", func(): h.trocar_fase(3)],
		["Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn")],
		["Jogar de novo", func(): h.trocar_fase(2)], ["Rever a Fase 1", func(): h.trocar_fase(1)]])
