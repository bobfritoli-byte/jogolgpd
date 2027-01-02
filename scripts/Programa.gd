class_name Programa
extends CanvasLayer
## O terminal do detetive: escolher as instruções na ordem certa para virar os
## robôs contra o dono. Dados: titulo, meta, certas [[instrução, o que faz]],
## iscas [[instrução, por que não]].

signal fechou(pronto: bool)
signal errou

var pronto := false
var feitas := 0
var cartas: Array = []            # [botão, índice em certas ou -1, motivo]
var _d: Dictionary
var _linhas: Array = []
var _aviso: Label
var _rodar: Button


func abrir(d: Dictionary) -> void:
	_d = d
	layer = 15
	Jogo.bloquear()
	var veu := ColorRect.new()
	veu.color = Color(0.01, 0.03, 0.02, 0.93)
	veu.size = Vector2(640, 360)
	add_child(veu)
	var verde := Color(0.45, 1.0, 0.55)
	_rotulo(d["titulo"], Vector2(20, 10), 600, 14, verde)
	_rotulo(d["meta"], Vector2(20, 30), 600, 11, Color(0.75, 0.9, 0.78))
	_rotulo("PROGRAMA", Vector2(20, 64), 280, 11, verde)
	_rotulo("INSTRUÇÕES (toque na próxima)", Vector2(330, 64), 290, 11, verde)
	for i in d["certas"].size():
		var q := ColorRect.new()
		q.color = Color(0.05, 0.12, 0.08)
		q.position = Vector2(20, 82 + i * 41)
		q.size = Vector2(290, 37)
		add_child(q)
		_rotulo("%06d" % ((i + 1) * 100), Vector2(26, 92 + i * 41), 50, 11, Color(0.3, 0.55, 0.38))
		_linhas.append(_rotulo("· · ·", Vector2(78, 85 + i * 41), 228, 11, Color(0.35, 0.6, 0.42)))
	var ordem: Array = []
	for i in d["certas"].size():
		ordem.append([d["certas"][i][0], i, d["certas"][i][1]])
	for e in d["iscas"]:
		ordem.append([e[0], -1, e[1]])
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	for i in range(ordem.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var t = ordem[i]
		ordem[i] = ordem[j]
		ordem[j] = t
	for i in ordem.size():
		var b := Button.new()
		b.text = ordem[i][0]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.position = Vector2(330, 82 + i * 29)
		b.size = Vector2(290, 26)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(tocar.bind(i))
		add_child(b)
		cartas.append([b, ordem[i][1], ordem[i][2]])
	_aviso = _rotulo("O programa roda de cima para baixo. O que vem primeiro?", Vector2(20, 318), 420, 11, Color(1.0, 0.86, 0.5))
	_aviso.size.y = 34
	_rodar = Button.new()
	_rodar.text = "Sair"
	_rodar.position = Vector2(500, 322)
	_rodar.size = Vector2(120, 28)
	_rodar.pressed.connect(sair)
	add_child(_rodar)
	cartas[0][0].grab_focus()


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


func tocar(i: int) -> void:
	if pronto or cartas[i][0].disabled:
		return
	if cartas[i][1] != feitas:
		Jogo.som("erro", -6.0)
		errou.emit()
		_aviso.text = cartas[i][2] if cartas[i][1] < 0 else "Essa linha entra, mas ainda não. O que precisa acontecer antes?"
		if cartas[i][1] < 0:
			cartas[i][0].disabled = true
			cartas[i][0].modulate.a = 0.4
		return
	Jogo.som("acerto", -4.0)
	cartas[i][0].disabled = true
	cartas[i][0].modulate.a = 0.25
	_linhas[feitas].text = cartas[i][0].text
	_linhas[feitas].add_theme_color_override("font_color", Color(0.6, 1.0, 0.68))
	_aviso.text = cartas[i][2]
	feitas += 1
	if feitas == _d["certas"].size():
		pronto = true
		_rodar.text = "EXECUTAR"
		_rodar.grab_focus.call_deferred()


func sair() -> void:
	Jogo.som("blip")
	Jogo.liberar()
	fechou.emit(pronto)
	queue_free()
