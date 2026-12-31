class_name Veiculos3D
extends RefCounted
## Motos (desenhos vistos de costas) e carros em blocos. A frente é -Z e o chão, y = 0.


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


## Medidas nas imagens originais, a partir do ponto onde a roda toca o chão:
## [lanterna x, y, placa x, y, giro da placa]. A pose "curva" é para a esquerda.
const POSES := {
	"detetive": {"reto": [0, 475], "curva": [-145, 462], "punho": [0, 475]},
	"vazador": {"reto": [0, 660, 0, 468, 0.0], "curva": [-202, 640, -139, 457, 0.27], "olha": [0, 660, 0, 468, 0.0]},
}
const PX_MOTO := 98.0            # pixels por metro nas imagens já reduzidas
const DEITADA := 0.3             # quanto a pose "curva" já vem inclinada


## Moto e piloto são desenhos vistos de costas, sempre virados para trás.
## Devolve {no, corpo, figura, brilho, mats, quem, pose, lado} e, no vazador, {placa}.
static func moto(r: Rua3D, vazador: bool, texto_placa := "") -> Dictionary:
	var quem := "vazador" if vazador else "detetive"
	var no := Node3D.new()
	_sombra(r, no, Vector2(0.95, 1.7))
	var c := Node3D.new()
	no.add_child(c)
	var figura := MeshInstance3D.new()
	c.add_child(figura)
	var mats := {}
	for pose in POSES[quem]:
		var im: Image = load("res://assets/perseguicao3d/%s_%s.png" % [quem, pose]).get_image()
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		im.generate_mipmaps()
		var m := StandardMaterial3D.new()
		m.albedo_texture = ImageTexture.create_from_image(im)
		m.albedo_color = Color(1.45, 1.42, 1.55) if vazador else Color(0.95, 0.96, 1.06)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.5
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var q := QuadMesh.new()
		q.size = Vector2(im.get_width(), im.get_height()) / PX_MOTO
		q.center_offset = Vector3(0, q.size.y / 2.0, 0)
		mats[pose] = [m, q]
	var brilho := r.placa(c, Vector2(0.75, 0.5), Vector3.ZERO, r.halo(Color(1.0, 0.2, 0.12, 0.3)))
	r.placa(no, Vector2(0.8, 2.4), Vector3(0, 0.05, 1.3), r.halo(Color(1.0, 0.15, 0.1, 0.3)), Vector3(-PI / 2.0, 0, 0))
	var d := {"no": no, "corpo": c, "figura": figura, "brilho": brilho, "mats": mats, "quem": quem, "pose": "", "lado": 1.0}
	if vazador:
		var pl := Node3D.new()
		c.add_child(pl)
		r.placa(pl, Vector2(0.25, 0.035), Vector3(0, 0.05, 0), r.cor(Color(0.16, 0.3, 0.72), 1.0))
		var t := Label3D.new()
		t.text = texto_placa
		t.font_size = 48
		t.pixel_size = 0.00115
		t.modulate = Color(0.05, 0.05, 0.1)
		t.outline_size = 0
		t.position = Vector3(0, -0.02, 0.002)
		pl.add_child(t)
		d["placa"] = pl
	posar(d, 0.0)
	return d


## Escolhe o desenho conforme a inclinação (positiva = esquerda) e completa o
## resto girando. "extra" é a pose especial, usada só quando a moto está reta.
static func posar(d: Dictionary, inclina: float, extra := "") -> void:
	var solta := 0.11 if d["pose"] == "curva" else 0.17  # evita ficar trocando
	var pose := "curva" if absf(inclina) > solta else (extra if extra != "" else "reto")
	var lado := -1.0 if pose == "curva" and inclina < 0.0 else 1.0
	d["corpo"].rotation.z = inclina - (DEITADA * lado if pose == "curva" else 0.0)
	if pose == d["pose"] and lado == d["lado"]:
		return
	d["pose"] = pose
	d["lado"] = lado
	var m: Array = d["mats"][pose]
	d["figura"].mesh = m[1]
	d["figura"].material_override = m[0]
	d["figura"].scale.x = lado
	var v: Array = POSES[d["quem"]][pose]
	var e := 1.0 / 6.0 / PX_MOTO
	d["brilho"].position = Vector3(v[0] * e * lado, v[1] * e, 0.05)
	if d.has("placa"):
		d["placa"].position = Vector3(v[2] * e * lado, v[3] * e, 0.02)
		d["placa"].rotation.z = v[4] * lado


static var _malhas := {}
static var _tintas := {}


static func _tinta(c: Color, aspera := 0.3) -> StandardMaterial3D:
	var id := "%s%.2f" % [c.to_html(), aspera]
	if not _tintas.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = aspera
		m.metallic_specular = 0.8
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_tintas[id] = m
	return _tintas[id]


## Casca feita de fatias ao longo do carro. Cada fatia é
## [z, altura de baixo, altura de cima, meia largura embaixo, meia largura em cima].
static func _casca(r: Rua3D, no: Node3D, id: String, fatias: Array, material: Material) -> void:
	if not _malhas.has(id):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var aneis: Array = []
		for f in fatias:
			aneis.append([Vector3(-f[3], f[1], f[0]), Vector3(-f[4], f[2], f[0]), Vector3(f[4], f[2], f[0]), Vector3(f[3], f[1], f[0])])
		var faces: Array = [[aneis[0][3], aneis[0][2], aneis[0][1], aneis[0][0]], aneis[-1]]
		for k in aneis.size() - 1:
			for l in 4:
				faces.append([aneis[k][l], aneis[k][(l + 1) % 4], aneis[k + 1][(l + 1) % 4], aneis[k + 1][l]])
		var centro := Vector3(0, (fatias[0][1] + fatias[0][2]) / 2.0, 0)
		for q in faces:
			var n: Vector3 = (q[1] - q[0]).cross(q[2] - q[0])
			if n.length() < 0.00001:
				n = (q[2] - q[0]).cross(q[3] - q[0])
			n = n.normalized()
			var meio: Vector3 = (q[0] + q[1] + q[2] + q[3]) / 4.0
			if n.dot(meio - Vector3(0, centro.y, meio.z if absf(n.z) < 0.9 else 0.0)) < 0.0:
				n = -n
			for v in [0, 1, 2, 0, 2, 3]:
				st.set_normal(n)
				st.add_vertex(q[v])
		_malhas[id] = st.commit()
	var m := MeshInstance3D.new()
	m.mesh = _malhas[id]
	m.material_override = material
	no.add_child(m)


## Coluna fina entre dois pontos da cabine.
static func _coluna(r: Rua3D, no: Node3D, a: Vector3, b: Vector3, material: Material) -> void:
	var m := r.caixa(no, Vector3(0.07, 0.07, snappedf(a.distance_to(b) + 0.04, 0.01)), (a + b) / 2.0, material)
	m.basis = Basis.looking_at((b - a).normalized(), Vector3.RIGHT)


static func carro(r: Rua3D, tipo: String, variante := -1) -> Node3D:
	var no := Node3D.new()
	_sombra(r, no, Vector2(2.2, 4.9))
	var furgao := tipo == "carro_furgao"
	var cores := {"carro_seda": [Color(0.6, 0.09, 0.12), Color(0.5, 0.53, 0.6), Color(0.13, 0.2, 0.42)],
		"carro_furgao": [Color(0.2, 0.45, 0.44), Color(0.72, 0.7, 0.64)], "taxi": [Color(0.95, 0.52, 0.08)]}
	var c: Color = cores[tipo][(variante if variante >= 0 else randi()) % cores[tipo].size()]
	var lata := _tinta(c)
	var escura := _tinta(c.darkened(0.45))
	var vidro := _tinta(Color(0.07, 0.1, 0.17), 0.08)
	var cromo := _tinta(Color(0.62, 0.65, 0.72), 0.2)
	var preto := r.cor(Color(0.04, 0.04, 0.06))
	var tras := 2.17
	var luz_y := 0.72
	if furgao:
		_casca(r, no, "furgao", [[-2.15, 0.36, 0.9, 0.76, 0.74], [-2.05, 0.28, 1.08, 0.86, 0.8], [-1.55, 0.26, 1.92, 0.88, 0.74], [-1.3, 0.26, 2.04, 0.88, 0.75], [1.9, 0.26, 2.06, 0.88, 0.76], [2.1, 0.28, 1.95, 0.87, 0.73], [2.15, 0.34, 1.0, 0.84, 0.82]], lata)
		_casca(r, no, "furgao_saia", [[-2.0, 0.24, 0.62, 0.885, 0.89], [2.0, 0.24, 0.62, 0.885, 0.89]], escura)
		# vidros acompanham a parede, que fecha um pouco para cima
		for l in [-1.0, 1.0]:
			for v in [[-1.05, 0.62], [-0.2, 0.86], [0.8, 0.86]]:
				r.caixa(no, Vector3(0.03, 0.46, v[1]), Vector3(l * 0.805, 1.55, v[0]), vidro, Vector3(0, 0, l * 0.072))
			r.caixa(no, Vector3(0.02, 1.2, 0.02), Vector3(l * 0.835, 1.12, -0.66), preto, Vector3(0, 0, l * 0.072))
		r.caixa(no, Vector3(1.24, 0.55, 0.03), Vector3(0, 1.5, 2.145), vidro, Vector3(0.055, 0, 0))
		r.caixa(no, Vector3(1.4, 0.03, 0.03), Vector3(0, 1.12, 2.16), preto)
		r.caixa(no, Vector3(0.24, 0.05, 0.05), Vector3(0, 1.04, 2.18), cromo)
		for x in [-0.45, 0.45]:  # bagageiro
			r.caixa(no, Vector3(0.05, 0.05, 2.7), Vector3(x, 2.15, 0.2), cromo)
		for z in [-0.9, 0.2, 1.3]:
			r.caixa(no, Vector3(1.1, 0.04, 0.05), Vector3(0, 2.13, z), cromo)
	else:
		_casca(r, no, "sedan", [[-2.18, 0.4, 0.66, 0.72, 0.7], [-2.08, 0.28, 0.74, 0.82, 0.77], [-0.95, 0.25, 0.88, 0.87, 0.8], [1.25, 0.25, 0.93, 0.87, 0.81], [1.95, 0.27, 0.93, 0.86, 0.78], [2.12, 0.3, 0.88, 0.84, 0.76], [2.16, 0.36, 0.6, 0.82, 0.81]], lata)
		_casca(r, no, "sedan_saia", [[-1.95, 0.22, 0.4, 0.86, 0.878], [1.95, 0.22, 0.4, 0.86, 0.878]], escura)
		_casca(r, no, "sedan_vidros", [[-0.98, 0.86, 0.88, 0.76, 0.76], [-0.22, 0.86, 1.38, 0.77, 0.6], [0.92, 0.9, 1.4, 0.77, 0.61], [1.5, 0.9, 0.93, 0.74, 0.74]], vidro)
		_casca(r, no, "sedan_teto", [[-0.3, 1.36, 1.39, 0.62, 0.6], [-0.1, 1.38, 1.45, 0.63, 0.56], [0.8, 1.4, 1.46, 0.64, 0.57], [1.0, 1.36, 1.4, 0.63, 0.6]], lata)
		for l in [-1.0, 1.0]:
			_coluna(r, no, Vector3(l * 0.77, 0.88, -0.96), Vector3(l * 0.61, 1.39, -0.22), lata)
			_coluna(r, no, Vector3(l * 0.785, 0.9, 0.33), Vector3(l * 0.62, 1.4, 0.33), lata)
			_coluna(r, no, Vector3(l * 0.75, 0.92, 1.48), Vector3(l * 0.62, 1.4, 0.93), lata)
			r.caixa(no, Vector3(0.02, 0.5, 0.02), Vector3(l * 0.85, 0.62, 0.33), preto)
			for z in [0.05, 1.0]:
				r.caixa(no, Vector3(0.03, 0.035, 0.17), Vector3(l * 0.835, 0.78, z), cromo)
		r.caixa(no, Vector3(1.5, 0.02, 0.02), Vector3(0, 0.935, 1.62), preto)  # tampa da mala
		if tipo == "taxi":
			r.caixa(no, Vector3(0.62, 0.05, 0.28), Vector3(0, 1.47, 0.3), preto)
			r.caixa(no, Vector3(0.56, 0.19, 0.2), Vector3(0, 1.58, 0.3), r.cor(Color(1.0, 0.93, 0.7), 1.0))
			var t := Label3D.new()
			t.text = "TÁXI"
			t.font_size = 48
			t.pixel_size = 0.0035
			t.modulate = Color(0.08, 0.06, 0.05)
			t.outline_size = 0
			t.position = Vector3(0, 1.575, 0.41)
			no.add_child(t)
			r.placa(no, Vector2(1.6, 0.9), Vector3(0, 1.58, 0.45), r.halo(Color(1.0, 0.8, 0.45, 0.35)))
			for l in [-1.0, 1.0]:
				for i in 14:  # faixa quadriculada
					r.caixa(no, Vector3(0.02, 0.07, 0.13), Vector3(l * 0.862, 0.6 + 0.07 * (i % 2), -0.85 + i * 0.13), preto)
	# para-choques, placa, lanternas, espelhos e rodas
	for z in [-2.19, tras]:
		r.caixa(no, Vector3(1.72, 0.15, 0.13), Vector3(0, 0.42, z), cromo)
		r.caixa(no, Vector3(1.74, 0.05, 0.14), Vector3(0, 0.42, z), preto)
	r.caixa(no, Vector3(0.44, 0.15, 0.03), Vector3(0, 0.6 if not furgao else 0.72, tras + 0.03), r.cor(Color(0.85, 0.85, 0.82)))
	r.cilindro(no, 0.045, 0.2, Vector3(0.5, 0.27, tras), cromo, Vector3(PI / 2.0, 0, 0))
	for l in [-1.0, 1.0]:
		var lx: float = l * (0.6 if not furgao else 0.72)
		r.caixa(no, Vector3(0.38 if not furgao else 0.17, 0.17 if not furgao else 0.42, 0.04), Vector3(lx, luz_y if not furgao else 0.86, tras), preto)
		r.caixa(no, Vector3(0.24 if not furgao else 0.13, 0.12 if not furgao else 0.2, 0.05), Vector3(lx + (l * 0.05 if not furgao else 0.0), luz_y if not furgao else 0.94, tras + 0.01), r.cor(Color(1.0, 0.13, 0.1), 1.0))
		r.caixa(no, Vector3(0.09 if not furgao else 0.13, 0.12, 0.05), Vector3(lx - (l * 0.13 if not furgao else 0.0), luz_y if not furgao else 0.75, tras + 0.01), r.cor(Color(1.0, 0.55, 0.12), 0.75))
		r.placa(no, Vector2(0.95, 0.7), Vector3(lx, luz_y if not furgao else 0.94, tras + 0.06), r.halo(Color(1.0, 0.12, 0.1, 0.42)))
		r.placa(no, Vector2(0.7, 3.4), Vector3(l * 0.62, 0.05, 3.9), r.halo(Color(1.0, 0.12, 0.1, 0.32)), Vector3(-PI / 2.0, 0, 0))
		r.placa(no, Vector2(1.7, 6.0), Vector3(l * 0.5, 0.05, -5.0), r.halo(Color(1.0, 0.9, 0.65, 0.3)), Vector3(-PI / 2.0, 0, 0))
		r.caixa(no, Vector3(0.18, 0.13, 0.09), Vector3(l * 0.95, 1.0 if not furgao else 1.35, -0.78 if not furgao else -1.35), lata)
		for z in [-1.38, 1.36]:
			r.cilindro(no, 0.41, 0.06, Vector3(l * 0.855, 0.37, z), preto, Vector3(0, 0, PI / 2.0))
			r.cilindro(no, 0.33, 0.22, Vector3(l * 0.8, 0.33, z), r.cor(Color(0.07, 0.07, 0.09)), Vector3(0, 0, PI / 2.0))
			r.cilindro(no, 0.2, 0.24, Vector3(l * 0.8, 0.33, z), cromo, Vector3(0, 0, PI / 2.0))
			r.cilindro(no, 0.07, 0.26, Vector3(l * 0.8, 0.33, z), preto, Vector3(0, 0, PI / 2.0))
	return no


## Sedã prata do Rodgers, estacionado: lanternas que dobram para o lado, rodas
## escuras e dois escapamentos. Sem marca, e a placa é inventada.
const PLACA_DO_CRIADOR := Vector3(0, 0.755, 2.405)


static func seda_prata(r: Rua3D) -> Node3D:
	var no := Node3D.new()
	_sombra(r, no, Vector2(2.3, 5.2))
	var lata := _tinta(Color(0.4, 0.42, 0.46), 0.25)
	var escura := _tinta(Color(0.24, 0.26, 0.29))
	var vidro := _tinta(Color(0.07, 0.1, 0.17), 0.08)
	var cromo := _tinta(Color(0.78, 0.8, 0.86), 0.15)
	var preto := r.cor(Color(0.04, 0.04, 0.06))
	var rubro := r.cor(Color(0.72, 0.05, 0.07), 0.55)
	# lateral de baixo, ombro, vidros e teto
	_casca(r, no, "prata_baixo", [[-2.38, 0.34, 0.6, 0.6, 0.66], [-2.25, 0.24, 0.62, 0.78, 0.82], [-1.6, 0.21, 0.63, 0.86, 0.91], [1.6, 0.21, 0.66, 0.86, 0.92], [2.24, 0.25, 0.66, 0.8, 0.87], [2.4, 0.34, 0.64, 0.72, 0.8]], lata)
	_casca(r, no, "prata_ombro", [[-2.36, 0.58, 0.68, 0.66, 0.6], [-2.1, 0.61, 0.79, 0.84, 0.74], [-1.0, 0.63, 0.93, 0.91, 0.8], [0.6, 0.65, 0.97, 0.92, 0.82], [1.7, 0.66, 1.03, 0.92, 0.79], [2.26, 0.65, 1.04, 0.87, 0.75], [2.39, 0.63, 0.94, 0.8, 0.72]], lata)
	_casca(r, no, "prata_saia", [[-2.0, 0.19, 0.33, 0.87, 0.895], [2.05, 0.19, 0.33, 0.87, 0.895]], escura)
	_casca(r, no, "prata_vidros", [[-1.12, 0.9, 0.93, 0.76, 0.76], [-0.25, 0.92, 1.41, 0.78, 0.6], [0.75, 0.95, 1.43, 0.78, 0.6], [1.35, 0.98, 1.22, 0.76, 0.66], [1.8, 1.0, 1.04, 0.73, 0.71]], vidro)
	_casca(r, no, "prata_teto", [[-0.36, 1.36, 1.39, 0.62, 0.59], [-0.1, 1.4, 1.47, 0.63, 0.55], [0.6, 1.42, 1.48, 0.63, 0.55], [1.0, 1.34, 1.39, 0.64, 0.6]], lata)
	for l in [-1.0, 1.0]:
		_coluna(r, no, Vector3(l * 0.77, 0.93, -1.08), Vector3(l * 0.61, 1.4, -0.27), lata)
		_coluna(r, no, Vector3(l * 0.79, 0.95, 0.3), Vector3(l * 0.62, 1.42, 0.3), preto)
		_coluna(r, no, Vector3(l * 0.74, 1.03, 1.78), Vector3(l * 0.62, 1.38, 0.98), lata)
		_coluna(r, no, Vector3(l * 0.795, 0.955, -0.95), Vector3(l * 0.77, 1.03, 1.6), cromo)
		for z in [-0.72, 0.3, 1.18]:
			r.caixa(no, Vector3(0.012, 0.56, 0.014), Vector3(l * 0.905, 0.62, z), preto)
		for z in [0.12, 1.02]:
			r.caixa(no, Vector3(0.03, 0.035, 0.19), Vector3(l * 0.875, 0.83, z), cromo)
		r.caixa(no, Vector3(0.2, 0.13, 0.1), Vector3(l * 0.95, 1.02, -0.72), preto)
		# lanterna: um pedaço atrás e outro na lateral
		r.caixa(no, Vector3(0.36, 0.17, 0.05), Vector3(l * 0.63, 0.85, 2.375), rubro, Vector3(-0.12, l * 0.1, 0))
		r.caixa(no, Vector3(0.05, 0.16, 0.3), Vector3(l * 0.815, 0.86, 2.2), rubro, Vector3(0, l * 0.12, l * 0.3))
		r.caixa(no, Vector3(0.12, 0.06, 0.055), Vector3(l * 0.53, 0.84, 2.385), r.cor(Color(0.85, 0.85, 0.88), 0.5), Vector3(-0.12, l * 0.1, 0))
		r.placa(no, Vector2(0.9, 0.6), Vector3(l * 0.63, 0.85, 2.44), r.halo(Color(1.0, 0.12, 0.1, 0.16)))
		r.caixa(no, Vector3(0.36, 0.13, 0.05), Vector3(l * 0.62, 0.62, -2.33), r.cor(Color(0.8, 0.84, 0.92), 0.35), Vector3(0, -l * 0.35, 0))
		r.caixa(no, Vector3(0.24, 0.04, 0.04), Vector3(l * 0.58, 0.42, 2.41), rubro)
		r.cilindro(no, 0.05, 0.16, Vector3(l * 0.52, 0.27, 2.36), cromo, Vector3(PI / 2.0, 0, 0))
		r.cilindro(no, 0.036, 0.17, Vector3(l * 0.52, 0.27, 2.36), preto, Vector3(PI / 2.0, 0, 0))
		for z in [-1.42, 1.4]:
			r.cilindro(no, 0.4, 0.05, Vector3(l * 0.9, 0.36, z), preto, Vector3(0, 0, PI / 2.0))
			r.cilindro(no, 0.34, 0.22, Vector3(l * 0.83, 0.34, z), r.cor(Color(0.07, 0.07, 0.09)), Vector3(0, 0, PI / 2.0))
			r.cilindro(no, 0.235, 0.235, Vector3(l * 0.83, 0.34, z), r.cor(Color(0.13, 0.13, 0.16)), Vector3(0, 0, PI / 2.0))
			for k in 5:  # raios da roda
				r.caixa(no, Vector3(0.24, 0.04, 0.2), Vector3(l * 0.835, 0.34 + sin(k * TAU / 5.0) * 0.11, z + cos(k * TAU / 5.0) * 0.11), r.cor(Color(0.24, 0.25, 0.29)), Vector3(-k * TAU / 5.0, 0, 0))
	r.caixa(no, Vector3(1.5, 0.018, 0.02), Vector3(0, 1.03, 1.86), preto)  # tampa da mala
	r.caixa(no, Vector3(0.86, 0.045, 0.03), Vector3(0, 0.885, 2.4), cromo)
	r.caixa(no, Vector3(1.62, 0.14, 0.04), Vector3(0, 0.36, 2.385), preto)
	r.caixa(no, Vector3(1.0, 0.2, 0.05), Vector3(0, 0.45, -2.36), preto)
	r.caixa(no, Vector3(0.03, 0.07, 0.16), Vector3(0, 1.49, 0.75), preto, Vector3(0.25, 0, 0))
	r.caixa(no, Vector3(0.42, 0.15, 0.02), PLACA_DO_CRIADOR, r.cor(Color(0.9, 0.9, 0.88), 0.25))
	r.caixa(no, Vector3(0.42, 0.035, 0.022), PLACA_DO_CRIADOR + Vector3(0, 0.058, 0), r.cor(Color(0.1, 0.22, 0.6), 0.4))
	return no


# ---------------------------------------------------------------- fumaça e água

## Partículas macias que sempre olham para a câmera.
static func _nuvem(tam: float, quantas: int, vida: float, c: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(tam, tam)
	if not _tintas.has("nuvem"):
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0.9), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0)])
		var tex := GradientTexture2D.new()
		tex.gradient = g
		tex.width = 32
		tex.height = 32
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.vertex_color_use_as_albedo = true
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		m.billboard_keep_scale = true
		m.albedo_texture = tex
		_tintas["nuvem"] = m
	q.material = _tintas["nuvem"]
	p.mesh = q
	p.amount = quantas
	p.lifetime = vida
	var some := Gradient.new()
	some.offsets = PackedFloat32Array([0.0, 0.15, 1.0])
	some.colors = PackedColorArray([Color(c, 0.0), c, Color(c, 0.0)])
	p.color_ramp = some
	return p


## Fumaça do escapamento. Anda junto com a moto e fica para trás devagar: solta
## no mundo ela sumiria atrás da câmera num piscar de olhos.
static func fumaca(no: Node3D, onde: Vector3) -> CPUParticles3D:
	var p := _nuvem(0.42, 18, 0.8, Color(0.86, 0.89, 1.0, 0.4))
	p.local_coords = true
	p.position = onde
	p.direction = Vector3(0, 0.22, 1)
	p.spread = 9.0
	p.initial_velocity_min = 1.8
	p.initial_velocity_max = 3.0
	p.gravity = Vector3(0, 0.9, 0)
	var cresce := Curve.new()
	cresce.add_point(Vector2(0, 0.3))
	cresce.add_point(Vector2(1, 1.0))
	p.scale_amount_curve = cresce
	p.scale_amount_max = 1.5
	no.add_child(p)
	return p


## Água que espirra ao passar numa poça. Um disparo por vez.
static func espirro(mundo: Node) -> CPUParticles3D:
	var p := _nuvem(0.17, 70, 0.6, Color(0.78, 0.89, 1.0, 0.9))
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.9
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.25, 0.02, 0.5)
	p.direction = Vector3.UP
	p.spread = 62.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.6
	p.gravity = Vector3(0, -11.0, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.7
	mundo.add_child(p)
	return p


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
