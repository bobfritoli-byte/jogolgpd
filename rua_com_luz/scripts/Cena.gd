class_name Cena
extends Node2D
## Base das cenas jogáveis: detetive, câmera, pontos de interação e HUD.

var detetive: Detetive
var camera: Camera2D
var hud: Hud
var interagiveis: Array = []
## Quanto a câmera se adianta para o lado em que o detetive anda.
var adiante := 54.0
var _alvo = null
var _balao: Button


func preparar(largura: float, x_inicial: float, chao: float) -> void:
	detetive = Detetive.new()
	detetive.position = Vector2(x_inicial, chao)
	detetive.limite_max = largura - 24.0
	detetive.z_index = 5
	add_child(detetive)
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_right = int(largura)
	camera.limit_top = 0
	camera.limit_bottom = 360
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 6.0
	detetive.add_child(camera)
	camera.make_current()
	_balao = Button.new()
	_balao.z_index = 30
	_balao.focus_mode = Control.FOCUS_NONE
	_balao.add_theme_font_size_override("font_size", 10)
	_balao.visible = false
	_balao.pressed.connect(interagir)
	add_child(_balao)
	hud = Hud.new()
	add_child(hud)


## Registra um ponto de interação na posição x (o detetive precisa estar a
## até "raio" de distância). "condicao" decide se está disponível agora.
func adicionar(x: float, raio: float, rotulo: String, acao: Callable, condicao: Callable = Callable()) -> Dictionary:
	var d := {"x": x, "raio": raio, "rotulo": rotulo, "acao": acao, "condicao": condicao}
	interagiveis.append(d)
	return d


func _process(delta: float) -> void:
	if detetive == null:
		return
	var rumo := detetive.velocidade / Detetive.VELOCIDADE
	if absf(rumo) > 0.5:
		camera.position.x = lerpf(camera.position.x, signf(rumo) * adiante, 1.0 - exp(-1.8 * delta))
	var melhor = null
	var menor := INF
	if Jogo.pode_agir() and not detetive.ocupado:
		for it in interagiveis:
			var cond: Callable = it["condicao"]
			if cond.is_valid() and not cond.call():
				continue
			var d := absf(float(it["x"]) - detetive.position.x)
			if d <= float(it["raio"]) and d < menor:
				melhor = it
				menor = d
	_alvo = melhor
	if melhor == null:
		_balao.visible = false
		return
	var texto := "E · " + str(melhor["rotulo"])
	if _balao.text != texto or not _balao.visible:
		_balao.text = texto
		_balao.reset_size()
	_balao.visible = true
	var centro := camera.get_screen_center_position().x
	var x := clampf(detetive.position.x - _balao.size.x / 2.0, centro - 316.0, centro + 316.0 - _balao.size.x)
	_balao.position = Vector2(round(x), detetive.position.y - 96)
	if Input.is_action_just_pressed("interagir"):
		interagir()


func interagir() -> void:
	if _alvo == null or not Jogo.pode_agir() or detetive.ocupado:
		return
	var it = _alvo
	_alvo = null
	_balao.visible = false
	Jogo.som("blip")
	var acao: Callable = it["acao"]
	acao.call()


## Detetive vira para o ponto e examina com a lupa.
func examinar_em(x: float) -> void:
	Jogo.bloquear()
	detetive.olhar_para(x)
	await detetive.examinar()
	Jogo.liberar()
