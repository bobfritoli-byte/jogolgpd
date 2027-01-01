class_name Fase3
extends Fase
## Fase 3 do Modo História: "Temos vagas". O detetive arruma emprego numa central
## de telemarketing de fachada, conversa com a equipe, atrapalha os robôs e faz a
## denúncia. Pessoas, empresa e prédio são inventados; o que aconteceu de verdade
## está em REAL, com as fontes.

enum {VAGA, SITE, PREDIO, ENTREVISTA, TESTE, EQUIPE, SABOTAR, DESCONFIA, PROVAS, CAFE, VOLTAR, PENSAR, LIGAR, EMAIL, RADIO, FIM}

const TOTAL := 12
const TIME := ["neide", "wellington", "priscila", "gilberto"]
const SABOTAGENS := ["cabo", "musica", "programa"]
const ESSENCIAIS := ["roteiro", "armario", "voz", "extrato", "gravacao"]
const CAMILA := "Camila 01"

const PAPEIS := {
	"vaga": {
		"titulo": "TEMOS VAGAS",
		"cor": Color(1.0, 0.93, 0.62),
		"linhas": ["Programador com experiência em sistema antigo", "Empresa líder, mais de 60 funcionários", "Pagamento por dia, em dinheiro, sem registro", "Rua do Comércio Velho, 88, 3º andar"],
		"certa": 2,
		"erradas": {0: "Sistema antigo. Prazer, sou eu. Mas não é isso que incomoda.", 1: "Sessenta pessoas é muita gente para uma folha colada com fita. Guarde, mas tem coisa pior."},
		"nota": ["Vaga no poste", "Líder de mercado que paga em dinheiro e não registra ninguém. Empresa que esconde o funcionário costuma esconder mais coisa."],
	},
	"site": {
		"titulo": "WWW.NACONECTA · QUEM SOMOS",
		"cor": Color(0.88, 0.94, 1.0),
		"linhas": ["Há 20 anos cuidando de quem cuidou de você", "Mais de 60 funcionários apaixonados", "Empresa aberta em: mês passado", "Fale conosco: no momento, só ligamos para você"],
		"certa": 2,
		"erradas": {0: "Vinte anos. Bonito. Será que o rodapé concorda?", 1: "Sessenta apaixonados. Vou contar quando chegar lá.", 3: "Não dá para ligar de volta. Mau sinal. Mas tem uma conta que não fecha."},
		"nota": ["Site da empresa", "Vinte anos de história numa empresa aberta no mês passado. Site bonito não prova nada: consulte a data de abertura do CNPJ antes de confiar."],
	},
	"codigo": {
		"titulo": "TESTE PRÁTICO · ROBO.CBL",
		"cor": Color(0.80, 0.93, 0.82),
		"linhas": ["SE HORA MAIOR QUE 8 E MENOR QUE 20", "   LIGAR PARA O PRÓXIMO DA LISTA", "SE RESPOSTA = \"NÃO\"", "   LIGAR DE NOVO, ATÉ 41 VEZES"],
		"certa": 3,
		"erradas": {0: "O horário está certo. Até o bandido respeita a novela.", 2: "Ele testa se a pessoa disse não. E faz o quê com isso?"},
		"nota": ["O teste do Botelho", "Não era defeito. O robô foi escrito para insistir com quem diz não. Programa não tem maldade. Quem escreve a regra, tem."],
	},
	"roteiro": {
		"titulo": "ROTEIRO Nº 7 · NÃO LER, SÓ OBEDECER",
		"linhas": ["\"Bom dia! A ligação está boa? A senhora me ouve?\"", "Conversar sobre o tempo, os netos, a saúde", "Guardar o primeiro SIM, para qualquer pergunta", "Se ficar brava, passar para uma atendente humana"],
		"certa": 2,
		"erradas": {0: "Pergunta boba. Por que alguém pagaria por uma pergunta boba?", 1: "Papo furado para ela se sentir em casa. Mas o que eles querem dela?", 3: "É aí que entra a Neide. Ela acalma sem saber o quê."},
		"nota": ["Roteiro dos robôs", "\"A senhora me ouve?\" não é gentileza. É uma armadilha para gravar um \"sim\" e colar depois em outra pergunta."],
	},
	"armario": {
		"titulo": "ETIQUETA DO ARMÁRIO",
		"cor": Color(0.90, 0.92, 0.94),
		"linhas": ["CAMILA 01 até CAMILA 60", "Ligações por dia: 12.400", "Lista usada: conveniado07, 14 mil nomes", "Em caso de fiscalização: apagar a luz"],
		"certa": 2,
		"erradas": {0: "Os sessenta funcionários. Achei. Não comem, não faltam e não existem.", 1: "Doze mil por dia. E para quem?", 3: "Plano de emergência de primeira. Mas de onde saem os nomes?"},
		"nota": ["Os sessenta funcionários", "São sessenta robôs num armário. E todos bebem da mesma lista, a do conveniado07, a senha que foi vendida."],
	},
	"voz": {
		"titulo": "CONTRATO DE VOZ",
		"linhas": ["Serviço: gravar um livro infantil, duas horas", "Pagamento: R$ 200, uma única vez", "A voz poderá ser usada para tudo, para sempre", "Assinado: Priscila M."],
		"certa": 2,
		"erradas": {0: "Um livro infantil. Ela gravou com carinho. E a letra miúda?", 1: "Pagaram pouco. Por pouco ou por muito, o problema é outro."},
		"nota": ["A voz da Priscila", "Ela autorizou um livro infantil e virou a voz dos robôs. Para a LGPD, autorização genérica, \"para tudo\", não vale. Tem que dizer para quê."],
	},
	"extrato": {
		"titulo": "EXTRATO DO SEU GILBERTO",
		"cor": Color(0.92, 0.95, 0.90),
		"linhas": ["Aposentadoria: R$ 1.740,00", "Empréstimo da geladeira: R$ 96,00", "CONTRIB. NA VIDA TRANQUILA: R$ 47,90", "Saldo do mês: não sobrou"],
		"certa": 2,
		"erradas": {1: "A geladeira ele comprou. Essa ele reconhece.", 3: "Nunca sobra. Por isso ele veio trabalhar. Mas olhe acima."},
		"nota": ["Extrato do Seu Gilberto", "Ele trabalha na central para repor o dinheiro que a central tira dele. Confira o extrato do benefício todo mês, também os valores pequenos."],
	},
	"gravacao": {
		"titulo": "ARQUIVO 0047.WAV · DUAS PARTES",
		"cor": Color(0.86, 0.90, 0.96),
		"linhas": ["00:03 · Camila: \"Dona Lourdes, a senhora me ouve?\"", "00:05 · Lourdes: \"Sim, minha filha.\"", "00:09 · Camila: \"Aceita o plano Vida Tranquila?\"", "00:10 · Lourdes: \"Sim, minha filha.\" (corte)"],
		"certa": 3,
		"erradas": {1: "Ela disse sim. Para a pergunta certa. Continue ouvindo.", 2: "Aqui está a venda. E a resposta dela?"},
		"nota": ["O \"sim\" colado", "É o mesmo \"sim\", com a mesma respiração, colado em outra pergunta. O INSS não aceita gravação de voz como autorização de desconto."],
	},
}

const REAL := "ACONTECEU DE VERDADE\n• Em abril de 2025, a Operação Sem Desconto (Polícia Federal e CGU) passou a investigar associações por descontos não autorizados em aposentadorias.\n• Um ex-funcionário contou que gravavam o idoso dizendo \"sim\" e colavam a resposta em outra conversa. A defesa de um empresário citado nega. Uma ex-atendente de outra central disse que ela e os colegas não sabiam da fraude.\n• Em setembro de 2026, a polícia fechou em São Gonçalo (RJ) uma central que ligava para aposentados. Três pessoas foram presas.\n• Desconto no benefício não pode ser autorizado por telefone nem por gravação de voz.\n\nÉ INVENÇÃO DO JOGO\nTodas as pessoas, a NA Conecta, o prédio, os robôs e a Fundação.\nFontes: CGU (abr/2025), FolhaMax (12/5/2025), Metrópoles (24/5/2025 e 17/9/2026) e A Gazeta (24/8/2026)."

const QUADRO := {
	"centros": {
		"lista": ["A lista", 92, 196, Color(1.0, 0.6, 0.35)],
		"robos": ["Os robôs", 128, 94, Color(0.45, 0.95, 1.0)],
		"vitimas": ["As vítimas", 246, 72, Color(1.0, 0.68, 0.74)],
		"equipe": ["A equipe", 394, 72, Color(0.55, 0.85, 0.65)],
		"botelho": ["Botelho", 512, 94, Color(1.0, 0.82, 0.4)],
		"na": ["N. A.", 548, 196, Color(0.78, 0.55, 1.0)],
	},
	"ligacoes": {
		"vaga": ["Vaga", "equipe", "atraiu a", "Um papel no poste. Foi assim que todos eles chegaram."],
		"site": ["Site", "botelho", "mentira do", "Vinte anos, sessenta pessoas, líder. Tudo escrito por um homem só, de madrugada."],
		"curriculo": ["Currículo", "botelho", "abriu a porta do", "O currículo era verdade. Por isso funcionou."],
		"codigo": ["Programa", "robos", "regra dos", "Se a pessoa diz não, ligar de novo. Alguém digitou isso."],
		"roteiro": ["Roteiro", "vitimas", "armadilha para", "Conversa mole até sair um \"sim\"."],
		"armario": ["Etiqueta", "lista", "bebe da", "Conveniado07. A mesma senha vendida, agora com quatorze mil nomes."],
		"voz": ["Contrato", "robos", "deu voz aos", "A Priscila gravou um livro. Os robôs leram outra história."],
		"extrato": ["Extrato", "vitimas", "descontado de", "A central tira do Seu Gilberto e paga a ele com o troco."],
		"mural": ["Mural", "equipe", "inventa a", "Sessenta fotos, três rostos. Um deles é o da Priscila."],
		"gravacao": ["Gravação", "vitimas", "colada na boca das", "O \"sim\" da Dona Lourdes, cortado e colado."],
		"visitas": ["Visitas", "na", "leva envelope a", "Toda sexta, às cinco, um motorista da Fundação."],
		"vozes": ["Discos", "botelho", "tesouro do", "Três discos cheios de vozes. E um comprador sem nome."],
	},
	"volta": {
		"armario": Vector2(-54, 28), "codigo": Vector2(-50, -32), "voz": Vector2(6, -54), "roteiro": Vector2(-46, -36), "gravacao": Vector2(0, -50), "extrato": Vector2(46, -36),
		"vaga": Vector2(-36, -42), "mural": Vector2(36, -42), "site": Vector2(-22, -52), "curriculo": Vector2(38, -46), "vozes": Vector2(70, 0), "visitas": Vector2(56, -8),
	},
	"caminho": [
		["lista", "robos", "alimentou", ["armario"]],
		["robos", "vitimas", "enganaram", ["roteiro", "gravacao"]],
		["vitimas", "equipe", "acalmadas pela", ["extrato"]],
		["equipe", "botelho", "obedecia ao", ["mural"]],
		["botelho", "na", "pagava a", ["visitas"]],
	],
	"rotulos": {0: Vector2(34, 4), 4: Vector2(-34, 4)},
	"conclusao": "A lista vendida alimentou os robôs. Os robôs roubaram um \"sim\" de cada vítima. A equipe acalmava quem reclamava, sem saber. E toda sexta o dinheiro saía para N. A.",
}

const TERMINAL := {
	"titulo": "TERMINAL 5 · CONTROLE DOS ROBÔS",
	"meta": "Objetivo: os 60 robôs param de ligar para as vítimas e passam a ligar só para o dono. Sem apagar nenhuma prova.",
	"certas": [
		["FECHAR A LISTA DE APOSENTADOS", "Pronto. Os robôs já não têm para quem ligar."],
		["USAR UM NÚMERO SÓ: O DO BOTELHO", "O único telefone desta sala que merece a ligação."],
		["LIGAR COM OS 60 ROBÔS DE UMA VEZ", "Sessenta Camilas para uma orelha."],
		["INSISTIR ATÉ ELE DIZER \"SIM\"", "A regra é dele. Eu só troquei a vítima."],
		["GUARDAR O REGISTRO DE TUDO", "Registro guardado. Agora é só executar."],
	],
	"iscas": [
		["APAGAR TODOS OS ARQUIVOS", "Tentador. Mas prova apagada não prende ninguém."],
		["COPIAR A LISTA PARA CASA", "Aí o vazador sou eu."],
		["LIGAR PARA A LISTA TODA AVISANDO", "Boa intenção com dado roubado. Quem avisa as vítimas é a polícia."],
	],
}

const CARTA := {
	"para": "Delegada Helena · Crimes Digitais",
	"assunto": "Denúncia: central de golpes, Rua do Comércio Velho, 88",
	"texto": "Helena, segue o que eu vi, ouvi e recebi de quem trabalha lá. Cinco funcionários aceitam depor. Eles chegam às oito. O dono, às nove.",
	"enviado": "Enviado. E pensar que a minha primeira denúncia foi com papel carbono.",
	"anexos": [
		["Gravação com o \"sim\" colado", true, "Falta a gravação. É ela que mostra que o \"sim\" da Dona Lourdes foi colado."],
		["Lista com os 14 mil nomes, aberta", false, "A lista aberta, não. São 14 mil vítimas: se este e-mail vazar, eu viro o golpista."],
		["Roteiro nº 7 e a regra do robô", true, "Falta o roteiro. Ele mostra que a armadilha é de propósito."],
		["Fotos da filha da Neide", false, "As fotos da menina não provam golpe nenhum. Criança fica fora disso."],
		["Contrato de voz (a Priscila entregou)", true, "Falta o contrato da Priscila. Ela deu a cópia para isso."],
		["Extrato (o Seu Gilberto entregou)", true, "Falta o extrato do Seu Gilberto. Ele é vítima e testemunha."],
		["Aviso: a lista vai em mãos, com senha", true, "Falta avisar que a lista existe e como ela vai chegar: em mãos e com senha."],
		["Página do livro de visitas", true, "Falta o livro de visitas. É ele que aponta para cima do Botelho."],
	],
}

const BOTELHO := Vector3(7.5, 0.04, 0.9)
const SOFA := Vector3(6.75, 0.5, -113.0)
const RODGERS := Vector3(-3.3, 0, -94.7)

var papos: Array = []             # com quem da equipe já conversou
var feitas: Array = []            # sabotagens
var viu_suelen := false
var viu_louro := false
var falou_ajudantes := false
var amigo := false                # ganhou a confiança do Botelho
var medidor := {}                 # {nome, valor, cor}: a barra da conversa
var _mostra := 0.0
var _cochicho_agora := false
var _radio_no_ar := false


func _init() -> void:
	numero = 3
	titulo = "FASE 3 · TEMOS VAGAS"
	convite = "No caderno do capanga havia um endereço. É de lá que os golpistas ligam. E eles estão contratando.\n\nEntre como programador, ganhe a confiança da equipe e descubra como tudo funciona. Quando aparecer um balãozinho, é o que o detetive pensa e não fala.\n\nAqui a arma é a conversa: repare na pessoa antes de escolher a pergunta."
	papeis = PAPEIS
	total = TOTAL
	fim = FIM
	quadro = QUADRO
	salas = ["saguao", "central", "gabinete"]
	portas = {"saguao": "predio", "central": "predio", "gabinete": "gabinete"}
	entradas = {"saguao": Vector3(-4.6, 0, 1.5), "saguao<central": Vector3(2.9, 0, 1.9), "central": Vector3(-8.5, 0, 1.6), "gabinete": Vector3(-3.9, 0, 1.6)}
	moto_em = [Vector3(3.3, 0.0, -84.9), Vector3(0.1, 0, -1)]
	inicio = [Vector3(0.8, 0, -85.4), Vector3(0.05, 0, -1)]
	meias = {"saguao": 5.4, "central": 9.0, "gabinete": 4.7}
	meias_camera = {"saguao": 2.5, "central": 6.3, "gabinete": 1.9}
	pisos = {"saguao": "piso", "central": "piso", "gabinete": "madeira"}
	chove = false
	ceu = [Color(0.93, 0.74, 0.62), Color(0.98, 0.76, 0.58), 0.0045]
	luz_geral = [Color(1.0, 0.95, 0.9), 1.0]
	luz_da_rua = "rua_velha"
	som_da_rua = -44.0
	pensar_em = {"pos": Vector3(-1.5, 0, 1.56), "olha": Vector3(0, 0, 1), "fixa": [Vector3(0.5, 1.45, 4.5), Vector3(-1.1, 1.05, 1.5)], "volta": Vector3(-1.4, 0, 2.7), "virado": Vector3(0, 0, 1), "alma": Vector3(0.55, 0, 0.95), "alma_olha": Vector3(-0.5, 0, 1)}


func criar_rua() -> Quadra3D:
	return Centro3D.new()


func guardar() -> Dictionary:
	return super().merged({"papos": papos, "feitas": feitas, "suelen": viu_suelen, "louro": viu_louro, "ajudantes": falou_ajudantes, "amigo": amigo})


func recuperar(ler: Callable) -> void:
	super(ler)
	papos = ler.call("papos", [])
	feitas = ler.call("feitas", [])
	viu_suelen = ler.call("suelen", false)
	viu_louro = ler.call("louro", false)
	falou_ajudantes = ler.call("ajudantes", false)
	amigo = ler.call("amigo", false)


func trilha_de(lugar: String) -> String:
	# depois da segunda sabotagem, a central inteira ouve o mantra da Zaíra
	return "zaira" if lugar == "central" and "musica" in feitas and etapa < CAFE else "ultima_ficha"


# ---------------------------------------------------------------- gente e bichos

func enfeitar() -> void:
	var cf := ConfigFile.new()
	if cf.load(Historia.ARQ) == OK:
		caramelo = cf.get_value("fase1", "caramelo", false) or cf.get_value("fase2", "caramelo", false)
	for b in [["caramelo", Vector3(1.6, 0, -90.0), Vector3(0.3, 0, 1)], ["gato_laranja", Vector3(6.7, 0.66, -112.5), Vector3(-1, 0, 0.2)], ["gato_preto", Vector3(5.6, 0.16, -103.2), Vector3(-0.6, 0, 1)]]:
		var no := Node3D.new()
		no.position = b[1]
		h.rua.add_child(no)
		h.rua.sombra(no, 0.5)
		var f := Bicho3D.criar(b[0])
		no.add_child(f)
		f.ambiente(luz_da_rua)
		f.encarar(b[2])
		h._bichos[b[0]] = {"no": no, "fig": f, "v": 0.0, "casa": b[1], "medo": 0.0}
	for p in [["pedestre_b", -6.0, 118.0, 114.0, 124.0, 1.0], ["pedestre_d", 6.0, 121.0, 117.5, 126.0, -1.0], ["pedestre_c", 1.8, 112.0, 106.0, 124.0, 1.0]]:
		var no := Node3D.new()
		h.rua.add_child(no)
		h.rua.sombra(no, 0.9)
		var fig := h._boneco(no, p[0])
		fig.ambiente(luz_da_rua)
		h._passeio.append({"no": no, "fig": fig, "x": p[1], "s": p[2], "de": p[3], "ate": p[4], "dir": p[5]})


func mover(dt: float, _quem: String) -> void:
	h._mover_caramelo(dt)
	for p in h._passeio:  # no meio da rua não há calçada
		p["no"].position.y = h.rua.altura(p["no"].position)
	for g in ["gato_laranja", "gato_preto"]:
		var b: Dictionary = h._bichos[g]
		b["fig"].mover(dt, 0.0, Vector3.ZERO, b["no"].position.distance_to(h.pos))
	h._ver_bichos()


func mover_dentro(dt: float, casa: Quadra3D) -> void:
	_mostra = lerpf(_mostra, float(medidor.get("valor", 0.0)), 1.0 - exp(-5.0 * dt))
	var c := casa as Centro3D
	c.animar(h.lugar, h.tempo_real(), not "cabo" in feitas or "programa" in feitas)
	if h.lugar == "gabinete":
		c.dia_la_fora.visible = etapa >= RADIO
		c.noite_la_fora.visible = etapa < RADIO
		c.luz_do_radinho.visible = _radio_no_ar


## A barra da conversa: o quanto a pessoa confia (ou desconfia) do detetive.
func desenhar(ci: CanvasItem) -> void:
	if medidor.is_empty():
		return
	var c: Color = medidor["cor"]
	h._texto(ci, Vector2(220, 22), medidor["nome"], 11, c, 200, HORIZONTAL_ALIGNMENT_CENTER)
	ci.draw_rect(Rect2(219, 27, 202, 11), Color(0.03, 0.04, 0.08, 0.9))
	ci.draw_rect(Rect2(220, 28, 200.0 * clampf(_mostra, 0.0, 100.0) / 100.0, 9), c)


# ---------------------------------------------------------------- andamento

func objetivo() -> String:
	match etapa:
		VAGA:
			return "Leia a vaga colada no poste"
		SITE:
			return "Pesquise a empresa na lan house do Beto"
		PREDIO:
			return "Suba ao 3º andar" if h.lugar == "saguao" else "Entre no Edifício Imperial"
		ENTREVISTA:
			return "Faça a entrevista com o dono" if h.lugar == "central" else "Suba ao 3º andar"
		TESTE:
			return "Faça o teste no terminal antigo"
		EQUIPE:
			return "Converse com a equipe (%d de 4)" % papos.size()
		SABOTAR:
			return "Atrapalhe os robôs (%d de 3)" % feitas.size()
		DESCONFIA:
			return "O Botelho quer falar com você"
		PROVAS:
			return "Junte o que a equipe mostrou (%d de %d)" % [_tem(), ESSENCIAIS.size()]
		CAFE:
			return "Tome um café com a equipe, na frente do prédio"
		VOLTAR:
			return "Volte ao seu escritório"
		PENSAR:
			return "Sente na poltrona e junte as provas" if h.lugar == "gabinete" else "Volte ao seu escritório"
		LIGAR:
			return "Ligue para a delegada"
		EMAIL:
			return "Mande as provas por e-mail"
		RADIO:
			return "Sente na poltrona e ligue o rádio"
	return "Fase concluída"


func _tem() -> int:
	return ESSENCIAIS.filter(func(p): return pistas.has(p)).size()


func alvo(lugar: String) -> Vector3:
	var destino := "rua"
	var ponto := Vector3.INF
	match etapa:
		VAGA:
			ponto = Vector3(5.1, 0, -99.0)
		SITE:
			ponto = (h.rua as Centro3D).lan
		PREDIO, ENTREVISTA, TESTE, EQUIPE, SABOTAR, DESCONFIA, PROVAS:
			destino = "central"
		CAFE:
			ponto = Centro3D.MESA_DO_CAFE
		VOLTAR, PENSAR, LIGAR, EMAIL, RADIO:
			destino = "gabinete"
		FIM:
			return Vector3.INF
	if lugar == "rua":
		return ponto if destino == "rua" else h.rua.portas["predio" if destino == "central" else destino]
	if lugar == "saguao":
		return Vector3(2.9, 0, 0.9) if destino == "central" else Vector3(-4.9, 0, 0.4)
	if lugar != destino:
		return {"central": Vector3(-8.9, 0, 0.4), "gabinete": Vector3(-4.1, 0, 0.4)}[lugar]
	match etapa:
		ENTREVISTA, DESCONFIA:
			return Vector3(7.3, 0, 2.2)
		TESTE:
			return Vector3(5.4, 0, 1.1)
		PENSAR, RADIO:
			return Vector3(-1.5, 0, 1.6)
		LIGAR:
			return Vector3(2.15, 0, 1.1)
		EMAIL:
			return Vector3(2.95, 0, 1.1)
	return Vector3.INF


func _sentado(id: String, quem: String, x: float, para: float, nome: String, acao: Callable) -> Dictionary:
	var anima := ["mesa", "mesa", "sentado_fala"] if quem != "wellington" else ["mesa", "celular", "papo"]
	return {"id": id, "boneco": quem, "sentado": true, "rotina": anima, "fone": true, "vira": Vector3(para, 0, 0.3), "pos": Vector3(x, 0.02, 1.75), "texto": "Conversar com " + nome, "acao": acao, "ao_lado": Vector3(x - para * 0.25, 0, 3.05), "alto": 1.55, "raio": 1.6}


func pontos(lugar: String) -> Array:
	var l: Array = []
	match lugar:
		"rua":
			var r := h.rua as Centro3D
			l = [
				{"id": "p_predio", "pos": r.portas["predio"], "texto": "Entrar no prédio", "acao": _porta_do_predio, "alto": 1.9},
				{"id": "p_gabinete", "pos": r.portas["gabinete"], "texto": "Subir ao escritório", "acao": _porta_do_gabinete, "alto": 1.9},
				_papel("vaga", Vector3(4.86, 1.45, -99.0), "Ler o papel do poste"),
				{"id": "beto", "boneco": "beto", "vira": Vector3(1, 0, 0.25), "pos": Vector3(r.lan.x + 0.15, 0.16, r.lan.z + 1.35), "texto": "Falar com o Beto", "acao": _beto, "ao_lado": Vector3(r.lan.x + 1.75, 0, r.lan.z + 1.5), "alto": 1.9, "raio": 1.9},
				{"id": "rodgers", "boneco": "rodgers", "vira": Vector3(-0.8, 0, -0.9), "pos": RODGERS, "texto": "Pedir uma dica ao Rodgers" if conhece_rodgers else "Falar com o Rodgers", "acao": _rodgers, "ao_lado": RODGERS + Vector3(1.55, 0, 0.5), "alto": 1.95, "raio": 2.3},
				{"id": "ajudante_a", "boneco": "ajudante_a", "vira": Vector3(-0.5, 0, -1), "pos": RODGERS + Vector3(-0.9, 0, 0.75), "texto": "Falar com o ajudante", "acao": _ajudantes, "ao_lado": RODGERS + Vector3(-0.35, 0, 2.0), "alto": 1.5, "raio": 1.6},
				{"id": "ajudante_b", "boneco": "ajudante_b", "vira": Vector3(-1, 0, -0.5), "pos": RODGERS + Vector3(0.35, 0, -1.35), "texto": "Falar com a ajudante", "acao": _ajudantes, "ao_lado": RODGERS + Vector3(1.7, 0, -1.5), "alto": 1.5, "raio": 1.6},
				_olhar(Vector3(-4.3, 1.0, -95.9), "Olhar a pipa no fio", ["Uma pipa presa no fio. Linda, colorida e fora de alcance. Como a minha juventude.", "Em fio ninguém mexe, nem com cabo de vassoura. Chama a companhia de luz."]),
				{"id": "cida", "boneco": "cida", "vira": Vector3(1, 0, 0.1), "pos": Vector3(-6.75, 0.16, -111.5), "texto": "Falar com a Dona Cida", "acao": _cida, "ao_lado": Vector3(-4.75, 0, -110.9), "alto": 1.85, "raio": 2.4},
				_olhar(Vector3(3.5, 1.2, -103.6), "Olhar a caçamba", ["Meia privada, um teclado e uma placa: \"Funcionário do mês\". Sem foto."]),
				_olhar(SOFA, "Olhar o sofá", ["Sofá na calçada, com gato. O gato está de contrato assinado. Eu, ainda não."]),
				_olhar(Vector3(6.6, 1.2, -109.8), "Olhar a fachada", ["Edifício Imperial. Mármore, lustre, baile no terraço. Hoje só sobrou a letra E. E está caindo.", "A faixa é nova em folha. Quem gasta com faixa e não conserta a porta não pretende ficar."]),
			]
			if etapa >= SITE:
				l.append(_papel("site", r.lan + Vector3(0.12, 0.2, 0), "Pesquisar a empresa"))
			if etapa == CAFE:
				l += _equipe_na_rua()
			if not caramelo:
				l.append({"id": "caramelo", "bicho": "caramelo", "pos": Vector3(1.6, 0.3, -90.0), "texto": "Fazer carinho", "acao": _fazer_carinho, "alto": 0.5, "raio": 1.6, "peso": 0.2})
		"saguao":
			l = [
				{"id": "sai", "pos": Vector3(-4.9, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.2},
				{"id": "sobe", "pos": Vector3(2.9, 0, 0.9), "texto": "Subir ao 3º andar", "acao": _subir, "alto": 1.9, "raio": 1.5, "peso": -0.3},
				{"id": "anselmo", "boneco": "anselmo", "sentado": true, "rotina": ["celular", "papo"], "pos": Vector3(1.0, 0.03, 0.95), "texto": "Falar com o porteiro", "acao": _anselmo, "ao_lado": Vector3(0.5, 0, 2.5), "alto": 1.55, "raio": 1.7, "peso": -0.3},
				{"id": "louro", "pos": Vector3(1.75, 1.3, 0.8), "texto": "Falar com o papagaio", "acao": _louro, "alto": 0.55, "raio": 1.5, "peso": -0.35},
				_olhar(Vector3(-0.75, 1.3, 0.4), "Olhar o elevador", ["\"Sobe, mas não desce.\" Já namorei um elevador assim."]).merged({"peso": -0.3}),
				_olhar(Vector3(-2.9, 1.5, 0.4), "Olhar as caixas de correio", ["Cartas para quatorze empresas no 3º andar. Todas devolvidas, menos as de cobrança.", "E cartas de gente de verdade, com nome e CPF, largadas no chão. Isso também é vazamento."]),
				_olhar(Vector3(-1.9, 0.3, 3.0), "Olhar o balde", ["Goteira no térreo, sem chuva, num prédio de cinco andares. Prefiro não perguntar."]),
			]
		"central":
			l = _na_central()
		"gabinete":
			l = [
				{"id": "sai", "pos": Vector3(-4.1, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.2},
				_olhar(Vector3(4.45, 1.0, 0.4), "Olhar o arquivo", ["Quarenta anos de casos. O que não serve mais eu picoto. Guardar dado à toa é pedir para perder."]),
				_olhar(Vector3(0.35, 1.6, 0.3), "Olhar pela janela", ["Daqui dá para ver a janela do Botelho acesa. Ele trabalha muito. Pena que é nisso."] if etapa < RADIO else ["Sol, pardal e uma viatura virando a esquina. Há manhãs bem escritas."]),
				_olhar(Vector3(-3.1, 1.5, 0.35), "Olhar o chapéu", ["Comprei para parecer detetive. Parece que eu vou pescar."]),
			]
			if etapa == PENSAR:
				l.append({"id": "pensar", "pos": Vector3(-1.5, 0, 1.6), "texto": "Sentar e pensar no caso", "acao": _pensar, "alto": 1.5, "raio": 1.7})
			if etapa >= LIGAR:
				l.append({"id": "telefone", "pos": Vector3(2.15, 0.9, 1.1), "texto": "Usar o telefone", "acao": _telefone, "alto": 0.5})
			if etapa >= EMAIL:
				l.append({"id": "email", "pos": Vector3(2.95, 1.0, 1.1), "texto": "Abrir o e-mail", "acao": _email, "alto": 0.7})
			if etapa == RADIO:
				l.append({"id": "radio", "pos": Vector3(-0.9, 0.6, 1.5), "texto": "Sentar e ligar o rádio", "acao": _radio, "alto": 0.9, "raio": 1.9})
	return l


func _na_central() -> Array:
	var l: Array = [
		{"id": "desce", "pos": Vector3(-8.9, 0, 0.3), "texto": "Descer", "acao": _descer, "alto": 2.1},
		{"id": "suelen", "boneco": "suelen", "sentado": true, "rotina": ["mesa", "sentado"], "pos": Vector3(-6.7, 0.02, 0.98), "texto": "Falar com a Suélen", "acao": _suelen, "ao_lado": Vector3(-6.9, 0, 2.95), "alto": 1.55, "raio": 2.1, "peso": -0.9},
		{"id": "mural", "pos": Vector3(-4.5, 1.8, 0.4), "texto": "Ver o mural da equipe", "acao": _mural, "item": true, "alto": 0.6},
		_olhar(Vector3(1.75, 0.3, 3.35), "Olhar as caixas de pizza", ["Cinco caixas, nenhuma fatia. A refeição era promessa de contratação."]),
		_olhar(Vector3(8.5, 1.1, 2.0), "Olhar a mesa do chefe", ["Uma caneca de \"melhor filho do mundo\", já lascada. Um robozinho de lata, consertado com fita.", "Todo mundo foi menino um dia. Anote isso, velho. Pode ser útil."]).merged({"peso": 0.3}),
		_olhar(Vector3(4.55, 0.9, 1.4), "Olhar as caixas", ["Parede de papelão. A diretoria fica do outro lado. Um espirro e vira sala aberta."]),
	]
	var b := {"id": "botelho", "boneco": "botelho", "sentado": true, "rotina": ["mesa", "mesa", "papo"], "pos": BOTELHO, "texto": "Falar com o Botelho", "acao": _botelho, "ao_lado": Vector3(7.2, 0, 2.7), "alto": 1.6, "raio": 2.3, "peso": -0.6}
	if _cochicho_agora:
		b.merge({"sentado": false, "rotina": [], "pos": Vector3(-5.65, 0, 2.25), "vira": Vector3(-0.9, 0, -0.9)}, true)
	l.append(b)
	if etapa < CAFE:
		l += [
			_sentado("neide", "neide", -3.96, 1.0, "a Neide", _neide),
			_sentado("wellington", "wellington", -2.24, -1.0, "o Wellington", _wellington),
			_sentado("priscila", "priscila", -0.36, 1.0, "a Priscila", _priscila),
			_sentado("gilberto", "gilberto", 1.36, -1.0, "o Seu Gilberto", _gilberto),
		]
	if etapa >= TESTE:
		l.append(_papel("codigo", Vector3(5.5, 1.0, 0.85), "Ver o teste"))
	if "neide" in papos:
		l.append(_papel("roteiro", Vector3(-3.35, 0.8, 2.12), "Ler o roteiro da Neide").merged({"peso": -0.4}))
	if "wellington" in papos:
		l.append(_papel("armario", Vector3(3.05, 1.2, 0.72), "Ver o armário dos robôs"))
	if "priscila" in papos:
		l.append(_papel("voz", Vector3(0.22, 0.8, 2.12), "Ler o contrato da Priscila").merged({"peso": -0.4}))
	if "gilberto" in papos:
		l.append(_papel("extrato", Vector3(0.85, 0.8, 2.12), "Ver o extrato do Seu Gilberto").merged({"peso": -0.4}))
	if etapa == SABOTAR:
		for s in [["cabo", Vector3(2.0, 0.1, 0.7), "Tropeçar no cabo azul"], ["musica", Vector3(-1.3, 1.5, 0.45), "Mexer na música de espera"], ["programa", Vector3(5.5, 1.0, 0.85), "Reprogramar os robôs"]]:
			if not s[0] in feitas:
				l.append({"id": s[0], "pos": s[1], "texto": s[2], "acao": _sabotar.bind(s[0]), "item": true, "peso": -0.3, "alto": 0.6})
	if "programa" in feitas:
		l.append(_papel("gravacao", Vector3(5.85, 0.8, 0.8), "Ouvir o arquivo 0047").merged({"peso": -0.3}))
	return l


func _equipe_na_rua() -> Array:
	var m := Centro3D.MESA_DO_CAFE
	var l: Array = []
	for p in [["neide", Vector3(-1.0, 0, 0), Vector3(1, 0, 0.4), true], ["gilberto", Vector3(1.0, 0, 0), Vector3(-1, 0, 0.4), true], ["priscila", Vector3(0, 0, -1.0), Vector3(0, 0, 1), true], ["wellington", Vector3(-1.5, 0, -1.25), Vector3(0.7, 0, 1), false], ["suelen", Vector3(1.5, 0, -1.3), Vector3(-0.7, 0, 1), false]]:
		l.append({"id": p[0], "boneco": p[0], "sentado": p[3], "rotina": ["papo", "bebendo", "sentado_fala"] if p[3] else [], "vira": p[2], "pos": m + p[1], "texto": "Sentar com a equipe", "acao": _cafezinho, "ao_lado": m + Vector3(0.0, 0, 1.5), "alto": 1.5, "raio": 2.0})
	return l


# ---------------------------------------------------------------- portas

func _porta_do_predio() -> void:
	if etapa < PREDIO:
		await _falar([["Detetive", "Entrar sem saber quem eles dizem que são? Primeiro a vaga, depois a pesquisa."]])
	elif etapa >= CAFE:
		await _falar([["Detetive", "Por hoje chega de subir escada. O joelho pediu demissão."]])
	else:
		h.entrar("saguao")


func _porta_do_gabinete() -> void:
	if etapa < VOLTAR:
		await _falar([["Detetive", "Acabei de descer dessa escada. Não subo de novo sem uma boa notícia."]])
		return
	h.entrar("gabinete")


func _subir() -> void:
	h.entrar("central")


func _descer() -> void:
	if etapa in [TESTE, EQUIPE, SABOTAR, DESCONFIA]:
		await _falar([["Detetive", "Ir embora agora? Programador que some no primeiro dia chama atenção."]])
		return
	h.entrar("saguao")


# ---------------------------------------------------------------- cenas da rua

func abertura() -> void:
	await _falar([
		["Narrador", "Quinta-feira, sete e quarenta da manhã. Rua do Comércio Velho. O comércio foi embora. O velho sou eu."],
		["Detetive", "Meu escritório fica aqui há vinte anos. E a central do golpe, a vinte passos. Detetive excelente."],
		["Detetive", "Disseram que eles estão contratando. Deve ter papel em algum poste."],
	])
	h.hud.objetivo(objetivo())


func entrou(lugar: String) -> void:
	if lugar == "saguao" and etapa == PREDIO:
		h.pensa("Cheira a mofo, café frio e processo trabalhista.")
	elif lugar == "central" and etapa == PREDIO:
		_avancar(ENTREVISTA)
		await _falar([
			["Narrador", "Terceiro andar. Papelão, fio pelo chão, um rato de carteira assinada."],
			["Pensamento", "Sessenta funcionários. Um, dois, três, quatro... cinco, com a moça da entrada."],
			["Pensamento", "Ou os outros cinquenta e cinco são muito magros."],
		])
		h._ao_chegar()
	elif lugar == "gabinete" and etapa == VOLTAR:
		_avancar(PENSAR)
		await _falar([
			["Narrador", "Meu escritório. Duas salas, se contar o corredor. Já é noite."],
			["Detetive", "Poltrona, velha amiga. Me ajuda a pensar."],
		])
		h._ao_chegar()
		h._salvar()


func _examinar(id: String) -> void:
	await super(id)
	if id == "vaga" and etapa == VAGA:
		_avancar(SITE)
		await _falar([
			["Detetive", "Programador de sistema antigo. Faz trinta anos que ninguém me chama disso."],
			["Pensamento", "Antes de seguir bandido, eu escrevia COBOL. Pagava melhor e ninguém corria de mim."],
			["Detetive", "O Beto tem computador na calçada. Vamos ver o que essa empresa diz de si mesma."],
		])
	elif id == "site" and etapa == SITE:
		await _curriculo()
	elif id == "codigo" and etapa == TESTE:
		await _contratado()
	elif id == "gravacao":
		await _falar([["Pensamento", "Usaram a voz dela. \"Minha filha.\" Ela chama de filha até robô."]])
	if etapa == PROVAS and _tem() == ESSENCIAIS.size():
		await _convite_do_cafe()


func _beto() -> void:
	if etapa == VAGA:
		await _falar([["Beto", "Bom dia, chefia! Internet a dois reais a hora. Lá no poste tem uma vaga com a sua cara: velha."]])
	elif etapa == SITE:
		await _falar([["Beto", "Pode usar a máquina. E olha a barra de endereço antes de digitar qualquer coisa, hein?"]])
	else:
		await _falar([["Beto", "Conseguiu o emprego? Me paga o xerox quando cair o salário."], ["Pensamento", "Vai esperar sentado."]])


func _curriculo() -> void:
	await _falar([
		["Detetive", "Beto, preciso imprimir um currículo."],
		["Beto", "Manda ver. O que eu ponho?"],
	])
	await _pergunta("Beto", "Seus documentos eu ponho? CPF, RG, essas coisas?",
		["Põe tudo. Quanto mais, melhor.", "Não. Nome, contato e experiência. O resto, só se me contratarem.", "Põe a senha do banco, para facilitar o salário."], 1,
		["Currículo passa de mão em mão. Com CPF e RG, qualquer um abre conta em meu nome.", "", "Foi piada. Espero que tenha sido piada."])
	await _pergunta("Beto", "E na profissão? \"Detetive particular\"?",
		["Isso. Com letra grande.", "Programador COBOL, 1978 a 1996. É verdade, só não é a história toda.", "Inventa um diploma de fora."], 1,
		["Aí eu entrego o disfarce junto com o papel.", "", "Diploma falso é crime. Eu vim pegar golpista, não entrar para o time."])
	await _falar([
		["Beto", "Falta o nome, chefia."],
		["Detetive", "Dorival. ...Dorival Tetive."],
		["Pensamento", "D. Tetive. Quarenta anos de profissão e foi isso que me veio."],
	])
	h.achou("curriculo", "O currículo", "Experiência verdadeira, motivo escondido. E só o necessário: currículo não precisa de CPF, RG, foto nem estado civil.")
	_avancar(PREDIO)


func _rodgers() -> void:
	h.roda = {"Rodgers": h._gente.get("rodgers"), "Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b")}
	var ele: Boneco3D = h._gente.get("rodgers")
	if ele:
		ele.encarar(h.pos - ele.position)
	if not conhece_rodgers:
		conhece_rodgers = true
		h.apresenta = true
		await _falar([["Detetive", "O criador do nosso mundo, parado no meio da rua, encarando um poste."]])
		h.apresenta = false
		for a in ["ajudante_a", "ajudante_b"]:
			h._gente[a].encarar(h.pos - h._gente[a].position)
		await _falar([
			["Rodgers", "Bom dia, detetive! Estou resolvendo um problema de alta complexidade."],
			["Ajudante nº 1", "A pipa enroscou no fio."],
			["Rodgers", "Eu criei o poste, criei o vento e não pensei nos dois juntos."],
			["Ajudante nº 2", "Pai, no fio não se mexe. Tem que chamar a companhia de luz."],
			["Rodgers", "Eu sei, filha. Estou só olhando com autoridade."],
			["Pensamento", "A menina tem mais juízo que a Previdência inteira."],
			["Rodgers", "Enquanto a equipe não chega, eu dou dica. Precisando, é só chamar."],
		])
		for p in h.pontos:
			if p["id"] == "rodgers":
				p["texto"] = "Pedir uma dica ao Rodgers"
	await _falar([["Rodgers", dica()]])
	h.roda = {}


func dica() -> String:
	match etapa:
		VAGA:
			return "A vaga está no poste da direita, antes do prédio velho. Leia o jeito que eles pagam."
		SITE:
			return "Na lan house do Beto tem um computador. Site bonito todo mundo faz. Procure a data em que a empresa abriu."
		PREDIO:
			return "O Edifício Imperial é o da faixa nova. Suba pela escada, que o elevador só vai."
		ENTREVISTA:
			return "Na entrevista, fale a verdade que dá para falar. E dado pessoal, só depois do contrato."
		TESTE:
			return "O teste está no terminal antigo. Pergunte o que o robô faz com quem diz não."
		EQUIPE:
			return "Fale com um de cada vez. Olhe a mesa da pessoa antes de perguntar: o que está ali diz por onde começar."
		SABOTAR:
			return "Três coisas param aquela central: o cabo azul, a música de espera e o terminal. O terminal fica por último."
		DESCONFIA:
			return "Ele desconfiou de você. Não se defenda: pergunte dele. Gente que ninguém escuta adora ser ouvida."
		PROVAS:
			return "Falta olhar o que eles mostraram: o roteiro, o armário, o contrato, o extrato e o arquivo 0047."
		CAFE:
			return "A equipe está na mesa do café, ali na frente. Agora é hora de contar quem você é."
		VOLTAR:
			return "Seu escritório fica do lado direito, no comecinho da rua. Poltrona e grafo: a dupla que resolve."
		PENSAR:
			return "Sente e ligue as provas. A lista é um nó, cada robô puxa dela, e toda linha tem direção."
		LIGAR:
			return "Ligue para alguém de confiança na polícia. Denúncia boa tem prova e tem testemunha."
		EMAIL:
			return "No e-mail, mande o que prova e só o que prova. Minimizar dados vale até para denunciar."
		RADIO:
			return "Hoje você tem consulta, lembra? Senta, toma o café e liga o rádio."
	return "Fase resolvida! E a companhia de luz devolveu a pipa. Com recibo."


func _ajudantes() -> void:
	h.roda = {"Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b"), "Rodgers": h._gente.get("rodgers")}
	for a in h.roda.values():
		a.encarar(h.pos - a.position)
	if falou_ajudantes:
		await _falar([["Ajudante nº 1", "Se um robô ligar lá em casa, eu passo para o meu pai. Ele fala até o robô desistir."]])
	else:
		falou_ajudantes = true
		await _falar([
			["Ajudante nº 1", "O senhor vai trabalhar? O senhor não é velho?"],
			["Pensamento", "Sou. Mas dito assim dói."],
			["Ajudante nº 2", "Ligaram lá em casa perguntando se estavam me ouvindo. Eu desliguei."],
			["Detetive", "Por quê?"],
			["Ajudante nº 2", "Porque quem liga é que tem que dizer quem é. Meu pai que ensinou."],
			["Detetive", "Guarde esse conselho. Vale mais que o meu currículo."],
		])
	h.roda = {}


func _cida() -> void:
	if etapa < CAFE:
		await _falar([
			["Dona Cida", "Cafezinho, meu bem? De manhã é café, de tarde é pipoca lá no largo. O aluguel é o mesmo."],
			["Dona Cida", "O pessoal desse prédio desce aqui de cabeça baixa. Nunca vi ninguém rir. Nem com pão de queijo."],
		])
	else:
		await _falar([["Dona Cida", "Hoje eles desceram juntos. Deixei o pão de queijo por conta da casa."]])


# ---------------------------------------------------------------- saguão

func _anselmo() -> void:
	match etapa:
		PREDIO:
			await _falar([
				["Seu Anselmo", "Terceiro andar? Entrevista? Assina aqui. Ou não assina, que a caneta secou em março."],
				["Detetive", "O senhor conhece a empresa?"],
				["Seu Anselmo", "Conheço os boletos dela. Seis meses de condomínio. Mas o dono me deu um boné."],
				["Pensamento", "Síndico comprado com um boné. A corrupção está em crise."],
			])
		_:
			await _falar([["Seu Anselmo", "Se escutar batida no elevador, não é fantasma. É o encanador. Sobe, mas não desce."]] if etapa < CAFE else [["Seu Anselmo", "Vocês desceram todos juntos? Aqui isso é incêndio ou aniversário."]])


func _louro() -> void:
	viu_louro = true
	await _falar([
		["Louro", "A LIGAÇÃO ESTÁ BOA? A SENHORA ME OUVE?"],
		["Detetive", "...Como é?"],
		["Louro", "DIZ SIM! DIZ SIM! CURRÚPACO!"],
		["Seu Anselmo", "Aprendeu sozinho. O som desce pelo vão da escada. O dia inteiro é isso."],
		["Pensamento", "O papagaio já entregou o golpe. Só falta alguém levar o papagaio a sério."],
	])


# ---------------------------------------------------------------- a central

func _suelen() -> void:
	if not viu_suelen:
		viu_suelen = true
		await _falar([
			["Suélen", "Bom dia, NA Conecta, líder em conectar conexões. Nome, motivo da visita e signo?"],
			["Pensamento", "Cabelo, cílio, boca. Nesta empresa, nem a secretária é original."],
			["Suélen", "Está reparando no aplique? É aplique. O cílio também, e a boca também. Tudo meu, tudo pago, com nota."],
			["Suélen", "E o currículo do senhor? É original?"],
			["Pensamento", "...Levei."],
			["Detetive", "Dorival Tetive. Vim pela vaga. Sou de Virgem."],
			["Suélen", "Está na cara. O Botelho é aquele ali do fundo, atrás das caixas. Não fala de cabelo, tá? Ele é sensível."],
		])
		return
	match etapa:
		ENTREVISTA, TESTE:
			await _falar([["Suélen", "O Botelho está no fundo, atrás da parede de papelão. Bate na caixa antes de entrar."]])
		EQUIPE:
			await _falar([
				["Suélen", "Deu bom-dia para todo mundo, foi? Aqui ninguém dá. Vão achar que o senhor é fiscal."],
				["Detetive", "A senhora atende muito telefone?"],
				["Suélen", "Nenhum. Só ligam para reclamar, e eu tenho ordem de ser a caixa postal."],
			])
		SABOTAR:
			await _falar([["Suélen", "O Botelho está agitado. Quando ele come três coxinhas antes das dez, é porque o número caiu."]])
		DESCONFIA:
			await _falar([["Suélen", "Ele está desconfiado, viu? Conversa com ele. Pergunta do robozinho de lata. Ninguém pergunta."]])
		_:
			await _visitas()


func _visitas() -> void:
	if pistas.has("visitas"):
		await _falar([["Suélen", "Já mostrei demais. Agora deixa eu salvar a maquiagem."]])
		return
	await _falar([
		["Suélen", "Seu Dorival. O senhor é o primeiro que me perguntou como eu estava. Então olha isto aqui, rápido."],
		["Narrador", "Ela virou o livro de visitas. Toda sexta, cinco da tarde, a mesma letra: \"motorista, Fundação N. A.\""],
		["Suélen", "Ele sobe com a pasta vazia e desce com a pasta cheia. Eu anoto tudo. Loira, sim. Boba, não."],
		["Pensamento", "A única pessoa desta sala que faz registro de verdade. E eu falando de cílio."],
		["Detetive", "A senhora trabalha melhor do que esta empresa merece."],
	])
	h.achou("visitas", "O livro da Suélen", "Toda sexta, às 17h, o motorista da Fundação N. A. leva uma pasta cheia. Ela registrou data, hora e nome: é assim que se guarda prova.")


func _mural() -> void:
	if pistas.has("mural"):
		await _falar([["Detetive", "Sessenta corações, três rostos."]])
		return
	await _falar([
		["Detetive", "\"Nossa equipe: 60 corações.\" Camila, Renata, Bruna, Camila, Renata..."],
		["Pensamento", "São três fotos repetidas vinte vezes. A Camila 14 é a Camila 2 de óculos."],
		["Pensamento", "E uma delas está sentada ali, de blusa verde, comendo bolacha."],
	])
	h.achou("mural", "O mural dos sessenta", "Três rostos repetidos vinte vezes, e um deles é o da Priscila, que não sabia. Foto também é dado pessoal: usar sem avisar não pode.")


func _medir(nome: String, valor: float, cor: Color) -> void:
	if medidor.is_empty():
		_mostra = 0.0
	medidor = {"nome": nome, "valor": clampf(valor, 0.0, 100.0), "cor": cor}


## Uma pergunta em que cada resposta vale pontos. opcoes: [[texto, pontos, falas]]
func _rodada(quem: String, p: String, opcoes: Array) -> void:
	var r: int = await Jogo.dialogo.escolher(quem, p, opcoes.map(func(o): return o[0]))
	var vale: float = opcoes[r][1]
	_medir(medidor["nome"], medidor["valor"] + vale, medidor["cor"])
	Jogo.som("acerto" if vale > 0.0 else "erro", -4.0)
	await _falar(opcoes[r][2])


func _botelho() -> void:
	match etapa:
		ENTREVISTA:
			await _entrevista()
		TESTE:
			await _falar([["Botelho", "O teste está naquele terminal ali. É velho, mas o senhor também é. Vão se entender."]])
		EQUIPE:
			await _falar([["Botelho", "Conhece o pessoal, vê como a máquina roda. Só não conversa muito: conversa não bate meta."], ["Pensamento", "Conversar. Foi exatamente o que eu vim fazer."]])
		SABOTAR:
			await _falar([["Botelho", "Tá tudo caindo hoje! Cabo, música, robô! Parece praga!"], ["Pensamento", "Obrigado."]])
		DESCONFIA:
			await _amizade()
		_:
			await _falar([["Botelho", "Cuida dessa pressão, Dorival. Bom programador está em falta."], ["Pensamento", "Honesto também."]])


func _entrevista() -> void:
	_medir("CONFIANÇA DO BOTELHO", 20, Color(0.55, 0.95, 0.60))
	await _falar([
		["Botelho", "Senta aí! Não, nessa não, quebrou terça. Nem nessa. ...Fica em pé. É mais dinâmico."],
		["Botelho", "Edmundo Botelho. Presidente, diretor de tecnologia e o cara que desentope a pia."],
		["Pensamento", "Botelho. Tem \"bot\" até no sobrenome. Esse cara é golpista de nascença."],
		["Botelho", "Aqui somos mais de sessenta colaboradores. Uma família."],
		["Pensamento", "Família pequena. E aquele ali está dormindo de olho aberto."],
	])
	await _rodada("Botelho", "Me conta: por que um homem da sua idade quer trabalhar aqui?", [
		["Porque eu sei fazer sistema velho andar. E sinto falta disso.", 25, [["Botelho", "Gostei! Sistema velho é comigo também."], ["Pensamento", "E o pior é que é verdade."]]],
		["Porque ouvi dizer que vocês roubam velhinho.", -10, [["Botelho", "Que nós O QUÊ?"], ["Detetive", "Que vocês ROUBAM a cena! No atendimento!"], ["Pensamento", "Pensei alto. Setenta anos e ainda penso alto."]]],
		["Pelo dinheiro.", 15, [["Botelho", "Sincero. Aqui todo mundo quer dinheiro. Alguns até recebem."]]],
	])
	await _rodada("Botelho", "O senhor já fez robô que fala?", [
		["Fiz um que dominou o mundo.", -5, [["Botelho", "Ha! ...Sério?"], ["Detetive", "Não."]]],
		["Fiz folha de pagamento para doze mil pessoas. Robô é uma folha que fala.", 25, [["Botelho", "Doze mil? Em COBOL? Meu pai falava disso com lágrima no olho."], ["Pensamento", "O pai. Anotado."]]],
		["Nunca. Mas aprendo.", 10, [["Botelho", "Humilde. Humilde é barato."]]],
	])
	await _rodada("Botelho", "Beleza. Preciso de CPF, foto do rosto, senha do banco e o nome da sua mãe. É do sistema.", [
		["Anota aí: o CPF é...", -15, [["Pensamento", "Para, velho! Foi assim que pegaram o Jéferson!"], ["Detetive", "...é lá em casa. Esqueci em casa."]]],
		["Minha mãe não gosta de estranho.", 10, [["Botelho", "Mãe é assim mesmo. Depois a gente vê isso."]]],
		["Documento, quando o contrato estiver assinado. Senha, nunca.", 25, [["Botelho", "Hmm. Justo. Eu também não daria a minha."], ["Pensamento", "Ele sabe. Ele sabe direitinho."]]],
	])
	await _rodada("Botelho", "Última: se um robô erra, de quem é a culpa?", [
		["De quem escreveu a regra.", 25, [["Botelho", "Filosófico! Aqui a gente diz que é do estagiário."], ["Pensamento", "Você ainda vai lembrar dessa resposta, Botelho."]]],
		["Do robô, ora.", 10, [["Botelho", "Isso! Exato! Culpa do robô!"], ["Pensamento", "Claro que ele gostou dessa."]]],
		["Do cliente, que atendeu.", 5, [["Botelho", "Ha! Esse é dos meus!"], ["Pensamento", "Preciso lavar a boca."]]],
	])
	if medidor["valor"] < 70.0:
		await _falar([["Botelho", "Não sei, não... O senhor fala esquisito. Me diz uma coisa que só quem viveu de COBOL sabe."]])
		await _pergunta("Botelho", "Vai. Qual é o erro que derruba qualquer programa em COBOL?",
			["Esquecer o ponto final.", "Usar letra maiúscula.", "Não dizer bom dia ao computador."], 0,
			["", "Era tudo maiúscula. A gente já programava gritando.", "Dizia, sim. Mas não derrubava."])
		await _falar([["Botelho", "O PONTO! Meu pai perdeu um Natal por causa de um ponto! Tá dentro!"]])
	medidor = {}
	_avancar(TESTE)
	await _falar([
		["Botelho", "Falta o teste prático. Ontem o robô ligou 41 vezes para a mesma senhora. Acha o erro. Está naquele terminal."],
		["Pensamento", "Quarenta e uma. Eu conheço uma senhora que parou de atender o telefone."],
	])


func _contratado() -> void:
	_avancar(EQUIPE)
	h.roda = {"Botelho": h._gente.get("botelho")}
	await _falar([
		["Detetive", "Achei. Ele insiste com quem diz não."],
		["Botelho", "Isso não é erro, é a alma do negócio! O erro é parar em 41. Dá para pôr 100?"],
		["Detetive", "Deixa comigo. Vou arrumar esse robô."],
		["Pensamento", "Vou mesmo. Só não do jeito que você pensa."],
		["Botelho", "Contratado! Diária em dinheiro, sem crachá, e traz o seu café. Dá uma volta, conhece o pessoal."],
		["Pensamento", "Conhecer o pessoal. Essa gente sabe onde está metida? Um de cada vez, velho. Com jeito."],
	])
	h.roda = {}


## Uma conversa em particular. Errar o jeito fecha a pessoa, e é preciso outro caminho.
func _papo(id: String, quem: String, repara: Array, pergunta: String, opcoes: Array, certa: int, fecha: Array, abre: Array) -> void:
	_medir("ABERTURA: " + quem.to_upper(), 15, Color(1.0, 0.82, 0.45))
	await _falar(repara)
	while true:
		var r: int = await Jogo.dialogo.escolher(quem, pergunta, opcoes)
		if r == certa:
			break
		Jogo.som("erro", -4.0)
		h.clareza = maxf(0.0, h.clareza - 5.0)
		_medir(medidor["nome"], 5, medidor["cor"])
		await _falar(fecha[r])
	Jogo.som("acerto", -4.0)
	_medir(medidor["nome"], 100, medidor["cor"])
	await _falar(abre)
	medidor = {}
	papos.append(id)
	if etapa == EQUIPE and papos.size() == TIME.size():
		_avancar(SABOTAR)
		await _falar([
			["Pensamento", "Eles acham que é uma empresa de verdade. Ninguém contou nada. Ninguém nunca conta."],
			["Pensamento", "Golpista aqui tem um só. E, enquanto eu não saio com as provas, cada minuto parado é um velhinho a menos."],
			["Detetive", "Hora de trabalhar mal. Muito mal."],
		])


func _neide() -> void:
	if "neide" in papos:
		await _falar([["Neide", "O roteiro está aí na mesa. Diz na capa para não ler. Agora eu quero que alguém leia."]])
		return
	await _papo("neide", "Neide", [
		["Neide", "NA Conecta, bom dia, aguarde que... ah. O senhor é o novo?"],
		["Pensamento", "Desenho de criança colado na tela. Casaco no encosto. Olhar de quem fez a conta do mês três vezes."],
	], "Precisa de alguma coisa? É que eu não posso parar.",
		["O que vocês vendem aqui, exatamente?", "Que desenho bonito. Quem é a artista?", "Quanto te pagam?"], 1,
		[[["Neide", "\"Soluções em tranquilidade para a melhor idade.\" É o que está escrito. Com licença."], ["Pensamento", "Fechou. Perguntei como fiscal."]], [], [["Neide", "Isso é pergunta que se faça?"], ["Pensamento", "Mereci."]]],
		[
			["Neide", "É a minha filha! Seis anos. Essa aqui sou eu, e isso é um robô. Eu disse que trabalhava com robôs, ela achou o máximo."],
			["Detetive", "E a senhora gosta daqui?"],
			["Neide", "Fiquei oito meses parada. O Botelho disse que era um benefício de graça para os idosos. Eu até indiquei para a minha mãe."],
			["Neide", "O robô fala. Quando a pessoa fica nervosa, passa para mim e eu acalmo. Sou boa nisso."],
			["Neide", "Só que... eles sempre dizem que não pediram nada. Sempre. O senhor não acha esquisito?"],
			["Pensamento", "Ela sabe. Só não deixaram ela dizer em voz alta."],
			["Neide", "O roteiro está ali. Me mandaram não ler o resto."],
		])


func _wellington() -> void:
	if "wellington" in papos:
		await _falar([["Wellington", "O armário é aquele ali. Vê só a etiqueta. Só não tropeça no cabo azul, hein?"], ["Pensamento", "Não me dê ideias, garoto."]])
		return
	await _papo("wellington", "Wellington", [
		["Wellington", "E aí, tio. Você é o cara do COBOL?"],
		["Pensamento", "Vinte anos, se tanto. Livro de programação embaixo do teclado, todo marcado. Estuda escondido."],
	], "O Botelho falou que você é das antigas.",
		["Você sabe que isto aqui é crime, não sabe?", "Me passa a senha do servidor.", "Esse livro é bom. Em que capítulo você está?"], 2,
		[[["Wellington", "Crime? Que crime? Eu só aperto botão, cara! Botel..."], ["Detetive", "Calma! É o nome de uma série. Boa série."], ["Pensamento", "Assustei o menino."]], [["Wellington", "Ué, não posso. Isso é regra número um."], ["Pensamento", "Certíssimo. Aprendeu mais com o livro do que com o chefe."]], []],
		[
			["Wellington", "No sete! Funções. Faço curso à noite. O Botelho disse que aqui conta como estágio."],
			["Detetive", "Ele te ensina?"],
			["Wellington", "O cara é um gênio, tio. Fez sessenta atendentes de IA sozinho. Podia trabalhar em qualquer lugar do mundo."],
			["Pensamento", "E escolheu o terceiro andar. Talento não tem endereço. Caráter, tem."],
			["Wellington", "Os sessenta funcionários do site são eles. Camila 01 a 60. Achei que era zoeira do marketing."],
			["Wellington", "Tudo passa pelo cabo azul. Uma vez eu tropecei e a empresa parou a tarde inteira."],
			["Pensamento", "Cabo azul."],
		])


func _priscila() -> void:
	if "priscila" in papos:
		await _falar([["Priscila", "O contrato está aí. Eu assinei sem ler. Estava tão feliz..."]])
		return
	await _papo("priscila", "Priscila", [
		["Priscila", "Oi! Desculpa, estava aquecendo a voz. Mania."],
		["Pensamento", "Eu já ouvi essa voz. Onde foi que eu ouvi essa voz?"],
	], "O senhor está me olhando de um jeito...",
		["Sua voz parece de rádio. Você trabalha com isso?", "Você é a Camila do mural, não é?", "Estou contando quantas bolachas você comeu."], 0,
		[[], [["Priscila", "Que Camila? Que mural? Eu, hein."], ["Pensamento", "Ela não sabe da foto. Devagar, velho."]], [["Priscila", "Nossa. Grosso."], ["Pensamento", "Foram onze."]]],
		[
			["Priscila", "Eu sou atriz! Quer dizer, quero ser. Gravei um livro infantil para o Botelho. Duas horas de gravação."],
			["Detetive", "E como ficou o livro?"],
			["Priscila", "Nunca saiu. Ele disse que faltava editar. Aí me deu este emprego, para compensar."],
			["Narrador", "No fone pendurado, uma Camila dizia bom-dia. Com a voz da Priscila."],
			["Priscila", "...Essa aí parece comigo, né? Todo mundo fala. Ele disse que é coincidência."],
			["Pensamento", "Roubaram a voz da moça e puseram para trabalhar sem ela."],
			["Priscila", "Eu tenho o contrato aqui. O senhor entende dessas letrinhas?"],
		])


func _gilberto() -> void:
	if "gilberto" in papos:
		await _falar([["Seu Gilberto", "O extrato está na mesa. Olha com calma, que eu já olhei com raiva."]])
		return
	await _papo("gilberto", "Seu Gilberto", [
		["Seu Gilberto", "Opa. Finalmente alguém com a minha quilometragem."],
		["Pensamento", "Marmita fria, comida pela metade. Guardou o resto para a janta."],
	], "Veio pela diária também?",
		["O senhor não tem vergonha de ligar para aposentado?", "Trouxe pão de queijo. Divide comigo?", "Aposentado não devia estar em casa?"], 1,
		[[["Seu Gilberto", "Vergonha? Eu sou aposentado, meu amigo. Me respeite."], ["Pensamento", "Fui eu que passei vergonha."]], [], [["Seu Gilberto", "Devia. Conta isso para o preço do remédio."], ["Pensamento", "Essa eu não tinha como ganhar."]]],
		[
			["Seu Gilberto", "Rapaz, ainda está quente! ...Trabalhei quarenta anos de torneiro. Achei que ia pescar."],
			["Seu Gilberto", "Mas some um dinheiro do meu benefício. Todo mês, R$ 47,90. Aí vim para cá, tapar o buraco."],
			["Detetive", "O senhor viu o nome que aparece no extrato?"],
			["Seu Gilberto", "Vi. \"NA Vida Tranquila\". Nunca descobri o que é."],
			["Narrador", "Ele olhou para a faixa na parede. NA Conecta. Depois olhou para o pão de queijo."],
			["Seu Gilberto", "...Seu Dorival. \"NA\" que nem aqui?"],
			["Pensamento", "Tem silêncio que pesa mais que arquivo de aço."],
		])


# ---------------------------------------------------------------- sabotagens

func _sabotar(qual: String) -> void:
	h.roda = {"Botelho": h._gente.get("botelho"), "Wellington": h._gente.get("wellington"), "Priscila": h._gente.get("priscila"), "Seu Gilberto": h._gente.get("gilberto")}
	match qual:
		"cabo":
			Jogo.som("lata", 0.0)
			feitas.append(qual)
			await _falar([
				["Detetive", "Opa. Tropecei."],
				["Narrador", "No armário, sessenta Camilas se calaram no meio do bom-dia."],
				["Botelho", "QUEM DESLIGOU A EMPRESA?!"],
				["Detetive", "Deve ser o Wi-Fi!"],
				["Wellington", "Mas é cabo, tio..."],
				["Detetive", "Então é o Wi-Fi do cabo."],
				["Pensamento", "Quarenta minutos parados. Uns quinhentos velhinhos almoçaram em paz."],
			])
		"musica":
			feitas.append(qual)
			Jogo.trilha("zaira")
			await _falar([
				["Detetive", "Música de espera. Hoje toca uma propaganda de empréstimo. Vamos melhorar isso."],
				["Narrador", "Conectei o radinho. Agora, quem cair na ligação ouve dez minutos de mantra."],
				["Priscila", "Gente... a senhora da linha três dormiu. Está até roncando."],
				["Seu Gilberto", "O da linha dois pediu para não desligar. Disse que a pressão dele baixou."],
				["Pensamento", "Obrigado, Zaíra. Primeiro atendimento honesto desta central."],
			])
		"programa":
			if feitas.size() < 2:
				await _falar([["Detetive", "O terminal fica por último. Primeiro, confusão. No meio da confusão ninguém repara num velho digitando."]])
				h.roda = {}
				return
			var p := Programa.new()
			h.add_child(p)
			p.errou.connect(func(): h.clareza = maxf(0.0, h.clareza - 6.0))
			p.abrir(TERMINAL)
			if await p.fechou:
				feitas.append(qual)
				await _caos()
	h.roda = {}
	if etapa == SABOTAR and feitas.size() == SABOTAGENS.size():
		_avancar(DESCONFIA)
		await _cochicho()


func _caos() -> void:
	h._ao_chegar()
	h.roda = {"Botelho": h._gente.get("botelho"), "Wellington": h._gente.get("wellington")}
	h._foco = h._gente.get("botelho")
	Jogo.som("telefone", -2.0)
	await _falar([
		["Narrador", "O celular do Botelho tocou. Depois o outro. Depois o da gaveta."],
		[CAMILA, "Bom dia! A ligação está boa? O senhor me ouve?"],
		["Botelho", "Sim, quem é?"],
		[CAMILA, "Obrigada! O senhor acaba de contratar o plano Vida Tranquila, por R$ 47,90 ao mês."],
		["Botelho", "QUÊ? Não! Cancela! CANCELA!"],
		[CAMILA, "Entendi que o senhor disse não. Ligaremos de novo."],
	])
	Jogo.som("telefone", 0.0)
	await _falar([
		["Botelho", "É a Camila 02! A 03! Elas estão... elas estão ME vendendo!"],
		["Pensamento", "Regra é regra, chefe. Foi você que escreveu."],
		["Detetive", "Quer que eu veja isso? ...Pronto. Era só um ponto fora do lugar."],
		["Botelho", "Você resolveu em dez segundos. Eu levaria a manhã inteira."],
		["Pensamento", "Rápido demais, velho. Rápido demais."],
	])
	h._foco = null


## O Botelho comenta com a Suélen, e o detetive escuta atrás das caixas.
func _cochicho() -> void:
	_cochicho_agora = true
	h._colocar_perto(Vector3(-3.75, 0, 3.15), Vector3(-1, 0, -0.5))  # atrás da mesa da Neide, fingindo ler
	h.refazer_pontos()
	h.roda = {"Botelho": h._gente.get("botelho"), "Suélen": h._gente.get("suelen")}
	h.plano(Vector3(-5.3, 1.65, 5.5), Vector3(-5.5, 1.1, 1.6))
	await _falar([
		["Botelho", "Suélen, vem cá. Esse velho aí. O Dorival."],
		["Suélen", "O que tem ele?"],
		["Botelho", "Sabe demais. Mexe no robô como se fosse dele. E aceitou uma diária que nem o estagiário quer."],
		["Botelho", "Quem sabe tanto e cobra tão pouco, ou é santo, ou é polícia."],
		["Pensamento", "Nem um, nem outro. Mas passou perto."],
		["Suélen", "Ele foi o único que deu bom-dia para todo mundo."],
		["Botelho", "Pior ainda! Vou pagar a diária e mandar embora. Hoje mesmo."],
		["Pensamento", "Se eu sair agora, as provas ficam. Preciso que ele goste de mim. Deus me ajude."],
	])
	h.plano()
	h.roda = {}
	_cochicho_agora = false
	h._ao_chegar()
	h._salvar()


func _amizade() -> void:
	_medir("PULGA ATRÁS DA ORELHA", 85, Color(1.0, 0.50, 0.42))
	await _falar([
		["Botelho", "Dorival, senta. Quer dizer, fica em pé. Vou ser direto: toma a sua diária e..."],
		["Pensamento", "Lá vem. Não se defenda. Deixe ele falar dele."],
	])
	await _rodada_pulga("Com essa experiência toda, por que o senhor aceitou ganhar tão pouco?", [
		["Porque em casa ninguém me pergunta mais nada. Aqui você perguntou.", -30, [["Botelho", "...Poxa."], ["Pensamento", "Essa doeu. Porque não era mentira."]]],
		["Dinheiro não traz felicidade.", 5, [["Botelho", "Quem diz isso está escondendo alguma coisa."]]],
		["Porque eu sou da polícia.", 5, [["Botelho", "..."], ["Detetive", "Brincadeira! Com este joelho?"], ["Botelho", "Ha. ...Ha."], ["Pensamento", "Nunca mais faça isso."]]],
	], 0)
	await _rodada_pulga("E o robô? Dez segundos, Dorival. Ninguém conserta aquilo em dez segundos.", [
		["Foi sorte.", 5, [["Botelho", "Sorte é desculpa de quem esconde o truque."]]],
		["É que o seu código é limpo. Dá gosto de ler. Quem te ensinou?", -30, [["Botelho", "Limpo? Você achou limpo? Foi... foi o meu pai. Ele fazia COBOL num banco."], ["Botelho", "Ele consertava este robozinho de lata comigo. Nunca viu nada do que eu fiz."], ["Pensamento", "Ainda bem. Mas dá pena. Quase."]]],
		["Já vi um igual na delegacia.", 5, [["Botelho", "Onde?"], ["Detetive", "Na Dela Garcia. Loja de eletrônicos. Fechou."]]],
	], 1)
	await _rodada_pulga("Ninguém nunca quis ver o meu trabalho de perto, sabia?", [
		["Me mostra, então. Do que você tem mais orgulho?", -25, [["Botelho", "Sério? Chega aqui. Mas não conta para ninguém."]]],
		["Nem eu.", 10, [["Botelho", "Tá vendo? Ninguém."]]],
		["Talvez porque seja golpe.", 10, [["Botelho", "Como?"], ["Detetive", "Golpe de mestre! Coisa fina!"]]],
	], 0)
	await _falar([
		["Narrador", "Ele abriu a gaveta. Três discos, com etiquetas escritas à mão: VOZES 1, 2 e 3."],
		["Botelho", "Cada velhinho que atende deixa a voz gravada. Com isto aqui, meu robô fala igual a qualquer pessoa."],
		["Botelho", "Isto vale mais do que a empresa inteira. E já tem comprador. Gente grande, de gravata."],
		["Pensamento", "A voz de milhares de pessoas numa gaveta com farelo de coxinha."],
	])
	h.achou("vozes", "Três discos de vozes", "VOZES 1, 2 e 3: vozes gravadas sem ninguém saber, para o robô imitar qualquer pessoa. Combine uma palavra-chave com a família. E descubra quem é o comprador.")
	_medir(medidor["nome"], 0, medidor["cor"])
	amigo = true
	await _falar([
		["Botelho", "Quer saber? Esquece a diária. Volta amanhã, que eu te mostro o resto."],
		["Detetive", "Amanhã eu chego mais tarde. Tenho consulta. Setenta anos, hipertensão... é coisa rápida."],
		["Botelho", "Vai tranquilo. Com pressão não se brinca. Meu pai brincou."],
		["Botelho", "Mas traz atestado, hein?"],
		["Pensamento", "Atestado ele pede. CNPJ, que é bom, ele não tem."],
	])
	medidor = {}
	_avancar(PROVAS)
	if _tem() == ESSENCIAIS.size():
		await _convite_do_cafe()


## Como _rodada, mas só a resposta certa deixa seguir.
func _rodada_pulga(p: String, opcoes: Array, certa: int) -> void:
	while true:
		var antes: float = medidor["valor"]
		var r: int = await Jogo.dialogo.escolher("Botelho", p, opcoes.map(func(o): return o[0]))
		_medir(medidor["nome"], antes + opcoes[r][1], medidor["cor"])
		Jogo.som("acerto" if r == certa else "erro", -4.0)
		await _falar(opcoes[r][2])
		if r == certa:
			return
		h.clareza = maxf(0.0, h.clareza - 5.0)


func _convite_do_cafe() -> void:
	if etapa != PROVAS:
		return
	_avancar(CAFE)
	h.roda = {"Neide": h._gente.get("neide"), "Suélen": h._gente.get("suelen"), "Botelho": h._gente.get("botelho")}
	await _falar([
		["Narrador", "Cinco e meia. O Botelho pôs o fone e sumiu dentro da tela."],
		["Detetive", "Pessoal, o café lá embaixo é por minha conta. Tem pão de queijo."],
		["Neide", "Todo mundo? Junto? A gente nunca desceu junto."],
		["Suélen", "Eu vou. Deixa só eu pegar a bolsa e a minha dignidade."],
		["Detetive", "Encontro vocês na Dona Cida."],
	])
	h.roda = {}


# ---------------------------------------------------------------- o café

func _cafezinho() -> void:
	var m := Centro3D.MESA_DO_CAFE
	h._colocar_perto(m + Vector3(0.0, 0, 1.5), Vector3(0, 0, -1))
	for n in ["neide", "gilberto", "priscila", "wellington", "suelen"]:
		h.roda[{"neide": "Neide", "gilberto": "Seu Gilberto", "priscila": "Priscila", "wellington": "Wellington", "suelen": "Suélen"}[n]] = h._gente.get(n)
	h.plano(m + Vector3(1.9, 1.95, 3.9), m + Vector3(-0.1, 0.85, -0.3))
	await _falar([["Narrador", "Cinco cafés, um pingado e nenhum chefe. Por um minuto, só se ouviu a colherinha."]])
	h.plano()
	await _falar([
		["Suélen", "Posso falar uma coisa? Eu acho tudo muito estranho."],
		["Wellington", "Estranho como?"],
		["Suélen", "São sessenta funcionários e eu compro cinco cafés."],
		["Neide", "Eu achei que só eu achava. Eles choram no telefone, gente. E eu digo que vai ficar tudo bem."],
		["Seu Gilberto", "É o meu dinheiro que está lá dentro. Eu trabalho para quem me rouba."],
		["Priscila", "Ontem a minha avó me ligou. Disse que eu tinha oferecido um seguro para ela."],
		["Priscila", "Eu não liguei para a minha avó."],
		["Narrador", "Ninguém mexeu no café."],
		["Pensamento", "É agora. Eles abriram a porta. Não dá para entrar mentindo."],
	])
	await _pergunta("Neide", "E o senhor, Seu Dorival? O que acha?",
		["Que vocês são todos cúmplices.", "Que vocês têm razão. E que eu preciso contar quem eu sou.", "Que é melhor deixar isso para lá."], 1,
		["Não. Cúmplice sabe. Eles desconfiaram, e isso é outra coisa.", "", "Deixar para lá é o que mantém aquele armário ligado."])
	await _falar([
		["Detetive", "Eu sou detetive. A senhora que me criou está naquela lista. O \"sim\" dela também."],
		["Wellington", "Então o senhor mentiu pra gente?"],
		["Detetive", "O currículo é verdade. O motivo, eu escondi. Ouvir, elogiar, dividir o lanche: isso tem nome. Engenharia social."],
		["Detetive", "É o mesmo truque que o golpista usa. A diferença é para quê. E que agora eu estou contando."],
		["Suélen", "O pão de queijo também era truque?"],
		["Detetive", "O pão de queijo era sincero."],
	])
	await _pergunta("Neide", "E a gente? Vai presa?",
		["Vocês não fizeram nada de errado.", "Se saírem correndo agora, dá tempo.", "Isso é com a Justiça. Mas quem foi enganado e conta tudo ajuda muito."], 2,
		["Não posso prometer isso. Seria mais uma mentira para eles.", "Fugir é o que o Botelho faria.", ""])
	await _pergunta("Seu Gilberto", "Mas eles têm a gravação com o \"sim\". Isso não vale?",
		["Não. \"Sim\" para uma pergunta não é \"sim\" para outra.", "Vale. Falou, está falado.", "Só vale se for antes do meio-dia."], 0,
		["", "Consentimento tem que ser livre, informado e para aquilo que foi perguntado.", "Isso é regra de padaria."])
	await _falar([
		["Priscila", "Leva o meu contrato. É a minha voz. Quero de volta."],
		["Seu Gilberto", "Leva o extrato. E pode pôr o meu nome."],
		["Wellington", "Eu sei mostrar onde fica tudo no armário. Sem apagar nada."],
		["Neide", "Eu conto do roteiro. Conto tudo. ...Minha filha desenhou um robô bonzinho."],
	])
	if not pistas.has("visitas"):
		await _falar([["Suélen", "E eu tenho o livro de visitas. Toda sexta, às cinco, vem um motorista da Fundação N. A. Sobe com a pasta vazia e desce com ela cheia."]])
		h.achou("visitas", "O livro da Suélen", "Toda sexta, às 17h, o motorista da Fundação N. A. leva uma pasta cheia. Ela registrou data, hora e nome: é assim que se guarda prova.")
	await _falar([
		["Detetive", "Amanhã cheguem às oito, como sempre. Quem bater na porta às nove é para vocês receberem bem."],
		["Suélen", "E o senhor?"],
		["Detetive", "Eu tenho consulta."],
	])
	h.roda = {}
	_avancar(VOLTAR)


# ---------------------------------------------------------------- o escritório

func _pensar() -> void:
	var completo: bool = await h.pensar()
	if completo and etapa == PENSAR:
		Jogo.liberar()
		await h.aparicao(true)
		await _falar([
			["Zaíra", "Programador de novo? Eu me casei com um."],
			["Detetive", "Você sempre odiou COBOL."],
			["Zaíra", "Odiava. Mas o programa que você fez ainda pisca na minha tenda."],
			["Detetive", "Nunca consegui desligar."],
			["Zaíra", "Eu sei. Agora presta atenção, velho: o rapaz dos robôs é só o meio do caminho. Quem compra vozes?"],
		])
		await h.aparicao(false)
		Jogo.bloquear()
	await h.acordar()
	if completo and etapa == PENSAR:
		_avancar(LIGAR)
		await _falar([["Detetive", "Está tudo ligado. Agora é com quem tem distintivo. Ainda sei o número de cor."]])


func _telefone() -> void:
	if etapa != LIGAR:
		await _falar([["Detetive", "Já liguei. Ela não gosta que liguem duas vezes. Nisso a gente combina."]])
		return
	Jogo.som("telefone", -8.0)
	await _falar([
		["Delegada Helena", "Helena."],
		["Detetive", "Sou eu."],
		["Delegada Helena", "Quatro anos sem um telefonema. Ou você morreu, ou tem coisa boa."],
		["Detetive", "Central de golpe contra aposentado. Comércio Velho, 88. Trabalhei lá hoje."],
		["Delegada Helena", "Você TRABALHOU lá?"],
		["Pensamento", "Primeiro emprego com chefe em trinta anos. Durou nove horas."],
	])
	await _pergunta("Delegada Helena", "Você tem prova ou tem história?",
		["Tenho história. Das boas.", "Prova, e cinco testemunhas que aceitam falar.", "Tenho um papagaio."], 1,
		["História ela ouve no bar. Para bater na porta, precisa de prova.", "", "O papagaio é ótima testemunha. Mas não assina."])
	await _falar([
		["Delegada Helena", "Manda por e-mail. Hoje. Levo ao juiz de plantão e amanhã às nove eu bato na porta."],
		["Delegada Helena", "E pelo amor de Deus: não me manda a lista das vítimas aberta."],
		["Detetive", "Helena. Com quem você pensa que está falando?"],
		["Delegada Helena", "Com o homem que me mandou um fax com a senha escrita em cima."],
		["Pensamento", "Era 1994."],
	])
	_avancar(EMAIL)


func _email() -> void:
	if etapa != EMAIL:
		await _falar([["Detetive", "Enviado, recebido e lido. Ela respondeu com uma palavra só: \"Café.\" É elogio."]])
		return
	var e := Email.new()
	h.add_child(e)
	e.abrir(CARTA)
	await e.enviou
	_avancar(RADIO)
	Jogo.bloquear()
	await h.create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.8).finished
	await h.get_tree().create_timer(0.7).timeout
	await h.create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.9).finished
	Jogo.liberar()
	await _falar([
		["Narrador", "Sexta-feira, nove e dez da manhã. Dia de consulta."],
		["Detetive", "Consulta com a poltrona. Ela atende sem hora marcada."],
	])


func _radio() -> void:
	h._ocupado = true
	Jogo.bloquear()
	await h.create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.35).finished
	h.pos = pensar_em["pos"]
	h.olhando = pensar_em["olha"]
	h._corpo.position = h.pos
	h.hud.visible = false
	h.boneco.pensando = true
	h.boneco.encarar(h.olhando)
	h.boneco.mover(0.0, 0.0)
	h._fixa = pensar_em["fixa"]
	h._camera_para(1.0)
	_radio_no_ar = true
	Jogo.volume_trilha(14.0, 0.6)
	await h.create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.5).finished
	Jogo.som("chiado", -4.0)
	Jogo.liberar()
	await _falar([
		["Rádio", "...e agora, a notícia da hora! A polícia fechou nesta manhã uma central de golpes contra aposentados, no Centro Velho."],
		["Rádio", "No lugar dos sessenta funcionários do site, os agentes encontraram um armário com sessenta robôs."],
		["Rádio", "O dono, Edmundo Botelho, tentou fugir pelo elevador do prédio. O elevador sobe, mas não desce."],
		["Rádio", "Segundo os bombeiros, ele passou quarenta minutos pedindo para falar com um atendente humano."],
		["Pensamento", "Sua ligação é muito importante para nós, Botelho."],
		["Rádio", "Cinco funcionários prestaram depoimento e colaboram com a polícia. Um papagaio também foi ouvido."],
		["Rádio", "As vítimas vão ser avisadas pelos canais oficiais. Ninguém vai ligar pedindo dados."],
		["Pensamento", "Hoje a Dona Lourdes pode atender o telefone."],
	])
	Jogo.som("chiado", -8.0)
	await _falar([
		["Rádio", "A delegada informou que dois discos foram apreendidos. O terceiro, com a etiqueta \"VOZES 3\", não estava na gaveta."],
		["Detetive", "Três. Eram três."],
		["Rádio", "O prédio está em nome de uma fundação, que lamentou o ocorrido e convida a todos para a festa de sábado."],
		["Narrador", "Alguém passou um envelope por baixo da porta. Papel caro. \"Ao melhor programador de COBOL de Nova Aurora.\""],
		["Pensamento", "Um convite. Eles sabem quem eu sou."],
		["Detetive", "Agora, sim. Vou precisar de uma gravata."],
	])
	_radio_no_ar = false
	_avancar(FIM)
	h._salvar()
	h.jogando = false
	Jogo.som("vitoria")
	h.janela("O QUE É REAL NESTA HISTÓRIA", REAL, [["Continuar", encerrar]], 10)


func encerrar() -> void:
	h.fechar_janela()
	Jogo.som("blip")
	h.janela("FIM DA FASE 3", "Pistas encontradas: %d de %d\n%s\n\nPontas soltas: quem levou o disco VOZES 3? Quem é o comprador de gravata? E por que a Fundação é dona do prédio?\n\nAs respostas estão na Fase 4: a festa de sábado." % [pistas.size(), TOTAL, "Você achou tudo. A Suélen registrou no livro." if pistas.size() == TOTAL else "Ainda ficou coisa para achar na central."], [
		["Ir à festa: Fase 4", func(): h.trocar_fase(4)],
		["Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn")],
		["Jogar de novo", func(): h.trocar_fase(3)], ["Rever a Fase 2", func(): h.trocar_fase(2)]])
