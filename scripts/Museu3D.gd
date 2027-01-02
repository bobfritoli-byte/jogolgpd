class_name Museu3D
extends Centro3D
## A praça do museu em forma de olho, da Fase 5, numa manhã cinza: a estação-tubo
## com o biarticulado, o gramado, o espelho d'água e a rampa em curva. Inspirado
## em Curitiba, com desenho próprio. Também monta o salão das vozes, o acervo e o
## ônibus por dentro. A torre no horizonte é o lugar da Fase 6.

const AGUA := 112.0               # onde a praça acaba e começa a rampa
const PORTA_DO_OLHO := 150.0
const SUBIDA := 1.5
const TUBO := Vector3(-8.2, 0, -86.0)

var ondas: Array = []
var janela_do_onibus: StandardMaterial3D
var correndo := true              # o ônibus está andando
var fitas: Array = []             # rolos que giram no acervo
var barras: Array = []            # as barrinhas de som das cabines: [nó, fase]
var aro_da_cabine: Array = []


func altura(p: Vector3) -> float:
	return 0.16 + SUBIDA * clampf((-p.z - AGUA) / (PORTA_DO_OLHO - AGUA), 0.0, 1.0)


## O meio da rampa: uma curva em S sobre a água.
func curva(s: float) -> float:
	return 3.4 * sin(clampf((s - AGUA) / (PORTA_DO_OLHO - AGUA), 0.0, 1.0) * TAU)


func limitar(p: Vector3) -> Vector3:
	var s := -p.z
	if s > AGUA:
		if absf(p.x - curva(s)) < 2.4:
			return Vector3(clampf(p.x, curva(s) - 1.15, curva(s) + 1.15), p.y, maxf(p.z, -PORTA_DO_OLHO + 0.5))
		return Vector3(clampf(p.x, -6.8, 11.0), p.y, -AGUA)
	return Vector3(clampf(p.x, -6.8, 11.0), p.y, minf(p.z, -(INICIO + 0.4)))


func parede_em(_p: Vector3) -> float:
	return 14.0


func cor(c: Color, brilho := 0.0) -> StandardMaterial3D:
	return super(Color(c.r * 0.88, c.g * 1.05, minf(c.b * 1.25, 1.25), c.a) if _quente and brilho == 0.0 else c, brilho)


func _piso(nome: String) -> StandardMaterial3D:
	var novo := not _mat.has(nome)
	var m := super(nome)
	if novo and nome in ["largo", "grama", "mosaico"]:
		m.albedo_color = Color(1.15, 1.18, 1.22) if nome != "grama" else Color(0.92, 1.0, 0.95)
	return m


func construir() -> void:
	super()
	_coisas_soltas()


func piscar(t: float, dentro: bool) -> void:
	if dentro:
		return
	for i in ondas.size():
		ondas[i].position.x = ondas[i].get_meta("x") + 0.3 * sin(t * 0.6 + i * 1.9)
		ondas[i].scale.x = 0.8 + 0.25 * sin(t * 0.9 + i)


func animar(lugar: String, t: float, _ligados := true) -> void:
	match lugar:
		"olho":
			for b in barras:
				b[0].scale.y = 0.25 + 0.75 * absf(sin(t * 3.1 + b[1] * 1.7) * sin(t * 1.3 + b[1] * 0.6))
		"acervo":
			for f in fitas:
				f.rotation.z = -t * 1.3
		"onibus":
			if correndo:
				janela_do_onibus.uv1_offset.x = fposmod(t * 0.045, 1.0)


# ---------------------------------------------------------------- fora

func _ceu() -> void:
	_pintar_ceu(Color(0.62, 0.68, 0.76), Color(0.86, 0.89, 0.92), Color(0.74, 0.79, 0.85), 0.75)


## Céu com nuvens em volta de tudo. nublado: quanto as nuvens cobrem.
func _pintar_ceu(alto: Color, baixo: Color, nuvem: Color, nublado: float) -> void:
	var im := Image.create(160, 96, false, Image.FORMAT_RGB8)
	var nuvens := FastNoiseLite.new()
	nuvens.seed = 21
	nuvens.frequency = 0.03
	for y in 96:
		var k := clampf(y / 82.0, 0.0, 1.0)
		for x in 160:
			var n := smoothstep(0.45 - nublado, 0.75 - nublado * 0.4, nuvens.get_noise_2d(x * 0.8, y * 2.6)) * smoothstep(1.0, 0.6, k) * smoothstep(0.0, 0.14, k) * smoothstep(0.0, 24.0, minf(x, 159 - x))
			im.set_pixel(x, y, alto.lerp(baixo, smoothstep(0.0, 0.85, k)).lerp(nuvem, n * 0.8))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.disable_fog = true
	placa(self, Vector2(300, 190), Vector3(0, 70, -262), m)
	placa(self, Vector2(300, 190), Vector3(0, 70, -14), m, Vector3(0, PI, 0))
	for l in [-1.0, 1.0]:
		placa(self, Vector2(260, 190), Vector3(l * 148.0, 70, -138), m, Vector3(0, -l * PI / 2.0, 0))


func _montar_tudo(no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 55
	_tapete(no, -60.0, 50.0, 60.0, AGUA + 0.5, 0.13, "grama", 4.0)
	_tapete(no, -7.2, 74.0, 4.4, 97.0, 0.155, "largo", 3.0)
	_tapete(no, -3.2, 97.0, 3.2, AGUA + 0.2, 0.16, "largo", 3.0)
	_tapete(no, -1.5, 90.0, 1.5, AGUA + 0.2, 0.17, "mosaico", 3.0)
	# canaleta do ônibus
	_tapete(no, -14.6, 50.0, -9.7, 111.6, 0.14, "asfalto", 4.0)
	caixa(no, Vector3(0.3, 0.3, 61.0), Vector3(-9.6, 0.05, -81.0), cor(Color(0.66, 0.66, 0.66)))
	_tubo(no, TUBO)
	_biarticulado(no, Vector3(-11.2, 0.0, -90.0))
	portas["onibus"] = Vector3(-6.85, 0, TUBO.z)
	_espelho(no, rng)
	_rampa(no)
	_olho(no, Vector3(0, 0, -163.0))
	portas["olho"] = Vector3(0, 0, -PORTA_DO_OLHO + 0.6)
	# praça
	_assento(no, Vector3(3.6, 0.16, -88.0), -PI / 2.0)
	_assento(no, Vector3(3.75, 0.16, -102.5), -PI / 2.0)
	_assento(no, Vector3(-3.75, 0.16, -105.5), PI / 2.0)
	for p in [[-3.9, 99.0], [3.9, 94.5], [-3.9, 110.0], [3.9, 109.0]]:
		_poste_da_praca(no, p[0], p[1])
	_escultura(no, Vector3(7.6, 0.16, -99.0))
	_carrinho_de_pipoca(no, 7.4, 89.5)
	for p in [[12.5, 84.0], [15.0, 103.0], [-20.0, 108.0], [20.0, 93.0], [-27.0, 92.0], [28.0, 108.0], [-34.0, 104.0], [36.0, 99.0]]:
		_araucaria(no, p[1], p[0], rng)
	_ipe(no, 9.6, 107.2, rng)
	# a cidade atrás: prédios claros e a torre
	for i in 15:
		var h := rng.randf_range(14.0, 34.0)
		var x := -118.0 + i * 17.0
		if absf(x) < 30.0 or absf(x - 52.0) < 9.0:
			h *= 0.45
		caixa(no, Vector3(10, 46, 10), Vector3(x, h - 23.0, -232.0 - 7.0 * (i % 3)), cor([Color(0.70, 0.74, 0.80), Color(0.78, 0.80, 0.84), Color(0.64, 0.69, 0.76)][i % 3]), Vector3(0, i * 0.3, 0))
	for i in 30:
		var q := Vector3(-95.0 + i * 6.6, 0, -196.0 - 5.0 * (i % 4))
		cilindro(no, 4.0, 9.0 + 2.0 * (i % 3), q + Vector3(0, 2.0, 0), cor([Color(0.25, 0.42, 0.32), Color(0.30, 0.48, 0.34)][i % 2]), Vector3.ZERO, 0.5)
	_torre(no, Vector3(52.0, 0, -218.0))


## Água rasa que reflete o céu, com a beirada de concreto.
func _espelho(no: Node3D, rng: RandomNumberGenerator) -> void:
	for l in [-1.0, 1.0]:
		caixa(no, Vector3(26.0, 0.34, 0.5), Vector3(l * 14.8, 0.0, -AGUA - 0.3), cor(Color(0.80, 0.80, 0.79)))
	var im := Image.create(96, 96, false, Image.FORMAT_RGB8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 9
	ruido.frequency = 0.05
	for y in 96:
		for x in 96:
			im.set_pixel(x, y, Color(0.46, 0.58, 0.68).lerp(Color(0.66, 0.76, 0.84), smoothstep(-0.2, 0.5, ruido.get_noise_2d(x * 0.5, y * 2.5))))
	var ag := StandardMaterial3D.new()
	ag.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ag.albedo_texture = ImageTexture.create_from_image(im)
	ag.uv1_scale = Vector3(6, 6, 1)
	ag.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_mat["espelho"] = ag
	_tapete_liso(no, Rect2(-27.5, -176.0, 55.0, 63.5), 0.0, ag)
	_tapete(no, -60.0, AGUA, -27.5, 236.0, 0.13, "grama", 4.0)
	_tapete(no, 27.5, AGUA, 60.0, 236.0, 0.13, "grama", 4.0)
	_tapete(no, -28.0, 176.0, 28.0, 236.0, 0.13, "grama", 4.0)
	for i in 10:  # pedras redondas no raso
		bola(no, rng.randf_range(0.25, 0.6), Vector3(rng.randf_range(8.0, 24.0) * (1.0 if i % 2 else -1.0), -0.1, -rng.randf_range(115.0, 140.0)), cor(Color(0.62, 0.64, 0.66)))


func _tapete_liso(no: Node3D, r: Rect2, h: float, m: Material) -> void:
	placa(no, r.size, Vector3(r.get_center().x, h, r.get_center().y), m, Vector3(-PI / 2.0, 0, 0))


func _rampa(no: Node3D) -> void:
	var claro := cor(Color(0.93, 0.92, 0.90))
	var piso := cor(Color(0.80, 0.50, 0.38))
	var n := 30
	var passo := (PORTA_DO_OLHO - AGUA) / n
	for k in n + 1:
		var s := AGUA + k * passo
		var giro := -atan2(curva(s + 0.2) - curva(s - 0.2), 0.4)
		var q := Vector3(curva(s), altura(Vector3(0, 0, -s)), -s)
		caixa(no, Vector3(2.9, 0.1, 1.6), q + Vector3(0, -0.06, 0), piso, Vector3(0, giro, 0))
		caixa(no, Vector3(3.3, 0.3, 1.6), q + Vector3(0, -0.26, 0), claro, Vector3(0, giro, 0))
		for l in [-1.0, 1.0]:
			caixa(no, Vector3(0.14, 0.5, 1.6), q + Vector3(l * 1.58, 0.2, -l * 1.58 * sin(giro)), claro, Vector3(0, giro, 0))
		if k % 5 == 2:
			cilindro(no, 0.35, 2.0, q + Vector3(0, -1.3, 0), claro)


## O olho: uma lente enorme de vidro escuro, de beirada branca, sobre um pilar.
func _olho(no: Node3D, onde: Vector3) -> void:
	var o := _em(no, onde)
	var branco := cor(Color(0.96, 0.96, 0.95))
	var meia := 24.0
	var n := 20
	var borda := func(i: int) -> Array:
		var x := -meia + 2.0 * meia * i / n
		var k := 1.0 - pow(x / meia, 2.0)
		return [x, 9.6 + 8.2 * k, 9.6 - 4.4 * k]
	var im := Image.create(160, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 160:
			var c := Color(0.13, 0.15, 0.19).lerp(Color(0.34, 0.41, 0.48), pow(1.0 - y / 64.0, 2.0))
			if (x + y * 2) % 10 == 0 or (x - y * 2 + 640) % 10 == 0:
				c = Color(0.07, 0.08, 0.10)
			im.set_pixel(x, y, c)
	im.generate_mipmaps()
	var vidro := _vidros(ImageTexture.create_from_image(im), Vector2(1, 1))
	for face in [6.0, -6.0]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in n:
			var a: Array = borda.call(i)
			var b: Array = borda.call(i + 1)
			for v in [[a, 1], [b, 1], [b, 2], [a, 1], [b, 2], [a, 2]]:
				st.set_uv(Vector2((v[0][0] + meia) / (2.0 * meia), 1.0 - (v[0][v[1]] - 5.0) / 13.0))
				st.set_normal(Vector3(0, 0, signf(face)))
				st.add_vertex(Vector3(v[0][0], v[0][v[1]], face))
		_peca(o, st.commit(), Vector3.ZERO, vidro, Vector3.ZERO)
	for i in n:  # casca de concreto, em cima e embaixo
		var a: Array = borda.call(i)
		var b: Array = borda.call(i + 1)
		for l in [1, 2]:
			var p := Vector2(a[0], a[l])
			var q := Vector2(b[0], b[l])
			caixa(o, Vector3(p.distance_to(q) + 0.25, 0.8, 14.0), Vector3((p.x + q.x) / 2.0, (p.y + q.y) / 2.0 + (0.3 if l == 1 else -0.3), 0), branco, Vector3(0, 0, (q - p).angle()))
	# a pupila: um reflexo redondo no meio do vidro
	for k in 3:
		cilindro(o, 3.0 - k * 0.9, 0.06, Vector3(0, 11.6, 6.05 + k * 0.04), cor([Color(0.30, 0.38, 0.46), Color(0.12, 0.14, 0.18), Color(0.05, 0.06, 0.08)][k]), Vector3(PI / 2.0, 0, 0))
	bola(o, 0.45, Vector3(0.9, 12.7, 6.1), cor(Color(0.95, 0.97, 1.0), 1.0))
	# pilar de azulejo com pinhões
	var azulejo := Image.create(96, 64, false, Image.FORMAT_RGB8)
	for y in 64:
		for x in 96:
			var px := x % 16 - 7.5
			var py := (y + (8 if (x / 16) % 2 else 0)) % 16 - 8.5
			var c := Color(0.95, 0.76, 0.30)
			if Vector2(px / 3.2, py / (6.5 if py < 0 else 4.0)).length() < 1.0:
				c = Color(0.55, 0.26, 0.16) if py > -3 else Color(0.34, 0.46, 0.30)
			if x % 16 == 0 or y % 16 == 0:
				c = c.darkened(0.12)
			azulejo.set_pixel(x, y, c)
	azulejo.generate_mipmaps()
	var mural := _vidros(ImageTexture.create_from_image(azulejo), Vector2(1, 1))
	for f in [[Vector3(0, 2.6, 5.0), 0.0, 10.0], [Vector3(-5.0, 2.6, 0), -PI / 2.0, 10.0], [Vector3(5.0, 2.6, 0), PI / 2.0, 10.0]]:
		placa(o, Vector2(f[2], 7.6), f[0], mural, Vector3(0, f[1], 0))
	# patamar e porta
	caixa(o, Vector3(7.0, 0.5, 9.5), Vector3(0, 1.38, 8.6), cor(Color(0.90, 0.90, 0.88)))
	caixa(o, Vector3(2.6, 3.0, 0.16), Vector3(0, 3.1, 5.06), cor(Color(0.12, 0.14, 0.18)))
	caixa(o, Vector3(2.1, 2.6, 0.2), Vector3(0, 2.95, 5.08), cor(Color(0.98, 0.92, 0.74), 1.0))
	for x in [0.0]:
		caixa(o, Vector3(0.08, 2.6, 0.24), Vector3(x, 2.95, 5.1), cor(Color(0.2, 0.22, 0.26)))


## Estação-tubo de vidro, com a porta para a praça. onde: o meio dela.
func _tubo(no: Node3D, onde: Vector3) -> void:
	var t := _em(no, onde)
	var aco := cor(Color(0.66, 0.70, 0.76))
	var im := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var c := Color(0.70, 0.82, 0.88).lerp(Color(0.52, 0.66, 0.74), absf(y - 15.5) / 16.0)
			if (x + y) % 23 < 3:
				c = Color(0.88, 0.94, 0.97)
			im.set_pixel(x, y, c)
	var vidro := _vidros(ImageTexture.create_from_image(im), Vector2(6, 1))
	_abobada(_em(t, Vector3(0, 1.4, 0), PI / 2.0), Vector3.ZERO, 11.0, 1.35, 1.5, vidro)
	caixa(t, Vector3(2.7, 0.6, 11.0), Vector3(0, 0.45, 0), cor(Color(0.34, 0.36, 0.40)))
	caixa(t, Vector3(2.5, 0.66, 10.8), Vector3(0, 1.08, 0), cor(Color(0.60, 0.72, 0.78)))
	for k in 9:
		_arco(_em(t, Vector3(0, 1.4, -5.4 + k * 1.35), PI / 2.0), Vector3.ZERO, 1.4, 1.55, aco)
		for l in [-1.0, 1.0]:
			caixa(t, Vector3(0.1, 1.2, 0.1), Vector3(l * 1.36, 0.9, -5.4 + k * 1.35), aco)
	for z in [-5.5, 5.5]:  # tampas redondas
		caixa(t, Vector3(2.5, 2.0, 0.06), Vector3(0, 1.5, z), cor(Color(0.60, 0.72, 0.78)))
		cilindro(t, 1.3, 0.06, Vector3(0, 1.5, z), cor(Color(0.66, 0.78, 0.84)), Vector3(PI / 2.0, 0, 0))
	# entrada para a praça: degrau, catraca e luz
	caixa(t, Vector3(0.16, 2.1, 1.6), Vector3(1.34, 1.6, 0), cor(Color(0.97, 0.95, 0.84), 1.0))
	caixa(t, Vector3(0.24, 0.14, 1.8), Vector3(1.38, 2.7, 0), cor(Color(0.86, 0.20, 0.20)))
	for k in 2:
		caixa(t, Vector3(0.45, 0.25 + 0.25 * (1 - k), 1.7), Vector3(1.55 + k * 0.35, 0.25 - k * 0.06, 0), cor(Color(0.55, 0.56, 0.58)))
	for l in [-0.5, 0.5]:
		cilindro(t, 0.03, 1.0, Vector3(1.5, 1.2, l), cor(Color(0.95, 0.78, 0.20)))
	barreiras.append(Rect2(onde.x - 1.5, onde.z - 5.7, 2.9, 11.4))


## Biarticulado vermelho, de duas sanfonas.
func _biarticulado(no: Node3D, onde: Vector3) -> void:
	var b := _em(no, onde)
	var verm := cor(Color(0.86, 0.16, 0.16))
	var escuro := cor(Color(0.14, 0.17, 0.22))
	for k in 3:
		var z := -8.6 + k * 8.6
		caixa(b, Vector3(2.5, 1.0, 7.8), Vector3(0, 0.95, z), verm)
		caixa(b, Vector3(2.46, 1.0, 7.7), Vector3(0, 1.9, z), escuro)
		caixa(b, Vector3(2.5, 0.55, 7.8), Vector3(0, 2.62, z), verm)
		caixa(b, Vector3(2.54, 0.12, 7.8), Vector3(0, 1.36, z), cor(Color(0.96, 0.82, 0.24)))
		for l in [-1.0, 1.0]:
			for j in 5:
				caixa(b, Vector3(0.05, 1.0, 0.1), Vector3(l * 1.24, 1.9, z - 3.1 + j * 1.55), verm)
			cilindro(b, 0.46, 0.26, Vector3(l * 1.13, 0.46, z + 2.0), cor(Color(0.08, 0.08, 0.10)), Vector3(0, 0, PI / 2.0))
		caixa(b, Vector3(0.06, 1.95, 1.2), Vector3(1.26, 1.7, z), cor(Color(0.80, 0.88, 0.90)))
		if k < 2:
			for j in 4:
				caixa(b, Vector3(2.3, 2.1, 0.12), Vector3(0, 1.75, z + 4.0 + j * 0.2), cor(Color(0.22, 0.22, 0.25) if j % 2 else Color(0.32, 0.32, 0.36)))
	caixa(b, Vector3(2.3, 1.2, 0.05), Vector3(0, 1.85, 12.52), cor(Color(0.30, 0.38, 0.46)))
	for l in [-1.0, 1.0]:
		caixa(b, Vector3(0.36, 0.18, 0.05), Vector3(l * 0.9, 0.85, 12.52), cor(Color(1.0, 0.97, 0.85), 1.0))


func _poste_da_praca(no: Node3D, x: float, s: float) -> void:
	cilindro(no, 0.05, 3.6, Vector3(x, 1.96, -s), cor(Color(0.90, 0.90, 0.90)))
	cilindro(no, 0.3, 0.1, Vector3(x, 3.8, -s), cor(Color(0.95, 0.95, 0.95)))
	barreiras.append(Rect2(x - 0.1, -s - 0.1, 0.2, 0.2))


## Escultura da praça: três aros coloridos, um dentro do outro.
func _escultura(no: Node3D, onde: Vector3) -> void:
	var e := _em(no, onde)
	caixa(e, Vector3(2.2, 0.35, 2.2), Vector3(0, 0.17, 0), cor(Color(0.85, 0.85, 0.84)))
	for k in 3:
		var a := _em(e, Vector3(0, 1.75, 0), k * 0.9)
		var tinta := cor([Color(0.90, 0.30, 0.24), Color(0.96, 0.78, 0.24), Color(0.20, 0.50, 0.68)][k])
		_arco(a, Vector3.ZERO, 1.35 - k * 0.3, 1.35 - k * 0.3, tinta)
		var b := _em(a, Vector3.ZERO)
		b.rotation.z = PI
		_arco(b, Vector3.ZERO, 1.35 - k * 0.3, 1.35 - k * 0.3, tinta)
	barreiras.append(Rect2(onde.x - 1.2, onde.z - 1.2, 2.4, 2.4))


## Torre de telefonia com mirante redondo no alto.
func _torre(no: Node3D, onde: Vector3, escala := 1.0) -> void:
	var t := _em(no, onde)
	t.scale = Vector3.ONE * escala
	var claro := cor(Color(0.90, 0.90, 0.88))
	cilindro(t, 2.6, 50.0, Vector3(0, 25.0, 0), claro, Vector3.ZERO, 1.7)
	for k in 6:
		cilindro(t, 2.3 - k * 0.08, 0.5, Vector3(0, 8.0 + k * 7.0, 0), cor(Color(0.74, 0.75, 0.76)))
	cilindro(t, 2.0, 3.0, Vector3(0, 50.5, 0), claro, Vector3.ZERO, 6.2)
	cilindro(t, 6.3, 2.6, Vector3(0, 53.2, 0), cor(Color(0.24, 0.33, 0.42)))
	cilindro(t, 6.8, 0.6, Vector3(0, 54.8, 0), claro)
	cilindro(t, 4.0, 2.0, Vector3(0, 56.0, 0), claro, Vector3.ZERO, 3.2)
	for k in 5:
		cilindro(t, 0.5 - k * 0.08, 4.4, Vector3(0, 59.0 + k * 4.0, 0), cor(Color(0.90, 0.26, 0.22) if k % 2 else Color(0.96, 0.96, 0.96)))


## Letreiros, risquinhos na água: o que não entra na fusão.
func _coisas_soltas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in (5 if leve else 11):
		var w := placa(self, Vector2(rng.randf_range(1.6, 3.6), 0.1), Vector3(0, 0.03, -AGUA - 3.0 - i * (6.0 if leve else 2.8)), halo(Color(1.0, 1.0, 1.0, 0.8)), Vector3(-PI / 2.0, 0, 0))
		w.set_meta("x", rng.randf_range(6.0, 18.0) * (1.0 if i % 2 else -1.0))
		ondas.append(w)
	_letreiro_em(Vector3(-6.72, 2.95, TUBO.z), PI / 2.0, [["ESTAÇÃO MUSEU", 0.0052, Vector3.ZERO, Color(0.20, 0.24, 0.32)]])
	_letreiro_em(Vector3(0, 4.75 + 0.35, -157.7), 0.0, [["MUSEU DO OLHAR", 0.0085, Vector3.ZERO, Color(0.24, 0.16, 0.12)]])
	var c := Node3D.new()  # cartaz da exposição
	c.position = Vector3(-2.75, 0.16, -109.6)
	c.rotation.y = 0.3
	add_child(c)
	for x in [-0.6, 0.6]:
		cilindro(c, 0.03, 2.1, Vector3(x, 1.05, -0.04), cor(Color(0.4, 0.4, 0.44), 1.0))
	caixa(c, Vector3(1.5, 1.5, 0.05), Vector3(0, 1.65, 0), cor(Color(0.22, 0.20, 0.42), 1.0))
	c.add_child(letreiro("VOZES\nDA CIDADE", 0.0056, Vector3(0, 1.9, 0.05), Color(1.0, 0.86, 0.50)))
	c.add_child(letreiro("300 lembranças para ouvir", 0.0022, Vector3(0, 1.2, 0.05), Color.WHITE))
	barreiras.append(Rect2(-3.45, -109.9, 1.4, 0.6))


func _letreiro_em(onde: Vector3, giro: float, textos: Array) -> Node3D:
	var n := Node3D.new()
	n.position = onde
	n.rotation.y = giro
	add_child(n)
	for t in textos:
		n.add_child(letreiro(t[0], t[1], t[2], t[3]))
	return n


# ---------------------------------------------------------------- dentro

## O salão do olho: a exposição de vozes, o extintor e a porta do acervo.
func olho(lista: Array) -> Node3D:
	var no := _comodo(20.4, 5.4, Color(0.84, 0.85, 0.86), Color(0.72, 0.73, 0.75), [Color(0.62, 0.62, 0.63), Color(0.58, 0.58, 0.60), "ladrilho"])
	var f := Node3D.new()
	var preto := cor(Color(0.16, 0.17, 0.20))
	# as nervuras do teto, como por dentro de uma lente
	for k in 11:
		var x := -10.0 + k * 2.0
		caixa(f, Vector3(0.16, 0.3, 4.6), Vector3(x, 4.3 + 0.9 * (1.0 - pow(x / 10.0, 2.0)), 2.3), preto)
	_vao(no, f, -9.2, 1.3, 0.0, 2.6, Color(0.20, 0.22, 0.26))
	# a "obra" mais visitada: o extintor, com moldura de luz
	caixa(f, Vector3(0.9, 1.3, 0.04), Vector3(-6.3, 1.45, 0.05), cor(Color(0.95, 0.95, 0.93)))
	cilindro(f, 0.13, 0.52, Vector3(-6.3, 1.35, 0.2), cor(Color(0.86, 0.12, 0.12)))
	bola(f, 0.13, Vector3(-6.3, 1.61, 0.2), cor(Color(0.86, 0.12, 0.12)))
	caixa(f, Vector3(0.08, 0.1, 0.08), Vector3(-6.3, 1.76, 0.2), preto)
	caixa(f, Vector3(0.2, 0.03, 0.05), Vector3(-6.24, 1.82, 0.2), preto)
	caixa(f, Vector3(0.14, 0.18, 0.01), Vector3(-6.3, 1.38, 0.335), cor(Color(0.96, 0.95, 0.88)))
	caixa(f, Vector3(0.26, 0.16, 0.02), Vector3(-5.6, 1.2, 0.05), cor(Color(0.98, 0.98, 0.98)))
	placa(no, Vector2(2.4, 2.6), Vector3(-6.3, 1.6, 0.4), halo(Color(1.0, 0.95, 0.8, 0.4)))
	# pinhão gigante, no pedestal
	cilindro(f, 0.6, 0.5, Vector3(-2.9, 0.25, 0.9), cor(Color(0.94, 0.94, 0.93)))
	for k in 7:
		cilindro(f, [0.10, 0.22, 0.32, 0.38, 0.38, 0.30, 0.16][k], 0.24, Vector3(-2.9, 0.62 + k * 0.22, 0.9), cor([Color(0.72, 0.40, 0.20), Color(0.70, 0.36, 0.18), Color(0.64, 0.30, 0.15), Color(0.58, 0.26, 0.13), Color(0.52, 0.22, 0.12), Color(0.46, 0.20, 0.11), Color(0.42, 0.50, 0.28)][k]), Vector3.ZERO, [0.22, 0.32, 0.38, 0.38, 0.30, 0.16, 0.04][k])
	lista.append(Rect2(-3.5, 0.3, 1.2, 1.2))
	# as três cabines de escuta
	for k in 3:
		var x := 0.9 + k * 2.3
		var tinta: Color = [Color(0.20, 0.50, 0.68), Color(0.90, 0.48, 0.24), Color(0.52, 0.30, 0.66)][k]
		caixa(f, Vector3(1.8, 2.9, 0.06), Vector3(x, 1.5, 0.06), cor(tinta))
		cilindro(f, 0.75, 0.5, Vector3(x, 2.85, 0.95), cor(tinta.lightened(0.2)), Vector3.ZERO, 0.15)
		caixa(f, Vector3(0.03, 1.6, 0.03), Vector3(x, 3.9, 0.95), preto)
		caixa(f, Vector3(0.95, 1.0, 0.03), Vector3(x, 1.75, 0.11), cor(Color(0.97, 0.96, 0.92)))
		caixa(f, Vector3(0.5, 0.08, 0.3), Vector3(x, 0.95, 0.25), cor(Color(0.92, 0.92, 0.92)))
		no.add_child(letreiro(str(k + 1), 0.0062, Vector3(x - 0.68, 2.5, 0.12), Color.WHITE))
		var qual: ImageTexture = [lisa("historia/tiao"), lisa("historia/lourdes"), lisa("historia/zaira")][k]
		var fig := figura(no, qual, Vector3(x, 1.33, 0.14))
		fig.pixel_size = 0.85 / qual.get_height()
		for j in 7:
			var b := caixa(no, Vector3(0.06, 0.34, 0.02), Vector3(x - 0.27 + j * 0.09, 1.12, 0.14), cor(Color(1.0, 0.92, 0.6), 1.0))
			barras.append([b, j + k * 5.0])
	no.add_child(letreiro("VOZES DA CIDADE", 0.0062, Vector3(3.2, 3.55, 0.12), Color(0.20, 0.18, 0.36)))
	# texto da exposição, num cavalete
	caixa(f, Vector3(0.9, 1.1, 0.04), Vector3(-0.95, 1.35, 0.5), cor(Color(0.97, 0.96, 0.90)), Vector3(-0.12, 0, 0))
	for l in [-0.35, 0.35]:
		caixa(f, Vector3(0.04, 1.5, 0.04), Vector3(-0.95 + l, 0.75, 0.44), cor(Color(0.52, 0.36, 0.24)), Vector3(-0.12, 0, 0))
	lista.append(Rect2(-1.4, 0.2, 0.9, 0.45))
	# elevador do acervo
	caixa(f, Vector3(1.5, 2.5, 0.08), Vector3(8.7, 1.25, 0.06), cor(Color(0.60, 0.62, 0.66)))
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.62, 2.3, 0.05), Vector3(8.7 + l * 0.33, 1.2, 0.12), cor(Color(0.76, 0.78, 0.82)))
	caixa(f, Vector3(0.14, 0.24, 0.04), Vector3(7.7, 1.2, 0.08), preto)
	bola(f, 0.035, Vector3(7.7, 1.26, 0.11), cor(Color(1.0, 0.3, 0.2), 1.0))
	no.add_child(letreiro("ACERVO", 0.0040, Vector3(8.7, 2.72, 0.14), Color(0.22, 0.24, 0.30)))
	# banco no meio do salão
	caixa(f, Vector3(2.0, 0.1, 0.5), Vector3(6.2, 0.45, 3.9), cor(Color(0.52, 0.36, 0.24)))
	for l in [-0.8, 0.8]:
		caixa(f, Vector3(0.1, 0.42, 0.4), Vector3(6.2 + l, 0.21, 3.9), preto)
	lista.append(Rect2(5.2, 3.65, 2.0, 0.5))
	for x in [-6.3, 0.9, 3.2, 5.5]:
		placa(no, Vector2(3.0, 3.4), Vector3(x, 0.03, 1.8), halo(Color(1.0, 0.95, 0.8, 0.25)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["olho"] = [[Vector3(-5.0, 3.6, 2.9), Color(1.0, 0.97, 0.9) * 0.35], [Vector3(3.2, 3.6, 2.9), Color(1.0, 0.94, 0.82) * 0.4]]
	return _fechar_comodo(no, f)


## O acervo, no subsolo: estantes, gravador de rolo, a mesa da Irene.
func acervo(lista: Array) -> Node3D:
	var no := _comodo(12.4, 3.3, Color(0.58, 0.60, 0.60), Color(0.44, 0.47, 0.48), [Color(0.46, 0.46, 0.46), Color(0.43, 0.43, 0.44), "ladrilho"])
	var f := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	_vao(no, f, -5.3, 1.1, 0.0, 2.3, Color(0.60, 0.62, 0.66))
	for e in [[-3.3, 2.0], [4.9, 2.0]]:  # estantes de caixas de fita
		for y in 5:
			caixa(f, Vector3(e[1], 0.05, 0.5), Vector3(e[0], 0.1 + y * 0.58, 0.3), cor(Color(0.34, 0.38, 0.42)))
			var x: float = e[0] - e[1] / 2.0 + 0.1
			while x < e[0] + e[1] / 2.0 - 0.14:
				var w := rng.randf_range(0.09, 0.2)
				if y < 4:
					caixa(f, Vector3(snappedf(w, 0.03), snappedf(rng.randf_range(0.3, 0.46), 0.04), 0.34), Vector3(x + w / 2.0, 0.34 + y * 0.58, 0.3), cor([Color(0.72, 0.58, 0.40), Color(0.40, 0.50, 0.58), Color(0.62, 0.30, 0.26), Color(0.82, 0.78, 0.68)][rng.randi() % 4]))
				x += w + 0.02
		for l in [-1.0, 1.0]:
			caixa(f, Vector3(0.05, 2.5, 0.5), Vector3(e[0] + l * e[1] / 2.0, 1.25, 0.3), cor(Color(0.34, 0.38, 0.42)))
		lista.append(Rect2(e[0] - e[1] / 2.0, 0.0, e[1], 0.6))
	# mesa da Irene, com o termo e o abajur
	_mesa(f, Vector3(-0.9, 0, 1.0), Vector3(1.8, 0.78, 0.7), Color(0.56, 0.38, 0.26))
	lista.append(Rect2(-1.85, 0.0, 1.9, 1.4))
	cilindro(f, 0.02, 0.36, Vector3(-1.6, 0.98, 0.9), cor(Color(0.7, 0.6, 0.3)))
	cilindro(f, 0.17, 0.16, Vector3(-1.6, 1.2, 0.9), cor(Color(0.35, 0.72, 0.50), 1.0), Vector3.ZERO, 0.08)
	placa(no, Vector2(2.4, 2.0), Vector3(-1.5, 1.1, 1.3), halo(Color(1.0, 0.9, 0.6, 0.5)))
	# gravador de rolo
	_mesa(f, Vector3(1.5, 0, 0.5), Vector3(1.3, 0.78, 0.6), Color(0.36, 0.36, 0.40))
	lista.append(Rect2(0.8, 0.0, 1.4, 0.85))
	caixa(f, Vector3(1.0, 0.75, 0.24), Vector3(1.5, 1.2, 0.34), cor(Color(0.74, 0.74, 0.72)))
	for l in [-1.0, 1.0]:
		var r := Node3D.new()
		r.position = Vector3(1.5 + l * 0.24, 1.34, 0.48)
		no.add_child(r)
		cilindro(r, 0.2, 0.02, Vector3.ZERO, cor(Color(0.30, 0.24, 0.20), 1.0), Vector3(PI / 2.0, 0, 0))
		for k in 3:
			caixa(r, Vector3(0.04, 0.34, 0.01), Vector3(0, 0, 0.015), cor(Color(0.90, 0.90, 0.88), 1.0), Vector3(0, 0, k * PI / 3.0))
		fitas.append(r)
	# computador dos acessos e o mural dos pedidos
	_mesa(f, Vector3(3.1, 0, 0.5), Vector3(1.0, 0.78, 0.6), Color(0.56, 0.38, 0.26))
	lista.append(Rect2(2.55, 0.0, 1.1, 0.85))
	_computador(f, Vector3(3.1, 0.81, 0.45), Color(0.55, 0.80, 0.95))
	caixa(f, Vector3(1.3, 0.9, 0.04), Vector3(0.0, 2.1, 0.05), cor(Color(0.66, 0.48, 0.32)))
	for k in 6:
		caixa(f, Vector3(0.24, 0.3, 0.01), Vector3(-0.45 + (k % 3) * 0.42, 2.28 - (k / 3) * 0.38, 0.08), cor([Color(0.97, 0.96, 0.9), Color(0.98, 0.90, 0.55), Color(0.75, 0.88, 0.95)][k % 3]), Vector3(0, 0, 0.06 * (k % 3 - 1)))
	placa(no, Vector2(8.0, 5.0), Vector3(0, 0.03, 2.4), halo(Color(1.0, 0.92, 0.75, 0.2)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["acervo"] = [[Vector3(-1.5, 1.8, 2.2), Color(1.0, 0.88, 0.62) * 0.5], [Vector3(3.4, 2.2, 2.2), Color(0.8, 0.92, 1.0) * 0.3]]
	return _fechar_comodo(no, f)


## A cidade que passa na janela: prédios, araucárias, o tubo e a torre.
func _cidade_na_janela() -> ImageTexture:
	var im := Image.create(512, 64, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for y in 64:
		for x in 512:
			im.set_pixel(x, y, Color(0.72, 0.77, 0.84).lerp(Color(0.94, 0.84, 0.72), y / 64.0))
	var x := 0
	while x < 512:  # fundo claro
		var w := rng.randi_range(14, 34)
		im.fill_rect(Rect2i(x, 34 - rng.randi_range(6, 20), w, 64), Color(0.66, 0.70, 0.78))
		x += w
	x = 0
	while x < 512:  # casas e prédios da frente
		var w := rng.randi_range(20, 44)
		var h := rng.randi_range(12, 34)
		var c: Color = [Color(0.82, 0.62, 0.50), Color(0.90, 0.84, 0.70), Color(0.58, 0.68, 0.70), Color(0.76, 0.48, 0.42)][rng.randi() % 4]
		im.fill_rect(Rect2i(x, 58 - h, w - 2, h), c)
		im.fill_rect(Rect2i(x, 57 - h, w - 2, 2), c.darkened(0.35))
		for wy in range(61 - h, 52, 7):
			for wx in range(x + 3, x + w - 6, 7):
				im.fill_rect(Rect2i(wx, wy, 4, 4), Color(0.35, 0.42, 0.50) if rng.randf() > 0.25 else Color(1.0, 0.90, 0.60))
		x += w
	for k in 9:  # araucárias
		var ax := 20 + k * 56
		im.fill_rect(Rect2i(ax, 22, 2, 36), Color(0.34, 0.26, 0.22))
		for j in 3:
			im.fill_rect(Rect2i(ax - 9 + j * 2, 18 + j * 4, 20 - j * 4, 2), Color(0.20, 0.38, 0.28))
	im.fill_rect(Rect2i(300, 2, 2, 50), Color(0.90, 0.90, 0.90))  # a torre
	im.fill_rect(Rect2i(296, 8, 10, 4), Color(0.30, 0.38, 0.46))
	im.fill_rect(Rect2i(0, 58, 512, 6), Color(0.42, 0.42, 0.44))
	return ImageTexture.create_from_image(im)


## Dentro do biarticulado: janelões, bancos, canos amarelos e a cabine.
func onibus(lista: Array) -> Node3D:
	var no := _comodo(14.4, 2.7, Color(0.88, 0.88, 0.86), Color(0.74, 0.20, 0.20), [Color(0.34, 0.35, 0.38), Color(0.31, 0.32, 0.35), "ladrilho"])
	var f := Node3D.new()
	janela_do_onibus = _papel(_cidade_na_janela(), Color.WHITE, Vector2(0.42, 1)).duplicate()
	janela_do_onibus.texture_repeat = true
	placa(no, Vector2(14.2, 1.25), Vector3(0, 1.62, 0.02), janela_do_onibus)
	var preto := cor(Color(0.16, 0.17, 0.20))
	for k in 9:
		caixa(f, Vector3(0.1, 1.35, 0.1), Vector3(-7.0 + k * 1.75, 1.62, 0.05), preto)
	for y in [0.98, 2.26]:
		caixa(f, Vector3(14.3, 0.08, 0.12), Vector3(0, y, 0.05), preto)
	caixa(f, Vector3(14.3, 0.06, 0.04), Vector3(0, 1.1, 0.14), cor(Color(0.96, 0.80, 0.20)))
	var amarelo := cor(Color(0.98, 0.80, 0.18))
	caixa(f, Vector3(13.6, 0.045, 0.045), Vector3(0, 2.2, 1.35), amarelo)
	for x in [-5.9, -3.6, -1.15, 1.15, 3.8]:
		caixa(f, Vector3(0.045, 2.6, 0.045), Vector3(x, 1.3, 1.35), amarelo)
	for k in 12:  # alças
		caixa(f, Vector3(0.03, 0.24, 0.02), Vector3(-5.5 + k * 0.95, 2.07, 1.35), cor(Color(0.9, 0.9, 0.9)))
	# portas de quem sobe pelo tubo
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.66, 2.15, 0.06), Vector3(l * 0.35, 1.08, 0.1), cor(Color(0.80, 0.20, 0.20)))
		caixa(f, Vector3(0.46, 1.25, 0.03), Vector3(l * 0.35, 1.35, 0.14), cor(Color(0.66, 0.80, 0.88), 1.0))
	no.add_child(letreiro("PORTA 3", 0.0022, Vector3(0, 2.38, 0.14), Color(0.96, 0.92, 0.80)))
	# bancos de costas para a janela
	for g in [[-4.75, 3], [2.45, 3], [-2.35, 2]]:
		for k in g[1]:
			var x: float = g[0] + (k - (g[1] - 1) / 2.0) * 0.56
			caixa(f, Vector3(0.5, 0.08, 0.46), Vector3(x, 0.45, 0.46), cor(Color(0.90, 0.46, 0.16)))
			caixa(f, Vector3(0.5, 0.6, 0.07), Vector3(x, 0.78, 0.2), cor(Color(0.90, 0.46, 0.16)))
			caixa(f, Vector3(0.1, 0.42, 0.3), Vector3(x, 0.21, 0.4), preto)
		lista.append(Rect2(g[0] - g[1] * 0.28, 0.0, g[1] * 0.56, 0.72))
	# cabine do motorista, à direita
	caixa(f, Vector3(0.06, 1.1, 1.6), Vector3(5.1, 0.55, 0.9), cor(Color(0.74, 0.20, 0.20)))
	caixa(f, Vector3(0.05, 1.1, 1.6), Vector3(5.1, 1.65, 0.9), cor(Color(0.70, 0.80, 0.86)))
	caixa(f, Vector3(0.5, 0.1, 0.5), Vector3(5.75, 0.48, 1.0), preto)
	caixa(f, Vector3(0.1, 0.75, 0.5), Vector3(5.5, 0.85, 1.0), preto)
	caixa(f, Vector3(0.35, 0.7, 1.6), Vector3(6.85, 0.6, 1.0), preto)
	cilindro(f, 0.26, 0.04, Vector3(6.5, 1.02, 1.0), cor(Color(0.1, 0.1, 0.12)), Vector3(0, 0, 0.5))
	lista.append(Rect2(5.0, 0.0, 2.3, 1.75))
	caixa(f, Vector3(2.3, 0.24, 0.04), Vector3(-3.2, 2.47, 0.1), preto)
	no.add_child(letreiro("PRÓXIMA: ESTAÇÃO MUSEU", 0.0026, Vector3(-3.2, 2.47, 0.14), Color(1.0, 0.72, 0.15)))
	for k in 3:
		caixa(f, Vector3(3.2, 0.04, 0.3), Vector3(-4.6 + k * 4.6, 2.66, 2.4), cor(Color(0.98, 1.0, 0.95), 1.0))
	luzes_da_sala["onibus"] = [[Vector3(-3.5, 2.2, 2.4), Color(1.0, 0.96, 0.86) * 0.3], [Vector3(3.0, 2.2, 2.4), Color(1.0, 0.96, 0.86) * 0.3]]
	return _fechar_comodo(no, f)
