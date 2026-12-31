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
