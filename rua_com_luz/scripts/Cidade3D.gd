class_name Cidade3D
extends Jardim3D
## Um pedaço inteiro de cidade para andar de moto, no fim da tarde: cinco ruas
## por cinco, com o museu, o jardim, a torre, o largo, o parque e o prédio velho
## nos seus quarteirões. Inspirado em Curitiba, com desenho próprio. Monta um
## quarteirão por vez (preparar_cidade) e mostra só o que está perto.

const LINHAS := [-160.0, -80.0, 0.0, 80.0, 160.0]   # o meio de cada rua
const MEIA_RUA := 6.5
const CALCADA := 4.0
const LIMITE := 168.5
const FACHADA := 29.5
const VISTA := 185.0

## Onde se desce da moto: [nome, fase, onde, cor]
const LUGARES := [
	["Rua da Dona Lourdes", 1, Vector3(-3.0, 0, 43.0), Color(1.0, 0.55, 0.62)],
	["Calçadão e largo", 2, Vector3(43.0, 0, 77.0), Color(1.0, 0.80, 0.35)],
	["Prédio velho", 3, Vector3(77.0, 0, -40.0), Color(0.60, 0.95, 0.65)],
	["Parque do lago", 4, Vector3(-40.0, 0, -3.0), Color(0.45, 0.75, 1.0)],
	["Museu do Olhar", 5, Vector3(-120.0, 0, 157.0), Color(0.95, 0.60, 1.0)],
	["Jardim das Araucárias", 6, Vector3(-120.0, 0, -83.0), Color(0.55, 1.0, 0.85)],
]

var solidos: Array = []           # Rect2 no chão: nada atravessa
var rampas: Array = []            # {"onde", "giro", "larg", "comp", "alto"}
var pedacos: Array = []           # [nó, centro]
var _ceu_solto: Node3D
var _fila: Array = []


## De onde a moto sai quando se monta nela numa fase: [posição, direção].
static func saida_de(fase: int) -> Array:
	return {1: [Vector3(2.9, 0, 34.0), Vector3(0, 0, -1)], 2: [Vector3(36.0, 0, 82.9), Vector3(1, 0, 0)], 3: [Vector3(82.9, 0, -48.0), Vector3(0, 0, -1)],
		4: [Vector3(-32.0, 0, 2.9), Vector3(1, 0, 0)], 5: [Vector3(-112.0, 0, 162.9), Vector3(1, 0, 0)], 6: [Vector3(-112.0, 0, -77.1), Vector3(1, 0, 0)]}[fase]


func _init() -> void:
	super()
	leve = true
	tom_atlas = Color(2.05, 1.55, 1.38)
	cor_parede = Color(0.58, 0.44, 0.42)


## Fim de tarde: tudo puxa para o rosa e o laranja.
func cor(c: Color, brilho := 0.0) -> StandardMaterial3D:
	return super(Color(minf(c.r * 1.04, 1.1), c.g * 0.88, c.b * 1.0, c.a) if _quente and brilho == 0.0 else c, brilho)


func construir() -> void:
	for j in 4:
		for i in 4:
			_fila.append([i, j])
	for lado in 4:
		for k in 4:
			_fila.append([lado + 10, k])


## Monta o próximo pedaço. Devolve quanto já foi, de 0 a 1.
func preparar_cidade() -> float:
	if _fila.is_empty():
		return 1.0
	if _ceu_solto == null:
		_ceu_da_cidade()
	var f: Array = _fila.pop_front()
	_quente = true
	halo_cheio = false
	var no := Node3D.new()
	add_child(no)
	var meio: Vector3
	barreiras.clear()
	if f[0] < 10:
		meio = Vector3(-120.0 + 80.0 * f[0], 0, -120.0 + 80.0 * f[1])
		_quarteirao_da_cidade(no, f[0], f[1], meio)
	else:
		meio = _beirada(no, f[0] - 10, f[1])
	solidos.append_array(barreiras)
	var junto := fundir(no)
	add_child(junto)
	no.free()
	_quente = false
	halo_cheio = true
	pedacos.append([junto, meio])
	return 1.0 - _fila.size() / 32.0


func mostrar(p: Vector3) -> void:
	_ceu_solto.position = Vector3(p.x, 0, p.z)
	for q in pedacos:
		q[0].visible = Vector2(q[1].x - p.x, q[1].z - p.z).length() < VISTA


func piscar(_t: float, _dentro: bool) -> void:
	pass


# ---------------------------------------------------------------- chão e colisão

## Está em cima de um quarteirão (calçada, praça ou gramado)?
func no_quarteirao(p: Vector3) -> bool:
	for c in [p.x, p.z]:
		var perto := INF
		for l in LINHAS:
			perto = minf(perto, absf(c - l))
		if perto < MEIA_RUA:
			return false
	return true


func chao(p: Vector3) -> float:
	var h := 0.16 if no_quarteirao(p) else 0.0
	for r in rampas:
		var q: Vector3 = (p - r["onde"]).rotated(Vector3.UP, -r["giro"])
		if absf(q.x) < r["larg"] / 2.0 and q.z < 0.0 and q.z > -r["comp"]:
			h = maxf(h, r["onde"].y + r["alto"] * -q.z / r["comp"])
	return h


## Empurra para fora do que é sólido. Devolve [posição, normal da batida ou zero].
func bater(p: Vector3, raio: float) -> Array:
	var q := Vector3(clampf(p.x, -LIMITE, LIMITE), p.y, clampf(p.z, -LIMITE, LIMITE))
	var n := q - p
	for r in solidos:
		var g: Rect2 = r.grow(raio)
		if g.has_point(Vector2(q.x, q.z)):
			var saidas := [[q.x - g.position.x, Vector3.LEFT], [g.end.x - q.x, Vector3.RIGHT], [q.z - g.position.y, Vector3.FORWARD], [g.end.y - q.z, Vector3.BACK]]
			saidas.sort_custom(func(a, b): return a[0] < b[0])
			q += saidas[0][1] * saidas[0][0]
			n = saidas[0][1]
	return [q, n.normalized() if n.length() > 0.001 else Vector3.ZERO]


func solido_em(p: Vector3) -> bool:
	return solidos.any(func(r): return r.has_point(Vector2(p.x, p.z)))


# ---------------------------------------------------------------- caminhos

## Transforma uma lista de esquinas [[a, b], ...] em pontos pela mão certa, com as
## curvas arredondadas. Devolve {"pts", "dist", "total"}.
func caminho(esquinas: Array, fechado: bool) -> Dictionary:
	var nos := esquinas.map(func(e): return Vector3(LINHAS[e[0]], 0, LINHAS[e[1]]))
	var pts := PackedVector3Array()
	var n := nos.size()
	for i in n:
		if not fechado and i == n - 1:
			pts.append(nos[i])
			break
		var aqui: Vector3 = nos[i]
		var d2: Vector3 = (nos[(i + 1) % n] - aqui).normalized()
		if not fechado and i == 0:
			pts.append(aqui + d2 * 9.0 + _direita(d2) * 2.9)
			continue
		var d1: Vector3 = (aqui - nos[(i - 1 + n) % n]).normalized()
		var a := aqui - d1 * 9.0 + _direita(d1) * 2.9
		var c := aqui + d2 * 9.0 + _direita(d2) * 2.9
		var b := aqui + (_direita(d1) + _direita(d2)) * 2.9 if absf(d1.dot(d2)) < 0.5 else (a + c) / 2.0
		for k in 7:
			var t := k / 6.0
			pts.append(a.lerp(b, t).lerp(b.lerp(c, t), t))
	if fechado:
		pts.append(pts[0])
	var dist := PackedFloat32Array([0.0])
	for i in range(1, pts.size()):
		dist.append(dist[-1] + pts[i].distance_to(pts[i - 1]))
	return {"pts": pts, "dist": dist, "total": dist[-1]}


func _direita(d: Vector3) -> Vector3:
	return Vector3(-d.z, 0, d.x)


## [posição, direção] a tantos metros do começo do caminho.
func no_caminho(c: Dictionary, d: float) -> Array:
	d = fposmod(d, c["total"])
	var i: int = clampi(c["dist"].bsearch(d, false) - 1, 0, c["pts"].size() - 2)
	var a: Vector3 = c["pts"][i]
	var b: Vector3 = c["pts"][i + 1]
	return [a.lerp(b, (d - c["dist"][i]) / maxf(0.001, c["dist"][i + 1] - c["dist"][i])), (b - a).normalized()]


# ---------------------------------------------------------------- céu

func _ceu_da_cidade() -> void:
	_ceu_solto = Node3D.new()
	add_child(_ceu_solto)
	var im := Image.create(256, 96, false, Image.FORMAT_RGB8)
	var nuvens := FastNoiseLite.new()
	nuvens.seed = 5
	nuvens.frequency = 0.028
	for y in 96:
		var k := clampf(y / 74.0, 0.0, 1.0)
		var c := Color(0.30, 0.34, 0.68).lerp(Color(0.86, 0.46, 0.66), smoothstep(0.1, 0.6, k)).lerp(Color(1.0, 0.72, 0.44), smoothstep(0.55, 1.0, k))
		for x in 256:
			var n := smoothstep(0.05, 0.45, nuvens.get_noise_2d(x * 0.8, y * 3.0)) * smoothstep(1.0, 0.55, k) * smoothstep(0.0, 30.0, minf(x, 255 - x))
			im.set_pixel(x, y, c.lerp(Color(1.0, 0.68, 0.62), n * 0.7))
	for x in 256:  # prédios ao longe
		var h := 5 + int(7.0 * absf(sin(x * 0.19) * sin(x * 0.071 + 1.0))) if (x / 7) % 3 else 3
		for y in h:
			im.set_pixel(x, 75 - y, Color(0.60, 0.38, 0.52))
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.disable_fog = true
	for k in 4:
		var d := Vector3(sin(k * PI / 2.0), 0, cos(k * PI / 2.0))
		placa(_ceu_solto, Vector2(802, 420), -d * 400.0 + Vector3(0, 118, 0), m, Vector3(0, k * PI / 2.0, 0))
	placa(_ceu_solto, Vector2(190, 190), Vector3(-392, 48, -60), halo(Color(1.0, 0.82, 0.50, 1.0)), Vector3(0, PI / 2.0, 0))
	placa(self, Vector2(760, 760), Vector3(0, -0.25, 0), cor(Color(0.34, 0.42, 0.28), 1.0), Vector3(-PI / 2.0, 0, 0))


# ---------------------------------------------------------------- quarteirões

func _quarteirao_da_cidade(no: Node3D, i: int, j: int, c: Vector3) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 100 + i * 7 + j * 31
	_asfalto(no, Rect2(c.x - 40.0, c.z - 40.0, 80.0, 80.0))
	_riscos(no, c)
	var praca: bool = [i, j] in [[0, 0], [3, 0], [0, 3], [2, 2], [1, 1]]
	var meia := 40.0 - MEIA_RUA
	caixa(no, Vector3(meia * 2.0, 0.3, meia * 2.0), c + Vector3(0, 0.005, 0), cor(Color(0.70, 0.67, 0.66)))
	_tapete(no, c.x - meia + 0.3, -c.z - meia + 0.3, c.x + meia - 0.3, -c.z + meia - 0.3, 0.165, "petitpave", 2.2)
	match [i, j]:
		[0, 0]:
			_praca_do_jardim(no, c, rng)
		[3, 0]:
			_praca_da_torre(no, c, rng)
		[0, 3]:
			_praca_do_museu(no, c, rng)
		[2, 2]:
			_praca_do_largo(no, c, rng)
		[1, 1]:
			_parque(no, c, rng)
		_:
			_predios(no, c, rng)
	for k in 2:  # postes na calçada
		for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var q: Vector3 = c + d * (meia - 0.7) + _direita(d) * (-16.0 + 32.0 * k)
			_poste_da_rua(no, q, d)
	if not praca:
		for q in [Vector3(-31.0, 0, -31.0), Vector3(31.0, 0, 31.0)]:
			_ipe(no, c.x + q.x, -(c.z + q.z), rng)


func _asfalto(no: Node3D, r: Rect2) -> void:
	if not _mat.has("asfalto_liso"):
		var rng := RandomNumberGenerator.new()
		rng.seed = 8
		var im := Image.create(64, 64, false, Image.FORMAT_RGB8)
		for y in 64:
			for x in 64:
				var k := rng.randf_range(0.36, 0.42) * (0.93 if (x / 16 + y / 22) % 5 == 0 else 1.0)
				im.set_pixel(x, y, Color(k * 1.08, k * 0.92, k * 1.04))
		im.generate_mipmaps()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = ImageTexture.create_from_image(im)
		m.uv1_scale = Vector3(12, 12, 1)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		_mat["asfalto_liso"] = m
	placa(no, r.size, Vector3(r.get_center().x, 0, r.get_center().y), _mat["asfalto_liso"], Vector3(-PI / 2.0, 0, 0))


## Faixas do meio da rua e faixas de pedestre das duas ruas que fecham o
## quarteirão a oeste e ao norte (as outras são do vizinho).
func _riscos(no: Node3D, c: Vector3) -> void:
	var branco := cor(Color(0.94, 0.92, 0.88))
	var amarelo := cor(Color(0.96, 0.76, 0.28))
	for eixo in 2:
		for l in ([-1.0, 1.0] if (c.x > 100.0 if eixo == 0 else c.z > 100.0) else [-1.0]):
			var ao_longo := Vector3(0, 0, 1) if eixo == 0 else Vector3(1, 0, 0)
			var fora: Vector3 = (Vector3(1, 0, 0) if eixo == 0 else Vector3(0, 0, 1)) * l * 40.0
			for k in 10:
				var q: Vector3 = c + fora + ao_longo * (-27.0 + k * 6.0)
				caixa(no, Vector3(0.16, 0.02, 3.0) if eixo == 0 else Vector3(3.0, 0.02, 0.16), q, amarelo)
			for lado in [-1.0, 1.0]:
				for k in 9:
					var q: Vector3 = c + fora + ao_longo * lado * 31.0 + (Vector3(1, 0, 0) if eixo == 0 else Vector3(0, 0, 1)) * (-5.2 + k * 1.3)
					caixa(no, Vector3(0.6, 0.02, 2.2) if eixo == 0 else Vector3(2.2, 0.02, 0.6), q, branco)


func _poste_da_rua(no: Node3D, q: Vector3, d: Vector3) -> void:
	var ferro := cor(Color(0.42, 0.40, 0.44))
	cilindro(no, 0.08, 6.4, q + Vector3(0, 3.2, 0), ferro)
	caixa(no, Vector3(1.9 if absf(d.x) > 0.5 else 0.08, 0.08, 1.9 if absf(d.z) > 0.5 else 0.08), q + d * 0.9 + Vector3(0, 6.35, 0), ferro)
	caixa(no, Vector3(0.5, 0.1, 0.5), q + d * 1.7 + Vector3(0, 6.3, 0), cor(Color(1.0, 0.92, 0.70), 1.0))
	barreiras.append(Rect2(q.x - 0.1, q.z - 0.1, 0.2, 0.2))


## Fileira de prédios: de costas para o miolo, de frente para a rua.
func _fileira(no: Node3D, meio: Vector3, d: Vector3, metade: float, rng: RandomNumberGenerator) -> void:
	var ao_longo := Vector3.UP.cross(d)
	var s := -metade
	var antes := ""
	while s < metade - 2.0:
		var cabe: Array = Perseguicao.PREDIOS.filter(func(p): return p[0] != antes and p[0] != "clinica" and _largura(p) <= metade - s)
		if cabe.is_empty():
			break
		var p: Array = cabe[rng.randi() % cabe.size()]
		var w := _largura(p)
		_predio(no, p, 0.0, Transform3D(Basis(ao_longo, Vector3.UP, d), meio + ao_longo * (s + w / 2.0) + Vector3(0, 0.16, 0)), rng)
		antes = p[0]
		s += w + 0.1


func _predios(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	for d in [Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		_fileira(no, c + d * FACHADA, d, FACHADA, rng)
	for d in [Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		_fileira(no, c + d * FACHADA, d, FACHADA - 9.2, rng)
	barreiras.append(Rect2(c.x - FACHADA, c.z - FACHADA, FACHADA * 2.0, FACHADA * 2.0))
	for k in 2:  # edifícios altos no miolo
		var h := rng.randf_range(22.0, 44.0)
		var tinta: Color = [Color(0.86, 0.72, 0.62), Color(0.72, 0.64, 0.72), Color(0.92, 0.84, 0.72), Color(0.62, 0.68, 0.76)][rng.randi() % 4]
		var q := c + Vector3(-9.0 + k * 18.0, h / 2.0, rng.randf_range(-7.0, 7.0))
		caixa(no, Vector3(13.0, h, 13.0), q, cor(tinta))
		for y in int(h / 3.4) - 2:  # janelas em fita
			caixa(no, Vector3(13.1, 1.3, 11.4), Vector3(q.x, 9.0 + y * 3.4, q.z), cor(Color(0.34, 0.34, 0.46)))
			caixa(no, Vector3(11.4, 1.3, 13.1), Vector3(q.x, 9.0 + y * 3.4, q.z), cor(Color(0.34, 0.34, 0.46)))
		caixa(no, Vector3(4.0, 2.4, 4.0), Vector3(q.x, h + 1.2, q.z), cor(tinta.darkened(0.2)))


## A volta do mapa: uma parede de prédios virada para dentro.
func _beirada(no: Node3D, lado: int, k: int) -> Vector3:
	var rng := RandomNumberGenerator.new()
	rng.seed = 900 + lado * 10 + k
	var d: Vector3 = [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)][lado]
	var ao_longo := Vector3.UP.cross(d)
	var meio := -d * (160.0 + MEIA_RUA + CALCADA) + ao_longo * (-129.0 + 86.0 * k)
	_fileira(no, meio, d, 43.0, rng)
	var largo := Vector3(absf(d.x) * 10.5 + absf(d.z) * 86.0, 0.3, absf(d.z) * 10.5 + absf(d.x) * 86.0)
	caixa(no, Vector3(largo.x - absf(d.x) * 6.5, 0.3, largo.z - absf(d.z) * 6.5), -d * (160.0 + MEIA_RUA + 2.0) + ao_longo * (-129.0 + 86.0 * k) + Vector3(0, 0.005, 0), cor(Color(0.70, 0.67, 0.66)))
	var pista := -d * 166.0 + ao_longo * (-129.0 + 86.0 * k)
	var tam := Vector2(absf(d.x) * 12.0 + absf(d.z) * 86.0, absf(d.z) * 12.0 + absf(d.x) * 86.0)
	_asfalto(no, Rect2(pista.x - tam.x / 2.0, pista.z - tam.y / 2.0, tam.x, tam.y))
	return meio


func _gramado(no: Node3D, c: Vector3, meia: float) -> void:
	_tapete(no, c.x - meia, -c.z - meia, c.x + meia, -c.z + meia, 0.18, "grama", 4.0)


func _rampa_de_salto(no: Node3D, onde: Vector3, giro: float) -> void:
	var r := _em(no, onde, giro)
	var comp := 6.5
	var alto := 1.9
	var g := atan2(alto, comp)
	caixa(r, Vector3(3.4, 0.14, sqrt(comp * comp + alto * alto)), Vector3(0, alto / 2.0 - 0.04, -comp / 2.0), cor(Color(0.66, 0.46, 0.30)), Vector3(g, 0, 0))
	for k in 5:
		caixa(r, Vector3(3.42, 0.03, 0.3), Vector3(0, alto * (k + 0.5) / 5.0 + 0.06, -comp * (k + 0.5) / 5.0), cor(Color(0.96, 0.76, 0.28)), Vector3(g, 0, 0))
	for x in [-1.5, 1.5]:
		caixa(r, Vector3(0.14, alto, 0.14), Vector3(x, alto / 2.0, -comp + 0.2), cor(Color(0.44, 0.30, 0.20)))
	rampas.append({"onde": onde, "giro": giro, "larg": 3.4, "comp": comp, "alto": alto})


func _praca_do_jardim(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	_gramado(no, c, 29.0)
	_tapete(no, c.x - 2.6, -c.z - 33.0, c.x + 2.6, -c.z + 8.0, 0.19, "mosaico", 3.0)
	_estufa(no, c + Vector3(0, 0.9, -15.0))
	barreiras.append(Rect2(c.x - 13.2, c.z - 21.2, 26.4, 12.4))
	for l in [-1.0, 1.0]:
		_canteiro(no, c + Vector3(l * 10.0, 0.16, 4.5), rng)
		_cerejeira(no, c.x + l * 21.0, -(c.z + 20.0), rng)
		_araucaria(no, -(c.z - 16.0), c.x + l * 23.0, rng)


func _praca_da_torre(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	_torre(no, c)
	barreiras.append(Rect2(c.x - 2.9, c.z - 2.9, 5.8, 5.8))
	for a in 8:
		var g := a * PI / 4.0 + 0.4
		_araucaria(no, -(c.z + cos(g) * 20.0), c.x + sin(g) * 20.0, rng)
		bola(no, 0.6, c + Vector3(sin(g + 0.4) * 9.0, 0.5, cos(g + 0.4) * 9.0), cor(Color(0.28, 0.50, 0.28)))
	_rampa_de_salto(no, c + Vector3(-22.0, 0.16, 20.0), PI / 2.0 + PI)


func _praca_do_museu(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	_gramado(no, c, 29.0)
	_tapete(no, c.x - 4.0, -c.z - 33.0, c.x + 4.0, -c.z + 4.0, 0.19, "largo", 3.0)
	_olho(no, c + Vector3(0, -1.2, -8.0))
	barreiras.append(Rect2(c.x - 5.2, c.z - 13.2, 10.4, 10.4))
	_escultura(no, c + Vector3(18.0, 0.16, 14.0))
	_araucaria(no, -(c.z + 20.0), c.x - 21.0, rng)
	_rampa_de_salto(no, c + Vector3(-20.0, 0.16, 8.0), PI)


func _praca_do_largo(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	_tapete(no, c.x - 29.0, -c.z - 29.0, c.x + 29.0, -c.z + 29.0, 0.18, "largo", 3.0)
	_igreja(no, c + Vector3(-16.0, 0.16, -4.0))
	barreiras.append(Rect2(c.x - 28.0, c.z - 12.5, 12.5, 18.0))
	for k in 4:
		var q := c + Vector3(-13.0 + k * 10.4, 0.16, -21.0)
		_casarao(no, q, 0.0, 10.2, [Color(0.94, 0.72, 0.42), Color(0.60, 0.72, 0.80), Color(0.88, 0.56, 0.50), Color(0.78, 0.82, 0.62)][k], k)
	barreiras.append(Rect2(c.x - 18.3, c.z - 27.2, 41.7, 6.3))
	_ipe(no, c.x + 14.0, -(c.z + 2.0), rng)
	_ipe(no, c.x - 6.0, -(c.z + 18.0), rng)
	cilindro(no, 2.2, 0.6, c + Vector3(4.0, 0.45, 8.0), cor(Color(0.82, 0.78, 0.72)))
	cilindro(no, 1.95, 0.05, c + Vector3(4.0, 0.76, 8.0), cor(Color(0.46, 0.68, 0.82)))
	cilindro(no, 0.3, 2.2, c + Vector3(4.0, 1.4, 8.0), cor(Color(0.82, 0.78, 0.72)), Vector3.ZERO, 0.12)
	barreiras.append(Rect2(c.x + 1.8, c.z + 5.8, 4.4, 4.4))
	_rampa_de_salto(no, c + Vector3(22.0, 0.16, 16.0), 0.0)


func _parque(no: Node3D, c: Vector3, rng: RandomNumberGenerator) -> void:
	_gramado(no, c, 29.0)
	cilindro(no, 13.0, 0.1, c + Vector3(-6.0, 0.15, -6.0), cor(Color(0.76, 0.72, 0.66)))
	cilindro(no, 12.4, 0.1, c + Vector3(-6.0, 0.18, -6.0), cor(Color(0.42, 0.62, 0.82)))
	barreiras.append(Rect2(c.x - 16.5, c.z - 16.5, 21.0, 21.0))
	_cisne(no, c + Vector3(-9.0, 0.3, -4.0), 0.9)
	_cisne(no, c + Vector3(-2.0, 0.3, -9.5), 2.4)
	for p in [[-24.0, 22.0], [22.0, -22.0], [20.0, -6.0], [-24.0, -20.0], [-14.0, 24.0]]:
		_araucaria(no, -(c.z + p[1]), c.x + p[0], rng)
	_cerejeira(no, c.x + 12.0, -(c.z + 20.0), rng)
	_cerejeira(no, c.x + 23.0, -(c.z + 10.0), rng)
	_rampa_de_salto(no, c + Vector3(14.0, 0.16, 14.0), 0.0)


## Pedalinho de cisne parado na água.
func _cisne(no: Node3D, onde: Vector3, giro: float) -> void:
	var c := _em(no, onde, giro)
	var branco := cor(Color(1.0, 1.0, 1.0))
	bola(c, 0.5, Vector3(0, 0.1, 0.3), branco).scale = Vector3(2.5, 0.72, 3.9)
	caixa(c, Vector3(1.7, 0.5, 0.1), Vector3(0, 0.9, 0.9), cor(Color(0.35, 0.55, 0.75)))
	for k in 9:
		bola(c, 0.24 - k * 0.012, Vector3(0, 0.4 + k * 0.19, -1.15 - 0.45 * sin(k * 0.35)), branco)
	cilindro(c, 0.08, 0.34, Vector3(0, 1.95, -1.75), cor(Color(1.0, 0.55, 0.15)), Vector3(-PI / 2.0, 0, 0), 0.02)


func _coisas_soltas() -> void:
	pass
