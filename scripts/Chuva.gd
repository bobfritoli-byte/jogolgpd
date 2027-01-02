class_name Chuva
extends Node2D
## Chuva em espaço de tela, com respingos no chão.

var quantidade := 240
var area := Rect2(-40, -20, 720, 380)
## Quanto o vento deita a chuva.
var inclinacao := 0.16
var chao_min := 300.0
var chao_max := 360.0
var cor := Color(0.62, 0.74, 0.92, 0.38)
var _gotas: Array = []
var _respingos: Array = []


func _ready() -> void:
	for i in quantidade:
		_gotas.append(_nova(true))


func _nova(qualquer_altura: bool) -> Array:
	var y := randf_range(area.position.y, area.end.y) if qualquer_altura else area.position.y - randf() * 40.0
	return [randf_range(area.position.x, area.end.x), y, randf_range(330.0, 520.0), randf_range(5.0, 11.0), randf_range(chao_min, chao_max)]


func _process(delta: float) -> void:
	for g in _gotas:
		g[1] += g[2] * delta
		g[0] -= g[2] * delta * inclinacao
		if g[1] >= g[4]:
			if g[4] < area.end.y - 2:
				_respingos.append([g[0], g[4], 0.0])
			var n := _nova(false)
			for k in 5:
				g[k] = n[k]
	for r in _respingos:
		r[2] += delta
	_respingos = _respingos.filter(func(r): return r[2] < 0.18)
	queue_redraw()


func _draw() -> void:
	for g in _gotas:
		draw_line(Vector2(g[0], g[1]), Vector2(g[0] + g[3] * inclinacao, g[1] - g[3]), cor, 1.0)
	for r in _respingos:
		var k: float = r[2] / 0.18
		var a := 0.45 * (1.0 - k)
		draw_line(Vector2(r[0] - 1 - k * 4, r[1] - k * 3), Vector2(r[0] - 1, r[1]), Color(cor, a), 1.0)
		draw_line(Vector2(r[0] + 1 + k * 4, r[1] - k * 3), Vector2(r[0] + 1, r[1]), Color(cor, a), 1.0)
