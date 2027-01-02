class_name Documento
extends CanvasLayer
## Papel aberto na tela. A pessoa lê e toca na linha que chama a atenção; é isso
## que vira anotação no caderno.
## Dados: titulo, linhas, certa (índice), nota [título, texto], cor, foto (opcional).

signal fechado
signal gastou(quanto: float)

var linhas: Array = []            # botões das linhas
var resolvido := false
var _d: Dictionary
var _dica: Label
var _fechar: Button
var clareza := -1.0               # menos de zero: este caso não usa clareza
var _usar: Button
var _t := 0.0


func abrir(d: Dictionary, ja := false) -> void:
	_d = d
	layer = 15
	Jogo.bloquear()
	var veu := ColorRect.new()
	veu.color = Color(0.01, 0.01, 0.04, 0.72)
	veu.size = Vector2(640, 360)
	add_child(veu)
	var papel := PanelContainer.new()
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = d.get("cor", Color(0.94, 0.91, 0.82))
	fundo.border_color = Color(0.2, 0.17, 0.2)
	fundo.set_border_width_all(1)
	fundo.shadow_color = Color(0, 0, 0, 0.5)
	fundo.shadow_size = 8
	fundo.set_content_margin_all(12)
	papel.add_theme_stylebox_override("panel", fundo)
	papel.custom_minimum_size = Vector2(390, 0)
	add_child(papel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	papel.add_child(v)
	var t := _rotulo(d["titulo"], 13, Color(0.45, 0.13, 0.18))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	for i in d["linhas"].size():
		var b := Button.new()
		b.text = d["linhas"][i]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(366, 27)
		b.add_theme_font_size_override("font_size", 13)
		for c in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_disabled_color"]:
			b.add_theme_color_override(c, Color(0.13, 0.13, 0.24))
		for e in ["normal", "disabled"]:
			b.add_theme_stylebox_override(e, _fundo_linha(Color(0, 0, 0, 0.04)))
		b.add_theme_stylebox_override("hover", _fundo_linha(Color(0.95, 0.75, 0.2, 0.3)))
		b.add_theme_stylebox_override("focus", _fundo_linha(Color(0.95, 0.75, 0.2, 0.22)))
		b.add_theme_stylebox_override("pressed", _fundo_linha(Color(0.95, 0.75, 0.2, 0.5)))
		b.pressed.connect(marcar.bind(i))
		v.add_child(b)
		linhas.append(b)
	_dica = _rotulo("Toque na linha que chama a atenção.", 11, Color(0.3, 0.26, 0.34))
	_dica.custom_minimum_size = Vector2(366, 30)
	v.add_child(_dica)
	if clareza >= 0.0 and not ja:
		_usar = Button.new()
		_usar.add_theme_font_size_override("font_size", 11)
		_usar.pressed.connect(usar_clareza)
		v.add_child(_usar)
		_botao_clareza()
		if clareza < 35.0:
			_dica.text = "As letras estão dançando. Preciso parar e pensar um pouco... na tenda da Zaíra."
	_fechar = Button.new()
	_fechar.text = "Guardar no caderno"
	_fechar.pressed.connect(_sair)
	_fechar.visible = false
	v.add_child(_fechar)
	if ja:
		_acertar()
		_fechar.text = "Fechar"
	else:
		linhas[0].grab_focus()
	papel.modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		return
	papel.position = ((Vector2(640, 360) - papel.size) / 2.0).round()
	create_tween().tween_property(papel, "modulate:a", 1.0, 0.15)


func _fundo_linha(c: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 3
	s.content_margin_bottom = 3
	return s


func _rotulo(texto: String, tam: int, c: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	return l


func _botao_clareza() -> void:
	_usar.text = "Usar clareza: descarta duas linhas (−25)"
	_usar.disabled = clareza < 25.0


func _gastar(quanto: float) -> void:
	if clareza >= 0.0:
		clareza = maxf(0.0, clareza - quanto)
		gastou.emit(quanto)
		_botao_clareza()


## Risca duas linhas que não importam.
func usar_clareza() -> void:
	if resolvido or clareza < 25.0:
		return
	_gastar(25.0)
	Jogo.som("acerto", -8.0)
	var restam := range(linhas.size()).filter(func(i): return i != int(_d["certa"]) and not linhas[i].disabled)
	for i in restam.slice(0, 2):
		linhas[i].disabled = true
		linhas[i].modulate.a = 0.35
	_usar.visible = false


## Com pouca clareza, as letras se embaralham aos olhos dele.
func _process(dt: float) -> void:
	_t -= dt
	if _d.is_empty() or clareza < 0.0 or _t > 0.0:
		return
	_t = 0.45
	for i in linhas.size():
		var txt: String = _d["linhas"][i]
		if clareza < 35.0 and not resolvido:
			for k in txt.length():
				if k > 0 and txt[k] != " " and randf() < 0.13:
					txt[k] = "·"
		if linhas[i].text != txt:
			linhas[i].text = txt


func marcar(i: int) -> void:
	if resolvido or linhas[i].disabled:
		return
	if i == int(_d["certa"]):
		Jogo.som("acerto")
		_acertar()
	else:
		Jogo.som("erro", -6.0)
		_gastar(10.0)
		_dica.text = _d.get("erradas", {}).get(i, ["Isso não me diz muita coisa...", "Normal até demais. Tem algo pior aqui.", "Não. Olhe de novo, velho."][i % 3])


func _acertar() -> void:
	resolvido = true
	_t = 0.0
	if _usar:
		_usar.visible = false
	for i in linhas.size():
		linhas[i].disabled = true
	var certo := _fundo_linha(Color(0.95, 0.3, 0.3, 0.2))
	certo.border_color = Color(0.8, 0.15, 0.2)
	certo.set_border_width_all(2)
	linhas[int(_d["certa"])].add_theme_stylebox_override("disabled", certo)
	_dica.text = _d["nota"][1]
	_fechar.visible = true
	_fechar.grab_focus.call_deferred()


func _sair() -> void:
	Jogo.som("blip")
	Jogo.liberar()
	fechado.emit()
	queue_free()
