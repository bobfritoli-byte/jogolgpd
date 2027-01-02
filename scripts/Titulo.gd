extends Node2D
## Tela inicial: a rua ao fundo (Abertura.gd) e as três portas do jogo.

var _janela: PanelContainer


## Num treinamento de empresa, ligue detetive/cadastro_obrigatorio no projeto
## para voltar a pedir a ficha antes de jogar.
func _ready() -> void:
	if ProjectSettings.get_setting("detetive/cadastro_obrigatorio", false) and not Jogo.participante.has("id"):
		Jogo.ir.call_deferred("res://cenas/Cadastro.tscn")
		return
	Jogo.ambiente(-8.0)
	var fundo := Abertura.new()
	add_child(fundo)

	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var menu := Control.new()
	menu.position = Vector2(318, 12)
	menu.size = Vector2(312, 326)
	menu.visible = false
	ui.add_child(menu)
	var ids: Array = Jogo.casos.keys()
	var feitos := ids.filter(func(c): return Jogo.melhores.has(c)).size()
	var portas := [
		["Modo História", "Ande pela cidade, procure pistas e siga o vazamento até o culpado", "6 FASES · COM PERSEGUIÇÃO DE MOTO", "historia", Color(1.0, 0.5, 0.6), _historia],
		["Academia", "Escolha um caso no quadro e aprenda a reconhecer cada golpe", "%d de %d resolvidos" % [feitos, ids.size()], "caso03", Color(0.4, 0.95, 0.9), _ir_casos],
		["Passeio de moto", "A cidade aberta: ruas, praças, rampas e os lugares da história", "Passeio livre", "passeio", Color(1.0, 0.6, 0.8), _passear],
	]
	var academia: Button
	for k in portas.size():
		var b := _porta(portas[k])
		b.position = Vector2(0, k * 92)
		menu.add_child(b)
		if k == 1:
			academia = b
	var linha := HBoxContainer.new()
	linha.position = Vector2(0, 280)
	linha.size = Vector2(312, 26)
	linha.add_theme_constant_override("separation", 6)
	menu.add_child(linha)
	var opcoes := [["Ranking", _ir_ranking], ["Como jogar", _como_jogar], ["Sobre", _sobre]]
	if Jogo.participante.has("id"):
		opcoes.append(["Sair", _trocar])
	for o in opcoes:
		var b := Button.new()
		b.text = o[0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(o[1])
		linha.add_child(b)
	fundo.pronto.connect(func():
		Abertura.deslizar(menu)
		academia.grab_focus())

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

	var som := Jogo.botao_musica()
	som.position = Vector2(6, 6)
	ui.add_child(som)

	_janela = PanelContainer.new()
	_janela.position = Vector2(90, 60)
	_janela.custom_minimum_size = Vector2(460, 0)
	_janela.visible = false
	ui.add_child(_janela)


## Cartão grande do menu: foto, título, descrição e uma etiqueta.
func _porta(p: Array) -> Button:
	var b := Button.new()
	b.size = Vector2(312, 86)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for estado in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	var foto: Texture2D = load("res://assets/menu/%s.png" % p[3])
	var cor: Color = p[4]
	b.draw.connect(func():
		var f := ThemeDB.fallback_font
		var aceso := b.is_hovered() or b.has_focus()
		b.draw_rect(Rect2(0, 0, 312, 86), Color(0.05, 0.08, 0.13, 0.96) if aceso else Color(0.03, 0.045, 0.08, 0.92))
		b.draw_texture_rect(foto, Rect2(4, 4, 120, 78), false, Color.WHITE if aceso else Color(0.82, 0.82, 0.86))
		b.draw_rect(Rect2(124, 4, 2, 78), cor)
		b.draw_rect(Rect2(0, 0, 312, 86), cor if aceso else Color(cor, 0.4), false, 2.0 if aceso else 1.0)
		b.draw_string(f, Vector2(134, 24), p[0], HORIZONTAL_ALIGNMENT_LEFT, 172, 17, cor)
		b.draw_multiline_string(f, Vector2(134, 41), p[1], HORIZONTAL_ALIGNMENT_LEFT, 172, 10, 2, Color(0.85, 0.9, 0.94))
		var w := f.get_string_size(p[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 10.0
		b.draw_rect(Rect2(134, 64, w, 14), Color(cor, 0.2))
		b.draw_string(f, Vector2(139, 75), p[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, cor))
	b.pressed.connect(p[5])
	return b


func _historia() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Historia.tscn")


func _fechar() -> void:
	_janela.visible = false
	Jogo.som("blip")


func _comecar(caso := 2) -> void:
	Jogo.som("blip")
	Jogo.ambiente(-4.0)
	Jogo.caso = caso
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])


func _passear() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Passeio.tscn")


func _ir_casos() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Casos.tscn")


func _ir_ranking() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Ranking.tscn")


func _trocar() -> void:
	Jogo.som("blip")
	Jogo.sair_participante()
	Jogo.ir("res://cenas/Titulo.tscn")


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
		"• Na Academia, toque numa foto do quadro para escolher o caso. São %d casos, incluindo golpes com inteligência artificial.
• Andar: A/D ou setas (no celular, botões < e >).\n• Investigar e conversar: E, Espaço ou clique no balão que aparece.\n• Escolhas: clique ou use as teclas 1, 2, 3.\n• Música: tecla M ou o botão no canto da tela inicial.\n• Caderno de pistas: Tab. Tudo o que você aprende fica anotado lá.\n• Na lupa e no \"Atue rapidamente\", use o mouse ou o toque.\n\nEm cada caso você investiga um golpe ou incidente com dados pessoais e ajuda as pessoas a agir certo. No fim, você recebe um relatório com nota, percentual de acertos e um resumo para revisar. Cada pergunta conta: o percentual considera só o acerto de primeira." % Jogo.casos.size())


func _sobre() -> void:
	_mostrar("Sobre o jogo",
		"Detetive LGPD é um jogo educativo sobre vazamento de dados, golpes digitais e a Lei Geral de Proteção de Dados (LGPD).\n\n" + str(Jogo.CASOS_BASE[2]["fonte"]) + "\n\n" + str(Jogo.CASOS_BASE[3]["fonte"]) + "\n\nA Horizonte Saúde, a Clínica Horizonte, Nova Aurora e todas as pessoas do jogo são fictícias.\n\nPersonagens em pixel art gerados com PixelLab. Pessoas em 3D do Modo História: Microsoft Rocketbox, © 2020 Microsoft, licença MIT, modificadas. Cachorros e gatos: Quaternius, CC0, modificados. Músicas \"The Late Shift\", \"A Última Ficha\" e a do mantra da Zaíra criadas com IA pelo autor do jogo. Feito com Godot Engine 4.3.")
