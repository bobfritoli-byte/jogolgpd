class_name Fase1
extends Fase
## Fase 1 do Modo História: "A ligação que sabia tudo". Lugares, papéis, falas e
## a ordem das coisas. Pessoas, empresas e o órgão são inventados; o que aconteceu
## de verdade está em REAL, com as fontes.

enum {CHEGAR, CASA, AGENCIA, PERMISSAO, ENTREGAR, AVISO, VOLTAR, PENSAR, CONTAR, FIM}

const TOTAL := 12
const ESSENCIAIS := {CASA: ["boleto", "bloco", "extrato"], AVISO: ["rascunho", "postit"]}

const PAPEIS := {
	"boleto": {
		"titulo": "COMPROVANTE DE PAGAMENTO",
		"linhas": ["Valor: R$ 1.280,00", "Descrição: taxa de liberação da revisão", "Pago por: Maria de Lourdes", "Quem recebeu: NA COBRANÇAS DIGITAIS LTDA"],
		"certa": 3,
		"erradas": {0: "O dinheiro do remédio inteiro. Dói, mas não diz quem levou.", 1: "Taxa para liberar benefício? Já cheira mal. Só que falta saber para quem foi."},
		"nota": ["Comprovante do boleto", "O dinheiro não foi para a Previdência: quem recebeu foi a NA Cobranças Digitais. Antes de pagar, confira sempre o nome de quem vai receber."],
	},
	"bloco": {
		"titulo": "RECADO AO LADO DO TELEFONE",
		"cor": Color(0.97, 0.9, 0.62),
		"linhas": ["Moço da Previdência, muito educado", "Ligou terça, na hora do almoço", "Pagar HOJE, senão perco a revisão", "Já sabia meu CPF, o número do benefício e o banco!"],
		"certa": 3,
		"erradas": {0: "Golpista bom é sempre educado.", 2: "Pressa é truque velho. Mas tem algo mais estranho nesse bilhete."},
		"nota": ["Bilhete do telefone", "O homem já sabia CPF, número do benefício e banco. Saber seus dados não prova que a ligação é verdadeira: dado vaza."],
	},
	"extrato": {
		"titulo": "EXTRATO DO BENEFÍCIO",
		"linhas": ["Valor do benefício: R$ 1.890,00", "Crédito em conta: todo dia 5", "Empréstimo consignado nº 0047: − R$ 212,00", "Total recebido: R$ 1.678,00"],
		"certa": 2,
		"erradas": {3: "Veio menos do que devia. Por quê? Está em outra linha."},
		"nota": ["Extrato do benefício", "Tem um empréstimo descontado todo mês, e ela nunca pediu empréstimo nenhum. Vale olhar o extrato do benefício de tempos em tempos."],
	},
	"folheto": {
		"titulo": "FOLHETO MOLHADO",
		"linhas": ["REVISÃO DO SEU BENEFÍCIO!", "Você pode ter dinheiro a receber", "Atendimento só por telefone. Não vá à agência, evite filas!", "Parceiro autorizado"],
		"certa": 2,
		"erradas": {1: "Promessa de dinheiro. A isca é essa, mas onde está o anzol?", 3: "Autorizado por quem? Não diz. Mas tem linha pior."},
		"nota": ["Folheto na calçada", "Pedem para não ir à agência. Quem afasta você do canal oficial tem medo do que você vai descobrir lá."],
	},
	"cartaz": {
		"titulo": "VAGA DE EMPREGO",
		"cor": Color(0.96, 0.87, 0.84),
		"linhas": ["Central de relacionamento contrata", "Não precisa ter experiência", "Ligar para aposentados. Lista já fornecida", "Ganho por contrato fechado"],
		"certa": 2,
		"erradas": {3: "Ganha quem empurra contrato. Feio. Mas e o material de trabalho?"},
		"nota": ["Cartaz de emprego", "Alguém tem uma lista de aposentados, com telefone e tudo. De onde veio essa lista?"],
	},
	"mural": {
		"titulo": "AVISO AOS SEGURADOS",
		"cor": Color(0.86, 0.92, 0.97),
		"linhas": ["Mutirão: hoje atendemos até as 22h", "Traga documento com foto", "Não ligamos pedindo pagamento para liberar benefício", "Retire sua senha no totem"],
		"certa": 2,
		"nota": ["Aviso no mural", "A Previdência não liga cobrando para liberar benefício. Pediram pagamento? É golpe. Confirme pelos canais oficiais."],
	},
	"rascunho": {
		"titulo": "FOLHA ESQUECIDA NA IMPRESSORA",
		"linhas": ["RASCUNHO: Comunicado aos segurados", "Cadastros foram consultados sem autorização há quatro meses", "Dados vistos: CPF, nascimento, benefício e conta", "Situação: NÃO ENVIADO. Motivo: inviabilidade técnica"],
		"certa": 3,
		"erradas": {1: "Quatro meses... Eles sabiam. E ela, por que não soube?", 2: "Exatamente o que o homem do telefone sabia. Mas o pior está embaixo."},
		"nota": ["O aviso que não saiu", "A agência sabia do vazamento e não avisou ninguém. Quando há risco para as pessoas, a LGPD manda comunicar a ANPD e quem teve os dados expostos (art. 48)."],
	},
	"postit": {
		"titulo": "BILHETE COLADO NO MONITOR",
		"cor": Color(0.99, 0.89, 0.45),
		"linhas": ["Usuário: conveniado07", "Senha: mudar123", "Todo mundo do convênio usa este"],
		"certa": 2,
		"erradas": {0: "conveniado07. Guarde esse nome, velho. Mas tem coisa pior.", 1: "Senha fraca e colada na tela. E ainda não é o pior."},
		"nota": ["Senha no monitor", "Uma senha só para todo o convênio: ninguém sabe quem olhou o quê. Cada pessoa precisa do próprio acesso, só com o necessário."],
	},
	"cracha": {
		"titulo": "CRACHÁ CAÍDO NA RUA",
		"linhas": ["NA Cobranças Digitais", "Nome: (riscado)", "Setor: Relacionamento", "Acesso ao sistema: conveniado07"],
		"certa": 3,
		"erradas": {0: "A mesma empresa do boleto! E tem mais aqui...", 2: "Relacionamento. É assim que chamam agora?"},
		"nota": ["Crachá do fugitivo", "A empresa que recebeu o boleto usa o acesso conveniado07, o mesmo do bilhete no monitor. As pontas se ligaram."],
	},
}

const REAL := "ACONTECEU DE VERDADE\n• Entre agosto e setembro de 2022, um incidente de segurança num sistema de benefícios do INSS (o SISBEN) expôs CPF, dados bancários e data de nascimento.\n• O INSS não avisou as pessoas e alegou \"inviabilidade técnica\". A ANPD não aceitou: em fevereiro de 2024 publicou a sanção, que obrigou o instituto a divulgar a infração por 60 dias no site e no aplicativo.\n• O INSS recorreu, e a ANPD negou o recurso em julho de 2024.\n\nÉ INVENÇÃO DO JOGO\nDona Lourdes, a Previdência de Nova Aurora, a NA Cobranças, a senha do convênio e o golpe. As fontes não dizem que um golpe assim tenha saído daquele vazamento.\n\nFontes: Migalhas (5/2/2024) e Mobile Time (26/7/2024)."


func _init() -> void:
	numero = 1
	titulo = "FASE 1 · A LIGAÇÃO QUE SABIA TUDO"
	convite = "Protótipo do Modo História\n\nEnganaram a Dona Lourdes, a mulher que criou você. O homem do telefone sabia o CPF, o benefício e até o banco dela.\n\nProcure objetos, leia com atenção e descubra de onde saíram esses dados."
	papeis = PAPEIS
	total = TOTAL
	fim = FIM
	quadro = Mente.FASE1
	salas = ["casa", "agencia", "tenda"]
	portas = {"casa": "sobrados", "agencia": "cambio", "tenda": "tenda"}
	entradas = {"casa": Vector3(-4.0, 0, 1.3), "agencia": Vector3(4.6, 0, 1.3), "tenda": Vector3(1.0, 0, 0.8)}
	frase_da_moto = "Minha moto. Molhada, velha e teimosa. Somos dois."
	moto_em = [Vector3(4.35, 0.0, -87.0), Vector3(0, 0, -1)]
	inicio = [Vector3(5.9, 0, -88.0), Vector3(-0.4, 0, -1)]
	meias = {"casa": 5.1, "agencia": 5.6, "tenda": 3.35}
	meias_camera = {"casa": 2.7, "agencia": 3.0, "tenda": 0.7}
	pisos = {"casa": "madeira", "agencia": "piso", "tenda": "madeira"}
	pensar_em = {"pos": Vector3(0, 0, 1.42), "olha": Vector3(0, 0, 1), "fixa": [Vector3(0.0, 1.5, 4.0), Vector3(0.0, 1.34, 1.45)], "volta": Vector3(0.9, 0, 1.5), "virado": Vector3(0.6, 0, 1), "alma": Vector3(0.72, 0, 0.75), "alma_olha": Vector3(-0.35, 0, 1)}


func enfeitar() -> void:
	h._enfeitar_rua()


func mover(dt: float, quem: String) -> void:
	h._mover_bar(dt, quem)
	h._mover_bichos(dt)


func trilha_de(lugar: String) -> String:
	return "zaira" if lugar == "tenda" else "ultima_ficha"


func guardar() -> Dictionary:
	return super().merged({"tenda": tenda_vista})


func recuperar(ler: Callable) -> void:
	super(ler)
	tenda_vista = ler.call("tenda", false)



# ---------------------------------------------------------------- andamento

func objetivo() -> String:
	match etapa:
		CHEGAR:
			return "Fale com a Dona Lourdes" if h.lugar == "casa" else "Vá ao sobrado verde da Dona Lourdes"
		CASA:
			return "Procure pistas na casa (%d de 3 papéis)" % _tem(CASA)
		AGENCIA:
			return "Fale com a atendente" if h.lugar == "agencia" else "Vá à agência da Previdência"
		PERMISSAO:
			return "Peça a autorização à Dona Lourdes"
		ENTREGAR:
			return "Leve a autorização à atendente"
		AVISO:
			return "Descubra o que a agência não contou (%d de 2)" % _tem(AVISO)
		VOLTAR:
			return "Pegue o que o sujeito deixou cair" if h._capuz.get("foge", false) or _largou else "Volte à casa da Dona Lourdes"
		PENSAR:
			return "Sente e junte as provas" if h.lugar == "tenda" else "Vá à tenda da Zaíra juntar as provas"
		CONTAR:
			return "Conte a verdade à Dona Lourdes"
	return "Fase concluída"


func _tem(e: int) -> int:
	return ESSENCIAIS[e].filter(func(p): return pistas.has(p)).size()


## Para onde a seta aponta neste lugar.
func alvo(lugar: String) -> Vector3:
	var destino := "casa"
	match etapa:
		AGENCIA, ENTREGAR, AVISO:
			destino = "agencia"
		VOLTAR:
			if _largou:
				return CRACHA if lugar == "rua" else Vector3.INF
		PENSAR:
			destino = "tenda"
	if etapa >= FIM:
		return Vector3.INF
	if lugar == "rua":
		return h.rua.portas[{"casa": "sobrados", "agencia": "cambio", "tenda": "tenda"}[destino]]
	if lugar != destino:
		return {"casa": Vector3(-4.5, 0, 0.4), "agencia": Vector3(5.2, 0, 0.4), "tenda": Vector3(1.05, 0, 0.35)}[lugar]
	if etapa in [CASA, AVISO]:
		return Vector3.INF  # procurar é a graça
	return {"casa": LOURDES, "agencia": CELIA, "tenda": ALMOFADA}[lugar]


const LOURDES := Vector3(-1.5, 0.0, 1.45)
const CELIA := Vector3(1.9, 0.0, 1.9)
const ALMOFADA := Vector3(0, 0.45, 1.45)
const CRACHA := Vector3(0.9, 0.05, -108.6)
var _largou := false
var tenda_vista := false
var ouviu_bar := false


func pontos(lugar: String) -> Array:
	var l: Array = []
	match lugar:
		"rua":
			l = [
				{"id": "p_casa", "pos": h.rua.portas["sobrados"], "texto": "Entrar na casa", "acao": h.entrar.bind("casa"), "alto": 1.7},
				{"id": "p_agencia", "pos": h.rua.portas["cambio"], "texto": "Entrar na agência", "acao": _porta_agencia, "alto": 1.7},
				{"id": "p_tenda", "pos": h.rua.portas["tenda"], "texto": "Entrar na tenda", "acao": h.entrar.bind("tenda"), "alto": 1.7},
				{"id": "tiao", "boneco": "tiao", "sentado": true, "vira": Vector3(-1, 0, 0), "pos": Vector3(6.95, 0.12, -107.0), "texto": "Falar com o Tião", "acao": _tiao, "alto": 1.5, "raio": 2.0},
				{"id": "rodgers", "boneco": "rodgers", "vira": Vector3(-0.55, 0, 1), "pos": Quadra3D.CRIADOR, "texto": "Pedir uma dica ao Rodgers" if conhece_rodgers else "Falar com o homem de mochila", "acao": _rodgers, "ao_lado": Quadra3D.CRIADOR + Vector3(0.45, 0, 1.5), "alto": 1.95, "raio": 1.8},
				_olhar(Vector3(3.3, 0.9, -90.3), "Olhar o sedã prata", ["O carro do Rodgers. Ele podia inventar qualquer carro para este mundo. Trouxe o dele.", "Placa parece pouca coisa. Junte com nome e endereço, e já dá para seguir alguém."]),
				_papel("folheto", Vector3(-5.9, 0.18, -112.5), "Ver o folheto"),
				_papel("cartaz", Vector3(-5.24, 1.15, -120.2), "Ler o cartaz"),
				_olhar(Vector3(5.4, 0.3, -114.0), "Revirar a lixeira", ["Guarda-chuva quebrado, copo de café... e um extrato de alguém, inteirinho.", "Papel com dado pessoal se pica antes de jogar fora. Ninguém aprende."]),
				{"id": "orelhao", "pos": Vector3(-5.2, 1.2, -104.5), "texto": "Usar o orelhão", "acao": _orelhao, "alto": 0.9, "raio": 1.3},
				_olhar(Vector3(-6.0, 1.2, -139.0), "Ler as manchetes", ["\"PREVIDÊNCIA NEGA VAZAMENTO: 'está tudo sob controle'\".", "Negar é rápido. Avisar as pessoas é que demora."]),
				_olhar(Vector3(5.45, 0.9, -119.6), "Olhar a caixa de correio", ["Uma carta de banco presa na abertura. Pela janelinha dá para ler nome, endereço e metade do CPF.", "Empurro para dentro. Curioso já tem demais nesta cidade."]),
				_olhar(Vector3(5.35, 0.4, -97.0), "Olhar o hidrante", ["Vazamento zero. Podia dar aula na agência."]),
				_olhar(h.rua.ponto(111.5, -7.0, 0.3), "Olhar o bar", ["Bar Noir. Mesa de ferro, conversa alta e fofoca de graça. A melhor fonte da cidade."]),
				{"id": "bar", "pos": Vector3(-6.3, 0.9, -108.6), "foco": h._bar["Seu Nestor"], "texto": "Falar com o pessoal do bar", "acao": _no_bar, "ao_lado": Vector3(-5.55, 0, -108.5), "alto": 0.9, "raio": 1.7},
				_olhar(Vector3(-2.2, 1.0, -125.5), "Olhar o ligeirinho", ["Inter 2. Dá a volta na cidade inteira e ainda para na minha rua.", "O cartão do ônibus sabe onde eu subi, onde desci e a que horas. Dado pessoal também anda de ligeirinho."]),
				{"id": "gato_preto", "bicho": "gato_preto", "pos": Vector3(-6.55, 0.4, -148.7), "texto": "Chamar o gato", "acao": _gato, "alto": 0.5, "raio": 1.5, "peso": 0.4},
				_olhar(Vector3(-6.6, 0.9, -113.7), "Olhar o gato na mesa", ["Um gato laranja, dono da mesa três. O garçom já desistiu de cobrar."]),
			]
			if not caramelo:
				l.append({"id": "caramelo", "bicho": "caramelo", "pos": Vector3(-5.6, 0.4, -109.6), "texto": "Fazer carinho", "acao": _fazer_carinho, "alto": 0.5, "raio": 1.6, "peso": 0.2})
			if _largou and not pistas.has("cracha"):
				l.append(_papel("cracha", CRACHA, "Pegar o crachá"))
		"casa":
			l = [
				{"id": "sai", "pos": Vector3(-4.5, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.0},
				{"id": "lourdes", "boneco": "lourdes", "sentado": true, "pos": LOURDES, "texto": "Falar com a Dona Lourdes", "acao": _lourdes, "ao_lado": Vector3(-2.75, 0, 2.1), "alto": 1.75, "raio": 1.9},
			]
			if etapa >= CASA:
				l += [
					_papel("bloco", Vector3(0.5, 0.66, 1.6), "Ler o bilhete"),
					_papel("boleto", Vector3(4.6, 1.42, 0.65), "Ver o comprovante"),
					_papel("extrato", Vector3(1.65, 1.0, 0.62), "Ver o extrato"),
					{"id": "foto", "img": "porta_retrato", "pos": Vector3(2.65, 1.42, 0.62), "texto": "Ver o porta-retrato", "acao": _foto, "item": true},
					{"id": "remedio", "img": "remedio", "pos": Vector3(-0.35, 0.66, 1.62), "texto": "Ver a caixa de remédio", "acao": _remedio, "item": true},
				]
		"agencia":
			l = [
				{"id": "sai", "pos": Vector3(5.2, 0, 0.3), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.0},
				{"id": "celia", "boneco": "celia", "pos": Vector3(1.9, 0.3, 0.75), "texto": "Falar com a atendente", "acao": _celia, "ao_lado": Vector3(0.9, 0, 2.3), "alto": 2.0, "raio": 2.4},
				_papel("mural", Vector3(-1.5, 1.45, 0.12), "Ler o mural"),
			]
			if etapa >= AVISO:
				l += [
					_papel("rascunho", Vector3(4.2, 1.35, 0.68), "Ver a folha na impressora"),
					_papel("postit", Vector3(0.72, 1.42, 1.76), "Ler o bilhete no monitor"),
				]
			l += [
				_olhar(Vector3(-5.3, 1.0, 1.25), "Usar o totem", ["Senha P-1.043. Estão chamando a 12.", "Vou direto ao balcão. Privilégio de quem tem cabelo branco."]),
				_olhar(Vector3(3.6, 0.3, 1.8), "Olhar a lixeira", ["Copos descartáveis e um manual de proteção de dados. Ainda no plástico."]),
			]
		"tenda":
			l = [
				{"id": "sai", "pos": Vector3(1.05, 0, 0.25), "texto": "Sair para a rua", "acao": h.entrar.bind("rua"), "alto": 2.0, "raio": 1.2},
				{"id": "pensar", "pos": ALMOFADA, "texto": "Sentar e pensar no caso", "acao": _pensar, "alto": 0.5, "raio": 1.6},
				{"id": "computador", "pos": Vector3(2.3, 1.0, 0.95), "texto": "Mexer no computador", "acao": _computador, "alto": 0.75},
				_olhar(Vector3(0, 0.74, 2.75), "Olhar a bola de cristal", ["Só vejo um velho de cachecol. De cabeça para baixo.", "Ela dizia que a bola não mostra o futuro. Mostra quem está olhando."]),
				_olhar(Vector3(-0.95, 1.6, 0.1), "Olhar o retrato", ["Zaíra. Tirei esta foto no dia em que ela acertou o meu horóscopo e errou o bolo.", "Desculpe a demora. Eu passo na porta toda semana. Entrar é que é difícil."]),
				_olhar(Vector3(-2.5, 0.75, 0.85), "Ouvir o radinho", ["A fita que ela gravou. Um mantra para ter cuidado com a inteligência artificial.", "Na época, todo mundo riu. Hoje a máquina escreve, fala e até imita a voz da gente.", "Eu nunca troquei a pilha deste rádio. Prefiro não pensar nisso."]),
				_olhar(Vector3(-3.0, 0.8, 0.8), "Ver os livros", ["O caderno de consultas dela. Todas as páginas de nomes foram arrancadas.", "\"Segredo de cliente não é herança\", ela dizia. Entendia mais de LGPD que muita empresa."]),
				_olhar(Vector3(-2.95, 0.6, 2.4), "Ver a cadeira coberta", ["A cadeira dos clientes. Cobri eu mesmo, no dia seguinte."]),
				_olhar(Vector3(1.5, 0.05, 3.1), "Ver a carta no chão", ["O Eremita. Um velho sozinho com uma lanterna.", "Muito engraçado, Zaíra."]),
			]
	return l


## Computador da Zaíra, ligado desde sempre.
func _computador() -> void:
	await _falar([["Detetive", "Eu pago a conta de luz deste lugar até hoje. Nunca tive coragem de desligar."]])
	var c := Computador.new()
	h.add_child(c)
	c.abrir()
	await c.fechou


func _pensar() -> void:
	var completo: bool = await h.pensar()
	if completo and etapa == PENSAR:
		Jogo.liberar()
		await h.aparicao(true)
		await _falar([
			["Narrador", "Cheiro de canela e de vela apagada."],
			["Zaíra", "Viu? As cartas nunca adivinharam nada. Era só juntar as pontas."],
			["Detetive", "Senta comigo mais um pouco."],
			["Zaíra", "Vai, velho. A sopa da Lourdes está esfriando."],
		])
		await h.aparicao(false)
		Jogo.bloquear()
	await h.acordar()
	if completo and etapa == PENSAR:
		_avancar(CONTAR)
		await _falar([["Detetive", "Agora eu tenho a história inteira. Falta contar para quem mais precisa ouvir."]])


func _examinar(id: String) -> void:
	await h.examinar(id)
	if etapa == CASA and _tem(CASA) == 3:
		_avancar(AGENCIA)
		await _falar([
			["Detetive", "O homem não adivinhou nada. Ele já tinha os dados na mão quando discou."],
			["Detetive", "Quem guarda CPF, benefício e conta dela no mesmo lugar? A Previdência. Vou até a agência, no fim da quadra."],
		])
	elif etapa == AVISO and _tem(AVISO) == 2:
		_avancar(VOLTAR)
		await _falar([
			["Detetive", "Um acesso que todo mundo usa. Um vazamento que ninguém contou."],
			["Célia", "Eu escrevi esse aviso. Mandaram esperar. Eu esperei... e não devia."],
			["Detetive", "Guarde essa folha, moça. Ela vai precisar falar por muita gente. Preciso contar isso à Dona Lourdes."],
		])
	elif id == "cracha" and etapa == VOLTAR:
		_avancar(PENSAR)
		await _falar([
			["Detetive", "conveniado07. O acesso do bilhete, a empresa do boleto. Tenho todas as peças e nenhuma imagem."],
			["Detetive", "Quando é assim, só tem um lugar onde eu consigo pensar. No fim da rua, depois da banca. A tenda da Zaíra."],
		])


# ---------------------------------------------------------------- cenas

func abertura() -> void:
	await _falar([
		["Narrador", "Nova Aurora, sete da noite. Chuva."],
		["Detetive", "Eu conheço esta rua. Aprendi a andar de bicicleta nesta calçada. Caí ali, ali e ali também."],
		["Detetive", "A Dona Lourdes me ligou chorando. Em quarenta anos, eu nunca ouvi essa mulher chorar."],
	])
	h.hud.objetivo(objetivo())


func entrou(lugar: String) -> void:
	if lugar == "rua" and etapa == VOLTAR and not _largou:
		h.por_capuz(109.0, 0.9)
	if lugar == "tenda" and not tenda_vista:
		tenda_vista = true
		if Jogo.musica_ligada:
			Jogo.aviso("Tocando agora: o mantra da Zaíra", Color(0.82, 0.62, 1.0))
		await _falar([
			["Narrador", "Zaíra, tarô. Metade do letreiro ainda acende."],
			["Detetive", "Ela lia a vida de todo mundo nas cartas. Menos a nossa."],
			["Detetive", "Quando ela morreu, a gente já nem era mais casado. Ninguém avisa que dói do mesmo jeito."],
			["Detetive", "Aqui eu ainda consigo pensar. Deve ser o silêncio. Ou ela."],
		])


func capuz_viu() -> void:
	_largou = true
	h.refazer_pontos()
	h.hud.objetivo(objetivo())
	Jogo.som("erro", -6.0)
	h._foco = h._capuz.get("fig")
	await _falar([
		["Sujeito de capuz", "Opa... sujou!"],
		["Detetive", "Ei! Você aí! ...Corre, corre. Quando eu tinha a sua idade, eu te pegava."],
		["Detetive", "Espera. Ele deixou cair alguma coisa."],
	])
	h._foco = null


func _orelhao() -> void:
	await _falar([["Detetive", "Achei uma ficha no fundo do bolso. A última."]])
	Jogo.som("telefone", -4.0)
	await _falar([
		["Voz no telefone", "Parabéns! O senhor foi sorteado! Para receber o prêmio, confirme o seu CPF e a data de nascimento..."],
		["Detetive", "Confirme a senhora o seu, que eu anoto."],
		["Voz no telefone", "...tu, tu, tu, tu."],
		["Detetive", "Quem ligou é que tem que provar quem é. Isso vale até para orelhão."],
	])


func _porta_agencia() -> void:
	if etapa < AGENCIA:
		await _falar([["Detetive", "Agência da Previdência. Antes preciso saber o que perguntar. Primeiro, a Dona Lourdes."]])
		return
	h.entrar("agencia")


func _gato() -> void:
	Jogo.som("miado", -4.0)
	await _falar([
		["Detetive", "O gato da Zaíra. Toda noite ele se senta aqui e olha para a porta."],
		["Detetive", "Alguém precisava contar para ele. Eu nunca tive coragem."],
	])


func _no_bar() -> void:
	if ouviu_bar:
		await _falar([["Seu Nestor", "Achou o homem do telefone? Se achar, manda ele vir aqui pagar uma rodada!"]])
		return
	await _falar([
		["Seu Nestor", "Detetive! Puxa uma cadeira! A gente está falando justamente de telefone."],
		["Beto", "Ligou um sujeito da \"Previdência\" para a minha mãe. Ela desligou na cara dele. Eu que ensinei."],
		["Detetive", "Ensinou o quê?"],
		["Beto", "Desliga e liga você, no número oficial. Nunca no número que ele der."],
		["Ivone", "Ih, eu dou meu CPF em tudo que é lugar. Farmácia, loja, sorteio..."],
		["Detetive", "Pergunte antes para que serve. Se não souberem responder, guarde o número com a senhora."],
		["Seu Nestor", "Eu só dou o meu para o garçom. É fiado!"],
	])
	ouviu_bar = true


## O criador do jogo, na calçada. Conta para onde ir e o que ainda falta achar.
func _rodgers() -> void:
	if not conhece_rodgers:
		conhece_rodgers = true
		h.apresenta = true
		await _falar([["Detetive", "Esse é o Rodgers. Mestre em computação e criador do nosso mundo!"]])
		h.apresenta = false
		await _falar([
			["Rodgers", "Boa noite, detetive! Fui eu que fiz esta rua. A chuva também. Desculpa."],
			["Detetive", "Então foi você que me deu este joelho."],
			["Rodgers", "O joelho veio com a experiência! Eu estudo grafos de conhecimento: ligar um dado no outro até a história aparecer."],
			["Detetive", "Eu faço isso com barbante há quarenta anos."],
			["Rodgers", "Por isso eu escolhi você. Se travar no caso, passa aqui que eu dou uma dica."],
		])
		for p in h.pontos:
			if p["id"] == "rodgers":
				p["texto"] = "Pedir uma dica ao Rodgers"
	var falas := [["Rodgers", dica()]]
	var extra := dica_extra()
	if extra != "":
		falas.append(["Rodgers", extra])
	await _falar(falas)


func dica() -> String:
	match etapa:
		CHEGAR:
			return "Comece pela Dona Lourdes, no sobrado verde do lado esquerdo. Antes de olhar papel, escute a pessoa."
		CASA:
			for d in [["bloco", "Na casa dela tem um bilhete perto do telefone. Repare no que o homem já sabia antes de ligar."], ["boleto", "Procure o comprovante do boleto na casa. O nome de quem recebeu conta mais que o valor."], ["extrato", "Falta o extrato do benefício, lá na casa. Procure um desconto que ela não pediu."]]:
				if not pistas.has(d[0]):
					return d[1]
		AGENCIA:
			return "Vá à agência da Previdência, do lado direito, lá na frente. Pergunte de onde saíram os dados."
		PERMISSAO:
			return "A atendente fez certo! O dado é da Dona Lourdes, então quem autoriza é ela. Volte ao sobrado."
		ENTREGAR:
			return "Você já tem a autorização. Leve à atendente, na agência."
		AVISO:
			if not pistas.has("rascunho"):
				return "Tem uma folha esquecida na impressora da agência. Leia até a última linha."
			return "Olhe o monitor da agência. Senha colada na tela sempre conta uma história."
		VOLTAR:
			if _largou:
				return "Ele deixou cair alguma coisa no meio da rua, perto do bar. Corre lá!"
			return "Volte à casa da Dona Lourdes. E fique de olho na rua: tem alguém de olho em você."
		PENSAR:
			return "Vá à tenda da Zaíra, no fim da rua, e sente na almofada. Cada prova é um ponto, cada ligação é uma linha. Isso é um grafo!"
		CONTAR:
			return "Você já sabe de tudo. Agora conte à Dona Lourdes: quem teve o dado vazado tem direito de saber."
	return "Caso resolvido! Agora conte para alguém da sua família como esse golpe funciona."


## Pistas da rua e da agência que não travam a história, mas completam o caderno.
func dica_extra() -> String:
	var faltam := []
	for d in [["folheto", "E de bônus: tem um folheto molhado na calçada do bar."], ["cartaz", "E de bônus: leia a vaga de emprego colada perto da estação-tubo."], ["tiao", "E de bônus: converse com o Tião, no banco do lado direito. Aconteceu algo com a tia dele."], ["mural", "E de bônus: leia o mural da agência. Pouca gente lê."]]:
		if not pistas.has(d[0]) and (d[0] != "mural" or etapa >= AGENCIA):
			faltam.append(d[1])
	return faltam[0] if not faltam.is_empty() else ""


func _tiao() -> void:
	if pistas.has("tiao"):
		await _falar([["Tião", "Já falei para a minha tia: desliga e liga você, no número oficial."]])
		return
	await _falar([
		["Tião", "O senhor é o detetive, né? Filho de criação da Dona Lourdes."],
		["Detetive", "Depende. Ela falou bem ou mal de mim?"],
		["Tião", "Ligaram para a minha tia também. Mesma voz, mesma conversa: revisão, taxa, tem que ser hoje."],
		["Tião", "E sabiam o nome completo dela, a data de nascimento... Ela mora na outra ponta da cidade. Como é que pode?"],
		["Detetive", "Duas senhoras, dois bairros, a mesma ligação. Isso não é azar. É lista."],
	])
	h.achou("tiao", "Conversa com o Tião", "A tia dele recebeu a mesma ligação, com os dados dela na ponta da língua. Não é um caso isolado: alguém tem uma lista.")


func _foto() -> void:
	await h.com_imagem("foto", [
		["Detetive", "Ela guardou esta foto..."],
		["Narrador", "Eu tinha oito anos quando fiquei sozinho. A vizinha do sobrado verde abriu o portão e disse: \"entra, a sopa está quente\"."],
		["Narrador", "O cachecol vermelho foi ela quem fez, naquele inverno. Já remendou onze vezes."],
	])
	h.achou("foto", "Porta-retrato", "Eu e a Dona Lourdes. Ela me criou sem dever nada a ninguém. Este caso não é só trabalho.")


func _remedio() -> void:
	await _falar([
		["Detetive", "Remédio do coração. Caixa vazia. Acabou faz três dias."],
		["Detetive", "O dinheiro do boleto era o dinheiro disto aqui. Amanhã cedo eu mesmo passo na farmácia."],
	])
	h.achou("remedio", "Caixa de remédio vazia", "O golpe levou o dinheiro do remédio do coração. Dado vazado não é só número: é gente.")


func _lourdes() -> void:
	match etapa:
		CHEGAR:
			await _falar([
				["Dona Lourdes", "Você veio... Tira esse casaco molhado, menino, vai pegar friagem."],
				["Detetive", "Tenho sessenta anos, Dona Lourdes."],
				["Dona Lourdes", "Para mim você tem oito."],
				["Dona Lourdes", "Me ligaram da Previdência. Um moço tão educado. Disse que eu tinha uma revisão para receber, era só pagar a taxa."],
				["Dona Lourdes", "Eu paguei. Era o dinheiro do remédio. Depois ninguém mais atendeu."],
				["Dona Lourdes", "Eu fui uma burra, não fui?"],
				["Detetive", "A senhora não foi burra. Foi enganada por gente que treina para isso. Deixa eu dar uma olhada pela casa."],
			])
			_avancar(CASA)
		CASA:
			await _falar([["Dona Lourdes", "Fique à vontade, a casa é sua. O bilhete ficou perto do telefone. Os papéis eu larguei por aí..."]])
		PERMISSAO:
			await _falar([
				["Detetive", "A moça da agência só mostra o seu cadastro com a sua autorização. Por escrito."],
				["Dona Lourdes", "Que enjoada!"],
				["Detetive", "Não. Desta vez ela está certa. O dado é seu, quem decide é a senhora. Se tivessem feito isso antes, eu não estaria aqui."],
				["Dona Lourdes", "Então me dá essa caneta. Autorizo... o meu menino... a ver o meu cadastro... só para este assunto. Pronto."],
				["Detetive", "\"Só para este assunto\". A senhora entende mais da lei que muito doutor."],
			])
			_avancar(ENTREGAR)
		CONTAR:
			await _final()
		_:
			await _falar([["Dona Lourdes", "Vai com cuidado, menino. E come alguma coisa!"]])


func _celia() -> void:
	match etapa:
		AGENCIA:
			await _falar([
				["Célia", "Boa noite. Seu documento, por favor."],
				["Detetive", "Quero saber quem andou olhando o cadastro da Dona Maria de Lourdes."],
				["Célia", "O senhor é parente?"],
				["Detetive", "Sou... é complicado."],
				["Célia", "Então não posso abrir. São dados pessoais dela. Preciso de uma autorização por escrito, dizendo para que é."],
				["Detetive", "Hum. Finalmente alguém nesta cidade que faz a pergunta certa."],
			])
			_avancar(PERMISSAO)
		PERMISSAO:
			await _falar([["Célia", "Com a autorização dela eu mostro o histórico. Sem, não mostro nem para o prefeito."]])
		ENTREGAR:
			await _falar([
				["Célia", "Autorização assinada, com a finalidade. Perfeito. Vamos ver o histórico..."],
				["Célia", "Estranho. Alguém consultou o cadastro dela há quatro meses. Às três da manhã."],
				["Detetive", "Às três da manhã a agência está fechada."],
				["Célia", "Foi um acesso de fora, de empresa conveniada. O dela e o de... meu Deus. De milhares."],
				["Detetive", "E vocês sabiam?"],
				["Célia", "Eu... preciso atender o telefone. O senhor pode esperar por aí. Perto da impressora, talvez."],
			])
			_avancar(AVISO)
		AVISO:
			await _falar([["Célia", "Eu não posso falar. Mas ninguém me proibiu de deixar o senhor olhar em volta."]])
		_:
			await _falar([["Célia", "Diga à Dona Lourdes que eu sinto muito. De verdade."]])


func _final() -> void:
	await _falar([["Dona Lourdes", "E então? Descobriu alguma coisa?"]])
	await _pergunta("Dona Lourdes", "Como aquele homem sabia tudo de mim?",
		["A senhora contou sem perceber, no telefone.", "Usaram uma senha do convênio para olhar o seu cadastro.", "Ele deu sorte e adivinhou."], 1,
		["Não. O bilhete diz que ele já sabia antes de ela falar.", "", "CPF, benefício e banco? Ninguém tem tanta sorte."])
	await _pergunta("Dona Lourdes", "Mas a agência sabia disso?",
		["Sabia, e devia ter avisado a senhora.", "Não sabia de nada, coitados.", "Sabia, mas não tinha obrigação de avisar."], 0,
		["", "O rascunho na impressora diz outra coisa.", "Tinha, sim. Se avisassem, ela teria desconfiado da ligação."])
	await _pergunta("Dona Lourdes", "E agora, o que eu faço?",
		["Nada. O dinheiro já foi mesmo.", "Liga de volta para o moço e pede o dinheiro.", "Avisamos o banco, contestamos o empréstimo e fazemos o B.O."], 2,
		["Desistir, não. Quanto antes avisar, maior a chance de resolver.", "Ligar para golpista? Ele cobra outra taxa.", ""])
	await _falar([
		["Detetive", "Hoje mesmo: banco e boletim. Amanhã cedo, bloqueamos novos empréstimos pelo canal oficial e pedimos por escrito quem viu os seus dados."],
		["Dona Lourdes", "Então a culpa não foi minha?"],
		["Detetive", "Não, senhora. A senhora confiou. Quem tinha que cuidar dos seus dados é que não cuidou."],
		["Dona Lourdes", "...Senta, menino. A sopa está quente."],
		["Narrador", "Pela primeira vez naquela noite, ela sorriu."],
		["Detetive", "Só que o dinheiro foi para algum lugar. E esse lugar tem uma conta, num banco, aqui em Nova Aurora."],
	])
	_avancar(FIM)
	h._salvar()
	h.jogando = false
	Jogo.som("vitoria")
	h.janela("O QUE É REAL NESTA HISTÓRIA", REAL, [["Continuar", encerrar]], 11)


func encerrar() -> void:
	h.fechar_janela()
	Jogo.som("blip")
	var minutos := maxi(1, roundi(h.tempo / 60.0))
	h.janela("FIM DA FASE 1", "Pistas encontradas: %d de %d\n%s\n\nO dinheiro foi para algum lugar. Na Fase 2, você vai atrás dele." % [pistas.size(), TOTAL, "Você achou tudo. A Dona Lourdes ficaria orgulhosa." if pistas.size() == TOTAL else "Ainda ficou coisa para achar na casa, na rua ou na agência."], [
		["Seguir o dinheiro: Fase 2", func(): h.trocar_fase(2)],
		["Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn")],
		["Jogar de novo", func(): Jogo.ir("res://cenas/Historia.tscn")]])
