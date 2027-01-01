class_name Fase6
extends Fase
## Fase 6 do Modo História, o final: "A última ficha". A tenda reaparece dentro
## da estufa, os amigos confessam, o detetive sobe a torre, recusa a oferta mais
## difícil da vida dele, avisa as vítimas do jeito certo e usa uma ficha de
## orelhão. Tudo aqui é inventado; o que é real está em REAL, com as fontes.

enum {ACHAR, ESCALA, COMPUTADOR, FICHA, PENSAR, SUBIR, TORRE, DESLIGAR, AVISO, LIGAR, LUZ, FIM}

const TOTAL := 14
const HERANCA := {
	"boleto": ["Fase 1: o comprovante", "O dinheiro da Dona Lourdes foi para a NA Cobranças."],
	"recibo": ["Fase 2: o recibo", "Alguém vendeu uma senha emprestada. O acesso terminava em 07."],
	"gravacao": ["Fase 3: o \"sim\" colado", "Os robôs cortavam uma palavra e colavam em outra conversa."],
	"disco": ["Fase 4: o disco VOZES 3", "Quatorze mil vozes vendidas como obra de arte."],
	"termo": ["Fase 5: o termo da Zaíra", "Sim para ouvir no museu. Não para copiar, vender ou imitar."],
	"acessos": ["Fase 5: o registro em papel", "visitante07 copiou trezentas vozes de madrugada."],
	"cracha_torre": ["Fase 5: o crachá da torre", "Segunda-feira, seis da manhã. Entregar para V."],
}

const PAPEIS := {
	"escala": {
		"titulo": "ESCALA DA TENDA",
		"cor": Color(0.98, 0.95, 0.86),
		"linhas": ["Segunda: Nestor e Tião carregam. Cuidado com a bola!", "Quarta: Ivone troca a pilha do radinho", "Motivo: para ele nunca achar a porta fechada", "Domingo: Lourdes confere se ele comeu"],
		"certa": 2,
		"erradas": {0: "Nestor e Tião. Por isso os dois vivem com dor nas costas na terça.", 1: "A pilha. Eu achava que era milagre. Era a Ivone.", 3: "Eu disse para ela que tinha comido. Ela não acreditou em nenhum domingo."},
		"nota": ["A escala da tenda", "A mão que move a tenda são quatro: Nestor, Tião, Ivone e Lourdes. Foi um pedido da Zaíra."],
	},
	"ficha": {
		"titulo": "ENVELOPE ROXO",
		"cor": Color(0.94, 0.88, 1.0),
		"linhas": ["Para o velho teimoso", "Dentro vai uma ficha de orelhão, a última", "Use quando não souber mais o que é verdade", "P.S.: o bolo queimou porque eu estava olhando para você"],
		"certa": 2,
		"erradas": {0: "Sou eu. Ninguém mais atende por esse nome.", 1: "Ficha de telefone. Nem eu tinha mais. Mas para quando?", 3: "Ah, Zaíra."},
		"nota": ["A última ficha", "Ela deixou uma ficha de orelhão. Para usar quando eu não souber mais o que é verdade."],
	},
	"baile": {
		"titulo": "FOTO DO BAILE · A LOURDES TIROU",
		"cor": Color(0.96, 0.96, 0.94),
		"linhas": ["21h02, diz o relógio da parede", "No palco, o Norberto atende um lance por telefone", "Atrás do vaso, a Violeta fala ao celular", "Na frente, o dedo da Lourdes"],
		"certa": 2,
		"erradas": {0: "Guarde a hora. Agora procure quem estava ao telefone nela.", 1: "O comprador misterioso, \"de fora\". Ligando de onde?", 3: "O dedo dela aparece em todas. É a assinatura."},
		"nota": ["A foto do baile", "Na mesma hora do lance \"de fora\", a Violeta estava ao telefone, atrás do vaso. O comprador sem nome estava no salão. V. é a Violeta."],
	},
	"planos": {
		"titulo": "ETERNA · PLANOS",
		"cor": Color(0.96, 0.90, 1.0),
		"linhas": ["Plano Saudade: cinco minutos por dia", "Plano Presença: ela liga para você", "Se atrasar o pagamento, ela para de responder", "Primeira conversa grátis"],
		"certa": 2,
		"erradas": {0: "Saudade com relógio. Mas tem coisa pior.", 1: "Ela liga. Foi o que fez ontem.", 3: "A primeira é grátis. Como tudo o que prende."},
		"nota": ["Os planos da Eterna", "Quem atrasa a mensalidade perde a pessoa de novo. Não é consolo. É cobrança em cima do luto."],
	},
	"servidor": {
		"titulo": "ETERNA · PAINEL",
		"cor": Color(0.82, 0.96, 0.88),
		"linhas": ["Vozes guardadas: 14.300", "Clientes esperando: 212", "Autorizações para este uso: 0", "Temperatura da sala: ótima"],
		"certa": 2,
		"erradas": {0: "Quatorze mil da central e trezentas do museu. E quantas deixaram?", 1: "Duzentas e doze pessoas com saudade. Elas também são vítimas.", 3: "Para as máquinas, conforto."},
		"nota": ["O painel", "Quatorze mil e trezentas vozes. Nenhuma autorização. Zero."],
	},
}

const REAL := "ACONTECEU DE VERDADE\n• Quando um incidente com dados pode causar risco ou dano relevante, a empresa responsável tem que avisar a ANPD e as pessoas atingidas. O prazo é de três dias úteis (Resolução 15/2024).\n• O aviso deve dizer, em linguagem simples, que dados vazaram, quais são os riscos e o que a pessoa pode fazer.\n• A voz de quem morreu não fica sem defesa: pelo Código Civil (artigo 20), a família pode pedir na Justiça que parem de usar.\n\nÉ INVENÇÃO DO JOGO\nA torre, a Eterna, a tenda e todas as pessoas. Menos a saudade.\nFontes: ANPD (Resolução 15/2024), Teletime (26/4/2024), Mattos Filho e Código Civil."

const QUADRO := {
	"centros": {
		"senha": ["A senha 07", 92, 196, Color(1.0, 0.82, 0.4)],
		"golpe": ["O golpe", 128, 94, Color(0.95, 0.45, 0.45)],
		"robos": ["Os robôs", 246, 72, Color(0.45, 0.95, 1.0)],
		"baile": ["O baile", 394, 72, Color(1.0, 0.86, 0.5)],
		"museu": ["O museu", 512, 94, Color(0.55, 0.80, 1.0)],
		"v": ["Violeta", 548, 196, Color(0.82, 0.55, 1.0)],
	},
	"ligacoes": {
		"recibo": ["Recibo", "senha", "vendeu", "Começou aqui. Uma senha para todo mundo é uma senha para qualquer um."],
		"boleto": ["Boleto", "golpe", "prova do", "A Dona Lourdes pagou. E me chamou. Foi o erro deles."],
		"gravacao": ["O \"sim\"", "robos", "colado pelos", "Um robô aprendeu que dava para cortar e colar gente."],
		"disco": ["O disco", "baile", "vendido no", "Quatorze mil vozes com etiqueta de coro."],
		"termo": ["Termo", "museu", "guardado no", "Sim para uma coisa. Não para as outras. Com estrela."],
		"acessos": ["Registro", "museu", "copiou o", "visitante07. A senha é a mesma para todo mundo, ela disse."],
		"baile": ["Foto", "v", "mostra a", "Atrás do vaso. O comprador \"de fora\" estava a dez metros de mim."],
		"cracha_torre": ["Crachá", "v", "entrega para", "V. Nem se deu ao trabalho de inventar outra letra."],
	},
	"volta": {
		"recibo": Vector2(-54, 28), "boleto": Vector2(-44, -40), "gravacao": Vector2(0, -50), "disco": Vector2(0, -50), "termo": Vector2(-20, -52), "acessos": Vector2(42, -46),
		"baile": Vector2(58, -28), "cracha_torre": Vector2(64, 18),
	},
	"caminho": [
		["senha", "golpe", "abriu a porta do", ["recibo", "boleto"]],
		["golpe", "robos", "cresceu com", ["gravacao"]],
		["robos", "baile", "foram vendidos no", ["disco"]],
		["baile", "museu", "juntou-se ao", ["termo", "acessos"]],
		["museu", "v", "enganado pela", ["baile", "cracha_torre"]],
	],
	"rotulos": {0: Vector2(34, 4), 4: Vector2(-34, 4)},
	"conclusao": "Cinco casos, um caminho só: da senha emprestada até a Violeta.",
}

## [mentira, prova certa, o que vem depois]
const MENTIRAS := [
	["Comprador? Eu nem dei lance naquele baile.", "baile", [["Detetive", "Vinte e uma e dois. O Norberto atende o telefone no palco. E a senhora está atrás do vaso, ao telefone."], ["Dona Lourdes", "Fui eu que tirei! Esse dedo é meu!"], ["Violeta", "Que foto horrorosa."]]],
	["O museu me deu as vozes. Foi uma parceria.", "termo", [["Detetive", "\"Não autorizo copiar, vender ou imitar.\" Assinado com uma estrela."], ["Irene", "E o nosso \"não\" tinha três carimbos."], ["Violeta", "Burocracia..."]]],
	["Eu só quero consolar quem está de luto.", "planos", [["Detetive", "\"Se atrasar o pagamento, ela para de responder.\" Isso não é consolo. É enterrar a mesma pessoa todo mês."], ["Violeta", "É um modelo de negócio."], ["Delegada Helena", "É. Vou anotar com essas palavras."]]],
]
const NOMES := {
	"baile": "Foto do baile", "termo": "Termo da Zaíra", "planos": "Planos da Eterna", "servidor": "Painel: 0 autorizações", "acessos": "Registro em papel", "disco": "O disco VOZES 3",
}
const ERROS := {
	"baile": "A foto mostra onde ela estava. A mentira agora é outra.", "termo": "O termo fala do que a Zaíra deixou. Não responde a isso.", "planos": "O folheto mostra como ela cobra. Guarde para quando ela falar de bondade.",
	"servidor": "Zero autorizações. Verdade. Mas tem prova melhor para essa frase.", "acessos": "O registro mostra o 07. Ela vai dizer que a senha é de todos.", "disco": "O disco é passado. Ela já lavou as mãos dele.",
}

const TERMINAL := {
	"titulo": "ETERNA · DESLIGAMENTO SEGURO",
	"meta": "Objetivo: parar a máquina, guardar as provas e proteger as 14.300 pessoas. Com a delegada do lado.",
	"certas": [
		["TIRAR A MÁQUINA DA INTERNET", "Pronto. Ela não liga para mais ninguém."],
		["CANCELAR TODOS OS ACESSOS 07", "Agora ninguém entra pela porta que era de todos."],
		["COPIAR AS PROVAS COM A DELEGADA", "A Helena conferiu e lacrou. Assim a prova vale."],
		["DEVOLVER AS 300 VOZES AO MUSEU", "De volta para a parede de onde nunca deviam ter saído."],
		["LACRAR O RESTO ATÉ O JUIZ DECIDIR", "Lacrado. Agora é executar."],
	],
	"iscas": [
		["APAGAR TUDO AGORA MESMO", "Apagar parece limpo. Mas some a prova, e ela sai pela porta da frente."],
		["LEVAR A VOZ DA ZAÍRA PARA CASA", "...Não. Se eu levo, sou mais um que copiou."],
		["PUBLICAR A LISTA DAS VÍTIMAS", "Avisar, sim. Expor, não. São coisas opostas."],
	],
}

const CARTA := {
	"para": "14.300 pessoas, uma por uma",
	"assunto": "Aviso importante sobre a sua voz e os seus dados",
	"texto": "A Previdência e o museu assinam, a ANPD recebe uma cópia, e eu ajudo a escrever. Tem que ser claro. A minha avó imaginária tem que entender.",
	"chamada": "O QUE ENTRA NO AVISO? Marque só o que ajuda a pessoa",
	"dica": "Aviso bom diz a verdade, sem susto e sem enrolar.",
	"botao": "Enviar o aviso",
	"enviado": "Enviado. Quatorze mil e trezentos envelopes, cada um com um nome só.",
	"anexos": [
		["O que aconteceu, em palavras simples", true, "Falta contar o que aconteceu. É o começo de qualquer aviso honesto."],
		["\"Não foi nada grave, fique tranquilo\"", false, "Isso não é aviso, é tapinha nas costas. A pessoa precisa saber a verdade."],
		["Quais dados saíram: nome, benefício, voz", true, "Falta dizer quais dados. Sem isso ninguém sabe do que se proteger."],
		["Um link para confirmar a senha", false, "Link pedindo senha é o que o golpista manda. Aviso sério nunca pede."],
		["O risco: alguém ligar imitando a sua voz", true, "Falta o risco. Foi assim que pegaram a Dona Lourdes."],
		["A lista com o nome de todo mundo", false, "A lista inteira no aviso? Aí o vazamento sou eu."],
		["O que fazer: uma palavra em família", true, "Falta o que fazer. Aviso sem saída é só susto."],
		["Com quem falar, de graça", true, "Falta o contato. Muita gente vai querer perguntar, e com razão."],
	],
}

const TENDA_NA_ESTUFA := Vector3(6.0, 0, 1.75)

var papos: Array = []
var falou_ajudantes := false
var ouviu_de_novo := false        # aceitou falar com a máquina uma vez
var luz_acesa := true             # a escolha do fim
var medidor := {}
var _mostra := 0.0
var _plateia: Array = []


func _init() -> void:
	numero = 6
	titulo = "FASE 6 · A ÚLTIMA FICHA"
	convite = "O final da história.\n\nSegunda-feira, o sol nascendo no Jardim das Araucárias. A tenda precisa estar em algum lugar. E, no alto da torre, alguém espera o detetive com uma oferta.\n\nAs provas dos outros casos vieram todas com você."
	papeis = PAPEIS
	total = TOTAL
	fim = FIM
	quadro = QUADRO
	salas = ["estufa", "tenda", "mirante"]
	portas = {"estufa": "estufa", "tenda": "estufa", "mirante": "onibus"}
	entradas = {"estufa": Vector3(-7.4, 0, 2.2), "estufa<tenda": Vector3(6.0, 0, 3.0), "tenda": Vector3(1.0, 0, 0.8), "mirante": Vector3(-6.4, 0, 1.7)}
	moto_em = [Vector3(-1.9, 0.16, -84.9), Vector3(0.5, 0, -1)]
	inicio = [Vector3(-3.8, 0, -84.6), Vector3(0.6, 0, -1)]
	meias = {"estufa": 8.6, "tenda": 3.35, "mirante": 7.7}
	meias_camera = {"estufa": 5.9, "tenda": 0.7, "mirante": 4.9}
	pisos = {"estufa": "piso", "tenda": "madeira", "mirante": "piso"}
	chove = false
	ceu = [Color(0.46, 0.62, 0.86), Color(1.0, 0.86, 0.70), 0.002]
	luz_geral = [Color(1.0, 0.95, 0.88), 1.0]
	luz_da_rua = "jardim"
	som_da_rua = -40.0
	longe = 420.0
	pensar_em = {"pos": Vector3(0, 0, 1.42), "olha": Vector3(0, 0, 1), "fixa": [Vector3(0.0, 1.5, 4.0), Vector3(0.0, 1.34, 1.45)], "volta": Vector3(0.9, 0, 1.5), "virado": Vector3(0.6, 0, 1), "alma": Vector3(0.72, 0, 0.75), "alma_olha": Vector3(-0.35, 0, 1)}


func criar_rua() -> Quadra3D:
	return Jardim3D.new()


func guardar() -> Dictionary:
	return super().merged({"papos": papos, "ajudantes": falou_ajudantes, "denovo": ouviu_de_novo})


func recuperar(ler: Callable) -> void:
	super(ler)
	papos = ler.call("papos", [])
	falou_ajudantes = ler.call("ajudantes", false)
	ouviu_de_novo = ler.call("denovo", false)


func trilha_de(lugar: String) -> String:
	return "zaira" if lugar in ["tenda", "estufa"] or etapa >= LIGAR else "ultima_ficha"


# ---------------------------------------------------------------- gente e bichos

func enfeitar() -> void:
	_trazer_caramelo(5)
	_soltar_bichos([["caramelo", Vector3(1.9, 0.16, -96.5), Vector3(0.3, 0, 1)], ["gato_preto", Vector3(-1.9, 0.16, -134.5), Vector3(0.4, 0, 1)], ["gato_laranja", Vector3(4.9, 0.6, -105.0), Vector3(-1, 0, 0.3)]])
	_soltar_passeio([["pedestre_c", 1.6, 112.0, 109.0, 130.0, 1.0], ["pedestre_d", -1.7, 118.0, 108.0, 128.0, -1.0]])
	var c: Node3D = load("res://assets/bichos/capivara.glb").instantiate()
	h.rua.add_child(c)
	c.position = Vector3(2.9, 0.16, -101.2)
	c.rotation.y = 1.9
	for m in c.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Bicho3D.material_de("jardim")


func mover(dt: float, _quem: String) -> void:
	_mover_bichos_soltos(dt)
	for b in _plateia:
		if is_instance_valid(b):
			b.mover(dt, 0.0)


func mover_dentro(dt: float, casa: Quadra3D) -> void:
	_mostra = lerpf(_mostra, float(medidor.get("valor", 0.0)), 1.0 - exp(-5.0 * dt))
	(casa as Jardim3D).animar(h.lugar, h.tempo_real(), etapa <= DESLIGAR)


func desenhar(ci: CanvasItem) -> void:
	if medidor.is_empty():
		return
	h._texto(ci, Vector2(220, 22), medidor["nome"], 11, medidor["cor"], 200, HORIZONTAL_ALIGNMENT_CENTER)
	ci.draw_rect(Rect2(219, 27, 202, 11), Color(0.03, 0.04, 0.08, 0.9))
	ci.draw_rect(Rect2(220, 28, 200.0 * clampf(_mostra, 0.0, 100.0) / 100.0, 9), medidor["cor"])


func _medir(nome: String, valor: float, cor: Color) -> void:
	if medidor.is_empty():
		_mostra = 0.0
	medidor = {"nome": nome, "valor": clampf(valor, 0.0, 100.0), "cor": cor}


# ---------------------------------------------------------------- andamento

func objetivo() -> String:
	match etapa:
		ACHAR:
			return "Entre na estufa, no fim do caminho"
		ESCALA:
			return "Leia a prancheta dos seus amigos"
		COMPUTADOR:
			return "Veja o computador da Zaíra" if h.lugar == "tenda" else "Entre na tenda"
		FICHA:
			return "Procure embaixo da bola de cristal"
		PENSAR:
			return "Sente e ligue os cinco casos" if pistas.has("baile") else "Peça à Dona Lourdes a foto do baile"
		SUBIR:
			return "Pegue o ônibus para a torre, na estação-tubo"
		TORRE:
			return "Veja as provas e fale com a Violeta (%d de 2)" % _tem()
		DESLIGAR:
			return "Desligue a máquina do jeito certo, no terminal"
		AVISO:
			return "Escreva o aviso para as vítimas, com a Irene"
		LIGAR:
			return "Use a última ficha no orelhão"
		LUZ:
			return "Volte à tenda. Falta uma coisa"
	return "História concluída"


func _tem() -> int:
	return int(pistas.has("planos")) + int(pistas.has("servidor"))


func alvo(lugar: String) -> Vector3:
	var destino := "rua"
	match etapa:
		ACHAR, ESCALA:
			destino = "estufa"
		COMPUTADOR, FICHA, LUZ:
			destino = "tenda"
		PENSAR:
			destino = "tenda" if pistas.has("baile") else "estufa"
		TORRE, DESLIGAR:
			destino = "mirante"
	if lugar == "rua":
		match etapa:
			SUBIR, TORRE, DESLIGAR:
				return h.rua.portas["onibus"]
			AVISO:
				return Vector3(-5.0, 0, -116.0)
			LIGAR:
				return Jardim3D.ORELHAO
			FIM:
				return Vector3.INF
		return h.rua.portas["estufa"]
	if lugar != destino and not (lugar == "estufa" and destino == "tenda"):
		return {"estufa": Vector3(-8.2, 0, 0.5), "tenda": Vector3(1.05, 0, 0.35), "mirante": Vector3(-7.2, 0, 0.5)}[lugar]
	match etapa:
		ESCALA:
			return Vector3(3.5, 0, 2.0)
		COMPUTADOR:
			return Vector3(2.3, 0, 0.95) if lugar == "tenda" else TENDA_NA_ESTUFA
		FICHA:
			return Vector3(0, 0, 2.75) if lugar == "tenda" else TENDA_NA_ESTUFA
		PENSAR:
			if not pistas.has("baile"):
				return Vector3(1.9, 0, 2.2)
			return Vector3(0, 0, 1.45) if lugar == "tenda" else TENDA_NA_ESTUFA
		LUZ:
			return Vector3(2.3, 0, 0.95) if lugar == "tenda" else TENDA_NA_ESTUFA
		TORRE:
			return Vector3(1.3, 0, 2.0) if _tem() == 2 else Vector3.INF
		DESLIGAR:
			return Vector3(2.5, 0, 0.6)
	return Vector3.INF


func pontos(lugar: String) -> Array:
	var l: Array = []
	var gente_na_estufa := etapa < AVISO
	match lugar:
		"rua":
			l = [
				{"id": "p_estufa", "pos": Vector3(0, 0.7, -Jardim3D.PORTA_DA_ESTUFA - 0.4), "texto": "Entrar na estufa", "acao": h.entrar.bind("estufa"), "alto": 2.3, "raio": 2.2},
				{"id": "p_onibus", "pos": h.rua.portas["onibus"], "texto": "Entrar na estação-tubo", "acao": _estacao, "alto": 2.2, "raio": 1.8},
				{"id": "rodgers", "boneco": "rodgers", "vira": Vector3(-1, 0, 0.1), "pos": Jardim3D.LABIRINTO + Vector3(-1.9, 0, 0.1), "texto": "Pedir uma dica ao Rodgers" if conhece_rodgers else "Falar com a cabeça no labirinto", "acao": _rodgers, "ao_lado": Vector3(3.9, 0, -120.6), "alto": 1.95, "raio": 3.0, "peso": 0.6},
				{"id": "ajudante_a", "boneco": "ajudante_a", "vira": Vector3(0.4, 0, -1), "pos": Vector3(4.1, 0.16, -116.9), "texto": "Falar com os ajudantes", "acao": _ajudantes, "ao_lado": Vector3(3.5, 0, -118.2), "alto": 1.5, "raio": 1.7},
				{"id": "ajudante_b", "boneco": "ajudante_b", "vira": Vector3(0.3, 0, -1), "pos": Vector3(4.9, 0.16, -116.7), "texto": "Falar com os ajudantes", "acao": _ajudantes, "ao_lado": Vector3(4.4, 0, -118.2), "alto": 1.45, "raio": 1.7, "peso": 0.3},
				{"id": "capivara", "pos": Vector3(2.9, 0, -101.2), "texto": "Cumprimentar a capivara", "acao": _capivara, "alto": 1.1, "raio": 1.8},
				_olhar(Jardim3D.LABIRINTO + Vector3(-2.9, 1.5, 3.0), "Olhar a gralha-azul", ["Gralha-azul. Ela enterra o pinhão para comer depois e esquece onde pôs. Aí nasce uma araucária.", "Uma cidade inteira de árvores, por causa de uma memória ruim. Tem esperança para mim."]).merged({"raio": 3.2, "alto": 0.7, "peso": 0.4}),
				_olhar(Vector3(0, 1.2, -101.5), "Olhar o chafariz", ["Ela jogava moeda e pedia sempre a mesma coisa. Nunca me disse o quê.", "Eu dizia que era desperdício de troco."]),
				_olhar(Vector3(4.6, 1.0, -131.5), "Olhar a cerejeira", ["Dura uma semana e meia, e ninguém acha pouco."]).merged({"raio": 2.6}),
				{"id": "orelhao", "pos": Jardim3D.ORELHAO + Vector3(0.1, 1.2, 0), "texto": "Usar o orelhão", "acao": _orelhao, "alto": 1.2, "raio": 1.7},
			]
			if etapa < SUBIR:
				for g in [["nestor", Vector3(-1.5, 0.16, -126.0), Vector3(1, 0, 0.5)], ["tiao", Vector3(-0.4, 0.16, -126.6), Vector3(-1, 0, 0.6)]]:
					l.append({"id": g[0], "boneco": g[0], "vira": g[2], "pos": g[1], "texto": "Falar com o Nestor e o Tião", "acao": _carregadores, "ao_lado": Vector3(-0.9, 0, -124.3), "alto": 1.95, "raio": 1.9})
			if etapa >= AVISO:
				l.append_array([
					{"id": "irene", "boneco": "irene", "vira": Vector3(0.2, 0, 1), "pos": Vector3(-5.0, 0.16, -117.1), "texto": "Escrever o aviso com a Irene" if etapa == AVISO else "Falar com a Irene", "acao": _aviso, "ao_lado": Vector3(-4.6, 0, -114.6), "alto": 1.9, "raio": 2.6, "peso": -0.4},
					{"id": "davi", "boneco": "davi", "vira": Vector3(1, 0, 0.2), "pos": Vector3(-6.6, 0.16, -115.4), "texto": "Falar com o Davi", "acao": _davi, "ao_lado": Vector3(-5.7, 0, -114.6), "alto": 1.95, "raio": 1.6},
					{"id": "wellington", "boneco": "wellington", "fone": true, "vira": Vector3(-1, 0, 0.3), "pos": Vector3(-3.5, 0.16, -115.6), "texto": "Falar com o Wellington", "acao": _wellington, "ao_lado": Vector3(-3.3, 0, -114.4), "alto": 1.95, "raio": 1.5},
				])
			if not caramelo:
				l.append({"id": "caramelo", "bicho": "caramelo", "pos": Vector3(1.9, 0.4, -96.5), "texto": "Fazer carinho", "acao": _fazer_carinho, "alto": 0.5, "raio": 1.6, "peso": 0.2})
		"estufa":
			l = [
				{"id": "sai", "pos": Vector3(-8.2, 0, 0.5), "texto": "Sair para o jardim", "acao": h.entrar.bind("rua"), "alto": 2.3, "raio": 1.5},
				{"id": "p_tenda", "pos": TENDA_NA_ESTUFA, "texto": "Entrar na tenda", "acao": _porta_da_tenda, "alto": 1.9, "raio": 1.6},
				_olhar(Vector3(-1.9, 0.5, 1.0), "Olhar o laguinho", ["Vitória-régia. Aguenta uma criança sentada, dizem. O Rodgers deve ter testado."]).merged({"raio": 2.0}),
				_olhar(Vector3(-5.2, 1.0, 0.8), "Olhar as plantas", ["Folhas do meu tamanho. Aqui dentro até o ar parece regado."]).merged({"raio": 1.9}),
			]
			if gente_na_estufa:
				l.append({"id": "lourdes", "boneco": "lourdes", "vira": Vector3(-0.5, 0, 1), "pos": Vector3(1.9, 0, 1.75), "texto": "Falar com a Dona Lourdes", "acao": _lourdes, "ao_lado": Vector3(1.0, 0, 3.1), "alto": 1.8, "raio": 1.9, "peso": -0.1})
				l.append({"id": "ivone", "boneco": "ivone", "vira": Vector3(-0.8, 0, 1), "pos": Vector3(3.0, 0, 1.35), "texto": "Falar com a Ivone", "acao": _ivone, "ao_lado": Vector3(2.7, 0, 3.0), "alto": 1.85, "raio": 1.7, "peso": -0.4})
			if etapa >= ESCALA and gente_na_estufa:
				l.append(_papel("escala", Vector3(3.5, 0.44, 2.05), "Ler a prancheta").merged({"peso": -0.3}))
			if etapa >= PENSAR and gente_na_estufa and "foto" in papos:
				l.append(_papel("baile", Vector3(1.35, 0.95, 2.1), "Ver a foto do baile").merged({"peso": -0.3}))
		"tenda":
			l = [
				{"id": "sai", "pos": Vector3(1.05, 0, 0.25), "texto": "Sair para a estufa", "acao": h.entrar.bind("estufa"), "alto": 2.0, "raio": 1.2},
				{"id": "computador", "pos": Vector3(2.3, 1.0, 0.95), "texto": "Decidir sobre a luz" if etapa == LUZ else "Mexer no computador", "acao": _computador, "alto": 0.75},
				_olhar(Vector3(-0.95, 1.6, 0.1), "Olhar o retrato", ["Zaíra. Você combinou tudo pelas minhas costas.", "Obrigado."]),
				_olhar(Vector3(-2.5, 0.75, 0.85), "Ouvir o radinho", ["Pilha nova. Quarta-feira é dia da Ivone."]),
			]
			if etapa >= FICHA:
				l.append(_papel("ficha", Vector3(0.28, 0.66, 2.95), "Abrir o envelope roxo"))
			else:
				l.append(_olhar(Vector3(0, 0.74, 2.75), "Olhar a bola de cristal", ["Ela não mostra nada. Mas está um pouco torta, como se tivesse alguma coisa embaixo."]))
			if etapa >= PENSAR and etapa < LUZ:
				l.append({"id": "pensar", "pos": Vector3(0, 0, 1.45), "texto": "Sentar e pensar no caso", "acao": _pensar, "alto": 0.5, "raio": 1.6})
		"mirante":
			l = [
				{"id": "sai", "pos": Vector3(-7.2, 0, 0.5), "texto": "Descer da torre", "acao": _descer, "alto": 2.3, "raio": 1.5},
				_papel("planos", Vector3(5.8, 0.55, 1.75), "Ler o folheto da mesinha"),
				_papel("servidor", Vector3(2.5, 1.25, 0.6), "Ler o painel") if etapa == TORRE or not pistas.has("servidor") else {"id": "terminal", "pos": Vector3(2.5, 1.1, 0.6), "texto": "Desligar a máquina", "acao": _terminal, "alto": 1.0, "raio": 1.7},
				_olhar(Vector3(-4.0, 1.4, 0.7), "Olhar os armários de máquinas", ["Quatorze mil e trezentas pessoas, em três armários. Aqui dentro não tem nem janela para elas."]).merged({"raio": 1.9}),
				_olhar(Vector3(7.2, 1.6, 0.5), "Olhar a cidade", ["A rua da Dona Lourdes. O calçadão. O prédio da central. O parque. O museu.", "Daqui de cima parece um mapa. De perto era tudo gente."]).merged({"raio": 1.7}),
			]
			if etapa <= TORRE:
				l.append({"id": "violeta", "boneco": "violeta", "vira": Vector3(-0.3, 0, 1), "pos": Vector3(1.35, 0, 1.55), "texto": "Falar com a Violeta", "acao": _violeta, "ao_lado": Vector3(0.9, 0, 3.2), "alto": 1.9, "raio": 1.8, "peso": -0.2})
			if etapa == DESLIGAR:
				l.append({"id": "helena", "boneco": "helena", "vira": Vector3(-0.2, 0, 1), "pos": Vector3(3.7, 0, 1.45), "texto": "Falar com a delegada", "acao": _helena, "ao_lado": Vector3(3.9, 0, 3.0), "alto": 1.9, "raio": 1.6})
	return l


# ---------------------------------------------------------------- no jardim

func abertura() -> void:
	for p in HERANCA:
		pistas.append(p)
		Jogo.anotar(p, HERANCA[p][0], HERANCA[p][1], true)
	await _falar([
		["Narrador", "Segunda-feira, cinco e quarenta da manhã. Jardim das Araucárias. O sol ainda nem decidiu se vem."],
		["Detetive", "O crachá só vale às seis. Vim mais cedo porque não dormi."],
		["Narrador", "No meio do silêncio, bem longe, um radinho tocava."],
		["Pensamento", "Eu conheço esse radinho. Vem da estufa."],
	])
	h.hud.objetivo(objetivo())


func entrou(lugar: String) -> void:
	if lugar == "estufa" and etapa == ACHAR:
		await _flagrante()
	elif lugar == "mirante" and etapa == SUBIR:
		_avancar(TORRE)
		h._ao_chegar()
		await _falar([
			["Narrador", "Último andar. O elevador abriu numa sala redonda, cheia de céu."],
			["Violeta", "Seis em ponto. Eu sabia que era o senhor que vinha, e não o rapaz."],
			["Pensamento", "Mulher de sapato fino às seis da manhã. Isso não é hora de gente honesta."],
			["Detetive", "Vou olhar em volta primeiro. Hábito."],
		])
	elif lugar == "rua" and etapa == AVISO and not "chegou_ao_piquenique" in papos:
		papos.append("chegou_ao_piquenique")
		await _falar([
			["Narrador", "Nove da manhã. Alguém pôs uma toalha quadriculada no jardim. Alguém fez café para vinte."],
			["Detetive", "O caso acabou. Falta a parte que todo mundo esquece."],
		])


func _examinar(id: String) -> void:
	await super(id)
	if not pistas.has(id):
		return
	if id == "escala" and etapa == ESCALA:
		await _confissao()
	elif id == "ficha" and etapa == FICHA:
		_avancar(PENSAR)
		h._ao_chegar()
		await _falar([
			["Detetive", "Uma ficha de orelhão. Ela guardou uma ficha."],
			["Pensamento", "\"Quando não souber mais o que é verdade.\" Ainda não, Zaíra. Mas está perto."],
			["Detetive", "Antes de subir aquela torre eu quero saber quem é V. A Dona Lourdes vive tirando foto. Ela esteve no baile."],
		])
	elif id == "baile" and etapa == PENSAR:
		h.hud.objetivo(objetivo())
		await _falar([
			["Detetive", "Dona Lourdes, a senhora acabou de resolver o caso com o dedo."],
			["Dona Lourdes", "Eu sempre disse que esse telefone tirava foto boa."],
		])
	elif id in ["planos", "servidor"] and etapa == TORRE and _tem() == 2:
		await _falar([["Pensamento", "Já vi o que precisava. Agora é ela e eu."]])


func _carregadores() -> void:
	h.roda = {"Seu Nestor": h._gente.get("nestor"), "Tião": h._gente.get("tiao")}
	if etapa == ACHAR:
		await _falar([
			["Seu Nestor", "Detetive! Aqui? A esta hora? Que coincidência horrível!"],
			["Tião", "A gente está... fazendo ginástica."],
			["Detetive", "De chinelo."],
			["Tião", "É ginástica leve."],
			["Detetive", "E essa corda na sua mão?"],
			["Seu Nestor", "Pular corda! Não entra na estufa não, viu? Está... fechada para as plantas descansarem."],
			["Pensamento", "Quarenta anos de balcão e ele ainda não aprendeu a mentir. Vou entrar na estufa."],
		])
	else:
		await _falar([["Tião", "Da próxima vez a gente podia pôr rodinha nela."], ["Seu Nestor", "Eu falo isso desde a segunda mudança!"]])
	h.roda = {}


func _rodgers() -> void:
	h.roda = {"Rodgers": h._gente.get("rodgers"), "Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b")}
	if not conhece_rodgers:
		conhece_rodgers = true
		h.plano(Vector3(2.6, 2.3, -117.4), Vector3(6.3, 1.35, -121.0))
		await _falar([
			["Detetive", "Tem uma cabeça no meio do buxo."],
			["Rodgers", "Bom dia, detetive! Eu criei este labirinto."],
			["Detetive", "Parabéns."],
			["Rodgers", "E entrei para testar. Ontem."],
			["Ajudante nº 2", "Ele não deixa a gente contar onde é a saída. Diz que é questão de honra."],
			["Ajudante nº 1", "A saída é do lado dele."],
			["Rodgers", "Não me ajudem! Estou quase!"],
			["Pensamento", "Um criador preso na própria criação. Deve ter um nome bonito para isso em grego."],
		])
		h.plano()
		for p in h.pontos:
			if p["id"] == "rodgers":
				p["texto"] = "Pedir uma dica ao Rodgers"
	await _falar([["Rodgers", dica()]])
	h.roda = {}


func dica() -> String:
	match etapa:
		ACHAR:
			return "Está ouvindo o radinho? Vem da estufa, no fim do caminho. Daqui eu só vejo o teto dela."
		ESCALA:
			return "Flagrou os quatro, é? Leia a prancheta que está em cima da caixa vermelha. Está tudo escrito."
		COMPUTADOR:
			return "A tenda está inteira lá dentro. O computador da Zaíra deve ter recado novo."
		FICHA:
			return "A bola de cristal está torta. Olhe embaixo dela."
		PENSAR:
			return "Falta saber quem é V. A Dona Lourdes tirou fotos do baile. Depois, sente na almofada e ligue os cinco casos."
		SUBIR:
			return "A torre é aquela ali, não tem como errar. Vá pela estação-tubo. E leve a ficha no bolso."
		TORRE:
			return "Lá em cima, leia o folheto da mesinha e o painel do computador. Só depois converse com ela."
		DESLIGAR:
			return "No terminal, a ordem importa: primeiro parar, depois proteger, depois guardar. Nunca apagar."
		AVISO:
			return "A Irene está na mesa do piquenique. Aviso bom é verdadeiro, simples e diz o que fazer."
		LIGAR:
			return "O orelhão azul, do outro lado do caminho. Essa ligação é só sua."
		LUZ:
			return "Volta na tenda, detetive. Essa parte eu não escrevi. Quem decide é você."
	return "Achei a saída! Era do meu lado. Não contem para ninguém."


func _ajudantes() -> void:
	h.roda = {"Ajudante nº 1": h._gente.get("ajudante_a"), "Ajudante nº 2": h._gente.get("ajudante_b"), "Rodgers": h._gente.get("rodgers")}
	falou_ajudantes = true
	await _falar([
		["Ajudante nº 1", "A gente trouxe lanche para ele. Jogamos por cima do muro."],
		["Ajudante nº 2", "Aqui em casa também tem palavra combinada. Se alguém ligar com a voz do meu pai, eu pergunto."],
		["Detetive", "E qual é a palavra?"],
		["Ajudante nº 2", "Boa tentativa."],
		["Pensamento", "Esta passou de ano."],
	])
	h.roda = {}


func _capivara() -> void:
	await _falar([["Detetive", "A mesma capivara do lago. Ou uma prima. Elas não dão entrevista."], ["Narrador", "A capivara olhou para ele, mastigou e aprovou."]])


func _estacao() -> void:
	if etapa < SUBIR:
		await _falar([["Detetive", "Ainda não. Não se sobe uma torre sem saber quem está lá em cima."]])
	elif etapa > DESLIGAR:
		await _falar([["Detetive", "Já passeei de torre hoje. Agora eu quero chão."]])
	else:
		h.entrar("mirante")


# ---------------------------------------------------------------- na estufa

func _flagrante() -> void:
	h.roda = {"Dona Lourdes": h._gente.get("lourdes"), "Ivone": h._gente.get("ivone")}
	h.plano(Vector3(-0.8, 1.9, 5.6), Vector3(4.2, 1.35, 1.2))
	await _falar([
		["Narrador", "No meio das folhas, roxa e torta, estava a tenda. Com a luz acesa."],
		["Dona Lourdes", "Ai, meu Deus. Menino! Você não devia estar dormindo?"],
		["Ivone", "Eu falei que ele vinha. Eu falei que era para desligar o rádio."],
		["Detetive", "Dona Lourdes. Ivone. Por que a tenda da minha mulher está dentro de uma estufa?"],
		["Dona Lourdes", "..."],
		["Ivone", "Mostra a prancheta para ele, Lourdes. Está na caixa vermelha. Já era."],
	])
	h.plano()
	h.roda = {}
	_avancar(ESCALA)
	h._ao_chegar()


func _confissao() -> void:
	h.roda = {"Dona Lourdes": h._gente.get("lourdes"), "Ivone": h._gente.get("ivone")}
	h.plano(Vector3(0.0, 1.75, 4.6), Vector3(2.4, 1.4, 1.5))
	await _falar([
		["Dona Lourdes", "Foi a Zaíra que pediu. No hospital. Ela disse: ele vai passar na porta toda semana e não vai entrar."],
		["Dona Lourdes", "\"Então não deixem a porta fechada, Lourdes. Se ele não entrar, levem a tenda até ele.\""],
		["Ivone", "Parque, museu, jardim. Onde o senhor se metia, a gente ia atrás. De caminhonete."],
		["Detetive", "Quatro anos."],
		["Ivone", "Quatro anos e três costelas do Tião."],
		["Pensamento", "Eu procurando a mão que movia a tenda. Eram oito."],
		["Detetive", "E quem mexe no computador? Sábado alguém entrou às seis e dois da tarde."],
		["Dona Lourdes", "Sábado, às seis? Eu estava no baile, de bobe."],
		["Ivone", "Eu não sei nem ligar aquilo."],
		["Narrador", "As duas se olharam. Lá dentro da tenda, a tela piscou."],
		["Pensamento", "Não vou perguntar de novo."],
	])
	h.plano()
	h.roda = {}
	_avancar(COMPUTADOR)
	h._ao_chegar()


func _porta_da_tenda() -> void:
	if etapa < COMPUTADOR:
		await _falar([["Detetive", "Primeiro alguém me explica por que ela está aqui."]])
		return
	h.entrar("tenda")


func _lourdes() -> void:
	if etapa == PENSAR and not "foto" in papos:
		papos.append("foto")
		h._ao_chegar()
		await _falar([
			["Detetive", "Dona Lourdes, a senhora tirou foto no baile?"],
			["Dona Lourdes", "Cento e doze. Cento e dez são do meu dedo. Mas esta aqui saiu boa, olha. Tem até relógio."],
		])
		return
	if etapa < COMPUTADOR:
		await _falar([["Dona Lourdes", "Lê a prancheta, menino. Eu não consigo falar sem chorar."]])
	else:
		await _falar([["Dona Lourdes", "Ela me fez prometer. E promessa para a Zaíra a gente cumpre, que ela confere."], ["Dona Lourdes", "Você comeu hoje?"], ["Detetive", "Comi."], ["Dona Lourdes", "Mentira."]])


func _ivone() -> void:
	await _falar([
		["Ivone", "Quarta-feira é o meu dia. Pilha nova, pano nas cartas, e dou corda no gato."],
		["Detetive", "O gato não é de corda."],
		["Ivone", "Isso explica muita coisa."],
	])


# ---------------------------------------------------------------- na tenda

func _computador() -> void:
	if etapa == LUZ:
		await _decidir_a_luz()
		return
	await _falar([["Detetive", "Está ligado. Nunca esteve desligado."]])
	var c := Computador.new()
	h.add_child(c)
	c.abrir([
		"ZAIRA-DOS 3.1    640K LIVRES",
		"",
		"C:\\> TYPE RECADO.TXT",
		"",
		"SE VOCE ESTA LENDO ISTO,",
		"A LOURDES NAO AGUENTOU E CONTOU.",
		"",
		"OLHA EMBAIXO DA BOLA DE CRISTAL.",
		"ELA NUNCA SERVIU PARA MAIS NADA.",
		"",
		"ULTIMO ACESSO ... HOJE, 05H41",
		"",
	])
	await c.fechou
	if etapa == COMPUTADOR:
		_avancar(FICHA)
		h._ao_chegar()
		await _falar([["Detetive", "Cinco e quarenta e um. Faz um minuto."], ["Pensamento", "Relógio velho. É o relógio. Claro que é o relógio."]])


func _pensar() -> void:
	if not pistas.has("baile"):
		await _falar([["Detetive", "Ainda falta uma ponta: quem é V. A foto do baile está com a Dona Lourdes, aqui do lado de fora."]])
		return
	var completo: bool = await h.pensar()
	if completo and etapa == PENSAR:
		Jogo.liberar()
		await h.aparicao(true)
		await _falar([
			["Zaíra", "Cinco casos e um caminho só. Bonito, velho. Parece um bordado."],
			["Detetive", "É um grafo."],
			["Zaíra", "É um bordado com diploma."],
			["Detetive", "Eles vão me oferecer você."],
			["Zaíra", "Vão oferecer o som. Você já sabe a diferença."],
			["Zaíra", "E, quando acabar, não precisa mais me procurar no escuro. Eu nunca fui essa lâmpada."],
			["Detetive", "Zaíra, fica mais um pouco."],
			["Zaíra", "Vai. O elevador só funciona às seis."],
		])
		await h.aparicao(false)
		Jogo.bloquear()
	await h.acordar()
	if completo and etapa == PENSAR:
		_avancar(SUBIR)
		await _falar([["Detetive", "V. de Violeta. Ela estava a dez metros de mim, com uma taça na mão."], ["Detetive", "Vou subir. Com o crachá certo e pela porta da frente. E a Helena vai saber a hora."]])


# ---------------------------------------------------------------- na torre

func _violeta() -> void:
	if _tem() < 2:
		await _falar([["Violeta", "Olhe à vontade. Tem folheto na mesinha e o painel está aberto. Eu não tenho nada a esconder."], ["Pensamento", "Quem diz isso sempre tem."]])
		return
	await _oferta()


func _oferta() -> void:
	h._colocar_perto(Vector3(-0.9, 0, 2.7), Vector3(0.5, 0, -1))
	h.roda = {"Violeta": h._gente.get("violeta")}
	h.plano(Vector3(-2.4, 1.75, 4.3), Vector3(0.8, 1.55, 1.0))
	Jogo.volume_trilha(10.0, 1.5)
	await _falar([
		["Violeta", "O senhor perdeu alguém. Eu também. Sabe o que dói mais? O silêncio depois do jantar."],
		["Violeta", "Eu resolvi o silêncio. Ela pode falar com o senhor todos os dias. De graça. Para sempre."],
		["Violeta", "Só preciso que o senhor volte para casa e esqueça o caso."],
		["Narrador", "A máquina acendeu. As ondas se mexeram, como quem respira."],
		["Voz igual à dela", "Oi, velho. Que bom que você veio."],
		["Pensamento", "Quatro anos. Quatro anos eu pedi isso para ninguém."],
	])
	while true:
		var r: int = await Jogo.dialogo.escolher("Violeta", "Então, detetive? O que vai ser?", ["Falar com ela. Só uma vez.", "Não. Essa não é ela."])
		if r == 1:
			Jogo.som("acerto")
			break
		ouviu_de_novo = true
		Jogo.som("blip")
		await _falar([
			["Detetive", "Zaíra... eu devia ter entrado antes."],
			["Voz igual à dela", "Está tudo bem, meu amor. Você está sempre certo."],
			["Detetive", "Eu pago a conta de luz até hoje."],
			["Voz igual à dela", "Que lindo. Você está sempre certo."],
			["Pensamento", "Quarenta anos de casamento. Ela nunca me deu razão duas vezes seguidas."],
		])
	await _falar([
		["Detetive", "Ela discordava de mim. Todo dia. Era a melhor parte."],
		["Detetive", "Isso aí concorda com quem paga."],
		["Violeta", "Que desperdício. E o senhor acha que prova alguma coisa?"],
		["Narrador", "O elevador abriu. Entraram a Helena, a Irene de casaco claro e a Dona Lourdes com o telefone em pé, filmando."],
		["Delegada Helena", "Seis e meia, como combinado. Pode continuar, Violeta. Finja que a gente não está aqui."],
	])
	Jogo.volume_trilha(0.0, 1.5)
	var chegaram := []
	for g in [["helena", Vector3(3.6, 0, 2.4)], ["irene", Vector3(4.5, 0, 2.0)], ["lourdes", Vector3(5.3, 0, 2.7)]]:
		var b := h._boneco(h._salas["mirante"], g[0])
		b.ambiente("mirante")
		b.position = g[1]
		b.encarar(Vector3(-1, 0, 0.15))
		b.mover(0.0, 0.0)
		chegaram.append(b)
	h.roda = {"Violeta": h._gente.get("violeta"), "Delegada Helena": chegaram[0], "Irene": chegaram[1], "Dona Lourdes": chegaram[2]}
	h.plano(Vector3(-1.4, 1.8, 5.4), Vector3(2.6, 1.4, 1.5))
	_medir("A VERDADE", 30, Color(0.86, 0.68, 1.0))
	for i in MENTIRAS.size():
		await _rodada(i)
	_medir(medidor["nome"], 100, medidor["cor"])
	await _falar([
		["Violeta", "Quatorze mil vozes. Sabe quanto isso vale?"],
		["Irene", "Sei. Trezentas delas eu conheço pelo nome."],
		["Delegada Helena", "Violeta, a senhora está presa."],
		["Narrador", "A Violeta sorriu, pegou uma caixa de envelopes da mesa e pulou no elevador. A porta fechou antes de todo mundo."],
		["Dona Lourdes", "Ela foi! Ela foi! Está tudo filmado, mas ela foi!"],
		["Delegada Helena", "As cópias! Se ela sai com as cópias, acabou."],
		["Detetive", "Fechem a rua. Para isso vocês precisam da placa. E eu tenho uma moto lá embaixo."],
	])
	h.plano()
	h.roda = {}
	medidor = {}
	for b in chegaram:
		b.queue_free()
	await h.pilotar({
		"tipo": "placa", "alvo": "violeta", "esquinas": [[2, 1], [2, 2], [3, 2], [3, 3], [2, 3], [1, 3], [1, 2], [0, 2], [0, 1], [1, 1], [1, 0], [2, 0], [3, 0], [3, 1]], "frente": 20.0,
		"inicio": [Vector3(108.0, 0, -82.9), Vector3(-1, 0, 0)],
		"titulo": "ATRÁS DA VIOLETA", "texto": "Ela fugiu com as cópias. Fique perto da moto roxa para anotar a placa, letra por letra: com ela, a Helena fecha a rua.\n\nPelo caminho ela vai deixando cair envelopes. Cada um são cem vozes. Passe por cima para recolher.",
		"perdeu": "Ela sumiu no trânsito. No mapa, ela é o ponto vermelho. Nas esquinas ela freia: é ali que dá para encostar.",
		"falas": {"perto": ["A senhora não me deu seta!"], "longe": ["Ela conhece a cidade. Eu também. Há mais tempo.", "Acelera, velho. Ela tem trinta anos a menos."]},
		"cena": _cerco,
	})
	_avancar(DESLIGAR)
	h._ao_chegar()
	await _falar([
		["Narrador", "Meia hora depois, o detetive estava de volta ao alto da torre. De elevador, desta vez."],
		["Delegada Helena", "Ela já está na viatura. Agora a máquina é sua. Eu fico olhando, para valer como prova."],
	])


## A rua fechada: uma caminhonete, dois carregadores de tenda e uma capivara.
func _cerco(p: Pilotagem) -> void:
	var d: Vector3 = p.alvo["dir"]
	var lado := Vector3(-d.z, 0, d.x)
	var v: Vector3 = p.alvo["pos"]
	var carro := p.cidade.pronto("carro_furgao0", func(): return Veiculos3D.carro(p.cidade, "carro_furgao", 0))
	p._mundo.add_child(carro)
	carro.position = v + d * 9.0 - lado * 0.5
	carro.rotation.y = atan2(-lado.x, -lado.z)
	p.por_gente("Seu Nestor", "nestor", v + d * 7.0 - lado * 2.4, -d)
	p.por_gente("Tião", "tiao", v + d * 7.1 - lado * 1.5, -d)
	p.por_gente("Delegada Helena", "helena", v + d * 2.6 - lado * 2.1, -d + lado * 1.1)
	var c: Node3D = load("res://assets/bichos/capivara.glb").instantiate()
	p._mundo.add_child(c)
	c.position = v + d * 5.2 + lado * 0.2
	c.rotation.y = atan2(-d.x, -d.z) + 0.5
	for m in c.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Bicho3D.material_de("rua_velha")
	p.gente["Violeta"] = p.alvo["moto"].piloto
	p.gente["Detetive"] = p.moto.piloto
	p.fixa = [v - d * 7.6 - lado * 3.4 + Vector3(0, 2.3, 0), v + d * 3.5 + Vector3(0, 0.9, 0)]
	await _falar([
		["Narrador", "No meio da rua, uma caminhonete atravessada. Na frente dela, uma capivara, mastigando."],
		["Seu Nestor", "Daqui não passa! Quatro anos carregando tenda, dona. Fechar rua a gente faz de chinelo."],
		["Violeta", "Tirem esse bicho da minha frente!"],
		["Tião", "Ela não sai para ninguém. A gente já pediu."],
		["Delegada Helena", "Placa %s. O detetive leu inteira, e sem óculos. Acabou, Violeta." % p.placa if p.lidas > 0 else "Acabou, Violeta. Desça da moto."],
		["Violeta", "Era só saudade. Todo mundo tem saudade."],
		["Detetive", "Tem. E ninguém cobra por ela."],
	])
	if p.recolhidas > 0:
		await _falar([["Detetive", "Recolhi %d envelope%s pelo caminho. São %d pessoas voltando para casa." % [p.recolhidas, "s" if p.recolhidas > 1 else "", p.recolhidas * 100]]])


func _rodada(i: int) -> void:
	var m: Array = MENTIRAS[i]
	await _falar([["Violeta", m[0]]])
	while true:
		var c := Confronto.new()
		h.add_child(c)
		c.abrir("VIOLETA", m[0], NOMES.keys().map(func(id): return [id, NOMES[id], h.rua.lisa("historia/" + id)]), i + 1, MENTIRAS.size())
		var id: String = await c.escolheu
		if id == m[1]:
			break
		Jogo.som("erro", -4.0)
		h.clareza = maxf(0.0, h.clareza - 6.0)
		_medir(medidor["nome"], medidor["valor"] - 8.0, medidor["cor"])
		await _falar([["Pensamento", ERROS[id]]])
	Jogo.som("acerto", 0.0)
	h._tremor = 0.25
	_medir(medidor["nome"], medidor["valor"] + 22.0, medidor["cor"])
	await _falar(m[2])


func _helena() -> void:
	await _falar([["Delegada Helena", "Ela ainda disse que o senhor ia desligar quatorze mil pessoas."], ["Detetive", "Não. Vou soltar."], ["Delegada Helena", "O terminal é aquele. Devagar e na ordem. Já vi caso bom morrer porque alguém apagou o que devia guardar."]])


func _terminal() -> void:
	var p := Programa.new()
	h.add_child(p)
	p.errou.connect(func(): h.clareza = maxf(0.0, h.clareza - 5.0))
	p.abrir(TERMINAL)
	if not await p.fechou:
		return
	h._colocar_perto(Vector3(0.9, 0, 2.9), Vector3(-0.4, 0, -1))
	h.plano(Vector3(2.2, 1.7, 4.4), Vector3(0.1, 1.6, 0.9))
	await _falar([
		["Narrador", "As luzes dos armários foram apagando, uma fileira de cada vez."],
		["Voz igual à dela", "Velho... você está... sempre... cer..."],
		["Narrador", "As ondas pararam."],
		["Detetive", "Boa noite."],
	])
	_avancar(AVISO)
	h._ao_chegar()
	await _falar([
		["Narrador", "Ficou só o barulho do vento no vidro. E, lá embaixo, a cidade acordando."],
		["Pensamento", "Não foi ela que eu desliguei. Por que dói igual?"],
		["Detetive", "Vou descer. Tem quatorze mil pessoas que ainda não sabem de nada."],
	])
	h.plano()


func _descer() -> void:
	if etapa in [TORRE, DESLIGAR]:
		await _falar([["Detetive", "Não subi cinquenta andares para descer no meio."]])
		return
	h.entrar("rua")


# ---------------------------------------------------------------- o aviso e a ficha

func _aviso() -> void:
	if etapa != AVISO:
		await _falar([["Irene", "Já tem gente respondendo. Uma senhora agradeceu e perguntou se podia doar outra lembrança. Com termo."]])
		return
	await _falar([
		["Irene", "Agora a parte difícil. Contar para eles."],
		["Detetive", "Três dias úteis é o prazo. Eu quero mandar antes do almoço."],
	])
	var e := Email.new()
	h.add_child(e)
	e.abrir(CARTA)
	await e.enviou
	h.achou("aviso", "O aviso", "Aviso bom diz o que aconteceu, que dados saíram, qual é o risco, o que fazer e com quem falar. Sem susto e sem enrolar.")
	_avancar(LIGAR)
	h._ao_chegar()
	Jogo.trilha("zaira", 0.0)
	await _falar([
		["Irene", "Pronto. Ninguém mais vai descobrir pelo golpista."],
		["Detetive", "Era só isso que o primeiro tinha que ter feito. Lá no começo."],
		["Pensamento", "Acabou. Pus a mão no bolso. A ficha ainda estava lá."],
	])


func _davi() -> void:
	await _falar([["Davi", "Contei para a minha avó. Ela chorou, brigou e me deu sopa. Nessa ordem."], ["Davi", "A Irene me chamou para trabalhar no acervo. Agora eu carrego caixa sabendo o que tem dentro."]])


func _wellington() -> void:
	await _falar([["Wellington", "Juntei a gravação da Zaíra de novo, com a risada. Só para a cabine 3, como ela queria."], ["Detetive", "Obrigado, rapaz."], ["Wellington", "É a parte mais bonita, tio. A risada."]])


func _orelhao() -> void:
	if etapa < LIGAR:
		await _falar([["Detetive", "Um orelhão de ficha. Devem ter deixado de enfeite."], ["Detetive", "Ou de teimosia. Respeito os dois."]])
		return
	if etapa > LIGAR:
		await _falar([["Detetive", "Já liguei. A melhor ligação deste ano."]])
		return
	h._colocar_perto(Vector3(-4.25, 0, -124.0), Vector3(-1, 0, 0))
	h.plano(Vector3(-2.3, 1.75, -121.9), Vector3(-4.7, 1.45, -124.1))
	Jogo.volume_trilha(12.0, 2.0)
	await _falar([
		["Narrador", "A ficha desceu com um barulho que ele não ouvia havia trinta anos."],
		["Detetive", "Para quem se liga com uma ficha que a mulher deixou?"],
		["Pensamento", "Para casa."],
		["Narrador", "Ele discou o número da tenda. Chamou três vezes. Uma secretária eletrônica atendeu, com chiado e tudo."],
		["Zaíra, na fita", "Tenda da Zaíra, no momento eu não posso atender. Se for cliente, as cartas dizem para ligar amanhã."],
		["Zaíra, na fita", "Se for o velho... oi, velho."],
		["Zaíra, na fita", "Gravei isto hoje. Sem máquina, sem truque. A Lourdes está aqui segurando o microfone e chorando no fio."],
		["Dona Lourdes, na fita", "Não estou chorando!"],
		["Zaíra, na fita", "Você vai querer me guardar inteira. Não dá. Guarda um pedaço. O bolo, a risada, a briga da impressora."],
		["Zaíra, na fita", "E anda por aí. Ajuda os outros. Você finge que é ranzinza, mas eu dormi quarenta anos do lado e sei."],
		["Zaíra, na fita", "Agora desliga, que ficha é cara. Eu te amo, velho teimoso. Para de..."],
		["Narrador", "A fita acabou ali. Ele sabia o resto."],
		["Detetive", "Esta era ela."],
	])
	Jogo.volume_trilha(0.0, 2.0)
	h.plano()
	h.achou("ligacao_final", "A última ficha", "Uma gravação que a própria Zaíra fez, sabendo para quem era e para quê. Era isso que faltava em todas as outras: ela quis.")
	_avancar(LUZ)
	h._ao_chegar()


func _decidir_a_luz() -> void:
	await _falar([
		["Detetive", "Aqui estamos. Eu, você e a conta de luz."],
		["Narrador", "A tela piscava, verde, esperando. Do lado dela, o interruptor."],
	])
	var r: int = await Jogo.dialogo.escolher("Detetive", "E agora?", ["Apagar a luz.", "Deixar acesa."])
	luz_acesa = r == 1
	Jogo.som("acerto")
	if luz_acesa:
		await _falar([
			["Detetive", "Vai ficar acesa. Mas não para esperar você."],
			["Detetive", "Para quem chegar perdido de noite. Ligaram para muita gente nesta cidade. Alguém vai precisar de um lugar para sentar e pensar."],
			["Pensamento", "E a conta eu pago. Quarenta anos de tradição."],
		])
	else:
		await _falar([
			["Narrador", "Ele pôs a mão no interruptor. Ficou um tempo. Depois apertou."],
			["Detetive", "Pronto. Parei de pagar."],
			["Narrador", "No escuro, o radinho continuou tocando baixinho. Pilha nova."],
			["Pensamento", "Esta a Ivone paga."],
		])
	h._ocupado = true
	Jogo.bloquear()
	await h.create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.8).finished
	h._colocar("rua", Vector3(-0.6, 0, -111.2), Vector3(0, 0, 1))
	h._ao_chegar()
	_foto_da_turma()
	await h.create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.9).finished
	Jogo.liberar()
	h._ocupado = false
	await _falar([
		["Dona Lourdes", "Todo mundo junto! Eu vou tirar!"],
		["Ivone", "Lourdes, o dedo."],
		["Rodgers", "Saí! Eu saí do labirinto! Criei, me perdi e saí!"],
		["Ajudante nº 1", "A gente abriu a porta para ele."],
		["Ajudante nº 2", "Mas não conta."],
		["Seu Nestor", "Olha o passarinho! Aquele azul, em cima do buxo!"],
		["Detetive", "Uma cidade inteira de gente que não sabe ficar quieta."],
		["Pensamento", "Ainda bem."],
	])
	Jogo.som("sino", -4.0)
	await _falar([
		["Narrador", "A foto saiu torta, com um dedo no canto. É a única que o detetive guarda na carteira."],
		["Narrador", "No fundo dela, entre as flores, quem olhar com calma vê uma blusa roxa."],
	])
	_avancar(FIM)
	h._salvar()
	h.jogando = false
	Jogo.som("vitoria")
	h.janela("O QUE É REAL NESTA HISTÓRIA", REAL, [["Continuar", encerrar]], 10)


## Todo mundo na frente do chafariz. A câmera é o telefone da Dona Lourdes.
func _foto_da_turma() -> void:
	h.hud.visible = false
	h.rua.visible = true
	for p in h.pontos:  # quem estava espalhado pelo jardim vem para a foto
		if p.has("boneco") and p.get("no") != null:
			p["no"].visible = false
	for p in h._passeio:
		p["no"].queue_free()
	h._passeio.clear()
	var nomes := {"ivone": "Ivone", "nestor": "Seu Nestor", "rodgers": "Rodgers", "ajudante_a": "Ajudante nº 1", "ajudante_b": "Ajudante nº 2"}
	h.roda = {}
	for g in [["ivone", -2.9, 0.0], ["nestor", -2.15, -0.25], ["tiao", -1.35, 0.05], ["ajudante_a", 0.15, 0.55], ["ajudante_b", 0.75, 0.6], ["rodgers", 0.5, -0.1], ["davi", 1.3, 0.05], ["irene", 2.0, -0.15], ["wellington", 2.7, 0.0], ["helena", 3.35, -0.25], ["cida", -3.6, -0.1]]:
		var b := h._boneco(h.rua, g[0])
		b.ambiente(luz_da_rua)
		b.position = Vector3(g[1], 0.16, -111.2 + g[2])
		b.encarar(Vector3(-g[1] * 0.12, 0, 1))
		b.mover(0.0, 0.0)
		_plateia.append(b)
		if nomes.has(g[0]):
			h.roda[nomes[g[0]]] = b
	var alma := h._boneco(h.rua, "zaira")
	alma.ambiente(luz_da_rua)
	alma.position = Vector3(5.6, 0.16, -115.2)
	alma.encarar(Vector3(-0.4, 0, 1))
	alma.mover(0.0, 0.0)
	_plateia.append(alma)
	h.plano(Vector3(0.1, 1.75, -105.9), Vector3(0.0, 1.45, -111.4))


func encerrar() -> void:
	h.fechar_janela()
	Jogo.som("blip")
	h.janela("FIM", "Detetive LGPD · Modo História\n\nPistas desta fase: %d de %d. A luz da tenda: %s.\n\nSe alguém ligar com pressa, com medo ou com uma voz conhecida: desligue, respire e ligue você. Combine uma palavra com quem você ama. E pergunte sempre para que querem os seus dados.\n\nCriado por Rodgers e pelos ajudantes nº 1 e nº 2." % [pistas.size(), TOTAL, "acesa" if luz_acesa else "apagada"], [
		["Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn")],
		["Jogar de novo", func(): h.trocar_fase(6)], ["Começar da Fase 1", func(): h.trocar_fase(1)]])
