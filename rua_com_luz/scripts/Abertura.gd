class_name Abertura
extends Node2D
## Fundo das telas de cadastro e de título: a rua de Nova Aurora com o detetive
## ao lado da moto. Na primeira vez em cada sessão, a câmera passeia da clínica
## até ele, o letreiro acende e o jogo espera um toque.

signal pronto

const X_REPOUSO := 334.0
static var ja_passeou := false

var rua: Node2D
var camera: Camera2D
var _letreiro: Node2D
var _neons: Array = []
var _convite: Label
var _legenda: Label
var _t := 0.0
var _passeando := false
var _acabou := false
var _tw: Tween


func _ready() -> void:
	rua = load("res://scripts/Rua.gd").new()
	rua.so_cenario = true
	add_child(rua)
	var det := Detetive.new()
	det.position = Vector2(182, 306)
	det.z_index = 5
	det.set_process(false)
	add_child(det)
	var apoio := PointLight2D.new()
	apoio.texture = Atmosfera.textura_halo()
	apoio.texture_scale = 1.1
	apoio.color = Color(0.85, 0.88, 1.0)
	apoio.energy = 0.5
	apoio.position = Vector2(0, -36)
	det.add_child(apoio)
	_montar_letreiro()

	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = 2355
	camera.limit_top = 0
	camera.limit_bottom = 360
	camera.position = Vector2(X_REPOUSO, 180)
	add_child(camera)
	camera.make_current()

	var ui := CanvasLayer.new()
	ui.layer = 4
	add_child(ui)
	_legenda = _texto(ui, "Nova Aurora, 23h47", 13, Vector2(24, 318), Color(0.85, 0.92, 1.0))
	_convite = _texto(ui, "Clique ou aperte qualquer tecla para começar", 13, Vector2(0, 322), Color(0.8, 1.0, 0.97))
	_convite.size.x = 640
	_convite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	if ja_passeou:
		_acabou = true
		_acender(true)
		(func(): pronto.emit()).call_deferred()
	else:
		ja_passeou = true
		_passear()


func _texto(pai: Node, texto: String, tamanho: int, pos: Vector2, cor: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.position = pos
	l.modulate.a = 0.0
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 0.9))
	l.add_theme_constant_override("outline_size", 5)
	pai.add_child(l)
	return l


# ---------------------------------------------------------------- letreiro

func _montar_letreiro() -> void:
	_letreiro = Node2D.new()
	_letreiro.position = Vector2(156, 84)
	_letreiro.z_index = 2
	add_child(_letreiro)
	_letreiro.add_child(Desenho.new(func(ci):
		for x in [-96, 90]:  # suportes presos na parede
			ci.draw_rect(Rect2(x, 46, 6, 14), Color(0.16, 0.17, 0.24))
		ci.draw_rect(Rect2(-130, -62, 260, 110), Color(0.03, 0.03, 0.07))
		ci.draw_rect(Rect2(-127, -59, 254, 104), Color(0.07, 0.08, 0.14))
		ci.draw_rect(Rect2(-130, -62, 260, 110), Color(0.24, 0.27, 0.38), false, 2.0)
		for p in [Vector2(-123, -55), Vector2(121, -55), Vector2(-123, 39), Vector2(121, 39)]:
			ci.draw_rect(Rect2(p, Vector2(2, 2)), Color(0.45, 0.5, 0.62))))
	var linhas := [["DETETIVE", Color(0.35, 0.95, 0.95), 42, Vector2(0, -12)], ["LGPD", Color(1.0, 0.3, 0.55), 42, Vector2(-30, 32)]]
	for l in linhas:
		var n := Neon.new(l[0], l[1], l[2], false, false)
		n.position = l[3] - Vector2(round(n.largura() / 2.0), 0)
		n.material = Atmosfera.sem_sombra()
		_letreiro.add_child(n)
		_neons.append(n)
		rua.clima.luz(_letreiro.position + l[3] - Vector2(0, 16), l[1], 150.0, 0.8, 0.0, 0.22, n)
	var lupa := Desenho.new(func(ci):
		var c := Color(1.0, 0.8, 0.35)
		for k in [[7.0, 0.12], [4.5, 0.25], [2.0, 1.0]]:
			ci.draw_arc(Vector2(58, 13), 13.0, 0, TAU, 28, Color(c, k[1]), k[0])
			ci.draw_line(Vector2(68, 23), Vector2(80, 35), Color(c, k[1]), k[0] + 1.5)
		ci.draw_arc(Vector2(58, 13), 8.0, PI * 1.05, PI * 1.45, 8, Color(1, 0.95, 0.8, 0.8), 1.5))
	lupa.material = Atmosfera.sem_sombra()
	_letreiro.add_child(lupa)
	_neons.append(lupa)
	for n in _neons:
		n.modulate.a = 0.0


## Acende uma peça de cada vez, com uma única falhada curta em cada.
func _acender(direto := false) -> void:
	for n in _neons:
		if direto:
			n.modulate.a = 1.0
			continue
		var tw := create_tween()
		tw.tween_interval(0.45 * _neons.find(n))
		tw.tween_callback(func(): Jogo.som("tecla", -2.0))
		tw.tween_property(n, "modulate:a", 0.6, 0.06)
		tw.tween_property(n, "modulate:a", 0.15, 0.12)
		tw.tween_property(n, "modulate:a", 1.0, 0.25)


# ---------------------------------------------------------------- passeio

func _passear() -> void:
	_passeando = true
	camera.position.x = 2035.0
	_tw = create_tween()
	_tw.tween_property(_legenda, "modulate:a", 1.0, 0.8).set_delay(0.5)
	_tw.parallel().tween_property(camera, "position:x", X_REPOUSO, 8.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tw.tween_property(_legenda, "modulate:a", 0.0, 0.4)
	_tw.tween_callback(_chegou)


func _chegou() -> void:
	_passeando = false
	_t = 0.0
	_acender()
	create_tween().tween_property(_convite, "modulate:a", 1.0, 0.5).set_delay(1.4)


## Qualquer tecla, clique ou toque pula o passeio e abre o painel.
func _input(ev: InputEvent) -> void:
	if _acabou:
		return
	var apertou: bool = (ev is InputEventKey and ev.pressed and not ev.echo) or (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed)
	if not apertou:
		return
	get_viewport().set_input_as_handled()
	_acabou = true
	Jogo.som("acerto", -6.0)
	if _passeando:
		_passeando = false
		_tw.kill()
		create_tween().tween_property(camera, "position:x", X_REPOUSO, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_acender()
		_t = -0.7
	_legenda.visible = false
	_convite.visible = false
	pronto.emit()


func _process(delta: float) -> void:
	_t += delta
	if not _passeando and _t > 0.0:
		camera.position.x = X_REPOUSO + sin(_t * 0.3) * 9.0


# ---------------------------------------------------------------- painel

## Traz um painel da direita para a posição dele.
static func deslizar(painel: Control) -> void:
	var destino := painel.position.x
	painel.position.x = destino + 60.0
	painel.modulate.a = 0.0
	painel.visible = true
	var tw := painel.create_tween().set_parallel()
	tw.tween_property(painel, "position:x", destino, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(painel, "modulate:a", 1.0, 0.3)


## Botão principal da tela, preenchido, para se destacar dos outros.
static func destacar(b: Button) -> void:
	b.add_theme_stylebox_override("normal", Jogo.caixa(Color(0.12, 0.5, 0.52), Color(0.4, 0.95, 0.9)))
	b.add_theme_stylebox_override("hover", Jogo.caixa(Color(0.17, 0.64, 0.65), Color(0.7, 1.0, 0.97)))
	b.add_theme_color_override("font_color", Color.WHITE)


## Campo de texto com borda visível, também quando não está em uso.
static func vestir_campo(e: LineEdit) -> void:
	e.add_theme_stylebox_override("normal", Jogo.caixa(Color(0.02, 0.035, 0.06), Color(0.24, 0.42, 0.48)))
	e.add_theme_stylebox_override("focus", Jogo.caixa(Color(0.03, 0.07, 0.1, 0.0), Color(0.45, 1.0, 0.94)))
	e.add_theme_color_override("font_placeholder_color", Color(0.5, 0.6, 0.66))


## Caixinha de marcar desenhada: a padrão do Godot some no fundo escuro.
static func vestir_caixinha(c: CheckBox) -> void:
	for marcada in [false, true]:
		var im := Image.create(13, 13, false, Image.FORMAT_RGBA8)
		im.fill(Color(0.55, 0.95, 0.92))
		im.fill_rect(Rect2i(1, 1, 11, 11), Color(0.12, 0.5, 0.52) if marcada else Color(0.02, 0.035, 0.06))
		if marcada:
			for p in [[3, 6], [4, 7], [5, 8], [6, 7], [7, 6], [8, 5], [9, 4]]:
				im.fill_rect(Rect2i(p[0], p[1] - 1, 1, 2), Color.WHITE)
		c.add_theme_icon_override("checked" if marcada else "unchecked", ImageTexture.create_from_image(im))
	for estado in ["normal", "hover", "pressed", "hover_pressed"]:
		c.add_theme_stylebox_override(estado, Jogo.caixa(Color(0, 0, 0, 0), Color(0, 0, 0, 0)))
