class_name Npc
extends Node2D
## Personagem parado (sprite do PixelLab) que respira 1 pixel e pode
## mostrar um "!" quando tem algo a dizer.

var spr: Sprite2D
var alerta := false:
	set(v):
		alerta = v
		if _alerta:
			_alerta.visible = v
var _t := randf() * TAU
var _alerta: Label


func configurar(pasta: String, direcao: String) -> Npc:
	spr = Sprite2D.new()
	spr.texture = load("res://assets/personagens/%s/%s.png" % [pasta, direcao])
	spr.centered = false
	spr.offset = Vector2(-32, -64)
	add_child(spr)
	_alerta = Label.new()
	_alerta.text = "!"
	_alerta.add_theme_font_size_override("font_size", 18)
	_alerta.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_alerta.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.0))
	_alerta.add_theme_constant_override("outline_size", 4)
	_alerta.position = Vector2(-4, -92)
	_alerta.visible = alerta
	_alerta.material = Atmosfera.sem_sombra()
	add_child(_alerta)
	return self


## Anda até x com a animação de assets/personagens/<pasta>/anim/andar e para
## olhando para a frente. Sem animação, desliza.
func caminhar(x: float, velocidade := 60.0) -> void:
	var pasta := spr.texture.resource_path.get_base_dir()
	var quadros: Array = []
	while ResourceLoader.exists("%s/anim/andar/%d.png" % [pasta, quadros.size()]):
		quadros.append(load("%s/anim/andar/%d.png" % [pasta, quadros.size()]))
	olhar("east")
	var parado := spr.texture
	spr.flip_h = x < position.x
	alerta = false
	var andado := 0.0
	while absf(position.x - x) > 0.5:
		await get_tree().process_frame
		var antes := position.x
		position.x = move_toward(position.x, x, velocidade * get_process_delta_time())
		andado += absf(position.x - antes)
		if not quadros.is_empty():
			spr.texture = quadros[int(andado / 5.0) % quadros.size()]
	spr.texture = parado


func olhar(direcao: String) -> void:
	spr.texture = load(spr.texture.resource_path.get_base_dir() + "/%s.png" % direcao)


func _process(delta: float) -> void:
	_t += delta * 2.0
	spr.scale.y = 1.0 + (1.0 / 62.0 if sin(_t) > 0.2 else 0.0)
	if _alerta and _alerta.visible:
		_alerta.position.y = -92 + round(sin(_t * 2.5) * 2.0)
