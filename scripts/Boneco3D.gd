class_name Boneco3D
extends Node3D
## Pessoa em 3D do Modo História (Microsoft Rocketbox, licença MIT, preparada por
## tools/preparar_gente.py). O corpo usa animações gravadas; aqui se escolhe qual
## tocar e se acerta a velocidade dela com a do chão, para o pé não escorregar.
## Por cima da animação entram a cabeça que acompanha alguém, a boca que mexe na
## fala e o cachecol. A frente do boneco é -Z.

signal pisou

const PASTA := "res://assets/gente/"
const MULHERES := ["lourdes", "celia", "pedestre_a", "zaira", "ivone", "carla", "pedestre_d", "cida", "ajudante_b", "suelen", "neide", "priscila", "helena", "violeta", "irene", "amina"]
## [luz geral, luz de cima, direção de onde ela vem]
const AMBIENTES := {
	"rua": [Color(0.36, 0.38, 0.56), Color(0.42, 0.46, 0.66), Vector3(0.3, 0.9, 0.35)],
	"praca": [Color(0.66, 0.69, 0.76), Color(0.40, 0.39, 0.36), Vector3(-0.35, 0.85, 0.4)],
	"banco": [Color(0.72, 0.72, 0.70), Color(0.40, 0.38, 0.34), Vector3(0.1, 0.9, 0.5)],
	"pensao": [Color(0.60, 0.58, 0.56), Color(0.38, 0.36, 0.33), Vector3(-0.3, 0.75, 0.6)],
	"escritorio": [Color(0.62, 0.66, 0.66), Color(0.38, 0.40, 0.40), Vector3(0.1, 0.9, 0.5)],
	"rua_velha": [Color(0.64, 0.55, 0.52), Color(0.60, 0.46, 0.32), Vector3(-0.55, 0.55, 0.5)],
	"parque": [Color(0.44, 0.45, 0.60), Color(0.46, 0.44, 0.50), Vector3(0.25, 0.85, 0.4)],
	"salao": [Color(0.60, 0.54, 0.50), Color(0.50, 0.42, 0.32), Vector3(0.1, 0.9, 0.5)],
	"bastidor": [Color(0.52, 0.48, 0.52), Color(0.44, 0.38, 0.32), Vector3(0.1, 0.8, 0.6)],
	"olho": [Color(0.70, 0.71, 0.73), Color(0.36, 0.35, 0.33), Vector3(0.1, 0.9, 0.5)],
	"acervo": [Color(0.56, 0.56, 0.54), Color(0.42, 0.38, 0.30), Vector3(-0.3, 0.8, 0.6)],
	"onibus": [Color(0.66, 0.66, 0.66), Color(0.38, 0.36, 0.32), Vector3(0.1, 0.9, 0.5)],
	"jardim": [Color(0.68, 0.64, 0.62), Color(0.56, 0.44, 0.30), Vector3(-0.45, 0.6, 0.55)],
	"estufa": [Color(0.70, 0.72, 0.66), Color(0.44, 0.40, 0.28), Vector3(-0.3, 0.85, 0.5)],
	"mirante": [Color(0.50, 0.48, 0.60), Color(0.48, 0.38, 0.40), Vector3(0.3, 0.7, 0.6)],
	"saguao": [Color(0.50, 0.50, 0.46), Color(0.36, 0.35, 0.29), Vector3(0.1, 0.9, 0.5)],
	"central": [Color(0.60, 0.63, 0.60), Color(0.40, 0.42, 0.38), Vector3(0.1, 0.9, 0.5)],
	"gabinete": [Color(0.46, 0.40, 0.38), Color(0.40, 0.31, 0.22), Vector3(-0.35, 0.75, 0.6)],
	"casa": [Color(0.62, 0.57, 0.52), Color(0.38, 0.33, 0.27), Vector3(-0.2, 0.75, 0.6)],
	"tenda": [Color(0.20, 0.17, 0.27), Color(0.16, 0.12, 0.22), Vector3(-0.3, 0.8, 0.5)],
	"agencia": [Color(0.66, 0.7, 0.74), Color(0.4, 0.42, 0.42), Vector3(0.1, 0.9, 0.5)],
}

static var _cenas := {}
static var _acervo := {}          # "m" e "f": [biblioteca de animações, medidas]
static var _sombreador: Shader

var sentado := false
var pensando := false             # sentado, mão no queixo e olhos fechados
var falando := false
var danca := ""                   # "conduz", "segue" ou "pilota": braços no par ou no guidão
var rotina: Array = []            # sentado na mesa: animações que se alternam
var _troca := 0.0
var rumo := 0.0
var fase := 0.0                   # posição no ciclo da caminhada, de 0 a 1
var alvo_olhar := Vector3.INF     # ponto do mundo que a cabeça acompanha
var agachado := false
var proporcao := 1.0              # altura em relação a um adulto
var _quadril := -1
var _quadril_posto := Vector3.INF
var _quem := ""
var _t := 0.0
var _esq: Skeleton3D
var _anim: AnimationPlayer
var _medidas: Dictionary
var _material: ShaderMaterial
var _tocando := ""
var _gesto := ""
var _olho := Vector2.ZERO
var _vel := 0.0
var _boca := 0.0
var _distraido := 6.0
var _eixo_boca := Vector3.RIGHT
var _luz_pos := Vector3.ZERO
var _luz_cor := Color.BLACK


static func criar(quem: String) -> Boneco3D:
	var b := Boneco3D.new()
	b._montar(quem)
	return b


static func _cena(quem: String) -> Node3D:
	if not _cenas.has(quem):
		_cenas[quem] = load(PASTA + quem + ".glb")
	return _cenas[quem].instantiate()


static func _animacoes(sexo: String) -> Array:
	if not _acervo.has(sexo):
		var dono := _cena("lourdes" if sexo == "f" else "detetive")
		var bib: AnimationLibrary = dono.find_children("*", "AnimationPlayer", true, false)[0].get_animation_library("")
		dono.free()
		var medidas: Dictionary = load(PASTA + "passos_%s.json" % sexo).data
		for nome in medidas:
			bib.get_animation(nome).loop_mode = Animation.LOOP_LINEAR if medidas[nome]["ciclo"] else Animation.LOOP_NONE
		_acervo[sexo] = [bib, medidas]
	return _acervo[sexo]


func _montar(quem: String) -> void:
	_quem = quem
	_t = randf() * 10.0
	_distraido = randf_range(5.0, 12.0)
	var corpo := _cena(quem)
	corpo.rotation.y = PI  # o modelo olha para +Z
	add_child(corpo)
	for a in corpo.find_children("*", "AnimationPlayer", true, false):
		a.free()
	_esq = corpo.find_children("*", "Skeleton3D", true, false)[0]
	var acervo := _animacoes("f" if quem in MULHERES else "m")
	_medidas = acervo[1]
	_anim = AnimationPlayer.new()
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_anim.add_animation_library("", acervo[0])
	corpo.add_child(_anim)  # o nó raiz das trilhas é o pai, "corpo"
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D pele : source_color, filter_linear_mipmap;
uniform vec3 geral = vec3(0.6);
uniform vec3 cima = vec3(0.5);
uniform vec3 dir = vec3(0.3, 0.9, 0.4);
uniform vec3 ponto = vec3(0.0);
uniform vec3 cor_ponto = vec3(0.0);
varying vec3 luz;
// luz calculada por vértice, como nos jogos do PS2
void vertex() {
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 d = ponto - p;
	luz = geral * (0.82 + 0.18 * n.y) + cima * max(dot(n, normalize(dir)), 0.0)
		+ cor_ponto * max(dot(n, normalize(d)) * 0.75 + 0.25, 0.0) / (1.0 + dot(d, d) * 0.09);
}
void fragment() {
	vec4 c = texture(pele, UV);
	ALBEDO = pow(c.rgb, vec3(0.88)) * luz * 1.25;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
}
"""
	_material = ShaderMaterial.new()
	_material.shader = _sombreador
	_material.set_shader_parameter("pele", load(PASTA + quem + ".png"))
	var malha: MeshInstance3D = corpo.find_children("*", "MeshInstance3D", true, false)[0]
	malha.material_override = _material
	malha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	malha.extra_cull_margin = 1.5
	_quadril = _esq.find_bone("Bip01 Pelvis")
	proporcao = _esq.get_bone_global_rest(_quadril).origin.y / 0.895
	if absf(proporcao - 1.0) < 0.06:
		proporcao = 1.0
	_achar_boca()
	_expressao()
	if quem == "tiao":
		_por_celular()
	ambiente("rua")
	mover(0.0, 0.0)


## Descobre para que lado o osso do queixo abre a boca.
func _achar_boca() -> void:
	var q := _esq.find_bone("Bip01 MJaw")
	var labio := _esq.find_bone("Bip01 MBottomLip")
	if q < 0 or labio < 0:
		return
	var base := _esq.get_bone_global_rest(q)
	var pend: Vector3 = base.affine_inverse() * _esq.get_bone_global_rest(labio).origin
	if pend.length() < 0.001:
		pend = base.basis.inverse() * Vector3(0, -0.02, 0.06)
	var desce := INF
	for e in [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.FORWARD, Vector3.BACK]:
		var y: float = (base.basis * (Basis(e, 0.2) * pend)).y
		if y < desce:
			desce = y
			_eixo_boca = e


## Os rostos vêm de olhos bem abertos. Aqui a pálpebra desce um pouco e o
## detetive ganha a cara fechada. Valores em milímetros, para cima e para a frente.
func _expressao() -> void:
	var mm := {"EyeBlinkTop": -2.6, "EyeBlinkBottom": 0.6}
	if _quem == "detetive":
		mm = {"EyeBlinkTop": -4.2, "EyeBlinkBottom": 1.2, "InnerEyebrow": -4.0, "OuterEyebrow": 0.5, "MouthCorner": -2.0}
	elif _quem == "lourdes":
		mm = {"EyeBlinkTop": -3.4, "EyeBlinkBottom": 1.0, "InnerEyebrow": 2.2, "OuterEyebrow": -1.6, "MouthCorner": -1.2}
	elif _quem == "norberto":  # o sorriso do cartaz
		mm = {"EyeBlinkTop": -3.0, "EyeBlinkBottom": 1.4, "MouthCorner": 3.2}
	for parte in mm:
		for l in ["R", "L"]:
			var o := _esq.find_bone("Bip01 " + l + parte)
			if o >= 0:
				var pai := _esq.get_bone_global_rest(_esq.get_bone_parent(o)).basis
				_esq.set_bone_pose_position(o, _esq.get_bone_rest(o).origin + pai.inverse() * Vector3(0, mm[parte] * 0.001, 0))


## Fecha (1) ou abre (0) os olhos.
func fechar_olhos(quanto: float) -> void:
	for l in ["R", "L"]:
		var o := _esq.find_bone("Bip01 " + l + "EyeBlinkTop")
		if o >= 0:
			var pai := _esq.get_bone_global_rest(_esq.get_bone_parent(o)).basis
			_esq.set_bone_pose_position(o, _esq.get_bone_rest(o).origin + pai.inverse() * Vector3(0, lerpf(-0.0042, -0.0125, quanto), 0))


## Vira aparição: luz azulada que se soma à cena. forca de 0 a 1.
func assombrar(forca: float) -> void:
	var m := _esq.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	if not m.material_override.has_meta("alma"):
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_always, shadows_disabled;
uniform sampler2D pele : source_color, filter_linear_mipmap;
uniform float forca = 0.0;
varying float alto;
varying float beira;
void vertex() {
	alto = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	beira = 1.0 - abs(normalize(MODELVIEW_NORMAL_MATRIX * NORMAL).z);
}
void fragment() {
	vec4 c = texture(pele, UV);
	if (c.a < 0.45 || (c.r > 0.35 && c.b < c.r * 0.35)) discard;  // o brinco vazaria pela testa
	float some = smoothstep(0.15, 1.05, alto);
	float onda = 0.85 + 0.15 * sin(alto * 60.0 - TIME * 5.0);
	ALBEDO = (c.rgb * vec3(0.75, 0.8, 1.25) + beira * beira * vec3(0.35, 0.25, 0.8)) * some * onda * forca;
}
"""
		var alma := ShaderMaterial.new()
		alma.shader = sh
		alma.set_meta("alma", true)
		alma.set_shader_parameter("pele", load(PASTA + _quem + ".png"))
		m.material_override = alma
	(m.material_override as ShaderMaterial).set_shader_parameter("forca", forca)


## Copo americano na mão direita.
func dar_copo() -> void:
	var presa := BoneAttachment3D.new()
	presa.bone_name = "Bip01 R Hand"
	_esq.add_child(presa)
	var c := MeshInstance3D.new()
	var b := CylinderMesh.new()
	b.top_radius = 0.036
	b.bottom_radius = 0.028
	b.height = 0.1
	b.radial_segments = 8
	b.rings = 1
	c.mesh = b
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.92, 0.7, 0.28)
	c.material_override = m
	c.position = Vector3(0.09, -0.04, 0.0)
	c.rotation = Vector3(PI / 2.0, 0, 0)
	presa.add_child(c)


## Fone de atendente: arco, duas conchas e o microfone.
func dar_fone() -> void:
	var presa := BoneAttachment3D.new()
	presa.bone_name = "Bip01 Head"
	_esq.add_child(presa)
	# o arco é montado no espaço do corpo e levado para o do osso
	var osso := _esq.find_bone("Bip01 Head")
	var base := _esq.get_bone_global_rest(osso)
	var volta := base.affine_inverse()
	var olho := _esq.find_bone("Bip01 REye")
	var c := Vector3(0, _esq.get_bone_global_rest(olho).origin.y + 0.005, base.origin.z + 0.012) if olho >= 0 else base.origin + Vector3(0, 0.09, 0.02)
	var preto := StandardMaterial3D.new()
	preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	preto.albedo_color = Color(0.10, 0.10, 0.12)
	var pecas: Array = []
	for i in 8:
		var a := PI * (i + 0.5) / 8.0
		pecas.append([Vector3(0.018, 0.010, 0.046), Vector3(cos(a) * 0.088, sin(a) * 0.118, -0.01), Vector3(0, 0, a + PI / 2.0)])
	for l in [-1.0, 1.0]:
		pecas.append([Vector3(0.026, 0.066, 0.056), Vector3(l * 0.088, -0.008, -0.01), Vector3.ZERO])
	pecas.append([Vector3(0.007, 0.007, 0.088), Vector3(0.082, -0.05, 0.035), Vector3(0.35, -0.25, 0)])
	pecas.append([Vector3(0.016, 0.016, 0.022), Vector3(0.066, -0.070, 0.082), Vector3.ZERO])
	var st := SurfaceTool.new()
	for p in pecas:
		var b := BoxMesh.new()
		b.size = Vector3(0.046, 0.010, 0.020) if p[2].z != 0.0 else p[0]
		st.append_from(b, 0, volta * Transform3D(Basis.from_euler(p[2]), c + p[1]))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = preto
	presa.add_child(m)


## Capacete aberto na frente: uma casca sem o pedaço do rosto, com aba e faixa.
func dar_capacete(tinta: Color) -> void:
	var presa := BoneAttachment3D.new()
	presa.bone_name = "Bip01 Head"
	_esq.add_child(presa)
	var osso := _esq.find_bone("Bip01 Head")
	var base := _esq.get_bone_global_rest(osso)
	var volta := base.affine_inverse()
	var olho := _esq.find_bone("Bip01 REye")
	var c := Vector3(0, _esq.get_bone_global_rest(olho).origin.y + 0.012, base.origin.z + 0.008) if olho >= 0 else base.origin + Vector3(0, 0.10, 0.02)
	var r := Vector3(0.122, 0.150, 0.146)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		for j in 20:
			var e0 := lerpf(-0.72, PI / 2.0, i / 9.0)
			var e1 := lerpf(-0.72, PI / 2.0, (i + 1) / 9.0)
			var g0 := TAU * j / 20.0
			var g1 := TAU * (j + 1) / 20.0
			if absf(wrapf((g0 + g1) / 2.0, -PI, PI)) < 1.05 and e1 < 0.62:
				continue  # o rosto
			var t := tinta if absf(sin((g0 + g1) / 2.0)) > 0.25 else Color(0.96, 0.94, 0.88)
			for v in [[e0, g0], [e1, g1], [e0, g1], [e0, g0], [e1, g0], [e1, g1]]:
				var p := Vector3(sin(v[1]) * cos(v[0]) * r.x, sin(v[0]) * r.y, cos(v[1]) * cos(v[0]) * r.z)
				st.set_color(t * (0.72 + 0.28 * clampf(sin(v[0]) + 0.4, 0.0, 1.0)))
				st.add_vertex(volta * (c + p))
	for k in 7:  # aba
		var g := -0.9 + k * 0.3
		for v in [[g - 0.15, 0.0], [g + 0.15, 0.0], [g + 0.15, 1.0], [g - 0.15, 0.0], [g + 0.15, 1.0], [g - 0.15, 1.0]]:
			st.set_color(tinta.darkened(0.45))
			st.add_vertex(volta * (c + Vector3(sin(v[0]) * (r.x * 0.84 + v[1] * 0.03), 0.082 - v[1] * 0.012, cos(v[0]) * (r.z * 0.84 + v[1] * 0.05))))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	presa.add_child(m)


## Taco de beisebol na mão direita, para o capanga.
func dar_taco() -> void:
	var presa := BoneAttachment3D.new()
	presa.bone_name = "Bip01 R Hand"
	_esq.add_child(presa)
	for p in [[0.5, 0.019, 0.036, Vector3(0, 0.43, 0), Color(0.90, 0.62, 0.20)], [0.24, 0.017, 0.019, Vector3(0, 0.06, 0), Color(0.15, 0.13, 0.15)], [0.03, 0.03, 0.03, Vector3(0, -0.07, 0), Color(0.90, 0.62, 0.20)]]:
		var c := MeshInstance3D.new()
		var b := CylinderMesh.new()
		b.height = p[0]
		b.bottom_radius = p[1]
		b.top_radius = p[2]
		b.radial_segments = 10
		b.rings = 1
		c.mesh = b
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = p[4]
		c.material_override = m
		var giro := Basis(Vector3.RIGHT, PI / 2.0)
		c.transform = Transform3D(giro, Vector3(0.09, -0.03, 0.0) + giro * (p[3] as Vector3))
		presa.add_child(c)


func _por_celular() -> void:
	var presa := BoneAttachment3D.new()
	presa.bone_name = "Bip01 R Hand"
	_esq.add_child(presa)
	var c := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(0.012, 0.13, 0.068)
	c.mesh = b
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.42, 0.62, 0.85)
	c.material_override = m
	c.position = Vector3(0.09, -0.035, 0.0)
	presa.add_child(c)


# ---------------------------------------------------------------- luz

func ambiente(nome: String) -> void:
	var a: Array = AMBIENTES[nome]
	_material.set_shader_parameter("geral", Vector3(a[0].r, a[0].g, a[0].b))
	_material.set_shader_parameter("cima", Vector3(a[1].r, a[1].g, a[1].b))
	_material.set_shader_parameter("dir", a[2])


## Clareia com o letreiro ou poste mais próximo. fontes: [[posição, cor], ...]
func iluminar(fontes: Array, dt: float) -> void:
	var aqui := global_position + Vector3(0, 1.2, 0)
	var melhor := []
	var nota := 0.0
	for f in fontes:
		var forca: float = (f[1].r + f[1].g + f[1].b) / (1.0 + aqui.distance_squared_to(f[0]) * 0.09)
		if forca > nota:
			nota = forca
			melhor = f
	var alvo_cor := Color.BLACK
	if not melhor.is_empty():
		alvo_cor = melhor[1]
		_luz_pos = melhor[0] if _luz_cor.v < 0.02 else _luz_pos.lerp(melhor[0], 1.0 - exp(-4.0 * dt))
	_luz_cor = _luz_cor.lerp(alvo_cor, 1.0 - exp(-4.0 * dt)) if dt > 0.0 else alvo_cor
	_material.set_shader_parameter("ponto", _luz_pos)
	_material.set_shader_parameter("cor_ponto", Vector3(_luz_cor.r, _luz_cor.g, _luz_cor.b))


# ---------------------------------------------------------------- movimento

var _guardado := 0.0

## Como mover(), mas quem está longe da câmera anima com menos quadros.
func mover_de_longe(dt: float, vel: float, dir: Vector3, distancia: float) -> void:
	_guardado += dt
	if distancia < 11.0 or _guardado > (0.06 if distancia < 28.0 else 0.11):
		mover(_guardado, vel, dir)
		_guardado = 0.0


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
	_vel = vel
	var gira := 0.0
	if dir != Vector3.ZERO:
		var falta := wrapf(atan2(-dir.x, -dir.z) - rumo, -PI, PI)
		var ritmo := 9.0 if vel < 2.4 else 7.0
		gira = clampf(falta * 0.3, -ritmo * dt, ritmo * dt) if absf(falta) < 0.25 else clampf(falta, -ritmo * dt, ritmo * dt)
		rumo = wrapf(rumo + gira, -PI, PI)
	rotation.y = rumo
	if _gesto == "":
		_escolher(vel, absf(gira) > 0.012, dt)
	var antes := _anim.current_animation_position
	_anim.advance(dt)
	_abaixar_quadril()
	if _tocando in ["andar", "correr"]:
		_ouvir_passos(antes)
	_por_cima(dt)


func _escolher(vel: float, girando: bool, dt: float) -> void:
	if pensando:
		_tocar("pensar", 0.6)
	elif sentado and not rotina.is_empty():
		_troca -= dt
		if falando:
			_tocar("papo", 0.4)
			_troca = 0.5
		elif _troca < 0.0:
			_troca = randf_range(5.0, 9.0)
			_tocar(rotina[randi() % rotina.size()], 0.5)
	elif sentado:
		var tipo := "sentado_fala" if falando else ("sentado" if _medidas.has("sentado") else "celular")
		_tocar(tipo, 0.5)
	elif _medidas.has("correr") and vel > (2.2 if _tocando == "correr" else 2.6):
		_tocar("correr", 0.22)
		_anim.speed_scale = clampf(vel / _passo_por_segundo("correr"), 0.7, 1.6)
	elif vel > 0.08 or girando:
		_tocar("andar", 0.2)
		_anim.speed_scale = clampf(maxf(vel, 0.7) / _passo_por_segundo("andar"), 0.35, 1.9)
	elif falando:
		_tocar("falar", 0.4)
	elif _tocando == "olhar" and _anim.is_playing():
		pass
	else:
		_distraido -= dt
		if _distraido < 0.0 and _medidas.has("olhar") and alvo_olhar == Vector3.INF:
			_distraido = randf_range(9.0, 18.0)
			_tocar("olhar", 0.4)
		else:
			_tocar("parado", 0.28)


func _passo_por_segundo(nome: String) -> float:
	return float(_medidas[nome]["metros"]) / float(_medidas[nome]["dur"])


func _tocar(nome: String, mistura: float) -> void:
	if _tocando == nome:
		return
	var de := _tocando
	_tocando = nome
	_anim.speed_scale = 1.0
	_anim.play(nome, mistura if de != "" else 0.0)
	if nome in ["andar", "correr"]:
		# entra no ponto do ciclo em que o mesmo pé está no chão
		var onde := float(_medidas[nome]["esq"]) + 0.12
		if de in ["andar", "correr"]:
			onde = fase - float(_medidas[de]["esq"]) + float(_medidas[nome]["esq"])
		_anim.seek(fposmod(onde, 1.0) * _anim.current_animation_length, false)
		fase = fposmod(onde, 1.0)


func _ouvir_passos(_antes: float) -> void:
	var nova := _anim.current_animation_position / maxf(0.01, _anim.current_animation_length)
	for pe in ["esq", "dir"]:
		var toque: float = _medidas[_tocando][pe]
		var andou := fposmod(nova - fase, 1.0)
		if andou < 0.5 and fposmod(toque - fase, 1.0) < andou:
			pisou.emit()
	fase = nova


## Toca um gesto inteiro ("agachar", "levantar", "pegar") e devolve quando acaba.
## "de" e "ate" são frações da animação.
func gesto(nome: String, ritmo := 1.0, de := 0.0, ate := 1.0) -> void:
	if not _medidas.has(nome):
		return
	_gesto = nome
	_tocando = nome
	_anim.speed_scale = ritmo
	_anim.play(nome, 0.25)
	var dura := _anim.get_animation(nome).length
	_anim.seek(de * dura, false)
	var limite := Time.get_ticks_msec() + int(1000.0 * dura / ritmo) + 1500
	while is_inside_tree() and _gesto == nome and _anim.current_animation == nome and _anim.current_animation_position < ate * dura - 0.05 and Time.get_ticks_msec() < limite:
		await get_tree().process_frame


## As animações foram gravadas com adultos: numa criança, o quadril desce junto.
func _abaixar_quadril() -> void:
	if proporcao == 1.0:
		return
	var p := _esq.get_bone_pose_position(_quadril)
	if not p.is_equal_approx(_quadril_posto):
		_quadril_posto = p * proporcao
		_esq.set_bone_pose_position(_quadril, _quadril_posto)


## Congela num ponto de uma animação: agachado olhando a roda, por exemplo.
func posar(nome: String, onde: float) -> void:
	if not _medidas.has(nome):
		return
	agachado = nome == "agachar"
	_gesto = nome
	_tocando = nome
	_anim.play(nome)
	_anim.seek(onde * _anim.get_animation(nome).length, true)
	_anim.speed_scale = 0.0


## Libera o corpo para voltar a andar ou ficar parado.
func soltar() -> void:
	_gesto = ""


# ---------------------------------------------------------------- por cima da animação

func _girar_no_mundo(osso: int, r: Basis) -> void:
	var pai := _esq.get_bone_global_pose(_esq.get_bone_parent(osso)).basis.orthonormalized()
	var atual := _esq.get_bone_global_pose(osso).basis.orthonormalized()
	_esq.set_bone_pose_rotation(osso, (pai.inverse() * r * atual).get_rotation_quaternion())


## Braços de baile, no espaço do esqueleto (frente +Z, esquerda +X): [braço, antebraço].
const BRACOS := {
	"conduz": {"L": [Vector3(0.80, -0.50, 0.34), Vector3(0.30, 0.62, 0.72)], "R": [Vector3(-0.50, -0.66, 0.56), Vector3(0.52, 0.02, 0.85)]},
	"pilota": {"L": [Vector3(0.34, -0.62, 0.70), Vector3(0.10, -0.04, 1.0)], "R": [Vector3(-0.34, -0.62, 0.70), Vector3(-0.10, -0.04, 1.0)]},
	"segue": {"R": [Vector3(-0.80, -0.50, 0.34), Vector3(-0.30, 0.62, 0.72)], "L": [Vector3(0.46, -0.34, 0.82), Vector3(-0.05, 0.36, 0.93)]},
}


func _por_bracos() -> void:
	for lado in BRACOS[danca]:
		var ossos := ["UpperArm", "Forearm", "Hand"].map(func(o): return _esq.find_bone("Bip01 %s %s" % [lado, o]))
		for i in 2:
			var de := (_esq.get_bone_global_pose(ossos[i + 1]).origin - _esq.get_bone_global_pose(ossos[i]).origin).normalized()
			_girar_no_mundo(ossos[i], Basis(Quaternion(de, (BRACOS[danca][lado][i] as Vector3).normalized())))


func _por_cima(dt: float) -> void:
	if danca != "":
		_por_bracos()
	# cabeça: um pouco no pescoço, o resto na cabeça
	var quer := Vector2.ZERO
	var cab := _esq.find_bone("Bip01 Head")
	if alvo_olhar != Vector3.INF and is_inside_tree():
		var c := _esq.global_transform * _esq.get_bone_global_pose(cab).origin
		var l := (alvo_olhar - c).rotated(Vector3.UP, -rumo)
		var a := atan2(-l.x, -l.z)
		if absf(a) < 2.0:
			quer = Vector2(clampf(a, -1.05, 1.05), clampf(atan2(l.y, Vector2(l.x, l.z).length()), -0.35, 0.45))
	_olho = _olho.lerp(quer, 1.0 - exp(-5.0 * dt))
	if _olho.length() > 0.01:
		var pes := _esq.find_bone("Bip01 Neck")
		# no espaço do esqueleto a frente é +Z: subir o olhar gira em torno de -X
		_girar_no_mundo(pes, Basis(Vector3.UP, _olho.x * 0.4))
		_girar_no_mundo(cab, Basis(Vector3.UP, _olho.x * 0.6) * Basis(Vector3.RIGHT, -_olho.y))
	# boca: abre e fecha em sílabas irregulares
	var abre := 0.0
	if falando:
		abre = maxf(0.0, sin(_t * 13.0) * 0.6 + sin(_t * 7.3 + 1.0) * 0.5) * 0.26
	_boca = lerpf(_boca, abre, 1.0 - exp(-22.0 * dt))
	var queixo := _esq.find_bone("Bip01 MJaw")
	if queixo >= 0:
		_esq.set_bone_pose_rotation(queixo, _esq.get_bone_rest(queixo).basis.get_rotation_quaternion() * Quaternion(_eixo_boca, _boca))
	# cachecol: pende nas costas e voa quando ele corre
	var p1 := _esq.find_bone("Ponta1")
	if p1 >= 0:
		var solta := 0.03 + clampf(_vel * 0.09, 0.0, 0.62)
		var vento := clampf(_vel * 0.3, 0.15, 1.0)
		for i in 2:
			var osso := p1 if i == 0 else _esq.find_bone("Ponta2")
			var pai := _esq.get_bone_global_pose(_esq.get_bone_parent(osso)).basis.orthonormalized()
			var ang := solta * (1.0 if i == 0 else 1.45) + sin(_t * 8.0 - i * 1.3) * 0.11 * vento
			var alvo := Basis(Vector3.RIGHT, ang) * Basis(Vector3.FORWARD, sin(_t * 5.0 - i) * 0.1 * vento) * _esq.get_bone_global_rest(osso).basis.orthonormalized()
			_esq.set_bone_pose_rotation(osso, (pai.inverse() * alvo).get_rotation_quaternion())
