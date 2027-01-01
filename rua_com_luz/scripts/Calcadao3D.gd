class_name Calcadao3D
extends Quadra3D
## A rua da Fase 2, de manhã e com neblina: um trecho de pista onde o carro do
## Rodgers enguiçou, o calçadão do banco e um largo com fonte, igreja, casarões e
## uma estufa de vidro no fundo do jardim. Inspirado em lugares de Curitiba, com
## desenho próprio. Tudo é fundido em poucas malhas, com a luz já pintada.

const PISTA_ATE := 96.0           # daqui em diante só se anda a pé
const LARGO := 119.3              # onde a rua se abre
const FUNDO := 156.0
const CARRO_RUIM := Vector2(-3.0, 92.0)
const FONTE := Vector3(0, 0, -134.0)
const LADO_ESQUERDO := ["celular", "tijolo", "cortico", "farmacia"]

var agua: Array = []              # jatos da fonte, para mexer
var vapor: Array = []             # do motor
var halo_cheio := false


func _init() -> void:
	super()
	leve = true
	dia = true
	tom_atlas = Color(1.75, 1.7, 1.62)
	cor_parede = Color(0.50, 0.48, 0.50)


func altura(p: Vector3) -> float:
	return 0.16 if absf(p.x) > MEIA_PISTA or -p.z > PISTA_ATE else 0.0


func limitar(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -14.6, 14.6), p.y, clampf(p.z, -FUNDO, -(INICIO + 0.6)))


func parede_em(p: Vector3) -> float:
	return 7.25 if -p.z < LARGO else 15.0


## De dia o brilho dos letreiros quase some.
func halo(c: Color) -> StandardMaterial3D:
	return super(c if c == Color.WHITE or halo_cheio else Color(c, c.a * 0.3))


func construir() -> void:
	var no := Node3D.new()
	add_child(no)
	_montar_tudo(no)
	_quarteiroes[1] = fundir(no)
	add_child(_quarteiroes[1])
	no.free()
	carro_do_criador = Carro3D.criar(true, true)
	carro_do_criador.transform = Transform3D(Basis(Vector3.UP, PI), Vector3(CARRO_RUIM.x, 0, -CARRO_RUIM.y))
	add_child(carro_do_criador)
	carro_do_criador.material_override.set_shader_parameter("dia", 1.0)
	carro_do_criador.iluminar([])


func acompanhar(_s: float) -> void:
	pass


## A água sobe e desce; o vapor sai do motor e some.
func piscar(t: float, dentro: bool) -> void:
	if dentro:
		return
	for i in agua.size():
		var j: Node3D = agua[i]
		j.scale = Vector3(1, 0.86 + 0.14 * sin(t * 5.0 + i * 1.7), 1)
	for i in vapor.size():
		var k := fmod(t * 0.32 + i / float(vapor.size()), 1.0)
		var v: MeshInstance3D = vapor[i]
		v.position = Vector3(CARRO_RUIM.x + 0.15 * sin(t * 0.9 + i * 2.0) + 0.35 * k, 0.95 + k * 1.7, -CARRO_RUIM.y + 1.5)
		v.scale = Vector3.ONE * (0.5 + 1.5 * k)
		(v.material_override as StandardMaterial3D).albedo_color.a = 0.55 * sin(PI * k)


# ---------------------------------------------------------------- pisos

func _piso(nome: String) -> StandardMaterial3D:
	if _mat.has(nome) or nome == "torre":
		return super(nome)
	if nome in ["petitpave", "asfalto"]:
		var m := super(nome)
		m.albedo_color = Color(1.9, 1.85, 1.78) if nome == "petitpave" else Color(1.9, 1.9, 1.85)
		return m
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var im := Image.create(96, 96, false, Image.FORMAT_RGB8)
	for y in 96:
		for x in 96:
			var c := Color.WHITE
			if nome == "mosaico":  # losangos de pedra preta e branca, com um pinhão no meio
				var a := absf(x - 47.5) + absf(y - 47.5)
				var gota := Vector2((x - 47.5) / 8.5, (y - 50.0) / (19.0 if y < 50 else 11.0)).length()
				var preta := (a > 34.0 and a < 41.0) or gota < 1.0
				c = Color(0.25, 0.24, 0.25) if preta else Color(0.74, 0.72, 0.68)
				c *= rng.randf_range(0.86, 1.06) * (0.84 if x % 4 == 0 or y % 4 == 0 else 1.0)
			elif nome == "largo":  # paralelepípedo
				var fila := y / 8
				var xx := (x + (4 if fila % 2 else 0)) % 96
				var pedra := rng.randf_range(0.97, 1.03) * (0.86 + 0.16 * fposmod(sin((xx / 12) * 12.9 + fila * 78.2) * 437.5, 1.0))
				c = Color(0.56, 0.55, 0.56) * pedra
				if y % 8 == 0 or xx % 12 == 0:
					c = Color(0.37, 0.37, 0.37)
			else:  # grama
				c = Color(0.34, 0.50, 0.25) * rng.randf_range(0.8, 1.12)
			im.set_pixel(x, y, Color(c, 1.0))
	im.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	_mat[nome] = m
	return m


## Retângulo de chão. ladrilho: metros por repetição da textura.
func _tapete(no: Node3D, x0: float, s0: float, x1: float, s1: float, h: float, nome: String, ladrilho: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [[x0, s0], [x0, s1], [x1, s1], [x0, s0], [x1, s1], [x1, s0]]:
		st.set_uv(Vector2(v[0], -v[1]) / ladrilho)
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3(v[0], h, -v[1]))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _piso(nome)
	no.add_child(m)


# ---------------------------------------------------------------- a rua

func _montar_tudo(no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	_chao(no, 56.0, PISTA_ATE, 999.0)
	for l in [-1.0, 1.0]:
		_tapete(no, l * 7.0 - 2.2, PISTA_ATE, l * 7.0 + 2.2, LARGO, 0.16, "petitpave", 2.4)
	_tapete(no, -4.8, PISTA_ATE, 4.8, LARGO, 0.16, "mosaico", 3.2)
	_tapete(no, -24.0, LARGO, 24.0, 158.0, 0.16, "largo", 3.0)
	caixa(no, Vector3(9.6, 0.16, 0.1), Vector3(0, 0.08, -PISTA_ATE), cor(Color(0.7, 0.7, 0.7)))
	for x in [-3.9, -2.3, -0.8, 0.8, 2.3, 3.9]:  # balizas que fecham a rua para os carros
		cilindro(no, 0.11, 0.7, Vector3(x, 0.5, -PISTA_ATE - 0.5), cor(Color(0.24, 0.26, 0.3)))
		bola(no, 0.13, Vector3(x, 0.9, -PISTA_ATE - 0.5), cor(Color(0.3, 0.32, 0.37)))
		barreiras.append(Rect2(x - 0.1, -PISTA_ATE - 0.6, 0.2, 0.2))
	# fachadas
	var s := INICIO - 8.5
	for nome in ["farmacia"] + LADO_ESQUERDO:
		s = _casa_da_rua(no, nome, s, -1.0, rng)
	s = INICIO - 8.5
	for nome in ["cortico", "mercearia"]:
		s = _casa_da_rua(no, nome, s, 1.0, rng)
	_fachada_do_banco(no, s + 6.4)
	s = _casa_da_rua(no, "condominio", s + 12.9, 1.0, rng)
	_placas_da_rua()
	# as paredes das fachadas continuam até o largo
	for l in [-1.0, 1.0]:
		barreiras.append(Rect2(-40.0 if l < 0.0 else 7.62, -LARGO, 32.38, 44.0))
		caixa(no, Vector3(9.0, 9.0, 0.3), Vector3(l * 12.3, 4.5, -LARGO + 0.2), cor(cor_parede))
	for p in [[-4.9, 97.5], [4.9, 108.5], [-4.9, 117.5]]:
		_lampiao(no, p[0], p[1])
	for p in [[-3.4, 100.6], [3.5, 114.5], [-9.0, 124.0], [9.4, 143.5]]:
		_ipe(no, p[0], p[1], rng)
	# carro enguiçado, com o triângulo atrás
	Veiculos3D.sombra(self, _em(no, Vector3(CARRO_RUIM.x, 0.0, -CARRO_RUIM.y)), Vector2(2.35, 5.3))
	barreiras.append(Rect2(CARRO_RUIM.x - 1.0, -CARRO_RUIM.y - 2.45, 2.0, 4.9))
	var tri := _em(no, Vector3(-3.0, 0.03, -95.3))
	for a in 3:
		caixa(tri, Vector3(0.5, 0.06, 0.03), Vector3(sin(a * TAU / 3.0 + PI) * 0.14, 0.19 + cos(a * TAU / 3.0 + PI) * 0.14, 0), cor(Color(0.9, 0.15, 0.1)), Vector3(0, 0, -a * TAU / 3.0))
	caixa(no, Vector3(0.42, 0.2, 0.24), Vector3(-1.45, 0.1, -89.4), cor(Color(0.8, 0.14, 0.12)))  # caixa de ferramentas
	caixa(no, Vector3(0.2, 0.05, 0.04), Vector3(-1.45, 0.24, -89.4), cor(Color(0.2, 0.2, 0.22)))
	barreiras.append(Rect2(-1.65, 89.3 * -1.0 - 0.25, 0.4, 0.3))
	for i in 5:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		m.billboard_keep_scale = true
		m.albedo_texture = _nuvem()
		m.albedo_color = Color(0.97, 0.98, 1.0, 0.5)
		vapor.append(placa(self, Vector2(1.1, 1.1), Vector3.ZERO, m))
	_banca_de_flores(no, -5.3, 113.6, rng)
	_assento(no, Vector3(5.75, 0.16, -101.4), -PI / 2.0)
	_largo(no, rng)
	_jardim(no, rng)
	_estufa(no, Vector3(0, 0.9, -176.0))


func _nuvem() -> ImageTexture:
	var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var p := Vector2(x - 15.5, y - 15.5) / 15.5
			var d := p.length() + 0.12 * sin(p.angle() * 5.0)
			im.set_pixel(x, y, Color(1, 1, 1, 0.75 * smoothstep(0.95, 0.2, d)))
	return ImageTexture.create_from_image(im)


func _em(no: Node3D, onde: Vector3, giro := 0.0) -> Node3D:
	var n := Node3D.new()
	n.position = onde
	n.rotation.y = giro
	no.add_child(n)
	return n


func _casa_da_rua(no: Node3D, nome: String, s: float, lado: float, rng: RandomNumberGenerator) -> float:
	var p: Array = Perseguicao.PREDIOS.filter(func(q): return q[0] == nome)[0]
	var meio: float = s + _largura(p) / 2.0
	var onde := _de_frente(meio, lado)
	_predio(no, p, meio, onde, rng)
	if nome == "cortico" and lado < 0.0:
		portas["pensao"] = onde * Vector3(-0.15, 0, 0.5)
	elif nome == "condominio":
		portas["escritorio"] = onde * Vector3(-0.1, 0, 0.5)
	return s + _largura(p) + 0.15


## Banco de cantaria, com colunas, escadinha e relógio.
func _fachada_do_banco(no: Node3D, s: float) -> void:
	var b := Node3D.new()
	b.transform = _de_frente(s, 1.0)
	no.add_child(b)
	var pedra := cor(Color(0.95, 0.90, 0.79))
	var clara := cor(Color(1.0, 0.98, 0.92))
	var escura := cor(Color(0.56, 0.52, 0.46))
	var vidro := cor(Color(0.20, 0.30, 0.38))
	var verde := cor(Color(0.10, 0.34, 0.28))
	caixa(b, Vector3(12.4, 9.4, 9.0), Vector3(0, 4.7, -4.9), pedra)
	caixa(b, Vector3(12.6, 0.9, 9.2), Vector3(0, 0.45, -4.8), escura)
	caixa(b, Vector3(12.9, 0.5, 1.1), Vector3(0, 7.5, -0.2), clara)
	caixa(b, Vector3(12.9, 0.35, 1.2), Vector3(0, 9.4, -0.2), clara)
	caixa(b, Vector3(12.5, 1.0, 0.5), Vector3(0, 6.75, -0.25), cor(Color(0.72, 0.68, 0.6)))
	for x in [-5.6, -3.0, 3.0, 5.6]:  # colunas
		cilindro(b, 0.36, 5.2, Vector3(x, 3.5, 0.0), clara, Vector3.ZERO, 0.3)
		caixa(b, Vector3(0.95, 0.35, 0.95), Vector3(x, 6.15, 0.0), clara)
		caixa(b, Vector3(0.95, 0.5, 0.95), Vector3(x, 0.7, 0.0), clara)
	for x in [-4.3, 4.3]:  # janelões com grade
		caixa(b, Vector3(1.5, 3.6, 0.12), Vector3(x, 3.3, -0.38), vidro)
		caixa(b, Vector3(1.8, 0.2, 0.3), Vector3(x, 1.4, -0.3), clara)
		caixa(b, Vector3(1.8, 0.25, 0.3), Vector3(x, 5.2, -0.3), clara)
		for k in 5:
			caixa(b, Vector3(0.05, 3.5, 0.05), Vector3(x - 0.6 + k * 0.3, 3.3, -0.26), cor(Color(0.2, 0.2, 0.2)))
		caixa(b, Vector3(1.5, 0.06, 0.05), Vector3(x, 3.4, -0.25), cor(Color(0.2, 0.2, 0.2)))
	# porta alta de madeira e bronze, com luz dentro
	caixa(b, Vector3(3.4, 4.9, 0.3), Vector3(0, 2.6, -0.42), escura)
	caixa(b, Vector3(2.5, 3.5, 0.1), Vector3(0, 1.9, -0.26), cor(Color(0.95, 0.85, 0.6), 1.0))
	for x in [-1.2, 0.0, 1.2]:
		caixa(b, Vector3(0.12, 3.6, 0.1), Vector3(x, 1.9, -0.2), cor(Color(0.42, 0.28, 0.14)))
	for y in [0.3, 1.5, 3.6]:
		caixa(b, Vector3(2.5, 0.12, 0.1), Vector3(0, y, -0.2), cor(Color(0.42, 0.28, 0.14)))
	caixa(b, Vector3(2.5, 0.8, 0.08), Vector3(0, 4.3, -0.24), vidro)
	for x in range(-5, 6):  # janelas de cima e dentes da cornija
		caixa(b, Vector3(0.35, 0.25, 0.3), Vector3(x * 1.1, 7.15, 0.15), clara)
	for x in [-4.4, -2.2, 0.0, 2.2, 4.4]:
		caixa(b, Vector3(0.9, 1.0, 0.1), Vector3(x, 8.5, -0.38), vidro)
	cilindro(b, 0.62, 0.16, Vector3(0, 5.35, 0.0), clara, Vector3(PI / 2.0, 0, 0))
	cilindro(b, 0.52, 0.18, Vector3(0, 5.35, 0.01), cor(Color(0.97, 0.96, 0.9), 1.0), Vector3(PI / 2.0, 0, 0))
	caixa(b, Vector3(0.05, 0.36, 0.03), Vector3(-0.1, 5.47, 0.12), cor(Color(0.1, 0.1, 0.1)), Vector3(0, 0, 0.7))
	caixa(b, Vector3(0.05, 0.28, 0.03), Vector3(0.1, 5.42, 0.12), cor(Color(0.1, 0.1, 0.1)), Vector3(0, 0, -0.9))
	caixa(b, Vector3(4.0, 0.08, 0.7), Vector3(0, 0.03, 0.2), clara)
	for x in [-2.1, 2.1]:  # toldinhos verdes e floreiras
		caixa(b, Vector3(0.5, 0.5, 0.5), Vector3(x, 0.28, 0.25), escura)
		bola(b, 0.34, Vector3(x, 0.72, 0.25), cor(Color(0.24, 0.45, 0.22)))
	caixa(b, Vector3(7.6, 0.78, 0.14), Vector3(0, 6.76, 0.06), verde)
	portas["banco"] = b.transform * Vector3(0, 0, 0.5)
	for x in [-2.1, 2.1]:
		var q: Vector3 = b.transform * Vector3(x, 0, 0.25)
		barreiras.append(Rect2(q.x - 0.25, q.z - 0.25, 0.5, 0.5))
	var l := letreiro("BANCO AURORA", 0.0122, Vector3(0, 6.76, 0.16), Color(0.98, 0.9, 0.62))
	var f := Node3D.new()
	f.transform = b.transform
	add_child(f)
	f.add_child(l)


## Letras que ficam fora da fusão.
func _placas_da_rua() -> void:
	for p in [["pensao", "PENSÃO DA AURORA", 2.95, Color(0.98, 0.88, 0.66), Color(0.45, 0.16, 0.12), 0.0062], ["escritorio", "EDIFÍCIO AURORA", 3.25, Color(0.95, 0.96, 1.0), Color(0.16, 0.20, 0.32), 0.0066]]:
		var n := Node3D.new()
		n.position = Vector3(portas[p[0]].x + (-0.42 if portas[p[0]].x < 0.0 else 0.42), p[2] + 0.1, portas[p[0]].z)
		n.rotation.y = PI / 2.0 if portas[p[0]].x < 0.0 else -PI / 2.0
		add_child(n)
		caixa(n, Vector3(3.3, 0.5, 0.1), Vector3.ZERO, cor(p[4], 1.0))
		n.add_child(letreiro(p[1], p[5], Vector3(0, 0, 0.06), p[3]))


func _lampiao(no: Node3D, x: float, s: float) -> void:
	var p := _em(no, Vector3(x, 0.16, -s))
	var ferro := cor(Color(0.16, 0.24, 0.22))
	cilindro(p, 0.13, 0.5, Vector3(0, 0.25, 0), ferro, Vector3.ZERO, 0.08)
	cilindro(p, 0.05, 3.2, Vector3(0, 1.9, 0), ferro)
	for l in [-1.0, 1.0]:
		caixa(p, Vector3(0.45, 0.05, 0.05), Vector3(l * 0.22, 3.3, 0), ferro)
		bola(p, 0.17, Vector3(l * 0.45, 3.5, 0), cor(Color(1.0, 0.95, 0.8), 1.0))
		placa(p, Vector2(1.5, 1.5), Vector3(l * 0.45, 3.5, 0.02), halo(Color(1.0, 0.9, 0.65, 0.9)))
	barreiras.append(Rect2(x - 0.1, -s - 0.1, 0.2, 0.2))


## Ipê-amarelo florido, com o chão coberto de flor.
func _ipe(no: Node3D, x: float, s: float, rng: RandomNumberGenerator) -> void:
	var a := _em(no, Vector3(x, 0.16, -s), rng.randf() * TAU)
	var tronco := cor(Color(0.40, 0.31, 0.24))
	cilindro(a, 0.16, 2.4, Vector3(0, 1.2, 0), tronco, Vector3(0.04, 0, 0.03), 0.11)
	for g in [[0.5, 0.4], [-0.5, 2.1], [0.45, 4.0]]:
		cilindro(a, 0.07, 1.5, Vector3(sin(g[1]) * 0.45, 2.8, cos(g[1]) * 0.45), tronco, Vector3(cos(g[1]) * 0.6, 0, -sin(g[1]) * 0.6), 0.04)
	var tons := [Color(0.98, 0.80, 0.16), Color(1.0, 0.87, 0.28), Color(0.90, 0.70, 0.12)]
	for i in 15:
		var g := i * 2.4
		var r := 1.35 * sqrt((i + 0.5) / 15.0)
		bola(a, [0.55, 0.65, 0.75][i % 3], Vector3(sin(g) * r, 3.9 + 0.75 * cos(r * 1.1) - 0.3 + rng.randf_range(-0.2, 0.2), cos(g) * r), cor(tons[i % 3]))
	for i in 46:
		var g := rng.randf() * TAU
		var r := 2.5 * sqrt(rng.randf())
		caixa(a, Vector3(0.09, 0.006, 0.07), Vector3(sin(g) * r, 0.012, cos(g) * r), cor(tons[i % 3]), Vector3(0, g, 0))
	barreiras.append(Rect2(x - 0.18, -s - 0.18, 0.36, 0.36))


## Banco de praça de ripas. Quem se senta olha para +Z local.
func _assento(no: Node3D, onde: Vector3, giro: float) -> void:
	var b := _em(no, onde, giro)
	var ripa := cor(Color(0.58, 0.37, 0.20))
	var ferro := cor(Color(0.18, 0.2, 0.2))
	for k in 4:
		caixa(b, Vector3(1.8, 0.04, 0.1), Vector3(0, 0.44, -0.2 + k * 0.125), ripa)
	for k in 3:
		caixa(b, Vector3(1.8, 0.1, 0.035), Vector3(0, 0.6 + k * 0.14, -0.3 - k * 0.03), ripa)
	for x in [-0.8, 0.8]:
		caixa(b, Vector3(0.06, 0.44, 0.5), Vector3(x, 0.22, 0), ferro)
		caixa(b, Vector3(0.06, 0.55, 0.05), Vector3(x, 0.7, -0.33), ferro, Vector3(-0.2, 0, 0))
	var virado := absf(sin(giro)) > 0.7
	var meio := Vector2(0.3, 0.85) if virado else Vector2(0.85, 0.3)
	barreiras.append(Rect2(onde.x - meio.x, onde.z - meio.y, meio.x * 2.0, meio.y * 2.0))


func _banca_de_flores(no: Node3D, x: float, s: float, rng: RandomNumberGenerator) -> void:
	var b := _em(no, Vector3(x, 0.16, -s), PI / 2.0)
	var madeira := cor(Color(0.5, 0.34, 0.2))
	for l in [-1.3, 1.3]:
		caixa(b, Vector3(0.07, 2.3, 0.07), Vector3(l, 1.15, -0.5), madeira)
		caixa(b, Vector3(0.07, 2.0, 0.07), Vector3(l, 1.0, 0.45), madeira)
	for k in 7:  # toldo listrado
		caixa(b, Vector3(0.41, 0.05, 1.5), Vector3(-1.23 + k * 0.41, 2.2, 0.0), cor(Color(0.85, 0.25, 0.28) if k % 2 else Color(0.96, 0.94, 0.88)), Vector3(0.24, 0, 0))
	var flores := [Color(0.92, 0.25, 0.35), Color(0.98, 0.82, 0.25), Color(0.75, 0.4, 0.85), Color(0.98, 0.98, 0.95), Color(0.98, 0.55, 0.7)]
	for d in 3:  # degraus de baldes
		caixa(b, Vector3(2.6, 0.06, 0.4), Vector3(0, 0.25 + d * 0.3, 0.35 - d * 0.38), madeira)
		for k in 5:
			var q := Vector3(-1.04 + k * 0.52, 0.4 + d * 0.3, 0.35 - d * 0.38)
			cilindro(b, 0.13, 0.26, q, cor(Color(0.55, 0.6, 0.66)), Vector3.ZERO, 0.16)
			bola(b, 0.2, q + Vector3(0, 0.22, 0), cor(Color(0.28, 0.5, 0.25)))
			for f in 6:
				bola(b, 0.065, q + Vector3(rng.randf_range(-0.17, 0.17), rng.randf_range(0.26, 0.44), rng.randf_range(-0.15, 0.17)), cor(flores[(k + d * 2) % 5]))
	barreiras.append(Rect2(x - 0.65, -s - 1.4, 1.3, 2.8))


# ---------------------------------------------------------------- o largo

func _largo(no: Node3D, rng: RandomNumberGenerator) -> void:
	# fonte redonda
	var f := _em(no, FONTE + Vector3(0, 0.16, 0))
	var pedra := cor(Color(0.72, 0.69, 0.64))
	for i in 20:
		var a := TAU * i / 20.0
		caixa(f, Vector3(0.78, 0.52, 0.28), Vector3(sin(a) * 2.25, 0.26, cos(a) * 2.25), pedra, Vector3(0, a, 0))
		caixa(f, Vector3(0.84, 0.08, 0.42), Vector3(sin(a) * 2.25, 0.55, cos(a) * 2.25), cor(Color(0.82, 0.79, 0.73)), Vector3(0, a, 0))
	cilindro(f, 2.2, 0.04, Vector3(0, 0.36, 0), cor(Color(0.42, 0.60, 0.68)))
	cilindro(f, 0.3, 1.1, Vector3(0, 0.8, 0), pedra, Vector3.ZERO, 0.2)
	cilindro(f, 0.3, 0.22, Vector3(0, 1.42, 0), pedra, Vector3.ZERO, 0.95)
	cilindro(f, 0.86, 0.03, Vector3(0, 1.53, 0), cor(Color(0.55, 0.72, 0.8)))
	cilindro(f, 0.12, 0.5, Vector3(0, 1.75, 0), pedra, Vector3.ZERO, 0.08)
	for i in 9:  # pétalas na água
		caixa(f, Vector3(0.1, 0.01, 0.08), Vector3(rng.randf_range(-1.5, 1.5), 0.39, rng.randf_range(-1.5, 1.5)), cor(Color(0.98, 0.82, 0.2)), Vector3(0, i, 0))
	barreiras.append(Rect2(-2.35, FONTE.z - 1.5, 4.7, 3.0))
	barreiras.append(Rect2(-1.5, FONTE.z - 2.35, 3.0, 4.7))
	barreiras.append(Rect2(-2.0, FONTE.z - 2.0, 4.0, 4.0))
	var jato := StandardMaterial3D.new()
	jato.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	jato.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	jato.albedo_color = Color(0.9, 0.97, 1.0, 0.55)
	for i in 9:
		var j := Node3D.new()
		var a := TAU * i / 8.0
		j.position = FONTE + (Vector3(0, 2.1, 0) if i == 8 else Vector3(sin(a) * 0.95, 0.5, cos(a) * 0.95))
		add_child(j)
		if i == 8:
			cilindro(j, 0.05, 0.6, Vector3(0, 0.3, 0), jato, Vector3.ZERO, 0.02)
		else:
			cilindro(j, 0.03, 1.1, Vector3(0, 0.55, 0), jato, Vector3.ZERO, 0.02)
		agua.append(j)
	_assento(no, Vector3(0, 0.16, -130.2), 0.0)
	_assento(no, Vector3(-6.2, 0.16, -136.0), PI / 2.0)
	_assento(no, Vector3(6.0, 0.16, -132.0), -PI / 2.0)
	# casarões dos dois lados
	var tintas := [Color(0.86, 0.56, 0.44), Color(0.93, 0.80, 0.48), Color(0.55, 0.70, 0.72), Color(0.90, 0.88, 0.80), Color(0.74, 0.50, 0.52)]
	for i in 5:
		_casarao(no, Vector3(15.4, 0.16, -123.0 - i * 7.0), -PI / 2.0, 6.8, tintas[i], i)
	for i in 3:
		_casarao(no, Vector3(-15.4, 0.16, -123.0 - i * 7.0), PI / 2.0, 6.8, tintas[(i + 2) % 5], i + 1)
	_igreja(no, Vector3(-15.6, 0.16, -149.0))
	for p in [[-5.0, 126.0], [5.0, 126.0], [-6.5, 143.5], [6.5, 147.5]]:
		_lampiao(no, p[0], p[1])
	_carrinho_de_pipoca(no, 5.4, 140.0)
	_bondinho(no, Vector3(10.4, 0.16, -129.0))
	_cartaz_da_fundacao(Vector3(-7.2, 0.16, -127.6))


## Casarão de dois andares, portas embaixo e janelas de verga em cima.
func _casarao(no: Node3D, onde: Vector3, giro: float, larg: float, tinta: Color, jeito: int) -> void:
	var c := _em(no, onde, giro)
	var parede := cor(tinta)
	var moldura := cor(Color(0.95, 0.94, 0.90))
	var folha := cor([Color(0.20, 0.34, 0.30), Color(0.42, 0.24, 0.16), Color(0.18, 0.28, 0.42)][jeito % 3])
	var vidro := cor(Color(0.30, 0.38, 0.44))
	var telha := cor(Color(0.66, 0.34, 0.24))
	caixa(c, Vector3(larg, 6.2, 6.0), Vector3(0, 3.1, -3.0), parede)
	caixa(c, Vector3(larg, 0.5, 6.05), Vector3(0, 0.25, -2.98), cor(tinta.darkened(0.35)))
	caixa(c, Vector3(larg + 0.1, 0.16, 0.16), Vector3(0, 3.25, 0.03), moldura)
	caixa(c, Vector3(larg + 0.3, 0.3, 0.5), Vector3(0, 6.2, 0.05), moldura)
	for l in [-1.0, 1.0]:
		caixa(c, Vector3(0.28, 6.2, 0.1), Vector3(l * (larg / 2.0 - 0.14), 3.1, 0.03), moldura)
	for k in 5:  # telhado em camadas
		caixa(c, Vector3(larg + 0.3, 0.26, 1.35), Vector3(0, 6.45 + k * 0.36, 0.1 - k * 0.72), telha if k % 2 else cor(Color(0.60, 0.30, 0.21)), Vector3(0.46, 0, 0))
	for k in 3:
		var x := (k - 1) * larg * 0.31
		caixa(c, Vector3(1.24, 1.9, 0.08), Vector3(x, 4.75, 0.02), moldura)
		caixa(c, Vector3(0.96, 1.6, 0.08), Vector3(x, 4.75, 0.06), vidro)
		caixa(c, Vector3(0.05, 1.6, 0.05), Vector3(x, 4.75, 0.1), moldura)
		caixa(c, Vector3(0.96, 0.05, 0.05), Vector3(x, 5.0, 0.1), moldura)
		if jeito % 2:  # venezianas abertas
			for l in [-1.0, 1.0]:
				caixa(c, Vector3(0.34, 1.6, 0.06), Vector3(x + l * 0.8, 4.75, 0.07), folha)
		else:  # sacadinha com flores
			caixa(c, Vector3(1.3, 0.08, 0.4), Vector3(x, 3.75, 0.2), moldura)
			for q in 6:
				caixa(c, Vector3(0.03, 0.5, 0.03), Vector3(x - 0.58 + q * 0.232, 4.0, 0.38), cor(Color(0.15, 0.15, 0.17)))
			caixa(c, Vector3(1.24, 0.04, 0.04), Vector3(x, 4.26, 0.38), cor(Color(0.15, 0.15, 0.17)))
		var porta: bool = k == 1 or jeito == 0
		caixa(c, Vector3(1.4, 2.6, 0.08), Vector3(x, 1.3, 0.02), moldura)
		caixa(c, Vector3(1.1, 2.35, 0.08), Vector3(x, 1.18, 0.06), folha if porta else vidro)
		if porta:
			caixa(c, Vector3(0.03, 2.2, 0.04), Vector3(x, 1.15, 0.11), cor(Color(0.1, 0.1, 0.1)))
			caixa(c, Vector3(1.0, 0.4, 0.04), Vector3(x, 2.12, 0.11), cor(Color(0.95, 0.85, 0.6), 1.0))
		else:
			caixa(c, Vector3(1.1, 0.75, 0.1), Vector3(x, 0.42, 0.08), parede)
			caixa(c, Vector3(1.7, 0.08, 0.9), Vector3(x, 2.75, 0.4), cor([Color(0.85, 0.3, 0.28), Color(0.25, 0.5, 0.4), Color(0.9, 0.7, 0.3)][jeito % 3]), Vector3(0.3, 0, 0))


## Igreja branca de uma torre só, com relógio.
func _igreja(no: Node3D, onde: Vector3) -> void:
	var i := _em(no, onde, PI / 2.0)
	var cal := cor(Color(0.95, 0.94, 0.90))
	var friso := cor(Color(0.78, 0.74, 0.66))
	var telha := cor(Color(0.66, 0.34, 0.24))
	caixa(i, Vector3(7.0, 6.4, 11.0), Vector3(1.4, 3.2, -5.5), cal)
	for k in 9:  # empena e telhado, em degraus finos
		caixa(i, Vector3(7.0 * (1.0 - k / 9.0), 0.36, 0.5), Vector3(1.4, 6.5 + k * 0.33, -0.25), cal)
	for l in [-1.0, 1.0]:
		caixa(i, Vector3(4.7, 0.22, 11.2), Vector3(1.4 + l * 1.85, 7.95, -5.9), telha, Vector3(0, 0, -l * 0.74))
		caixa(i, Vector3(4.7, 0.2, 0.3), Vector3(1.4 + l * 1.8, 8.05, -0.02), friso, Vector3(0, 0, -l * 0.74))
	caixa(i, Vector3(0.1, 1.1, 0.1), Vector3(1.4, 10.3, -0.2), cor(Color(0.25, 0.25, 0.27)))
	caixa(i, Vector3(0.6, 0.1, 0.1), Vector3(1.4, 10.5, -0.2), cor(Color(0.25, 0.25, 0.27)))
	cilindro(i, 0.75, 0.1, Vector3(1.4, 6.6, 0.04), friso, Vector3(PI / 2.0, 0, 0))
	cilindro(i, 0.6, 0.12, Vector3(1.4, 6.6, 0.05), cor(Color(0.34, 0.46, 0.62)), Vector3(PI / 2.0, 0, 0))
	for k in 4:
		caixa(i, Vector3(1.2, 0.06, 0.05), Vector3(1.4, 6.6, 0.13), friso, Vector3(0, 0, k * PI / 4.0))
	caixa(i, Vector3(2.2, 3.5, 0.12), Vector3(1.4, 1.75, 0.02), friso)
	caixa(i, Vector3(1.7, 3.1, 0.12), Vector3(1.4, 1.55, 0.07), cor(Color(0.36, 0.22, 0.14)))
	caixa(i, Vector3(0.04, 3.0, 0.05), Vector3(1.4, 1.5, 0.14), cor(Color(0.15, 0.1, 0.08)))
	for x in [-1.2, 4.0]:
		caixa(i, Vector3(0.9, 2.0, 0.1), Vector3(x, 3.6, 0.02), friso)
		caixa(i, Vector3(0.65, 1.7, 0.1), Vector3(x, 3.6, 0.05), cor(Color(0.34, 0.46, 0.62)))
	caixa(i, Vector3(3.4, 0.16, 1.2), Vector3(1.4, 0.06, 0.5), friso)
	# torre
	caixa(i, Vector3(3.0, 10.4, 3.0), Vector3(-3.7, 5.2, -1.4), cal)
	for y in [0.3, 6.4, 10.4]:
		caixa(i, Vector3(3.25, 0.3, 3.25), Vector3(-3.7, y, -1.4), friso)
	caixa(i, Vector3(2.4, 2.4, 2.4), Vector3(-3.7, 11.7, -1.4), cal)
	for a in 4:  # sineiras
		var d := Vector3(sin(a * PI / 2.0), 0, cos(a * PI / 2.0))
		caixa(i, Vector3(1.0, 1.6, 0.06), Vector3(-3.7, 11.6, -1.4) + d * 1.2, cor(Color(0.18, 0.18, 0.22)), Vector3(0, a * PI / 2.0, 0))
	caixa(i, Vector3(2.7, 0.22, 2.7), Vector3(-3.7, 12.95, -1.4), friso)
	cilindro(i, 1.25, 4.6, Vector3(-3.7, 15.3, -1.4), cor(Color(0.50, 0.56, 0.60)), Vector3.ZERO, 0.06)
	caixa(i, Vector3(0.08, 1.0, 0.08), Vector3(-3.7, 18.0, -1.4), cor(Color(0.25, 0.25, 0.27)))
	caixa(i, Vector3(0.5, 0.08, 0.08), Vector3(-3.7, 18.15, -1.4), cor(Color(0.25, 0.25, 0.27)))
	for lado in [[Vector3(-3.7, 8.4, 0.14), Vector3(PI / 2.0, 0, 0)], [Vector3(-2.16, 8.4, -1.4), Vector3(0, 0, PI / 2.0)], [Vector3(-5.24, 8.4, -1.4), Vector3(0, 0, PI / 2.0)]]:
		cilindro(i, 0.95, 0.08, lado[0], friso, lado[1])
		cilindro(i, 0.8, 0.12, lado[0], cor(Color(0.98, 0.97, 0.92), 1.0), lado[1])
	caixa(i, Vector3(0.07, 0.55, 0.04), Vector3(-3.84, 8.6, 0.22), cor(Color(0.1, 0.1, 0.1)), Vector3(0, 0, 0.55))
	caixa(i, Vector3(0.07, 0.42, 0.04), Vector3(-3.55, 8.52, 0.22), cor(Color(0.1, 0.1, 0.1)), Vector3(0, 0, -0.9))


func _carrinho_de_pipoca(no: Node3D, x: float, s: float) -> void:
	var c := _em(no, Vector3(x, 0.16, -s), -PI / 2.0)
	var verm := cor(Color(0.84, 0.17, 0.16))
	var creme := cor(Color(0.97, 0.93, 0.80))
	caixa(c, Vector3(1.3, 0.55, 0.75), Vector3(0, 0.7, 0), verm)
	for k in 4:
		caixa(c, Vector3(0.14, 0.5, 0.77), Vector3(-0.48 + k * 0.32, 0.7, 0), creme)
	caixa(c, Vector3(1.4, 0.06, 0.85), Vector3(0, 1.0, 0), cor(Color(0.75, 0.77, 0.8)))
	caixa(c, Vector3(1.1, 0.34, 0.6), Vector3(0, 1.2, 0), cor(Color(0.99, 0.94, 0.72)))  # pipoca
	for k in 12:
		bola(c, 0.08, Vector3(-0.44 + (k % 6) * 0.18, 1.4, -0.14 + (k / 6) * 0.28), cor(Color(1.0, 0.97, 0.84)))
	for l in [-1.0, 1.0]:
		for g in [-0.3, 0.3]:
			caixa(c, Vector3(0.04, 0.85, 0.04), Vector3(l * 0.58, 1.44, g), cor(Color(0.75, 0.77, 0.8)))
		cilindro(c, 0.3, 0.06, Vector3(l * 0.45, 0.3, 0.42), cor(Color(0.16, 0.16, 0.18)), Vector3(PI / 2.0, 0, 0))
		cilindro(c, 0.1, 0.08, Vector3(l * 0.45, 0.3, 0.43), creme, Vector3(PI / 2.0, 0, 0))
	for k in 6:
		caixa(c, Vector3(0.26, 0.12, 1.0), Vector3(-0.65 + k * 0.26, 1.92, 0), verm if k % 2 else creme)
	barreiras.append(Rect2(x - 0.5, -s - 0.75, 1.0, 1.5))
	var t := Node3D.new()
	t.position = Vector3(x - 0.52, 2.08, -s)
	t.rotation.y = -PI / 2.0
	add_child(t)
	t.add_child(letreiro("PIPOCA DA CIDA", 0.0042, Vector3(0, 0.1, 0), Color(0.99, 0.95, 0.8)))
	caixa(t, Vector3(1.4, 0.26, 0.03), Vector3(0, 0.1, -0.03), cor(Color(0.6, 0.1, 0.1), 1.0))


## Bondinho antigo que virou biblioteca.
func _bondinho(no: Node3D, onde: Vector3) -> void:
	var b := _em(no, onde, 0.12)
	var verde := cor(Color(0.16, 0.42, 0.34))
	var creme := cor(Color(0.94, 0.89, 0.74))
	var escuro := cor(Color(0.16, 0.16, 0.18))
	caixa(b, Vector3(2.2, 0.9, 6.4), Vector3(0, 1.0, 0), verde)
	caixa(b, Vector3(2.24, 0.1, 6.44), Vector3(0, 1.48, 0), creme)
	caixa(b, Vector3(1.9, 1.1, 6.2), Vector3(0, 2.05, 0), cor(Color(0.98, 0.88, 0.62), 1.0))  # luz de dentro
	caixa(b, Vector3(2.3, 0.22, 6.7), Vector3(0, 2.72, 0), creme)
	caixa(b, Vector3(1.5, 0.3, 5.6), Vector3(0, 2.95, 0), verde)
	for l in [-1.0, 1.0]:
		for k in 8:
			caixa(b, Vector3(0.08, 1.15, 0.14), Vector3(l * 1.06, 2.05, -3.1 + k * 0.886), verde)
		for k in 30:  # lombadas de livros na janela
			var alto := 0.3 + 0.12 * sin(k * 2.3)
			caixa(b, Vector3(0.06, alto, 0.13), Vector3(l * 0.97, 1.55 + alto / 2.0, -2.9 + k * 0.2), cor([Color(0.7, 0.2, 0.2), Color(0.2, 0.35, 0.6), Color(0.85, 0.65, 0.25), Color(0.3, 0.5, 0.3), Color(0.5, 0.3, 0.55)][(k * 3) % 5]))
		for z in [-2.0, 2.0]:
			cilindro(b, 0.36, 0.14, Vector3(l * 0.8, 0.36, z), escuro, Vector3(0, 0, PI / 2.0))
	for z in [-3.24, 3.24]:
		caixa(b, Vector3(1.9, 1.0, 0.05), Vector3(0, 2.05, z), cor(Color(0.34, 0.44, 0.5)))
		cilindro(b, 0.16, 0.06, Vector3(0, 1.1, z), cor(Color(1.0, 0.95, 0.75), 1.0), Vector3(PI / 2.0, 0, 0))
	for x in [-0.7, 0.7]:
		caixa(b, Vector3(0.07, 0.06, 9.0), Vector3(x, 0.02, 0), cor(Color(0.45, 0.45, 0.47)))
	barreiras.append(Rect2(onde.x - 1.5, onde.z - 3.5, 3.0, 7.0))
	var t := Node3D.new()
	t.position = onde
	t.rotation.y = 0.12
	add_child(t)
	var l1 := letreiro("BONDINHO DA LEITURA", 0.0055, Vector3(-1.13, 1.05, 0), Color(0.97, 0.9, 0.66))
	l1.rotation.y = -PI / 2.0
	t.add_child(l1)


## Cartaz grande da fundação. Ninguém repara nele. Ainda.
func _cartaz_da_fundacao(onde: Vector3) -> void:
	var p := Node3D.new()
	p.position = onde
	p.rotation.y = 0.35
	add_child(p)
	for x in [-1.2, 1.2]:
		cilindro(p, 0.06, 3.2, Vector3(x, 1.6, -0.06), cor(Color(0.25, 0.27, 0.3), 1.0))
	caixa(p, Vector3(3.0, 2.0, 0.08), Vector3(0, 2.3, 0), cor(Color(0.93, 0.94, 0.97), 1.0))
	caixa(p, Vector3(3.0, 0.52, 0.09), Vector3(0, 1.56, 0.005), cor(Color(0.13, 0.25, 0.5), 1.0))
	# um busto qualquer, de terno, com um sorriso grande demais
	caixa(p, Vector3(0.9, 0.5, 0.02), Vector3(-0.9, 2.07, 0.05), cor(Color(0.17, 0.19, 0.27), 1.0))
	caixa(p, Vector3(0.1, 0.36, 0.02), Vector3(-0.9, 2.14, 0.07), cor(Color(0.72, 0.15, 0.18), 1.0))
	for o in [[0.3, Vector3(-0.9, 2.62, 0.02), Color(0.88, 0.68, 0.55)], [0.31, Vector3(-0.9, 2.72, 0.0), Color(0.78, 0.78, 0.8)]]:
		var b := bola(p, o[0], o[1], cor(o[2], 1.0))
		b.scale = Vector3(0.85, 1.0, 0.25)
	caixa(p, Vector3(0.24, 0.07, 0.02), Vector3(-0.9, 2.5, 0.1), cor(Color.WHITE, 1.0))
	for x in [-1.0, -0.8]:
		caixa(p, Vector3(0.05, 0.04, 0.02), Vector3(x, 2.68, 0.1), cor(Color(0.1, 0.1, 0.12), 1.0))
	p.add_child(letreiro("Cuidando de\nquem cuidou\nde nós", 0.0052, Vector3(0.62, 2.45, 0.06), Color(0.13, 0.2, 0.4)))
	p.add_child(letreiro("FUNDAÇÃO NORBERTO ALBUQUERQUE", 0.0031, Vector3(0, 1.56, 0.07), Color.WHITE))
	barreiras.append(Rect2(onde.x - 1.3, onde.z - 0.4, 2.6, 0.8))


# ---------------------------------------------------------------- jardim e estufa

func _jardim(no: Node3D, rng: RandomNumberGenerator) -> void:
	_tapete(no, -44.0, 158.0, 44.0, 215.0, 0.14, "grama", 4.0)
	_tapete(no, -1.9, 148.0, 1.9, 172.0, 0.175, "largo", 3.0)
	var buxo := cor(Color(0.20, 0.38, 0.20))
	var claro := cor(Color(0.30, 0.50, 0.25))
	var flor := [cor(Color(0.90, 0.28, 0.32)), cor(Color(0.98, 0.80, 0.25)), cor(Color(0.95, 0.95, 0.92))]
	for l in [-1.0, 1.0]:
		for f in 2:  # canteiros em losango, no desenho de jardim francês
			var c := Vector3(l * 7.6, 0.16, -151.0 - f * 9.5)
			_tapete(no, c.x - 5.0, -c.z - 4.0, c.x + 5.0, -c.z + 4.0, 0.19, "grama", 4.0)
			for d in [[Vector3(0, 0, -4.0), 10.0, 0.0], [Vector3(0, 0, 4.0), 10.0, 0.0], [Vector3(-5.0, 0, 0), 8.0, PI / 2.0], [Vector3(5.0, 0, 0), 8.0, PI / 2.0]]:
				caixa(no, Vector3(d[1], 0.55, 0.4), c + d[0] + Vector3(0, 0.27, 0), buxo, Vector3(0, d[2], 0))
			for k in 4:
				var a := PI / 4.0 + k * PI / 2.0
				caixa(no, Vector3(3.7, 0.45, 0.32), c + Vector3(sin(a) * 2.5, 0.22, cos(a) * 2.0), claro, Vector3(0, atan2(1.0, 1.25) * (1.0 if k % 2 else -1.0) + PI / 2.0 * 0.0, 0))
			for k in 26:
				bola(no, 0.15, c + Vector3(rng.randf_range(-1.9, 1.9), 0.16, rng.randf_range(-1.4, 1.4)), flor[(k + f) % 3])
			if f == 0:
				barreiras.append(Rect2(c.x - 5.2, c.z - 4.2, 10.4, 8.4))
	for p in [[-26.0, 168.0], [25.0, 170.0], [-17.0, 184.0], [18.0, 186.0], [-34.0, 180.0], [34.0, 178.0], [0.0, 196.0]]:
		_araucaria(no, p[1], p[0], rng)


## Estufa de ferro branco e vidro: corpo com arcos, abóbada e três cúpulas.
func _estufa(no: Node3D, onde: Vector3) -> void:
	var e := _em(no, onde)
	var ferro := cor(Color(0.97, 0.98, 0.98))
	caixa(e, Vector3(26.0, 1.2, 12.0), Vector3(0, -0.5, 0), cor(Color(0.80, 0.78, 0.72)))
	for k in 5:
		caixa(e, Vector3(5.0, 0.2, 0.5), Vector3(0, -0.75 + k * 0.18, 7.6 - k * 0.4), cor(Color(0.86, 0.84, 0.78)))
	var vidraca := _vidraca()
	placa(e, Vector2(24.0, 4.4), Vector3(0, 2.3, 5.0), _vidros(vidraca, Vector2(12, 1)))
	for l in [-1.0, 1.0]:
		placa(e, Vector2(10.0, 4.4), Vector3(l * 12.0, 2.3, 0), _vidros(vidraca, Vector2(5, 1)), Vector3(0, l * PI / 2.0, 0))
	for k in 13:
		cilindro(e, 0.12, 4.4, Vector3(-12.0 + k * 2.0, 2.3, 5.05), ferro)
	for y in [0.2, 4.5]:
		caixa(e, Vector3(24.4, 0.26, 10.4), Vector3(0, y, 0), ferro)
	_abobada(e, Vector3(0, 4.6, 0), 23.0, 4.9, 3.6, _vidros(vidraca, Vector2(14, 3)))
	for k in 12:
		_arco(e, Vector3(-11.5 + k * 2.09, 4.6, 0), 4.95, 3.65, ferro)
	placa(e, Vector2(13.0, 2.4), Vector3(0, 8.6, 2.6), _vidros(vidraca, Vector2(8, 1)))
	caixa(e, Vector3(13.2, 0.2, 5.4), Vector3(0, 9.8, 0), ferro)
	for k in 3:
		var x := (k - 1) * 4.3
		_abobada(e, Vector3(x, 9.9, 0), 0.0, 2.1, 2.1, _vidros(vidraca, Vector2(5, 2)))
		for g in 3:
			var a := _em(e, Vector3(x, 9.9, 0), g * PI / 3.0)
			_arco(a, Vector3.ZERO, 2.13, 2.13, ferro)
		cilindro(e, 0.05, 0.8, Vector3(x, 12.3, 0), ferro)
	caixa(e, Vector3(2.6, 3.4, 0.5), Vector3(0, 1.8, 5.1), ferro)
	caixa(e, Vector3(1.9, 2.8, 0.55), Vector3(0, 1.5, 5.12), cor(Color(0.22, 0.34, 0.28)))


func _vidraca() -> ImageTexture:
	var im := Image.create(32, 48, false, Image.FORMAT_RGB8)
	for y in 48:
		for x in 32:
			var c := Color(0.66, 0.80, 0.82).lerp(Color(0.44, 0.62, 0.56), y / 48.0)
			if (x * 5 + y * 3) % 37 < 9 and y > 20:
				c = c.lerp(Color(0.24, 0.44, 0.26), 0.5)  # plantas lá dentro
			if x % 16 == 0 or y % 12 == 0:
				c = Color(0.96, 0.98, 0.98)
			im.set_pixel(x, y, c)
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


func _vidros(tex: ImageTexture, vezes: Vector2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	m.uv1_scale = Vector3(vezes.x, vezes.y, 1)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	return m


## Meia-cana de vidro; com comprimento zero, vira cúpula.
func _abobada(pai: Node3D, onde: Vector3, comp: float, raio: float, alto: float, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 12
	var voltas := 1 if comp > 0.0 else 16
	for i in n:
		for j in voltas:
			for v in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = PI * (i + v[0]) / n if comp > 0.0 else PI / 2.0 * (i + v[0]) / n
				var p := Vector3((v[1] - 0.5) * comp, sin(a) * alto, cos(a) * raio)
				if comp == 0.0:
					var g: float = TAU * (j + v[1]) / voltas
					p = Vector3(sin(g) * cos(a) * raio, sin(a) * alto, cos(g) * cos(a) * raio)
				st.set_uv(Vector2((j + v[1]) / float(voltas), (i + v[0]) / float(n)))
				st.set_normal(p.normalized())
				st.add_vertex(p)
	_peca(pai, st.commit(), onde, mat, Vector3.ZERO)


func _arco(pai: Node3D, onde: Vector3, raio: float, alto: float, mat: Material) -> void:
	for i in 10:
		var a0 := PI * i / 10.0
		var a1 := PI * (i + 1) / 10.0
		var p0 := Vector3(0, sin(a0) * alto, cos(a0) * raio)
		var p1 := Vector3(0, sin(a1) * alto, cos(a1) * raio)
		caixa(pai, Vector3(0.14, 0.14, snappedf(p0.distance_to(p1) + 0.06, 0.1)), onde + (p0 + p1) / 2.0, mat, Vector3(-atan2(p1.y - p0.y, p1.z - p0.z), 0, 0))


# ---------------------------------------------------------------- interiores

## Sala de paredes pintadas: lambri, faixa e parede lisa, com o piso em ladrilho.
## sujo (0 a 1): mofo, escorrido e reboco caído, para os lugares abandonados.
func _comodo(larg: float, alto: float, parede: Color, lambri: Color, chao: Array, sujo := 0.0) -> Node3D:
	var no := Node3D.new()
	add_child(no)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(larg * 10.0)
	var ruido := FastNoiseLite.new()
	ruido.seed = rng.seed
	ruido.frequency = 0.022
	var px := 64 if sujo == 0.0 else 320
	var im := Image.create(px, 96, false, Image.FORMAT_RGB8)
	for y in 96:
		for x in px:
			var c := parede * (1.0 - 0.10 * y / 96.0) * rng.randf_range(0.985, 1.015)
			if y > 62:
				c = lambri * (0.86 if x % 16 < 1 else 1.0) * rng.randf_range(0.97, 1.02)
			if y in [60, 61, 62]:
				c = lambri.lightened(0.25)
			if y > 90:
				c = lambri.darkened(0.4)
			if sujo > 0.0:
				var mofo := smoothstep(0.1, 0.6, ruido.get_noise_2d(x, y * 1.6)) * sujo
				var escorre := smoothstep(0.25, 0.7, ruido.get_noise_2d(x * 3.0, 500.0 + y * 0.12)) * sujo * smoothstep(96.0, 10.0, y)
				c = c.lerp(Color(0.27, 0.27, 0.21), clampf(mofo * 0.62 + escorre * 0.4, 0.0, 0.8))
				var falha := ruido.get_noise_2d(900.0 + x * 1.5, y * 1.5) + 0.035 * sin(x * 1.9) * sin(y * 1.3)
				if falha > 0.62 - 0.27 * sujo:
					var junta := y % 7 == 0 or (x + (4 if (y / 7) % 2 else 0)) % 14 == 0
					c = Color(0.55, 0.52, 0.46) if junta else Color(0.58, 0.33, 0.24) * rng.randf_range(0.85, 1.1)
				elif falha > 0.585 - 0.27 * sujo:
					c = Color(0.74, 0.71, 0.63)  # beirada do reboco
			im.set_pixel(x, y, Color(c, 1.0))
	var tex := ImageTexture.create_from_image(im)
	placa(no, Vector2(larg, alto), Vector3(0, alto / 2.0, 0), _papel(tex, Color.WHITE, Vector2(larg / (px / 32.0), 1)))
	for l in [-1.0, 1.0]:
		placa(no, Vector2(8.0, alto), Vector3(l * larg / 2.0, alto / 2.0, 4.0), _papel(tex, Color(0.8, 0.8, 0.84), Vector2(256.0 / px, 1)), Vector3(0, -l * PI / 2.0, 0))
	# atrás da câmera: só aparece nas conversas filmadas de lado
	placa(no, Vector2(larg, alto), Vector3(0, alto / 2.0, 8.0), _papel(tex, Color(0.72, 0.72, 0.76), Vector2(larg / (px / 32.0), 1)), Vector3(0, PI, 0))
	placa(no, Vector2(larg, 8.0), Vector3(0, alto, 4.0), cor((parede * 0.62) as Color, 1.0), Vector3(PI / 2.0, 0, 0))
	var p := Image.create(32, 32, false, Image.FORMAT_RGB8)
	for y in 32:
		for x in 32:
			var q: Color = chao[0] if chao.size() < 3 else chao[((x / 16) + (y / 16)) % 2]
			if str(chao[-1]) == "tabua":
				q = (chao[0] as Color) * (0.9 + 0.12 * ((x / 8) % 3)) * (0.75 if x % 8 == 0 else 1.0)
			elif x % 16 == 0 or y % 16 == 0:
				q = q.darkened(0.16)
			p.set_pixel(x, y, Color(q * rng.randf_range(0.96, 1.03), 1.0))
	placa(no, Vector2(larg, 8.0), Vector3(0, 0, 4.0), _papel(ImageTexture.create_from_image(p), Color.WHITE, Vector2(larg / 2.0, 4)), Vector3(-PI / 2.0, 0, 0))
	return no


## Porta de saída e janela com a neblina lá fora.
func _vao(no: Node3D, fixo: Node3D, x: float, larg: float, y0: float, y1: float, moldura: Color) -> void:
	placa(no, Vector2(larg, y1 - y0), Vector3(x, (y0 + y1) / 2.0, 0.03), cor(Color(0.80, 0.85, 0.90), 1.0))
	var m := cor(moldura)
	for l in [-1.0, 1.0]:
		caixa(fixo, Vector3(0.1, y1 - y0 + 0.1, 0.12), Vector3(x + l * larg / 2.0, (y0 + y1) / 2.0, 0.06), m)
	caixa(fixo, Vector3(larg + 0.2, 0.12, 0.14), Vector3(x, y1, 0.07), m)
	if y0 > 0.1:
		caixa(fixo, Vector3(larg + 0.3, 0.1, 0.24), Vector3(x, y0, 0.1), m)
		caixa(fixo, Vector3(0.05, y1 - y0, 0.06), Vector3(x, (y0 + y1) / 2.0, 0.06), m)
		caixa(fixo, Vector3(larg, 0.05, 0.06), Vector3(x, (y0 + y1) / 2.0, 0.06), m)
	placa(no, Vector2(larg * 1.9, 3.4), Vector3(x, 0.03, 1.7), super.halo(Color(0.85, 0.92, 1.0, 0.16)), Vector3(-PI / 2.0, 0, 0))


func _fechar_comodo(no: Node3D, fixo: Node3D) -> Node3D:
	no.add_child(fundir(fixo))
	fixo.free()
	return no


func _cadeira(f: Node3D, onde: Vector3, giro: float, c: Color) -> void:
	var n := _em(f, onde, giro)
	caixa(n, Vector3(0.48, 0.07, 0.48), Vector3(0, 0.45, 0), cor(c))
	caixa(n, Vector3(0.48, 0.5, 0.06), Vector3(0, 0.76, -0.22), cor(c))
	for x in [-0.2, 0.2]:
		for z in [-0.2, 0.2]:
			caixa(n, Vector3(0.04, 0.43, 0.04), Vector3(x, 0.21, z), cor(Color(0.25, 0.25, 0.28)))


func _mesa(f: Node3D, onde: Vector3, tam: Vector3, c: Color) -> void:
	caixa(f, Vector3(tam.x, 0.06, tam.z), onde + Vector3(0, tam.y, 0), cor(c))
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.06, tam.y, tam.z - 0.08), onde + Vector3(l * (tam.x / 2.0 - 0.06), tam.y / 2.0, 0), cor(c.darkened(0.2)))
	caixa(f, Vector3(tam.x - 0.15, tam.y * 0.6, 0.04), onde + Vector3(0, tam.y * 0.66, -tam.z / 2.0 + 0.06), cor(c.darkened(0.12)))


func _computador(f: Node3D, onde: Vector3, tela: Color) -> void:
	caixa(f, Vector3(0.52, 0.34, 0.04), onde + Vector3(0, 0.34, 0), cor(Color(0.12, 0.13, 0.15)))
	caixa(f, Vector3(0.47, 0.29, 0.02), onde + Vector3(0, 0.34, 0.025), cor(tela, 1.0))
	caixa(f, Vector3(0.05, 0.2, 0.05), onde + Vector3(0, 0.1, -0.02), cor(Color(0.2, 0.2, 0.22)))
	caixa(f, Vector3(0.24, 0.02, 0.16), onde + Vector3(0, 0.01, 0), cor(Color(0.2, 0.2, 0.22)))
	caixa(f, Vector3(0.42, 0.02, 0.14), onde + Vector3(0, 0.01, 0.22), cor(Color(0.25, 0.26, 0.28)))


func _planta(f: Node3D, onde: Vector3) -> void:
	cilindro(f, 0.17, 0.36, onde + Vector3(0, 0.18, 0), cor(Color(0.66, 0.38, 0.26)), Vector3.ZERO, 0.22)
	for k in 9:
		var a := k * 2.4
		caixa(f, Vector3(0.1, 0.75, 0.02), onde + Vector3(sin(a) * 0.16, 0.72, cos(a) * 0.16), cor(Color(0.22, 0.46 + 0.03 * (k % 3), 0.24)), Vector3(cos(a) * 0.45, a, -sin(a) * 0.45))


## O saguão do Banco Aurora.
func banco(lista: Array) -> Node3D:
	var no := _comodo(13.0, 4.6, Color(0.90, 0.86, 0.74), Color(0.34, 0.50, 0.44), [Color(0.88, 0.86, 0.80), Color(0.62, 0.62, 0.60), 0])
	var f := Node3D.new()
	_vao(no, f, 5.2, 1.5, 0.0, 2.6, Color(0.42, 0.28, 0.14))
	var bronze := Color(0.74, 0.58, 0.28)
	# porta do cofre, redonda
	cilindro(f, 1.15, 0.2, Vector3(-4.9, 1.45, 0.1), cor(Color(0.60, 0.63, 0.67)), Vector3(PI / 2.0, 0, 0))
	cilindro(f, 0.95, 0.3, Vector3(-4.9, 1.45, 0.12), cor(Color(0.74, 0.77, 0.80)), Vector3(PI / 2.0, 0, 0))
	for k in 12:
		bola(f, 0.06, Vector3(-4.9 + sin(k * TAU / 12.0) * 1.04, 1.45 + cos(k * TAU / 12.0) * 1.04, 0.22), cor(bronze))
	cilindro(f, 0.34, 0.1, Vector3(-4.9, 1.45, 0.32), cor(bronze), Vector3(PI / 2.0, 0, 0))
	for k in 3:
		caixa(f, Vector3(0.9, 0.06, 0.06), Vector3(-4.9, 1.45, 0.4), cor(bronze), Vector3(0, 0, k * PI / 3.0 + 0.2))
	# guichês com vidro
	caixa(f, Vector3(4.4, 1.05, 0.6), Vector3(-1.2, 0.52, 0.95), cor(Color(0.48, 0.32, 0.20)))
	caixa(f, Vector3(4.6, 0.08, 0.75), Vector3(-1.2, 1.08, 0.97), cor(Color(0.86, 0.84, 0.78)))
	for x in [-3.3, -1.9, -0.5, 0.9]:
		caixa(f, Vector3(0.07, 1.1, 0.07), Vector3(x, 1.65, 0.95), cor(bronze))
	caixa(f, Vector3(4.3, 0.07, 0.07), Vector3(-1.2, 2.2, 0.95), cor(bronze))
	for x in [-2.6, -1.2, 0.2]:
		_computador(f, Vector3(x, 1.12, 0.78), Color(0.55, 0.78, 0.72))
	lista.append(Rect2(-3.5, 0.0, 4.7, 1.35))
	# mesa do gerente
	_mesa(f, Vector3(3.0, 0, 1.75), Vector3(1.7, 0.74, 0.8), Color(0.42, 0.26, 0.16))
	_computador(f, Vector3(3.5, 0.78, 1.65), Color(0.60, 0.80, 0.90))
	caixa(f, Vector3(0.34, 0.1, 0.06), Vector3(2.75, 0.83, 2.08), cor(bronze))
	lista.append(Rect2(2.1, 1.3, 1.8, 0.85))
	# fila: pedestais e corda
	for x in [-3.0, -1.4, 0.2]:
		cilindro(f, 0.14, 0.04, Vector3(x, 0.02, 2.3), cor(bronze))
		cilindro(f, 0.025, 0.95, Vector3(x, 0.48, 2.3), cor(bronze))
		bola(f, 0.05, Vector3(x, 0.98, 2.3), cor(bronze))
		lista.append(Rect2(x - 0.08, 2.22, 0.16, 0.16))
	for x in [-2.2, -0.6]:
		for k in 6:
			var t := (k + 0.5) / 6.0
			caixa(f, Vector3(0.28, 0.04, 0.04), Vector3(x - 0.8 + 1.6 * t, 0.9 - 0.22 * sin(PI * t), 2.3), cor(Color(0.62, 0.12, 0.16)), Vector3(0, 0, -0.42 * cos(PI * t)))
	# caixas eletrônicos
	for x in [-6.0]:
		caixa(f, Vector3(0.75, 1.75, 0.6), Vector3(x, 0.87, 2.0), cor(Color(0.20, 0.42, 0.36)))
		caixa(f, Vector3(0.02, 0.4, 0.42), Vector3(x + 0.385, 1.3, 2.0), cor(Color(0.55, 0.85, 0.95), 1.0))
		caixa(f, Vector3(0.1, 0.06, 0.4), Vector3(x + 0.4, 0.98, 2.0), cor(Color(0.7, 0.72, 0.74)))
		lista.append(Rect2(x - 0.4, 1.6, 0.85, 0.8))
	# cadeiras de espera: a Dona Lourdes fica na primeira
	for z in [2.55, 3.35]:
		_cadeira(f, Vector3(5.9, 0, z), -PI / 2.0, Color(0.62, 0.20, 0.20))
	lista.append(Rect2(5.65, 2.3, 0.6, 1.3))
	_planta(f, Vector3(1.75, 0, 0.55))
	_planta(f, Vector3(-6.1, 0, 0.5))
	lista.append(Rect2(1.5, 0.3, 0.5, 0.5))
	caixa(f, Vector3(1.0, 1.25, 0.05), Vector3(3.3, 1.9, 0.04), cor(Color(0.36, 0.24, 0.14)))  # mural
	caixa(f, Vector3(0.88, 1.12, 0.05), Vector3(3.3, 1.9, 0.06), cor(Color(0.80, 0.66, 0.46)))
	cilindro(f, 0.34, 0.08, Vector3(1.6, 3.2, 0.06), cor(Color(0.95, 0.94, 0.88), 1.0), Vector3(PI / 2.0, 0, 0))
	caixa(f, Vector3(4.4, 0.55, 0.08), Vector3(-1.2, 3.2, 0.06), cor(Color(0.10, 0.34, 0.28)))
	no.add_child(letreiro("BANCO AURORA", 0.0072, Vector3(-1.2, 3.2, 0.12), Color(0.98, 0.9, 0.62)))
	no.add_child(letreiro("GERÊNCIA", 0.0022, Vector3(2.75, 0.83, 2.12), Color(0.2, 0.12, 0.05)))
	luzes_da_sala["banco"] = [[Vector3(0, 3.4, 3.0), Color(1.0, 0.95, 0.8) * 0.5]]
	return _fechar_comodo(no, f)


## O quarto alugado do Jéferson.
func pensao(lista: Array) -> Node3D:
	var no := _comodo(8.4, 3.6, Color(0.72, 0.78, 0.70), Color(0.52, 0.56, 0.48), [Color(0.50, 0.36, 0.24), "tabua"])
	var f := Node3D.new()
	_vao(no, f, -3.3, 1.1, 0.0, 2.3, Color(0.44, 0.30, 0.20))
	_vao(no, f, 0.5, 1.4, 1.2, 2.4, Color(0.80, 0.76, 0.66))
	# cama
	caixa(f, Vector3(2.1, 0.3, 1.0), Vector3(2.7, 0.25, 0.75), cor(Color(0.44, 0.30, 0.20)))
	caixa(f, Vector3(2.05, 0.18, 0.95), Vector3(2.7, 0.45, 0.76), cor(Color(0.88, 0.88, 0.86)))
	caixa(f, Vector3(1.4, 0.06, 1.0), Vector3(2.35, 0.56, 0.78), cor(Color(0.30, 0.42, 0.58)))
	caixa(f, Vector3(0.45, 0.14, 0.7), Vector3(3.45, 0.6, 0.72), cor(Color(0.95, 0.95, 0.92)))
	caixa(f, Vector3(0.1, 0.9, 1.0), Vector3(3.8, 0.45, 0.75), cor(Color(0.44, 0.30, 0.20)))
	lista.append(Rect2(1.6, 0.0, 2.4, 1.3))
	# mesinha com fogareiro, e o celular em cima
	_mesa(f, Vector3(-0.6, 0, 0.5), Vector3(1.2, 0.74, 0.6), Color(0.62, 0.46, 0.28))
	caixa(f, Vector3(0.45, 0.08, 0.32), Vector3(-0.95, 0.82, 0.45), cor(Color(0.8, 0.82, 0.84)))
	cilindro(f, 0.12, 0.16, Vector3(-0.95, 0.94, 0.45), cor(Color(0.72, 0.28, 0.22)))
	lista.append(Rect2(-1.25, 0.0, 1.3, 0.85))
	_cadeira(f, Vector3(0.6, 0, 1.0), 0.5, Color(0.70, 0.55, 0.34))
	lista.append(Rect2(0.38, 0.78, 0.45, 0.45))
	# bolsa de entrega e bicicleta encostada
	caixa(f, Vector3(0.62, 0.62, 0.55), Vector3(-2.15, 0.33, 0.55), cor(Color(0.90, 0.36, 0.14)))
	caixa(f, Vector3(0.64, 0.05, 0.57), Vector3(-2.15, 0.52, 0.55), cor(Color(0.95, 0.9, 0.84)))
	lista.append(Rect2(-2.5, 0.0, 0.7, 0.9))
	for x in [-3.0, -1.95]:
		for k in 14:  # rodas
			var a := TAU * k / 14.0
			caixa(f, Vector3(0.16, 0.035, 0.035), Vector3(x + cos(a) * 0.33, 0.35 + sin(a) * 0.33, 3.9), cor(Color(0.14, 0.14, 0.15)), Vector3(0, 0, a + PI / 2.0))
	for t in [[Vector3(-3.0, 0.35, 3.9), Vector3(-2.75, 0.85, 3.9)], [Vector3(-2.75, 0.85, 3.9), Vector3(-2.15, 0.85, 3.9)], [Vector3(-2.15, 0.85, 3.9), Vector3(-2.5, 0.35, 3.9)], [Vector3(-2.5, 0.35, 3.9), Vector3(-2.75, 0.85, 3.9)], [Vector3(-2.5, 0.35, 3.9), Vector3(-3.0, 0.35, 3.9)], [Vector3(-1.95, 0.35, 3.9), Vector3(-2.15, 1.02, 3.9)]]:
		var d: Vector3 = t[1] - t[0]
		caixa(f, Vector3(snappedf(d.length(), 0.01), 0.045, 0.045), (t[0] + t[1]) / 2.0, cor(Color(0.16, 0.44, 0.62)), Vector3(0, 0, atan2(d.y, d.x)))
	lista.append(Rect2(-3.4, 3.75, 1.85, 0.3))
	# varal de roupa, cartaz de time inventado e lâmpada
	caixa(f, Vector3(2.4, 0.015, 0.015), Vector3(2.6, 2.5, 0.35), cor(Color(0.3, 0.3, 0.3)))
	for k in 3:
		caixa(f, Vector3(0.5, 0.62, 0.03), Vector3(1.9 + k * 0.68, 2.18, 0.35), cor([Color(0.78, 0.22, 0.20), Color(0.92, 0.90, 0.85), Color(0.28, 0.34, 0.44)][k]))
	caixa(f, Vector3(0.62, 0.84, 0.02), Vector3(-1.7, 2.0, 0.03), cor(Color(0.94, 0.90, 0.80)))
	caixa(f, Vector3(0.5, 0.36, 0.03), Vector3(-1.7, 2.14, 0.035), cor(Color(0.20, 0.46, 0.34)))
	caixa(f, Vector3(1.8, 0.02, 1.4), Vector3(0.4, 0.012, 2.3), cor(Color(0.60, 0.30, 0.26)))
	luzes_da_sala["pensao"] = [[Vector3(0.5, 2.2, 1.6), Color(0.85, 0.92, 1.0) * 0.5]]
	return _fechar_comodo(no, f)


## Sala 12: trinta empresas, uma porta, ninguém dentro.
func escritorio(lista: Array) -> Node3D:
	var no := _comodo(10.5, 3.6, Color(0.76, 0.78, 0.76), Color(0.56, 0.58, 0.58), [Color(0.44, 0.47, 0.50), Color(0.40, 0.43, 0.46), 0])
	var f := Node3D.new()
	_vao(no, f, -4.3, 1.2, 0.0, 2.3, Color(0.35, 0.36, 0.38))
	# fileira de telefones
	for k in 3:
		var x := -2.3 + k * 1.75
		_mesa(f, Vector3(x, 0, 0.75), Vector3(1.5, 0.74, 0.65), Color(0.80, 0.78, 0.72))
		caixa(f, Vector3(0.05, 0.5, 0.7), Vector3(x + 0.8, 1.0, 0.72), cor(Color(0.42, 0.50, 0.58)))
		caixa(f, Vector3(0.24, 0.07, 0.22), Vector3(x + 0.35, 0.81, 0.8), cor(Color(0.16, 0.16, 0.18)))
		caixa(f, Vector3(0.26, 0.05, 0.07), Vector3(x + 0.35, 0.87, 0.74), cor(Color(0.22, 0.22, 0.25)))
		_cadeira(f, Vector3(x, 0, 1.45), PI + 0.3 * (k - 1), Color(0.24, 0.26, 0.32))
		if k != 1:
			_computador(f, Vector3(x - 0.25, 0.77, 0.66), Color(0.10, 0.12, 0.16))
		lista.append(Rect2(x - 0.8, 0.0, 1.6, 1.1))
		lista.append(Rect2(x - 0.2, 1.25, 0.4, 0.4))
	# quadro de metas
	caixa(f, Vector3(2.9, 1.3, 0.05), Vector3(0.2, 2.25, 0.04), cor(Color(0.60, 0.62, 0.64)))
	caixa(f, Vector3(2.75, 1.16, 0.05), Vector3(0.2, 2.25, 0.055), cor(Color(0.97, 0.97, 0.96), 1.0))
	no.add_child(letreiro("META DO DIA: 200 LIGAÇÕES", 0.0040, Vector3(0.2, 2.6, 0.1), Color(0.75, 0.12, 0.14)))
	no.add_child(letreiro("quem desliga perde a vez\nquem chora liga de novo", 0.0034, Vector3(0.2, 2.2, 0.1), Color(0.14, 0.24, 0.55)))
	# arquivo, gaveta aberta com o recibo, trituradora e caixas
	caixa(f, Vector3(0.65, 1.4, 0.6), Vector3(3.3, 0.7, 0.45), cor(Color(0.46, 0.50, 0.50)))
	for k in 3:
		caixa(f, Vector3(0.57, 0.38, 0.04), Vector3(3.3, 0.28 + k * 0.45, 0.76), cor(Color(0.54, 0.58, 0.58)))
		caixa(f, Vector3(0.18, 0.04, 0.05), Vector3(3.3, 0.34 + k * 0.45, 0.79), cor(Color(0.85, 0.85, 0.85)))
	caixa(f, Vector3(0.55, 0.06, 0.42), Vector3(3.3, 1.02, 0.96), cor(Color(0.40, 0.44, 0.44)))
	lista.append(Rect2(2.95, 0.0, 0.7, 1.2))
	caixa(f, Vector3(0.42, 0.55, 0.32), Vector3(4.5, 0.28, 0.5), cor(Color(0.18, 0.19, 0.22)))
	caixa(f, Vector3(0.46, 0.1, 0.36), Vector3(4.5, 0.6, 0.5), cor(Color(0.30, 0.31, 0.35)))
	for k in 22:
		caixa(f, Vector3(0.02, 0.004, 0.2), Vector3(4.15 + fmod(k * 0.37, 0.7), 0.01 + (k % 3) * 0.008, 0.8 + fmod(k * 0.23, 0.5)), cor(Color(0.95, 0.95, 0.92)), Vector3(0, k * 1.1, 0))
	lista.append(Rect2(4.25, 0.0, 0.5, 0.75))
	for c in [[Vector3(4.4, 0.25, 3.3), 0.3], [Vector3(4.3, 0.72, 3.25), 0.7], [Vector3(-4.6, 0.25, 3.5), 0.1]]:
		caixa(f, Vector3(0.62, 0.46, 0.5), c[0], cor(Color(0.72, 0.55, 0.36)), Vector3(0, c[1], 0))
		caixa(f, Vector3(0.63, 0.02, 0.1), c[0] + Vector3(0, 0.235, 0), cor(Color(0.85, 0.78, 0.6)), Vector3(0, c[1], 0))
	lista.append(Rect2(4.0, 2.95, 0.9, 0.7))
	lista.append(Rect2(-4.95, 3.2, 0.7, 0.6))
	for x in [-2.4, 1.6]:  # lâmpada fria no teto
		placa(no, Vector2(4.6, 3.4), Vector3(x, 0.03, 2.4), super.halo(Color(0.8, 0.95, 0.95, 0.12)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["escritorio"] = [[Vector3(0, 2.9, 2.6), Color(0.8, 0.95, 0.95) * 0.45]]
	return _fechar_comodo(no, f)
