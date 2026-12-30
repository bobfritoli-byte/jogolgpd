extends Cena
## Recepção da Clínica Horizonte: o SMS da Bia (lupa), as perguntas da Íris
## e a corrida contra o relógio depois da confissão da Bia.

const LARGURA := 880.0
const CHAO := 300.0
const X_CARTAZ := 330.0
const X_BIA := 466.0
const X_IRIS := 795.0
const X_TI := 672.0
const PASTA := "res://assets/cenario/clinica/"
const JANELA := Rect2(30, 148, 112, 128)
## Móveis: [imagem, x da esquerda, z]. Os personagens ficam nos z 4 e 5.
const MOVEIS := [
	["planta", 1, 1], ["bebedouro", 148, 1], ["cadeiras", 266, 1], ["mesinha", 351, 1],
	["planta", 394, 1], ["totem", 427, 1], ["balcao", 494, 3],
]
## Quem espera atendimento: [imagem, x do meio do assento].
const PACIENTES := [["paciente_rapaz", 281], ["paciente_senhora", 334]]

var bia: Npc
var iris: Npc
var etapa := 0


func _ready() -> void:
	Jogo.ambiente(-16.0)
	add_child(Desenho.new(_desenhar_janela, 0.0, true))
	_sala()
	add_child(Desenho.new(_desenhar_parede))
	_sala_ti()
	var placa := Neon.new("CLÍNICA HORIZONTE", Color(0.4, 1.0, 0.9), 13, false, false)
	placa.position = Vector2(571 - round(placa.largura() / 2.0), 118)
	placa.material = Atmosfera.sem_sombra()
	add_child(placa)

	var clima := Atmosfera.new().montar_interior(Color(0.74, 0.77, 0.83))
	add_child(clima)
	for x in [123, 333, 548, 759]:
		clima.luz(Vector2(x, 130), Color(0.8, 0.97, 1.0), 170.0, 0.55, 0.0, 0.0)
	clima.luz(Vector2(123, 26), Color(0.8, 0.97, 1.0), 60.0, 0.0, 0.0, 0.3)
	clima.luz(Vector2(333, 26), Color(0.8, 0.97, 1.0), 60.0, 0.0, 0.0, 0.3)
	# esta lâmpada está com mau contato
	clima.luz(Vector2(548, 26), Color(0.8, 0.97, 1.0), 60.0, 0.0, 0.35, 0.3)
	clima.luz(Vector2(759, 26), Color(0.8, 0.97, 1.0), 60.0, 0.0, 0.0, 0.3)
	clima.luz(Vector2(571, 114), Color(0.4, 1.0, 0.9), 110.0, 0.7, 0.0, 0.22, placa)
	clima.luz(Vector2(86, 215), Color(0.45, 0.55, 1.0), 90.0, 0.35, 0.25, 0.0)
	clima.luz(Vector2(X_TI + 110, 235), Color(0.45, 0.7, 1.0), 115.0, 0.75, 0.1, 0.0)
	clima.luz(Vector2(X_TI + 96, 158), Color(0.35, 0.8, 1.0), 60.0, 0.5, 0.0, 0.22)

	bia = Npc.new().configurar("recepcionista", "west")
	bia.position = Vector2(X_BIA, CHAO)
	bia.z_index = 4
	bia.alerta = true
	add_child(bia)
	iris = Npc.new().configurar("informante", "west")
	iris.position = Vector2(X_IRIS, CHAO + 16)  # à frente do vidro, mais perto da tela
	iris.z_index = 6
	add_child(iris)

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
		["Íris", "Vou registrar o incidente com a nossa encarregada de dados, a Juliana, que é a DPO da clínica, e publicar um alerta nos canais oficiais da Horizonte."],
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
	await Jogo.quiz("Íris", perguntas, "quiz", "incidentes")
	Jogo.anotar("entender", "Entenda o vazamento",
		"Procure entender quais dados vazaram, quando o vazamento ocorreu e quais medidas de mitigação a empresa adotou. Depois, execute as medidas que ela recomendar.")
	Jogo.anotar("dpo", "Viu um incidente? Avise o encarregado",
		"Na empresa, incidentes com dados pessoais devem ser comunicados logo ao encarregado (DPO) e à equipe de segurança, pelos canais internos. Nunca espalhe os dados nem esconda o problema.")


# ---------------------------------------------------------------- desenho

## Parede, piso e móveis em pixel art. Os vidros da janela são transparentes:
## a cidade e a chuva são desenhadas atrás.
func _sala() -> void:
	for camada in ["sala", "sala_luz"]:
		var spr := Sprite2D.new()
		spr.texture = load(PASTA + camada + ".png")
		spr.centered = false
		if camada == "sala_luz":
			spr.material = Atmosfera.sem_sombra()
		add_child(spr)
	for p in PACIENTES:
		var gente := Sprite2D.new()
		gente.texture = load(PASTA + p[0] + ".png")
		gente.centered = false
		gente.position = Vector2(p[1] - 30, CHAO + 4 - gente.texture.get_height())
		gente.z_index = 2
		add_child(gente)
	for m in MOVEIS:
		var tex: Texture2D = load(PASTA + m[0] + ".png")
		var movel := Node2D.new()
		movel.position = Vector2(m[1] + tex.get_width() / 2.0, CHAO + 1)
		movel.z_index = m[2]
		add_child(movel)
		var meia := tex.get_width() / 2.0
		movel.add_child(Desenho.new(func(ci):
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, minf(0.25, 5.0 / meia)))
			ci.draw_circle(Vector2.ZERO, meia + 3.0, Color(0, 0.02, 0.05, 0.35))
			ci.draw_set_transform(Vector2.ZERO)))
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.position = Vector2(-meia, -tex.get_height())
		movel.add_child(spr)


## Salinha de TI: fundo escuro, servidor e bancada, o vidro por cima e a placa.
func _sala_ti() -> void:
	var sala := Node2D.new()
	sala.position = Vector2(X_TI, CHAO)
	sala.z_index = 1
	add_child(sala)
	sala.add_child(Desenho.new(func(ci):
		ci.draw_rect(Rect2(3, -121, 186, 120), Color(0.13, 0.17, 0.25))
		for x in range(24, 189, 24):
			ci.draw_rect(Rect2(x, -121, 1, 112), Color(0.1, 0.13, 0.2))
		ci.draw_rect(Rect2(3, -101, 186, 3), Color(0.2, 0.25, 0.34))  # eletrocalha
		ci.draw_rect(Rect2(90, -112, 3, 14), Color(0.2, 0.4, 0.75))
		ci.draw_rect(Rect2(95, -112, 2, 14), Color(0.75, 0.6, 0.2))
		ci.draw_rect(Rect2(3, -9, 186, 9), Color(0.24, 0.29, 0.38))))
	for m in [["servidor", 73, -3], ["ti_nobreak", 18, -6], ["ti_ar", 131, -92], ["ti_mesa", 127, -5], ["ti_cadeira", 142, -3]]:
		var spr := Sprite2D.new()
		spr.texture = load(PASTA + m[0] + ".png")
		spr.centered = false
		spr.position = Vector2(m[1], m[2] - spr.texture.get_height())
		sala.add_child(spr)
	var brilhos := Desenho.new(_desenhar_brilhos_ti, 0.0, true)
	brilhos.material = Atmosfera.sem_sombra()
	sala.add_child(brilhos)
	var vidro := Sprite2D.new()
	vidro.texture = load(PASTA + "ti_vidro.png")
	vidro.centered = false
	vidro.position = Vector2(0, 1 - vidro.texture.get_height())
	sala.add_child(vidro)
	var frente := Desenho.new(_desenhar_placa_ti)
	frente.material = Atmosfera.sem_sombra()
	sala.add_child(frente)


## Telas e luzinhas do servidor (atrás do vidro) e o reflexo do vidro.
func _desenhar_brilhos_ti(ci: CanvasItem) -> void:
	var t := Time.get_ticks_msec() / 250
	for i in 11:
		var a := 1.0 if (t + i * 3) % 5 != 0 else 0.15
		ci.draw_rect(Rect2(102, -106 + i * 9, 1, 1), Color(0.35, 1.0, 0.5, a))
		ci.draw_rect(Rect2(104, -106 + i * 9, 1, 1), Color(1.0, 0.7, 0.2, 1.1 - a))
	for tela in [Rect2(133, -49, 20, 13), Rect2(158, -49, 20, 13)]:
		ci.draw_rect(tela, Color(0.08, 0.2, 0.32))
		for k in 5:
			var w := 5 + (k * 7 + int(tela.position.x)) % 11
			ci.draw_rect(Rect2(tela.position + Vector2(2, 1 + k * 2.4), Vector2(w, 1)), Color(0.45, 0.95, 0.8, 0.85) if k % 3 else Color(1.0, 0.75, 0.35, 0.9))
	ci.draw_rect(Rect2(34, -17, 4, 2), Color(0.4, 1.0, 0.5))
	for v in [[66, 121, -117, -10], [127, 180, -117, -10], [12, 47, -89, -7]]:
		var x0: float = v[0]
		var x1: float = v[1]
		var alt: float = v[3] - v[2]
		ci.draw_rect(Rect2(x0, v[2], x1 - x0, alt), Color(0.5, 0.75, 1.0, 0.05))
		for f in [[0.45, 9.0], [0.78, 4.0]]:
			var c: float = lerpf(x0, x1, f[0])
			var pts := PackedVector2Array()
			for p in [Vector2(c, v[2]), Vector2(c + f[1], v[2]), Vector2(c + f[1] - alt * 0.3, v[3]), Vector2(c - alt * 0.3, v[3])]:
				pts.append(Vector2(clampf(p.x, x0, x1), p.y))
			ci.draw_colored_polygon(pts, Color(0.8, 0.92, 1.0, 0.07))


func _desenhar_placa_ti(ci: CanvasItem) -> void:
	var r := Rect2(73, -157, 46, 24)
	ci.draw_rect(r, Color(0.04, 0.09, 0.14))
	ci.draw_rect(r, Color(0.35, 0.8, 1.0, 0.9), false, 1.0)
	var f := ThemeDB.fallback_font
	var w := f.get_string_size("TI", HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	ci.draw_string(f, Vector2(96 - w / 2.0, -139), "TI", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.75, 0.95, 1.0))
	ci.draw_rect(Rect2(83, -133, 2, 3), Color(0.15, 0.2, 0.28))
	ci.draw_rect(Rect2(107, -133, 2, 3), Color(0.15, 0.2, 0.28))
	ci.draw_rect(Rect2(57, -49, 2, 1), Color(1.0, 0.25, 0.2))  # leitor de crachá travado


func _desenhar_parede(ci: CanvasItem) -> void:
	# noite do lado de fora da porta de vidro
	for x in [181, 221]:
		ci.draw_rect(Rect2(x, 208, 32, 85), Color(0.04, 0.06, 0.16, 0.5))
		for l in [[4, 22, Color(1, 0.8, 0.45, 0.8)], [12, 40, Color(1, 0.35, 0.6, 0.7)], [21, 14, Color(1, 0.8, 0.45, 0.6)], [25, 52, Color(0.4, 0.8, 1, 0.7)], [8, 63, Color(1, 0.7, 0.3, 0.7)]]:
			ci.draw_rect(Rect2(x + l[0], 208 + l[1], 2, 2), l[2])
			ci.draw_rect(Rect2(x + l[0] - 1, 207 + l[1], 4, 4), Color(l[2], 0.18))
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
	ci.draw_rect(Rect2(476, 96, 190, 32), Color(0.06, 0.1, 0.11))
	ci.draw_rect(Rect2(476, 96, 190, 32), Color(0.4, 1.0, 0.9, 0.5), false, 1.0)


func _desenhar_janela(ci: CanvasItem) -> void:
	var r := JANELA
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
		var gx := r.position.x + fmod(i * 23.7 - t * 40.0 + 500.0, r.size.x)
		var gy := r.position.y + fmod(i * 53.7 + t * 260.0, r.size.y - 8)
		ci.draw_line(Vector2(gx, gy), Vector2(gx + 1, gy + 7), Color(0.6, 0.75, 0.95, 0.4), 1.0)
