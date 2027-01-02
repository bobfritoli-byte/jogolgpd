class_name Parque3D
extends Centro3D
## O Parque do Lago, da Fase 4, à noite: a praça com a tenda da Zaíra e o
## carrinho da Dona Cida, a passarela e um teatro de arame e vidro sobre a água.
## Inspirado em Curitiba, com desenho próprio. Também monta o salão do baile e os
## bastidores.

const MARGEM := 111.0             # onde a praça acaba e começa a passarela
const PORTA_DO_TEATRO := 137.2
const TEATRO := Vector3(0, 0, -150.0)
const TENDA := Vector3(-9.3, 0.16, -97.5)
const CISNE := Vector3(4.7, -0.18, -122.0)
const CAPIVARA := Vector3(8.3, 0.1, -110.1)

var fuga: Node3D                  # o pedalinho do Norberto
var bloqueio: Node3D              # o do Rodgers, quando fecha o caminho
var barraca: Node3D               # a tenda da Zaíra, que um dia não está mais lá
var ondas: Array = []
var globo: Array = []             # pontos de luz do baile
var fita: Node3D                  # o rolo que gira na máquina de vozes
var _noite := false


func altura(_p: Vector3) -> float:
	return 0.16


func limitar(p: Vector3) -> Vector3:
	if -p.z > MARGEM:
		if absf(p.x) < 1.7:
			return Vector3(clampf(p.x, -1.2, 1.2), p.y, maxf(p.z, -PORTA_DO_TEATRO))
		return Vector3(clampf(p.x, -11.0, 10.5), p.y, -MARGEM)
	return Vector3(clampf(p.x, -11.0, 10.5), p.y, minf(p.z, -(INICIO + 0.4)))


func parede_em(_p: Vector3) -> float:
	return 14.0


## À noite tudo escurece e puxa para o azul, menos o que tem luz própria.
func cor(c: Color, brilho := 0.0) -> StandardMaterial3D:
	return super(Color(c.r * 0.50, c.g * 0.53, c.b * 0.70, c.a) if _noite and brilho == 0.0 else c, brilho)


func _piso(nome: String) -> StandardMaterial3D:
	var novo := not _mat.has(nome)
	var m := super(nome)
	if novo and nome in ["largo", "grama", "mosaico"]:
		m.albedo_color = Color(0.50, 0.52, 0.66)
	return m


func construir() -> void:
	_noite = true
	var no := Node3D.new()
	add_child(no)
	_montar_tudo(no)
	_quarteiroes[1] = fundir(no)
	add_child(_quarteiroes[1])
	no.free()
	_noite = false
	_lago_e_ceu()


func piscar(t: float, dentro: bool) -> void:
	piscar_tenda(t, dentro)  # o letreiro e o computador da Zaíra
	if dentro:
		return
	for i in ondas.size():
		ondas[i].position.x = ondas[i].get_meta("x") + 0.35 * sin(t * 0.7 + i * 1.9)
		ondas[i].scale.x = 0.8 + 0.25 * sin(t * 1.1 + i)


func animar(lugar: String, t: float, _ligados := true) -> void:
	if lugar == "salao":
		for i in globo.size():
			var g := t * 0.35 + i * TAU / globo.size()
			globo[i].position = Vector3(8.6 * sin(g), 1.5 + 1.5 * sin(g * 1.7 + i), 0.06)
		louro.rotation = Vector3(0.1 * sin(t * 2.2), 0.3 + 0.5 * sin(t * 0.7), 0.06 * sin(t * 3.1))
	elif lugar == "bastidor":
		fita.rotation.z = -t * 1.6


# ---------------------------------------------------------------- fora

func _lago_e_ceu() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var im := Image.create(256, 128, false, Image.FORMAT_RGB8)
	for y in 128:
		var c := Color(0.03, 0.04, 0.12).lerp(Color(0.16, 0.17, 0.34), pow(y / 127.0, 1.5))
		for x in 256:
			im.set_pixel(x, y, c)
	for i in 150:
		im.set_pixel(rng.randi() % 256, rng.randi() % 96, Color(0.75, 0.78, 0.95) * rng.randf_range(0.5, 1.0))
	var sem_lua := ImageTexture.create_from_image(im)
	for y in range(-9, 10):  # lua
		for x in range(-9, 10):
			if x * x + y * y < 74:
				im.set_pixel(176 + x, 52 + y, Color(0.96, 0.95, 0.84) * (0.88 if (x * 3 + y * 5) % 7 == 0 else 1.0))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.disable_fog = true
	placa(self, Vector2(280, 110), Vector3(0, 42, -228), m)
	var resto: StandardMaterial3D = m.duplicate()
	resto.albedo_texture = sem_lua
	placa(self, Vector2(280, 110), Vector3(0, 42, 20), resto, Vector3(0, PI, 0))
	for l in [-1.0, 1.0]:
		placa(self, Vector2(250, 110), Vector3(l * 138.0, 42, -104), resto, Vector3(0, -l * PI / 2.0, 0))
	placa(self, Vector2(60, 60), Vector3(52, 52, -224), halo(Color(0.8, 0.85, 1.0, 0.5)))
	# água: listras escuras com a luz do teatro e da lua deitadas nela
	var ag := Image.create(128, 128, false, Image.FORMAT_RGB8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 4
	ruido.frequency = 0.05
	for y in 128:
		for x in 128:
			var k := ruido.get_noise_2d(x * 0.5, y * 3.0)
			ag.set_pixel(x, y, Color(0.05, 0.09, 0.19).lerp(Color(0.13, 0.20, 0.36), smoothstep(-0.1, 0.5, k)))
	var ma := StandardMaterial3D.new()
	ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ma.albedo_texture = ImageTexture.create_from_image(ag)
	ma.uv1_scale = Vector3(9, 9, 1)
	ma.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	placa(self, Vector2(160, 110), Vector3(0, -0.35, -MARGEM - 55.2), ma, Vector3(-PI / 2.0, 0, 0))
	for o in [[0.0, -140.0, 26.0, 18.0, Color(1.0, 0.72, 0.36, 0.5)], [-14.0, -146.0, 12.0, 26.0, Color(1.0, 0.72, 0.36, 0.3)], [14.0, -146.0, 12.0, 26.0, Color(1.0, 0.72, 0.36, 0.3)], [26.0, -150.0, 7.0, 60.0, Color(0.75, 0.82, 1.0, 0.35)]]:
		placa(self, Vector2(o[2], o[3]), Vector3(o[0], -0.3, o[1]), halo(o[4]), Vector3(-PI / 2.0, 0, 0))
	for i in (6 if leve else 12):  # risquinhos de luz que balançam
		var w := placa(self, Vector2(rng.randf_range(1.4, 3.4), 0.09), Vector3(0, -0.28, -MARGEM - 3.0 - i * (4.6 if leve else 2.3)), halo(Color(1.0, 0.85, 0.6, 0.7)), Vector3(-PI / 2.0, 0, 0))
		w.set_meta("x", rng.randf_range(3.0, 13.0) * (1.0 if i % 2 else -1.0))
		ondas.append(w)


func _montar_tudo(no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 44
	_tapete(no, -46.0, 60.0, 46.0, MARGEM + 0.6, 0.13, "grama", 4.0)
	_tapete(no, -4.4, 74.0, 4.4, MARGEM + 0.4, 0.16, "largo", 3.0)
	_tapete(no, -1.7, 74.0, 1.7, MARGEM + 0.4, 0.17, "mosaico", 3.4)
	_tapete(no, -6.6, 94.6, -4.4, 100.4, 0.15, "largo", 3.0)
	_tapete(no, 4.4, 96.0, 8.0, 103.0, 0.15, "largo", 3.0)
	_tapete(no, 5.0, 78.0, 11.5, 90.0, 0.145, "largo", 3.0)
	for l in [-1.0, 1.0]:  # beira do lago, de pedra
		for k in 11:
			caixa(no, Vector3(3.6, 0.9, 1.0), Vector3(l * (3.4 + k * 3.5), -0.22, -MARGEM - 0.5), cor(Color(0.62, 0.60, 0.58) if k % 2 else Color(0.54, 0.53, 0.52)), Vector3(0, 0.05 * sin(k * 3.0), 0))
	# portal do parque
	for l in [-1.0, 1.0]:
		caixa(no, Vector3(0.9, 4.0, 0.9), Vector3(l * 5.2, 2.0, -81.5), cor(Color(0.72, 0.66, 0.56)))
		bola(no, 0.4, Vector3(l * 5.2, 4.3, -81.5), cor(Color(1.0, 0.92, 0.7), 1.0))
	var solta := Node3D.new()
	add_child(solta)
	_tenda_de_fora(solta, TENDA)
	barraca = fundir(solta)
	add_child(barraca)
	solta.free()
	barreiras.append(Rect2(-11.5, TENDA.z - 2.8, 4.6, 5.6))
	_carrinho_de_pipoca(no, 6.3, 99.0)
	_assento(no, Vector3(3.9, 0.16, -91.0), -PI / 2.0)
	_assento(no, Vector3(-3.9, 0.16, -104.6), PI / 2.0)
	for p in [[-4.9, 88.0], [4.9, 95.0], [-4.9, 102.5], [4.9, 107.5]]:
		_lampiao(no, p[0], p[1])
		fontes.append([Vector3(p[0] * 0.9, 3.2, -p[1]), Color(1.0, 0.82, 0.55) * 1.3])
	for p in [[-13.5, 86.0], [13.0, 104.0], [-16.0, 106.0], [17.0, 92.0], [-24.0, 96.0], [25.0, 108.0]]:
		_araucaria(no, p[1], p[0], rng)
	for p in [[9.6, 93.6], [-9.2, 107.4]]:
		_ipe(no, p[0], p[1], rng)
	for l in [-1.0, 1.0]:
		for k in 5:
			if not (l < 0.0 and k in [2, 3]):
				bola(no, 0.55, Vector3(l * 5.6, 0.4, -86.0 - k * 4.6), cor(Color(0.24, 0.46, 0.24)))
	# carro da Fundação, com o motorista esperando
	var v := Veiculos3D.carro(self, "carro_seda", 2)
	v.transform = quadro(86.0, 8.4, 0.15)
	no.add_child(v)
	barreiras.append(Rect2(7.4, -88.3, 2.0, 4.6))
	# mesa da recepção, tapete vermelho e o cartaz da festa
	_mesa(no, Vector3(-2.9, 0.16, -109.5), Vector3(1.4, 0.8, 0.55), Color(0.55, 0.40, 0.28))
	caixa(no, Vector3(0.3, 0.02, 0.2), Vector3(-2.7, 1.0, -109.5), cor(Color(0.10, 0.11, 0.14)), Vector3(0.3, 0, 0))
	barreiras.append(Rect2(-3.65, -109.85, 1.5, 0.7))
	caixa(no, Vector3(1.7, 0.02, 32.0), Vector3(0, 0.185, -122.5), cor(Color(0.95, 0.16, 0.22)))
	for l in [-1.0, 1.0]:
		cilindro(no, 0.05, 1.0, Vector3(l * 1.25, 0.66, -109.3), cor(Color(0.95, 0.75, 0.35)))
		bola(no, 0.08, Vector3(l * 1.25, 1.2, -109.3), cor(Color(0.95, 0.75, 0.35)))
	_passarela(no)
	_teatro(no)
	_cisne(no, CISNE, PI / 2.0)
	fuga = _pedalinho_solto()
	bloqueio = _pedalinho_solto()
	for k in 26:  # mata em volta do lago
		var a := PI * (0.06 + 0.88 * k / 25.0)
		var q := Vector3(cos(a) * 52.0, 0, -146.0 - sin(a) * 46.0)
		cilindro(no, 4.6, 11.0 + 4.0 * (k % 3), q + Vector3(0, 4.0, 0), cor([Color(0.13, 0.24, 0.20), Color(0.11, 0.20, 0.19)][k % 2]), Vector3.ZERO, 0.4)
	_letras_da_rua()


func _letras_da_rua() -> void:
	var arco := Node3D.new()
	arco.position = Vector3(0, 4.35, -81.5)
	arco.rotation.y = 0.0
	add_child(arco)
	caixa(arco, Vector3(10.4, 0.7, 0.2), Vector3.ZERO, cor(Color(0.16, 0.24, 0.20), 1.0))
	arco.add_child(letreiro("PARQUE DO LAGO", 0.011, Vector3(0, 0, 0.12), Color(1.0, 0.92, 0.7)))
	var c := Node3D.new()
	c.position = Vector3(3.3, 0.16, -109.9)
	c.rotation.y = -0.3
	add_child(c)
	for x in [-0.7, 0.7]:
		cilindro(c, 0.03, 2.2, Vector3(x, 1.1, -0.04), cor(Color(0.3, 0.3, 0.34), 1.0))
	caixa(c, Vector3(1.7, 1.5, 0.05), Vector3(0, 1.75, 0), cor(Color(0.90, 0.91, 0.96), 1.0))
	caixa(c, Vector3(1.7, 0.34, 0.06), Vector3(0, 1.17, 0), cor(Color(0.13, 0.25, 0.5), 1.0))
	c.add_child(letreiro("BAILE DA\nFUNDAÇÃO", 0.0052, Vector3(0, 1.95, 0.05), Color(0.13, 0.2, 0.42)))
	c.add_child(letreiro("cuidando de quem cuidou de nós", 0.0021, Vector3(0, 1.17, 0.06), Color.WHITE))
	barreiras.append(Rect2(2.5, -110.3, 1.6, 0.6))


## Passarela de arame: piso de tábua, guarda-corpo e arcos com lampadinhas.
func _passarela(no: Node3D) -> void:
	var tubo := cor(Color(0.72, 0.76, 0.82))
	for k in 27:
		caixa(no, Vector3(3.4, 0.08, 0.92), Vector3(0, 0.12, -MARGEM - 0.6 - k), cor(Color(0.52, 0.42, 0.34) if k % 2 else Color(0.46, 0.37, 0.30)))
	for l in [-1.0, 1.0]:
		for y in [0.55, 0.95, 1.2]:
			caixa(no, Vector3(0.05, 0.05, 27.0), Vector3(l * 1.62, y, -MARGEM - 13.6), tubo)
		for k in 14:
			caixa(no, Vector3(0.06, 1.1, 0.06), Vector3(l * 1.62, 0.66, -MARGEM - 0.4 - k * 2.0), tubo)
			caixa(no, Vector3(0.16, 1.6, 0.16), Vector3(l * 1.5, -0.6, -MARGEM - 0.4 - k * 2.0), cor(Color(0.4, 0.42, 0.46)))
	for k in 7:
		var a := _em(no, Vector3(0, 1.2, -MARGEM - 2.4 - k * 4.0), PI / 2.0)
		_arco(a, Vector3.ZERO, 1.62, 1.9, tubo)
		for i in 7:
			var g := PI * (i + 0.5) / 7.0
			bola(a, 0.055, Vector3(0, sin(g) * 1.82, cos(g) * 1.54), cor(Color(1.0, 0.86, 0.55), 1.0))
		placa(no, Vector2(5.0, 3.0), Vector3(0, 0.21, -MARGEM - 2.4 - k * 4.0), halo(Color(1.0, 0.78, 0.45, 0.34)), Vector3(-PI / 2.0, 0, 0))
		fontes.append([Vector3(0, 2.9, -MARGEM - 2.4 - k * 4.0), Color(1.0, 0.80, 0.52) * 1.2])


func _vidraca_da_noite() -> ImageTexture:
	var im := Image.create(32, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 32:
			var c := Color(1.0, 0.80, 0.46).lerp(Color(0.62, 0.34, 0.24), y / 64.0) * (0.94 + 0.06 * sin(x * 1.3 + y * 0.4))
			if x % 16 == 0 or y % 16 == 0:
				c = Color(0.30, 0.30, 0.36)
			im.set_pixel(x, y, Color(c, 1.0))
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


## Teatro redondo de tubos de aço e vidro, aceso por dentro.
func _teatro(no: Node3D) -> void:
	var t := _em(no, TEATRO)
	var tubo := cor(Color(0.78, 0.82, 0.90))
	var tex := _vidraca_da_noite()
	var R := 11.5
	cilindro(t, R + 1.0, 0.9, Vector3(0, -0.3, 0), cor(Color(0.50, 0.50, 0.55)))
	var n := 18
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 0.5) / n
		var lado := 2.0 * R * sin(PI / n)
		if i != 0 and i != n - 1:
			placa(t, Vector2(lado, 5.4), Vector3(sin(b), 0, cos(b)) * R * cos(PI / n) + Vector3(0, 2.9, 0), _vidros(tex, Vector2(2, 1)), Vector3(0, b, 0))
			for g in [0.99, -0.99]:  # o xadrez de arame
				caixa(t, Vector3(0.05, 6.5, 0.05), Vector3(sin(b), 0, cos(b)) * (R * cos(PI / n) + 0.1) + Vector3(0, 2.9, 0), tubo, Vector3(0, b, g * 0.62))
		cilindro(t, 0.13, 5.8, Vector3(sin(a) * R, 2.9, cos(a) * R), tubo)
		for y in [0.3, 3.0, 5.7]:
			caixa(t, Vector3(lado + 0.1, 0.13, 0.13), Vector3(sin(b), 0, cos(b)) * R * cos(PI / n) + Vector3(0, y, 0), tubo, Vector3(0, b, 0))
	_abobada(t, Vector3(0, 5.7, 0), 0.0, R, 5.9, _vidros(tex, Vector2(9, 2)))
	for g in 9:
		_arco(_em(t, Vector3(0, 5.7, 0), g * PI / 9.0), Vector3.ZERO, R + 0.05, 5.95, tubo)
	for k in 2:  # anéis de tubo na cúpula
		var alt: float = [2.6, 4.7][k]
		var raio := R * sqrt(1.0 - pow(alt / 5.9, 2.0)) + 0.08
		for i in 24:
			var g := TAU * i / 24.0
			caixa(t, Vector3(snappedf(raio * 0.27, 0.1), 0.11, 0.11), Vector3(sin(g) * raio, 5.7 + alt, cos(g) * raio), tubo, Vector3(0, g, 0))
	cilindro(t, 1.3, 0.8, Vector3(0, 11.7, 0), tubo)
	cilindro(t, 0.05, 3.0, Vector3(0, 13.4, 0), tubo)
	bola(t, 0.14, Vector3(0, 14.9, 0), cor(Color(1.0, 0.3, 0.3), 1.0))
	# entrada
	caixa(t, Vector3(3.5, 4.2, 0.2), Vector3(0, 2.2, R + 0.1), cor(Color(1.0, 0.86, 0.56), 1.0))
	for l in [-1.0, 1.0]:
		caixa(t, Vector3(0.3, 4.4, 0.5), Vector3(l * 1.8, 2.2, R + 0.3), tubo)
		caixa(t, Vector3(0.9, 3.9, 0.06), Vector3(l * 1.3, 2.1, R + 0.3), cor(Color(0.80, 0.10, 0.18), 0.8))
	var a := _em(t, Vector3(0, 4.4, R + 0.4), PI / 2.0)
	_arco(a, Vector3.ZERO, 1.9, 1.2, tubo)
	caixa(t, Vector3(4.4, 0.8, 0.14), Vector3(0, 4.9, R + 0.5), cor(Color(0.12, 0.10, 0.20), 1.0))
	placa(t, Vector2(30, 22), Vector3(0, 5.0, R + 0.9), halo(Color(1.0, 0.72, 0.36, 0.34)))
	portas["teatro"] = Vector3(0, 0, -PORTA_DO_TEATRO + 0.1)
	var f := Node3D.new()
	f.position = TEATRO + Vector3(0, 4.9, R + 0.6)
	add_child(f)
	f.add_child(letreiro("TEATRO DO LAGO", 0.0078, Vector3.ZERO, Color(1.0, 0.86, 0.52)))


## Pedalinho de cisne. A frente é -Z; quem pedala olha para lá.
func _pedalinho_solto() -> Node3D:
	var p := Node3D.new()
	add_child(p)
	_cisne(p, Vector3.ZERO, 0.0)
	p.visible = false
	return p


func sumir_tenda() -> void:
	barraca.visible = false
	(brilho_fraco.get_parent() as Node3D).visible = false


func _cisne(no: Node3D, onde: Vector3, giro: float) -> void:
	var c := _em(no, onde, giro)
	var branco := cor(Color(1.0, 1.0, 1.0), 0.0)
	var casco := bola(c, 0.5, Vector3(0, 0.1, 0.3), branco)
	casco.scale = Vector3(2.5, 0.72, 3.9)
	caixa(c, Vector3(1.9, 0.1, 2.5), Vector3(0, 0.34, 0.4), cor(Color(0.35, 0.55, 0.75)))
	for z in [0.35, 1.35]:
		caixa(c, Vector3(1.7, 0.12, 0.5), Vector3(0, 0.62, z), cor(Color(0.35, 0.55, 0.75)))
		caixa(c, Vector3(1.7, 0.5, 0.08), Vector3(0, 0.9, z + 0.27), cor(Color(0.35, 0.55, 0.75)))
	for l in [-1.0, 1.0]:  # asas
		var asa := bola(c, 0.5, Vector3(l * 1.12, 0.5, 0.7), branco)
		asa.scale = Vector3(0.36, 0.95, 2.7)
	var curva := Curve3D.new()  # pescoço em S, feito de bolas bem juntas
	curva.add_point(Vector3(0, 0.35, -1.15), Vector3.ZERO, Vector3(0, 0.15, -0.55))
	curva.add_point(Vector3(0, 1.15, -1.42), Vector3(0, -0.35, 0.05), Vector3(0, 0.4, -0.05))
	curva.add_point(Vector3(0, 1.92, -1.62), Vector3(0, 0.18, 0.26), Vector3.ZERO)
	for k in 17:
		bola(c, lerpf(0.26, 0.125, k / 16.0), curva.sample_baked(curva.get_baked_length() * k / 16.0), branco)
	var cabeca := bola(c, 0.19, Vector3(0, 1.92, -1.66), branco)
	cabeca.scale = Vector3(0.9, 0.9, 1.2)
	cilindro(c, 0.08, 0.34, Vector3(0, 1.88, -1.92), cor(Color(1.0, 0.55, 0.15)), Vector3(-PI / 2.0, 0, 0), 0.02)
	for l in [-1.0, 1.0]:
		bola(c, 0.035, Vector3(l * 0.15, 1.98, -1.75), cor(Color(0.05, 0.05, 0.06), 1.0))


# ---------------------------------------------------------------- dentro

func _taca(f: Node3D, q: Vector3) -> void:
	cilindro(f, 0.03, 0.01, q, cor(Color(0.9, 0.92, 0.95)))
	cilindro(f, 0.006, 0.09, q + Vector3(0, 0.05, 0), cor(Color(0.9, 0.92, 0.95)))
	cilindro(f, 0.016, 0.1, q + Vector3(0, 0.14, 0), cor(Color(0.98, 0.84, 0.45), 0.9), Vector3.ZERO, 0.03)


func _mesa_redonda(f: Node3D, x: float, z: float, lista: Array) -> void:
	cilindro(f, 0.62, 0.72, Vector3(x, 0.36, z), cor(Color(0.94, 0.93, 0.96)), Vector3.ZERO, 0.56)
	cilindro(f, 0.6, 0.03, Vector3(x, 0.735, z), cor(Color(1.0, 1.0, 1.0)))
	cilindro(f, 0.05, 0.16, Vector3(x, 0.83, z), cor(Color(0.85, 0.72, 0.35)))
	for k in 6:
		bola(f, 0.05, Vector3(x + sin(k * 1.05) * 0.09, 0.96, z + cos(k * 1.05) * 0.09), cor([Color(0.9, 0.25, 0.35), Color(0.98, 0.9, 0.9)][k % 2]))
	for k in 3:
		_taca(f, Vector3(x + sin(k * 2.1 + 0.5) * 0.38, 0.755, z + cos(k * 2.1 + 0.5) * 0.38))
	lista.append(Rect2(x - 0.55, z - 0.55, 1.1, 1.1))


## O salão do baile: parede de vidro para o lago, palco, leilão e chapelaria.
func salao(lista: Array) -> Node3D:
	var no := _comodo(20.4, 6.0, Color(0.13, 0.14, 0.26), Color(0.36, 0.20, 0.17), [Color(0.58, 0.40, 0.26), "tabua"])
	var f := Node3D.new()
	# a noite do lado de fora do vidro
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	var im := Image.create(320, 72, false, Image.FORMAT_RGB8)
	for y in 72:
		for x in 320:
			var c := Color(0.07, 0.08, 0.20).lerp(Color(0.22, 0.20, 0.36), y / 72.0)
			if y > 44.0 - 9.0 * absf(sin(x * 0.11)) - 5.0 * absf(sin(x * 0.37)) and y < 56:
				c = Color(0.05, 0.10, 0.11)
			elif y >= 56:
				c = Color(0.10, 0.14, 0.28) * (1.0 + 0.5 * float((x * 3 + y * 11) % 23 < 4))
			im.set_pixel(x, y, Color(c, 1.0))
	for i in 90:
		im.set_pixel(rng.randi() % 320, rng.randi() % 30, Color(0.8, 0.82, 0.95))
	for y in range(-5, 6):
		for x in range(-5, 6):
			if x * x + y * y < 26:
				im.set_pixel(96 + x, 13 + y, Color(0.97, 0.95, 0.82))
	placa(no, Vector2(20.4, 4.4), Vector3(0, 3.6, 0.02), _papel(ImageTexture.create_from_image(im), Color.WHITE))
	var tubo := cor(Color(0.82, 0.85, 0.92))
	for k in 11:
		cilindro(f, 0.07, 4.6, Vector3(-10.0 + k * 2.0, 3.7, 0.1), tubo)
		if k < 10:
			for g in [0.75, -0.75]:
				caixa(f, Vector3(0.035, 2.9, 0.035), Vector3(-9.0 + k * 2.0, 4.75, 0.09), tubo, Vector3(0, 0, g))
	for y in [1.42, 3.7, 5.85]:
		caixa(f, Vector3(20.2, 0.1, 0.12), Vector3(0, y, 0.1), tubo)
	# varal de luzes e o globo
	for k in 42:
		bola(f, 0.05, Vector3(-9.8 + k * 0.48, 5.3 - 0.5 * absf(sin(k * 0.36)), 1.2), cor(Color(1.0, 0.86, 0.52), 1.0))
	bola(f, 0.42, Vector3(-1.0, 4.6, 1.7), cor(Color(0.85, 0.88, 0.95)))
	for k in 20:
		caixa(f, Vector3(0.1, 0.1, 0.02), Vector3(-1.0 + 0.41 * sin(k * 1.9) * cos(k * 0.5), 4.6 + 0.41 * sin(k * 0.5 - 1.0), 1.7 + 0.41 * absf(cos(k * 1.9))), cor(Color(1.0, 1.0, 1.0), 1.0))
	for k in 12:
		globo.append(placa(no, Vector2(0.5, 0.5), Vector3.ZERO, halo([Color(1.0, 0.8, 0.5, 0.8), Color(0.7, 0.8, 1.0, 0.8), Color(1.0, 0.6, 0.8, 0.8)][k % 3])))
	# chapelaria do Seu Anselmo, com o Louro
	_vao(no, f, -9.3, 1.2, 0.0, 2.6, Color(0.75, 0.62, 0.36))
	caixa(f, Vector3(2.0, 1.0, 0.5), Vector3(-7.2, 0.5, 1.5), cor(Color(0.42, 0.25, 0.17)))
	caixa(f, Vector3(2.15, 0.06, 0.62), Vector3(-7.2, 1.03, 1.5), cor(Color(0.86, 0.72, 0.42)))
	lista.append(Rect2(-8.2, 0.3, 2.0, 1.5))
	for k in 5:  # cabides
		caixa(f, Vector3(0.34, 0.9, 0.16), Vector3(-8.0 + k * 0.4, 1.35, 0.32), cor([Color(0.25, 0.22, 0.3), Color(0.55, 0.2, 0.25), Color(0.7, 0.62, 0.5)][k % 3]))
	caixa(f, Vector3(2.2, 0.05, 0.05), Vector3(-7.2, 1.85, 0.32), tubo)
	cilindro(f, 0.02, 0.4, Vector3(-6.45, 1.26, 1.5), cor(Color(0.48, 0.34, 0.22)))
	louro = Node3D.new()
	louro.position = Vector3(-6.45, 1.46, 1.5)
	no.add_child(louro)
	_fazer_louro(louro)
	no.add_child(letreiro("CHAPELARIA", 0.0036, Vector3(-7.2, 2.25, 0.2), Color(1.0, 0.86, 0.52)))
	# bufê
	caixa(f, Vector3(2.2, 0.8, 0.6), Vector3(-4.4, 0.4, 1.3), cor(Color(0.95, 0.94, 0.97)))
	lista.append(Rect2(-5.5, 0.4, 2.2, 1.25))
	for k in 5:
		_taca(f, Vector3(-5.2 + k * 0.16, 0.81, 1.42))
	for a in 3:
		cilindro(f, 0.26 - a * 0.07, 0.03, Vector3(-3.75, 0.84 + a * 0.16, 1.3), cor(Color(0.86, 0.88, 0.92)))
		for k in 8 - a * 2:
			bola(f, 0.045, Vector3(-3.75 + sin(k * TAU / (8 - a * 2)) * (0.2 - a * 0.06), 0.88 + a * 0.16, 1.3 + cos(k * TAU / (8 - a * 2)) * (0.2 - a * 0.06)), cor([Color(0.45, 0.26, 0.16), Color(0.95, 0.8, 0.5), Color(0.9, 0.5, 0.55)][a]))
	_mesa_redonda(f, -1.5, 1.75, lista)
	_cadeira(f, Vector3(-2.35, 0, 1.75), PI / 2.0, Color(0.86, 0.74, 0.44))
	_cadeira(f, Vector3(-0.65, 0, 1.75), -PI / 2.0, Color(0.86, 0.74, 0.44))
	lista.append(Rect2(-2.6, 1.5, 0.5, 0.5))
	lista.append(Rect2(-0.9, 1.5, 0.5, 0.5))
	# leilão: três pedestais
	for k in 3:
		var x := 0.75 + k * 0.85
		caixa(f, Vector3(0.5, 0.95, 0.5), Vector3(x, 0.47, 0.62), cor(Color(0.90, 0.88, 0.84)))
		caixa(f, Vector3(0.3, 0.14, 0.02), Vector3(x, 0.6, 0.88), cor(Color(0.86, 0.72, 0.42)))
	cilindro(f, 0.08, 0.3, Vector3(0.75, 1.1, 0.62), cor(Color(0.25, 0.42, 0.66)), Vector3.ZERO, 0.14)
	caixa(f, Vector3(0.36, 0.44, 0.04), Vector3(1.6, 1.18, 0.62), cor(Color(0.86, 0.72, 0.42)))
	caixa(f, Vector3(0.29, 0.37, 0.05), Vector3(1.6, 1.18, 0.62), cor(Color(0.75, 0.38, 0.28)))
	caixa(f, Vector3(0.26, 0.26, 0.05), Vector3(2.45, 1.09, 0.62), cor(Color(0.14, 0.15, 0.20)), Vector3(-0.3, 0, 0))
	caixa(f, Vector3(0.18, 0.1, 0.055), Vector3(2.45, 1.13, 0.625), cor(Color(0.95, 0.90, 0.70)), Vector3(-0.3, 0, 0))
	placa(no, Vector2(1.5, 1.8), Vector3(2.45, 1.2, 0.95), halo(Color(1.0, 0.85, 0.55, 0.45)))
	lista.append(Rect2(0.5, 0.3, 2.2, 0.6))
	no.add_child(letreiro("LEILÃO BENEFICENTE", 0.0030, Vector3(1.6, 1.85, 0.2), Color(1.0, 0.86, 0.52)))
	# porta dos bastidores
	caixa(f, Vector3(1.15, 2.35, 0.1), Vector3(3.85, 1.17, 0.08), cor(Color(0.30, 0.10, 0.14)))
	caixa(f, Vector3(1.3, 0.1, 0.14), Vector3(3.85, 2.38, 0.09), cor(Color(0.86, 0.72, 0.42)))
	bola(f, 0.05, Vector3(4.28, 1.1, 0.16), cor(Color(0.9, 0.75, 0.4)))
	caixa(f, Vector3(0.12, 0.2, 0.03), Vector3(3.15, 1.25, 0.12), cor(Color(0.15, 0.16, 0.2)))
	no.add_child(letreiro("PRIVATIVO", 0.0032, Vector3(3.85, 1.75, 0.24), Color(1.0, 0.86, 0.52)))
	# palco com cortina, púlpito e telão
	caixa(f, Vector3(5.2, 0.35, 2.0), Vector3(7.5, 0.17, 1.05), cor(Color(0.40, 0.24, 0.16)))
	caixa(f, Vector3(5.2, 0.04, 0.06), Vector3(7.5, 0.34, 2.05), cor(Color(0.95, 0.78, 0.4)))
	for k in 5:
		bola(f, 0.05, Vector3(5.3 + k * 1.1, 0.3, 2.1), cor(Color(1.0, 0.9, 0.6), 1.0))
	lista.append(Rect2(4.9, 0.0, 5.3, 1.95))
	for l in [-1.0, 1.0]:
		for k in 5:
			caixa(f, Vector3(0.2, 4.2, 0.16), Vector3(7.5 + l * (1.75 + k * 0.2), 2.45, 0.28 + 0.07 * (k % 2)), cor(Color(0.72, 0.10, 0.17) if k % 2 else Color(0.58, 0.07, 0.13)))
	caixa(f, Vector3(5.3, 0.6, 0.3), Vector3(7.5, 4.6, 0.3), cor(Color(0.72, 0.10, 0.17)))
	caixa(f, Vector3(3.1, 1.9, 0.06), Vector3(7.5, 3.0, 0.2), cor(Color(0.10, 0.22, 0.48), 1.0))
	no.add_child(letreiro("CUIDANDO DE\nQUEM CUIDOU\nDE NÓS", 0.0056, Vector3(7.5, 3.05, 0.26), Color.WHITE))
	caixa(f, Vector3(0.6, 1.0, 0.4), Vector3(8.35, 0.85, 1.55), cor(Color(0.48, 0.30, 0.20)))
	caixa(f, Vector3(0.66, 0.05, 0.46), Vector3(8.35, 1.37, 1.55), cor(Color(0.86, 0.72, 0.42)), Vector3(0.2, 0, 0))
	cilindro(f, 0.014, 1.35, Vector3(6.1, 1.0, 1.6), cor(Color(0.2, 0.2, 0.23)))
	bola(f, 0.045, Vector3(6.1, 1.7, 1.6), cor(Color(0.25, 0.25, 0.28)))
	_mesa_redonda(f, 4.6, 3.6, lista)
	for h in [[-6.0, 5.0], [-1.0, 6.0], [4.0, 5.0], [7.5, 5.5]]:
		placa(no, Vector2(h[1], h[1] * 0.8), Vector3(h[0], 0.03, 2.5), halo(Color(1.0, 0.76, 0.42, 0.34)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["salao"] = [[Vector3(-4.5, 3.6, 2.9), Color(1.0, 0.82, 0.55) * 0.55], [Vector3(3.5, 3.6, 2.9), Color(1.0, 0.80, 0.55) * 0.55]]
	return _fechar_comodo(no, f)


func _fazer_louro(l: Node3D) -> void:
	var verde := cor(Color(0.34, 0.85, 0.30), 0.95)
	for p in [[0.085, Vector3(0, 0.12, 0), Vector3(0.85, 1.35, 0.9), verde], [0.065, Vector3(0, 0.27, 0.02), Vector3.ONE, verde], [0.045, Vector3(0, 0.285, 0.045), Vector3(1, 0.9, 1), cor(Color(1.0, 0.86, 0.25), 0.95)], [0.03, Vector3(0, 0.26, 0.09), Vector3(0.7, 1.1, 1.0), cor(Color(0.25, 0.23, 0.22), 0.95)]]:
		bola(l, p[0], p[1], p[3]).scale = p[2]
	for s in [-1.0, 1.0]:
		bola(l, 0.012, Vector3(s * 0.045, 0.29, 0.065), cor(Color(0.05, 0.05, 0.05), 1.0))
		caixa(l, Vector3(0.03, 0.17, 0.11), Vector3(s * 0.075, 0.12, -0.02), cor(Color(0.18, 0.62, 0.26), 0.95), Vector3(0.25, 0, s * 0.1))
	for s in [-1.0, 1.0]:  # gravata-borboleta
		caixa(l, Vector3(0.05, 0.035, 0.02), Vector3(s * 0.03, 0.2, 0.085), cor(Color(0.85, 0.12, 0.18), 1.0), Vector3(0, 0, s * 0.4))


## Os bastidores: camarim, mesa de som e a máquina que imita vozes.
func bastidor(lista: Array) -> Node3D:
	var no := _comodo(11.0, 3.6, Color(0.42, 0.36, 0.42), Color(0.30, 0.24, 0.30), [Color(0.30, 0.24, 0.22), "tabua"])
	var f := Node3D.new()
	_vao(no, f, -4.6, 1.1, 0.0, 2.3, Color(0.30, 0.10, 0.14))
	# camarim: espelho com lâmpadas
	_mesa(f, Vector3(-2.5, 0, 0.55), Vector3(1.7, 0.76, 0.5), Color(0.55, 0.36, 0.26))
	lista.append(Rect2(-3.4, 0.0, 1.8, 0.85))
	caixa(f, Vector3(1.5, 1.1, 0.05), Vector3(-2.5, 1.65, 0.08), cor(Color(0.86, 0.72, 0.42)))
	caixa(f, Vector3(1.36, 0.96, 0.05), Vector3(-2.5, 1.65, 0.1), cor(Color(0.50, 0.58, 0.68)))
	for k in 7:
		bola(f, 0.045, Vector3(-3.15 + k * 0.217, 2.26, 0.14), cor(Color(1.0, 0.92, 0.7), 1.0))
		if k < 5:
			for l in [-1.0, 1.0]:
				bola(f, 0.045, Vector3(-2.5 + l * 0.8, 1.2 + k * 0.22, 0.14), cor(Color(1.0, 0.92, 0.7), 1.0))
	placa(no, Vector2(3.4, 2.8), Vector3(-2.5, 1.7, 0.5), halo(Color(1.0, 0.82, 0.55, 0.4)))
	for k in 5:
		cilindro(f, 0.025, 0.09 + 0.02 * (k % 2), Vector3(-3.1 + k * 0.1, 0.84, 0.6), cor([Color(0.9, 0.2, 0.4), Color(0.9, 0.8, 0.6), Color(0.3, 0.3, 0.6)][k % 3]))
	# arara de fantasias
	caixa(f, Vector3(1.8, 0.04, 0.04), Vector3(-0.3, 1.85, 0.5), cor(Color(0.7, 0.72, 0.76)))
	for l in [-0.88, 0.88]:
		caixa(f, Vector3(0.04, 1.85, 0.04), Vector3(-0.3 + l, 0.92, 0.5), cor(Color(0.7, 0.72, 0.76)))
	for k in 8:
		caixa(f, Vector3(0.17, 1.15, 0.38), Vector3(-1.0 + k * 0.2, 1.22, 0.5), cor([Color(0.75, 0.15, 0.25), Color(0.90, 0.75, 0.30), Color(0.20, 0.40, 0.60), Color(0.92, 0.90, 0.95), Color(0.35, 0.20, 0.50)][k % 5]))
	lista.append(Rect2(-1.25, 0.2, 1.9, 0.6))
	# mesa de som do Wellington
	_mesa(f, Vector3(1.9, 0, 1.0), Vector3(1.5, 0.78, 0.6), Color(0.22, 0.22, 0.26))
	lista.append(Rect2(1.1, 0.0, 1.6, 1.35))
	caixa(f, Vector3(1.3, 0.08, 0.46), Vector3(1.9, 0.86, 1.0), cor(Color(0.14, 0.14, 0.17)), Vector3(0.15, 0, 0))
	for k in 24:
		caixa(f, Vector3(0.03, 0.03, 0.03), Vector3(1.36 + (k % 12) * 0.098, 0.93 - (k / 12) * 0.02, 0.92 + (k / 12) * 0.16), cor([Color(0.3, 1.0, 0.45), Color(1.0, 0.3, 0.3), Color(0.95, 0.95, 0.9)][k % 3], 1.0))
	# a máquina: rolo que gira, microfone e um rosto de ondas
	caixa(f, Vector3(1.5, 1.7, 0.5), Vector3(4.1, 0.85, 0.45), cor(Color(0.20, 0.22, 0.28)))
	caixa(f, Vector3(1.3, 0.5, 0.04), Vector3(4.1, 1.35, 0.72), cor(Color(0.03, 0.10, 0.10), 1.0))
	for k in 24:
		var a := 0.06 + 0.17 * absf(sin(k * 0.9) * sin(k * 0.33))
		caixa(f, Vector3(0.025, a * 2.0, 0.02), Vector3(3.52 + k * 0.05, 1.35, 0.75), cor(Color(0.35, 1.0, 0.85), 1.0))
	placa(no, Vector2(2.6, 1.8), Vector3(4.1, 1.35, 0.95), halo(Color(0.3, 1.0, 0.85, 0.35)))
	lista.append(Rect2(3.3, 0.0, 1.6, 0.85))
	for l in [-1.0, 1.0]:
		cilindro(f, 0.19, 0.04, Vector3(4.1 + l * 0.35, 0.78, 0.72), cor(Color(0.72, 0.74, 0.78)), Vector3(PI / 2.0, 0, 0))
	fita = Node3D.new()
	fita.position = Vector3(3.75, 0.78, 0.76)
	no.add_child(fita)
	for k in 3:
		caixa(fita, Vector3(0.05, 0.3, 0.015), Vector3.ZERO, cor(Color(0.15, 0.15, 0.18), 1.0), Vector3(0, 0, k * PI / 3.0))
	no.add_child(letreiro("IMITADOR 3000", 0.0028, Vector3(4.1, 1.85, 0.3), Color(0.5, 1.0, 0.9)))
	_caixas(f, [[Vector3(-4.9, 0, 3.2), 0.7, 0.2], [Vector3(4.9, 0, 2.9), 0.7, 0.4], [Vector3(4.85, 0.52, 2.9), 0.5, 0.9], [Vector3(0.1, 0, 4.2), 0.5, 0.5]])
	lista.append(Rect2(-5.3, 2.8, 0.8, 0.8))
	lista.append(Rect2(4.5, 2.5, 0.8, 0.8))
	lista.append(Rect2(-0.2, 3.95, 0.6, 0.5))
	placa(no, Vector2(7.0, 5.0), Vector3(0, 0.03, 2.4), halo(Color(1.0, 0.75, 0.5, 0.22)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["bastidor"] = [[Vector3(-2.2, 2.0, 1.8), Color(1.0, 0.84, 0.6) * 0.5], [Vector3(3.9, 1.5, 2.0), Color(0.4, 1.0, 0.85) * 0.4]]
	return _fechar_comodo(no, f)
