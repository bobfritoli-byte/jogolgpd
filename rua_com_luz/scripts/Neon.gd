class_name Neon
extends Node2D
## Letreiro de neon com brilho e falhas ocasionais.

var texto := ""
var cor := Color(1, 0.3, 0.8)
var tamanho := 14
var moldura := true
var falha := true
var _prox := 0.0


func _init(t := "", c := Color(1, 0.3, 0.8), tam := 14, com_moldura := true, falhando := true) -> void:
	texto = t
	cor = c
	tamanho = tam
	moldura = com_moldura
	falha = falhando
	_prox = randf_range(1.0, 6.0)


func largura() -> float:
	return ThemeDB.fallback_font.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x


func _draw() -> void:
	var f := ThemeDB.fallback_font
	var w := largura()
	var h := float(tamanho)
	if moldura:
		draw_rect(Rect2(-6, -h - 3, w + 12, h + 9), Color(0.03, 0.03, 0.06, 0.85))
		draw_rect(Rect2(-6, -h - 3, w + 12, h + 9), Color(cor, 0.9), false, 1.0)
		draw_rect(Rect2(-8, -h - 5, w + 16, h + 13), Color(cor, 0.18), false, 2.0)
	for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2), Vector2(-1, -1), Vector2(1, 1)]:
		draw_string(f, o, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, Color(cor, 0.22))
	draw_string(f, Vector2.ZERO, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor.lerp(Color.WHITE, 0.4))


func _process(delta: float) -> void:
	if not falha:
		return
	_prox -= delta
	if _prox <= 0.0:
		modulate.a = 0.35 if modulate.a > 0.5 else 1.0
		_prox = randf_range(0.04, 0.12) if modulate.a < 0.5 else randf_range(2.0, 7.0)
