class_name Desenho
extends Node2D
## Nó que desenha com uma função externa. Com "fator" diferente de zero,
## vira uma camada de parallax (acompanha a câmera nessa proporção).

var funcao: Callable
var fator := 0.0
var animado := false


func _init(f: Callable = Callable(), parallax := 0.0, anima := false) -> void:
	funcao = f
	fator = parallax
	animado = anima


func _process(_delta: float) -> void:
	if fator != 0.0:
		var cam := get_viewport().get_camera_2d()
		if cam:
			position.x = (cam.get_screen_center_position().x - 320.0) * fator
	if animado:
		queue_redraw()


func _draw() -> void:
	if funcao.is_valid():
		funcao.call(self)
