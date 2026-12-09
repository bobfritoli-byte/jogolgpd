class_name Hud
extends CanvasLayer
## Objetivo atual, botão do caderno de pistas e controles de toque.

var _objetivo: Label
var _bt_caderno: Button
var _caderno: PanelContainer
var _lista: VBoxContainer
var _aberto := false


func _ready() -> void:
	layer = 10
	var caixa := PanelContainer.new()
	caixa.position = Vector2(6, 6)
	caixa.add_theme_stylebox_override("panel", Jogo.caixa(Color(0.03, 0.05, 0.08, 0.82), Color(0.95, 0.4, 0.45)))
	add_child(caixa)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	caixa.add_child(v)
	var t := Label.new()
	t.text = "OBJETIVO"
	t.add_theme_font_size_override("font_size", 8)
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	v.add_child(t)
	_objetivo = Label.new()
	_objetivo.add_theme_font_size_override("font_size", 11)
	v.add_child(_objetivo)

	_bt_caderno = Button.new()
	_bt_caderno.focus_mode = Control.FOCUS_NONE
	_bt_caderno.add_theme_font_size_override("font_size", 10)
	_bt_caderno.pressed.connect(alternar_caderno)
	add_child(_bt_caderno)
	Jogo.caderno_mudou.connect(_atualizar)
	_atualizar()

	_caderno = PanelContainer.new()
	_caderno.position = Vector2(70, 26)
	_caderno.size = Vector2(500, 300)
	_caderno.visible = false
	add_child(_caderno)
	var cv := VBoxContainer.new()
	_caderno.add_child(cv)
	var topo := HBoxContainer.new()
	cv.add_child(topo)
	var titulo := Label.new()
	titulo.text = "CADERNO DO DETETIVE"
	titulo.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	var fechar := Button.new()
	fechar.text = "Fechar (Tab)"
	fechar.add_theme_font_size_override("font_size", 10)
	fechar.pressed.connect(alternar_caderno)
	topo.add_child(fechar)
	var rolagem := ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(484, 262)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cv.add_child(rolagem)
	_lista = VBoxContainer.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 6)
	rolagem.add_child(_lista)

	if DisplayServer.is_touchscreen_available():
		_toque()


func objetivo(texto: String) -> void:
	_objetivo.text = texto
	var tw := create_tween()
	_objetivo.modulate = Color(1, 0.9, 0.4)
	tw.tween_property(_objetivo, "modulate", Color.WHITE, 1.2)


func _atualizar() -> void:
	_bt_caderno.text = "Caderno (Tab) · %d" % Jogo.caderno.size()
	_bt_caderno.reset_size()
	_bt_caderno.position = Vector2(634 - _bt_caderno.size.x, 6)


func _input(ev: InputEvent) -> void:
	if ev.is_action_pressed("caderno"):
		if _aberto or Jogo.pode_agir():
			get_viewport().set_input_as_handled()
			alternar_caderno()
	elif _aberto and ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE:
		alternar_caderno()


func alternar_caderno() -> void:
	if not _aberto and not Jogo.pode_agir():
		return
	_aberto = not _aberto
	_caderno.visible = _aberto
	Jogo.som("blip")
	if _aberto:
		Jogo.bloquear()
		for c in _lista.get_children():
			c.queue_free()
		if Jogo.caderno.is_empty():
			var vazio := Label.new()
			vazio.text = "Nenhuma pista anotada ainda. Investigue com E."
			_lista.add_child(vazio)
		for e in Jogo.caderno:
			var tt := Label.new()
			tt.text = "• " + str(e["titulo"])
			tt.add_theme_color_override("font_color", Color(0.55, 0.95, 0.85))
			_lista.add_child(tt)
			var tx := Label.new()
			tx.text = str(e["texto"])
			tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			tx.custom_minimum_size = Vector2(470, 0)
			tx.add_theme_font_size_override("font_size", 11)
			_lista.add_child(tx)
	else:
		Jogo.liberar()


func _toque() -> void:
	for lado in [-1, 1]:
		var b := Button.new()
		b.text = "<" if lado < 0 else ">"
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 22)
		b.custom_minimum_size = Vector2(54, 44)
		b.position = Vector2(8 if lado < 0 else 68, 300)
		b.modulate.a = 0.75
		b.button_down.connect(func(): Jogo.toque_eixo = lado)
		b.button_up.connect(func(): Jogo.toque_eixo = 0.0)
		add_child(b)
