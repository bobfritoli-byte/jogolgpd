class_name Veiculos
extends RefCounted
## Carros e motos da rua, com sombra e reflexo no asfalto.

const PASTA := "res://assets/cenario/rua/"


## A origem do nó fica no chão, no meio da imagem. O sprite se chama "Imagem".
static func novo(pai: Node, nome: String, z := 7) -> Node2D:
	var tex: Texture2D = load(PASTA + nome + ".png")
	var v := Node2D.new()
	v.z_index = z
	v.set_meta("largura", tex.get_width())
	pai.add_child(v)
	var meia := tex.get_width() / 2.0
	v.add_child(Desenho.new(func(ci):
		ci.draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.07))
		ci.draw_circle(Vector2.ZERO, meia, Color(0, 0, 0.03, 0.55))
		ci.draw_set_transform(Vector2.ZERO)))
	for espelho in [true, false]:
		var spr := Sprite2D.new()
		spr.name = "Reflexo" if espelho else "Imagem"
		spr.texture = tex
		spr.centered = false
		spr.flip_v = espelho
		spr.position = Vector2(-meia, 0 if espelho else -tex.get_height())
		if espelho:
			spr.modulate = Color(0.6, 0.65, 0.85, 0.28)
		v.add_child(spr)
	return v


## Faróis acesos, para veículos virados para a direita.
static func farois(v: Node2D, x: float, y: float) -> void:
	var facho := Desenho.new(func(ci):
		var perto := Color(1.0, 0.93, 0.7, 0.24)
		var longe := Color(1.0, 0.93, 0.7, 0.0)
		ci.draw_polygon(PackedVector2Array([Vector2(x, y - 2), Vector2(x + 150, y - 22), Vector2(x + 150, 4), Vector2(x, y + 3)]), PackedColorArray([perto, longe, longe, perto])))
	facho.material = Atmosfera.sem_sombra(true)
	v.add_child(facho)
	var luz := PointLight2D.new()
	luz.texture = Atmosfera.textura_halo()
	luz.texture_scale = 1.4
	luz.color = Color(1.0, 0.92, 0.7)
	luz.energy = 1.1
	luz.position = Vector2(x + 50, y)
	v.add_child(luz)
