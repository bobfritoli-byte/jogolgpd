class_name Moto3D
extends Node3D
## Uma moto inteira em 3D, para ser vista de qualquer lado, com o piloto sentado.
## Desenho próprio, no jeito das clássicas. A frente é -Z. "inclinar" deita a moto
## nas curvas, empina e mergulha a frente na freada.

const ENTRE_EIXOS := 1.42

var corpo: Node3D                 # tudo o que inclina
var piloto: Boneco3D
var guidao: Node3D
var _sombra: MeshInstance3D
var _rodas: Array = []


static func criar(r: Rua3D, tinta: Color, quem := "") -> Moto3D:
	var m := Moto3D.new()
	m._montar(r, tinta, quem)
	return m


func _montar(r: Rua3D, tinta: Color, quem: String) -> void:
	_sombra = r.sombra(self, 1.5)
	corpo = Node3D.new()
	add_child(corpo)
	var preto := r.cor(Color(0.12, 0.12, 0.14), 0.6)
	var cromo := r.cor(Color(0.78, 0.80, 0.84), 0.7)
	var aco := r.cor(Color(0.46, 0.47, 0.52), 0.6)
	var lata := r.cor(tinta, 0.8)
	var escura := r.cor(tinta.darkened(0.35), 0.8)
	var couro := r.cor(Color(0.30, 0.19, 0.13), 0.7)
	var solta := Node3D.new()
	corpo.add_child(solta)
	# quadro e motor
	r.caixa(solta, Vector3(0.07, 0.07, 1.0), Vector3(0, 0.72, 0.0), preto, Vector3(0.1, 0, 0))
	r.caixa(solta, Vector3(0.3, 0.34, 0.42), Vector3(0, 0.47, -0.02), aco)
	for k in 4:  # aletas do motor
		r.caixa(solta, Vector3(0.36, 0.022, 0.36), Vector3(0, 0.50 + k * 0.045, -0.06), cromo)
	r.cilindro(solta, 0.12, 0.36, Vector3(0, 0.38, 0.08), cromo, Vector3(0, 0, PI / 2.0))
	# tanque em gota, banco e rabeta
	r.bola(solta, 0.2, Vector3(0, 0.88, -0.22), lata).scale = Vector3(0.78, 0.72, 1.55)
	r.bola(solta, 0.2, Vector3(0, 0.90, -0.22), r.cor(Color(0.95, 0.92, 0.84), 0.8)).scale = Vector3(0.80, 0.30, 1.1)
	r.caixa(solta, Vector3(0.27, 0.09, 0.62), Vector3(0, 0.79, 0.34), couro)
	r.caixa(solta, Vector3(0.24, 0.07, 0.24), Vector3(0, 0.84, 0.62), couro, Vector3(-0.2, 0, 0))
	r.caixa(solta, Vector3(0.18, 0.16, 0.4), Vector3(0, 0.66, 0.42), escura)
	# para-lama e lanterna de trás
	for k in 5:
		var a := 0.15 + k * 0.42
		r.caixa(solta, Vector3(0.17, 0.03, 0.2), Vector3(0, 0.34 + cos(a) * 0.4, 0.71 + sin(a) * 0.4), lata, Vector3(a, 0, 0))
	r.caixa(solta, Vector3(0.14, 0.08, 0.05), Vector3(0, 0.66, 1.06), r.cor(Color(1.0, 0.18, 0.12), 1.0))
	r.caixa(solta, Vector3(0.2, 0.13, 0.02), Vector3(0, 0.5, 1.08), r.cor(Color(0.92, 0.92, 0.90), 1.0))
	# escapamentos
	for l in [-1.0, 1.0]:
		r.cilindro(solta, 0.045, 0.95, Vector3(l * 0.2, 0.33, 0.5), cromo, Vector3(PI / 2.0 - 0.06, 0, 0), 0.06)
		r.cilindro(solta, 0.03, 0.34, Vector3(l * 0.17, 0.42, -0.14), cromo, Vector3(0.5, 0, 0))
		r.caixa(solta, Vector3(0.05, 0.05, 0.6), Vector3(l * 0.1, 0.34, 0.45), preto)
		r.cilindro(solta, 0.02, 0.38, Vector3(l * 0.13, 0.52, 0.66), cromo, Vector3(0.25, 0, 0))
	r.caixa(solta, Vector3(0.62, 0.03, 0.07), Vector3(0, 0.33, 0.02), preto)  # pedaleiras
	corpo.add_child(r.fundir(solta))
	solta.free()
	# frente: garfo, farol, guidão e roda, que viram juntos
	guidao = Node3D.new()
	guidao.position = Vector3(0, 0.95, -0.46)
	guidao.rotation.x = 0.0
	corpo.add_child(guidao)
	var g := Node3D.new()
	guidao.add_child(g)
	for l in [-1.0, 1.0]:
		r.cilindro(g, 0.026, 0.78, Vector3(l * 0.1, -0.28, -0.13), cromo, Vector3(0.42, 0, 0))
		r.caixa(g, Vector3(0.3, 0.03, 0.03), Vector3(l * 0.2, 0.14, 0.06), cromo, Vector3(0, -l * 0.35, l * 0.12))
		r.cilindro(g, 0.022, 0.13, Vector3(l * 0.37, 0.155, 0.13), preto, Vector3(PI / 2.0, 0, PI / 2.0 - l * 0.35))
		r.cilindro(g, 0.05, 0.02, Vector3(l * 0.3, 0.3, 0.0), cromo, Vector3(PI / 2.0, 0, 0))
		r.caixa(g, Vector3(0.012, 0.17, 0.012), Vector3(l * 0.29, 0.21, 0.02), cromo)
	r.cilindro(g, 0.1, 0.1, Vector3(0, 0.02, -0.14), cromo, Vector3(PI / 2.0, 0, 0))
	r.cilindro(g, 0.085, 0.02, Vector3(0, 0.02, -0.2), r.cor(Color(1.0, 0.96, 0.80), 1.0), Vector3(PI / 2.0, 0, 0))
	r.cilindro(g, 0.05, 0.03, Vector3(0, 0.15, -0.03), preto, Vector3(0.4, 0, 0))
	for k in 4:
		var a := -0.75 + k * 0.42
		r.caixa(g, Vector3(0.15, 0.025, 0.19), Vector3(0, -0.61 + cos(a) * 0.39, -0.25 + sin(a) * 0.39), lata, Vector3(a, 0, 0))
	guidao.add_child(r.fundir(g))
	g.free()
	for z in [-1.0, 1.0]:
		var roda := Node3D.new()
		if z < 0.0:
			guidao.add_child(roda)
			roda.position = Vector3(0, -0.61, -0.25)
		else:
			corpo.add_child(roda)
			roda.position = Vector3(0, 0.34, 0.71)
		var w := Node3D.new()
		roda.add_child(w)
		r.cilindro(w, 0.34, 0.13, Vector3.ZERO, r.cor(Color(0.10, 0.10, 0.11), 0.7), Vector3(0, 0, PI / 2.0))
		r.cilindro(w, 0.24, 0.135, Vector3.ZERO, r.cor(Color(0.34, 0.35, 0.39), 0.7), Vector3(0, 0, PI / 2.0))
		r.cilindro(w, 0.06, 0.18, Vector3.ZERO, cromo, Vector3(0, 0, PI / 2.0))
		for k in 5:
			r.caixa(w, Vector3(0.145, 0.46, 0.022), Vector3.ZERO, cromo, Vector3(k * PI / 5.0, 0, 0))
		roda.add_child(r.fundir(w))
		w.free()
		_rodas.append(roda)
	if quem != "":
		piloto = Boneco3D.criar(quem)
		corpo.add_child(piloto)
		piloto.sentado = true
		piloto.rotina = ["sentado_fala"]
		piloto.danca = "pilota"
		piloto.dar_capacete(tinta)
		piloto.position = Vector3(0, 0.34, 0.36)
		piloto.encarar(Vector3(0, 0, -1))
		for k in 12:  # já começa sentado, sem o meio do caminho
			piloto.mover(0.1, 0.0)


## lado: inclinação em radianos (positivo = esquerda). frente: positivo empina.
func inclinar(lado: float, frente: float, vira: float) -> void:
	corpo.rotation.z = lado
	corpo.rotation.x = frente
	# empinando, o giro é no eixo de trás; freando, no da frente
	var eixo := Vector3(0, 0.34, 0.71 if frente > 0.0 else -0.71)
	var gira := Basis(Vector3.RIGHT, frente)
	corpo.position = (eixo - gira * eixo) * 1.0
	guidao.rotation.y = vira


func rodar(metros: float) -> void:
	for w in _rodas:
		w.rotation.x = wrapf(w.rotation.x - metros / 0.34, -PI, PI)


func respirar(dt: float, olhar := Vector3.INF) -> void:
	if piloto:
		piloto.alvo_olhar = olhar
		piloto.mover(dt, 0.0)


## No salto, a sombra fica no chão, menor e mais clara conforme a moto sobe.
func pousar_sombra(alto: float) -> void:
	_sombra.position.y = 0.03 - maxf(0.0, alto)
	_sombra.scale = Vector3.ONE * clampf(1.0 - alto * 0.12, 0.5, 1.0)
