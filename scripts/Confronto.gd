class_name Confronto
extends CanvasLayer
## A frase do acusado em cima, as provas embaixo: escolher qual delas derruba o
## que ele disse. Uma rodada por vez.

signal escolheu(id: String)

var cartas: Array = []            # [botão, id]


## provas: [[id, nome, imagem]]
func abrir(quem: String, frase: String, provas: Array, rodada: int, de: int) -> void:
	layer = 15
	Jogo.bloquear()
	var veu := ColorRect.new()
	veu.color = Color(0.03, 0.01, 0.05, 0.5)
	veu.size = Vector2(640, 360)
	add_child(veu)
	var caixa := Panel.new()
	caixa.add_theme_stylebox_override("panel", Jogo.caixa(Color(0.09, 0.05, 0.12, 0.96), Color(1.0, 0.45, 0.5), 2))
	caixa.position = Vector2(70, 48)
	caixa.size = Vector2(500, 66)
	add_child(caixa)
	_rotulo("%s · mentira %d de %d" % [quem, rodada, de], Vector2(82, 53), 476, 11, Color(1.0, 0.6, 0.62))
	_rotulo("\"%s\"" % frase, Vector2(82, 70), 476, 14, Color.WHITE)
	_rotulo("QUAL PROVA DERRUBA ISSO?", Vector2(70, 196), 500, 12, Color(1.0, 0.86, 0.5)).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for i in provas.size():
		var b := Button.new()
		b.text = provas[i][1]
		b.icon = provas[i][2]
		b.expand_icon = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 11)
		b.add_theme_constant_override("icon_max_width", 30)
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.position = Vector2(40 + (i % 3) * 190, 218 + (i / 3) * 64)
		b.size = Vector2(180, 56)
		b.pressed.connect(tocar.bind(i))
		add_child(b)
		cartas.append([b, provas[i][0]])
	cartas[0][0].grab_focus()


func _rotulo(texto: String, onde: Vector2, larg: float, tam: int, c: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = onde
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	add_child(l)
	l.size = Vector2(larg, 0)
	return l


func tocar(i: int) -> void:
	Jogo.liberar()
	escolheu.emit(cartas[i][1])
	queue_free()
