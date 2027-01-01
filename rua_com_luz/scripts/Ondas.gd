class_name Ondas
extends CanvasLayer
## Comparar desenhos de som: primeiro achar de qual cabine saiu o corte, depois
## em que pedaço da gravação ele se encaixa. Quem olha com calma ouve com os olhos.

signal fechou(pronto: bool)
signal errou

const LARGA := 84                 # barras da gravação inteira
const CURTA := 21                 # barras do corte
const INICIO := 42                # onde o corte começa na cabine 3
const PEDACOS := [0, 21, 42, 63]

var passo := 0
var pronto := false
var certa := 2                    # o botão certo da rodada
var botoes: Array = []
var _tela: Desenho
var _legenda: Label
var _sair: Button
var _t := 0.0


func abrir() -> void:
	layer = 15
	Jogo.bloquear()
	_tela = Desenho.new(_desenhar, 0.0, true)
	add_child(_tela)
	_legenda = Label.new()
	_legenda.position = Vector2(24, 306)
	_legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legenda.add_theme_font_size_override("font_size", 12)
	_legenda.add_theme_color_override("font_color", Color(1.0, 0.88, 0.6))
	add_child(_legenda)
	_legenda.size = Vector2(450, 44)
	_sair = Button.new()
	_sair.text = "Sair"
	_sair.position = Vector2(500, 318)
	_sair.size = Vector2(120, 28)
	_sair.add_theme_font_size_override("font_size", 12)
	_sair.pressed.connect(sair)
	add_child(_sair)
	_rodada()


## Altura da barra i na gravação de uma cabine (0 a 1).
static func barra(cabine: int, i: int) -> float:
	var a: Array = [[0.83, 0.21, 1.9], [0.47, 0.35, 0.4], [1.27, 0.143, 2.6]][cabine]
	return 0.10 + 0.90 * absf(sin(i * a[0] + a[2]) * sin(i * a[1] + a[2] * 0.5)) * (0.72 + 0.28 * sin(i * 2.9 + cabine))


func _rodada() -> void:
	for b in botoes:
		b.queue_free()
	botoes.clear()
	var n := 3 if passo == 0 else 4
	for i in n:
		var b := Button.new()
		b.add_theme_font_size_override("font_size", 12)
		if passo == 0:
			b.text = "É esta"
			b.position = Vector2(520, 128 + i * 58)
			b.size = Vector2(100, 30)
		else:
			b.text = ["A", "B", "C", "D"][i]
			b.position = Vector2(24 + i * 149 + 44, 262)
			b.size = Vector2(60, 28)
		b.pressed.connect(tocar.bind(i))
		add_child(b)
		botoes.append(b)
	certa = 2
	_legenda.text = "Em cima, a faixa 1. Qual cabine tem um pedaço com o mesmo desenho? Repare nos picos." if passo == 0 else "É a cabine 3. De qual pedaço da gravação eles cortaram a faixa 1?"
	botoes[0].grab_focus()


func tocar(i: int) -> void:
	if pronto:
		return
	if i != certa:
		Jogo.som("erro", -6.0)
		errou.emit()
		botoes[i].disabled = true
		_legenda.text = ["Parecida de longe. De perto, os picos estão em lugares diferentes.", "Não encaixa. Compare o começo: alto, baixo, alto?", "Quase. Olhe onde fica o silêncio."][i % 3]
		return
	Jogo.som("acerto", -3.0)
	passo += 1
	if passo == 1:
		_rodada()
		return
	pronto = true
	for b in botoes:
		b.disabled = true
	_legenda.text = "Encaixou inteiro. A faixa 1 foi cortada da gravação da cabine 3."
	_sair.text = "Ouvir inteira"
	_sair.grab_focus()


func sair() -> void:
	Jogo.som("blip")
	Jogo.liberar()
	fechou.emit(pronto)
	queue_free()


func _process(dt: float) -> void:
	_t += dt


func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		sair()


func _faixa(ci: CanvasItem, x: float, y: float, larg: float, alto: float, cabine: int, de: int, quantas: int, c: Color) -> void:
	var w := larg / quantas
	for i in quantas:
		var a := barra(cabine, de + i) * alto
		ci.draw_rect(Rect2(x + i * w + 1.0, y - a / 2.0, maxf(w - 2.0, 1.5), a), c)


func _desenhar(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(-20, 0, 680, 360), Color(0.06, 0.04, 0.12, 0.95))
	var f := ThemeDB.fallback_font
	ci.draw_string(f, Vector2(24, 26), "COMPARADOR DE SOM", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.86, 0.68, 1.0))
	ci.draw_rect(Rect2(20, 38, 600, 64), Color(0.16, 0.10, 0.26))
	ci.draw_string(f, Vector2(28, 54), "FAIXA 1", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.86, 0.5))
	_faixa(ci, 200, 71, 149, 54, 2, INICIO, CURTA, Color(1.0, 0.80, 0.42))
	if passo == 0:
		for k in 3:
			var y := 143.0 + k * 58.0
			ci.draw_rect(Rect2(20, y - 26, 488, 52), Color(0.10, 0.09, 0.18))
			ci.draw_string(f, Vector2(28, y - 12), "CABINE %d" % (k + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, [Color(0.5, 0.8, 1.0), Color(1.0, 0.7, 0.45), Color(0.85, 0.65, 1.0)][k])
			_faixa(ci, 200, y, 149, 46, k, INICIO, CURTA, [Color(0.5, 0.8, 1.0), Color(1.0, 0.7, 0.45), Color(0.85, 0.65, 1.0)][k])
	else:
		ci.draw_string(f, Vector2(24, 128), "CABINE 3, GRAVAÇÃO INTEIRA", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.85, 0.65, 1.0))
		for k in 4:
			ci.draw_rect(Rect2(22 + k * 149, 138, 145, 116), Color(0.22, 0.14, 0.34) if k % 2 else Color(0.15, 0.10, 0.25))
		_faixa(ci, 20, 196, 596, 96, 2, 0, LARGA, Color(0.85, 0.65, 1.0))
		if pronto:
			ci.draw_rect(Rect2(22 + 2 * 149, 138, 145, 116), Color(1.0, 0.82, 0.42, 0.5 + 0.3 * sin(_t * 5.0)), false, 3.0)
