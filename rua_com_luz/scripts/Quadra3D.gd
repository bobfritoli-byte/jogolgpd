class_name Quadra3D
extends Rua3D
## A quadra do Modo História: a mesma rua em 3D da perseguição, só que reta e com
## prédios escolhidos, para andar a pé. Também monta os interiores, no estilo
## teatro de papel: parede e móveis em pixel art de frente para a câmera.
## No mundo, x cresce para a direita da rua e -z para a frente.

const INICIO := 84.0
const FIM := 154.0
const ESQUERDA := ["farmacia", "sobrados", "bar", "condominio", "tijolo", "cortico"]
const DIREITA := ["mercearia", "popular", "ramen", "celular", "cambio", "cortico", "tijolo"]
const M := 0.029                  # metros por pixel dos personagens e móveis

var portas := {}                  # nome do prédio -> ponto na calçada em frente
var barreiras: Array = []         # Rect2 no plano x, z: a rua não deixa passar
var luzes_da_sala := {"agencia": [[Vector3(1.4, 2.6, 2.4), Color(0.8, 0.92, 1.0) * 0.5]]}
var fontes: Array = []            # [posição, cor]: o que ilumina as pessoas
var _lisas := {}


func _init() -> void:
	super()
	for i in _pos.size():
		_pos[i] = Vector3(0, 0, -i * PASSO)
		_rumo[i] = 0.0


func acompanhar(s: float) -> void:
	for l in _luzes:
		if is_instance_valid(l[0]):
			l[0].visible = absf(l[1] - s) < 34.0


## Guarda cada letreiro também como luz para as pessoas, mesmo no modo leve.
func _luz(pai: Node3D, s: float, onde: Vector3, c: Color, raio: float, forca: float) -> void:
	fontes.append([pai.transform * onde, c.lerp(Color.WHITE, 0.25) * 0.85])
	super(pai, s, onde, c, raio, forca)


## Monta tudo de uma vez: a quadra e uma vizinha de cada lado, só para ver.
func construir() -> void:
	for k in 3:
		var no := _montar(k)
		if leve:
			_quarteiroes[k] = fundir(no)
			add_child(_quarteiroes[k])
			no.free()
		else:
			_quarteiroes[k] = no


func _montar(k: int) -> Node3D:
	if k != 1:
		return super(k)
	var no := Node3D.new()
	add_child(no)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in 3:
		_chao(no, INICIO + i * 28.0, INICIO + (i + 1) * 28.0, FIM)
	for lado in [-1.0, 1.0]:
		var s := INICIO + 0.2
		for nome in (ESQUERDA if lado < 0.0 else DIREITA):
			var p: Array = Perseguicao.PREDIOS.filter(func(q): return q[0] == nome)[0]
			if nome == "cambio":
				p = [p[0], p[1]]  # vira a agência da previdência, com outra placa
			var meio: float = s + _largura(p) / 2.0
			var onde := _de_frente(meio, lado)
			_predio(no, p, meio, onde, rng)
			for porta in [["sobrados", 138.0], ["cambio", 107.0]]:
				if nome == porta[0]:
					portas[nome] = onde * Vector3((porta[1] - _tamanho(nome).x / 2.0) / PX_POR_METRO, 0, 0.5)
			if nome == "cambio":
				_placa_agencia(onde)
			s += _largura(p) + 0.15
		_muro(no, s, FIM, lado)
		for i in 3:
			_poste(no, INICIO + 12.0 + i * 24.0 + (6.0 if lado > 0.0 else 0.0), lado)
			var pe := ponto(INICIO + 12.0 + i * 24.0 + (6.0 if lado > 0.0 else 0.0), lado * 5.3)
			barreiras.append(Rect2(pe.x - 0.12, pe.z - 0.12, 0.24, 0.24))
			fontes.append([Vector3(lado * 3.9, 4.6, pe.z), Color(1.0, 0.78, 0.5) * 1.5])
		_transversal(no, FIM + ESQUINA + 0.3, lado, rng)
		_araucaria(no, FIM + 10.5, lado * 12.0, rng)
	_ponto_tubo(no, 128.0, -1.0)
	barreiras.append(Rect2(-7.5, -132.7, 2.3, 9.4))
	for c in [["carro_seda", 3.7, 101.0, 0], ["taxi", -3.7, 116.0, 1], ["carro_furgao", 3.7, 115.5, 2], ["carro_seda", -3.7, 143.0, 2]]:
		var v := Veiculos3D.carro(self, c[0], c[3])
		v.transform = quadro(c[2], c[1])
		if c[1] < 0.0:
			v.rotate_y(PI)
		no.add_child(v)
		barreiras.append(Rect2(c[1] - 1.0, -c[2] - 2.3, 2.0, 4.6))
	for s in [INICIO - 2.0, FIM + 2.0]:  # obra nas duas pontas
		for x in [-3.6, -1.2, 1.2, 3.6]:
			var cav := Veiculos3D.cavalete(self)
			cav.transform = quadro(s, x)
			no.add_child(cav)
	for i in 5:
		var h := rng.randf_range(26.0, 50.0)
		var torre := caixa(no, Vector3(13, 48, 13), ponto(INICIO + i * 16.0, [-1.0, 1.0][i % 2] * rng.randf_range(34.0, 58.0), h - 26.0), _piso("torre"))
		torre.rotation.y = rng.randf() * TAU
	for p in [[93.0, 1.6], [109.0, -1.8], [131.0, 1.2], [148.0, -1.0]]:
		_poca(no, p[0], p[1], rng)
	_objetos(no)
	return no


## Coisas da calçada: orelhão, banca, caixa de correio e hidrante.
func _objetos(no: Node3D) -> void:
	var o := Node3D.new()  # orelhão
	o.position = Vector3(-5.6, 0.16, -104.5)
	o.rotation.y = PI / 2.0
	no.add_child(o)
	cilindro(o, 0.06, 1.5, Vector3(0, 0.75, -0.18), cor(Color(0.55, 0.58, 0.64)))
	var casca := bola(o, 0.5, Vector3(0, 1.72, 0), cor(Color(0.95, 0.42, 0.08)))
	casca.scale = Vector3(0.86, 1.05, 0.86)
	var vao := bola(o, 0.42, Vector3(0, 1.66, 0.13), cor(Color(0.13, 0.08, 0.08)))
	vao.scale = Vector3(0.84, 1.0, 0.84)
	caixa(o, Vector3(0.24, 0.34, 0.1), Vector3(0, 1.6, 0.47), cor(Color(0.18, 0.3, 0.62)))
	caixa(o, Vector3(0.06, 0.26, 0.06), Vector3(-0.08, 1.62, 0.55), cor(Color(0.06, 0.06, 0.08)))
	caixa(o, Vector3(0.1, 0.12, 0.02), Vector3(0.05, 1.6, 0.525), cor(Color(0.8, 0.84, 0.9), 0.9))
	barreiras.append(Rect2(-5.95, -104.85, 0.7, 0.7))
	var b := Node3D.new()  # banca de jornal
	b.position = Vector3(-6.75, 0.16, -139.0)
	b.rotation.y = PI / 2.0
	no.add_child(b)
	caixa(b, Vector3(3.0, 2.3, 1.1), Vector3(0, 1.15, 0), cor(Color(0.16, 0.36, 0.26)))
	caixa(b, Vector3(3.3, 0.14, 1.7), Vector3(0, 2.36, 0.2), cor(Color(0.12, 0.27, 0.2)))
	caixa(b, Vector3(2.7, 0.42, 0.04), Vector3(0, 2.02, 0.57), cor(Color(0.95, 0.85, 0.55), 0.9))
	caixa(b, Vector3(2.7, 1.3, 0.04), Vector3(0, 1.1, 0.56), cor(Color(0.35, 0.3, 0.24), 0.8))
	var capas := [Color(0.85, 0.25, 0.25), Color(0.92, 0.9, 0.82), Color(0.25, 0.5, 0.8), Color(0.95, 0.7, 0.2), Color(0.4, 0.7, 0.45), Color(0.8, 0.45, 0.7)]
	for i in 14:
		var onde := Vector3(-1.16 + (i % 7) * 0.385, 1.4 - (i / 7) * 0.6, 0.6)
		caixa(b, Vector3(0.3, 0.46, 0.02), onde, cor(capas[(i * 5 + i / 7) % 6], 0.75))
		caixa(b, Vector3(0.24, 0.08, 0.02), onde + Vector3(0, 0.14, 0.012), cor(Color(0.97, 0.96, 0.9), 0.85))
	barreiras.append(Rect2(-7.4, -140.55, 1.25, 3.1))
	fontes.append([Vector3(-5.6, 2.1, -139.0), Color(1.0, 0.85, 0.55) * 1.3])
	placa(b, Vector2(4.0, 3.0), Vector3(0, 0.02, 1.4), halo(Color(1.0, 0.8, 0.45, 0.25)), Vector3(-PI / 2.0, 0, 0))
	var c := Node3D.new()  # caixa de correio
	c.position = Vector3(5.45, 0.16, -119.6)
	c.rotation.y = -PI / 2.0
	no.add_child(c)
	caixa(c, Vector3(0.12, 0.75, 0.12), Vector3(0, 0.37, 0), cor(Color(0.2, 0.22, 0.3)))
	caixa(c, Vector3(0.52, 0.72, 0.4), Vector3(0, 1.08, 0), cor(Color(0.95, 0.76, 0.12)))
	caixa(c, Vector3(0.56, 0.1, 0.44), Vector3(0, 1.48, 0), cor(Color(0.12, 0.25, 0.6)))
	caixa(c, Vector3(0.34, 0.05, 0.02), Vector3(0, 1.32, 0.205), cor(Color(0.05, 0.05, 0.08)))
	barreiras.append(Rect2(5.2, -119.9, 0.5, 0.6))
	var h := Node3D.new()  # hidrante
	h.position = Vector3(5.35, 0.16, -97.0)
	no.add_child(h)
	cilindro(h, 0.13, 0.55, Vector3(0, 0.28, 0), cor(Color(0.82, 0.14, 0.13)))
	bola(h, 0.14, Vector3(0, 0.58, 0), cor(Color(0.9, 0.2, 0.17)))
	cilindro(h, 0.06, 0.42, Vector3(0, 0.38, 0), cor(Color(0.72, 0.72, 0.76)), Vector3(0, 0, PI / 2.0))
	barreiras.append(Rect2(5.2, -97.15, 0.3, 0.3))


func _placa_agencia(onde: Transform3D) -> void:
	var a := Node3D.new()  # fora da fusão: tem letra
	a.transform = onde
	add_child(a)
	var y := 2.75
	caixa(a, Vector3(7.4, 0.72, 0.16), Vector3(0, y, 0.2), cor(Color(0.05, 0.1, 0.26), 1.0))
	placa(a, Vector2(11.0, 3.4), Vector3(0, y, 0.36), halo(Color(0.35, 0.6, 1.0, 0.32)))
	placa(a, Vector2(6.0, 6.0), Vector3(0, -0.12, 3.6), halo(Color(0.35, 0.6, 1.0, 0.34)), Vector3(-PI / 2.0, 0, 0))
	fontes.append([onde * Vector3(0, 2.6, 2.2), Color(0.45, 0.65, 1.0) * 1.5])
	a.add_child(letreiro("PREVIDÊNCIA DE NOVA AURORA", 0.0088, Vector3(0, y, 0.3), Color(0.9, 0.95, 1.0)))


static func letreiro(texto: String, tam: float, onde: Vector3, c: Color) -> Label3D:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 48
	l.pixel_size = tam
	l.modulate = c
	l.outline_size = 0
	l.position = onde
	return l


# ---------------------------------------------------------------- figuras

## Cópia de uma imagem do jogo (ou de um pedaço dela) para usar no mundo 3D.
func lisa(caminho: String, corte := Rect2i()) -> ImageTexture:
	var id := caminho + str(corte)
	if not _lisas.has(id):
		var im: Image = load("res://assets/%s.png" % caminho).get_image()
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		if corte.size != Vector2i.ZERO:
			im = im.get_region(corte)
		var t := ImageTexture.create_from_image(im)
		t.set_meta("pe", im.get_height() - im.get_used_rect().end.y)
		_lisas[id] = t
	return _lisas[id]


## Figura em pé no ponto dado, apoiada pelo último pixel pintado. Com "vira",
## gira para acompanhar a câmera.
func figura(pai: Node3D, tex: ImageTexture, onde: Vector3, vira := false, tom := Color.WHITE) -> Sprite3D:
	var f := Sprite3D.new()
	f.pixel_size = M
	f.centered = false
	f.shaded = false
	f.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	f.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	f.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if vira else BaseMaterial3D.BILLBOARD_DISABLED
	f.modulate = tom
	f.position = onde
	vestir(f, tex)
	pai.add_child(f)
	return f


static func vestir(f: Sprite3D, tex: ImageTexture) -> void:
	f.texture = tex
	f.offset = Vector2(-tex.get_width() / 2.0, -float(tex.get_meta("pe")))


func sombra(pai: Node3D, tam: float) -> MeshInstance3D:
	if not _mat.has("sombra"):
		var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var d := Vector2(x - 15.5, y - 15.5).length() / 15.5
				im.set_pixel(x, y, Color(0, 0, 0.03, 0.6 * smoothstep(1.0, 0.35, d)))
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = ImageTexture.create_from_image(im)
		_mat["sombra"] = m
	return placa(pai, Vector2(tam, tam * 0.7), Vector3(0, 0.03, 0), _mat["sombra"], Vector3(-PI / 2.0, 0, 0))


# ---------------------------------------------------------------- interiores

func _papel(tex: ImageTexture, tom: Color, vezes := Vector2.ONE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	m.albedo_color = tom
	m.uv1_scale = Vector3(vezes.x, vezes.y, 1)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	return m


## Uma sala: parede do fundo em z = 0, piso até z = fundo, aberta para a câmera.
func sala(larg: float, fundo: float, parede: Array, piso: Array) -> Node3D:
	var no := Node3D.new()
	add_child(no)
	var tex := lisa(parede[0], parede[1])
	var alto := tex.get_height() * M
	placa(no, Vector2(larg, alto), Vector3(0, alto / 2.0, 0), _papel(tex, parede[2]))
	placa(no, Vector2(larg, 4.6), Vector3(0, 2.6, -0.5), cor(Color(0.07, 0.09, 0.2), 1.0))  # noite na janela
	# as laterais repetem uma faixa lisa da mesma parede
	var lado := lisa(parede[0], Rect2i(parede[3], parede[1].position.y, 60, parede[1].size.y))
	for l in [-1.0, 1.0]:
		placa(no, Vector2(fundo + 3.0, alto), Vector3(l * larg / 2.0, alto / 2.0, (fundo + 3.0) / 2.0), _papel(lado, parede[2] * Color(0.72, 0.72, 0.78), Vector2((fundo + 3.0) / (60 * M), 1)), Vector3(0, -l * PI / 2.0, 0))
	var chao := lisa(piso[0], piso[1])
	placa(no, Vector2(larg, fundo + 3.0), Vector3(0, 0, (fundo + 3.0) / 2.0), _papel(chao, piso[2], Vector2(larg / (chao.get_width() * M), (fundo + 3.0) / (chao.get_height() * M * 1.5))), Vector3(-PI / 2.0, 0, 0))
	return no


## Móvel de frente, com sombra e barreira. z é onde ele encosta no chão.
func movel(no: Node3D, caminho: String, x: float, z: float, lista: Array, prof := 0.6, y := 0.0) -> Sprite3D:
	var tex := lisa(caminho)
	var f := figura(no, tex, Vector3(x, y, z))
	if prof > 0.0:
		var w := tex.get_width() * M
		lista.append(Rect2(x - w / 2.0, z - prof, w, prof + 0.15))
		var s := sombra(no, w * 1.15)
		s.position = Vector3(x, 0.02, z - prof * 0.2)
		s.scale = Vector3(1, minf(1.0, 1.2 / (w * 0.8)), 1)
	return f


## A sala da Dona Lourdes.
func casa(lista: Array) -> Node3D:
	var no := sala(11.0, 4.6, ["cenario/juliana/sala", Rect2i(120, 60, 379, 240), Color(1.0, 0.88, 0.72), 520], ["cenario/escritorio/sala", Rect2i(0, 302, 300, 58), Color(1.5, 1.35, 1.2)])
	movel(no, "cenario/administrativo/porta", -4.5, 0.04, lista, 0.0)
	movel(no, "cenario/escritorio/cabide", -3.4, 0.5, lista)
	movel(no, "cenario/escritorio/estante", 2.2, 0.55, lista)
	movel(no, "cenario/diretoria/aparador", 4.3, 0.6, lista)
	_poltrona(no, Vector3(-1.5, 0, 1.4))
	lista.append(Rect2(-2.1, 0.0, 1.2, 2.0))
	movel(no, "cenario/clinica/mesinha", 0.1, 1.55, lista, 0.5)
	movel(no, "cenario/clinica/planta", 5.0, 1.9, lista, 0.4)
	figura(no, lisa("historia/telefone"), Vector3(0.0, 0.66, 1.58))
	caixa(no, Vector3(5.2, 0.02, 2.2), Vector3(-0.6, 0.01, 2.7), cor(Color(0.45, 0.13, 0.17), 1.0))
	caixa(no, Vector3(4.8, 0.02, 1.8), Vector3(-0.6, 0.015, 2.7), cor(Color(0.56, 0.2, 0.2), 1.0))
	luzes_da_sala["casa"] = [[Vector3(-1.0, 2.1, 2.6), Color(1.0, 0.8, 0.58) * 0.34]]
	for h in [[Vector3(-1.5, 2.2, 1.7), 5.2, 0.34], [Vector3(-0.4, 0.05, 2.4), 7.0, 0.22]]:
		placa(no, Vector2(h[1], h[1]), h[0], halo(Color(1.0, 0.68, 0.32, h[2])), Vector3(0.0 if h[0].y > 1.0 else -PI / 2.0, 0, 0))
	return no


## Poltrona em blocos, para alguém sentar de verdade. As faces já vêm sombreadas.
func _poltrona(no: Node3D, onde: Vector3) -> void:
	var p := Node3D.new()
	var couro := Color(0.62, 0.33, 0.2)
	for b in [[Vector3(0.7, 0.34, 0.72), Vector3(0, 0.23, 0.04), 1.0], [Vector3(0.94, 0.8, 0.2), Vector3(0, 0.68, -0.36), 1.0], [Vector3(0.78, 0.18, 0.24), Vector3(0, 1.12, -0.36), 1.12],
			[Vector3(0.19, 0.58, 0.82), Vector3(-0.42, 0.35, 0.02), 0.86], [Vector3(0.19, 0.58, 0.82), Vector3(0.42, 0.35, 0.02), 0.86], [Vector3(0.23, 0.1, 0.86), Vector3(-0.42, 0.67, 0.02), 1.15], [Vector3(0.23, 0.1, 0.86), Vector3(0.42, 0.67, 0.02), 1.15]]:
		var c: Color = couro * float(b[2])
		c.a = 1.0
		caixa(p, b[0], b[1], cor(c))
	var f := fundir(p)
	p.free()
	f.position = onde
	no.add_child(f)
	var s := sombra(no, 1.7)
	s.position = onde + Vector3(0, 0.025, 0)


## O salão da agência da previdência.
func agencia(lista: Array) -> Node3D:
	var no := sala(12.0, 4.8, ["cenario/administrativo/sala", Rect2i(600, 60, 414, 240), Color(0.92, 0.95, 1.0), 760], ["cenario/administrativo/sala", Rect2i(0, 302, 400, 58), Color(0.72, 0.74, 0.8)])
	movel(no, "cenario/administrativo/porta", 5.2, 0.04, lista, 0.0)
	movel(no, "cenario/administrativo/mural", -1.6, 0.06, lista, 0.0, 0.95)
	movel(no, "cenario/clinica/cadeiras", -3.6, 0.8, lista)
	movel(no, "cenario/clinica/cadeiras", -3.6, 2.7, lista)
	movel(no, "cenario/clinica/totem", -5.3, 1.2, lista, 0.4)
	movel(no, "cenario/clinica/balcao", 1.4, 1.7, lista, 1.3).scale = Vector3(1, 0.8, 1)
	movel(no, "cenario/administrativo/impressora", 4.2, 0.6, lista)
	movel(no, "cenario/clinica/bebedouro", -2.0, 0.4, lista, 0.3)
	figura(no, lisa("historia/lixeira"), Vector3(3.6, 0, 1.75))
	var faixa := Node3D.new()
	faixa.position = Vector3(1.4, 3.05, 0.08)
	no.add_child(faixa)
	caixa(faixa, Vector3(4.2, 0.6, 0.05), Vector3.ZERO, cor(Color(0.1, 0.22, 0.5), 1.0))
	faixa.add_child(letreiro("ATENDIMENTO AO SEGURADO", 0.0058, Vector3(0, 0, 0.05), Color.WHITE))
	for x in [-3.0, 3.0]:
		placa(no, Vector2(6.0, 4.0), Vector3(x, 0.03, 2.6), halo(Color(0.75, 0.9, 1.0, 0.2)), Vector3(-PI / 2.0, 0, 0))
	return no
