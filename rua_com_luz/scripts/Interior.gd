class_name Interior
extends RefCounted
## Peças comuns das cenas internas em pixel art: sala de fundo, móveis com
## sombra, chuva na janela e a salinha de vidro da TI.

const BASE := "res://assets/cenario/"


static func imagem(caminho: String) -> Texture2D:
	return load(BASE + caminho + ".png")


## Parede e piso. As lâmpadas do teto (sala_luz) ignoram a escuridão da cena.
static func sala(pai: Node, pasta: String) -> void:
	for camada in ["sala", "sala_luz"]:
		if not ResourceLoader.exists(BASE + pasta + "/" + camada + ".png"):
			continue
		var spr := Sprite2D.new()
		spr.texture = imagem(pasta + "/" + camada)
		spr.centered = false
		if camada == "sala_luz":
			spr.material = Atmosfera.sem_sombra()
		pai.add_child(spr)


## Móvel apoiado no chão (com sombra) ou, com "parede", pendurado: aí y é o topo.
static func movel(pai: Node, caminho: String, x: float, y: float, z := 1, parede := false) -> Sprite2D:
	var tex := imagem(caminho)
	var no := Node2D.new()
	no.position = Vector2(x, y)
	no.z_index = z
	pai.add_child(no)
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	if parede:
		no.add_child(Desenho.new(func(ci): ci.draw_rect(Rect2(2, 3, w, h), Color(0, 0, 0.02, 0.28))))
	else:
		no.add_child(Desenho.new(func(ci):
			ci.draw_set_transform(Vector2(w / 2.0, 0), 0.0, Vector2(1.0, minf(0.25, 10.0 / w)))
			ci.draw_circle(Vector2.ZERO, w / 2.0 + 3.0, Color(0, 0.01, 0.03, 0.4))
			ci.draw_set_transform(Vector2.ZERO)))
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.position = Vector2(0, 0 if parede else -h)
	no.add_child(spr)
	return spr


## Cidade de dia sob chuva, para ficar atrás dos vidros transparentes.
static func chuva_de_dia(ci: CanvasItem, r: Rect2, semente: int) -> void:
	for i in 8:
		var k := i / 7.0
		ci.draw_rect(Rect2(r.position.x, r.position.y + r.size.y * i / 8.0, r.size.x, r.size.y / 8.0 + 1), Color(0.42, 0.5, 0.6).lerp(Color(0.66, 0.71, 0.76), k))
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	for plano in 2:
		var x := r.position.x
		while x < r.end.x:
			var w := rng.randf_range(14, 30)
			var h := rng.randf_range(0.3, 0.75 - plano * 0.2) * r.size.y
			var cor := Color(0.42, 0.48, 0.56) if plano == 0 else Color(0.3, 0.35, 0.44)
			w = minf(w, r.end.x - x)
			ci.draw_rect(Rect2(x, r.end.y - h, w, h), cor)
			for j in int(h / 9.0):
				if rng.randf() < 0.35 and w > 8:
					ci.draw_rect(Rect2(x + rng.randf_range(2, w - 5), r.end.y - h + 4 + j * 9, 2, 3), Color(0.95, 0.85, 0.6, 0.7))
			x += w + rng.randf_range(0, 5)
	var t := Time.get_ticks_msec() / 1000.0
	for i in int(r.size.x * 0.4):
		var gx := r.position.x + fposmod(i * 0.618034 * r.size.x - t * 34.0, r.size.x)
		var gy := r.position.y + fmod(i * 53.7 + t * 240.0, r.size.y - 7)
		ci.draw_line(Vector2(gx, gy), Vector2(gx - 1, gy + 6), Color(0.88, 0.93, 1.0, 0.5), 1.0)


## Conteúdo de uma tela ligada: linhas de texto coloridas.
static func tela_ligada(ci: CanvasItem, r: Rect2, semente := 0) -> void:
	ci.draw_rect(r, Color(0.1, 0.24, 0.36))
	ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color(0.35, 0.65, 0.8))
	for k in int((r.size.y - 4) / 3.0):
		var w := 5.0 + float((k * 7 + semente * 5) % int(r.size.x - 8))
		ci.draw_rect(Rect2(r.position + Vector2(2, 4 + k * 3), Vector2(w, 1)), Color(0.55, 0.9, 0.95, 0.85))


## Salinha de TI: fundo escuro, equipamentos, vidro por cima e placa. Em "racks",
## o x de cada servidor; "bancada" põe a mesa com monitores no painel da direita.
static func sala_ti(pai: Node, x: float, chao: float, racks: Array, bancada: bool) -> void:
	var sala := Node2D.new()
	sala.position = Vector2(x, chao)
	sala.z_index = 1
	pai.add_child(sala)
	sala.add_child(Desenho.new(func(ci):
		ci.draw_rect(Rect2(3, -121, 186, 120), Color(0.13, 0.17, 0.25))
		for px in range(24, 189, 24):
			ci.draw_rect(Rect2(px, -121, 1, 112), Color(0.1, 0.13, 0.2))
		ci.draw_rect(Rect2(3, -101, 186, 3), Color(0.2, 0.25, 0.34))  # eletrocalha
		ci.draw_rect(Rect2(90, -112, 3, 14), Color(0.2, 0.4, 0.75))
		ci.draw_rect(Rect2(95, -112, 2, 14), Color(0.75, 0.6, 0.2))
		ci.draw_rect(Rect2(3, -9, 186, 9), Color(0.24, 0.29, 0.38))))
	var pecas: Array = [["ti_nobreak", 18, -6]]
	for rx in racks:
		pecas.append(["servidor", rx, -3])
	if bancada:
		pecas.append_array([["ti_ar", 131, -92], ["ti_mesa", 127, -5], ["ti_cadeira", 142, -3]])
	for m in pecas:
		var spr := Sprite2D.new()
		spr.texture = imagem("clinica/" + m[0])
		spr.centered = false
		spr.position = Vector2(m[1], m[2] - spr.texture.get_height())
		sala.add_child(spr)
	var brilhos := Desenho.new(func(ci): _brilhos_ti(ci, racks, bancada), 0.0, true)
	brilhos.material = Atmosfera.sem_sombra()
	sala.add_child(brilhos)
	var vidro := Sprite2D.new()
	vidro.texture = imagem("clinica/ti_vidro")
	vidro.centered = false
	vidro.position = Vector2(0, 1 - vidro.texture.get_height())
	sala.add_child(vidro)
	var frente := Desenho.new(_placa_ti)
	frente.material = Atmosfera.sem_sombra()
	sala.add_child(frente)


## Telas e luzinhas do servidor (atrás do vidro) e o reflexo do vidro.
static func _brilhos_ti(ci: CanvasItem, racks: Array, bancada: bool) -> void:
	var t := Time.get_ticks_msec() / 250
	for rx in racks:
		for i in 11:
			var a := 1.0 if (t + i * 3 + int(rx)) % 5 != 0 else 0.15
			ci.draw_rect(Rect2(rx + 29, -106 + i * 9, 1, 1), Color(0.35, 1.0, 0.5, a))
			ci.draw_rect(Rect2(rx + 31, -106 + i * 9, 1, 1), Color(1.0, 0.7, 0.2, 1.1 - a))
	for tela in [Rect2(133, -49, 20, 13), Rect2(158, -49, 20, 13)] if bancada else []:
		ci.draw_rect(tela, Color(0.08, 0.2, 0.32))
		for k in 5:
			var w := 5 + (k * 7 + int(tela.position.x)) % 11
			ci.draw_rect(Rect2(tela.position + Vector2(2, 1 + k * 2.4), Vector2(w, 1)), Color(0.45, 0.95, 0.8, 0.85) if k % 3 else Color(1.0, 0.75, 0.35, 0.9))
	ci.draw_rect(Rect2(34, -17, 4, 2), Color(0.4, 1.0, 0.5))
	for v in [[66, 121, -117, -10], [127, 180, -117, -10], [12, 47, -89, -7]]:
		var x0: float = v[0]
		var x1: float = v[1]
		var alt: float = v[3] - v[2]
		ci.draw_rect(Rect2(x0, v[2], x1 - x0, alt), Color(0.5, 0.75, 1.0, 0.05))
		for f in [[0.45, 9.0], [0.78, 4.0]]:
			var c: float = lerpf(x0, x1, f[0])
			var pts := PackedVector2Array()
			for p in [Vector2(c, v[2]), Vector2(c + f[1], v[2]), Vector2(c + f[1] - alt * 0.3, v[3]), Vector2(c - alt * 0.3, v[3])]:
				pts.append(Vector2(clampf(p.x, x0, x1), p.y))
			ci.draw_colored_polygon(pts, Color(0.8, 0.92, 1.0, 0.07))


static func _placa_ti(ci: CanvasItem) -> void:
	var r := Rect2(73, -157, 46, 24)
	ci.draw_rect(r, Color(0.04, 0.09, 0.14))
	ci.draw_rect(r, Color(0.35, 0.8, 1.0, 0.9), false, 1.0)
	var f := ThemeDB.fallback_font
	var w := f.get_string_size("TI", HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	ci.draw_string(f, Vector2(96 - w / 2.0, -139), "TI", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.75, 0.95, 1.0))
	ci.draw_rect(Rect2(83, -133, 2, 3), Color(0.15, 0.2, 0.28))
	ci.draw_rect(Rect2(107, -133, 2, 3), Color(0.15, 0.2, 0.28))
	ci.draw_rect(Rect2(57, -49, 2, 1), Color(1.0, 0.25, 0.2))  # leitor de crachá travado


## Escritório do detetive: usado no Caso 3 e no boletim da perseguição.
static func escritorio(pai: Node, x_mesa: float, noite := false) -> void:
	var janela := Desenho.new(func(ci): chuva_de_dia(ci, Rect2(50, 162, 116, 108), 7), 0.0, true)
	if noite:
		janela.modulate = Color(0.3, 0.32, 0.55)
	pai.add_child(janela)
	sala(pai, "escritorio")
	movel(pai, "escritorio/tapete", 300, 338, 0)
	movel(pai, "escritorio/quadro", 538, 116, 1, true)
	movel(pai, "escritorio/cabide", 186, 300 + 1)
	movel(pai, "escritorio/poltrona", 240, 300 + 1)
	movel(pai, "escritorio/arquivo", 462, 300 + 1)
	movel(pai, "escritorio/estante", 562, 300 + 1)
	movel(pai, "escritorio/mesa", x_mesa - 47, 300 + 2, 3)
	var clima := Atmosfera.new().montar_interior(Color(0.5, 0.48, 0.6) if noite else Color(0.72, 0.68, 0.7))
	pai.add_child(clima)
	# claridade cinzenta pela janela, luminária verde na mesa e uma lâmpada fraca no teto
	clima.luz(Vector2(108, 215), Color(0.7, 0.82, 1.0), 170.0, 0.3 if noite else 0.9, 0.0, 0.0 if noite else 0.1)
	clima.luz(Vector2(200, 320), Color(0.65, 0.78, 1.0), 120.0, 0.15 if noite else 0.35, 0.0, 0.0)
	clima.luz(Vector2(x_mesa - 26, 240), Color(1.0, 0.82, 0.45), 115.0, 1.1, 0.06, 0.2)
	clima.luz(Vector2(590, 120), Color(1.0, 0.8, 0.5), 150.0, 0.7, 0.0, 0.0)
	clima.luz(Vector2(704, 236), Color(0.85, 0.9, 0.8), 60.0, 0.6, 0.0, 0.12)
