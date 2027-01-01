class_name Centro3D
extends Calcadao3D
## A Rua do Comércio Velho, da Fase 3, com o sol baixo: a lan house do Beto, o
## Edifício Imperial caindo aos pedaços, o café da Dona Cida e a porta do
## escritório do detetive. Também monta o saguão, a central de telemarketing e o
## escritório. O que pisca ou se mexe fica fora da fusão, nas listas do começo.

const ACABA := 127.5
const PREDIO := 107.2             # o meio do prédio velho
const MESA_DO_CAFE := Vector3(-2.7, 0, -109.4)
const POSTE_DA_PIPA := Vector2(-5.1, 96.5)

var pipa: Node3D
var leds: Array = []              # luzinhas dos robôs, em grupos: [malha, fase]
var lampadas: Array = []          # [halo, fase]: luz fria com mau contato
var rato: Node3D
var louro: Node3D
var sinais: Array = []            # luz dos telefones tocando
var noite_la_fora: Node3D
var dia_la_fora: Node3D
var luz_do_radinho: MeshInstance3D
var tela_do_pc: MeshInstance3D
var lan := Vector3.ZERO           # o computador da lan house
var _quente := false


func _init() -> void:
	super()
	tom_atlas = Color(1.95, 1.55, 1.25)
	cor_parede = Color(0.50, 0.40, 0.38)
	halo_cheio = true


func altura(p: Vector3) -> float:
	return 0.16 if absf(p.x) > MEIA_PISTA else 0.0


func limitar(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -7.3, 7.3), p.y, clampf(p.z, -ACABA, -(INICIO + 0.4)))


func parede_em(_p: Vector3) -> float:
	return 7.25


## Na rua, tudo puxa para o dourado do fim da tarde.
func cor(c: Color, brilho := 0.0) -> StandardMaterial3D:
	return super(Color(minf(c.r * 1.10, 1.0), c.g * 0.93, c.b * 0.80, c.a) if _quente and brilho == 0.0 else c, brilho)


func construir() -> void:
	_quente = true
	halo_cheio = false
	var no := Node3D.new()
	add_child(no)
	_montar_tudo(no)
	_quarteiroes[1] = fundir(no)
	add_child(_quarteiroes[1])
	no.free()
	_quente = false
	halo_cheio = true
	_ceu()


func piscar(t: float, dentro: bool) -> void:
	if not dentro and pipa:
		pipa.rotation = Vector3(0.25 * sin(t * 1.3), 0.35 + 0.3 * sin(t * 0.8), 0.5 + 0.16 * sin(t * 2.1))


## O que se mexe dentro das salas.
func animar(lugar: String, t: float, ligados := true) -> void:
	match lugar:
		"central":
			for l in leds:
				l[0].visible = ligados and sin(t * (3.0 + fmod(l[1] * 1.7, 5.0)) + l[1] * 2.4) > -0.2
			var k := fmod(t, 17.0)  # o estagiário de rabo passa correndo
			rato.visible = k < 2.6
			rato.position = Vector3(8.8 - k * 6.6, 0.0, 0.32 + 0.05 * sin(t * 20.0))
			rato.position.y = 0.012 * absf(sin(t * 32.0))
		"saguao":
			louro.rotation = Vector3(0.1 * sin(t * 2.2), 0.5 + 0.5 * sin(t * 0.7), 0.06 * sin(t * 3.1))
		"gabinete":
			luz_do_radinho.scale = Vector3.ONE * (0.85 + 0.15 * sin(t * 3.0))
			tela_do_pc.visible = fmod(t, 7.0) > 0.12
	for l in lampadas:
		var mau := sin(t * 21.0 + l[1]) * sin(t * 6.3 + l[1] * 2.0) + sin(t * 2.3 + l[1]) * 0.7
		l[0].visible = mau > -0.85


# ---------------------------------------------------------------- a rua

func _ceu() -> void:
	var im := Image.create(128, 96, false, Image.FORMAT_RGB8)
	var nuvens := FastNoiseLite.new()
	nuvens.seed = 8
	nuvens.frequency = 0.03
	for y in 96:
		var k := y / 95.0
		var c := Color(0.50, 0.55, 0.74).lerp(Color(0.98, 0.72, 0.52), smoothstep(0.1, 0.7, k)).lerp(Color(1.0, 0.86, 0.60), smoothstep(0.7, 1.0, k))
		for x in 128:
			var n := smoothstep(0.05, 0.5, nuvens.get_noise_2d(x * 0.8, y * 3.2)) * smoothstep(1.0, 0.5, k)
			im.set_pixel(x, y, c.lerp(Color(1.0, 0.80, 0.70), n * 0.55))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.disable_fog = true
	placa(self, Vector2(300, 90), Vector3(0, 36, -205), m)
	placa(self, Vector2(300, 90), Vector3(0, 36, -14), m, Vector3(0, PI, 0))
	placa(self, Vector2(70, 50), Vector3(3, 9, -200), halo(Color(1.0, 0.8, 0.5, 1.0)))


func _montar_tudo(no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	for i in 3:
		_chao(no, 56.0 + i * 28.0, 84.0 + i * 28.0, 999.0)
	var s := INICIO - 8.5
	var meios := {}
	for nome in ["tijolo", "celular", "cortico", "popular", "mercearia", "tijolo"]:
		var antes := s
		s = _casa_de(no, nome, s, -1.0, rng)
		meios["e_" + nome] = (antes + s) / 2.0
	s = INICIO - 8.5
	for nome in ["farmacia", "cortico", "ramen"]:
		var antes := s
		s = _casa_de(no, nome, s, 1.0, rng)
		meios["d_" + nome] = (antes + s) / 2.0
	_predio_velho(no, rng)
	s = PREDIO + 7.15
	for nome in ["bar", "farmacia"]:
		s = _casa_de(no, nome, s, 1.0, rng)
	portas["gabinete"] = Vector3(7.2, 0, -meios["d_cortico"])
	_placa_de_porta(portas["gabinete"], "DETETIVE · 2º ANDAR", Color(0.16, 0.12, 0.10), Color(0.96, 0.82, 0.48), 0.0056, 2.9)
	_lan_house(no, meios["e_celular"])
	# postes de concreto com fio de sobra
	var postes := [[POSTE_DA_PIPA.x, POSTE_DA_PIPA.y], [5.1, 99.0], [-5.1, 119.5], [5.1, 118.0]]
	for p in postes:
		_poste_velho(no, p[0], p[1])
	for l in [[-5.1, [70.0, 96.5, 119.5, 146.0]], [5.1, [74.0, 99.0, 118.0, 143.0]]]:
		for i in 3:
			for k in 5:
				var a := Vector3(l[0] + (k - 2) * 0.28, 6.9 - 0.14 * (k % 3), -l[1][i])
				var b := Vector3(l[0] + (k - 2) * 0.28, 6.9 - 0.14 * (k % 3), -l[1][i + 1])
				_fio(no, a, b, 0.7 + 0.22 * k)
	for p in [[Vector3(5.1, 6.6, -99.0), Vector3(7.5, 8.9, -103.0)], [Vector3(5.1, 6.5, -99.0), Vector3(7.5, 8.6, -105.4)], [Vector3(5.1, 6.4, -99.0), Vector3(7.5, 5.4, -102.0)], [Vector3(5.1, 6.6, -118.0), Vector3(7.5, 8.8, -111.0)], [Vector3(5.1, 6.4, -118.0), Vector3(7.5, 8.5, -108.6)], [Vector3(5.1, 6.7, -99.0), Vector3(-5.1, 6.8, -96.5)], [Vector3(-5.1, 6.5, -119.5), Vector3(5.1, 6.7, -118.0)]]:
		_fio(no, p[0], p[1], 0.55)
	_entulho(no, rng)
	_cafe_da_cida(no, rng)
	_pipa_no_fio(no)
	for st in [INICIO - 3.0, ACABA + 2.0]:
		for x in [-3.6, -1.2, 1.2, 3.6]:
			var cav := Veiculos3D.cavalete(self)
			cav.transform = quadro(st, x)
			no.add_child(cav)
	for i in 7:
		var h := rng.randf_range(20.0, 40.0)
		var torre := caixa(no, Vector3(12, 46, 12), Vector3([-46.0, -25.0, -12.0, 9.0, 24.0, 41.0, -60.0][i], h - 24.0, -160.0 - 8.0 * (i % 3)), cor([Color(0.52, 0.42, 0.46), Color(0.60, 0.48, 0.48), Color(0.46, 0.39, 0.46)][i % 3]))
		torre.rotation.y = i * 0.4


func _casa_de(no: Node3D, nome: String, s: float, lado: float, rng: RandomNumberGenerator) -> float:
	var p: Array = Perseguicao.PREDIOS.filter(func(q): return q[0] == nome)[0]
	if nome in ["celular", "ramen", "bar"]:
		p = [p[0], p[1]]  # com outra placa, ou sem nenhuma
	_predio(no, p, s + _largura(p) / 2.0, _de_frente(s + _largura(p) / 2.0, lado), rng)
	return s + _largura(p) + 0.15


func _placa_de_porta(onde: Vector3, texto: String, fundo: Color, letra: Color, tam: float, y: float) -> void:
	var n := Node3D.new()
	n.position = Vector3(onde.x + signf(onde.x) * 0.32, y, onde.z)
	n.rotation.y = -signf(onde.x) * PI / 2.0
	add_child(n)
	caixa(n, Vector3(snappedf(texto.length() * tam * 27.0 + 0.3, 0.1), 0.46, 0.1), Vector3.ZERO, cor(fundo, 1.0))
	n.add_child(letreiro(texto, tam, Vector3(0, 0, 0.06), letra))


func _fio(no: Node3D, a: Vector3, b: Vector3, barriga: float) -> void:
	var antes := a
	for k in range(1, 7):
		var t := k / 6.0
		var q := a.lerp(b, t) - Vector3(0, barriga * sin(PI * t), 0)
		var peca := caixa(no, Vector3(0.022, 0.022, 1.0), Vector3.ZERO, cor(Color(0.10, 0.09, 0.10)))
		peca.look_at_from_position((antes + q) / 2.0, q, Vector3.UP)
		peca.scale = Vector3(1, 1, antes.distance_to(q))
		antes = q


func _poste_velho(no: Node3D, x: float, s: float) -> void:
	var p := _em(no, Vector3(x, 0.16, -s))
	var concreto := cor(Color(0.62, 0.60, 0.57))
	cilindro(p, 0.16, 7.6, Vector3(0, 3.8, 0), concreto, Vector3.ZERO, 0.1)
	for y in [6.9, 6.3]:
		caixa(p, Vector3(1.5, 0.1, 0.1), Vector3(0, y, 0), cor(Color(0.42, 0.32, 0.24)))
	for k in 5:
		cilindro(p, 0.04, 0.12, Vector3(-0.56 + k * 0.28, 7.0, 0), cor(Color(0.85, 0.85, 0.82)))
	cilindro(p, 0.26, 0.7, Vector3(0.0, 5.6, 0.34), cor(Color(0.58, 0.60, 0.60)))  # transformador
	for k in 9:  # rolo de fio esquecido
		var a := k * 0.7
		caixa(p, Vector3(0.3, 0.025, 0.025), Vector3(cos(a) * 0.3, 5.0 + sin(a) * 0.3, 0.16), cor(Color(0.1, 0.09, 0.1)), Vector3(0, 0, a + PI / 2.0))
	barreiras.append(Rect2(x - 0.14, -s - 0.14, 0.28, 0.28))


## O Edifício Imperial: já foi bonito. Cinco andares de reboco caindo, janela
## tapada com papelão, ar-condicionado pingando e uma faixa nova em folha.
func _predio_velho(no: Node3D, rng: RandomNumberGenerator) -> void:
	var b := Node3D.new()
	b.transform = _de_frente(PREDIO, 1.0)
	no.add_child(b)
	var larg := 14.0
	var alto := 17.0
	caixa(b, Vector3(larg, alto, 9.0), Vector3(0, alto / 2.0, -4.56), cor(Color(0.60, 0.54, 0.44)))
	# reboco: manchas, escorridos e tijolo aparecendo
	var ruido := FastNoiseLite.new()
	ruido.seed = 3
	ruido.frequency = 0.02
	var im := Image.create(224, 272, false, Image.FORMAT_RGB8)
	for y in 272:
		for x in 224:
			var c := Color(0.80, 0.72, 0.53) * rng.randf_range(0.96, 1.03)
			var andar := (y + 8) % 51
			c = c.lerp(Color(0.36, 0.32, 0.25), 0.75 * smoothstep(0.0, 0.55, ruido.get_noise_2d(x * 2.6, y * 0.25)) * (0.45 + 0.55 * andar / 51.0))
			c = c.lerp(Color(0.33, 0.38, 0.28), 0.6 * smoothstep(0.1, 0.5, ruido.get_noise_2d(x + 300.0, y)))
			var falha := ruido.get_noise_2d(x * 1.3, 700.0 + y * 1.3) + 0.03 * sin(x * 1.7) * sin(y * 1.1)
			if falha > 0.33:
				c = Color(0.62, 0.56, 0.48) if y % 5 == 0 or (x + (3 if (y / 5) % 2 else 0)) % 11 == 0 else Color(0.64, 0.34, 0.23) * rng.randf_range(0.82, 1.1)
			elif falha > 0.295:
				c = Color(0.86, 0.82, 0.72)
			if absf(x - 60.0 - 9.0 * sin(y * 0.05) - 4.0 * sin(y * 0.31)) < 0.8 and y > 60:
				c = Color(0.22, 0.19, 0.16)  # rachadura
			im.set_pixel(x, y, Color(c.r * 1.06, c.g * 0.93, c.b * 0.82))
	im.generate_mipmaps()
	var reboco := StandardMaterial3D.new()
	reboco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	reboco.albedo_texture = ImageTexture.create_from_image(im)
	reboco.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
	placa(b, Vector2(larg, alto), Vector3(0, alto / 2.0, -0.04), reboco)
	var friso := cor(Color(0.70, 0.64, 0.52))
	for y in [3.7, 6.9, 10.1, 13.3]:
		caixa(b, Vector3(larg, 0.22, 0.24), Vector3(0, y, 0.04), friso)
	caixa(b, Vector3(larg + 0.4, 0.5, 0.7), Vector3(0, alto - 0.2, 0.1), friso)
	for k in 6:  # mato na cornija
		caixa(b, Vector3(0.05, 0.5 + 0.2 * (k % 3), 0.05), Vector3(-5.6 + k * 0.16, alto + 0.25, 0.3), cor(Color(0.34, 0.50, 0.25)), Vector3(0.1 * k, 0, 0.2 * (k - 3)))
	var madeira := cor(Color(0.34, 0.27, 0.22))
	var vidro := cor(Color(0.19, 0.23, 0.28))
	var papelao := cor(Color(0.72, 0.54, 0.36))
	for a in 4:
		for k in 5:
			var x := -5.4 + k * 2.7
			var y := 5.35 + a * 3.2
			var acesa: bool = a == 1  # o terceiro andar, onde a central funciona
			caixa(b, Vector3(1.45, 1.9, 0.12), Vector3(x, y, -0.02), friso)
			caixa(b, Vector3(1.2, 1.65, 0.1), Vector3(x, y, 0.03), cor(Color(0.72, 0.92, 0.78), 1.0) if acesa else vidro)
			caixa(b, Vector3(0.07, 1.65, 0.05), Vector3(x, y, 0.09), madeira)
			caixa(b, Vector3(1.2, 0.07, 0.05), Vector3(x, y + 0.25, 0.09), madeira)
			caixa(b, Vector3(1.6, 0.12, 0.3), Vector3(x, y - 0.98, 0.1), friso)
			match (a * 5 + k * 3) % 7:
				0:  # papelão no lugar do vidro
					caixa(b, Vector3(0.58, 1.0, 0.04), Vector3(x - 0.3, y - 0.28, 0.11), papelao)
					caixa(b, Vector3(0.62, 0.06, 0.04), Vector3(x - 0.3, y - 0.3, 0.14), cor(Color(0.86, 0.80, 0.66)), Vector3(0, 0, 0.7))
				1, 4:  # ar-condicionado e a mancha que ele deixa
					caixa(b, Vector3(0.95, 0.62, 0.5), Vector3(x + 0.1, y - 1.35, 0.3), cor(Color(0.78, 0.76, 0.70)))
					cilindro(b, 0.2, 0.03, Vector3(x + 0.24, y - 1.35, 0.56), cor(Color(0.35, 0.35, 0.36)), Vector3(PI / 2.0, 0, 0))
					caixa(b, Vector3(0.16, 1.1, 0.02), Vector3(x - 0.2, y - 2.2, 0.0), cor(Color(0.40, 0.33, 0.24)))
				2:  # tábuas pregadas
					for q in 3:
						caixa(b, Vector3(1.5, 0.2, 0.05), Vector3(x, y - 0.5 + q * 0.5, 0.13), cor(Color(0.60, 0.44, 0.28)), Vector3(0, 0, 0.12 * (q - 1)))
				5:  # roupa no varal
					caixa(b, Vector3(1.9, 0.02, 0.02), Vector3(x, y - 0.75, 0.55), cor(Color(0.2, 0.2, 0.2)))
					for q in 4:
						caixa(b, Vector3(0.36, 0.5, 0.03), Vector3(x - 0.66 + q * 0.44, y - 1.02, 0.55), cor([Color(0.80, 0.3, 0.3), Color(0.92, 0.90, 0.84), Color(0.3, 0.46, 0.66), Color(0.9, 0.74, 0.35)][(q + a) % 4]))
				6:  # vidro quebrado
					caixa(b, Vector3(0.5, 0.6, 0.02), Vector3(x + 0.28, y - 0.35, 0.10), cor(Color(0.05, 0.05, 0.07)), Vector3(0, 0, 0.6))
	# térreo: duas portas de aço e a entrada
	for l in [-1.0, 1.0]:
		caixa(b, Vector3(4.2, 2.9, 0.1), Vector3(l * 4.3, 1.5, 0.0), cor(Color(0.44, 0.44, 0.43)))
		for q in 13:
			caixa(b, Vector3(4.1, 0.05, 0.06), Vector3(l * 4.3, 0.2 + q * 0.22, 0.06), cor(Color(0.56, 0.55, 0.52)))
		for q in 9:  # rabiscos de spray, sem palavra nenhuma
			var g := rng.randf() * PI
			caixa(b, Vector3(0.9, 0.09, 0.02), Vector3(l * 4.3 - 1.4 + q * 0.34, 1.5 + 0.5 * sin(q * 2.1), 0.1), cor([Color(0.75, 0.2, 0.35), Color(0.2, 0.45, 0.65), Color(0.15, 0.15, 0.17)][q % 3]), Vector3(0, 0, g))
	caixa(b, Vector3(3.3, 3.3, 0.2), Vector3(0, 1.65, -0.03), friso)
	caixa(b, Vector3(2.4, 2.75, 0.1), Vector3(0, 1.4, 0.05), cor(Color(0.07, 0.06, 0.07)))
	caixa(b, Vector3(1.1, 2.6, 0.08), Vector3(-0.62, 1.35, 0.14), cor(Color(0.38, 0.27, 0.19)))
	caixa(b, Vector3(0.7, 1.1, 0.04), Vector3(-0.62, 1.85, 0.19), cor(Color(0.30, 0.36, 0.38)))
	caixa(b, Vector3(1.1, 2.6, 0.08), Vector3(1.15, 1.35, 0.5), cor(Color(0.38, 0.27, 0.19)), Vector3(0, -1.2, 0))
	caixa(b, Vector3(3.9, 0.24, 1.5), Vector3(0, 3.42, 0.7), cor(Color(0.64, 0.58, 0.48)), Vector3(0, 0, 0.025))
	for l in [-1.0, 1.0]:
		caixa(b, Vector3(0.05, 1.1, 0.05), Vector3(l * 1.8, 3.95, 0.75), cor(Color(0.35, 0.26, 0.2)), Vector3(0.9, 0, 0))
	portas["predio"] = b.transform * Vector3(0.1, 0, 0.5)
	# letras, fora da fusão: o letreiro antigo sem duas letras e a faixa
	var f := Node3D.new()
	f.transform = b.transform
	add_child(f)
	f.add_child(letreiro("EDIF  CIO IMP  RIAL", 0.0076, Vector3(0, 3.42, 1.49), Color(0.20, 0.13, 0.09)))
	var solta := letreiro("E", 0.0072, Vector3(1.05, 3.02, 1.49), Color(0.34, 0.26, 0.18))
	solta.rotation.z = -1.2
	f.add_child(solta)
	caixa(f, Vector3(6.4, 1.15, 0.05), Vector3(0.0, 7.0, 0.62), cor(Color(0.98, 0.98, 1.0), 1.0), Vector3(0, 0, -0.03))
	caixa(f, Vector3(6.4, 0.2, 0.06), Vector3(0.0, 6.5, 0.62), cor(Color(0.90, 0.35, 0.15), 1.0), Vector3(0, 0, -0.03))
	var faixa := letreiro("NA CONECTA", 0.0125, Vector3(0, 7.18, 0.67), Color(0.10, 0.25, 0.58))
	faixa.rotation.z = -0.03
	f.add_child(faixa)
	var lema := letreiro("mais de 60 funcionários ligando para você", 0.0046, Vector3(0, 6.77, 0.67), Color(0.25, 0.27, 0.35))
	lema.rotation.z = -0.03
	f.add_child(lema)


## Caixas de papelão: [posição, lado, giro].
func _caixas(no: Node3D, lista: Array) -> void:
	for c in lista:
		var l: float = c[1]
		var n := _em(no, c[0] + Vector3(0, l * 0.37, 0), c[2])
		var tom := Color(0.74, 0.56, 0.37) * (0.9 + 0.14 * fmod(c[2] * 3.7, 1.0))
		tom.a = 1.0
		caixa(n, Vector3(l, l * 0.74, l * 0.8), Vector3.ZERO, cor(tom))
		caixa(n, Vector3(l * 0.14, l * 0.02, l * 0.81), Vector3(0, l * 0.37, 0), cor(Color(0.88, 0.80, 0.62)))
		caixa(n, Vector3(l * 0.3, l * 0.16, 0.01), Vector3(l * 0.2, 0.0, l * 0.4 + 0.005), cor(Color(0.93, 0.92, 0.88)))


func _entulho(no: Node3D, rng: RandomNumberGenerator) -> void:
	# caçamba com resto de obra
	var c := _em(no, Vector3(3.5, 0, -103.6))
	var ferrugem := cor(Color(0.86, 0.52, 0.16))
	caixa(c, Vector3(1.7, 1.1, 3.0), Vector3(0, 0.7, 0), ferrugem)
	caixa(c, Vector3(1.85, 0.12, 3.15), Vector3(0, 1.28, 0), cor(Color(0.66, 0.38, 0.14)))
	for z in [-1.0, 0.0, 1.0]:
		caixa(c, Vector3(1.8, 1.0, 0.1), Vector3(0, 0.7, z), cor(Color(0.66, 0.38, 0.14)))
	for k in 16:
		caixa(c, Vector3(0.4, 0.22, 0.3), Vector3(rng.randf_range(-0.6, 0.6), 1.35 + rng.randf() * 0.25, rng.randf_range(-1.2, 1.2)), cor([Color(0.64, 0.36, 0.25), Color(0.72, 0.70, 0.64), Color(0.5, 0.42, 0.34)][k % 3]), Vector3(rng.randf(), rng.randf() * 3.0, rng.randf()))
	caixa(c, Vector3(0.1, 2.0, 0.14), Vector3(0.3, 1.9, 0.6), cor(Color(0.60, 0.44, 0.28)), Vector3(0.5, 0, 0.3))
	cilindro(c, 0.24, 0.5, Vector3(-0.35, 1.6, -0.8), cor(Color(0.92, 0.92, 0.90)), Vector3(0.5, 0, 0.9), 0.17)
	barreiras.append(Rect2(2.6, -105.2, 1.8, 3.2))
	# sofá que alguém pôs na calçada
	var f := _em(no, Vector3(6.75, 0.16, -113.0), -PI / 2.0)
	var pano := Color(0.55, 0.40, 0.56)
	for b in [[Vector3(2.0, 0.3, 0.8), Vector3(0, 0.28, 0), 1.0], [Vector3(2.0, 0.6, 0.22), Vector3(0, 0.66, -0.34), 0.92], [Vector3(0.24, 0.5, 0.84), Vector3(-1.0, 0.42, 0), 0.82], [Vector3(0.24, 0.5, 0.84), Vector3(1.0, 0.42, 0), 0.82], [Vector3(0.86, 0.12, 0.66), Vector3(-0.44, 0.47, 0.06), 1.12]]:
		var t: Color = pano * float(b[2])
		t.a = 1.0
		caixa(f, b[0], b[1], cor(t))
	caixa(f, Vector3(0.5, 0.14, 0.4), Vector3(0.5, 0.46, 0.1), cor(Color(0.93, 0.88, 0.70)), Vector3(0.2, 0.3, 0.3))  # espuma
	barreiras.append(Rect2(6.3, -114.15, 0.95, 2.3))
	_caixas(no, [[Vector3(6.9, 0.16, -101.4), 0.8, 0.2], [Vector3(6.85, 0.75, -101.4), 0.6, 0.7], [Vector3(6.1, 0.16, -101.0), 0.55, 1.0], [Vector3(6.95, 0.16, -110.5), 0.7, 0.1], [Vector3(5.9, 0.16, -114.9), 0.5, 0.5], [Vector3(-6.9, 0.16, -101.8), 0.6, 0.4]])
	barreiras.append(Rect2(5.8, -101.9, 1.6, 1.2))
	barreiras.append(Rect2(6.6, -110.9, 0.75, 0.8))
	for q in [[5.55, 101.9, 0.34], [5.95, 102.3, 0.4], [5.45, 110.9, 0.36], [-6.9, 103.0, 0.38], [-6.4, 103.5, 0.32]]:  # sacos de lixo
		var saco := bola(no, q[2], Vector3(q[0], 0.16 + q[2] * 0.7, -q[1]), cor(Color(0.17, 0.17, 0.20)))
		saco.scale = Vector3(1.0, 0.85, 1.05)
		cilindro(no, 0.05, 0.14, Vector3(q[0], 0.16 + q[2] * 1.6, -q[1]), cor(Color(0.22, 0.22, 0.26)))
		barreiras.append(Rect2(q[0] - q[2] * 0.7, -q[1] - q[2] * 0.7, q[2] * 1.4, q[2] * 1.4))
	for k in 30:  # papel e folha na sarjeta
		caixa(no, Vector3(0.16, 0.006, 0.11), Vector3([-4.55, 4.55][k % 2] + rng.randf_range(-0.3, 0.3), 0.012, -86.0 - rng.randf() * 40.0), cor([Color(0.92, 0.9, 0.84), Color(0.72, 0.5, 0.25), Color(0.85, 0.72, 0.4)][k % 3]), Vector3(0, rng.randf() * 3.0, 0))


## Computador na calçada, no balcão da lan house.
func _lan_house(no: Node3D, s: float) -> void:
	var l := Node3D.new()
	l.transform = _de_frente(s, -1.0)
	no.add_child(l)
	_mesa(l, Vector3(1.9, 0, 0.85), Vector3(1.6, 0.8, 0.6), Color(0.30, 0.34, 0.46))
	_computador(l, Vector3(1.55, 0.84, 0.75), Color(0.62, 0.82, 0.98))
	caixa(l, Vector3(0.5, 0.26, 0.4), Vector3(2.35, 0.97, 0.82), cor(Color(0.82, 0.82, 0.80)))   # impressora
	caixa(l, Vector3(0.3, 0.02, 0.3), Vector3(2.35, 0.98, 1.08), cor(Color(0.97, 0.97, 0.95)))
	lan = l.transform * Vector3(1.55, 0.95, 0.75)
	var m: Vector3 = l.transform * Vector3(1.9, 0, 0.85)
	barreiras.append(Rect2(m.x - 0.35, m.z - 0.85, 0.7, 1.7))
	_placa_de_porta(Vector3(-7.2, 0, -s), "LAN HOUSE DO BETO", Color(0.12, 0.10, 0.30), Color(0.55, 0.95, 1.0), 0.0078, 3.05)
	var aviso := Node3D.new()
	aviso.transform = l.transform
	add_child(aviso)
	caixa(aviso, Vector3(0.9, 0.5, 0.03), Vector3(3.1, 1.7, 0.1), cor(Color(1.0, 0.95, 0.6), 1.0))
	aviso.add_child(letreiro("IMPRESSÃO\nCURRÍCULO\nXEROX", 0.0024, Vector3(3.1, 1.7, 0.13), Color(0.25, 0.15, 0.35)))


func _cadeira_de_plastico(no: Node3D, onde: Vector3, giro: float, c: Color) -> void:
	var n := _em(no, onde, giro)
	caixa(n, Vector3(0.5, 0.05, 0.48), Vector3(0, 0.44, 0), cor(c))
	caixa(n, Vector3(0.5, 0.46, 0.05), Vector3(0, 0.72, -0.24), cor(c), Vector3(-0.12, 0, 0))
	for x in [-0.24, 0.24]:
		caixa(n, Vector3(0.05, 0.05, 0.44), Vector3(x, 0.66, -0.02), cor(c))
		for z in [-0.2, 0.2]:
			caixa(n, Vector3(0.05, 0.44, 0.05), Vector3(x * 0.92, 0.22, z), cor(c))


func _cafe_da_cida(no: Node3D, rng: RandomNumberGenerator) -> void:
	# carrinho: garrafas térmicas, pão de queijo e guarda-sol
	var c := _em(no, Vector3(-5.7, 0.16, -111.6), PI / 2.0)
	var amarelo := cor(Color(0.97, 0.76, 0.22))
	var branco := cor(Color(0.97, 0.95, 0.90))
	caixa(c, Vector3(1.5, 0.7, 0.75), Vector3(0, 0.62, 0), amarelo)
	caixa(c, Vector3(1.62, 0.06, 0.87), Vector3(0, 1.0, 0), branco)
	for l in [-1.0, 1.0]:
		cilindro(c, 0.28, 0.06, Vector3(l * 0.5, 0.28, 0.42), cor(Color(0.16, 0.16, 0.18)), Vector3(PI / 2.0, 0, 0))
	for k in 3:
		cilindro(c, 0.085, 0.36, Vector3(-0.56 + k * 0.24, 1.21, -0.1), cor([Color(0.75, 0.2, 0.18), Color(0.2, 0.4, 0.62), Color(0.28, 0.5, 0.34)][k]))
		cilindro(c, 0.07, 0.08, Vector3(-0.56 + k * 0.24, 1.43, -0.1), cor(Color(0.15, 0.15, 0.17)))
	caixa(c, Vector3(0.6, 0.3, 0.45), Vector3(0.42, 1.19, 0), cor(Color(0.80, 0.88, 0.90)))
	for k in 8:
		bola(c, 0.06, Vector3(0.24 + (k % 4) * 0.12, 1.12 + 0.1 * (k / 4), 0.2), cor(Color(0.95, 0.76, 0.40)))
	cilindro(c, 0.03, 2.3, Vector3(0, 2.1, -0.1), branco)
	for k in 8:  # gomos do guarda-sol
		var a := TAU * k / 8.0
		caixa(c, Vector3(0.96, 0.04, 1.25), Vector3(sin(a) * 0.62, 3.05, cos(a) * 0.62 - 0.1), branco if k % 2 else cor(Color(0.86, 0.30, 0.22)), Vector3(0.38, a, 0))
	barreiras.append(Rect2(-6.2, -112.4, 1.0, 1.65))
	var t := Node3D.new()
	t.position = Vector3(-5.28, 0.78, -111.6)
	t.rotation.y = PI / 2.0
	add_child(t)
	t.add_child(letreiro("CAFÉ DA CIDA", 0.0052, Vector3.ZERO, Color(0.50, 0.18, 0.10)))
	# a mesa em que a equipe vai se abrir
	var m := MESA_DO_CAFE
	cilindro(no, 0.62, 0.05, m + Vector3(0, 0.72, 0), branco)
	cilindro(no, 0.05, 0.7, m + Vector3(0, 0.36, 0), branco)
	for k in 4:
		caixa(no, Vector3(0.08, 0.05, 0.9), m + Vector3(0, 0.03, 0), branco, Vector3(0, k * PI / 4.0, 0))
	for g in [[Vector3(-1.0, 0, 0), PI / 2.0], [Vector3(1.0, 0, 0), -PI / 2.0], [Vector3(0, 0, -1.0), 0.0]]:
		_cadeira_de_plastico(no, m + g[0], g[1], Color(0.95, 0.94, 0.90))
	for k in 5:  # copinhos e o prato de pão de queijo
		var a := k * 1.256 + 0.3
		cilindro(no, 0.032, 0.07, m + Vector3(sin(a) * 0.42, 0.78, cos(a) * 0.42), cor(Color(0.97, 0.97, 0.97)), Vector3.ZERO, 0.04)
		cilindro(no, 0.036, 0.008, m + Vector3(sin(a) * 0.42, 0.815, cos(a) * 0.42), cor(Color(0.25, 0.14, 0.08)))
	cilindro(no, 0.17, 0.02, m + Vector3(0, 0.755, 0), cor(Color(0.72, 0.80, 0.88)))
	for k in 7:
		bola(no, 0.05, m + Vector3(sin(k * 0.9) * 0.1, 0.8, cos(k * 0.9) * 0.1), cor(Color(0.95, 0.76, 0.40)))
	barreiras.append(Rect2(m.x - 1.25, m.z - 1.3, 2.5, 1.95))


## A pipa dos ajudantes, presa no fio.
func _pipa_no_fio(_no: Node3D) -> void:
	pipa = Node3D.new()
	pipa.position = Vector3(POSTE_DA_PIPA.x + 1.35, 5.85, -POSTE_DA_PIPA.y + 1.6)
	add_child(pipa)
	var st := SurfaceTool.new()
	var cores := [Color(0.92, 0.22, 0.24), Color(0.98, 0.80, 0.20), Color(0.20, 0.50, 0.88), Color(0.25, 0.72, 0.42)]
	var p := [Vector3(0, 0.62, 0), Vector3(0.46, 0.12, 0), Vector3(0, -0.55, 0), Vector3(-0.46, 0.12, 0)]
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		for v in [Vector3(0, 0.12, 0), p[i], p[(i + 1) % 4]]:
			st.set_color(cores[i])
			st.add_vertex(v)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	pipa.add_child(m)
	for k in 9:  # rabiola
		caixa(pipa, Vector3(0.17, 0.05, 0.02), Vector3(0.1 * sin(k * 1.2), -0.7 - k * 0.15, 0), cor(cores[k % 4], 1.0), Vector3(0, 0, 0.5 * sin(k * 1.7)))
	caixa(pipa, Vector3(0.012, 1.4, 0.012), Vector3(0.04, -1.2, 0), cor(Color(0.95, 0.95, 0.95), 1.0))


# ---------------------------------------------------------------- interiores

func _luz_fria(no: Node3D, x: float, z: float, alto: float, larg := 3.6, falha := -1.0) -> void:
	caixa(no, Vector3(1.3, 0.06, 0.14), Vector3(x, alto, z), cor(Color(0.92, 1.0, 0.95), 1.0))
	caixa(no, Vector3(1.4, 0.05, 0.26), Vector3(x, alto + 0.05, z), cor(Color(0.5, 0.52, 0.5), 0.9))
	for l in [-0.6, 0.6]:
		caixa(no, Vector3(0.015, 1.0, 0.015), Vector3(x + l, alto + 0.55, z), cor(Color(0.2, 0.2, 0.2), 1.0))
	var h := placa(no, Vector2(larg, larg * 0.8), Vector3(x, 0.03, 2.3), halo(Color(0.80, 1.0, 0.88, 0.16)), Vector3(-PI / 2.0, 0, 0))
	if falha >= 0.0:
		lampadas.append([h, falha])


## A entrada do Edifício Imperial.
func saguao(lista: Array) -> Node3D:
	var no := _comodo(11.6, 4.2, Color(0.70, 0.72, 0.62), Color(0.44, 0.40, 0.33), [Color(0.72, 0.69, 0.60), Color(0.30, 0.29, 0.28), 0], 0.85)
	var f := Node3D.new()
	_vao(no, f, -4.9, 1.4, 0.0, 2.6, Color(0.36, 0.25, 0.17))
	# caixas de correio, metade arrombada
	caixa(f, Vector3(1.9, 1.3, 0.16), Vector3(-2.9, 1.55, 0.08), cor(Color(0.40, 0.36, 0.30)))
	for i in 20:
		var q := Vector3(-3.66 + (i % 5) * 0.38, 2.0 - (i / 5) * 0.3, 0.17)
		if i in [3, 8, 11, 16]:
			caixa(f, Vector3(0.33, 0.25, 0.02), q, cor(Color(0.10, 0.09, 0.09)))
			caixa(f, Vector3(0.05, 0.25, 0.3), q + Vector3(-0.16, 0, 0.14), cor(Color(0.62, 0.56, 0.42)))
		else:
			caixa(f, Vector3(0.33, 0.25, 0.04), q, cor(Color(0.66, 0.60, 0.45)))
			caixa(f, Vector3(0.14, 0.02, 0.02), q + Vector3(0, 0.05, 0.03), cor(Color(0.25, 0.22, 0.18)))
	for i in 9:
		caixa(f, Vector3(0.24, 0.01, 0.13), Vector3(-3.5 + fmod(i * 0.37, 1.3), 0.012 + i * 0.006, 0.35 + fmod(i * 0.23, 0.5)), cor(Color(0.93, 0.91, 0.84) if i % 3 else Color(0.9, 0.55, 0.5)), Vector3(0, i * 1.3, 0))
	# elevador parado, com fita
	caixa(f, Vector3(1.9, 2.6, 0.12), Vector3(-0.6, 1.3, 0.05), cor(Color(0.48, 0.40, 0.28)))
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.7, 2.25, 0.08), Vector3(-0.6 + l * 0.37, 1.14, 0.1), cor(Color(0.62, 0.62, 0.60)))
	caixa(f, Vector3(0.05, 2.25, 0.05), Vector3(-0.6, 1.14, 0.13), cor(Color(0.08, 0.08, 0.09)))
	for g in [0.5, -0.5]:
		caixa(f, Vector3(1.9, 0.09, 0.02), Vector3(-0.6, 1.3, 0.17), cor(Color(0.96, 0.78, 0.15)), Vector3(0, 0, g))
	cilindro(f, 0.24, 0.05, Vector3(-0.6, 2.85, 0.06), cor(Color(0.72, 0.62, 0.38)), Vector3(PI / 2.0, 0, 0))
	caixa(no, Vector3(0.84, 0.44, 0.02), Vector3(-0.6, 1.28, 0.2), cor(Color(0.97, 0.96, 0.90), 1.0), Vector3(0, 0, 0.04))
	no.add_child(letreiro("SOBE, MAS NÃO DESCE\nconserto previsto: 1998", 0.0017, Vector3(-0.6, 1.28, 0.22), Color(0.6, 0.12, 0.12)))
	# cadeira do porteiro e o poleiro
	_cadeira(f, Vector3(1.0, 0, 0.95), 0.0, Color(0.50, 0.34, 0.22))
	lista.append(Rect2(0.7, 0.5, 0.6, 0.75))
	cilindro(f, 0.2, 0.04, Vector3(1.75, 0.02, 0.8), cor(Color(0.40, 0.28, 0.18)))
	cilindro(f, 0.03, 1.25, Vector3(1.75, 0.62, 0.8), cor(Color(0.48, 0.34, 0.22)))
	caixa(f, Vector3(0.5, 0.04, 0.04), Vector3(1.75, 1.25, 0.8), cor(Color(0.48, 0.34, 0.22)))
	lista.append(Rect2(1.6, 0.65, 0.3, 0.3))
	louro = Node3D.new()
	louro.position = Vector3(1.72, 1.28, 0.8)
	var verde := cor(Color(0.34, 0.85, 0.30), 0.95)
	for p in [[0.085, Vector3(0, 0.12, 0), Vector3(0.85, 1.35, 0.9), verde], [0.065, Vector3(0, 0.27, 0.02), Vector3.ONE, verde], [0.045, Vector3(0, 0.285, 0.045), Vector3(1, 0.9, 1), cor(Color(1.0, 0.86, 0.25), 0.95)], [0.03, Vector3(0, 0.26, 0.09), Vector3(0.7, 1.1, 1.0), cor(Color(0.25, 0.23, 0.22), 0.95)]]:
		bola(louro, p[0], p[1], p[3]).scale = p[2]
	for l in [-1.0, 1.0]:
		bola(louro, 0.012, Vector3(l * 0.045, 0.29, 0.065), cor(Color(0.05, 0.05, 0.05), 1.0))
		caixa(louro, Vector3(0.03, 0.17, 0.11), Vector3(l * 0.075, 0.12, -0.02), cor(Color(0.18, 0.62, 0.26), 0.95), Vector3(0.25, 0, l * 0.1))
		caixa(louro, Vector3(0.03, 0.05, 0.02), Vector3(l * 0.078, 0.17, 0.02), cor(Color(0.92, 0.25, 0.2), 0.95), Vector3(0.25, 0, 0))
	caixa(louro, Vector3(0.05, 0.22, 0.02), Vector3(0, -0.06, -0.06), cor(Color(0.15, 0.5, 0.25), 0.95), Vector3(0.3, 0, 0))
	no.add_child(louro)
	# escada que sobe para a direita
	for k in 8:
		caixa(f, Vector3(0.34, 0.2 * (k + 1), 1.3), Vector3(3.25 + k * 0.32, 0.1 * (k + 1), 0.68), cor(Color(0.62, 0.58, 0.50) if k % 2 else Color(0.55, 0.51, 0.44)))
	for k in 5:
		caixa(f, Vector3(0.05, 0.95, 0.05), Vector3(3.2 + k * 0.56, 0.62 + k * 0.35, 1.3), cor(Color(0.36, 0.24, 0.16)))
	caixa(f, Vector3(2.9, 0.08, 0.09), Vector3(4.35, 1.82, 1.3), cor(Color(0.44, 0.29, 0.18)), Vector3(0, 0, 0.56))
	lista.append(Rect2(3.25, 0.0, 2.6, 1.3))
	caixa(f, Vector3(0.9, 0.34, 0.03), Vector3(3.3, 2.6, 0.03), cor(Color(0.95, 0.93, 0.86)))
	no.add_child(letreiro("3º ANDAR ↗", 0.0036, Vector3(3.3, 2.6, 0.06), Color(0.2, 0.22, 0.4)))
	# balde da goteira, caixas e o piso que falta
	cilindro(f, 0.17, 0.3, Vector3(-1.9, 0.15, 3.0), cor(Color(0.30, 0.44, 0.62)), Vector3.ZERO, 0.21)
	lista.append(Rect2(-2.1, 2.8, 0.4, 0.4))
	_caixas(f, [[Vector3(-5.2, 0, 2.6), 0.7, 0.2], [Vector3(-5.25, 0.52, 2.6), 0.5, 0.8], [Vector3(5.1, 0, 2.5), 0.8, 0.5], [Vector3(5.0, 0.6, 2.5), 0.55, 0.1], [Vector3(4.3, 0, 3.0), 0.5, 1.1]])
	lista.append(Rect2(-5.7, 2.2, 0.95, 0.8))
	lista.append(Rect2(4.0, 2.05, 1.6, 1.25))
	for k in 9:
		caixa(f, Vector3(0.5, 0.012, 0.5), Vector3(-3.5 + fmod(k * 2.3, 7.0), 0.006, 1.5 + fmod(k * 0.9, 2.5)), cor(Color(0.42, 0.38, 0.33)), Vector3(0, k, 0))
	_luz_fria(no, 0.6, 1.6, 3.3, 5.0, 1.3)
	luzes_da_sala["saguao"] = [[Vector3(0.6, 3.0, 2.4), Color(0.85, 1.0, 0.9) * 0.35]]
	return _fechar_comodo(no, f)


## Duas pessoas frente a frente, com a mesa no meio e bagunça em cima.
func _ilha(f: Node3D, x: float, lista: Array, jeito: int) -> void:
	_mesa(f, Vector3(x, 0, 1.75), Vector3(0.95, 0.74, 1.0), Color(0.72, 0.68, 0.58))
	for l in [-1.0, 1.0]:
		var n := _em(f, Vector3(x + l * 0.14, 0.77, 1.55), l * PI / 2.0)
		_computador(n, Vector3.ZERO, [Color(0.30, 0.85, 0.55), Color(0.35, 0.65, 0.95)][jeito])
		_cadeira(f, Vector3(x + l * 0.86, 0, 1.75), -l * PI / 2.0, [Color(0.30, 0.34, 0.44), Color(0.52, 0.26, 0.24)][(jeito + int(l > 0.0)) % 2])
	for k in 5:  # copos, papel e embalagem
		cilindro(f, 0.03, 0.08, Vector3(x - 0.32 + k * 0.16, 0.81, 2.08 + 0.06 * (k % 2)), cor([Color(0.97, 0.97, 0.95), Color(0.85, 0.35, 0.25)][k % 2]), Vector3(0, 0, PI / 2.0 if k == 3 else 0.0), 0.037)
		caixa(f, Vector3(0.2, 0.004, 0.28), Vector3(x - 0.3 + k * 0.15, 0.776 + k * 0.004, 1.95), cor(Color(0.95, 0.94, 0.88)), Vector3(0, k * 0.9, 0))
	lista.append(Rect2(x - 1.12, 1.2, 2.24, 1.1))


## A central: seis pessoas, sessenta robôs e nenhum cesto de lixo.
func central(lista: Array) -> Node3D:
	var no := _comodo(19.4, 4.0, Color(0.74, 0.74, 0.62), Color(0.50, 0.54, 0.48), [Color(0.46, 0.44, 0.40), Color(0.41, 0.40, 0.37), 0], 0.6)
	var f := Node3D.new()
	_vao(no, f, -8.9, 1.1, 0.0, 2.4, Color(0.40, 0.36, 0.30))
	# recepção da Suélen
	_mesa(f, Vector3(-6.7, 0, 1.7), Vector3(1.5, 0.76, 0.6), Color(0.94, 0.70, 0.80))
	_cadeira(f, Vector3(-6.7, 0, 0.95), 0.0, Color(0.95, 0.94, 0.95))
	lista.append(Rect2(-7.45, 0.6, 1.5, 1.45))
	for k in 16:  # luz de selfie
		var a := TAU * k / 16.0
		caixa(f, Vector3(0.1, 0.035, 0.03), Vector3(-6.05 + cos(a) * 0.19, 1.42 + sin(a) * 0.19, 1.6), cor(Color(1.0, 0.97, 0.92), 1.0), Vector3(0, 0, a + PI / 2.0))
	caixa(f, Vector3(0.02, 0.46, 0.02), Vector3(-6.05, 1.0, 1.6), cor(Color(0.15, 0.15, 0.17)))
	caixa(f, Vector3(0.3, 0.03, 0.22), Vector3(-7.1, 0.81, 1.72), cor(Color(0.45, 0.20, 0.42)))  # livro de visitas
	for k in 4:
		cilindro(f, 0.02, 0.07, Vector3(-6.75 + k * 0.07, 0.83, 1.82), cor([Color(0.9, 0.2, 0.4), Color(0.6, 0.2, 0.6), Color(1.0, 0.5, 0.6), Color(0.95, 0.75, 0.3)][k]))
	caixa(f, Vector3(1.7, 0.5, 0.04), Vector3(-6.7, 2.7, 0.03), cor(Color(0.97, 0.97, 1.0), 1.0))
	no.add_child(letreiro("NA CONECTA", 0.0054, Vector3(-6.7, 2.78, 0.07), Color(0.10, 0.25, 0.58)))
	no.add_child(letreiro("gente que cuida de gente", 0.0024, Vector3(-6.7, 2.57, 0.07), Color(0.85, 0.35, 0.15)))
	# mural dos sessenta
	caixa(f, Vector3(2.1, 1.55, 0.05), Vector3(-4.5, 1.9, 0.04), cor(Color(0.42, 0.30, 0.20)))
	caixa(f, Vector3(2.0, 1.45, 0.05), Vector3(-4.5, 1.9, 0.06), cor(Color(0.86, 0.72, 0.50)))
	var cabelos := [Color(0.25, 0.16, 0.10), Color(0.85, 0.68, 0.38), Color(0.62, 0.30, 0.18)]
	for i in 60:
		var q := Vector3(-5.38 + (i % 12) * 0.16, 2.32 - (i / 12) * 0.25, 0.09)
		caixa(f, Vector3(0.13, 0.2, 0.01), q, cor([Color(0.62, 0.78, 0.92), Color(0.95, 0.84, 0.72), Color(0.78, 0.90, 0.74)][i % 3]))
		caixa(f, Vector3(0.07, 0.07, 0.01), q + Vector3(0, 0.035, 0.008), cor(cabelos[i % 3]))
		caixa(f, Vector3(0.045, 0.05, 0.01), q + Vector3(0, 0.015, 0.014), cor(Color(0.90, 0.70, 0.56)))
		caixa(f, Vector3(0.09, 0.05, 0.01), q + Vector3(0, -0.06, 0.008), cor([Color(0.2, 0.3, 0.6), Color(0.7, 0.2, 0.3), Color(0.25, 0.5, 0.4)][i % 3]))
	no.add_child(letreiro("NOSSA EQUIPE: 60 CORAÇÕES", 0.0026, Vector3(-4.5, 2.53, 0.1), Color(0.5, 0.12, 0.15)))
	_ilha(f, -3.1, lista, 0)
	_ilha(f, 0.5, lista, 1)
	# central telefônica, entre as duas ilhas
	caixa(f, Vector3(0.62, 0.8, 0.16), Vector3(-1.3, 1.55, 0.09), cor(Color(0.80, 0.78, 0.70)))
	caixa(f, Vector3(0.5, 0.3, 0.02), Vector3(-1.3, 1.72, 0.18), cor(Color(0.15, 0.17, 0.18)))
	for k in 10:
		caixa(f, Vector3(0.03, 0.03, 0.02), Vector3(-1.5 + (k % 5) * 0.1, 1.38 - (k / 5) * 0.08, 0.18), cor([Color(0.9, 0.2, 0.2), Color(0.2, 0.7, 0.35), Color(0.9, 0.75, 0.2)][k % 3]))
	# armário dos robôs: prateleira de aço com doze máquinas
	for x in [2.35, 3.75]:
		for z in [0.12, 0.62]:
			caixa(f, Vector3(0.05, 2.3, 0.05), Vector3(x, 1.15, z), cor(Color(0.52, 0.54, 0.56)))
	var grupos: Array = []  # as luzinhas piscam em seis grupos, cada um numa malha só
	for i in 6:
		grupos.append(Node3D.new())
	for a in 4:
		caixa(f, Vector3(1.46, 0.04, 0.56), Vector3(3.05, 0.2 + a * 0.6, 0.37), cor(Color(0.60, 0.62, 0.64)))
		for k in 3:
			var q := Vector3(2.6 + k * 0.45, 0.43 + a * 0.6, 0.38)
			caixa(f, Vector3(0.38, 0.4, 0.46), q, cor(Color(0.16, 0.17, 0.20)))
			caixa(f, Vector3(0.3, 0.05, 0.02), q + Vector3(0, 0.13, 0.235), cor(Color(0.93, 0.92, 0.88)))
			for j in 5:
				caixa(grupos[(j * 2 + k + a) % 6], Vector3(0.026, 0.026, 0.01), q + Vector3(-0.13 + j * 0.065, -0.02 - 0.06 * (j % 2), 0.24), cor([Color(0.3, 1.0, 0.45), Color(0.35, 0.75, 1.0), Color(1.0, 0.65, 0.2)][(j + k + a) % 3], 1.0))
	for i in 6:
		var g := fundir(grupos[i])
		grupos[i].free()
		no.add_child(g)
		leds.append([g, i * 2.7])
	lista.append(Rect2(2.3, 0.0, 1.5, 0.7))
	no.add_child(letreiro("CAMILA 01 a 60 · NÃO DESLIGAR", 0.0024, Vector3(3.05, 2.55, 0.1), Color(0.6, 0.1, 0.1)))
	for k in 9:  # o cabo azul, atravessando o chão
		caixa(f, Vector3(0.45, 0.03, 0.03), Vector3(2.2 - k * 0.42, 0.02, 0.62 + 0.09 * sin(k * 1.3)), cor(Color(0.15, 0.42, 0.95)), Vector3(0, 0.3 * cos(k * 1.3), 0))
	for c in [[Color(0.8, 0.2, 0.2), 2.75], [Color(0.9, 0.8, 0.2), 2.95], [Color(0.2, 0.2, 0.22), 3.2]]:
		for k in 20:
			caixa(f, Vector3(0.62, 0.022, 0.022), Vector3(-6.0 + k * 0.58, 0.014, c[1] + 0.14 * sin(k * 0.9 + c[1] * 7.0)), cor(c[0]), Vector3(0, 0.22 * cos(k * 0.9 + c[1] * 7.0), 0))
	# parede de caixas: a divisória da diretoria
	_caixas(f, [[Vector3(4.55, 0, 0.45), 0.85, 0.1], [Vector3(4.5, 0.63, 0.45), 0.8, 0.3], [Vector3(4.58, 1.22, 0.42), 0.7, 0.05], [Vector3(4.55, 0, 1.25), 0.75, 0.25], [Vector3(4.6, 0.56, 1.25), 0.62, 0.9],
		[Vector3(-8.9, 0, 3.4), 0.8, 0.2], [Vector3(-8.85, 0.6, 3.4), 0.6, 0.7], [Vector3(2.2, 0, 3.9), 0.6, 0.6], [Vector3(-5.1, 0, 0.55), 0.55, 0.3], [Vector3(9.1, 0, 2.9), 0.85, 0.3], [Vector3(9.1, 0.63, 2.9), 0.7, 0.8], [Vector3(9.0, 1.15, 2.95), 0.5, 0.2], [Vector3(9.05, 0, 3.8), 0.6, 1.2]])
	lista.append(Rect2(4.1, 0.0, 0.95, 1.6))
	lista.append(Rect2(-9.35, 3.0, 0.9, 0.8))
	lista.append(Rect2(1.9, 3.65, 0.6, 0.5))
	lista.append(Rect2(-5.4, 0.3, 0.55, 0.5))
	lista.append(Rect2(8.6, 2.5, 1.0, 1.7))
	# carteira com o terminal antigo: o lugar do detetive
	_mesa(f, Vector3(5.5, 0, 0.6), Vector3(0.95, 0.74, 0.55), Color(0.62, 0.48, 0.32))
	caixa(f, Vector3(0.46, 0.42, 0.38), Vector3(5.42, 1.0, 0.5), cor(Color(0.76, 0.72, 0.58)))
	caixa(f, Vector3(0.34, 0.28, 0.02), Vector3(5.42, 1.02, 0.70), cor(Color(0.05, 0.20, 0.10), 1.0))
	for k in 4:
		caixa(f, Vector3(0.14 + 0.05 * (k % 3), 0.018, 0.01), Vector3(5.36 + 0.02 * (k % 2), 1.11 - k * 0.055, 0.715), cor(Color(0.4, 1.0, 0.5), 1.0))
	caixa(f, Vector3(0.44, 0.03, 0.15), Vector3(5.42, 0.79, 0.82), cor(Color(0.70, 0.66, 0.54)))
	lista.append(Rect2(5.02, 0.0, 0.96, 0.92))
	# mesa do Botelho: telas, bonecos, coxinha e troféu comprado
	_mesa(f, Vector3(7.5, 0, 1.75), Vector3(2.1, 0.76, 0.8), Color(0.30, 0.20, 0.16))
	for q in [[-0.86, 0.95], [0.86, -0.95]]:
		_computador(_em(f, Vector3(7.5 + q[0], 0.79, 1.62), q[1] + PI), Vector3.ZERO, Color(0.25, 0.95, 0.45))
	caixa(f, Vector3(0.56, 1.1, 0.1), Vector3(7.5, 1.05, 0.55), cor(Color(0.12, 0.12, 0.14)))  # cadeira de jogador
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.09, 1.0, 0.12), Vector3(7.5 + l * 0.27, 1.05, 0.56), cor(Color(0.85, 0.15, 0.2)))
	caixa(f, Vector3(0.56, 0.12, 0.52), Vector3(7.5, 0.42, 0.85), cor(Color(0.12, 0.12, 0.14)))
	cilindro(f, 0.05, 0.36, Vector3(7.5, 0.2, 0.85), cor(Color(0.4, 0.4, 0.42)))
	lista.append(Rect2(6.45, 0.45, 2.1, 1.45))
	cilindro(f, 0.045, 0.1, Vector3(7.2, 0.84, 2.0), cor(Color(0.95, 0.95, 0.95)))   # caneca do melhor filho
	for k in 4:  # latinhas de energético
		cilindro(f, 0.032, 0.13, Vector3(7.75 + k * 0.08, 0.855, 1.98 + 0.05 * (k % 2)), cor([Color(0.2, 0.9, 0.4), Color(0.2, 0.4, 0.9)][k % 2]))
	for k in 3:  # coxinhas
		cilindro(f, 0.045, 0.09, Vector3(7.42 + k * 0.1, 0.845, 2.03), cor(Color(0.86, 0.58, 0.26)), Vector3.ZERO, 0.006)
	caixa(f, Vector3(0.1, 0.22, 0.07), Vector3(6.62, 0.9, 1.95), cor(Color(0.8, 0.2, 0.2)))   # robozinho de lata
	caixa(f, Vector3(0.13, 0.1, 0.1), Vector3(6.62, 1.06, 1.95), cor(Color(0.75, 0.78, 0.82)))
	caixa(f, Vector3(2.3, 1.2, 0.05), Vector3(7.5, 2.4, 0.04), cor(Color(0.96, 0.96, 0.95), 1.0))
	no.add_child(letreiro("NÃO  →  ligar de novo\nTALVEZ  →  ligar de novo\nSIM  →  $$$", 0.0036, Vector3(7.5, 2.42, 0.1), Color(0.12, 0.30, 0.55)))
	for c in [[-0.4, 3.0, "SORRIA: O ROBÔ\nNÃO CANSA", Color(0.95, 0.80, 0.30)], [1.3, 2.35, "QUEM PERGUNTA\nNÃO BATE META", Color(0.85, 0.42, 0.35)]]:
		caixa(f, Vector3(1.1, 0.62, 0.03), Vector3(c[0], c[1] - 0.3, 0.03), cor(c[3]), Vector3(0, 0, 0.04 if c[0] < 0.0 else -0.05))
		var l := letreiro(c[2], 0.0027, Vector3(c[0], c[1] - 0.3, 0.06), Color(0.15, 0.1, 0.1))
		l.rotation.z = 0.04 if c[0] < 0.0 else -0.05
		no.add_child(l)
	# caixas de pizza, ventilador e papel por todo lado
	for k in 5:
		caixa(f, Vector3(0.42, 0.045, 0.42), Vector3(1.75, 0.03 + k * 0.047, 3.35), cor(Color(0.86, 0.78, 0.66) if k % 2 else Color(0.80, 0.70, 0.56)), Vector3(0, k * 0.35, 0))
	lista.append(Rect2(1.5, 3.1, 0.5, 0.5))
	for k in 46:
		caixa(f, Vector3(0.2, 0.004, 0.28), Vector3(-8.2 + fmod(k * 3.77, 16.8), 0.006 + 0.0006 * k, 0.9 + fmod(k * 1.31, 3.6)), cor([Color(0.95, 0.94, 0.88), Color(0.90, 0.88, 0.80), Color(0.98, 0.93, 0.70)][k % 3]), Vector3(0, k * 1.1, 0))
	# mais bagunça: pilhas de papel, bolas amassadas, copos, marmita e saco de lixo
	for p in [[-5.75, 0.5, 15], [-1.75, 0.3, 22], [-0.95, 0.3, 12], [1.95, 0.45, 18], [6.3, 0.35, 20], [8.9, 0.5, 26]]:
		for k in p[2]:
			caixa(f, Vector3(0.24, 0.035, 0.32), Vector3(p[0] + 0.02 * sin(k * 2.3), 0.02 + k * 0.035, p[1] + 0.015 * cos(k * 1.7)), cor(Color(0.94, 0.92, 0.85) if k % 4 else Color(0.80, 0.66, 0.44)), Vector3(0, 0.22 * sin(k * 1.9), 0))
	for k in 34:
		bola(f, 0.04 + 0.012 * (k % 3), Vector3(-8.4 + fmod(k * 2.63, 17.0), 0.04, 0.5 + fmod(k * 1.77, 3.9)), cor(Color(0.93, 0.92, 0.87) if k % 3 else Color(0.97, 0.90, 0.58)))
	for k in 18:  # copos tombados
		cilindro(f, 0.03, 0.09, Vector3(-7.6 + fmod(k * 3.19, 15.8), 0.035, 0.7 + fmod(k * 1.13, 3.6)), cor([Color(0.97, 0.97, 0.95), Color(0.80, 0.30, 0.22), Color(0.86, 0.76, 0.60)][k % 3]), Vector3(PI / 2.0, k * 1.3, 0), 0.04)
	for q in [[-7.9, 0.45, 0.3], [-1.35, 0.32, 0.24], [4.0, 2.05, 0.34], [6.05, 0.4, 0.26]]:
		bola(f, q[2], Vector3(q[0], q[2] * 0.7, q[1]), cor(Color(0.16, 0.17, 0.20))).scale = Vector3(1.0, 0.85, 1.0)
		cilindro(f, 0.04, 0.12, Vector3(q[0], q[2] * 1.55, q[1]), cor(Color(0.2, 0.21, 0.25)))
	lista.append(Rect2(3.75, 1.8, 0.5, 0.5))
	for m in [[-3.35, 1.2], [0.9, 1.25]]:  # marmita e caixa de pizza em cima das mesas
		caixa(f, Vector3(0.24, 0.05, 0.18), Vector3(m[0], 0.80, m[1]), cor(Color(0.80, 0.82, 0.84)), Vector3(0, 0.4, 0))
		caixa(f, Vector3(0.18, 0.02, 0.12), Vector3(m[0], 0.83, m[1]), cor(Color(0.86, 0.70, 0.42)), Vector3(0, 0.4, 0))
	_caixas(f, [[Vector3(-7.95, 0, 4.0), 0.55, 0.9], [Vector3(-1.5, 0, 4.25), 0.6, 0.25], [Vector3(-0.9, 0, 4.3), 0.45, 0.8], [Vector3(-1.4, 0.45, 4.25), 0.42, 1.2], [Vector3(-5.75, 0.0, 4.35), 0.5, 0.35], [Vector3(6.1, 0, 4.3), 0.5, 0.5]])
	lista.append(Rect2(-1.85, 3.95, 1.25, 0.6))
	lista.append(Rect2(-6.0, 4.1, 0.5, 0.5))
	lista.append(Rect2(5.85, 4.05, 0.5, 0.5))
	for k in 3:  # um pedaço de papelão aberto no chão
		caixa(f, Vector3(1.1, 0.008, 0.7), Vector3([-7.5, 3.2, 6.9][k], 0.012, [3.2, 3.4, 3.7][k]), cor(Color(0.70, 0.53, 0.35)), Vector3(0, k * 0.8 + 0.3, 0))
	rato = Node3D.new()
	bola(rato, 0.06, Vector3(0, 0.05, 0), cor(Color(0.40, 0.36, 0.34), 1.0)).scale = Vector3(1.6, 0.85, 0.85)
	bola(rato, 0.035, Vector3(-0.1, 0.055, 0), cor(Color(0.46, 0.41, 0.39), 1.0))
	caixa(rato, Vector3(0.2, 0.012, 0.012), Vector3(0.18, 0.04, 0), cor(Color(0.80, 0.56, 0.54), 1.0))
	for l in [-0.025, 0.025]:
		bola(rato, 0.016, Vector3(-0.09, 0.09, l), cor(Color(0.80, 0.56, 0.54), 1.0))
	no.add_child(rato)
	for x in [-5.6, -0.6, 3.6, 7.8]:
		_luz_fria(no, x, 1.5, 3.25, 4.4, 2.1 if x == 3.6 else -1.0)
	luzes_da_sala["central"] = [[Vector3(-4.0, 2.9, 2.8), Color(0.85, 1.0, 0.9) * 0.4], [Vector3(4.5, 2.9, 2.8), Color(0.85, 1.0, 0.9) * 0.4]]
	return _fechar_comodo(no, f)


## O escritório do detetive: poltrona, rádio, telefone e um computador teimoso.
func gabinete(lista: Array) -> Node3D:
	var no := _comodo(10.0, 3.8, Color(0.44, 0.36, 0.30), Color(0.36, 0.23, 0.15), [Color(0.46, 0.32, 0.21), "tabua"])
	var f := Node3D.new()
	# porta com vidro fosco
	caixa(f, Vector3(1.2, 2.4, 0.08), Vector3(-4.1, 1.2, 0.04), cor(Color(0.34, 0.21, 0.13)))
	caixa(f, Vector3(0.8, 1.0, 0.04), Vector3(-4.1, 1.65, 0.09), cor(Color(0.86, 0.82, 0.66), 0.9))
	bola(f, 0.05, Vector3(-3.66, 1.05, 0.13), cor(Color(0.80, 0.62, 0.28)))
	var l := letreiro("DETETIVE", 0.0034, Vector3(-4.1, 1.7, 0.12), Color(0.28, 0.20, 0.14))
	l.rotation.y = PI  # a placa é lida por quem está lá fora
	no.add_child(l)
	# janela: de noite, o letreiro da rua; de manhã, o sol
	noite_la_fora = Node3D.new()
	no.add_child(noite_la_fora)
	placa(noite_la_fora, Vector2(2.0, 1.6), Vector3(0.35, 1.95, 0.025), cor(Color(0.09, 0.10, 0.22), 1.0))
	for k in 16:
		caixa(noite_la_fora, Vector3(0.05, 0.07, 0.01), Vector3(-0.5 + fmod(k * 0.53, 1.7), 1.3 + fmod(k * 0.37, 0.9), 0.035), cor(Color(1.0, 0.85, 0.5), 1.0))
	placa(noite_la_fora, Vector2(3.0, 2.4), Vector3(0.5, 1.9, 0.05), halo(Color(0.95, 0.35, 0.6, 0.30)))
	placa(noite_la_fora, Vector2(4.0, 3.0), Vector3(0.3, 0.03, 1.8), halo(Color(0.5, 0.55, 1.0, 0.20)), Vector3(-PI / 2.0, 0, 0))
	dia_la_fora = Node3D.new()
	no.add_child(dia_la_fora)
	placa(dia_la_fora, Vector2(2.0, 1.6), Vector3(0.35, 1.95, 0.025), cor(Color(0.98, 0.86, 0.66), 1.0))
	for k in 4:
		caixa(dia_la_fora, Vector3(0.4, 0.5 + 0.2 * (k % 3), 0.01), Vector3(-0.4 + k * 0.48, 1.4 + 0.1 * (k % 3), 0.035), cor(Color(0.72, 0.56, 0.50), 1.0))
	placa(dia_la_fora, Vector2(4.4, 3.6), Vector3(0.2, 0.03, 2.0), halo(Color(1.0, 0.82, 0.5, 0.5)), Vector3(-PI / 2.0, 0, 0))
	dia_la_fora.visible = false
	var m := cor(Color(0.30, 0.19, 0.12))
	for x in [-0.68, 0.35, 1.38]:
		caixa(f, Vector3(0.07, 1.7, 0.08), Vector3(x, 1.95, 0.07), m)
	for y in [1.12, 1.95, 2.78]:
		caixa(f, Vector3(2.2, 0.07, 0.1), Vector3(0.35, y, 0.07), m)
	for k in 5:  # persiana torta
		caixa(f, Vector3(1.95, 0.03, 0.09), Vector3(0.35, 2.7 - k * 0.09, 0.14), cor(Color(0.74, 0.68, 0.54)), Vector3(0.5, 0, 0.02 * k))
	# poltrona, tapete, abajur e o rádio na mesinha
	_poltrona(no, Vector3(-1.5, 0, 1.45))
	lista.append(Rect2(-2.05, 0.85, 1.1, 1.05))
	caixa(f, Vector3(3.4, 0.02, 2.0), Vector3(-1.2, 0.01, 2.3), cor(Color(0.42, 0.16, 0.16)))
	caixa(f, Vector3(3.0, 0.02, 1.6), Vector3(-1.2, 0.015, 2.3), cor(Color(0.52, 0.24, 0.20)))
	cilindro(f, 0.3, 0.04, Vector3(-0.3, 0.55, 1.35), cor(Color(0.42, 0.27, 0.16)))
	cilindro(f, 0.04, 0.54, Vector3(-0.3, 0.27, 1.35), cor(Color(0.34, 0.21, 0.13)))
	lista.append(Rect2(-0.6, 1.05, 0.6, 0.6))
	caixa(f, Vector3(0.44, 0.28, 0.18), Vector3(-0.3, 0.71, 1.33), cor(Color(0.52, 0.30, 0.16)))   # rádio de madeira
	caixa(f, Vector3(0.2, 0.18, 0.02), Vector3(-0.4, 0.71, 1.43), cor(Color(0.78, 0.66, 0.44)))
	caixa(f, Vector3(0.14, 0.06, 0.02), Vector3(-0.19, 0.76, 1.43), cor(Color(1.0, 0.86, 0.5), 1.0))
	for x in [-0.23, -0.15]:
		cilindro(f, 0.022, 0.03, Vector3(x, 0.65, 1.43), cor(Color(0.85, 0.78, 0.6)), Vector3(PI / 2.0, 0, 0))
	caixa(f, Vector3(0.01, 0.5, 0.01), Vector3(-0.12, 1.06, 1.3), cor(Color(0.8, 0.8, 0.84)), Vector3(0, 0, -0.35))
	luz_do_radinho = placa(no, Vector2(0.9, 0.7), Vector3(-0.2, 0.75, 1.47), halo(Color(1.0, 0.72, 0.3, 0.8)))
	cilindro(f, 0.16, 0.03, Vector3(-2.5, 0.015, 1.0), cor(Color(0.25, 0.2, 0.16)))
	cilindro(f, 0.02, 1.6, Vector3(-2.5, 0.8, 1.0), cor(Color(0.60, 0.46, 0.24)))
	cilindro(f, 0.26, 0.3, Vector3(-2.5, 1.72, 1.0), cor(Color(1.0, 0.86, 0.58), 1.0), Vector3.ZERO, 0.15)
	lista.append(Rect2(-2.65, 0.85, 0.3, 0.3))
	for h in [[Vector3(-2.5, 1.7, 1.1), 3.2, 0.5, 0.0], [Vector3(-2.0, 0.04, 1.8), 5.0, 0.34, -PI / 2.0]]:
		placa(no, Vector2(h[1], h[1]), h[0], halo(Color(1.0, 0.72, 0.36, h[2])), Vector3(h[3], 0, 0))
	# mesa de trabalho: computador, telefone, pilha de casos
	_mesa(f, Vector3(2.7, 0, 1.0), Vector3(1.9, 0.76, 0.8), Color(0.40, 0.26, 0.16))
	lista.append(Rect2(1.7, 0.55, 2.0, 0.9))
	var bege := Color(0.74, 0.70, 0.58)
	caixa(f, Vector3(0.56, 0.48, 0.42), Vector3(2.95, 1.1, 0.85), cor(bege))
	caixa(f, Vector3(0.5, 0.03, 0.17), Vector3(2.95, 0.81, 1.2), cor(bege.darkened(0.12)))
	tela_do_pc = placa(no, Vector2(0.42, 0.33), Vector3(2.95, 1.13, 1.068), cor(Color(0.55, 0.78, 0.95), 1.0))
	placa(no, Vector2(1.9, 1.5), Vector3(2.95, 1.1, 1.12), halo(Color(0.45, 0.75, 1.0, 0.3)))
	caixa(f, Vector3(0.28, 0.09, 0.22), Vector3(2.15, 0.84, 1.1), cor(Color(0.14, 0.13, 0.14)))   # telefone preto
	caixa(f, Vector3(0.34, 0.05, 0.07), Vector3(2.15, 0.93, 1.06), cor(Color(0.18, 0.17, 0.18)))
	cilindro(f, 0.055, 0.02, Vector3(2.15, 0.895, 1.15), cor(Color(0.9, 0.88, 0.8)), Vector3(0.5, 0, 0))
	for k in 6:
		caixa(f, Vector3(0.32, 0.035, 0.24), Vector3(3.45, 0.81 + k * 0.037, 1.0), cor([Color(0.86, 0.74, 0.5), Color(0.72, 0.58, 0.38)][k % 2]), Vector3(0, 0.15 * sin(k * 2.0), 0))
	# quadro de cortiça com barbante vermelho
	caixa(f, Vector3(1.9, 1.15, 0.05), Vector3(2.75, 2.35, 0.03), cor(Color(0.34, 0.21, 0.13)))
	caixa(f, Vector3(1.78, 1.03, 0.05), Vector3(2.75, 2.35, 0.045), cor(Color(0.76, 0.60, 0.40)))
	for k in 8:
		caixa(f, Vector3(0.2, 0.26, 0.01), Vector3(2.1 + (k % 4) * 0.43, 2.58 - (k / 4) * 0.45, 0.08), cor([Color(0.94, 0.92, 0.84), Color(0.98, 0.90, 0.55), Color(0.80, 0.88, 0.94)][k % 3]), Vector3(0, 0, 0.12 * sin(k * 3.0)))
	for q in [[2.3, 2.5, 0.5, -0.4], [2.75, 2.35, 0.62, 0.7], [3.2, 2.4, 0.5, -0.6]]:
		caixa(f, Vector3(q[2], 0.012, 0.01), Vector3(q[0], q[1], 0.1), cor(Color(0.85, 0.12, 0.14)), Vector3(0, 0, q[3]))
	# arquivo, cabideiro com o chapéu que ele não usa
	caixa(f, Vector3(0.62, 1.35, 0.55), Vector3(4.45, 0.67, 0.4), cor(Color(0.36, 0.42, 0.38)))
	for k in 3:
		caixa(f, Vector3(0.54, 0.38, 0.03), Vector3(4.45, 0.26 + k * 0.43, 0.69), cor(Color(0.42, 0.49, 0.44)))
		caixa(f, Vector3(0.16, 0.04, 0.04), Vector3(4.45, 0.3 + k * 0.43, 0.71), cor(Color(0.82, 0.76, 0.55)))
	lista.append(Rect2(4.1, 0.0, 0.7, 0.75))
	cilindro(f, 0.03, 1.8, Vector3(-3.1, 0.9, 0.35), cor(Color(0.36, 0.22, 0.14)))
	for k in 4:
		caixa(f, Vector3(0.3, 0.03, 0.03), Vector3(-3.1, 1.72, 0.35), cor(Color(0.36, 0.22, 0.14)), Vector3(0, k * PI / 4.0, 0.25))
	cilindro(f, 0.19, 0.02, Vector3(-3.1, 1.84, 0.35), cor(Color(0.30, 0.28, 0.27)))
	cilindro(f, 0.12, 0.13, Vector3(-3.1, 1.91, 0.35), cor(Color(0.30, 0.28, 0.27)), Vector3.ZERO, 0.1)
	lista.append(Rect2(-3.25, 0.2, 0.3, 0.3))
	luzes_da_sala["gabinete"] = [[Vector3(-2.3, 1.7, 1.6), Color(1.0, 0.78, 0.48) * 0.5], [Vector3(2.9, 1.2, 1.8), Color(0.55, 0.78, 1.0) * 0.4]]
	return _fechar_comodo(no, f)
