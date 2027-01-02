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
const CARRO := Vector2(3.7, 93.0)          # x e distância do sedã prata
const CRIADOR := Vector3(5.1, 0.12, -91.1)
const M := 0.029                  # metros por pixel dos personagens e móveis

var portas := {}                  # nome do prédio -> ponto na calçada em frente
var barreiras: Array = []         # Rect2 no plano x, z: a rua não deixa passar
var letra_fraca: Label3D
var brilho_fraco: MeshInstance3D
var tela_ligada: MeshInstance3D
var luz_da_tela: MeshInstance3D
var cristal: MeshInstance3D
var luz_do_radio: MeshInstance3D
var brilho_cristal: MeshInstance3D
var luzes_da_sala := {"agencia": [[Vector3(1.4, 2.6, 2.4), Color(0.8, 0.92, 1.0) * 0.5]]}
var carro_do_criador: Carro3D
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


## Altura do chão: a calçada é um degrau acima da pista.
func altura(p: Vector3) -> float:
	return 0.16 if absf(p.x) > MEIA_PISTA else 0.0


## Até onde se pode andar.
func limitar(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -7.3, 7.3), p.y, clampf(p.z, -(FIM + 1.2), -(INICIO - 1.2)))


## Distância do meio da rua até a fachada: a câmera não passa dela.
func parede_em(_p: Vector3) -> float:
	return 7.25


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
		if lado > 0.0:
			_muro(no, s, FIM, lado)
		else:
			_tenda_de_fora(no)
		for i in 3:
			_poste(no, INICIO + 12.0 + i * 24.0 + (6.0 if lado > 0.0 else 0.0), lado)
			var pe := ponto(INICIO + 12.0 + i * 24.0 + (6.0 if lado > 0.0 else 0.0), lado * 5.3)
			barreiras.append(Rect2(pe.x - 0.12, pe.z - 0.12, 0.24, 0.24))
			fontes.append([Vector3(lado * 3.9, 4.6, pe.z), Color(1.0, 0.78, 0.5) * 1.5])
		_transversal(no, FIM + ESQUINA + 0.3, lado, rng)
		_araucaria(no, FIM + 10.5, lado * 12.0, rng)
	_ponto_tubo(no, 128.0, -1.0)
	barreiras.append(Rect2(-7.5, -132.7, 2.3, 9.4))
	for c in [["carro_seda", 3.7, 101.0, 0], ["taxi", -3.7, 118.4, 1], ["carro_furgao", 3.7, 115.5, 2], ["carro_seda", -3.7, 143.0, 2]]:
		var v := Veiculos3D.carro(self, c[0], c[3])
		v.transform = quadro(c[2], c[1])
		if c[1] < 0.0:
			v.rotate_y(PI)
		no.add_child(v)
		barreiras.append(Rect2(c[1] - 1.0, -c[2] - 2.3, 2.0, 4.6))
	_carro_do_criador(no)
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
	_mesas_do_bar(no)
	_ligeirinho(no)
	carro_do_criador.iluminar(fontes)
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


const MESAS := [108.75, 111.25, 113.7]


## Mesas de ferro do Bar Noir, com varal de lâmpadas.
func _mesas_do_bar(no: Node3D) -> void:
	var ferro := cor(Color(0.93, 0.70, 0.13))
	var gasto := cor(Color(0.78, 0.55, 0.10))
	var perna := cor(Color(0.55, 0.40, 0.12))
	for i in MESAS.size():
		var m := Node3D.new()
		m.position = Vector3(-6.6, 0.16, -MESAS[i])
		no.add_child(m)
		caixa(m, Vector3(0.7, 0.03, 0.7), Vector3(0, 0.71, 0), ferro)
		caixa(m, Vector3(0.62, 0.05, 0.62), Vector3(0, 0.68, 0), gasto)
		for l in [-1.0, 1.0]:  # pés em X
			for g in [-0.42, 0.42]:
				caixa(m, Vector3(0.03, 0.78, 0.03), Vector3(l * 0.28, 0.35, 0), perna, Vector3(g, 0, 0))
		for l in [-1.0, 1.0]:  # cadeiras de dobrar, uma de cada lado
			var c := Node3D.new()
			c.position = Vector3(0, 0, l * 0.68)
			c.rotation.y = 0.0 if l > 0.0 else PI
			m.add_child(c)
			for k in 4:
				caixa(c, Vector3(0.4, 0.025, 0.075), Vector3(0, 0.44, -0.14 + k * 0.095), ferro)
			for k in 3:
				caixa(c, Vector3(0.4, 0.075, 0.025), Vector3(0, 0.63 + k * 0.105, 0.225 + k * 0.012), ferro)
			for x in [-0.2, 0.2]:
				caixa(c, Vector3(0.03, 0.9, 0.03), Vector3(x, 0.43, 0.2), perna, Vector3(0.09, 0, 0))
				caixa(c, Vector3(0.03, 0.62, 0.03), Vector3(x, 0.24, 0.0), perna, Vector3(-0.7, 0, 0))
		if i < 2:  # garrafa na camisinha, copos americanos e petisco
			cilindro(m, 0.05, 0.2, Vector3(0.12, 0.83, 0.05), cor(Color(0.86, 0.86, 0.9)))
			cilindro(m, 0.037, 0.12, Vector3(0.12, 0.98, 0.05), cor(Color(0.35, 0.2, 0.08)), Vector3.ZERO, 0.014)
			for q in [Vector3(-0.12, 0.78, 0.2), Vector3(0.05, 0.78, -0.2)]:
				cilindro(m, 0.03, 0.1, q, cor(Color(0.95, 0.72, 0.25), 0.8), Vector3.ZERO, 0.037)
				cilindro(m, 0.037, 0.02, q + Vector3(0, 0.055, 0), cor(Color(1.0, 0.97, 0.88), 0.8))
			cilindro(m, 0.11, 0.02, Vector3(-0.17, 0.74, -0.08), cor(Color(0.9, 0.9, 0.92)))
			for k in 7:
				caixa(m, Vector3(0.035, 0.03, 0.05), Vector3(-0.17 + 0.05 * sin(k * 2.1), 0.765, -0.08 + 0.05 * cos(k * 2.1)), cor(Color(0.86, 0.6, 0.25)), Vector3(0, k, 0))
		var marca := letreiro("PINHÃO", 0.0022, Vector3(-6.44, 0.89, -MESAS[i] + 0.25), Color(0.75, 0.12, 0.1))
		marca.rotation = Vector3(-PI / 2.0, 0, 0)
		add_child(marca)
		barreiras.append(Rect2(-6.98, -MESAS[i] - 1.0, 0.76, 2.0))
	# varal de lâmpadas entre a fachada e dois postes
	for s in [107.5, 114.9]:
		cilindro(no, 0.03, 2.9, Vector3(-5.05, 1.6, -s), cor(Color(0.24, 0.22, 0.24)))
		barreiras.append(Rect2(-5.1, -s - 0.05, 0.1, 0.1))
	var fio := cor(Color(0.08, 0.07, 0.09))
	var acesa := cor(Color(1.0, 0.86, 0.5), 1.0)
	for par in [[Vector3(-5.05, 3.0, -107.5), Vector3(-5.05, 3.0, -114.9)], [Vector3(-7.6, 3.15, -107.7), Vector3(-5.05, 3.0, -111.2)], [Vector3(-5.05, 3.0, -111.2), Vector3(-7.6, 3.15, -114.7)]]:
		var antes: Vector3 = par[0]
		for k in range(1, 9):
			var t := k / 8.0
			var q: Vector3 = par[0].lerp(par[1], t) - Vector3(0, 0.34 * sin(PI * t), 0)
			var pedaco := caixa(no, Vector3(0.014, 0.014, antes.distance_to(q)), (antes + q) / 2.0, fio)
			pedaco.look_at_from_position((antes + q) / 2.0, q, Vector3.UP)
			if k < 8:
				bola(no, 0.045, q - Vector3(0, 0.06, 0), acesa)
			antes = q
	placa(no, Vector2(4.6, 8.4), Vector3(-6.0, 0.19, -111.2), halo(Color(1.0, 0.7, 0.35, 0.34)), Vector3(-PI / 2.0, 0, 0))
	fontes.append([Vector3(-5.9, 2.7, -109.6), Color(1.0, 0.74, 0.42) * 1.5])
	fontes.append([Vector3(-5.9, 2.7, -113.0), Color(1.0, 0.74, 0.42) * 1.3])


## Ligeirinho prateado parado na estação-tubo, de portas abertas.
func _ligeirinho(no: Node3D) -> void:
	var b := Node3D.new()
	b.position = Vector3(-3.62, 0, -128.0)
	no.add_child(b)
	var prata := cor(Color(0.72, 0.76, 0.85), 0.3)
	var sombra_p := cor(Color(0.50, 0.53, 0.59))
	var preto := cor(Color(0.06, 0.07, 0.10))
	var dentro := cor(Color(0.66, 0.74, 0.70), 1.0)
	caixa(b, Vector3(2.5, 0.86, 12.0), Vector3(0, 0.83, 0), prata)
	caixa(b, Vector3(2.52, 0.12, 12.02), Vector3(0, 0.45, 0), sombra_p)
	caixa(b, Vector3(2.44, 1.08, 11.9), Vector3(0, 1.8, 0), dentro)       # luz de dentro
	caixa(b, Vector3(2.5, 0.62, 12.0), Vector3(0, 2.65, 0), prata)
	caixa(b, Vector3(2.2, 0.16, 11.4), Vector3(0, 3.03, 0), sombra_p)
	caixa(b, Vector3(1.6, 0.22, 2.4), Vector3(0, 3.2, 1.5), sombra_p)      # ar-condicionado
	for l in [-1.0, 1.0]:
		for k in 9:  # colunas das janelas
			caixa(b, Vector3(0.05, 1.1, 0.14), Vector3(l * 1.235, 1.8, -5.93 + k * 1.483), preto)
		caixa(b, Vector3(0.05, 0.1, 12.0), Vector3(l * 1.235, 2.31, 0), preto)
		caixa(b, Vector3(0.05, 0.05, 11.9), Vector3(l * 1.24, 1.98, 0), preto)
		for z in [-3.7, 3.6]:
			cilindro(b, 0.47, 0.28, Vector3(l * 1.13, 0.47, z), cor(Color(0.05, 0.05, 0.07)), Vector3(0, 0, PI / 2.0))
			cilindro(b, 0.25, 0.3, Vector3(l * 1.13, 0.47, z), cor(Color(0.55, 0.57, 0.62)), Vector3(0, 0, PI / 2.0))
			caixa(b, Vector3(0.03, 0.12, 1.3), Vector3(l * 1.255, 0.98, z), sombra_p)
	for z in [-2.6, 0.6, 3.0]:  # gente em pé e sentada lá dentro, só o vulto
		for l in [-1.0, 1.0]:
			var vulto := cor([Color(0.2, 0.17, 0.2), Color(0.27, 0.2, 0.17), Color(0.17, 0.2, 0.27)][int(z + 3.0) % 3], 0.7)
			bola(b, 0.115, Vector3(l * 1.15, 1.6, z + l * 0.5), vulto)
			bola(b, 0.24, Vector3(l * 1.06, 1.25, z + l * 0.5), vulto)
	for z in [-3.0, 0.0, 3.0]:  # portas altas, com a rampa até o tubo
		caixa(b, Vector3(0.05, 2.0, 1.15), Vector3(-1.24, 1.75, z), dentro)
		caixa(b, Vector3(0.62, 0.05, 1.05), Vector3(-1.45, 0.72, z), cor(Color(0.86, 0.75, 0.2)))
	for l in [-1.0, 1.0]:  # luz do teto e barra amarela, vistas pelas janelas
		caixa(b, Vector3(0.01, 0.13, 11.6), Vector3(l * 1.223, 2.2, 0), cor(Color(0.97, 1.0, 0.92), 1.0))
		caixa(b, Vector3(0.012, 0.03, 11.6), Vector3(l * 1.224, 2.06, 0), cor(Color(0.95, 0.75, 0.15), 1.0))
		caixa(b, Vector3(0.012, 0.3, 11.6), Vector3(l * 1.223, 1.38, 0), cor(Color(0.42, 0.48, 0.5), 1.0))
	# frente: para-brisa, painel, faróis
	caixa(b, Vector3(2.3, 1.12, 0.05), Vector3(0, 1.72, 6.0), cor(Color(0.13, 0.17, 0.24)))
	caixa(b, Vector3(0.05, 1.12, 0.06), Vector3(0, 1.72, 6.01), preto)
	caixa(b, Vector3(2.2, 0.44, 0.06), Vector3(0, 2.62, 6.0), preto)
	caixa(b, Vector3(2.5, 0.22, 0.12), Vector3(0, 0.5, 6.02), sombra_p)
	for l in [-1.0, 1.0]:
		caixa(b, Vector3(0.36, 0.16, 0.05), Vector3(l * 0.95, 0.86, 6.01), cor(Color(1.0, 0.96, 0.8), 1.0))
		caixa(b, Vector3(0.12, 0.1, 0.05), Vector3(l * 1.14, 1.02, 6.01), cor(Color(1.0, 0.6, 0.15), 1.0))
		placa(b, Vector2(1.6, 1.2), Vector3(l * 0.95, 0.86, 6.08), halo(Color(1.0, 0.93, 0.7, 0.4)))
		caixa(b, Vector3(0.1, 0.34, 0.2), Vector3(l * 1.42, 2.05, 6.0), preto)
		caixa(b, Vector3(0.3, 0.14, 0.05), Vector3(l * 0.98, 0.9, -6.01), cor(Color(1.0, 0.15, 0.12), 1.0))
	placa(b, Vector2(4.2, 5.0), Vector3(0, 0.04, 8.2), halo(Color(1.0, 0.93, 0.7, 0.26)), Vector3(-PI / 2.0, 0, 0))
	placa(b, Vector2(3.6, 11.5), Vector3(2.4, 0.04, 0), halo(Color(0.85, 0.95, 1.0, 0.16)), Vector3(-PI / 2.0, 0, 0))
	Veiculos3D._sombra(self, b, Vector2(2.6, 12.2))
	var letras := Node3D.new()  # fora da fusão
	letras.position = b.position
	add_child(letras)
	letras.add_child(letreiro("022  INTER 2", 0.0068, Vector3(0, 2.62, 6.05), Color(1.0, 0.72, 0.15)))
	for l in [-1.0, 1.0]:
		var t := letreiro("LIGEIRINHO", 0.0066, Vector3(l * 1.265, 2.66, 0.6), Color(0.16, 0.2, 0.3))
		t.rotation.y = l * PI / 2.0
		letras.add_child(t)
		var n := letreiro("INTER 2", 0.0075, Vector3(l * 1.265, 0.86, 0.2), Color(0.16, 0.2, 0.3))
		n.rotation.y = l * PI / 2.0
		letras.add_child(n)
	barreiras.append(Rect2(-4.95, -134.1, 2.65, 12.2))
	fontes.append([Vector3(-2.0, 2.2, -121.0), Color(1.0, 0.95, 0.8) * 1.1])
	fontes.append([Vector3(-1.9, 2.1, -128.0), Color(0.85, 0.95, 1.0) * 0.8])


## Terreno vazio com a tenda da Zaíra, fechada faz tempo.
func _tenda_de_fora(no: Node3D, onde := Vector3(-10.0, 0.16, -150.8)) -> void:
	var t := Node3D.new()
	t.position = onde
	no.add_child(t)
	caixa(t, Vector3(7.0, 0.1, 6.4), Vector3(-0.4, -0.04, 0), cor(Color(0.2, 0.17, 0.15)))
	caixa(t, Vector3(0.2, 3.4, 6.6), Vector3(-3.6, 1.7, 0), cor(Color(0.26, 0.2, 0.18)))
	var roxo := Color(0.46, 0.18, 0.56)
	var claro := Color(0.8, 0.64, 0.5)
	for i in 12:  # gomos do pano, um roxo e um cru
		var a := TAU * i / 12.0
		var gomo := caixa(t, Vector3(1.26, 2.3, 0.08), Vector3(sin(a), 0, cos(a)) * 2.28 + Vector3(0, 1.15, 0), cor(roxo if i % 2 else claro))
		gomo.rotation = Vector3(0, a, 0)
	cilindro(t, 2.62, 1.9, Vector3(0.0, 3.2, 0), cor(roxo.darkened(0.12)), Vector3(0.03, 0.2, -0.05), 0.12)
	cilindro(t, 2.68, 0.26, Vector3(0, 2.24, 0), cor(claro.darkened(0.2)))
	cilindro(t, 0.04, 1.0, Vector3(0.05, 4.5, 0), cor(Color(0.4, 0.34, 0.28)))
	caixa(t, Vector3(0.1, 1.95, 1.1), Vector3(2.28, 0.98, 0), cor(Color(0.04, 0.025, 0.06)))
	for l in [-1.0, 1.0]:  # cortina da entrada, uma caída
		caixa(t, Vector3(0.12, 2.05, 0.34), Vector3(2.33, 1.02, l * 0.66), cor(Color(0.5, 0.18, 0.5)), Vector3(l * 0.12, 0, 0))
	# remendos, rasgo e mato em volta
	for c in [[Vector3(1.2, 1.5, 2.02), 0.5, 0.46], [Vector3(2.05, 0.7, 1.22), 0.4, 1.05], [Vector3(-0.2, 0.9, 2.33), 0.6, 0.0]]:
		caixa(t, Vector3(c[1], c[1] * 0.8, 0.1), c[0], cor(Color(0.3, 0.26, 0.24)), Vector3(0, c[2], 0.2))
	for i in 16:
		var a := i * 0.41
		caixa(t, Vector3(0.05, 0.22 + 0.1 * (i % 3), 0.05), Vector3(sin(a) * 2.6, 0.12, cos(a) * 2.6), cor(Color(0.16, 0.3, 0.17)), Vector3(0.3 * sin(i), 0, 0.3 * cos(i)))
	placa(t, Vector2(0.9, 1.7), Vector3(2.36, 0.95, 0), halo(Color(0.4, 0.75, 1.0, 0.35)), Vector3(0, PI / 2.0, 0))
	placa(t, Vector2(3.2, 2.2), Vector3(3.6, 0.02, 0), halo(Color(0.45, 0.6, 1.0, 0.2)), Vector3(-PI / 2.0, 0, 0))
	for c in [[Vector3(2.5, 0.22, 2.0), 0.44, 0.3], [Vector3(2.7, 0.16, 2.5), 0.32, 0.9], [Vector3(2.4, 0.2, -2.1), 0.4, 0.5]]:
		caixa(t, Vector3(c[1], c[1], c[1]), c[0], cor(Color(0.42, 0.31, 0.2)), Vector3(0, c[2], 0))
	portas["tenda"] = Vector3(onde.x + 2.85, 0, onde.z)
	var p := Node3D.new()  # letreiro com mau contato: fora da fusão
	p.position = onde + Vector3(2.95, 2.76, 0)
	p.rotation = Vector3(0, PI / 2.0 - 0.62, 0.07)  # torto, virado para quem vem pela calçada
	add_child(p)
	caixa(p, Vector3(2.5, 0.62, 0.1), Vector3.ZERO, cor(Color(0.05, 0.03, 0.08), 1.0))
	p.add_child(letreiro("ZAÍRA", 0.0105, Vector3(-0.42, 0, 0.08), Color(1.0, 0.45, 0.95)))
	letra_fraca = letreiro("TARÔ", 0.0062, Vector3(0.78, -0.02, 0.08), Color(0.5, 0.95, 1.0))
	p.add_child(letra_fraca)
	brilho_fraco = placa(p, Vector2(4.4, 2.4), Vector3(0, 0, 0.14), halo(Color(0.9, 0.35, 0.95, 0.3)))
	fontes.append([onde + Vector3(3.6, 2.14, 0), Color(0.85, 0.45, 1.0) * 0.8])


## A tenda por dentro: pano, poeira e um computador que ninguém desligou.
func tenda(lista: Array) -> Node3D:
	var no := Node3D.new()
	add_child(no)
	var fixo := Node3D.new()
	var im := Image.create(192, 96, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var manchas := FastNoiseLite.new()
	manchas.seed = 5
	manchas.frequency = 0.045
	for y in 96:
		for x in 192:
			var listra := (x / 24) % 2 == 0
			var dobra := 0.72 + 0.28 * absf(sin(x * PI / 12.0))
			var suja := 1.0 - 0.45 * smoothstep(0.55, 1.0, y / 96.0 + 0.12 * sin(x * 0.4)) - rng.randf() * 0.07
			var c := (Color(0.34, 0.17, 0.40) if listra else Color(0.24, 0.12, 0.29)) * dobra * suja
			# mofo e desbotado, em manchas
			var mancha := smoothstep(0.35, 0.8, manchas.get_noise_2d(x, y) * 0.5 + 0.5)
			c = c.lerp(Color(0.17, 0.15, 0.16) * dobra, mancha * 0.75)
			im.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	var pano := ImageTexture.create_from_image(im)
	placa(no, Vector2(7.6, 4.8), Vector3(0, 2.4, 0), _papel(pano, Color(1.1, 1.05, 1.15), Vector2(2, 1)))
	for l in [-1.0, 1.0]:
		placa(no, Vector2(7.6, 4.8), Vector3(l * 3.8, 2.4, 3.8), _papel(pano, Color(0.8, 0.76, 0.9), Vector2(2, 1)), Vector3(0, -l * PI / 2.0, 0))
		# o teto cai para os lados
		placa(no, Vector2(4.2, 7.6), Vector3(l * 1.85, 3.95, 3.8), _papel(pano, Color(0.55, 0.5, 0.7), Vector2(2, 3)), Vector3(PI / 2.0, 0, 0) + Vector3(0, l * 0.32, 0))
	var chao := lisa("cenario/escritorio/sala", Rect2i(0, 302, 300, 58))
	placa(no, Vector2(7.6, 7.6), Vector3(0, 0, 3.8), _papel(chao, Color(0.72, 0.6, 0.66), Vector2(0.9, 3)), Vector3(-PI / 2.0, 0, 0))
	caixa(fixo, Vector3(3.6, 0.02, 2.3), Vector3(0, 0.012, 2.3), cor(Color(0.24, 0.09, 0.13), 1.0))
	caixa(fixo, Vector3(3.2, 0.02, 1.9), Vector3(0, 0.018, 2.3), cor(Color(0.33, 0.21, 0.13), 1.0))
	caixa(fixo, Vector3(3.0, 0.02, 1.7), Vector3(0, 0.024, 2.3), cor(Color(0.2, 0.08, 0.15), 1.0))
	# mesinha das cartas com a bola de cristal
	cilindro(fixo, 0.62, 0.5, Vector3(0, 0.25, 2.75), cor(Color(0.3, 0.1, 0.36)), Vector3.ZERO, 0.5)
	cilindro(fixo, 0.54, 0.04, Vector3(0, 0.52, 2.75), cor(Color(0.55, 0.42, 0.2)))
	cilindro(fixo, 0.09, 0.07, Vector3(0, 0.57, 2.75), cor(Color(0.72, 0.55, 0.25)))
	for i in 7:
		var a := -1.1 + i * 0.37
		var onde := Vector3(sin(a) * 0.38, 0.55, 2.75 + cos(a) * 0.3)
		caixa(fixo, Vector3(0.11, 0.008, 0.17), onde, cor(Color(0.86, 0.8, 0.62) if i in [1, 4] else Color(0.5, 0.16, 0.24)), Vector3(0, a + 0.2, 0))
	for c in [Vector3(-1.2, 0.03, 3.3), Vector3(0.9, 0.03, 1.6), Vector3(1.5, 0.03, 3.1), Vector3(-0.8, 0.03, 1.4)]:  # cartas no chão
		caixa(fixo, Vector3(0.11, 0.008, 0.17), c, cor(Color(0.8, 0.74, 0.58)), Vector3(0, c.x * 3.0, 0))
	# almofada onde ele se senta
	cilindro(fixo, 0.42, 0.34, Vector3(0, 0.17, 1.45), cor(Color(0.55, 0.2, 0.3)), Vector3.ZERO, 0.36)
	cilindro(fixo, 0.36, 0.08, Vector3(0, 0.37, 1.45), cor(Color(0.72, 0.5, 0.2)))
	# mesa do computador
	caixa(fixo, Vector3(1.5, 0.07, 0.75), Vector3(2.45, 0.74, 0.62), cor(Color(0.4, 0.27, 0.17)))
	for x in [1.78, 3.12]:
		caixa(fixo, Vector3(0.07, 0.72, 0.65), Vector3(x, 0.36, 0.62), cor(Color(0.3, 0.2, 0.13)))
	var bege := Color(0.72, 0.68, 0.55)
	caixa(fixo, Vector3(0.56, 0.5, 0.42), Vector3(2.3, 1.12, 0.5), cor(bege))
	caixa(fixo, Vector3(0.36, 0.34, 0.2), Vector3(2.3, 1.12, 0.24), cor(bege.darkened(0.2)))
	caixa(fixo, Vector3(0.3, 0.09, 0.3), Vector3(2.3, 0.82, 0.5), cor(bege.darkened(0.15)))
	caixa(fixo, Vector3(0.24, 0.5, 0.5), Vector3(2.92, 1.02, 0.55), cor(bege.darkened(0.06)))
	caixa(fixo, Vector3(0.16, 0.03, 0.01), Vector3(2.92, 1.18, 0.81), cor(Color(0.2, 0.2, 0.2)))
	caixa(fixo, Vector3(0.5, 0.03, 0.17), Vector3(2.28, 0.79, 0.86), cor(bege.darkened(0.1)))
	for i in 3:
		caixa(fixo, Vector3(0.44, 0.012, 0.03), Vector3(2.28, 0.81, 0.81 + i * 0.045), cor(Color(0.85, 0.82, 0.72)))
	# baú, livros, vela derretida e uma cadeira coberta com lençol
	caixa(fixo, Vector3(1.1, 0.5, 0.55), Vector3(-2.7, 0.25, 0.6), cor(Color(0.36, 0.22, 0.14)))
	caixa(fixo, Vector3(1.14, 0.12, 0.6), Vector3(-2.7, 0.55, 0.6), cor(Color(0.45, 0.29, 0.17)))
	for i in 4:
		caixa(fixo, Vector3(0.34, 0.07, 0.25), Vector3(-2.95, 0.65 + i * 0.07, 0.6), cor([Color(0.5, 0.15, 0.2), Color(0.2, 0.3, 0.42), Color(0.45, 0.38, 0.2), Color(0.25, 0.36, 0.25)][i]), Vector3(0, i * 0.25, 0))
	cilindro(fixo, 0.05, 0.16, Vector3(-2.22, 0.69, 0.5), cor(Color(0.86, 0.8, 0.66)))
	cilindro(fixo, 0.09, 0.03, Vector3(-2.22, 0.62, 0.5), cor(Color(0.8, 0.74, 0.6)))
	# radinho de fita: caixa, dois alto-falantes, janela da fita, alça e antena
	caixa(fixo, Vector3(0.46, 0.22, 0.12), Vector3(-2.52, 0.72, 0.76), cor(Color(0.62, 0.16, 0.2)))
	for l in [-0.15, 0.15]:
		cilindro(fixo, 0.075, 0.02, Vector3(-2.52 + l, 0.71, 0.825), cor(Color(0.16, 0.16, 0.18)), Vector3(PI / 2.0, 0, 0))
		cilindro(fixo, 0.03, 0.03, Vector3(-2.52 + l, 0.71, 0.828), cor(Color(0.6, 0.6, 0.62)), Vector3(PI / 2.0, 0, 0))
		caixa(fixo, Vector3(0.02, 0.09, 0.03), Vector3(-2.52 + l * 1.35, 0.87, 0.76), cor(Color(0.3, 0.3, 0.33)))
	caixa(fixo, Vector3(0.11, 0.07, 0.02), Vector3(-2.52, 0.7, 0.822), cor(Color(0.85, 0.8, 0.62)))
	caixa(fixo, Vector3(0.43, 0.02, 0.03), Vector3(-2.52, 0.92, 0.76), cor(Color(0.3, 0.3, 0.33)))
	caixa(fixo, Vector3(0.012, 0.42, 0.012), Vector3(-2.24, 1.0, 0.72), cor(Color(0.75, 0.75, 0.8)), Vector3(0, 0, -0.45))
	caixa(fixo, Vector3(0.7, 0.5, 0.65), Vector3(-2.95, 0.25, 2.6), cor(Color(0.6, 0.6, 0.64)))
	caixa(fixo, Vector3(0.7, 1.15, 0.16), Vector3(-3.05, 0.58, 2.3), cor(Color(0.66, 0.66, 0.7)))
	var f := fundir(fixo)
	fixo.free()
	no.add_child(f)
	figura(no, lisa("historia/zaira"), Vector3(-0.95, 1.45, 0.06)).pixel_size = 0.0095
	# abandono: rasgo no pano com a luz da rua, goteira no balde, folhas e tiras caídas
	var rasgo := Node3D.new()
	rasgo.position = Vector3(-2.15, 2.35, 0.03)
	rasgo.rotation.z = 0.22
	no.add_child(rasgo)
	var furo := Image.create(24, 72, false, Image.FORMAT_RGBA8)
	for y in 72:
		var meia := 9.0 * sin(PI * pow(y / 72.0, 0.7)) + rng.randf_range(-1.0, 1.0)
		for x in 24:
			var d := absf(x - 11.5 - 2.0 * sin(y * 0.13))
			if d < meia:
				furo.set_pixel(x, y, Color(0.42, 0.24, 0.5) if d > meia - 1.6 else Color(0.09, 0.11, 0.24).lerp(Color(0.32, 0.4, 0.66), 1.0 - y / 72.0))
	var mf := StandardMaterial3D.new()
	mf.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mf.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mf.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mf.albedo_texture = ImageTexture.create_from_image(furo)
	placa(rasgo, Vector2(0.5, 1.5), Vector3.ZERO, mf)
	placa(rasgo, Vector2(1.6, 2.6), Vector3(0, 0, 0.05), halo(Color(0.45, 0.55, 1.0, 0.2)))
	placa(no, Vector2(1.5, 1.9), Vector3(-1.75, 0.05, 1.5), halo(Color(0.45, 0.55, 1.0, 0.2)), Vector3(-PI / 2.0, 0, 0))
	var solto := Node3D.new()
	cilindro(solto, 0.17, 0.3, Vector3(-1.75, 0.15, 1.35), cor(Color(0.42, 0.45, 0.5)), Vector3.ZERO, 0.21)
	cilindro(solto, 0.17, 0.02, Vector3(-1.75, 0.28, 1.35), cor(Color(0.3, 0.4, 0.55), 1.0))
	for i in 34:
		var tom: Color = [Color(0.42, 0.27, 0.13), Color(0.5, 0.36, 0.15), Color(0.3, 0.22, 0.14)][i % 3]
		var perto := 0.7 if i % 2 else 2.4  # mais folhas junto da entrada
		caixa(solto, Vector3(0.09, 0.006, 0.06), Vector3(1.0 + rng.randf_range(-perto, perto), 0.035, 0.35 + rng.randf() * perto * 1.3), cor(tom), Vector3(rng.randf_range(-0.3, 0.3), rng.randf() * TAU, 0.2))
	for t in [[-3.1, 1.5, 0.5], [0.15, 0.8, 0.34], [3.35, 1.7, 0.4], [-1.55, 0.6, 0.22]]:
		caixa(solto, Vector3(t[2], t[1], 0.03), Vector3(t[0], 4.0 - t[1] / 2.0 - 0.55, 0.2), cor(Color(0.3, 0.14, 0.34)), Vector3(0.06, 0, t[0] * 0.04))
	# banquinho tombado
	cilindro(solto, 0.2, 0.05, Vector3(2.55, 0.2, 2.75), cor(Color(0.46, 0.3, 0.18)), Vector3(0, 0.4, PI / 2.0))
	for a in [0.0, 2.1, 4.2]:
		caixa(solto, Vector3(0.42, 0.04, 0.04), Vector3(2.33, 0.2 + sin(a) * 0.13, 2.75 + cos(a) * 0.13), cor(Color(0.36, 0.23, 0.14)))
	no.add_child(fundir(solto))
	solto.free()
	# entrada: a cortina, com a rua lá fora
	placa(no, Vector2(1.0, 2.1), Vector3(-1.0 + 2.05, 1.05, 0.03), cor(Color(0.07, 0.08, 0.17), 1.0))
	for l in [-1.0, 1.0]:
		caixa(no, Vector3(0.3, 2.2, 0.08), Vector3(1.05 + l * 0.55, 1.1, 0.08), cor(Color(0.5, 0.2, 0.52), 0.8), Vector3(0, 0, l * 0.05))
	# teias nos cantos
	var teia := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for i in 7:
		var a := i * PI / 12.0
		for r in 62:
			teia.set_pixel(int(cos(a) * r), int(sin(a) * r), Color(0.85, 0.85, 0.95, 0.34))
	for r in [14, 25, 37, 50]:
		for i in 90:
			var a := i * PI / 180.0
			var q: float = r * (1.0 - 0.09 * absf(sin(a * 6.0)))
			teia.set_pixel(int(cos(a) * q), int(sin(a) * q), Color(0.85, 0.85, 0.95, 0.3))
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	mt.albedo_texture = ImageTexture.create_from_image(teia)
	placa(no, Vector2(1.5, 1.5), Vector3(-3.03, 2.75, 0.09), mt)
	placa(no, Vector2(1.1, 1.1), Vector3(3.23, 2.9, 0.09), mt, Vector3(0, PI, 0))
	# o que brilha
	var mv := StandardMaterial3D.new()
	mv.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tela_ligada = placa(no, Vector2(0.42, 0.33), Vector3(2.3, 1.14, 0.715), mv)
	luz_da_tela = placa(no, Vector2(2.4, 2.0), Vector3(2.3, 1.12, 0.78), halo(Color(0.45, 0.8, 1.0, 0.4)))
	placa(no, Vector2(3.4, 2.6), Vector3(2.0, 0.04, 1.6), halo(Color(0.35, 0.6, 1.0, 0.24)), Vector3(-PI / 2.0, 0, 0))
	luz_do_radio = placa(no, Vector2(0.3, 0.3), Vector3(-2.52, 0.79, 0.84), halo(Color(1.0, 0.3, 0.3, 0.9)))
	cristal = bola(no, 0.17, Vector3(0, 0.74, 2.75), StandardMaterial3D.new())
	var mc: StandardMaterial3D = cristal.material_override
	mc.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mc.albedo_color = Color(0.4, 0.36, 0.62)
	brilho_cristal = placa(no, Vector2(1.4, 1.4), Vector3(0, 0.76, 2.95), halo(Color(0.7, 0.5, 1.0, 0.28)))
	luzes_da_sala["tenda"] = [[Vector3(2.2, 1.3, 1.5), Color(0.45, 0.8, 1.0) * 1.1], [Vector3(0, 0.9, 2.9), Color(0.7, 0.5, 1.0) * 0.5]]
	lista.append(Rect2(1.65, 0.0, 1.6, 0.95))
	lista.append(Rect2(-3.3, 0.0, 1.2, 0.85))
	lista.append(Rect2(-3.4, 2.1, 0.85, 0.85))
	lista.append(Rect2(2.05, 2.5, 0.7, 0.5))
	lista.append(Rect2(-1.95, 1.15, 0.4, 0.4))
	lista.append(Rect2(-0.55, 2.2, 1.1, 1.1))
	lista.append(Rect2(-0.36, 1.1, 0.72, 0.7))
	return no


## Liga e falha: chamado a cada quadro com o tempo em segundos.
func piscar(t: float, dentro: bool) -> void:
	piscar_tenda(t, dentro)


func piscar_tenda(t: float, dentro: bool) -> void:
	var mau := sin(t * 23.0) * sin(t * 7.1) + sin(t * 3.3) * 0.6
	if not dentro and letra_fraca:
		letra_fraca.visible = mau > -0.25
		brilho_fraco.visible = mau > -0.7
	if dentro and tela_ligada:
		luz_do_radio.visible = Jogo.musica_ligada
		luz_do_radio.scale = Vector3.ONE * (0.6 + 0.4 * absf(sin(t * 4.2)))
		var f := 1.0 if fmod(t, 5.3) > 0.5 else (0.25 + 0.75 * float(sin(t * 60.0) > 0.0))
		f *= 0.88 + 0.12 * sin(t * 31.0)
		(tela_ligada.material_override as StandardMaterial3D).albedo_color = Color(0.5, 0.86, 1.0) * f
		luz_da_tela.scale = Vector3.ONE * (0.75 + 0.25 * f)
		luzes_da_sala["tenda"][0][1] = Color(0.45, 0.8, 1.0) * 1.1 * f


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


## O carro do Rodgers: malha própria, com reflexo da rua (Carro3D.gd).
func _carro_do_criador(no: Node3D) -> void:
	var chao := Node3D.new()
	Veiculos3D.sombra(self, chao, Vector2(2.35, 5.3))
	chao.transform = quadro(CARRO.y, CARRO.x)
	no.add_child(chao)
	carro_do_criador = Carro3D.criar(leve)
	carro_do_criador.transform = chao.transform
	add_child(carro_do_criador)  # fora da malha fundida do modo leve
	barreiras.append(Rect2(CARRO.x - 1.0, -CARRO.y - 2.45, 2.0, 4.9))
	barreiras.append(Rect2(CRIADOR.x - 0.22, CRIADOR.z - 0.22, 0.44, 0.44))
