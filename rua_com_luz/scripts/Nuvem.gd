class_name Nuvem
extends Control
## Balãozinho de pensamento: o que o detetive pensa e não fala. Fica ao lado da
## cabeça dele, com as bolinhas saindo dela.

const LARGURA := 216.0
const LETRA := 13

var cabeca := Vector2(320, 150)   # onde a cabeça está na tela
var letras := -1                  # quantas letras já apareceram; -1 mostra tudo
var _texto := ""
var _tam := Vector2.ZERO
var _t := 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)


func escrever(texto: String) -> void:
	_texto = texto
	_t = 0.0
	_tam = ThemeDB.fallback_font.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_CENTER, LARGURA, LETRA)
	queue_redraw()


func _process(dt: float) -> void:
	if visible:
		_t += dt
		queue_redraw()


## Centro do balão: para o lado que tem mais espaço, sem sair da tela.
func meio() -> Vector2:
	var m := _tam / 2.0 + Vector2(26, 20)
	var lado := 1.0 if cabeca.x < 330.0 else -1.0
	return Vector2(clampf(cabeca.x + lado * (m.x + 34.0), m.x + 4.0, 636.0 - m.x), clampf(cabeca.y - m.y - 6.0, m.y + 4.0, 250.0))


func _draw() -> void:
	if _texto == "":
		return
	var c := meio()
	var m := _tam / 2.0 + Vector2(14, 9)
	var abre := minf(1.0, _t * 6.0)
	var bolas: Array = []
	var n := 7 + int(m.x / 22.0)
	for i in n:
		var a := TAU * i / n
		bolas.append([c + Vector2(cos(a) * m.x, sin(a) * m.y) * abre, (m.y * 0.42 + 6.0 + 1.6 * sin(_t * 1.7 + i * 2.1)) * abre])
	var de := c + Vector2(clampf(cabeca.x - c.x, -m.x * 0.8, m.x * 0.8), m.y + 6.0)
	for k in 3:
		bolas.append([cabeca.lerp(de, 0.24 + k * 0.27) + Vector2(0, sin(_t * 2.0 + k)), 3.0 + k * 2.3])
	for passo in [[2.0, Color(0.12, 0.13, 0.22)], [0.0, Color(0.97, 0.97, 1.0)]]:  # contorno e miolo
		for b in bolas:
			draw_circle(b[0], b[1] + passo[0], passo[1])
		draw_rect(Rect2(c - m * abre, m * 2.0 * abre).grow(passo[0]), passo[1])
	var txt := _texto if letras < 0 else _texto.substr(0, letras)
	# as linhas quebram pelo texto inteiro, para não pularem enquanto são escritas
	var f := ThemeDB.fallback_font
	var par := TextParagraph.new()
	par.width = LARGURA
	par.alignment = HORIZONTAL_ALIGNMENT_LEFT
	par.add_string(_texto, f, LETRA)
	var y := c.y - _tam.y / 2.0
	for i in par.get_line_count():
		var faixa := par.get_line_range(i)
		var linha := _texto.substr(faixa.x, faixa.y - faixa.x).strip_edges()
		var x := c.x - f.get_string_size(linha, HORIZONTAL_ALIGNMENT_LEFT, -1, LETRA).x / 2.0
		draw_string(f, Vector2(x, y + f.get_ascent(LETRA)), linha.substr(0, maxi(0, txt.length() - faixa.x)), HORIZONTAL_ALIGNMENT_LEFT, -1, LETRA, Color(0.14, 0.15, 0.28))
		y += par.get_line_size(i).y
