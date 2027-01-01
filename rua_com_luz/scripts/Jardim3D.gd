class_name Jardim3D
extends Museu3D
## O Jardim das Araucárias, da Fase 6, ao nascer do sol: portal, canteiros em
## desenho francês, chafariz, labirinto de buxo, orelhão e a estufa de ferro
## branco. Inspirado em Curitiba, com desenho próprio. Também monta a estufa por
## dentro, com a tenda da Zaíra, e o mirante da torre de telefonia.

const CHAFARIZ := Vector3(0, 0.16, -103.0)
const LABIRINTO := Vector3(8.1, 0.16, -121.0)
const ORELHAO := Vector3(-5.2, 0.16, -124.0)
const ESTUFA := Vector3(0, 0.9, -146.0)
const PORTA_DA_ESTUFA := 139.0

var gotas: Array = []
var leds_da_torre: Array = []
var gralha: Node3D
var _rosto_da_maquina: Array = []


func altura(p: Vector3) -> float:
	return 0.16 + 0.55 * clampf((-p.z - 136.0) / 2.6, 0.0, 1.0)


func limitar(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -6.9, 11.0), p.y, clampf(p.z, -PORTA_DA_ESTUFA, -(INICIO + 0.4)))


## De manhã cedo, tudo puxa para o dourado claro.
func cor(c: Color, brilho := 0.0) -> StandardMaterial3D:
	return super(Color(minf(c.r * 1.08, 1.05), c.g * 0.98, c.b * 0.84, c.a) if _quente and brilho == 0.0 else c, brilho)


func _piso(nome: String) -> StandardMaterial3D:
	var novo := not _mat.has(nome)
	var m := super(nome)
	if novo and nome in ["largo", "grama", "mosaico"]:
		m.albedo_color = Color(1.25, 1.14, 1.0) if nome != "grama" else Color(1.15, 1.12, 0.86)
	return m


func piscar(t: float, dentro: bool) -> void:
	piscar_tenda(t, dentro)
	if dentro:
		return
	for i in gotas.size():  # a água do chafariz sobe e cai
		var k := fmod(t * 0.8 + i / float(gotas.size()), 1.0)
		var a := i * 2.4
		gotas[i].position = CHAFARIZ + Vector3(sin(a) * k * 0.95, 1.5 + 3.2 * k - 4.4 * k * k, cos(a) * k * 0.95)
	gralha.rotation = Vector3(0.18 * maxf(0.0, sin(t * 2.6)), 0.6 + 0.9 * sin(t * 0.5), 0)


func animar(lugar: String, t: float, ligados := true) -> void:
	super(lugar, t, ligados)
	if lugar == "mirante":
		for i in leds_da_torre.size():
			leds_da_torre[i].visible = ligados and sin(t * (2.0 + i * 1.3) + i) > -0.3
		for b in _rosto_da_maquina:
			b[0].visible = ligados
			b[0].scale.y = 0.2 + 0.8 * absf(sin(t * 2.3 + b[1] * 0.8) * sin(t * 0.9 + b[1] * 0.37))


# ---------------------------------------------------------------- fora

func _ceu() -> void:
	_pintar_ceu(Color(0.46, 0.62, 0.86), Color(1.0, 0.84, 0.66), Color(1.0, 0.90, 0.82), 0.25)
	placa(self, Vector2(90, 70), Vector3(-46, 16, -255), halo(Color(1.0, 0.86, 0.55, 0.9)))


func _montar_tudo(no: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 66
	_tapete(no, -60.0, 50.0, 60.0, 200.0, 0.13, "grama", 4.0)
	_tapete(no, -7.2, 74.0, 3.4, 92.0, 0.155, "largo", 3.0)
	_tapete(no, -2.4, 92.0, 2.4, 137.0, 0.16, "largo", 3.0)
	_tapete(no, -5.4, 98.2, 5.4, 107.8, 0.163, "largo", 3.0)
	_tapete(no, -1.1, 74.0, 1.1, 98.6, 0.17, "mosaico", 2.2)
	_tapete(no, -1.1, 107.0, 1.1, 136.0, 0.17, "mosaico", 2.2)
	_tapete(no, -7.0, 120.5, -2.4, 127.5, 0.158, "largo", 3.0)
	_tapete(no, 2.4, 117.5, 5.2, 120.5, 0.158, "largo", 3.0)
	_tapete(no, -14.6, 50.0, -9.7, 124.0, 0.14, "asfalto", 4.0)
	caixa(no, Vector3(0.3, 0.3, 74.0), Vector3(-9.6, 0.05, -87.0), cor(Color(0.66, 0.66, 0.66)))
	_tubo(no, TUBO)
	_biarticulado(no, Vector3(-11.2, 0.0, -90.0))
	portas["onibus"] = Vector3(-6.85, 0, TUBO.z)
	# portal de ferro branco em arco
	var ferro := cor(Color(0.96, 0.97, 0.97))
	for l in [-1.0, 1.0]:
		caixa(no, Vector3(0.7, 3.4, 0.7), Vector3(l * 3.1, 1.8, -93.2), cor(Color(0.90, 0.86, 0.78)))
		bola(no, 0.34, Vector3(l * 3.1, 3.75, -93.2), cor(Color(0.30, 0.52, 0.28)))
		barreiras.append(Rect2(l * 3.1 - 0.4, -93.6, 0.8, 0.8))
	for k in 3:
		_arco(_em(no, Vector3(0, 3.2, -93.2), PI / 2.0), Vector3.ZERO, 2.85 - k * 0.22, 1.7 - k * 0.22, ferro)
	# canteiros: quatro perto do chafariz e quatro no caminho da estufa
	for l in [-1.0, 1.0]:
		_canteiro(no, Vector3(l * 9.6, 0.16, -99.6), rng)
		_canteiro(no, Vector3(l * 9.6, 0.16, -108.6), rng)
		if l < 0.0:
			_canteiro(no, Vector3(-13.4, 0.16, -117.4), rng)
		_canteiro(no, Vector3(l * 19.0, 0.16, -104.0), rng)
		for k in 8:  # cercas baixas dos dois lados do caminho
			var s := 110.5 + k * 3.2
			if (l < 0.0 and s > 119.0 and s < 128.5) or (l > 0.0 and s > 115.5 and s < 121.8):
				continue
			caixa(no, Vector3(0.45, 0.5, 2.7), Vector3(l * 2.9, 0.4, -s), cor(Color(0.24, 0.44, 0.24)))
			barreiras.append(Rect2(l * 2.9 - 0.25, -s - 1.35, 0.5, 2.7))
	_chafariz(no)
	_labirinto(no)
	_orelhao(no)
	_mesa_do_piquenique(no)
	_assento(no, Vector3(3.3, 0.16, -78.6), -PI / 2.0)
	_assento(no, Vector3(-4.9, 0.16, -100.6), PI / 2.0)
	_assento(no, Vector3(4.9, 0.16, -105.6), -PI / 2.0)
	for p in [[3.1, 90.5], [-2.95, 109.2], [2.95, 131.5], [-2.95, 131.5]]:
		_lampiao(no, p[0], p[1])
	_estufa(no, ESTUFA)
	portas["estufa"] = Vector3(0, 0, -PORTA_DA_ESTUFA)
	for p in [[-15.5, 97.0], [16.0, 92.0], [-22.0, 118.0], [21.0, 124.0], [-28.0, 104.0], [30.0, 110.0], [-19.0, 136.0], [20.0, 139.0]]:
		_araucaria(no, p[1], p[0], rng)
	for p in [[6.4, 86.0], [-6.2, 112.4], [7.0, 131.6], [-6.4, 133.8]]:
		_cerejeira(no, p[0], p[1], rng)
	for i in 40:
		var q := Vector3(-110.0 + i * 5.6, 0, -186.0 - 6.0 * (i % 4))
		cilindro(no, 4.2, 10.0 + 2.5 * (i % 3), q + Vector3(0, 2.0, 0), cor([Color(0.24, 0.42, 0.26), Color(0.30, 0.48, 0.28)][i % 2]), Vector3.ZERO, 0.5)
	for i in 11:
		var x := -110.0 + i * 22.0
		if absf(x - 40.0) > 14.0:
			caixa(no, Vector3(11, 46, 11), Vector3(x, rng.randf_range(-8.0, 3.0), -226.0), cor([Color(0.72, 0.68, 0.72), Color(0.80, 0.72, 0.68), Color(0.64, 0.64, 0.72)][i % 3]), Vector3(0, i * 0.3, 0))
	_torre(no, Vector3(33.0, 0, -205.0))


## Canteiro de buxo com um losango e uma bola de flores no meio.
func _canteiro(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	var buxo := cor(Color(0.20, 0.40, 0.22))
	var claro := cor(Color(0.32, 0.54, 0.28))
	var flores := [Color(0.94, 0.30, 0.36), Color(0.98, 0.82, 0.28), Color(0.96, 0.94, 0.92), Color(0.80, 0.42, 0.82)]
	for d in [[Vector3(0, 0.25, -3.9), 8.0, 0.0], [Vector3(0, 0.25, 3.9), 8.0, 0.0], [Vector3(-4.0, 0.25, 0), 7.8, PI / 2.0], [Vector3(4.0, 0.25, 0), 7.8, PI / 2.0]]:
		caixa(no, Vector3(d[1], 0.5, 0.4), c + d[0], buxo, Vector3(0, d[2], 0))
	for k in 4:
		var g := PI / 4.0 + k * PI / 2.0
		caixa(no, Vector3(3.9, 0.4, 0.3), c + Vector3(sin(g) * 1.95, 0.2, cos(g) * 1.95), claro, Vector3(0, g, 0))
	for k in 22:
		var g := k * 2.4
		var r := 1.25 * sqrt(k / 22.0)
		bola(no, 0.17, c + Vector3(sin(g) * r, 0.16, cos(g) * r), cor(flores[k % 4]))
	for l in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			for k in 5:
				bola(no, 0.15, c + Vector3(l * (2.6 + rng.randf() * 0.9), 0.14, z * (2.5 + rng.randf() * 0.9)), cor(flores[(k + int(l + z)) % 4]))
	barreiras.append(Rect2(c.x - 4.2, c.z - 4.1, 8.4, 8.2))


func _chafariz(no: Node3D) -> void:
	var pedra := cor(Color(0.86, 0.82, 0.74))
	var agua := cor(Color(0.52, 0.74, 0.86), 0.9)
	cilindro(no, 1.75, 0.5, CHAFARIZ + Vector3(0, 0.25, 0), pedra)
	cilindro(no, 1.55, 0.04, CHAFARIZ + Vector3(0, 0.5, 0), agua)
	cilindro(no, 0.22, 1.2, CHAFARIZ + Vector3(0, 0.9, 0), pedra, Vector3.ZERO, 0.14)
	cilindro(no, 0.3, 0.2, CHAFARIZ + Vector3(0, 1.45, 0), pedra, Vector3.ZERO, 0.8)
	cilindro(no, 0.72, 0.03, CHAFARIZ + Vector3(0, 1.55, 0), agua)
	barreiras.append(Rect2(-1.75, CHAFARIZ.z - 1.75, 3.5, 3.5))


## Labirinto de buxo. O Rodgers está lá dentro, e só a cabeça aparece.
func _labirinto(no: Node3D) -> void:
	var v := cor(Color(0.20, 0.42, 0.22))
	var w := cor(Color(0.27, 0.50, 0.26))
	var l := _em(no, LABIRINTO)
	for p in [[0.0, -3.0, 5.8, 0.0], [0.0, 3.0, 5.8, 0.0], [-2.9, 0.9, 4.2, 1.0], [2.9, 0.0, 6.0, 1.0], [-0.6, -1.5, 3.4, 0.0], [0.7, 1.5, 3.4, 0.0], [-1.0, 0.7, 1.5, 1.0], [1.3, -0.6, 1.7, 1.0]]:
		var giro: float = PI / 2.0 if p[3] == 1.0 else 0.0
		caixa(l, Vector3(p[2], 1.12, 0.5), Vector3(p[0], 0.56, p[1]), v, Vector3(0, giro, 0))
		caixa(l, Vector3(p[2] - 0.1, 0.06, 0.42), Vector3(p[0], 1.13, p[1]), w, Vector3(0, giro, 0))
	for q in [Vector3(-2.9, 1.3, -3.0), Vector3(-2.9, 1.3, 3.0), Vector3(2.9, 1.3, -3.0), Vector3(2.9, 1.3, 3.0)]:
		bola(l, 0.34, q, w)
	barreiras.append(Rect2(LABIRINTO.x - 3.2, LABIRINTO.z - 3.3, 6.4, 6.6))


## Orelhão azul, desses de ovo. Ainda aceita ficha.
func _orelhao(no: Node3D) -> void:
	var o := _em(no, ORELHAO, PI / 2.0)
	var azul := cor(Color(0.16, 0.42, 0.74))
	cilindro(o, 0.06, 2.0, Vector3(0, 1.0, -0.6), cor(Color(0.55, 0.56, 0.60)))
	for k in 9:  # a casca em fatias
		var a := -1.9 + k * 0.475
		caixa(o, Vector3(0.28, 1.16, 0.05), Vector3(sin(a) * 0.52, 1.70, -cos(a) * 0.52), azul, Vector3(0, -a, 0))
	_abobada(o, Vector3(0, 2.1, 0), 0.0, 0.55, 0.42, azul)
	caixa(o, Vector3(0.3, 0.42, 0.16), Vector3(0, 1.45, -0.36), cor(Color(0.28, 0.30, 0.34)))
	caixa(o, Vector3(0.07, 0.3, 0.08), Vector3(-0.1, 1.48, -0.25), cor(Color(0.10, 0.10, 0.12)))
	for k in 9:
		caixa(o, Vector3(0.03, 0.03, 0.02), Vector3(0.02 + (k % 3) * 0.045, 1.55 - (k / 3) * 0.05, -0.27), cor(Color(0.92, 0.92, 0.90)))
	barreiras.append(Rect2(ORELHAO.x - 0.6, ORELHAO.z - 0.6, 1.0, 1.2))


func _mesa_do_piquenique(no: Node3D) -> void:
	var m := _em(no, Vector3(-5.0, 0.16, -116.0))
	_mesa(m, Vector3.ZERO, Vector3(1.9, 0.76, 0.9), Color(0.96, 0.94, 0.90))
	for k in 6:
		caixa(m, Vector3(0.16, 0.012, 0.92), Vector3(-0.8 + k * 0.32, 0.795, 0), cor(Color(0.88, 0.26, 0.28)))
	cilindro(m, 0.16, 0.2, Vector3(-0.55, 0.9, 0.1), cor(Color(0.52, 0.32, 0.20)))
	bola(m, 0.13, Vector3(-0.55, 0.98, 0.1), cor(Color(0.66, 0.40, 0.22)))
	cilindro(m, 0.09, 0.3, Vector3(0.1, 0.95, -0.15), cor(Color(0.80, 0.84, 0.88)))
	for k in 4:
		cilindro(m, 0.035, 0.08, Vector3(0.35 + (k % 2) * 0.14, 0.84, 0.05 + (k / 2) * 0.14), cor(Color(0.98, 0.98, 0.96)))
	cilindro(m, 0.2, 0.05, Vector3(0.7, 0.82, -0.15), cor(Color(0.98, 0.98, 0.96)))
	for k in 6:
		bola(m, 0.05, Vector3(0.7 + sin(k * 1.05) * 0.1, 0.87, -0.15 + cos(k * 1.05) * 0.1), cor(Color(0.56, 0.28, 0.16)))
	barreiras.append(Rect2(-6.0, -116.5, 2.0, 1.0))


## Cerejeira florida.
func _cerejeira(no: Node3D, x: float, s: float, rng: RandomNumberGenerator) -> void:
	var a := _em(no, Vector3(x, 0.16, -s), rng.randf() * TAU)
	var tronco := cor(Color(0.36, 0.25, 0.22))
	cilindro(a, 0.13, 1.9, Vector3(0, 0.95, 0), tronco, Vector3(0.05, 0, 0.04), 0.09)
	for g in [[0.5, 0.4], [-0.5, 2.1], [0.45, 4.0]]:
		cilindro(a, 0.06, 1.3, Vector3(sin(g[1]) * 0.4, 2.2, cos(g[1]) * 0.4), tronco, Vector3(cos(g[1]) * 0.7, 0, -sin(g[1]) * 0.7), 0.03)
	var tons := [Color(0.96, 0.66, 0.74), Color(1.0, 0.78, 0.84), Color(0.90, 0.56, 0.68)]
	for i in 13:
		var g := i * 2.4
		var r := 1.3 * sqrt((i + 0.5) / 13.0)
		bola(a, [0.48, 0.58, 0.66][i % 3], Vector3(sin(g) * r, 2.9 + 0.6 * cos(r * 1.1) + rng.randf_range(-0.2, 0.2), cos(g) * r), cor(tons[i % 3]))
	for i in 34:
		var g := rng.randf() * TAU
		var r := 2.3 * sqrt(rng.randf())
		caixa(a, Vector3(0.07, 0.006, 0.06), Vector3(sin(g) * r, 0.012, cos(g) * r), cor(tons[i % 3]), Vector3(0, g, 0))
	barreiras.append(Rect2(x - 0.16, -s - 0.16, 0.32, 0.32))


func _coisas_soltas() -> void:
	for i in (8 if leve else 16):
		gotas.append(bola(self, 0.05, CHAFARIZ, cor(Color(0.90, 0.97, 1.0), 1.0)))
	_letreiro_em(Vector3(-6.72, 2.95, TUBO.z), PI / 2.0, [["ESTAÇÃO JARDIM", 0.0052, Vector3.ZERO, Color(0.20, 0.24, 0.32)]])
	var p := _letreiro_em(Vector3(0, 3.9, -93.0), 0.0, [])
	caixa(p, Vector3(3.9, 0.5, 0.08), Vector3.ZERO, cor(Color(0.16, 0.30, 0.20), 1.0))
	p.add_child(letreiro("JARDIM DAS ARAUCÁRIAS", 0.0058, Vector3(0, 0, 0.06), Color(1.0, 0.94, 0.78)))
	gralha = Node3D.new()  # a gralha-azul no alto do labirinto
	gralha.position = LABIRINTO + Vector3(-2.9, 1.66, 3.0)
	add_child(gralha)
	var azul := cor(Color(0.16, 0.36, 0.86), 0.95)
	var preto := cor(Color(0.06, 0.06, 0.09), 0.95)
	bola(gralha, 0.12, Vector3(0, 0.1, 0), azul).scale = Vector3(0.85, 0.9, 1.4)
	bola(gralha, 0.08, Vector3(0, 0.24, 0.12), preto)
	bola(gralha, 0.05, Vector3(0, 0.31, 0.10), preto).scale = Vector3(0.5, 1.2, 1.0)
	caixa(gralha, Vector3(0.025, 0.025, 0.09), Vector3(0, 0.235, 0.21), preto)
	caixa(gralha, Vector3(0.07, 0.02, 0.26), Vector3(0, 0.08, -0.22), azul, Vector3(0.25, 0, 0))
	for s in [-1.0, 1.0]:
		bola(gralha, 0.014, Vector3(s * 0.05, 0.27, 0.17), cor(Color(1.0, 0.9, 0.4), 1.0))
		caixa(gralha, Vector3(0.02, 0.10, 0.2), Vector3(s * 0.1, 0.1, -0.03), cor(Color(0.10, 0.26, 0.70), 0.95), Vector3(0.2, 0, 0))


# ---------------------------------------------------------------- dentro

func _folhagem(f: Node3D, onde: Vector3, alto: float, tom: float) -> void:
	for k in 10:
		var a := k * 2.4
		caixa(f, Vector3(0.18, alto, 0.02), onde + Vector3(sin(a) * alto * 0.26, alto * 0.5, cos(a) * 0.16), cor(Color(0.18 + 0.03 * (k % 3), 0.44 + tom + 0.04 * (k % 3), 0.22)), Vector3(cos(a) * 0.3, a, -sin(a) * 0.6))


## A estufa por dentro: ferro branco, folhas enormes, um laguinho e a tenda.
func estufa(lista: Array) -> Node3D:
	var no := _comodo(18.4, 6.2, Color(0.80, 0.90, 0.88), Color(0.46, 0.60, 0.44), [Color(0.78, 0.72, 0.62), Color(0.72, 0.66, 0.56), "ladrilho"])
	var f := Node3D.new()
	placa(no, Vector2(18.2, 4.6), Vector3(0, 3.6, 0.02), _vidros(_vidraca(), Vector2(9, 1.5)))
	var ferro := cor(Color(0.97, 0.98, 0.98))
	for k in 10:
		cilindro(f, 0.07, 6.0, Vector3(-9.0 + k * 2.0, 3.0, 0.1), ferro)
	for k in 9:
		for i in 8:  # arcos entre as colunas
			var a0 := PI * i / 8.0
			var a1 := PI * (i + 1) / 8.0
			var p0 := Vector2(cos(a0), sin(a0) * 0.8)
			var p1 := Vector2(cos(a1), sin(a1) * 0.8)
			caixa(f, Vector3(0.42, 0.07, 0.07), Vector3(-8.0 + k * 2.0 + (p0.x + p1.x) / 2.0, 4.5 + (p0.y + p1.y) / 2.0, 0.1), ferro, Vector3(0, 0, (p1 - p0).angle()))
	for y in [1.32, 4.5]:
		caixa(f, Vector3(18.2, 0.1, 0.12), Vector3(0, y, 0.1), ferro)
	_vao(no, f, -8.2, 1.3, 0.0, 2.6, Color(0.95, 0.96, 0.96))
	# canteiros elevados com folhagem e flores
	for c in [[-5.2, 3.4], [1.4, 3.6]]:
		caixa(f, Vector3(c[1], 0.5, 0.8), Vector3(c[0], 0.25, 0.6), cor(Color(0.70, 0.56, 0.44)))
		caixa(f, Vector3(c[1] - 0.16, 0.04, 0.66), Vector3(c[0], 0.5, 0.6), cor(Color(0.32, 0.22, 0.16)))
		lista.append(Rect2(c[0] - c[1] / 2.0, 0.0, c[1], 1.05))
		for k in 5:
			_folhagem(f, Vector3(c[0] - c[1] / 2.0 + 0.45 + k * (c[1] - 0.9) / 4.0, 0.5, 0.45), [1.1, 1.7, 1.3, 1.9, 1.2][k], 0.05 * (k % 2))
			bola(f, 0.09, Vector3(c[0] - c[1] / 2.0 + 0.6 + k * (c[1] - 0.9) / 4.0, 0.62, 0.85), cor([Color(0.95, 0.34, 0.44), Color(1.0, 0.82, 0.30), Color(0.85, 0.50, 0.90)][k % 3]))
	# laguinho de vitórias-régias
	cilindro(f, 1.0, 0.3, Vector3(-1.9, 0.15, 1.0), cor(Color(0.80, 0.78, 0.72)))
	cilindro(f, 0.88, 0.03, Vector3(-1.9, 0.31, 1.0), cor(Color(0.30, 0.52, 0.54)))
	for q in [Vector3(-2.2, 0.34, 0.8), Vector3(-1.6, 0.34, 1.2), Vector3(-1.5, 0.34, 0.6)]:
		cilindro(f, 0.24, 0.02, q, cor(Color(0.30, 0.58, 0.30)))
	bola(f, 0.07, Vector3(-2.2, 0.4, 0.8), cor(Color(1.0, 0.72, 0.84)))
	lista.append(Rect2(-2.9, 0.0, 2.0, 1.9))
	# a tenda, armada no meio das plantas
	var roxo := Color(0.50, 0.20, 0.60)
	var cru := Color(0.84, 0.70, 0.56)
	for k in 9:
		var a := -PI / 2.0 + PI * k / 8.0
		caixa(f, Vector3(0.95, 2.3, 0.07), Vector3(6.0 + sin(a) * 2.2, 1.15, 0.2 + cos(a) * 1.3), cor(roxo if k % 2 else cru), Vector3(0, a * 0.8, 0))
	cilindro(f, 2.55, 1.7, Vector3(6.0, 3.1, 0.1), cor(roxo.darkened(0.1)), Vector3.ZERO, 0.12)
	cilindro(f, 2.6, 0.22, Vector3(6.0, 2.28, 0.1), cor(cru.darkened(0.15)))
	caixa(f, Vector3(0.95, 1.9, 0.08), Vector3(6.0, 0.95, 1.56), cor(Color(0.05, 0.03, 0.07)))
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.3, 2.0, 0.1), Vector3(6.0 + l * 0.6, 1.0, 1.62), cor(Color(0.56, 0.22, 0.56)), Vector3(0, 0, l * 0.1))
	lista.append(Rect2(3.9, 0.0, 4.2, 1.62))
	caixa(f, Vector3(1.9, 0.5, 0.08), Vector3(6.0, 2.5, 2.74), cor(Color(0.05, 0.03, 0.08), 1.0), Vector3(0, 0, 0.05))
	var z := letreiro("ZAÍRA", 0.0074, Vector3(6.0, 2.5, 2.8), Color(1.0, 0.45, 0.95))
	z.rotation.z = 0.05
	no.add_child(z)
	placa(no, Vector2(3.6, 2.2), Vector3(6.0, 2.5, 2.85), halo(Color(0.9, 0.35, 0.95, 0.3)))
	# caixas de ferramentas e o tapete enrolado de quem carrega a tenda
	caixa(f, Vector3(0.6, 0.35, 0.4), Vector3(3.5, 0.17, 2.0), cor(Color(0.80, 0.28, 0.22)))
	cilindro(f, 0.14, 1.9, Vector3(8.4, 0.16, 2.4), cor(Color(0.50, 0.24, 0.30)), Vector3(PI / 2.0, 0.3, 0))
	lista.append(Rect2(3.2, 1.8, 0.6, 0.4))
	placa(no, Vector2(16.0, 5.0), Vector3(0, 0.03, 2.6), halo(Color(1.0, 0.95, 0.75, 0.25)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["estufa"] = [[Vector3(-4.0, 3.4, 2.9), Color(1.0, 0.94, 0.78) * 0.4], [Vector3(6.0, 2.4, 2.9), Color(0.9, 0.55, 1.0) * 0.4]]
	return _fechar_comodo(no, f)


## A cidade vista de cima, para o janelão do mirante.
func _cidade_de_cima() -> ImageTexture:
	var im := Image.create(384, 96, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for y in 96:
		for x in 384:
			im.set_pixel(x, y, Color(0.50, 0.66, 0.88).lerp(Color(1.0, 0.86, 0.68), smoothstep(0.0, 38.0, y)))
	for x in 384:  # serra ao longe
		var h := int(36.0 - 6.0 * absf(sin(x * 0.021)) - 3.0 * absf(sin(x * 0.07)))
		im.fill_rect(Rect2i(x, h, 1, 10), Color(0.52, 0.58, 0.74))
	im.fill_rect(Rect2i(0, 42, 384, 54), Color(0.40, 0.56, 0.36))
	for i in 420:  # telhados e prédios, menores no fundo
		var k := i / 420.0
		var y := int(lerpf(42.0, 88.0, k))
		var w := int(lerpf(3.0, 13.0, k)) + rng.randi() % 3
		var h := int(lerpf(3.0, 17.0, k) * rng.randf_range(0.5, 1.3))
		var x := rng.randi() % 384
		var c: Color = [Color(0.84, 0.80, 0.76), Color(0.78, 0.48, 0.38), Color(0.70, 0.74, 0.78), Color(0.90, 0.86, 0.72), Color(0.34, 0.50, 0.32)][rng.randi() % 5]
		c = c.lerp(Color(0.80, 0.74, 0.76), 0.35 * (1.0 - k))
		im.fill_rect(Rect2i(x, y - h, w, h + 3), c)
		if c.g < 0.52 and c.r > 0.5:
			im.fill_rect(Rect2i(x, y - h, w, 2), c.darkened(0.2))
		elif w > 7:
			for wy in range(y - h + 2, y, 3):
				im.fill_rect(Rect2i(x + 2, wy, w - 4, 1), c.darkened(0.3))
	im.fill_rect(Rect2i(74, 56, 34, 12), Color(0.28, 0.46, 0.28))  # a estufa, lá embaixo
	im.fill_rect(Rect2i(81, 57, 20, 5), Color(0.92, 0.97, 0.98))
	for k in 3:
		im.fill_rect(Rect2i(83 + k * 6, 54, 4, 3), Color(0.92, 0.97, 0.98))
	for x in 34:  # e o olho do museu
		var d := int(4.0 * (1.0 - pow((x - 17) / 17.0, 2.0)))
		im.fill_rect(Rect2i(262 + x, 58 - d, 1, d * 2 + 1), Color(0.16, 0.19, 0.24))
	im.fill_rect(Rect2i(276, 62, 6, 5), Color(0.95, 0.76, 0.30))
	return ImageTexture.create_from_image(im)


## O mirante da torre: janelão, as máquinas da Eterna e o sofá das visitas.
func mirante(lista: Array) -> Node3D:
	var no := _comodo(16.4, 3.8, Color(0.34, 0.36, 0.44), Color(0.24, 0.26, 0.34), [Color(0.28, 0.27, 0.34), Color(0.25, 0.24, 0.31), "ladrilho"])
	var f := Node3D.new()
	placa(no, Vector2(16.2, 2.3), Vector3(0, 2.15, 0.02), _papel(_cidade_de_cima(), Color.WHITE))
	var claro := cor(Color(0.86, 0.87, 0.90))
	for k in 9:
		caixa(f, Vector3(0.1, 2.5, 0.12), Vector3(-8.0 + k * 2.0, 2.15, 0.07), claro)
	for y in [0.98, 3.32]:
		caixa(f, Vector3(16.2, 0.12, 0.2), Vector3(0, y, 0.1), claro)
	# elevador
	caixa(f, Vector3(1.4, 2.6, 0.12), Vector3(-7.2, 1.3, 0.14), cor(Color(0.56, 0.58, 0.64)))
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.58, 2.35, 0.05), Vector3(-7.2 + l * 0.31, 1.2, 0.22), cor(Color(0.78, 0.80, 0.84)))
	# os armários de máquinas
	for k in 3:
		var x := -4.9 + k * 0.95
		caixa(f, Vector3(0.88, 2.2, 0.62), Vector3(x, 1.1, 0.5), cor(Color(0.13, 0.14, 0.19)))
		for j in 7:
			caixa(f, Vector3(0.76, 0.2, 0.02), Vector3(x, 0.34 + j * 0.27, 0.82), cor(Color(0.20, 0.22, 0.28)))
	for g in 4:  # luzinhas em grupos, cada grupo uma malha só
		var n := Node3D.new()
		for k in 3:
			for j in 7:
				if (j + k * 2) % 4 == g:
					for i in 4:
						caixa(n, Vector3(0.035, 0.035, 0.015), Vector3(-5.2 + k * 0.95 + i * 0.07, 0.34 + j * 0.27, 0.84), cor([Color(0.3, 1.0, 0.5), Color(1.0, 0.5, 0.9), Color(0.4, 0.8, 1.0), Color(1.0, 0.8, 0.3)][g], 1.0))
		no.add_child(n)
		var junto := fundir(n)
		n.free()
		no.add_child(junto)
		leds_da_torre.append(junto)
	lista.append(Rect2(-5.4, 0.0, 2.9, 0.9))
	# a máquina no centro: uma tela redonda com ondas no lugar do rosto
	cilindro(f, 0.75, 0.4, Vector3(0, 0.2, 0.9), cor(Color(0.20, 0.20, 0.28)))
	cilindro(f, 0.2, 0.9, Vector3(0, 0.8, 0.9), cor(Color(0.28, 0.28, 0.38)))
	cilindro(f, 0.78, 0.12, Vector3(0, 1.85, 0.85), cor(Color(0.70, 0.50, 0.90)), Vector3(PI / 2.0, 0, 0))
	cilindro(f, 0.7, 0.14, Vector3(0, 1.85, 0.86), cor(Color(0.10, 0.06, 0.18)), Vector3(PI / 2.0, 0, 0))
	for k in 15:
		var b := caixa(no, Vector3(0.045, 0.75 * sin(PI * (k + 1) / 16.0), 0.02), Vector3(-0.5 + k * 0.0715, 1.85, 0.95), cor(Color(0.90, 0.70, 1.0), 1.0))
		_rosto_da_maquina.append([b, k])
	placa(no, Vector2(3.2, 3.0), Vector3(0, 1.85, 1.05), halo(Color(0.75, 0.45, 1.0, 0.4)))
	caixa(f, Vector3(2.5, 0.66, 0.05), Vector3(0, 2.88, 0.24), cor(Color(0.12, 0.08, 0.20)))
	no.add_child(letreiro("ETERNA", 0.0056, Vector3(0, 2.97, 0.3), Color(0.92, 0.78, 1.0)))
	no.add_child(letreiro("converse com quem já se foi", 0.0024, Vector3(0, 2.72, 0.3), Color(0.92, 0.88, 1.0)))
	lista.append(Rect2(-0.8, 0.1, 1.6, 1.6))
	# terminal
	_mesa(f, Vector3(2.5, 0, 0.55), Vector3(1.4, 0.78, 0.6), Color(0.70, 0.70, 0.76))
	lista.append(Rect2(1.75, 0.0, 1.5, 0.9))
	_computador(f, Vector3(2.5, 0.81, 0.5), Color(0.35, 1.0, 0.55))
	# sofá e mesinha com os folhetos
	caixa(f, Vector3(2.2, 0.42, 0.85), Vector3(5.8, 0.24, 0.65), cor(Color(0.60, 0.42, 0.70)))
	caixa(f, Vector3(2.2, 0.6, 0.22), Vector3(5.8, 0.72, 0.32), cor(Color(0.54, 0.36, 0.64)))
	for l in [-1.0, 1.0]:
		caixa(f, Vector3(0.22, 0.3, 0.85), Vector3(5.8 + l * 1.05, 0.58, 0.65), cor(Color(0.54, 0.36, 0.64)))
	lista.append(Rect2(4.6, 0.0, 2.4, 1.1))
	caixa(f, Vector3(0.9, 0.05, 0.5), Vector3(5.8, 0.42, 1.75), claro)
	caixa(f, Vector3(0.1, 0.4, 0.1), Vector3(5.8, 0.2, 1.75), claro)
	lista.append(Rect2(5.35, 1.5, 0.9, 0.5))
	_planta(f, Vector3(7.6, 0, 0.6))
	_planta(f, Vector3(4.1, 0, 0.5))
	placa(no, Vector2(12.0, 5.0), Vector3(0, 0.03, 2.4), halo(Color(0.75, 0.6, 1.0, 0.2)), Vector3(-PI / 2.0, 0, 0))
	luzes_da_sala["mirante"] = [[Vector3(0, 1.9, 2.0), Color(0.8, 0.55, 1.0) * 0.45], [Vector3(5.0, 2.6, 2.4), Color(1.0, 0.86, 0.68) * 0.4]]
	return _fechar_comodo(no, f)
