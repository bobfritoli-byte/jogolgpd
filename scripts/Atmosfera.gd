class_name Atmosfera
extends Node2D
## Luz e clima de uma cena externa: escurece o mundo, acende luzes 2D reais,
## reflete a cena no asfalto molhado, passa névoa e solta relâmpagos suaves.
## Tudo funciona no renderizador Compatibility (o da versão Web).
##
## Limite do motor: cada objeto recebe no máximo 16 luzes. Como a rua inteira é
## um desenho só, mantenha até uns 14 pontos de luz por cena.

const NOITE := Color(0.6, 0.62, 0.8)
const CLARAO := Color(0.82, 0.87, 1.0)

const SHADER_REFLEXO := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D ruido : repeat_enable, filter_linear;
uniform float topo = 315.0;      // y do mundo onde o asfalto começa
uniform float alcance = 2.0;     // quanto da cena cabe no reflexo
uniform float forca = 1.0;
varying vec2 pos;
void vertex() { pos = VERTEX; }
void fragment() {
	// só o y é arredondado para o pixel do jogo; o x segue a câmera sem tremer
	vec2 p = vec2(pos.x, floor(pos.y));
	float onda = sin(p.y * 0.9 + TIME * 2.2) * 1.2 + sin(p.y * 0.37 - TIME * 1.3) * 1.6;
	float chuvisco = texture(ruido, vec2(p.x / 90.0, p.y / 40.0 + TIME * 0.25)).r - 0.5;
	vec2 uv = vec2(SCREEN_UV.x + (onda + chuvisco * 5.0) / 640.0, (topo - 1.0 - p.y * alcance) / 360.0);
	vec3 reflexo = texture(tela, uv).rgb;
	float molhado = smoothstep(0.38, 0.62, texture(ruido, vec2(p.x / 420.0, p.y / 110.0)).r);
	float some = max(0.0, 1.0 - p.y / 60.0);
	float a = forca * mix(0.6, 1.0, molhado) * some;
	COLOR = vec4(texture(tela, SCREEN_UV).rgb * (1.0 - a * 0.6) + reflexo * a, 1.0);
}
"""

const SHADER_NEVOA := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D ruido : repeat_enable, filter_linear;
uniform vec4 cor : source_color = vec4(0.55, 0.6, 0.85, 1.0);
uniform float densidade = 0.22;
uniform float vento = 9.0;
varying vec2 pos;
void vertex() { pos = VERTEX; }
void fragment() {
	vec2 p = vec2(pos.x, floor(pos.y / 2.0) * 2.0);
	float a = texture(ruido, vec2((p.x + TIME * vento) / 520.0, p.y / 210.0)).r;
	float b = texture(ruido, vec2((p.x - TIME * vento * 0.6) / 310.0, p.y / 130.0 + 0.4)).r;
	float n = smoothstep(0.35, 0.95, a * 0.6 + b * 0.55);
	float faixa = sin(UV.y * PI);
	COLOR = vec4(cor.rgb, n * faixa * densidade);
}
"""

const SHADER_VINHETA := """
shader_type canvas_item;
render_mode unshaded;
void fragment() {
	float d = distance(UV, vec2(0.5, 0.55)) * 1.25;
	COLOR = vec4(0.01, 0.01, 0.04, smoothstep(0.45, 1.0, d) * 0.55);
}
"""

static var _halo: GradientTexture2D
static var _ruido: ImageTexture
static var _ruido_liso: ImageTexture

var relampagos := true
var _base := NOITE
var _escuro: CanvasModulate
var _luzes: Array = []
var _t := 0.0
var _prox_clarao := 6.0
var _pesados: Array = []
var _medindo := 0.0
var _lentos := 0


func montar(largura: float, topo_asfalto: float) -> Atmosfera:
	_escuro = CanvasModulate.new()
	_escuro.color = NOITE
	add_child(_escuro)

	var nevoa := _tela(SHADER_NEVOA, Vector2(0, 170), Vector2(largura, 160), 3)
	nevoa.set_shader_parameter("ruido", textura_ruido())

	var reflexo := _tela(SHADER_REFLEXO, Vector2(0, topo_asfalto), Vector2(largura, 360.0 - topo_asfalto), 6)
	reflexo.set_shader_parameter("ruido", textura_ruido(true))
	reflexo.set_shader_parameter("topo", topo_asfalto)

	_vinheta()
	return self


func _vinheta() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 3
	add_child(camada)
	var v := ColorRect.new()
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.material = _material(SHADER_VINHETA)
	camada.add_child(v)


## Versão para ambientes internos: só escurece um pouco e fecha as bordas.
func montar_interior(cor: Color) -> Atmosfera:
	relampagos = false
	_escuro = CanvasModulate.new()
	_escuro.color = cor
	add_child(_escuro)
	_vinheta()
	return self


## Acende uma luz. "tremor" vai de 0 (fixa) a 1 (muito instável). Se "segue"
## for passado (um Neon, por exemplo), a luz pisca junto com ele.
func luz(pos: Vector2, cor: Color, raio: float, energia := 1.0, tremor := 0.0, halo := 0.25, segue: CanvasItem = null) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = textura_halo()
	l.texture_scale = raio / 64.0
	l.color = cor
	l.energy = energia
	l.position = pos
	add_child(l)
	var s: Sprite2D = null
	if halo > 0.0:
		s = Sprite2D.new()
		s.texture = textura_halo()
		s.scale = Vector2.ONE * raio / 90.0
		s.position = pos
		s.modulate = Color(cor, halo)
		s.z_index = 2
		s.material = sem_sombra(true)
		add_child(s)
	_luzes.append({"luz": l, "halo": s, "energia": energia, "alfa": halo, "tremor": tremor, "segue": segue, "fase": randf() * 100.0})
	return l


## Troca a cor da escuridão (entardecer, sala iluminada...).
func definir_base(cor: Color) -> void:
	_base = cor
	_escuro.color = cor


func _process(delta: float) -> void:
	_t += delta
	_aliviar(delta)
	for d in _luzes:
		var k := 1.0
		if d["tremor"] > 0.0:
			var f: float = _t + d["fase"]
			k -= d["tremor"] * (0.5 + 0.25 * sin(f * 7.3) + 0.25 * sin(f * 12.1))
		if is_instance_valid(d["segue"]):
			k *= d["segue"].modulate.a
		d["luz"].energy = d["energia"] * k
		if d["halo"]:
			d["halo"].modulate.a = d["alfa"] * k
	_prox_clarao -= delta
	if relampagos and _prox_clarao <= 0.0:
		_prox_clarao = randf_range(12.0, 24.0)
		_relampago()


## Aparelho fraco: se ficar 3 segundos seguidos abaixo de 35 quadros por
## segundo, desliga a névoa e, se ainda não bastar, o reflexo.
func _aliviar(delta: float) -> void:
	if _pesados.is_empty() or OS.has_feature("movie"):
		return
	_medindo += delta
	if _medindo < 1.0:
		return
	_medindo = 0.0
	_lentos = _lentos + 1 if _t > 3.0 and Engine.get_frames_per_second() < 35 else 0
	if _lentos >= 3:
		_lentos = 0
		_pesados.pop_front().hide()


## Um clarão só, que sobe e desce devagar: nada de pisca-pisca, por causa de
## quem tem fotossensibilidade.
func _relampago() -> void:
	var tw := create_tween()
	tw.tween_property(_escuro, "color", CLARAO, 0.18).set_ease(Tween.EASE_OUT)
	tw.tween_property(_escuro, "color", _base, 1.1).set_ease(Tween.EASE_IN_OUT)


## Material para o que emite luz própria (neon, telão): ignora a escuridão.
static func sem_sombra(somar := false) -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	if somar:
		m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


static func textura_halo() -> GradientTexture2D:
	if _halo == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(0.55, 0.55, 0.55), Color(0.14, 0.14, 0.14), Color.BLACK])
		_halo = GradientTexture2D.new()
		_halo.gradient = g
		_halo.width = 128
		_halo.height = 128
		_halo.fill = GradientTexture2D.FILL_RADIAL
		_halo.fill_from = Vector2(0.5, 0.5)
		_halo.fill_to = Vector2(1.0, 0.5)
	return _halo


## Ruído que se repete sem emenda. O "liso" (sem detalhe fino) é o das poças:
## com detalhe fino, a borda delas vira uma sujeira granulada.
static func textura_ruido(liso := false) -> ImageTexture:
	if _ruido == null:
		var n := FastNoiseLite.new()
		n.seed = 11
		n.frequency = 0.03
		_ruido = ImageTexture.create_from_image(n.get_seamless_image(128, 128))
		n.frequency = 0.02
		n.fractal_type = FastNoiseLite.FRACTAL_NONE
		_ruido_liso = ImageTexture.create_from_image(n.get_seamless_image(128, 128))
	return _ruido_liso if liso else _ruido


func _tela(codigo: String, pos: Vector2, tam: Vector2, z: int) -> ShaderMaterial:
	var r := ColorRect.new()
	r.position = pos
	r.size = tam
	r.z_index = z
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.material = _material(codigo)
	add_child(r)
	_pesados.append(r)
	return r.material


func _material(codigo: String) -> ShaderMaterial:
	var s := Shader.new()
	s.code = codigo
	var m := ShaderMaterial.new()
	m.shader = s
	return m
