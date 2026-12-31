class_name Boneco3D
extends Node3D
## Gente em 3D de poucos polígonos, no espírito do PS1: corpo facetado, rosto em
## pixel art e uma malha só por pessoa (leve no celular).
## O andar é calculado, não gravado: enquanto o pé está no chão ele recua na
## mesma velocidade em que o corpo avança, e por isso não escorrega. O joelho sai
## da conta entre o quadril e o pé. A frente do boneco é -Z.

signal pisou

const TIPOS := {
	"detetive": {"pele": "e8b088", "cabelo": "c3ccd8", "corte": "curto", "cima": "35605f", "sombra": "1f3a48", "baixo": "4a4a5c", "pe": "3b3542", "peito": "3a3a48", "casaco": true, "cachecol": "b3252f"},
	"capuz": {"pele": "15111a", "cabelo": "33333f", "corte": "capuz", "cima": "363643", "sombra": "d61a8c", "baixo": "262630", "pe": "c4c4ce", "peito": "2b2b36", "mochila": "4a4a5a"},
	"celia": {"pele": "f0b48c", "cabelo": "3a2a2a", "corte": "bob", "cima": "854552", "sombra": "5b2d3a", "baixo": "2e2b36", "pe": "5a2f2a", "peito": "e9eef5", "escala": 0.95},
	"lourdes": {"pele": "f0ae86", "cabelo": "a9a9b2", "corte": "coque", "cima": "a8425c", "sombra": "7a2c44", "baixo": "7d5d52", "pe": "3c3440", "peito": "a8425c", "escala": 0.92},
	"tiao": {"pele": "a5673f", "cabelo": "3a261c", "corte": "raspado", "cima": "2f7058", "sombra": "1c4238", "baixo": "3d57a0", "pe": "c9ccd6", "peito": "26483c", "celular": true},
	"pedestre_a": {"pele": "f0ae86", "cabelo": "8a3f2a", "corte": "rabo", "cima": "bd9f45", "sombra": "8c7430", "baixo": "2f3d66", "pe": "d8d8e0", "peito": "bd9f45", "escala": 0.94},
	"pedestre_b": {"pele": "f0b496", "cabelo": "26242c", "corte": "bob", "cima": "858b86", "sombra": "5c625e", "baixo": "25252d", "pe": "3a3a44", "peito": "3f8461", "escala": 0.95},
}
enum {QUADRIL, PEITO, CABECA, BRACO_E, ANTE_E, BRACO_D, ANTE_D, COXA_E, CANELA_E, PE_E, COXA_D, CANELA_D, PE_D, SAIA_E, SAIA_D, PONTA_1, PONTA_2}
## [pai, posição no boneco em pé]
const OSSOS := [
	[-1, Vector3(0, 0.90, 0)], [QUADRIL, Vector3(0, 1.04, 0)], [PEITO, Vector3(0, 1.49, 0.01)],
	[PEITO, Vector3(-0.205, 1.41, 0)], [BRACO_E, Vector3(-0.225, 1.14, 0)], [PEITO, Vector3(0.205, 1.41, 0)], [BRACO_D, Vector3(0.225, 1.14, 0)],
	[QUADRIL, Vector3(-0.095, 0.90, 0)], [COXA_E, Vector3(-0.095, 0.48, 0)], [CANELA_E, Vector3(-0.095, 0.09, 0)],
	[QUADRIL, Vector3(0.095, 0.90, 0)], [COXA_D, Vector3(0.095, 0.48, 0)], [CANELA_D, Vector3(0.095, 0.09, 0)],
	[QUADRIL, Vector3(-0.08, 1.0, 0)], [QUADRIL, Vector3(0.08, 1.0, 0)],
	[PEITO, Vector3(-0.07, 1.43, 0.12)], [PONTA_1, Vector3(-0.07, 1.18, 0.15)],
]
const L1 := 0.42
const L2 := 0.39
const TORNOZELO := 0.09

static var _malhas := {}
static var _sombreador: Shader

var sentado := false
var falando := false
var abaixado := 0.0               # 0 em pé, 1 agachado examinando
var alcance := 0.0                # braço direito esticado para pegar algo
var fase := 0.0                   # posição no ciclo de dois passos, de 0 a 1
var rumo := 0.0                   # para onde o corpo está virado
var alvo_olhar := Vector3.INF     # ponto do mundo que a cabeça acompanha
var _andar := 0.0                 # 0 parado, 1 andando
var _corrida := 0.0
var _t := 0.0
var _olho := Vector2.ZERO
var _vel := 1.8                   # última velocidade em que andou
var _apoio := [false, false]
var _tipo: Dictionary
var _esq: Skeleton3D
var _material: ShaderMaterial


static func criar(quem: String) -> Boneco3D:
	var b := Boneco3D.new()
	b._montar(quem)
	return b


func _montar(quem: String) -> void:
	_tipo = TIPOS[quem]
	_t = randf() * 10.0
	_esq = Skeleton3D.new()
	add_child(_esq)
	for i in OSSOS.size():
		_esq.add_bone("o%d" % i)
		var pai: int = OSSOS[i][0]
		var onde: Vector3 = OSSOS[i][1]
		if pai >= 0:
			_esq.set_bone_parent(i, pai)
			onde -= OSSOS[pai][1]
		_esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, onde))
	_esq.reset_bone_poses()
	_esq.scale = Vector3(1.12, 1.0, 1.08) * float(_tipo.get("escala", 1.0))
	if not _malhas.has(quem):
		_malhas[quem] = _fazer_malha(quem)
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D rosto : source_color, filter_nearest;
uniform vec3 tom : source_color = vec3(1.0);
varying float luz;
void vertex() {
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	luz = 0.62 + 0.42 * max(dot(n, normalize(vec3(0.3, 0.85, 0.42))), -0.45);
}
void fragment() {
	// UV negativa = cor pura; o rosto usa a imagem
	vec3 c = UV.x < -0.5 ? COLOR.rgb : texture(rosto, UV).rgb;
	ALBEDO = c * tom * luz;
}
"""
	_material = ShaderMaterial.new()
	_material.shader = _sombreador
	var im: Image = load("res://assets/historia/rosto/%s.png" % quem).get_image()
	if im.is_compressed():
		im.decompress()
	_material.set_shader_parameter("rosto", ImageTexture.create_from_image(im))
	var m := MeshInstance3D.new()
	m.mesh = _malhas[quem]
	m.material_override = _material
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 1.0
	_esq.add_child(m)
	m.skin = _esq.create_skin_from_rest_transforms()
	m.skeleton = NodePath("..")
	_posar(0.0)


func tingir(c: Color) -> void:
	_material.set_shader_parameter("tom", c)


# ---------------------------------------------------------------- corpo

## Fatia do corpo: 8 pontos em volta do centro. "frente" e "tras" dizem quanto a
## face da frente e a de trás são largas (0 a 1).
static func _anel(c: Vector3, rx: float, rz: float, cor: Color, pesos: Dictionary, frente := 0.6, tras := 0.6) -> Dictionary:
	var p := []
	for q in [[-frente, -1.0], [frente, -1.0], [1.0, -0.5], [1.0, 0.5], [tras, 1.0], [-tras, 1.0], [-1.0, 0.5], [-1.0, -0.5]]:
		p.append(c + Vector3(q[0] * rx, 0, q[1] * rz))
	return {"c": c, "p": p, "cor": cor, "pesos": pesos}


static func _tri(st: SurfaceTool, v: Array, cor: Color, pesos: Array, centro: Vector3) -> void:
	var n: Vector3 = (v[1] - v[0]).cross(v[2] - v[0]).normalized()
	if n.dot((v[0] + v[1] + v[2]) / 3.0 - centro) < 0.0:
		n = -n
	for i in 3:
		var ossos := PackedInt32Array([0, 0, 0, 0])
		var quanto := PackedFloat32Array([0, 0, 0, 0])
		var k := 0
		for o in pesos[i]:
			ossos[k] = o
			quanto[k] = pesos[i][o]
			k += 1
		st.set_normal(n)
		st.set_color(cor)
		st.set_uv(Vector2(-1, -1))
		st.set_bones(ossos)
		st.set_weights(quanto)
		st.add_vertex(v[i])


## Liga as fatias de cima a baixo. "aberto" deixa a face da frente sem fechar.
static func _tubo(st: SurfaceTool, aneis: Array, aberto := false, tampas := true) -> void:
	for i in aneis.size() - 1:
		var a: Dictionary = aneis[i]
		var b: Dictionary = aneis[i + 1]
		var meio: Vector3 = (a["c"] + b["c"]) / 2.0
		for k in 8:
			if aberto and k == 0:
				continue
			var j := (k + 1) % 8
			var pa := [_peso(a, k), _peso(a, j)]
			var pb := [_peso(b, k), _peso(b, j)]
			_tri(st, [a["p"][k], a["p"][j], b["p"][j]], a["cor"], [pa[0], pa[1], pb[1]], meio)
			_tri(st, [a["p"][k], b["p"][j], b["p"][k]], a["cor"], [pa[0], pb[1], pb[0]], meio)
	if not tampas:
		return
	for ponta in [[aneis[0], aneis[1]], [aneis[-1], aneis[-2]]]:
		var a: Dictionary = ponta[0]
		for k in range(1, 7):
			_tri(st, [a["p"][0], a["p"][k], a["p"][k + 1]], a["cor"], [_peso(a, 0), _peso(a, k), _peso(a, k + 1)], ponta[1]["c"])


## Peso de um ponto da fatia. Com a chave "lados", cada metade segue um osso.
static func _peso(a: Dictionary, k: int) -> Dictionary:
	if a["pesos"].has("lados"):
		return a["pesos"]["lados"][0 if k in [0, 5, 6, 7] else 1]
	return a["pesos"]


static func _fazer_malha(quem: String) -> ArrayMesh:
	var d: Dictionary = TIPOS[quem]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pele := Color(d["pele"])
	var cima := Color(d["cima"])
	var escuro := Color(d["sombra"])
	var baixo := Color(d["baixo"])
	var pe := Color(d["pe"])
	var cabelo := Color(d["cabelo"])
	# tronco
	_tubo(st, [
		_anel(Vector3(0, 0.84, 0), 0.155, 0.105, baixo, {QUADRIL: 1.0}),
		_anel(Vector3(0, 1.0, 0), 0.16, 0.105, baixo.darkened(0.4), {QUADRIL: 1.0}),
		_anel(Vector3(0, 1.04, 0), 0.155, 0.105, cima, {QUADRIL: 0.5, PEITO: 0.5}),
		_anel(Vector3(0, 1.22, -0.005), 0.185, 0.122, cima, {PEITO: 1.0}),
		_anel(Vector3(0, 1.38, 0), 0.205, 0.118, cima.lightened(0.06), {PEITO: 1.0}),
		_anel(Vector3(0, 1.465, 0.005), 0.12, 0.085, cima, {PEITO: 1.0}),
	])
	# camisa aparecendo no peito e gola
	var fr := -0.142
	for tira in [[Vector3(-0.055, 1.43, fr + 0.028), Vector3(0.055, 1.43, fr + 0.028), Vector3(0.035, 1.05, fr + 0.012), Vector3(-0.035, 1.05, fr + 0.012), Color(d["peito"])],
			[Vector3(-0.105, 1.44, fr + 0.035), Vector3(-0.05, 1.44, fr + 0.024), Vector3(-0.03, 1.12, fr + 0.002), Vector3(-0.075, 1.24, fr + 0.0), escuro],
			[Vector3(0.105, 1.44, fr + 0.035), Vector3(0.05, 1.44, fr + 0.024), Vector3(0.03, 1.12, fr + 0.002), Vector3(0.075, 1.24, fr + 0.0), escuro]]:
		var w := [{PEITO: 1.0}, {PEITO: 1.0}, {PEITO: 1.0}]
		_tri(st, [tira[0], tira[1], tira[2]], tira[4], w, Vector3(0, 1.3, 0.3))
		_tri(st, [tira[0], tira[2], tira[3]], tira[4], w, Vector3(0, 1.3, 0.3))
	# braços e pernas
	for l in 2:
		var x := -1.0 if l == 0 else 1.0
		var br := BRACO_E if l == 0 else BRACO_D
		var an := ANTE_E if l == 0 else ANTE_D
		var cx := COXA_E if l == 0 else COXA_D
		var ca := CANELA_E if l == 0 else CANELA_D
		var pp := PE_E if l == 0 else PE_D
		_tubo(st, [
			_anel(Vector3(x * 0.185, 1.445, 0), 0.05, 0.06, cima.lightened(0.05), {br: 0.6, PEITO: 0.4}),
			_anel(Vector3(x * 0.21, 1.37, 0), 0.062, 0.07, cima, {br: 1.0}),
			_anel(Vector3(x * 0.225, 1.17, 0), 0.05, 0.056, cima, {br: 0.8, an: 0.2}),
			_anel(Vector3(x * 0.225, 1.11, 0), 0.048, 0.053, cima, {br: 0.25, an: 0.75}),
			_anel(Vector3(x * 0.228, 0.93, -0.005), 0.044, 0.05, escuro, {an: 1.0}),
			_anel(Vector3(x * 0.228, 0.89, -0.005), 0.044, 0.05, escuro, {an: 1.0}),
		])
		var mao := pele if quem != "detetive" else Color("24242c")  # luvas
		if quem == "capuz":
			mao = Color("d99a78")
		_tubo(st, [
			_anel(Vector3(x * 0.228, 0.895, -0.005), 0.024, 0.034, mao, {an: 1.0}),
			_anel(Vector3(x * 0.226, 0.84, -0.01), 0.03, 0.045, mao, {an: 1.0}),
			_anel(Vector3(x * 0.222, 0.78, -0.015), 0.02, 0.034, mao, {an: 1.0}),
		])
		_tubo(st, [
			_anel(Vector3(x * 0.092, 0.93, 0), 0.085, 0.1, baixo, {cx: 0.6, QUADRIL: 0.4}),
			_anel(Vector3(x * 0.095, 0.78, 0), 0.08, 0.09, baixo, {cx: 1.0}),
			_anel(Vector3(x * 0.095, 0.52, 0), 0.06, 0.068, baixo, {cx: 0.75, ca: 0.25}),
			_anel(Vector3(x * 0.095, 0.44, 0.004), 0.058, 0.066, baixo, {cx: 0.2, ca: 0.8}),
			_anel(Vector3(x * 0.095, 0.3, 0.012), 0.056, 0.066, pe if quem == "detetive" else baixo, {ca: 1.0}),
			_anel(Vector3(x * 0.095, 0.1, 0), 0.05, 0.056, pe if quem == "detetive" else baixo, {ca: 1.0}),
		])
		_tubo(st, [
			_anel(Vector3(x * 0.097, 0.125, 0.0), 0.046, 0.06, pe, {pp: 1.0}),
			_anel(Vector3(x * 0.098, 0.07, -0.055), 0.054, 0.13, pe, {pp: 1.0}),
			_anel(Vector3(x * 0.098, 0.025, -0.065), 0.058, 0.145, pe.darkened(0.45), {pp: 1.0}),
			_anel(Vector3(x * 0.098, 0.0, -0.065), 0.058, 0.145, pe.darkened(0.45), {pp: 1.0}),
		])
	# pescoço e cabeça
	_tubo(st, [_anel(Vector3(0, 1.44, 0.005), 0.055, 0.055, pele.darkened(0.15), {PEITO: 1.0}), _anel(Vector3(0, 1.56, 0), 0.052, 0.055, pele.darkened(0.15), {CABECA: 1.0})])
	_tubo(st, [
		_anel(Vector3(0, 1.525, -0.02), 0.062, 0.075, pele, {CABECA: 1.0}, 0.75),
		_anel(Vector3(0, 1.575, -0.01), 0.092, 0.1, pele, {CABECA: 1.0}, 0.8),
		_anel(Vector3(0, 1.7, 0), 0.1, 0.11, pele, {CABECA: 1.0}, 0.8),
		_anel(Vector3(0, 1.785, 0.01), 0.088, 0.095, pele, {CABECA: 1.0}, 0.8),
	])
	for x in [-0.102, 0.102]:
		_tubo(st, [_anel(Vector3(x, 1.61, 0.0), 0.012, 0.022, pele.darkened(0.1), {CABECA: 1.0}), _anel(Vector3(x * 1.06, 1.675, 0.005), 0.013, 0.026, pele.darkened(0.1), {CABECA: 1.0})])
	_cabelo(st, d["corte"], cabelo, escuro)
	# rosto: a imagem em pixel art, colada na frente
	var w := 0.09
	var r := [Vector3(-w, 1.745, -0.113), Vector3(w, 1.745, -0.113), Vector3(w, 1.53, -0.113), Vector3(-w, 1.53, -0.113)]
	var uvs := [Vector2(1, 0), Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)]
	for i in [0, 1, 2, 0, 2, 3]:
		st.set_normal(Vector3(0, 0.35, -0.94))
		st.set_color(Color.WHITE)
		st.set_uv(uvs[i])
		st.set_bones(PackedInt32Array([CABECA, 0, 0, 0]))
		st.set_weights(PackedFloat32Array([1, 0, 0, 0]))
		st.add_vertex(r[i])
	if d.get("casaco", false):
		_casaco(st, cima, escuro)
	if d.has("cachecol"):
		var c := Color(d["cachecol"])
		_tubo(st, [_anel(Vector3(0, 1.42, -0.005), 0.125, 0.115, c.darkened(0.25), {PEITO: 1.0}), _anel(Vector3(0, 1.485, -0.005), 0.112, 0.105, c, {PEITO: 1.0}), _anel(Vector3(0, 1.545, 0.0), 0.088, 0.088, c.lightened(0.05), {PEITO: 0.6, CABECA: 0.4})])
		for f in [-0.07, 0.05]:  # as duas pontas, soltas nas costas
			var curto := 0.0 if f < 0.0 else 0.09
			_tubo(st, [
				_anel(Vector3(f, 1.47, 0.1), 0.045, 0.02, c, {PEITO: 1.0}),
				_anel(Vector3(f, 1.34, 0.15), 0.05, 0.016, c.darkened(0.12), {PONTA_1: 1.0}),
				_anel(Vector3(f, 1.18, 0.16), 0.055, 0.014, c, {PONTA_1: 0.5, PONTA_2: 0.5}),
				_anel(Vector3(f, 0.98 + curto, 0.165), 0.058, 0.012, c.darkened(0.2), {PONTA_2: 1.0}),
			])
	if d.has("mochila"):
		var c := Color(d["mochila"])
		_tubo(st, [_anel(Vector3(0, 1.06, 0.19), 0.13, 0.07, c.darkened(0.3), {PEITO: 1.0}, 0.8, 0.8), _anel(Vector3(0, 1.3, 0.2), 0.14, 0.08, c, {PEITO: 1.0}, 0.8, 0.8), _anel(Vector3(0, 1.42, 0.17), 0.1, 0.05, c.lightened(0.1), {PEITO: 1.0}, 0.8, 0.8)])
	if d.get("celular", false):
		_tubo(st, [_anel(Vector3(0.21, 0.74, -0.03), 0.012, 0.035, Color("101018"), {ANTE_D: 1.0}, 0.9, 0.9), _anel(Vector3(0.21, 0.86, -0.03), 0.012, 0.035, Color("7fc4ff"), {ANTE_D: 1.0}, 0.9, 0.9)])
	return st.commit()


static func _cabelo(st: SurfaceTool, corte: String, c: Color, detalhe: Color) -> void:
	var k := {CABECA: 1.0}
	match corte:
		"capuz":
			_tubo(st, [
				_anel(Vector3(0, 1.47, 0.02), 0.13, 0.12, c.darkened(0.2), k, 0.7),
				_anel(Vector3(0, 1.56, 0.02), 0.128, 0.135, detalhe, k, 0.75),
				_anel(Vector3(0, 1.575, 0.02), 0.128, 0.135, c, k, 0.75),
				_anel(Vector3(0, 1.72, 0.025), 0.13, 0.14, c, k, 0.75),
				_anel(Vector3(0, 1.82, 0.035), 0.1, 0.11, c.lightened(0.08), k),
				_anel(Vector3(0, 1.86, 0.05), 0.045, 0.05, c.lightened(0.08), k),
			], true)
			return
		"bob":
			_tubo(st, [
				_anel(Vector3(0, 1.5, 0.045), 0.128, 0.085, c.darkened(0.2), k),
				_anel(Vector3(0, 1.6, 0.04), 0.135, 0.1, c, k),
				_anel(Vector3(0, 1.74, 0.03), 0.126, 0.112, c, k),
			])
			for x in [-0.108, 0.108]:
				_tubo(st, [_anel(Vector3(x, 1.52, -0.06), 0.022, 0.045, c.darkened(0.1), k), _anel(Vector3(x, 1.74, -0.05), 0.024, 0.055, c, k)])
		"rabo":
			_tubo(st, [_anel(Vector3(0, 1.72, 0.11), 0.03, 0.03, c, k), _anel(Vector3(0, 1.66, 0.17), 0.045, 0.04, c.lightened(0.08), k), _anel(Vector3(0, 1.45, 0.17), 0.022, 0.025, c.darkened(0.15), k)])
		"coque":
			_tubo(st, [_anel(Vector3(0, 1.74, 0.09), 0.03, 0.03, c, k), _anel(Vector3(0, 1.79, 0.12), 0.055, 0.05, c.lightened(0.06), k), _anel(Vector3(0, 1.85, 0.12), 0.03, 0.03, c.lightened(0.06), k)])
	var fino := 0.006 if corte == "raspado" else 0.02
	# nuca e lados, atrás das orelhas
	_tubo(st, [
		_anel(Vector3(0, 1.58, 0.05), 0.09 + fino, 0.055 + fino, c.darkened(0.18), k),
		_anel(Vector3(0, 1.68, 0.045), 0.101 + fino, 0.07 + fino, c, k),
		_anel(Vector3(0, 1.75, 0.04), 0.1 + fino, 0.075 + fino, c, k),
	])
	# topo, com a franja um pouco à frente
	_tubo(st, [
		_anel(Vector3(0, 1.735, 0.0), 0.1 + fino, 0.108 + fino, c, k, 0.8),
		_anel(Vector3(0, 1.79, 0.0), 0.098 + fino, 0.105 + fino, c.lightened(0.1), k, 0.75),
		_anel(Vector3(0, 1.825 + fino * 0.6, 0.01), 0.06, 0.065, c.lightened(0.2), k),
	])


## Sobretudo: do cinto até a canela, aberto na frente. Cada lado segue uma perna.
static func _casaco(st: SurfaceTool, c: Color, escuro: Color) -> void:
	var aba := func(s: float) -> Dictionary: return {"lados": [{SAIA_E: s, QUADRIL: 1.0 - s}, {SAIA_D: s, QUADRIL: 1.0 - s}]}
	_tubo(st, [
		_anel(Vector3(0, 1.09, 0), 0.172, 0.125, escuro, {PEITO: 0.5, QUADRIL: 0.5}, 0.35),
		_anel(Vector3(0, 1.02, 0), 0.176, 0.128, c, {QUADRIL: 1.0}, 0.3),
		_anel(Vector3(0, 0.84, 0.005), 0.215, 0.155, c, aba.call(0.6), 0.22),
		_anel(Vector3(0, 0.7, 0.012), 0.235, 0.178, c.darkened(0.08), aba.call(1.0), 0.2),
		_anel(Vector3(0, 0.56, 0.02), 0.255, 0.198, escuro, aba.call(1.0), 0.2),
		_anel(Vector3(0, 0.52, 0.02), 0.257, 0.2, escuro, aba.call(1.0), 0.2),
	], true, false)


# ---------------------------------------------------------------- movimento

## Vira na hora, sem girar o corpo aos poucos.
func encarar(dir: Vector3) -> void:
	rumo = atan2(-dir.x, -dir.z)
	rotation.y = rumo


## Quanto o corpo já está de frente para a direção (1 = alinhado).
func alinhado(dir: Vector3) -> float:
	return Vector3(-sin(rumo), 0, -cos(rumo)).dot(dir)


## Um quadro de animação: "vel" em m/s é a velocidade real no chão.
func mover(dt: float, vel: float, dir := Vector3.ZERO) -> void:
	_t += dt
	vel /= _esq.scale.z  # a passada cresce com o tamanho do corpo
	var gira := 0.0
	if dir != Vector3.ZERO:
		var falta := wrapf(atan2(-dir.x, -dir.z) - rumo, -PI, PI)
		gira = clampf(falta, -11.0 * dt, 11.0 * dt)
		rumo = wrapf(rumo + gira, -PI, PI)
	rotation.y = rumo
	var anda := vel > 0.08 or absf(gira) > 0.02
	_andar = move_toward(_andar, 1.0 if anda else 0.0, dt * 6.0)
	_corrida = move_toward(_corrida, smoothstep(2.4, 3.4, vel), dt * 4.0)
	if anda:
		_vel = maxf(vel, 0.7)
		# virando parado ele dá passinhos no lugar
		fase = fposmod(fase + _vel * dt / passada(_vel), 1.0)
	elif _andar <= 0.0:
		fase = 0.0
	_posar(dt)


## Metros percorridos em um ciclo (dois passos).
func passada(vel: float) -> float:
	return lerpf(1.2 * sqrt(clampf(vel, 0.5, 2.4) / 1.8), 2.35, _corrida)


func _girar(osso: int, x: float, y := 0.0, z := 0.0) -> void:
	_esq.set_bone_pose_rotation(osso, Quaternion.from_euler(Vector3(x, y, z)))


func _posar(dt: float) -> void:
	if sentado:
		_posar_sentado(dt)
		return
	var apoio := lerpf(0.6, 0.38, _corrida)     # parte do ciclo com o pé no chão
	var meio := passada(_vel) * apoio / 2.0
	var respira := sin(_t * 1.7)
	var agacha := smoothstep(0.0, 1.0, abaixado)
	# o quadril sobe e desce duas vezes por ciclo e balança para o pé de apoio
	var onda := cos(fase * TAU * 2.0)
	var desce := _andar * lerpf(0.058 + 0.018 * onda, 0.085 + 0.04 * onda, _corrida) + 0.012 + agacha * 0.34 + 0.004 * respira
	var lado := sin(fase * TAU) * 0.034 * _andar * (1.0 - _corrida * 0.5)
	_esq.set_bone_pose_position(QUADRIL, Vector3(lado, 0.90 - desce, agacha * 0.1))
	var torce := cos(fase * TAU) * _andar * lerpf(0.12, 0.2, _corrida)
	_girar(QUADRIL, 0.0, torce, -lado * 1.6)
	var coxas := [0.0, 0.0]
	var pes := [0.0, 0.0]
	for l in 2:
		var p := fposmod(fase + 0.5 * l, 1.0)
		var z: float                              # pé em relação ao quadril; -z é a frente
		var y := 0.0
		var bico := 0.0                           # inclinação do pé, positivo = ponta para cima
		if p < apoio:
			var k := p / apoio
			z = lerpf(-meio, meio, k)             # recua junto com o chão: não escorrega
			bico = 0.34 * smoothstep(0.16, 0.0, k) - 0.6 * smoothstep(0.7, 1.0, k)
			y = 0.085 * smoothstep(0.7, 1.0, k)   # o calcanhar levanta antes de sair
		else:
			var k := (p - apoio) / (1.0 - apoio)
			z = lerpf(meio, -meio, smoothstep(0.0, 1.0, k))
			y = lerpf(0.085, 0.0, k) + sin(PI * k) * lerpf(0.085, 0.27, _corrida)
			bico = lerpf(-0.6, 0.34, smoothstep(0.1, 0.9, k)) - sin(PI * k) * 0.5 * _corrida
		var no_chao := p < apoio * 0.5
		if no_chao and not _apoio[l] and _andar > 0.5 and dt > 0.0:
			pisou.emit()
		_apoio[l] = no_chao
		z += (-0.095 if l == 0 else 0.095) * sin(torce)  # desconta o giro do quadril
		z = lerpf(0.02 - 0.05 * l, z, _andar) + agacha * (-0.2 if l == 0 else 0.22)
		y = y * _andar + (agacha * 0.07 if l == 1 else 0.0)
		bico = bico * _andar - (agacha * 0.6 if l == 1 else 0.0)
		pes[l] = z
		coxas[l] = _perna(l, z - agacha * 0.1, TORNOZELO + y - (0.90 - desce), bico)
	# o tronco compensa o quadril e se inclina na corrida
	var inclina := -(0.035 * _andar + 0.2 * _corrida) - agacha * 0.55 - alcance * 0.12
	_girar(PEITO, inclina + 0.012 * respira, -torce * 1.9, lado * 0.8)
	_cabeca(dt, torce * 0.9, -inclina * 0.75 + 0.02 * onda * _corrida)
	for l in 2:
		var x := -1.0 if l == 0 else 1.0
		var vai: float = pes[l] * lerpf(1.25, 2.0, _corrida) * _andar  # braço oposto à perna
		var braco := vai + 0.02 * respira
		var dobra := 0.14 + _andar * lerpf(0.2 + maxf(0.0, vai) * 0.5, 1.45, _corrida)
		if l == 1:
			braco = lerpf(braco, 1.25, maxf(alcance, agacha * 0.8))
			dobra = lerpf(dobra, 0.35, maxf(alcance, agacha * 0.8))
			if _tipo.get("celular", false):
				braco = 0.45
				dobra = 1.6
		_girar(BRACO_E if l == 0 else BRACO_D, braco, 0.0, x * (0.07 + 0.05 * _corrida))
		_girar(ANTE_E if l == 0 else ANTE_D, dobra)
	# a aba do casaco vai com a perna da frente e fica para trás com o vento
	var vento := -_andar * lerpf(0.05, 0.34, _corrida)
	for l in 2:
		_girar(SAIA_E if l == 0 else SAIA_D, coxas[l] * lerpf(0.5, 0.42, _corrida) + vento + sin(_t * 9.0 + l * 2.0) * 0.03 * _andar, 0.0, (-1.0 if l == 0 else 1.0) * (0.03 + agacha * 0.1))
	var solta := -_andar * lerpf(0.25, 1.05, _corrida)
	_girar(PONTA_1, solta + sin(_t * 7.0) * (0.03 + 0.09 * _andar), sin(_t * 5.0) * 0.1 * _andar)
	_girar(PONTA_2, solta * 0.45 + sin(_t * 7.0 - 1.2) * (0.05 + 0.2 * _andar))


## Dobra quadril e joelho para o tornozelo chegar em (y, z). Devolve o ângulo da coxa.
func _perna(l: int, z: float, y: float, bico: float) -> float:
	var d := clampf(Vector2(y, z).length(), 0.2, L1 + L2 - 0.002)
	var dir := atan2(-z, -y)
	var coxa := dir + acos(clampf((L1 * L1 + d * d - L2 * L2) / (2.0 * L1 * d), -1.0, 1.0))
	var canela := dir - acos(clampf((L2 * L2 + d * d - L1 * L1) / (2.0 * L2 * d), -1.0, 1.0))
	_girar(COXA_E if l == 0 else COXA_D, coxa)
	_girar(CANELA_E if l == 0 else CANELA_D, canela - coxa)
	_girar(PE_E if l == 0 else PE_D, bico - canela)
	return coxa


func _cabeca(dt: float, y: float, x: float) -> void:
	var quer := Vector2.ZERO
	if alvo_olhar != Vector3.INF and is_inside_tree():
		var l := global_transform.affine_inverse() * alvo_olhar
		var a := atan2(-l.x, -l.z)
		if absf(a) < 1.9:
			quer = Vector2(clampf(a, -1.0, 1.0), clampf((l.y - (1.1 if sentado else 1.65)) / maxf(0.6, Vector2(l.x, l.z).length()), -0.4, 0.4))
	_olho = _olho.lerp(quer, 1.0 - exp(-5.0 * dt))
	var fala := sin(_t * 8.0) * 0.045 if falando else 0.0
	_girar(CABECA, x + _olho.y + fala + sin(_t * 0.9) * 0.02, y + _olho.x + sin(_t * 0.5) * 0.05, sin(_t * 0.7) * 0.02)


func _posar_sentado(dt: float) -> void:
	var respira := sin(_t * 1.5)
	_esq.set_bone_pose_position(QUADRIL, Vector3(0, 0.5, 0))
	_girar(PEITO, -0.06 + 0.015 * respira)
	_cabeca(dt, 0.0, -0.1 if _tipo.get("celular", false) and alvo_olhar == Vector3.INF else 0.0)
	for l in 2:
		_girar(COXA_E if l == 0 else COXA_D, 1.5, 0.0, (-0.06 if l == 0 else 0.06))
		_girar(CANELA_E if l == 0 else CANELA_D, -1.5)
		_girar(BRACO_E if l == 0 else BRACO_D, 0.45 + 0.01 * respira, 0.0, (-0.1 if l == 0 else 0.1))
		_girar(ANTE_E if l == 0 else ANTE_D, 1.45 if l == 1 and _tipo.get("celular", false) else 0.8, (-0.4 if l == 0 else 0.4))
