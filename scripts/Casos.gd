extends Node2D
## Escolha do caso: todos os casos em grade, com o foco e a melhor nota de cada um.


func _ready() -> void:
	add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0)))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 11, -20, 660, 300, 70, 190, Color(0.07, 0.07, 0.14), Color(0.95, 0.7, 0.45, 0.45), 0.18)))
	add_child(Chuva.new())
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var painel := PanelContainer.new()
	painel.position = Vector2(14, 8)
	painel.custom_minimum_size = Vector2(612, 344)
	ui.add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	painel.add_child(v)
	var topo := HBoxContainer.new()
	v.add_child(topo)
	var t := Label.new()
	t.text = "ESCOLHA O CASO"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	t.add_theme_font_size_override("font_size", 15)
	topo.add_child(t)
	var feitos := 0
	for c in Jogo.casos:
		if Jogo.melhores.has(c):
			feitos += 1
	var prog := Label.new()
	prog.text = "%d de %d casos resolvidos" % [feitos, Jogo.casos.size()]
	prog.add_theme_color_override("font_color", Color(1, 0.85, 0.35))
	prog.add_theme_font_size_override("font_size", 11)
	topo.add_child(prog)

	var rol := ScrollContainer.new()
	rol.custom_minimum_size = Vector2(596, 272)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(rol)
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 6)
	grade.add_theme_constant_override("v_separation", 6)
	rol.add_child(grade)
	var ids: Array = Jogo.casos.keys()
	ids.sort()
	var primeiro: Button = null
	for c in ids:
		var d: Dictionary = Jogo.casos[c]
		var b := Button.new()
		var foco := str(d.get("foco", "Funcionário da clínica" if c == 3 else "Paciente e funcionário"))
		var nota := ("  ·  nota %d" % int(Jogo.melhores[c])) if Jogo.melhores.has(c) else "  ·  novo"
		b.text = "%s\n%s%s" % [d["titulo"], foco, nota]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(290, 44)
		b.add_theme_font_size_override("font_size", 11)
		if Jogo.melhores.has(c):
			b.add_theme_color_override("font_color", Color(0.6, 0.95, 0.75))
		b.pressed.connect(_jogar.bind(c))
		grade.add_child(b)
		if primeiro == null:
			primeiro = b
	var voltar := Button.new()
	voltar.text = "Voltar ao menu"
	voltar.pressed.connect(_voltar)
	v.add_child(voltar)
	if primeiro:
		primeiro.call_deferred("grab_focus")


func _jogar(c: int) -> void:
	Jogo.som("blip")
	Jogo.ambiente(-4.0)
	Jogo.caso = c
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])


func _voltar() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Titulo.tscn")
