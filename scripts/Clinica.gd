extends Cena
## Recepção da Clínica Horizonte: o SMS da Bia (lupa), as perguntas da Íris
## e a corrida contra o relógio depois da confissão da Bia.

const LARGURA := 800.0
const CHAO := 300.0
const X_CARTAZ := 330.0
const X_BIA := 478.0
const X_IRIS := 690.0

var bia: Npc
var iris: Npc
var etapa := 0


func _ready() -> void:
	Jogo.ambiente(-16.0)
	add_child(Desenho.new(_desenhar_sala))
	add_child(Desenho.new(_desenhar_janela, 0.0, true))
	add_child(Desenho.new(_desenhar_servidor, 0.0, true))
	var placa := Neon.new("CLÍNICA HORIZONTE", Color(0.4, 1.0, 0.9), 13, false, false)
	placa.position = Vector2(538, 118)
	add_child(placa)

	bia = Npc.new().configurar("recepcionista", "west")
	bia.position = Vector2(X_BIA, CHAO)
	bia.z_index = 4
	bia.alerta = true
	add_child(bia)
	iris = Npc.new().configurar("informante", "west")
	iris.position = Vector2(X_IRIS, CHAO)
	iris.z_index = 4
	add_child(iris)
	var balcao := Desenho.new(_desenhar_balcao)
	balcao.z_index = 3
	add_child(balcao)

	preparar(LARGURA, 220.0, CHAO)
	adicionar(X_CARTAZ, 40.0, "Ler o cartaz", _ler_cartaz, func(): return not Jogo.pontos.has("cartaz"))
	adicionar(X_BIA, 50.0, "Falar com Bia", _falar_bia, func(): return etapa == 0)
	adicionar(X_IRIS, 50.0, "Falar com Íris", _falar_iris, func(): return etapa == 1)
	hud.objetivo("Fale com Bia, a recepcionista")


# ---------------------------------------------------------------- etapas

func _ler_cartaz() -> void:
	await examinar_em(X_CARTAZ)
	await Jogo.dialogo.falar([
		["Narrador", "Cartaz: \"Seus dados de saúde são dados pessoais SENSÍVEIS (LGPD, art. 5º, II e art. 11).\""],
		["Detetive", "Diagnósticos, exames, prontuário... Se vazam, podem gerar discriminação e golpes muito convincentes. Por isso a proteção é maior."],
	])
	Jogo.registrar("cartaz", 5)
	Jogo.anotar("sensivel", "Dado de saúde é sensível",
		"Pela LGPD, dado referente à saúde é dado pessoal sensível (art. 5º, II) e só pode ser tratado nas hipóteses mais restritas do art. 11. Na clínica, prontuários e exames também são protegidos pelo sigilo profissional.")


func _falar_bia() -> void:
	detetive.olhar_para(X_BIA)
	bia.alerta = false
	await Jogo.dialogo.falar([
		["Bia", "Detetive! Que bom que veio. Olha esse SMS que acabou de chegar. Diz que é da Horizonte."],
		["Bia", "Diz que meu plano vai ser cancelado se eu não atualizar o cadastro agora. Eu quase cliquei..."],
		["Detetive", "Fez bem em esperar. Deixa eu examinar com a lupa."],
	])
	await examinar_em(X_BIA)
	var lupa := Lupa.new()
	add_child(lupa)
	await lupa.concluido
	await Jogo.dialogo.falar([
		["Detetive", "Achei %d sinais de golpe nessa mensagem. Bia, não clique em nada." % lupa.achadas.size()],
		["Bia", "Mas e o vazamento? É verdade? Como eu vou saber?"],
		["Detetive", "A Íris, analista de segurança da clínica, está ali. Vamos perguntar a quem sabe."],
	])
	etapa = 1
	iris.alerta = true
	hud.objetivo("Fale com Íris, a analista de segurança")


func _falar_iris() -> void:
	detetive.olhar_para(X_IRIS)
	iris.alerta = false
	await Jogo.dialogo.falar([
		["Íris", "Boa noite, detetive. O vazamento é real: confirmamos no site oficial e no aplicativo da Horizonte."],
		["Íris", "Vazaram nome, CPF, telefone e datas de consulta. Senhas não. Por isso os golpistas tentam pegá-las agora, com mensagens falsas."],
		["Íris", "E atenção: com IA, golpistas escrevem textos sem nenhum erro e até imitam vozes. Mensagem bem escrita não prova nada."],
	])
	Jogo.anotar("ia", "IA a serviço do golpe",
		"Textos sem erros, logotipos perfeitos e até vozes clonadas podem ser feitos com inteligência artificial. Aparência profissional não prova que a mensagem é verdadeira: confirme pelo canal oficial.")
	await Jogo.dialogo.falar([["Íris", "Quero ver se você está afiado. Quatro perguntas rápidas."]])
	await _quiz()
	etapa = 2
	hud.objetivo("Ajude Bia a agir rápido")
	bia.olhar("east")
	await Jogo.dialogo.falar([
		["Bia", "Detetive... preciso contar uma coisa."],
		["Bia", "Semana passada chegou um SMS igualzinho. Eu cliquei. Digitei a senha do app, que é a mesma do meu e-mail, e os dados do cartão."],
		["Íris", "Então não dá para perder tempo. Cada minuto pode virar prejuízo!"],
	])
	var atue := AtueRapido.new()
	add_child(atue)
	await atue.concluido
	etapa = 3
	await Jogo.dialogo.falar([
		["Íris", "Vou registrar o incidente com o nosso encarregado de dados, o DPO, e publicar um alerta nos canais oficiais da Horizonte."],
		["Íris", "E lembre: se a empresa não esclarecer um titular sobre um vazamento comprovado, ele pode recorrer à ANPD."],
	])
	Jogo.anotar("anpd", "Sem resposta? Procure a ANPD",
		"Se o vazamento for comprovado, peça esclarecimentos à organização responsável (o controlador). Se não for atendido, é possível fazer uma denúncia à Autoridade Nacional de Proteção de Dados (ANPD), em gov.br/anpd.")
	await Jogo.dialogo.falar([
		["Bia", "Obrigada, detetive. Da próxima vez eu confirmo antes de clicar."],
		["Detetive", "Caso encerrado. Hora de escrever o relatório."],
	])
	Jogo.som("vitoria")
	Jogo.ir("res://cenas/Relatorio.tscn")


func _quiz() -> void:
	var perguntas := [
		{
			"p": "Bia recebeu o SMS. Qual é o jeito seguro de confirmar se o aviso é verdadeiro?",
			"o": ["Ligar para o número que mandou o SMS", "Abrir o app oficial ou ligar no telefone do cartão do plano", "Responder o SMS perguntando se é verdade"],
			"c": 1,
			"e": "Use um canal que VOCÊ procurou: app oficial, site digitado por você ou o telefone do cartão. O contato da mensagem pode ser do próprio golpista.",
		},
		{
			"p": "Vazamento confirmado. O que vale a pena entender?",
			"o": ["Quem foi o culpado, para expor nas redes", "Nada: se vazou, não há o que fazer", "Quais dados vazaram, quando e o que a empresa fez"],
			"c": 2,
			"e": "Saber quais dados vazaram, quando aconteceu e quais medidas a empresa tomou mostra o que você precisa proteger, e quais medidas ela recomendou seguir.",
		},
		{
			"p": "Por que um vazamento numa clínica é especialmente grave?",
			"o": ["Dado de saúde é dado pessoal sensível pela LGPD", "Não é grave: dado de saúde é público", "Só é grave se vazar o cartão de crédito"],
			"c": 0,
			"e": "Dados de saúde são sensíveis: podem levar a discriminação e a golpes muito convincentes. A LGPD exige proteção maior para eles.",
		},
		{
			"p": "Você trabalha na clínica e percebe um incidente com dados de pacientes. O que faz?",
			"o": ["Fica quieto para não se complicar", "Avisa o encarregado (DPO) e a segurança pelo canal interno", "Manda prints dos dados no grupo da equipe"],
			"c": 1,
			"e": "Incidente se comunica logo ao encarregado de dados e à segurança, pelo canal interno. Espalhar prints aumenta o vazamento; esconder atrasa a resposta.",
		},
	]
	var acertos := 0
	for q in perguntas:
		var primeira := true
		while true:
			var r: int = await Jogo.dialogo.escolher("Íris", q["p"], q["o"])
			if r == int(q["c"]):
				Jogo.som("acerto")
				if primeira:
					acertos += 1
				await Jogo.dialogo.falar([["Íris", ("Isso! " if primeira else "Agora sim. ") + str(q["e"])]])
				break
			Jogo.som("erro")
			primeira = false
			await Jogo.dialogo.falar([["Íris", "Hmm, não. Pense de novo: " + str(q["e"]).split(".")[0] + "."]])
	Jogo.registrar("quiz", acertos * 10)
	Jogo.anotar("entender", "Entenda o vazamento",
		"Procure entender quais dados vazaram, quando o vazamento ocorreu e quais medidas de mitigação a empresa adotou. Depois, execute as medidas que ela recomendar.")
	Jogo.anotar("dpo", "Viu um incidente? Avise o encarregado",
		"Na empresa, incidentes com dados pessoais devem ser comunicados logo ao encarregado (DPO) e à equipe de segurança, pelos canais internos. Nunca espalhe os dados nem esconda o problema.")


# ---------------------------------------------------------------- desenho

func _desenhar_sala(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, LARGURA, CHAO), Color(0.16, 0.22, 0.25))
	ci.draw_rect(Rect2(0, 0, LARGURA, 24), Color(0.1, 0.13, 0.15))
	for x in [120, 330, 540, 730]:
		ci.draw_rect(Rect2(x - 30, 22, 60, 4), Color(0.85, 1.0, 1.0))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 30, 26), Vector2(x + 30, 26), Vector2(x + 70, CHAO), Vector2(x - 70, CHAO)]), Color(0.8, 1.0, 1.0, 0.035))
	ci.draw_rect(Rect2(0, CHAO - 60, LARGURA, 60), Color(0.12, 0.18, 0.2))
	ci.draw_rect(Rect2(0, CHAO - 61, LARGURA, 2), Color(0.25, 0.35, 0.37))
	for y in range(int(CHAO), 360, 12):
		for x in range(0, int(LARGURA), 24):
			var par := (x / 24 + y / 12) % 2 == 0
			ci.draw_rect(Rect2(x, y, 24, 12), Color(0.12, 0.15, 0.17) if par else Color(0.1, 0.12, 0.14))
	ci.draw_rect(Rect2(0, CHAO, LARGURA, 1), Color(0.3, 0.4, 0.42))
	# porta de vidro
	ci.draw_rect(Rect2(186, CHAO - 120, 56, 120), Color(0.08, 0.1, 0.12))
	ci.draw_rect(Rect2(190, CHAO - 116, 24, 116), Color(0.2, 0.3, 0.45, 0.8))
	ci.draw_rect(Rect2(216, CHAO - 116, 24, 116), Color(0.2, 0.3, 0.45, 0.8))
	# cadeiras de espera
	for x in [262, 294, 326]:
		ci.draw_rect(Rect2(x, CHAO - 34, 26, 6), Color(0.2, 0.45, 0.5))
		ci.draw_rect(Rect2(x + 2, CHAO - 54, 22, 20), Color(0.18, 0.4, 0.45))
		ci.draw_rect(Rect2(x + 3, CHAO - 28, 2, 28), Color(0.1, 0.1, 0.12))
		ci.draw_rect(Rect2(x + 21, CHAO - 28, 2, 28), Color(0.1, 0.1, 0.12))
	# cartaz LGPD
	ci.draw_rect(Rect2(300, 104, 64, 84), Color(0.9, 0.92, 0.88))
	ci.draw_rect(Rect2(300, 104, 64, 16), Color(0.2, 0.55, 0.55))
	var f := ThemeDB.fallback_font
	ci.draw_string(f, Vector2(318, 116), "LGPD", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color.WHITE)
	ci.draw_string(f, Vector2(304, 134), "SEUS DADOS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.15, 0.2, 0.25))
	ci.draw_string(f, Vector2(304, 144), "DE SAÚDE SÃO", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.15, 0.2, 0.25))
	ci.draw_string(f, Vector2(304, 156), "SENSÍVEIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.75, 0.15, 0.2))
	for i in 3:
		ci.draw_rect(Rect2(306, 164 + i * 7, 50 - i * 8, 2), Color(0.6, 0.62, 0.6))
	# relógio
	ci.draw_circle(Vector2(420, 84), 13, Color(0.9, 0.92, 0.88))
	ci.draw_arc(Vector2(420, 84), 13, 0, TAU, 24, Color(0.1, 0.1, 0.12), 2.0)
	ci.draw_line(Vector2(420, 84), Vector2(420, 74), Color(0.1, 0.1, 0.12), 2.0)
	ci.draw_line(Vector2(420, 84), Vector2(416, 76), Color(0.1, 0.1, 0.12), 1.0)
	# placa atrás do balcão
	ci.draw_rect(Rect2(526, 96, 190, 32), Color(0.06, 0.1, 0.11))
	ci.draw_rect(Rect2(526, 96, 190, 32), Color(0.4, 1.0, 0.9, 0.5), false, 1.0)
	# vaso
	ci.draw_rect(Rect2(372, CHAO - 22, 16, 22), Color(0.4, 0.25, 0.2))
	for i in 5:
		ci.draw_rect(Rect2(366 + i * 6, CHAO - 44 + (i % 2) * 6, 4, 24), Color(0.15, 0.45 + i * 0.04, 0.25))


func _desenhar_janela(ci: CanvasItem) -> void:
	var r := Rect2(24, 80, 140, 150)
	ci.draw_rect(r.grow(4), Color(0.08, 0.1, 0.12))
	ci.draw_rect(r, Color(0.05, 0.06, 0.13))
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var x := r.position.x
	while x < r.end.x:
		var w := rng.randf_range(14, 30)
		var h := rng.randf_range(50, 130)
		ci.draw_rect(Rect2(x, r.end.y - h, minf(w, r.end.x - x), h), Color(0.09, 0.09, 0.17))
		for j in 6:
			var jx := x + rng.randf_range(2, maxf(3, w - 4))
			var jy := r.end.y - rng.randf_range(6, h - 4)
			if jx < r.end.x - 2:
				ci.draw_rect(Rect2(jx, jy, 2, 2), Color(1, 0.75, 0.45, 0.7))
		x += w + 2
	var t := Time.get_ticks_msec() / 1000.0
	for i in 40:
		var gx := r.position.x + fmod(i * 37.3 - t * 40.0 + 500.0, r.size.x)
		var gy := r.position.y + fmod(i * 53.7 + t * 260.0, r.size.y - 8)
		ci.draw_line(Vector2(gx, gy), Vector2(gx + 1, gy + 7), Color(0.6, 0.75, 0.95, 0.4), 1.0)
	ci.draw_rect(Rect2(r.position.x + r.size.x / 2 - 1, r.position.y, 3, r.size.y), Color(0.08, 0.1, 0.12))
	ci.draw_rect(Rect2(r.position.x, r.position.y + 70, r.size.x, 3), Color(0.08, 0.1, 0.12))


func _desenhar_servidor(ci: CanvasItem) -> void:
	var x := 726.0
	ci.draw_rect(Rect2(x, CHAO - 120, 44, 120), Color(0.07, 0.08, 0.1))
	ci.draw_rect(Rect2(x, CHAO - 120, 44, 120), Color(0.25, 0.3, 0.35), false, 1.0)
	var t := Time.get_ticks_msec() / 250
	for i in 9:
		var y := CHAO - 112 + i * 12
		ci.draw_rect(Rect2(x + 4, y, 36, 9), Color(0.12, 0.13, 0.16))
		var a := 1.0 if (t + i * 3) % 5 != 0 else 0.2
		ci.draw_rect(Rect2(x + 30, y + 3, 2, 2), Color(0.3, 1.0, 0.5, a))
		ci.draw_rect(Rect2(x + 34, y + 3, 2, 2), Color(1.0, 0.7, 0.2, 1.2 - a))


func _desenhar_balcao(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(520, CHAO - 44, 150, 44), Color(0.82, 0.86, 0.84))
	ci.draw_rect(Rect2(516, CHAO - 48, 158, 6), Color(0.95, 0.97, 0.96))
	ci.draw_rect(Rect2(520, CHAO - 30, 150, 4), Color(0.3, 0.7, 0.7))
	ci.draw_rect(Rect2(600, CHAO - 72, 34, 22), Color(0.1, 0.1, 0.12))
	ci.draw_rect(Rect2(602, CHAO - 70, 30, 18), Color(0.3, 0.55, 0.7))
	ci.draw_rect(Rect2(614, CHAO - 50, 6, 4), Color(0.1, 0.1, 0.12))
