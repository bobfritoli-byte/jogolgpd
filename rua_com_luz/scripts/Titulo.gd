extends Node2D
## Tela de título: a rua ao fundo (Abertura.gd) e o menu.

var _janela: PanelContainer


func _ready() -> void:
	if not Jogo.participante.has("id"):
		Jogo.ir.call_deferred("res://cenas/Cadastro.tscn")
		return
	Jogo.ambiente(-8.0)
	var fundo := Abertura.new()
	add_child(fundo)

	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var painel := PanelContainer.new()
	painel.position = Vector2(356, 66)
	painel.visible = false
	ui.add_child(painel)
	var menu := VBoxContainer.new()
	menu.custom_minimum_size = Vector2(240, 0)
	menu.add_theme_constant_override("separation", 6)
	painel.add_child(menu)
	for l in [["Olá, %s" % Jogo.participante.get("nome", "detetive"), 14, Color(0.75, 1.0, 0.97)], [str(Jogo.participante.get("origem", "")), 10, Color(1, 0.5, 0.55)]]:
		var ola := Label.new()
		ola.text = l[0]
		ola.custom_minimum_size = Vector2(240, 0)
		ola.clip_text = true
		ola.add_theme_font_size_override("font_size", l[1])
		ola.add_theme_color_override("font_color", l[2])
		menu.add_child(ola)
	var jogar := Button.new()
	var feitos := 0
	for c in Jogo.casos:
		if Jogo.melhores.has(c):
			feitos += 1
	jogar.text = "Jogar  (%d de %d casos)" % [feitos, Jogo.casos.size()]
	jogar.add_theme_font_size_override("font_size", 14)
	Abertura.destacar(jogar)
	jogar.pressed.connect(_ir_casos)
	menu.add_child(jogar)
	var opcoes := [
		["Perseguição: a fuga do vazador", _perseguir],
		["Ranking dos detetives", _ir_ranking],
		["Como jogar", _como_jogar],
		["Sobre o jogo", _sobre],
		["Trocar participante", _trocar],
	]
	if not DisplayServer.is_touchscreen_available():
		opcoes.insert(1, ["Perseguição 3D (protótipo, computador)", _perseguir_3d])
	for o in opcoes:
		var b := Button.new()
		b.text = o[0]
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(o[1])
		menu.add_child(b)
	fundo.pronto.connect(func():
		Abertura.deslizar(painel)
		jogar.grab_focus())

	var rodape := Label.new()
	rodape.text = "Jogo educativo sobre vazamento de dados e LGPD · empresas e pessoas fictícias"
	rodape.position = Vector2(0, 342)
	rodape.size = Vector2(640, 14)
	rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rodape.add_theme_font_size_override("font_size", 9)
	rodape.add_theme_color_override("font_color", Color(0.72, 0.78, 0.84))
	rodape.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 0.9))
	rodape.add_theme_constant_override("outline_size", 4)
	ui.add_child(rodape)

	_janela = PanelContainer.new()
	_janela.position = Vector2(90, 60)
	_janela.custom_minimum_size = Vector2(460, 0)
	_janela.visible = false
	ui.add_child(_janela)


func _fechar() -> void:
	_janela.visible = false
	Jogo.som("blip")


func _comecar(caso := 2) -> void:
	Jogo.som("blip")
	Jogo.ambiente(-4.0)
	Jogo.caso = caso
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])


func _perseguir() -> void:
	Jogo.som("blip")
	Perseguicao3D.veio_daqui = false
	Jogo.ir("res://cenas/Perseguicao.tscn")


func _perseguir_3d() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Perseguicao3D.tscn")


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
