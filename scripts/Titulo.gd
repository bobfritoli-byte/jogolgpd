extends Node2D
## Tela de título com a rua chuvosa, o detetive e o menu.

var _janela: PanelContainer


func _ready() -> void:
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
	sub.text = "Caso 2 · O Comunicado Suspeito"
	sub.position = Vector2(256, 92)
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(1, 0.5, 0.55))
	ui.add_child(sub)

	var menu := VBoxContainer.new()
	menu.position = Vector2(300, 140)
	menu.custom_minimum_size = Vector2(240, 0)
	menu.add_theme_constant_override("separation", 8)
	ui.add_child(menu)
	var opcoes := [
		["Começar investigação", _comecar],
		["Como jogar", _como_jogar],
		["Sobre o jogo", _sobre],
	]
	for o in opcoes:
		var b := Button.new()
		b.text = o[0]
		b.add_theme_font_size_override("font_size", 14)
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


func _comecar() -> void:
	Jogo.som("blip")
	Jogo.ambiente(-4.0)
	Jogo.reiniciar()
	Jogo.ir("res://cenas/Rua.tscn")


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
		"• Andar: A/D ou setas (no celular, botões < e >).\n• Investigar e conversar: E, Espaço ou clique no balão que aparece.\n• Escolhas: clique ou use as teclas 1, 2, 3.\n• Caderno de pistas: Tab. Tudo o que você aprende fica anotado lá.\n• Na lupa e no \"Atue rapidamente\", use o mouse ou o toque.\n\nSua missão: descobrir se o comunicado sobre o vazamento é golpe e ajudar a vítima a agir rápido. No fim, você recebe um relatório com nota e um resumo para revisar.")


func _sobre() -> void:
	_mostrar("Sobre o jogo",
		"Detetive LGPD é um jogo educativo sobre vazamento de dados, golpes digitais e a Lei Geral de Proteção de Dados (LGPD).\n\n" + Jogo.FONTE + "\n\nA Horizonte Saúde, a Clínica Horizonte, Nova Aurora e todas as pessoas do jogo são fictícias.\n\nPersonagens em pixel art gerados com PixelLab. Feito com Godot Engine 4.3.")
