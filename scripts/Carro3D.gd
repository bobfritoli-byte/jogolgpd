class_name Carro3D
extends MeshInstance3D
## O sedã prata do Rodgers. A malha vem de tools/modelar_carro.py. Um material só,
## sem depender das luzes do Godot: pega os postes e letreiros mais próximos e
## reflete a rua (janelas acesas, céu e asfalto molhado) conforme a câmera anda.

const LUZES := 4


## leve: menos triângulos, e a luz difusa calculada por vértice.
static func criar(leve := false, capo := false) -> Carro3D:
	var c := Carro3D.new()
	var cena: Node = load("res://assets/carro/seda_%s.glb" % ("capo" if capo else ("leve" if leve else "prata"))).instantiate()
	for m in cena.find_children("*", "MeshInstance3D", true, false):
		c.mesh = m.mesh
	cena.free()
	var sombreador := Shader.new()
	sombreador.code = "shader_type spatial;\n" + ("#define LEVE\n" if leve else "") + """
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D pintura : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D materia : filter_linear_mipmap, repeat_disable;
uniform vec3 luz_onde[4];
uniform vec3 luz_cor[4];
uniform float dia = 0.0;
varying vec3 pw;
varying vec3 nw;
varying vec3 luz_v;

vec3 luz_difusa(vec3 p, vec3 n) {
	vec3 soma = mix(vec3(0.085, 0.085, 0.110), vec3(0.300, 0.330, 0.460), n.y * 0.5 + 0.5);
	soma = mix(soma, mix(vec3(0.20, 0.20, 0.22), vec3(0.78, 0.82, 0.90), n.y * 0.5 + 0.5), dia);
	for (int i = 0; i < 4; i++) {
		vec3 l = luz_onde[i] - p;
		float d2 = dot(l, l);
		vec3 fria = mix(luz_cor[i], vec3(dot(luz_cor[i], vec3(0.34))) * vec3(0.93, 0.98, 1.10), 0.80);
		soma += fria * (max(dot(n, l) / sqrt(d2), 0.0) * 0.85 + 0.06) / (1.0 + d2 * 0.075);
	}
	return soma;
}

float sorte(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.5); }

// a rua vista pela lataria: duas paredes de prédios com janelas, céu e chão molhado
vec3 rua(vec3 p, vec3 d) {
	vec3 ceu = mix(vec3(0.050, 0.055, 0.105), vec3(0.012, 0.015, 0.040), clamp(d.y * 1.4, 0.0, 1.0));
	float s = d.x < 0.0 ? -1.0 : 1.0;
	float t = (7.4 - s * p.x) / max(abs(d.x), 0.001);
	vec3 h = p + d * t;
	vec2 c = vec2(h.z / 1.7, h.y / 1.5);
	vec2 f = abs(fract(c) - 0.5);
	float acesa = step(0.62, sorte(floor(c) + step(0.0, d.x) * 7.0));
	float janela = smoothstep(0.40, 0.18, f.x) * smoothstep(0.44, 0.22, f.y) * acesa;
	vec3 tom = mix(vec3(1.0, 0.60, 0.24), vec3(0.45, 0.62, 1.0), step(0.80, sorte(floor(c) + 3.0)));
	vec3 predio = vec3(0.020, 0.021, 0.038) + tom * janela * 0.55;
	float perto = exp(-max(t, 0.0) * 0.045);
	vec3 r = mix(ceu, mix(ceu, predio, perto), smoothstep(8.6, 7.6, h.y));
	vec3 chao = vec3(0.016, 0.017, 0.026) + vec3(0.10, 0.065, 0.035) * smoothstep(0.7, 0.0, -d.y);
	// claridade fria do horizonte: é ela que faz a tinta parecer prata
	r += vec3(0.16, 0.19, 0.27) * exp(-pow((d.y - 0.16) * 6.5, 2.0));
	chao = mix(chao, vec3(0.16, 0.16, 0.18), dia);
	r = mix(r, mix(vec3(0.20, 0.21, 0.24), vec3(0.62, 0.67, 0.76), smoothstep(0.10, 0.75, d.y)) + vec3(0.25, 0.20, 0.10) * janela, dia);
	return mix(chao, r, smoothstep(-0.10, 0.03, d.y));
}

void vertex() {
	pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	luz_v = luz_difusa(pw, nw);
}

void fragment() {
	vec4 c = texture(pintura, UV);
	vec4 m = texture(materia, UV);
	vec3 n = normalize(nw);
	vec3 v = normalize(CAMERA_POSITION_WORLD - pw);
	if (dot(n, v) < 0.0) { n = normalize(n - v * dot(n, v) * 1.02); }
	vec3 r = reflect(-v, n);
	float beira = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 4.0);
#ifdef LEVE
	vec3 difusa = luz_v;
	const int QUANTAS = 1;
#else
	vec3 difusa = luz_difusa(pw, n);
	const int QUANTAS = 4;
#endif
	vec3 brilho = vec3(0.0);
	for (int i = 0; i < QUANTAS; i++) {
		vec3 l = luz_onde[i] - pw;
		float d2 = dot(l, l);
		l /= sqrt(d2);
		float cai = 1.0 / (1.0 + d2 * 0.075);
		float e = max(dot(r, l), 0.0);
		brilho += luz_cor[i] * (pow(e, 220.0) * 2.4 + pow(e, 18.0) * 0.30) * min(cai * 2.5, 1.0);
	}
	float forca = m.r * mix(0.42, 1.0, beira);
	vec3 espelho = rua(pw, r) * 1.5 + brilho;
	float contato = smoothstep(0.05, 0.45, pw.y);
	ALBEDO = (c.rgb * difusa * (1.0 - 0.35 * m.r) + espelho * forca) * mix(0.45, 1.0, contato) + c.rgb * m.g;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sombreador
	mat.set_shader_parameter("pintura", load("res://assets/carro/seda_cor.png"))
	mat.set_shader_parameter("materia", load("res://assets/carro/seda_materia.png"))
	c.material_override = mat
	c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return c


## O carro está parado: basta escolher as luzes uma vez. fontes: [[posição, cor], ...]
func iluminar(fontes: Array) -> void:
	var aqui := position + Vector3(0, 1.0, 0)
	var ordem := fontes.duplicate()
	var nota := func(f: Array) -> float: return (f[1].r + f[1].g + f[1].b) / (1.0 + aqui.distance_squared_to(f[0]) * 0.06)
	ordem.sort_custom(func(a: Array, b: Array) -> bool: return nota.call(a) > nota.call(b))
	var onde := PackedVector3Array()
	var cores := PackedVector3Array()
	for i in LUZES:
		var ha: bool = i < ordem.size()
		onde.append(ordem[i][0] if ha else Vector3(0, 50, 0))
		cores.append(Vector3(ordem[i][1].r, ordem[i][1].g, ordem[i][1].b) if ha else Vector3.ZERO)
	material_override.set_shader_parameter("luz_onde", onde)
	material_override.set_shader_parameter("luz_cor", cores)
