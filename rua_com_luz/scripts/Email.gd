class_name Email
extends CanvasLayer
## O e-mail da denúncia: escolher o que vai em anexo. Vai tudo o que prova o
## golpe e nada além disso. Dados: para, assunto, texto, anexos [[nome, vai?, motivo]].

signal enviou

var marcados: Array = []
var enviado := false
var _d: Dictionary
var _botoes: Array = []
var _aviso: Label
var _mandar: Button
var _barra: ColorRect


func abrir(d: Dictionary) -> void:
	_d = d
	layer = 15
	Jogo.bloquear()
	var veu := ColorRect.new()
	veu.color = Color(0.02, 0.03, 0.06, 0.85)
	veu.size = Vector2(640, 360)
	add_child(veu)
	var folha := ColorRect.new()
	folha.color = Color(0.93, 0.94, 0.97)
	folha.position = Vector2(50, 12)
	folha.size = Vector2(540, 336)
	add_child(folha)
	var topo := ColorRect.new()
	topo.color = Color(0.18, 0.26, 0.45)
	topo.position = Vector2(50, 12)
	topo.size = Vector2(540, 22)
	add_child(topo)
	_rotulo("Nova mensagem", Vector2(60, 14), 300, 12, Color.WHITE)
	_rotulo("Para: " + d["para"], Vector2(62, 38), 516, 12, Color(0.16, 0.18, 0.3))
	_rotulo("Assunto: " + d["assunto"], Vector2(62, 55), 516, 12, Color(0.16, 0.18, 0.3))
	_rotulo(d["texto"], Vector2(62, 76), 516, 11, Color(0.3, 0.32, 0.42))
	_rotulo(d.get("chamada", "ANEXOS: marque só o que prova o golpe"), Vector2(62, 112), 516, 11, Color(0.55, 0.15, 0.2))
	for i in d["anexos"].size():
		var b := Button.new()
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 11)
		b.position = Vector2(62 + (i % 2) * 260, 130 + (i / 2) * 31)
		b.size = Vector2(254, 27)
		b.toggled.connect(_marcar.bind(i))
		add_child(b)
		_botoes.append(b)
		marcados.append(false)
		_escrever(i)
	_aviso = _rotulo(d.get("dica", "Denúncia boa é completa e enxuta."), Vector2(62, 262), 516, 11, Color(0.25, 0.27, 0.4))
	_aviso.size.y = 44
	_barra = ColorRect.new()
	_barra.color = Color(0.25, 0.65, 0.4)
	_barra.position = Vector2(62, 307)
	_barra.size = Vector2(0, 5)
	add_child(_barra)
	_mandar = Button.new()
	_mandar.text = d.get("botao", "Enviar para a polícia")
	_mandar.position = Vector2(402, 316)
	_mandar.size = Vector2(176, 27)
	_mandar.pressed.connect(mandar)
	add_child(_mandar)
	_botoes[0].grab_focus()


func _rotulo(texto: String, onde: Vector2, larg: float, tam: int, c: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = onde
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = larg
	l.size = Vector2(larg, 0)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", c)
	add_child(l)
	l.size = Vector2(larg, 0)  # só quebra a linha depois de entrar na tela
	return l


func _escrever(i: int) -> void:
	_botoes[i].text = ("[x] " if marcados[i] else "[  ] ") + _d["anexos"][i][0]


func _marcar(sim: bool, i: int) -> void:
	marcados[i] = sim
	Jogo.som("blip", -8.0)
	_escrever(i)


func mandar() -> void:
	if enviado:
		return
	for quer in [false, true]:  # primeiro o que sobra, depois o que falta
		for i in marcados.size():
			if _d["anexos"][i][1] == quer and marcados[i] != quer:
				Jogo.som("erro", -6.0)
				_aviso.text = _d["anexos"][i][2]
				_aviso.add_theme_color_override("font_color", Color(0.7, 0.15, 0.2))
				return
	enviado = true
	_mandar.disabled = true
	for b in _botoes:
		b.disabled = true
	_aviso.add_theme_color_override("font_color", Color(0.15, 0.4, 0.28))
	_aviso.text = "Enviando..."
	await create_tween().tween_property(_barra, "size:x", 516.0, 1.6).finished
	Jogo.som("vitoria", -4.0)
	_aviso.text = _d["enviado"]
	await get_tree().create_timer(1.8).timeout
	Jogo.liberar()
	enviou.emit()
	queue_free()
