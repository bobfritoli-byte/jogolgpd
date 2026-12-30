class_name Veiculos3D
extends RefCounted
## Motos e carros em blocos, provisórios. A frente é -Z e o chão, y = 0.


static var _mancha: StandardMaterial3D


static func _roda(r: Rua3D, no: Node3D, onde: Vector3, raio: float, larg: float) -> void:
	r.cilindro(no, raio, larg, onde, r.cor(Color(0.05, 0.05, 0.07)), Vector3(0, 0, PI / 2.0))
	r.cilindro(no, raio * 0.55, larg + 0.02, onde, r.cor(Color(0.42, 0.43, 0.5)), Vector3(0, 0, PI / 2.0))


static func _sombra(r: Rua3D, no: Node3D, tam: Vector2) -> void:
	if _mancha == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0.02, 0.8), Color(0, 0, 0.02, 0.6), Color(0, 0, 0.02, 0.0)])
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		_mancha = StandardMaterial3D.new()
		_mancha.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mancha.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_mancha.albedo_texture = tex
	var s := r.placa(no, tam * 1.25, Vector3(0, 0.03, 0), _mancha, Vector3(-PI / 2.0, 0, 0))
	s.name = "Sombra"


## Devolve {no, corpo, cachecol}. O "corpo" inclina nas curvas; a sombra não.
static func moto(r: Rua3D, vazador: bool, texto_placa := "") -> Dictionary:
	var no := Node3D.new()
	_sombra(r, no, Vector2(0.9, 2.3))
	var c := Node3D.new()
	no.add_child(c)
	var lata := r.cor(Color(0.23, 0.17, 0.33) if vazador else Color(0.62, 0.1, 0.12))
	var preto := r.cor(Color(0.09, 0.09, 0.12))
	var metal := r.cor(Color(0.55, 0.57, 0.65))
	var casaco := r.cor(Color(0.34, 0.24, 0.42) if vazador else Color(0.14, 0.36, 0.37))
	var calca := r.cor(Color(0.13, 0.15, 0.2))
	_roda(r, c, Vector3(0, 0.33, 0.72), 0.33, 0.2)
	_roda(r, c, Vector3(0, 0.33, -0.78), 0.33, 0.14)
	r.caixa(c, Vector3(0.3, 0.36, 0.7), Vector3(0, 0.52, -0.05), preto)
	r.caixa(c, Vector3(0.36, 0.26, 0.62), Vector3(0, 0.86, -0.28), lata)
	r.caixa(c, Vector3(0.32, 0.13, 0.75), Vector3(0, 0.84, 0.38), preto)
	r.caixa(c, Vector3(0.24, 0.16, 0.42), Vector3(0, 0.82, 0.78), lata, Vector3(0.25, 0, 0))
	r.caixa(c, Vector3(0.07, 0.72, 0.07), Vector3(0.12, 0.66, -0.74), metal, Vector3(-0.35, 0, 0))
	r.caixa(c, Vector3(0.07, 0.72, 0.07), Vector3(-0.12, 0.66, -0.74), metal, Vector3(-0.35, 0, 0))
	r.caixa(c, Vector3(0.8, 0.05, 0.05), Vector3(0, 1.08, -0.52), preto)
	r.cilindro(c, 0.075, 0.8, Vector3(0.22, 0.36, 0.5), metal, Vector3(PI / 2.0, 0, 0))
	if vazador:
		r.caixa(c, Vector3(0.42, 0.42, 0.4), Vector3(0, 0.88, -0.72), lata, Vector3(-0.4, 0, 0))
	else:
		r.cilindro(c, 0.075, 0.8, Vector3(-0.22, 0.36, 0.5), metal, Vector3(PI / 2.0, 0, 0))
	r.caixa(c, Vector3(0.2, 0.09, 0.06), Vector3(0, 0.84, 1.0), r.cor(Color(1.0, 0.16, 0.12), 1.0))
	r.placa(c, Vector2(1.1, 0.9), Vector3(0, 0.84, 1.05), r.halo(Color(1.0, 0.15, 0.1, 0.5)))
	# piloto
	var tomba := -0.75 if vazador else -0.3
	var tronco := Node3D.new()
	tronco.position = Vector3(0, 0.95, 0.3)
	tronco.rotation.x = tomba
	c.add_child(tronco)
	r.caixa(tronco, Vector3(0.44, 0.62, 0.26), Vector3(0, 0.3, 0), casaco)
	r.caixa(tronco, Vector3(0.5, 0.2, 0.28), Vector3(0, 0.52, 0), casaco)
	r.bola(tronco, 0.21, Vector3(0, 0.82, -0.04), r.cor(Color(0.2, 0.2, 0.25) if vazador else Color(0.3, 0.32, 0.4)))
	if not vazador:
		r.caixa(tronco, Vector3(0.07, 0.3, 0.34), Vector3(0, 0.88, 0.0), r.cor(Color(0.7, 0.12, 0.15)))
	r.caixa(tronco, Vector3(0.3, 0.12, 0.1), Vector3(0, 0.82, -0.18), r.cor(Color(0.35, 0.75, 0.85) if not vazador else Color(0.25, 0.2, 0.35)))
	for l in [-1.0, 1.0]:
		r.caixa(c, Vector3(0.13, 0.13, 0.62), Vector3(l * 0.32, 1.2, -0.24), casaco, Vector3(-0.45, l * 0.12, 0))
		r.caixa(c, Vector3(0.17, 0.18, 0.56), Vector3(l * 0.24, 0.84, 0.06), calca, Vector3(0.2, 0, 0))
		r.caixa(c, Vector3(0.14, 0.5, 0.16), Vector3(l * 0.26, 0.54, 0.0), calca, Vector3(-0.35, 0, 0))
		r.caixa(c, Vector3(0.13, 0.1, 0.28), Vector3(l * 0.27, 0.3, 0.02), r.cor(Color(0.2, 0.13, 0.1)))
	var d := {"no": no, "corpo": c}
	if vazador:
		r.caixa(tronco, Vector3(0.4, 0.46, 0.24), Vector3(0, 0.32, 0.25), r.cor(Color(0.45, 0.29, 0.16)))
		r.caixa(tronco, Vector3(0.3, 0.2, 0.06), Vector3(0, 0.22, 0.39), r.cor(Color(0.36, 0.23, 0.13)))
		for i in 3:
			r.caixa(tronco, Vector3(0.17, 0.26, 0.02), Vector3(-0.1 + i * 0.1, 0.62, 0.2 + i * 0.04), r.cor(Color(0.92, 0.92, 0.86), 0.85), Vector3(0.2, 0, -0.35 + i * 0.35))
		var pl := Node3D.new()
		pl.position = Vector3(0, 0.6, 1.06)
		c.add_child(pl)
		r.caixa(pl, Vector3(0.52, 0.27, 0.02), Vector3.ZERO, r.cor(Color(0.93, 0.93, 0.9), 0.9))
		r.caixa(pl, Vector3(0.52, 0.06, 0.03), Vector3(0, 0.105, 0), r.cor(Color(0.16, 0.3, 0.72), 1.0))
		var t := Label3D.new()
		t.text = texto_placa
		t.font_size = 48
		t.pixel_size = 0.0023
		t.modulate = Color(0.05, 0.05, 0.1)
		t.outline_size = 0
		t.position = Vector3(0, -0.03, 0.02)
		pl.add_child(t)
		d["placa"] = pl
	else:
		var pano := r.cor(Color(0.8, 0.14, 0.16))
		r.caixa(tronco, Vector3(0.36, 0.13, 0.34), Vector3(0, 0.62, 0), pano)
		var ponta := Node3D.new()
		ponta.position = Vector3(0.08, 0.62, 0.15)
		tronco.add_child(ponta)
		r.caixa(ponta, Vector3(0.12, 0.05, 0.6), Vector3(0, 0, 0.3), pano)
		d["cachecol"] = ponta
	return d


static func carro(r: Rua3D, tipo: String) -> Node3D:
	var no := Node3D.new()
	_sombra(r, no, Vector2(2.1, 4.8))
	var cores := {"carro_seda": Color(0.55, 0.11, 0.15), "carro_furgao": Color(0.24, 0.42, 0.42), "taxi": Color(0.95, 0.55, 0.1)}
	var lata := r.cor(cores[tipo])
	var vidro := r.cor(Color(0.1, 0.14, 0.22))
	var furgao := tipo == "carro_furgao"
	r.caixa(no, Vector3(1.75, 0.62, 4.3), Vector3(0, 0.62, 0), lata)
	if furgao:
		r.caixa(no, Vector3(1.7, 1.05, 3.1), Vector3(0, 1.45, 0.55), lata)
		r.caixa(no, Vector3(1.5, 0.5, 0.05), Vector3(0, 1.55, 2.11), vidro)
		r.caixa(no, Vector3(1.72, 0.09, 3.12), Vector3(0, 1.0, 0.55), r.cor(Color(0.9, 0.72, 0.3)))
	else:
		r.caixa(no, Vector3(1.5, 0.52, 2.1), Vector3(0, 1.18, 0.15), lata)
		r.caixa(no, Vector3(1.32, 0.4, 0.05), Vector3(0, 1.17, 1.2), vidro)
		r.caixa(no, Vector3(1.53, 0.34, 1.7), Vector3(0, 1.18, 0.15), vidro)
	if tipo == "taxi":
		r.caixa(no, Vector3(0.6, 0.2, 0.24), Vector3(0, 1.55, 0.1), r.cor(Color(1.0, 0.95, 0.75), 1.0))
		r.caixa(no, Vector3(1.77, 0.1, 4.32), Vector3(0, 0.72, 0), r.cor(Color(0.08, 0.08, 0.08)))
	r.caixa(no, Vector3(1.78, 0.16, 0.14), Vector3(0, 0.42, 2.14), r.cor(Color(0.3, 0.31, 0.36)))
	r.caixa(no, Vector3(0.42, 0.13, 0.03), Vector3(0, 0.6, 2.17), r.cor(Color(0.85, 0.85, 0.82)))
	for l in [-1.0, 1.0]:
		r.caixa(no, Vector3(0.3, 0.17, 0.05), Vector3(l * 0.68, 0.74, 2.15), r.cor(Color(1.0, 0.14, 0.1), 1.0))
		r.placa(no, Vector2(1.3, 1.0), Vector3(l * 0.68, 0.74, 2.2), r.halo(Color(1.0, 0.12, 0.1, 0.5)))
		r.placa(no, Vector2(0.7, 3.4), Vector3(l * 0.68, 0.05, 3.9), r.halo(Color(1.0, 0.12, 0.1, 0.35)), Vector3(-PI / 2.0, 0, 0))
		for z in [-1.35, 1.35]:
			_roda(r, no, Vector3(l * 0.82, 0.33, z), 0.33, 0.2)
	return no


static func cavalete(r: Rua3D) -> Node3D:
	var no := Node3D.new()
	_sombra(r, no, Vector2(1.7, 0.7))
	for l in [-0.6, 0.6]:
		r.caixa(no, Vector3(0.08, 0.8, 0.4), Vector3(l, 0.4, 0), r.cor(Color(0.5, 0.52, 0.58)))
	for i in 6:
		r.caixa(no, Vector3(0.28, 0.3, 0.06), Vector3(-0.7 + i * 0.28, 0.7, 0.05), r.cor(Color(0.95, 0.4, 0.12) if i % 2 else Color(0.95, 0.95, 0.9), 0.9))
	r.bola(no, 0.09, Vector3(0, 0.95, 0), r.cor(Color(1.0, 0.75, 0.25), 1.0))
	r.placa(no, Vector2(1.2, 1.2), Vector3(0, 0.95, 0.1), r.halo(Color(1.0, 0.7, 0.2, 0.6)))
	return no


static func buraco(r: Rua3D) -> Node3D:
	var no := Node3D.new()
	r.cilindro(no, 0.95, 0.03, Vector3(0, 0.015, 0), r.cor(Color(0.34, 0.34, 0.42)))
	r.cilindro(no, 0.78, 0.03, Vector3(0, 0.025, 0), r.cor(Color(0.0, 0.0, 0.01), 1.0))
	return no
