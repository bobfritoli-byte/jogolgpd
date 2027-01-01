class_name Bicho3D
extends Node3D
## Cachorro ou gato do Modo História (Quaternius, CC0, preparado por
## tools/preparar_bichos.py). Escolhe a animação pela velocidade. A frente é -Z.

const PASTA := "res://assets/bichos/"
## Metros por segundo em que a animação casa com o chão: [andar, correr]
const RITMO := {"caramelo": [0.95, 3.6], "malhado": [0.95, 3.6], "gato_preto": [0.55, 2.4], "gato_laranja": [0.55, 2.4]}

static var _sombreador: Shader

var tipo := ""
var rumo := 0.0
var cheirando := false
var _anim: AnimationPlayer
var _tocando := ""
var _material: ShaderMaterial
var _guardado := 0.0


static func criar(qual: String) -> Bicho3D:
	var b := Bicho3D.new()
	b.tipo = qual
	b._montar()
	return b


func _montar() -> void:
	var corpo: Node3D = load(PASTA + tipo + ".glb").instantiate()
	corpo.rotation.y = PI
	add_child(corpo)
	_anim = corpo.find_children("*", "AnimationPlayer", true, false)[0]
	_anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	for n in _anim.get_animation_list():
		_anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	_material = material_de("rua")
	for m in corpo.find_children("*", "MeshInstance3D", true, false):
		m.material_override = _material
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.extra_cull_margin = 1.0
	_anim.play("parado")
	_anim.seek(randf() * 2.0, true)
	_tocando = "parado"


func iluminar(fontes: Array) -> void:
	var nota := 0.0
	for f in fontes:
		var forca: float = (f[1].r + f[1].g + f[1].b) / (1.0 + global_position.distance_squared_to(f[0]) * 0.09)
		if forca > nota:
			nota = forca
			_material.set_shader_parameter("ponto", f[0])
			_material.set_shader_parameter("cor_ponto", Vector3(f[1].r, f[1].g, f[1].b))


## Material de bicho com a luz do lugar; a capivara da Fase 2 também usa.
static func material_de(lugar: String) -> ShaderMaterial:
	if _sombreador == null:
		_sombreador = Shader.new()
		_sombreador.code = """
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform vec3 geral = vec3(0.42, 0.44, 0.62);
uniform vec3 cima = vec3(0.42, 0.46, 0.66);
uniform vec3 ponto = vec3(0.0);
uniform vec3 cor_ponto = vec3(0.0);
varying vec3 luz;
void vertex() {
	vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL);
	vec3 d = ponto - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	luz = geral * (0.8 + 0.2 * n.y) + cima * max(dot(n, normalize(vec3(0.3, 0.9, 0.35))), 0.0)
		+ cor_ponto * max(dot(n, normalize(d)) * 0.75 + 0.25, 0.0) / (1.0 + dot(d, d) * 0.09);
}
void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(0.9)) * luz * 1.15;
}
"""
	var m := ShaderMaterial.new()
	m.shader = _sombreador
	_clarear(m, lugar)
	return m


static func _clarear(m: ShaderMaterial, lugar: String) -> void:
	if lugar == "rua":
		return  # a noite já é o padrão do sombreador
	var a: Array = Boneco3D.AMBIENTES[lugar]
	m.set_shader_parameter("geral", Vector3(a[0].r, a[0].g, a[0].b))
	m.set_shader_parameter("cima", Vector3(a[1].r, a[1].g, a[1].b))


func ambiente(lugar: String) -> void:
	_clarear(_material, lugar)


func encarar(dir: Vector3) -> void:
	rumo = atan2(-dir.x, -dir.z)
	rotation.y = rumo


func mover(dt: float, vel: float, dir := Vector3.ZERO, distancia := 0.0) -> void:
	if dir != Vector3.ZERO:
		rumo = lerp_angle(rumo, atan2(-dir.x, -dir.z), 1.0 - exp(-7.0 * dt))
	rotation.y = rumo
	_guardado += dt
	if distancia > 11.0 and _guardado < 0.07:
		return
	var r: Array = RITMO[tipo]
	var quer := "correr" if vel > r[1] * 0.55 else ("andar" if vel > 0.06 else ("cheirar" if cheirando else "parado"))
	if quer != _tocando:
		_tocando = quer
		_anim.play(quer, 0.25)
	_anim.speed_scale = clampf(vel / r[1], 0.6, 1.6) if quer == "correr" else (clampf(vel / r[0], 0.5, 2.2) if quer == "andar" else 1.0)
	_anim.advance(_guardado)
	_guardado = 0.0
