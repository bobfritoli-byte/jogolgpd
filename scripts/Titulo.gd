extends Node2D
## Tela de título com a rua chuvosa, o detetive e o menu.

var _janela: PanelContainer


func _ready() -> void:
	if not Jogo.participante.has("id"):
		Jogo.ir.call_deferred("res://cenas/Cadastro.tscn")
		return
	add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0)))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 11, -20, 660, 250, 70, 190, Color(0.07, 0.07, 0.14), Color(0.95, 0.7, 0.45, 0.45), 0.18)))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 23, -20, 660, 296, 60, 170, Color(0.1, 0.1, 0.18), Color(0.95, 0.75, 0.5, 0.6), 0.22)))
	add_child(Desenho.new(func(ci): Cenarios.calcada_e_rua(ci, 640.0, 306.0)))
	add_child(Desenho.new(_frente))
	var det := Detetive.new()
	det.position = Vector2(150, 306)
	det.set_process(false)
	add_child(det)
	add_child(Chuva.new())

	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var titulo := Label.new()
	titulo.text = "DETETIVE LGPD"
	titulo.position = Vector2(250, 40)
	titulo.add_theme_font_size_override("font_size", 40)
	titulo.add_theme_color_override("font_color", Color(0.75, 1.0, 0.97))
	titulo.add_theme_color_override("font_shadow_color", Color(0.25, 0.9, 0.85, 0.45))
	titulo.add_theme_constant_override("shadow_offset_x", 0)
	titulo.add_theme_constant_override("shadow_offset_y", 0)
	titulo.add_theme_constant_override("shadow_outline_size", 10)
	ui.add_child(titulo)
	var sub := Label.new()
	sub.text = "Investigações sobre dados, golpes e LGPD"
	if Jogo.participante.has("nome"):
		sub.text = "Olá, %s · %s" % [Jogo.participante["nome"], Jogo.participante.get("origem", "")]
	sub.position = Vector2(256, 92)
	sub.size = Vector2(380, 20)
	sub.clip_text = true
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(1, 0.5, 0.55))
	ui.add_child(sub)

	var menu := VBoxContainer.new()
	menu.position = Vector2(290, 124)
	menu.custom_minimum_size = Vector2(300, 0)
	menu.add_theme_constant_override("separation", 6)
	ui.add_child(menu)
	var jogar := Button.new()
	var feitos := 0
	for c in Jogo.casos:
		if Jogo.melhores.has(c):
			feitos += 1
	jogar.text = "Jogar  (%d de %d casos resolvidos)" % [feitos, Jogo.casos.size()]
	jogar.add_theme_font_size_override("font_size", 14)
	jogar.pressed.connect(_ir_casos)
	menu.add_child(jogar)
	var opcoes := [
		["Ranking dos detetives", _ir_ranking],
		["Como jogar", _como_jogar],
		["Sobre o jogo", _sobre],
		["Trocar participante", _trocar],
	]
	for o in opcoes:
		var b := Button.new()
		b.text = o[0]
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(o[1])
		menu.add_child(b)
	(menu.get_child(0) as Button).call_deferred("grab_focus")

	var rodape := Label.new()
	rodape.text = "Jogo educativo sobre vazamento de dados e LGPD · empresas e pessoas fictícias"
	rodape.position = Vector2(0, 342)
	rodape.size = Vector2(640, 14)
	rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rodape.add_theme_font_size_override("font_size", 9)
	rodape.add_theme_color_override("font_color", Color(0.6, 0.65, 0.7))
	ui.add_child(rodape)

	_janela = PanelContainer.new()
	_janela.position = Vector2(90, 60)
	_janela.custom_minimum_size = Vector2(460, 0)
	_janela.visible = false
	ui.add_child(_janela)


func _frente(ci: CanvasItem) -> void:
	Cenarios.poste(ci, 70, 302)
	Cenarios.poca(ci, Vector2(200, 338), 60, Color(0.4, 1, 0.9))
	Cenarios.reflexo(ci, 40, 300, Color(0.4, 1, 0.9), 306.0)


func _fechar() -> void:
	_janela.visible = false
	Jogo.som("blip")


func _comecar(caso := 2) -> void:
	Jogo.som("blip")
	Jogo.ambiente(-4.0)
	Jogo.caso = caso
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])


func _ir_casos() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Casos.tscn")


func _ir_ranking() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Ranking.tscn")


func _trocar() -> void:
	Jogo.som("blip")
	Jogo.sair_participante()
	Jogo.ir("res://cenas/Cadastro.tscn")


func _mostrar(titulo: String, texto: String) -> void:
	Jogo.som("blip")
	for c in _janela.get_children():
		c.queue_free()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_janela.add_child(v)
	var t := Label.new()
	t.text = titulo
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	t.add_theme_font_size_override("font_size", 15)
	v.add_child(t)
	var tx := Label.new()
	tx.text = texto
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tx.custom_minimum_size = Vector2(444, 0)
	tx.add_theme_font_size_override("font_size", 11)
	v.add_child(tx)
	var b := Button.new()
	b.text = "Fechar"
	b.pressed.connect(_fechar)
	v.add_child(b)
	_janela.visible = true
	b.call_deferred("grab_focus")


func _como_jogar() -> void:
	_mostrar("Como jogar",
		"• Escolha um caso em Jogar. São %d casos, incluindo golpes com inteligência artificial.
• Andar: A/D ou setas (no celular, botões < e >).\n• Investigar e conversar: E, Espaço ou clique no balão que aparece.\n• Escolhas: clique ou use as teclas 1, 2, 3.\n• Caderno de pistas: Tab. Tudo o que você aprende fica anotado lá.\n• Na lupa e no \"Atue rapidamente\", use o mouse ou o toque.\n\nEm cada caso você investiga um golpe ou incidente com dados pessoais e ajuda as pessoas a agir certo. No fim, você recebe um relatório com nota, percentual de acertos e um resumo para revisar. Cada pergunta conta: o percentual considera só o acerto de primeira." % Jogo.casos.size())


func _sobre() -> void:
	_mostrar("Sobre o jogo",
		"Detetive LGPD é um jogo educativo sobre vazamento de dados, golpes digitais e a Lei Geral de Proteção de Dados (LGPD).\n\n" + str(Jogo.CASOS_BASE[2]["fonte"]) + "\n\n" + str(Jogo.CASOS_BASE[3]["fonte"]) + "\n\nA Horizonte Saúde, a Clínica Horizonte, Nova Aurora e todas as pessoas do jogo são fictícias.\n\nPersonagens em pixel art gerados com PixelLab. Feito com Godot Engine 4.3.")
