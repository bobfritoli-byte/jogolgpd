extends Cena
## Caso 3 · sala da encarregada de dados (Juliana): o plano de resposta ao
## incidente e a comunicação à ANPD e aos pacientes.

const LARGURA := 680.0
const CHAO := 300.0
const X_ESTANTE := 130.0
const X_QUADRO := 330.0
const X_JULIANA := 520.0


var juliana: Npc


func _ready() -> void:
	Jogo.ambiente(-16.0)
	add_child(Desenho.new(_desenhar_sala))
	add_child(Desenho.new(_desenhar_janela, 0.0, true))
	juliana = Npc.new().configurar("juliana", "west")
	juliana.position = Vector2(X_JULIANA, CHAO)
	juliana.z_index = 4
	juliana.alerta = true
	add_child(juliana)
	var mesa := Desenho.new(_desenhar_mesa)
	mesa.z_index = 3
	add_child(mesa)

	preparar(LARGURA, 60.0, CHAO)
	adicionar(X_ESTANTE, 44.0, "Ver a estante", _ver_estante)
	adicionar(X_QUADRO, 50.0, "Ler o quadro branco", _ler_quadro)
	adicionar(X_JULIANA, 52.0, "Falar com Juliana", _falar_juliana, func(): return juliana.alerta)
	hud.objetivo("Fale com Juliana, a encarregada de dados")


func _ver_estante() -> void:
	detetive.olhar_para(X_ESTANTE)
	await Jogo.dialogo.falar([
		["Narrador", "Pastas na estante: \"LGPD\", \"Registro de incidentes\", \"Relatório de impacto (RIPD)\", \"Contratos com fornecedores\"."],
		["Detetive", "Organizada. Quem documenta bem responde rápido quando algo dá errado."],
	])


func _ler_quadro() -> void:
	await examinar_em(X_QUADRO)
	await Jogo.dialogo.falar([
		["Narrador", "No quadro branco, com a letra da Juliana: \"INCIDENTE: conter, investigar, registrar, avaliar o risco, comunicar, aprender.\""],
		["Narrador", "Num canto, circulado em vermelho: \"ANPD: 3 dias úteis!\""],
	])


func _falar_juliana() -> void:
	detetive.olhar_para(X_JULIANA)
	juliana.alerta = false
	await Jogo.dialogo.falar([
		["Juliana", "Detetive, obrigada por vir. A Íris já me passou tudo: acesso remoto, senha e código do plantonista, agenda de uns 300 pacientes aberta."],
		["Juliana", "Isso é um incidente de segurança com dados pessoais, e com dados de saúde. Vamos montar o plano de resposta juntos, na ordem certa."],
	])
	var plano := PlanoResposta.new()
	add_child(plano)
	await plano.concluido
	await Jogo.dialogo.falar([
		["Juliana", "Como a agenda tinha tipos de exame, há risco relevante para os pacientes: golpes, constrangimento, discriminação."],
		["Juliana", "Então a clínica comunica a ANPD e os pacientes afetados. Pelo regulamento da ANPD, o prazo é de 3 dias úteis."],
		["Juliana", "A carta aos pacientes diz o que aconteceu, quais dados foram afetados, os riscos, o que já fizemos e como falar comigo."],
		["Detetive", "E diz também que a clínica nunca liga pedindo senha, código ou pagamento. Os golpistas vão tentar usar essa agenda."],
		["Juliana", "Exatamente. E ninguém aqui vai ser punido por ter caído no golpe. Quem avisa rápido ajuda a clínica a se proteger."],
	])
	Jogo.anotar("culpa", "Errou? Avise rápido",
		"Qualquer pessoa pode cair num golpe bem feito. O que faz diferença é avisar logo a TI e a encarregada de dados. Esconder o erro dá tempo ao golpista.")
	await Jogo.dialogo.falar([
		["Detetive", "Caso encerrado. Hora de escrever o relatório."],
	])
	Jogo.som("vitoria")
	Jogo.ir("res://cenas/Relatorio.tscn")


# ---------------------------------------------------------------- desenho

func _desenhar_sala(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, LARGURA, CHAO), Color(0.24, 0.22, 0.26))
	ci.draw_rect(Rect2(0, 0, LARGURA, 20), Color(0.15, 0.14, 0.17))
	ci.draw_rect(Rect2(300, 18, 80, 4), Color(1.0, 0.95, 0.85))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(300, 22), Vector2(380, 22), Vector2(430, CHAO), Vector2(250, CHAO)]), Color(1.0, 0.95, 0.85, 0.035))
	ci.draw_rect(Rect2(0, CHAO - 54, LARGURA, 54), Color(0.2, 0.18, 0.22))
	for y in range(int(CHAO), 360, 9):
		ci.draw_rect(Rect2(0, y, LARGURA, 8), Color(0.18, 0.2, 0.26) if (y / 9) % 2 == 0 else Color(0.16, 0.18, 0.24))
	ci.draw_rect(Rect2(0, CHAO, LARGURA, 1), Color(0.4, 0.38, 0.45))
	# estante com pastas
	ci.draw_rect(Rect2(70, CHAO - 170, 120, 170), Color(0.3, 0.2, 0.14))
	var cores := [Color(0.2, 0.45, 0.55), Color(0.7, 0.25, 0.25), Color(0.85, 0.7, 0.3), Color(0.3, 0.55, 0.35), Color(0.45, 0.35, 0.6)]
	for prat in 4:
		var y := CHAO - 164 + prat * 41
		ci.draw_rect(Rect2(74, y + 34, 112, 4), Color(0.22, 0.14, 0.1))
		for i in 9:
			var h := 26.0 + float((i * 7 + prat * 3) % 8)
			ci.draw_rect(Rect2(78 + i * 12, y + 34 - h, 10, h), cores[(i + prat) % cores.size()])
			ci.draw_rect(Rect2(80 + i * 12, y + 34 - h + 6, 6, 3), Color(0.95, 0.95, 0.9))
	# quadro branco
	ci.draw_rect(Rect2(266, 86, 132, 88), Color(0.93, 0.95, 0.95))
	ci.draw_rect(Rect2(266, 86, 132, 88), Color(0.55, 0.58, 0.6), false, 2.0)
	var f := ThemeDB.fallback_font
	ci.draw_string(f, Vector2(272, 100), "INCIDENTE:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.15, 0.25, 0.6))
	var linhas := ["1 conter", "2 investigar", "3 registrar", "4 avaliar risco", "5 comunicar"]
	for i in linhas.size():
		ci.draw_string(f, Vector2(274, 112 + i * 11), linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.2, 0.2, 0.25))
	ci.draw_string(f, Vector2(340, 160), "ANPD 3d", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.8, 0.1, 0.15))
	ci.draw_arc(Vector2(360, 157), 22, 0, TAU, 20, Color(0.8, 0.1, 0.15), 1.0)
	# certificado na parede
	ci.draw_rect(Rect2(600, 96, 50, 38), Color(0.6, 0.45, 0.25))
	ci.draw_rect(Rect2(604, 100, 42, 30), Color(0.95, 0.92, 0.82))
	ci.draw_string(f, Vector2(608, 113), "LGPD", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.4, 0.3, 0.1))
	ci.draw_circle(Vector2(634, 122), 4, Color(0.85, 0.65, 0.2))
	# planta
	ci.draw_rect(Rect2(626, CHAO - 26, 20, 26), Color(0.55, 0.3, 0.22))
	for i in 6:
		ci.draw_rect(Rect2(618 + i * 6, CHAO - 56 + (i % 2) * 8, 4, 32), Color(0.2, 0.5 + i * 0.03, 0.3))


func _desenhar_janela(ci: CanvasItem) -> void:
	var r := Rect2(206, 70, 44, 110)
	ci.draw_rect(r.grow(4), Color(0.15, 0.14, 0.17))
	ci.draw_rect(r, Color(0.42, 0.5, 0.6))
	var t := Time.get_ticks_msec() / 1000.0
	for i in 14:
		var gx := r.position.x + fmod(i * 17.3 - t * 20.0 + 500.0, r.size.x)
		var gy := r.position.y + fmod(i * 47.9 + t * 220.0, r.size.y - 8)
		ci.draw_line(Vector2(gx, gy), Vector2(gx + 1, gy + 7), Color(0.85, 0.9, 1.0, 0.5), 1.0)


func _desenhar_mesa(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(540, CHAO - 44, 90, 7), Color(0.4, 0.27, 0.18))
	ci.draw_rect(Rect2(544, CHAO - 37, 6, 37), Color(0.3, 0.2, 0.13))
	ci.draw_rect(Rect2(620, CHAO - 37, 6, 37), Color(0.3, 0.2, 0.13))
	ci.draw_rect(Rect2(570, CHAO - 56, 30, 12), Color(0.15, 0.15, 0.17))
	ci.draw_rect(Rect2(572, CHAO - 55, 26, 9), Color(0.4, 0.6, 0.75))
	ci.draw_rect(Rect2(604, CHAO - 48, 18, 4), Color(0.95, 0.95, 0.9))
	ci.draw_rect(Rect2(606, CHAO - 52, 16, 4), Color(0.9, 0.9, 0.85))
