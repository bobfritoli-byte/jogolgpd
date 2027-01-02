class_name Rua3D
extends Node3D
## Rua sem fim em 3D simples para a perseguição: caixas com as fachadas em pixel
## art, calçada de petit-pavé, ladeiras e curvas. O traçado é calculado uma vez;
## os quarteirões são montados adiante da moto e apagados atrás dela.

const TOTAL := 3400.0
const PASSO := 2.0
const QUARTEIRAO := 84.0
const ESQUINA := 14.0            # o fim de cada quarteirão é uma rua transversal
const MEIA_PISTA := 4.8
const PAREDE := 7.7
const PX_POR_METRO := 34.0
const VER := 200.0

var _pos := PackedVector3Array()
var _rumo := PackedFloat32Array()
var _quarteiroes := {}
var _luzes: Array = []           # [OmniLight3D, s]
var _tex := {}
var _mat := {}
var _malha := {}
var pocas: Array = []             # {s, x, rx, rz}: a perseguição usa para espirrar
var _agua: ShaderMaterial
## Modo leve, para celular e vídeo fraco: nenhuma luz calculada (ela já vem
## pintada no atlas), nada de copiar a tela para o reflexo e cada quarteirão
## fundido em poucas malhas. São umas 40 chamadas de desenho em vez de 1000.
var leve := false
var dia := false                  # luz de manhã: sombras claras e prédios mais vivos
var tom_atlas := Color.WHITE
var cor_parede := Color(0.17, 0.15, 0.2)
var _soltas := {}                 # malha -> vértices prontos para fundir
var _prontos := {}                # veículos já fundidos, para repetir


func _init() -> void:
	var p := Vector3.ZERO
	for i in int(TOTAL / PASSO) + 2:
		var s := i * PASSO
		var entrada := smoothstep(0.0, 120.0, s)  # começa reta e plana
		var r := entrada * (0.5 * sin(s / 95.0) + 0.3 * sin(s / 47.0 + 1.0))
		_pos.append(p)
		_rumo.append(r)
		p += Vector3(sin(r), entrada * (0.06 * sin(s / 70.0) + 0.03 * sin(s / 31.0)), -cos(r)) * PASSO


# ---------------------------------------------------------------- traçado

func rumo(s: float) -> float:
	var k := clampf(s / PASSO, 0.0, _rumo.size() - 1.001)
	return lerpf(_rumo[int(k)], _rumo[int(k) + 1], k - int(k))


## Ponto do mundo: s metros à frente na rua, x para a direita, h de altura.
func ponto(s: float, x := 0.0, h := 0.0) -> Vector3:
	var k := clampf(s / PASSO, 0.0, _pos.size() - 1.001)
	var r := rumo(s)
	return _pos[int(k)].lerp(_pos[int(k) + 1], k - int(k)) + Vector3(cos(r), 0, sin(r)) * x + Vector3(0, h, 0)


## Posição e orientação de quem anda pela rua (a frente é -Z).
func quadro(s: float, x := 0.0, h := 0.0) -> Transform3D:
	var frente := (ponto(s + 1.0) - ponto(s - 1.0)).normalized()
	return Transform3D(Basis.looking_at(frente, Vector3.UP), ponto(s, x, h))


## Monta o que vem pela frente e apaga o que ficou para trás.
func acompanhar(s: float) -> void:
	if leve:
		return  # no modo leve a rua toda é montada antes da largada
	for k in range(maxi(0, int(s / QUARTEIRAO) - 1), int((s + VER) / QUARTEIRAO) + 1):
		if not _quarteiroes.has(k) and (k + 1) * QUARTEIRAO < TOTAL:
			_quarteiroes[k] = _montar(k)
			break  # um por quadro, para não engasgar
	for k in _quarteiroes.keys():
		if (k + 1) * QUARTEIRAO < s - 20.0:
			_quarteiroes[k].queue_free()
			_quarteiroes.erase(k)
	pocas = pocas.filter(func(p): return p["s"] > s - 10.0)
	_luzes = _luzes.filter(func(l): return is_instance_valid(l[0]) and not l[0].is_queued_for_deletion())
	for l in _luzes:
		l[0].visible = l[1] > s - 12.0 and l[1] < s + 62.0


## Modo leve: monta um quarteirão por chamada. Devolve quanto já foi (0 a 1).
func preparar(ate: float) -> float:
	var total := mini(int(ate / QUARTEIRAO) + 1, int(TOTAL / QUARTEIRAO) - 1)
	var k := _quarteiroes.size()
	if k < total:
		var no := _montar(k)
		_quarteiroes[k] = fundir(no)
		add_child(_quarteiroes[k])
		no.free()
	return minf(1.0, float(k + 1) / total)


# ---------------------------------------------------------------- fusão

## Vértices, normais e coordenadas de uma malha, sem índices.
func _soltar(m: Mesh) -> Array:
	if not _soltas.has(m):
		var a := m.surface_get_arrays(0)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		var uv := PackedVector2Array()
		if a[Mesh.ARRAY_TEX_UV] != null:
			uv = a[Mesh.ARRAY_TEX_UV]
		else:
			uv.resize(v.size())
		if a[Mesh.ARRAY_INDEX] != null:
			var v2 := PackedVector3Array()
			var n2 := PackedVector3Array()
			var uv2 := PackedVector2Array()
			for i in a[Mesh.ARRAY_INDEX]:
				v2.append(v[i])
				n2.append(n[i])
				uv2.append(uv[i])
			v = v2
			n = n2
			uv = uv2
		_soltas[m] = [v, n, uv]
	return _soltas[m]


## Junta todas as peças de "no" numa malha por tipo de material.
func fundir(no: Node3D) -> Node3D:
	var lotes := {}
	_colher(no, Transform3D.IDENTITY, lotes)
	var junto := Node3D.new()
	junto.transform = no.transform
	for mat in lotes:
		var l: Array = lotes[mat]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = l[0]
		arr[Mesh.ARRAY_TEX_UV] = l[1]
		arr[Mesh.ARRAY_COLOR] = l[2]
		var malha := ArrayMesh.new()
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var m := MeshInstance3D.new()
		m.mesh = malha
		m.material_override = mat
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		junto.add_child(m)
	return junto


func _colher(no: Node, t: Transform3D, lotes: Dictionary) -> void:
	for f in no.get_children():
		if not f is Node3D:
			continue
		var tf: Transform3D = t * f.transform
		if f is MeshInstance3D and f.material_override != null:
			_somar(f.mesh, f.material_override, tf, lotes)
		_colher(f, tf, lotes)


func _somar(malha: Mesh, mat: Material, t: Transform3D, lotes: Dictionary) -> void:
	if mat == _mat.get("vidro"):
		return
	var a := _soltar(malha)
	var destino: Material = mat
	var c := Color.WHITE
	var uv: PackedVector2Array = a[2]
	var sombreia := false
	if mat.has_meta("parte"):
		destino = _final("atlas")
		var r: Rect2 = Atlas3D.PARTES[mat.get_meta("parte")]
		uv = Transform2D(0.0, r.size / Atlas3D.TAMANHO, 0.0, r.position / Atlas3D.TAMANHO) * uv
	elif mat is StandardMaterial3D and mat.blend_mode == BaseMaterial3D.BLEND_MODE_ADD:
		destino = _final("halo")
		c = mat.albedo_color
	elif mat is StandardMaterial3D and mat.albedo_texture == null:
		destino = _final("cor")
		c = mat.albedo_color
		sombreia = mat.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED
	if not lotes.has(destino):
		lotes[destino] = [PackedVector3Array(), PackedVector2Array(), PackedColorArray()]
	var l: Array = lotes[destino]
	l[0].append_array(t * (a[0] as PackedVector3Array))
	l[1].append_array(uv)
	var cores := PackedColorArray()
	cores.resize(a[0].size())
	if sombreia:  # mais clara em cima e de frente, para dar volume
		var ns: PackedVector3Array = a[1]
		for i in range(0, cores.size(), 3):
			var n := (t.basis * ns[i]).normalized()
			var f := 0.5 + 0.28 * maxf(n.y, 0.0) + 0.14 * absf(n.z)
			if dia:
				f = 0.72 + 0.28 * n.y * (1.0 if n.y > 0.0 else 0.6) + 0.16 * absf(n.z)
			var tom := Color(c.r * f * 0.94, c.g * f * 0.95, minf(1.0, c.b * f * 1.12)) if not dia else Color(minf(1.0, c.r * f), minf(1.0, c.g * f), minf(1.0, c.b * f * 1.03))
			cores[i] = tom
			cores[i + 1] = tom
			cores[i + 2] = tom
	else:
		cores.fill(c)
	l[2].append_array(cores)


func _final(tipo: String) -> StandardMaterial3D:
	var id := "final_" + tipo
	if not _mat.has(id):
		var m: StandardMaterial3D
		if tipo == "halo":
			m = halo(Color.WHITE).duplicate()
		else:
			m = StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if tipo == "atlas":
			var im: Image = load("res://assets/perseguicao3d/atlas.png").get_image()
			if im.is_compressed():
				im.decompress()
			im.generate_mipmaps()
			m.albedo_texture = ImageTexture.create_from_image(im)
			m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.4
			m.albedo_color = tom_atlas
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		_mat[id] = m
	return _mat[id]


## Material de mentira: só marca qual pedaço do atlas a peça usa.
func _parte(nome: String) -> StandardMaterial3D:
	var id := "p_" + nome
	if not _mat.has(id):
		var m := StandardMaterial3D.new()
		m.set_meta("parte", nome)
		_mat[id] = m
	return _mat[id]


## Veículos e fichas no modo leve: monta uma vez, funde e depois só repete.
func pronto(chave: String, fazer: Callable) -> Node3D:
	if not leve:
		return fazer.call()
	if not _prontos.has(chave):
		var no: Node3D = fazer.call()
		_prontos[chave] = fundir(no)
		no.free()
	return _prontos[chave].duplicate()


func _exit_tree() -> void:
	for n in _prontos.values():
		n.free()
	_prontos.clear()


func _tamanho(nome: String) -> Vector2:
	return Atlas3D.PARTES[nome].size if leve else Vector2(_imagem(nome).get_size())


# ---------------------------------------------------------------- materiais

func cor(c: Color, brilho := 0.0) -> StandardMaterial3D:
	var id := "%s%.1f" % [c.to_html(), brilho]
	if not _mat.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.75
		if brilho > 0.0:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			m.albedo_color = c * brilho
		_mat[id] = m
	return _mat[id]


## Luz desenhada: somada à cena, sem custo de iluminação.
func halo(c: Color) -> StandardMaterial3D:
	var id := "halo" + c.to_html()
	if not _mat.has(id):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.albedo_texture = Atmosfera.textura_halo()
		m.albedo_color = c
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.disable_fog = true
		_mat[id] = m
	return _mat[id]


## Cópia da imagem do jogo 2D, com mipmaps. Usar a original direto num material
## 3D faria o editor do Godot reimportá-la com compressão e estragar o pixel art.
func _imagem(nome: String) -> ImageTexture:
	if not _tex.has(nome):
		var im: Image = load("res://assets/cenario/rua/%s.png" % nome).get_image()
		if im.is_compressed():
			im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		im.generate_mipmaps()
		_tex[nome] = ImageTexture.create_from_image(im)
	return _tex[nome]


func _fachada(nome: String, acesa: bool) -> StandardMaterial3D:
	var id := "f" + nome + str(acesa)
	if not _mat.has(id):
		var m := StandardMaterial3D.new()
		m.albedo_texture = _imagem(nome + ("_luz" if acesa else ""))
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		m.alpha_scissor_threshold = 0.4
		m.roughness = 0.9
		if acesa:
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_mat[id] = m
	return _mat[id]


func _piso(nome: String) -> StandardMaterial3D:
	if _mat.has(nome):
		return _mat[nome]
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var im: Image
	if nome == "asfalto":
		im = Image.create(192, 160, false, Image.FORMAT_RGB8)
		for y in 160:
			for x in 192:
				var c := rng.randf_range(0.13, 0.19)
				var cor_px := Color(c, c, c * 1.18)
				for faixa in [64, 128]:
					if absi(x - faixa) < 2 and y < 74:
						cor_px = Color(0.62, 0.58, 0.42)
				if x in [4, 5, 186, 187]:
					cor_px = Color(0.45, 0.42, 0.3)
				im.set_pixel(x, y, cor_px)
	elif nome == "petitpave":
		# ondas em pedrinhas pretas e brancas
		im = Image.create(64, 64, false, Image.FORMAT_RGB8)
		for y in 64:
			for x in 64:
				var onda := sin(x * TAU / 64.0) * 7.0
				var clara := fposmod(y + onda, 32.0) < 19.0
				var c := (0.42 if clara else 0.1) * rng.randf_range(0.8, 1.15)
				if x % 4 == 0 or y % 4 == 0:
					c *= 0.7
				im.set_pixel(x, y, Color(c, c, c * 1.05))
	else:  # janelas das torres ao fundo
		im = Image.create(48, 64, false, Image.FORMAT_RGB8)
		im.fill(Color(0.035, 0.035, 0.07))
		for y in range(2, 64, 4):
			for x in range(2, 48, 4):
				if rng.randf() < 0.22:
					var c: Color = [Color(1, 0.8, 0.45), Color(0.6, 0.85, 1.0), Color(1, 0.9, 0.7)][rng.randi() % 3]
					im.fill_rect(Rect2i(x, y, 2, 2), c * rng.randf_range(0.35, 0.8))
	im.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(im)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS_ANISOTROPIC
	if nome == "torre" or leve:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if nome != "torre":
			m.albedo_color = Color(0.5, 0.5, 0.68) if nome == "asfalto" else Color(0.6, 0.58, 0.76)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS if leve else m.texture_filter
	else:
		m.roughness = 0.28 if nome == "asfalto" else 0.55  # molhado: devolve o brilho dos letreiros
		m.metallic_specular = 0.9
	_mat[nome] = m
	return m


# ---------------------------------------------------------------- peças

func caixa(pai: Node3D, tam: Vector3, onde: Vector3, material: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var id := "c%s" % tam
	if not _malha.has(id):
		var b := BoxMesh.new()
		b.size = tam
		_malha[id] = b
	return _peca(pai, _malha[id], onde, material, giro)


func cilindro(pai: Node3D, raio: float, alto: float, onde: Vector3, material: Material, giro := Vector3.ZERO, topo := -1.0) -> MeshInstance3D:
	var id := "l%.2f_%.2f_%.2f" % [raio, alto, topo]
	if not _malha.has(id):
		var c := CylinderMesh.new()
		c.bottom_radius = raio
		c.top_radius = raio if topo < 0.0 else topo
		c.height = alto
		c.radial_segments = 10
		c.rings = 1
		_malha[id] = c
	return _peca(pai, _malha[id], onde, material, giro)


func bola(pai: Node3D, raio: float, onde: Vector3, material: Material) -> MeshInstance3D:
	var id := "b%.2f" % raio
	if not _malha.has(id):
		var e := SphereMesh.new()
		e.radius = raio
		e.height = raio * 2.0
		e.radial_segments = 10
		e.rings = 6
		_malha[id] = e
	return _peca(pai, _malha[id], onde, material, Vector3.ZERO)


func placa(pai: Node3D, tam: Vector2, onde: Vector3, material: Material, giro := Vector3.ZERO) -> MeshInstance3D:
	var id := "q%s" % tam
	if not _malha.has(id):
		var q := QuadMesh.new()
		q.size = tam
		_malha[id] = q
	return _peca(pai, _malha[id], onde, material, giro)


func _peca(pai: Node3D, malha: Mesh, onde: Vector3, material: Material, giro: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = malha
	m.material_override = material
	m.position = onde
	m.rotation = giro
	pai.add_child(m)
	return m


func _luz(pai: Node3D, s: float, onde: Vector3, c: Color, raio: float, forca: float) -> void:
	if leve:
		return
	var l := OmniLight3D.new()
	l.light_color = c
	l.omni_range = raio
	l.light_energy = forca
	l.light_specular = 0.12  # o brilho no molhado é desenhado, para não estourar
	l.position = onde
	l.visible = false
	pai.add_child(l)
	_luzes.append([l, s])


# ---------------------------------------------------------------- quarteirão

func _montar(k: int) -> Node3D:
	var no := Node3D.new()
	add_child(no)
	var ini := k * QUARTEIRAO
	var fim := ini + QUARTEIRAO - ESQUINA
	var rng := RandomNumberGenerator.new()
	rng.seed = 40 + k
	for i in 3:
		_chao(no, ini + i * 28.0, ini + (i + 1) * 28.0, fim)
	for lado in [-1.0, 1.0]:
		var s := ini + 0.4
		var antes := ""
		while s < fim - 1.0:
			var cabe: Array = Perseguicao.PREDIOS.filter(func(p): return p[0] != antes and (p[0] != "clinica" or k % 4 == 3) and _largura(p) <= fim - s)
			if cabe.is_empty():
				_muro(no, s, fim, lado)
				break
			# a clínica abre a rua, do lado direito
			var p: Array = Perseguicao.PREDIOS[0] if k == 0 and lado > 0.0 and antes == "" else cabe[rng.randi() % cabe.size()]
			_predio(no, p, s + _largura(p) / 2.0, _de_frente(s + _largura(p) / 2.0, lado), rng)
			antes = p[0]
			s += _largura(p) + 0.15
		for i in 3:
			_poste(no, ini + 12.0 + i * 24.0 + (6.0 if lado > 0.0 else 0.0), lado)
		_transversal(no, fim + ESQUINA + 0.3, lado, rng)
		_araucaria(no, fim + 10.5, lado * rng.randf_range(11.0, 15.0), rng)
	if k % 3 == 1:
		_ponto_tubo(no, ini + 40.0, 1.0 if k % 2 else -1.0)
	_semaforo(no, fim - 0.5, rng.randf() < 0.5)
	for i in 5:
		var h := rng.randf_range(24.0, 52.0)
		var t := quadro(ini + rng.randf() * QUARTEIRAO, [-1.0, 1.0][i % 2] * rng.randf_range(34.0, 62.0))
		var torre := caixa(no, Vector3(13, 48, 13), t.origin + Vector3(0, h - 26.0, 0), _piso("torre"))
		torre.rotation.y = rng.randf() * TAU
	if k > 0:
		for i in 3:
			_poca(no, ini + 8.0 + i * 25.0 + rng.randf_range(0.0, 14.0), rng.randf_range(-3.4, 3.4), rng)
	return no


## O outro lado da rua transversal, de frente para quem vem.
func _transversal(no: Node3D, s: float, lado: float, rng: RandomNumberGenerator) -> void:
	var r := rumo(s)
	var z := Vector3(-sin(r), 0, cos(r))
	var x := PAREDE + 0.2
	var antes := ""
	for i in 3:
		var cabe: Array = Perseguicao.PREDIOS.filter(func(q): return not q[0] in [antes, "clinica"])
		var p: Array = cabe[rng.randi() % cabe.size()]
		antes = p[0]
		x += _largura(p) / 2.0
		_predio(no, p, s, Transform3D(Basis(Vector3.UP.cross(z), Vector3.UP, z), ponto(s, x * lado, 0.1)), rng)
		x += _largura(p) / 2.0 + 0.15
	var luz := ponto(s - 5.0, lado * 10.0, 4.5)
	_luz(no, s, luz, Color(1.0, 0.78, 0.5), 11.0, 1.6)


## Poça que espelha a rua. Olhando por cima da água, o que se vê nela é a cena
## virada em torno do horizonte: basta ler a tela do outro lado dessa linha.
func _poca(no: Node3D, s: float, x: float, rng: RandomNumberGenerator) -> void:
	if _agua == null and not leve:
		var sh := Shader.new()
		sh.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear;
uniform float horizonte = 0.4;
varying vec3 chao;
float sorte(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float ruido(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorte(i), sorte(i + vec2(1, 0)), f.x), mix(sorte(i + vec2(0, 1)), sorte(i + vec2(1, 1)), f.x), f.y);
}
void vertex() { chao = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float borda = length(p) + (ruido(chao.xz * 1.6) - 0.5) * 0.55;
	// pingos: anéis que abrem e somem, um por quadradinho
	vec2 cel = floor(chao.xz * 2.2); vec2 loc = fract(chao.xz * 2.2) - 0.5;
	float fase = fract(TIME * 1.3 + sorte(cel));
	float d = length(loc - (vec2(sorte(cel + 3.0), sorte(cel + 7.0)) - 0.5) * 0.4);
	float anel = smoothstep(0.07, 0.0, abs(d - fase * 0.42)) * (1.0 - fase);
	vec2 uv = vec2(SCREEN_UV.x + anel * 0.012, horizonte - (SCREEN_UV.y - horizonte) * 0.62 + anel * 0.02);
	uv.x += (ruido(chao.xz * 5.0 + TIME * 0.7) - 0.5) * 0.008;
	vec3 reflexo = texture(tela, clamp(uv, vec2(0.002), vec2(0.998))).rgb;
	// beirada clara, como a película de água pegando a luz dos postes
	float beira = smoothstep(0.62, 0.76, borda) * smoothstep(0.9, 0.78, borda);
	ALBEDO = reflexo * 1.35 + vec3(0.03, 0.04, 0.085) + anel * vec3(0.16, 0.19, 0.25) + beira * vec3(0.10, 0.12, 0.17);
	ALPHA = smoothstep(0.86, 0.7, borda) * 0.92;
}
"""
		_agua = ShaderMaterial.new()
		_agua.shader = sh
		_agua.render_priority = -1  # por baixo dos brilhos
	var tam := Vector2(rng.randi_range(5, 8) * 0.5, rng.randi_range(8, 13) * 0.5)
	var t := quadro(s, x, 0.025)
	var q := placa(no, tam, Vector3.ZERO, _poca_simples() if leve else _agua)
	q.transform = Transform3D(t.basis * Basis(Vector3.RIGHT, -PI / 2.0), t.origin)
	pocas.append({"s": s, "x": x, "rx": tam.x * 0.4, "rz": tam.y * 0.4})


## Poça do modo leve: mancha azulada de beirada clara, sem ler a tela.
func _poca_simples() -> StandardMaterial3D:
	if not _mat.has("poca"):
		var im := Image.create(96, 96, false, Image.FORMAT_RGBA8)
		for py in 96:
			for px in 96:
				var p := Vector2(px - 47.5, py - 47.5) / 47.5
				var a := p.angle()
				var d := p.length() + sin(a * 3.0 + 1.0) * 0.09 + sin(a * 7.0) * 0.05
				if d > 0.86:
					continue
				var beira := smoothstep(0.7, 0.8, d)
				var brilho := 0.5 + 0.5 * sin(px * 0.33 + sin(py * 0.2) * 1.5)
				im.set_pixel(px, py, Color(0.09, 0.11, 0.24).lerp(Color(0.2, 0.24, 0.42), maxf(beira, brilho * 0.35 * (1.0 - p.length()))))
				im.set_pixel(px, py, Color(im.get_pixel(px, py), 0.85))
		im.generate_mipmaps()
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = ImageTexture.create_from_image(im)
		m.render_priority = -1
		_mat["poca"] = m
	return _mat["poca"]


## Diz à água em que altura da tela está o horizonte (0 a 1, de cima para baixo).
func horizonte(y: float) -> void:
	if _agua:
		_agua.set_shader_parameter("horizonte", y)


func _largura(p: Array) -> float:
	return (_tamanho(p[0]).x - p[1] * 2.0) / PX_POR_METRO


func _chao(no: Node3D, de: float, ate: float, esquina: float) -> void:
	for parte in 3:  # pista, calçadas e transversal
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tem := false
		for i in int((ate - de) / PASSO):
			var a := de + i * PASSO
			var b := a + PASSO
			var cruza := a >= esquina - 0.1
			var tiras: Array = []  # [x0, h0, x1, h1]
			if parte == 0:
				tiras = [[-MEIA_PISTA, 0.0, MEIA_PISTA, 0.0]]
			elif parte == 1 and not cruza:
				tiras = [[-9.5, 0.16, -MEIA_PISTA, 0.16], [-MEIA_PISTA, 0.16, -MEIA_PISTA, 0.0], [MEIA_PISTA, 0.0, MEIA_PISTA, 0.16], [MEIA_PISTA, 0.16, 9.5, 0.16]]
			elif parte == 2 and cruza:
				tiras = [[-48.0, 0.0, -MEIA_PISTA, 0.0], [MEIA_PISTA, 0.0, 48.0, 0.0]]
			for t in tiras:
				tem = true
				for v in [[a, 0], [b, 0], [b, 1], [a, 0], [b, 1], [a, 1]]:
					var x: float = t[v[1] * 2]
					var uv := Vector2((x + MEIA_PISTA) / (MEIA_PISTA * 2.0), -v[0] / 8.0)
					if parte == 1:
						uv = Vector2(v[0] / 2.4, (x + t[v[1] * 2 + 1]) / 2.4)
					elif parte == 2:
						uv = Vector2(0.15, -v[0] / 8.0)
					st.set_uv(uv)
					st.set_normal(Vector3.UP)
					st.add_vertex(ponto(v[0], x, t[v[1] * 2 + 1]))
		if tem:
			var m := MeshInstance3D.new()
			m.mesh = st.commit()
			m.material_override = _piso("petitpave" if parte == 1 else "asfalto")
			no.add_child(m)


func _de_frente(s: float, lado: float, x := PAREDE) -> Transform3D:
	var t := quadro(s, lado * x, 0.16)
	var z := -lado * Vector3(cos(rumo(s)), 0, sin(rumo(s)))
	t.basis = Basis(Vector3.UP.cross(z), Vector3.UP, z)
	return t


func _predio(no: Node3D, p: Array, s: float, onde: Transform3D, rng: RandomNumberGenerator) -> void:
	var px := _tamanho(p[0])
	var tam := px / PX_POR_METRO
	var larg := _largura(p)
	var casa := Node3D.new()
	casa.transform = onde
	no.add_child(casa)
	if leve:
		placa(casa, tam, Vector3(0, tam.y / 2.0, 0), _parte(p[0]))
	else:
		placa(casa, tam, Vector3(0, tam.y / 2.0, 0), _fachada(p[0], false))
		placa(casa, tam, Vector3(0, tam.y / 2.0, 0.03), _fachada(p[0], true))
	var baixo: bool = p[0] in ["sobrados", "clinica"]
	var parede := cor(cor_parede)
	var alto := tam.y - 1.6 if baixo else tam.y + rng.randi_range(0, 2) * 1.4
	caixa(casa, Vector3(snappedf(larg, 0.1), snappedf(alto + 2.0, 0.1), 9.0), Vector3(0, alto / 2.0 - 1.0, -4.55), parede)
	if not baixo:
		caixa(casa, Vector3(snappedf(larg + 0.3, 0.1), 0.35, 9.4), Vector3(0, alto, -4.5), cor(Color(0.24, 0.22, 0.28)))
	if p.size() < 3:
		return
	var c: Color = p[3]
	var y: float = (296.0 - p[6]) / PX_POR_METRO + 0.1
	var x: float = (p[5] - (px.x - p[1] * 2.0) / 2.0) / PX_POR_METRO
	var w: float = p[2].length() * p[4] * 0.66 / PX_POR_METRO * 1.25 + 0.3
	if leve:
		var alto_v: float = p[2].split(" ")[0].length() * 0.34 + 0.25
		var canto := Vector3(larg / 2.0 - 0.5, y + 0.6 + alto_v / 2.0, 0.55)
		placa(casa, Vector2(w, 0.62), Vector3(x, y, 0.3), _parte("h_" + p[0]))
		for f in [-1.0, 1.0]:
			placa(casa, Vector2(0.52, alto_v), canto + Vector3(f * 0.05, 0, 0), _parte("v_" + p[0]), Vector3(0, f * PI / 2.0, 0))
		placa(casa, Vector2(3.4, 9.0), Vector3(x, -0.12, 5.2), halo(Color(c, 0.42)), Vector3(-PI / 2.0, 0, 0))
		return
	var letra := Label3D.new()
	letra.text = p[2]
	letra.font_size = 48
	letra.pixel_size = p[4] / 48.0 / PX_POR_METRO * 1.25
	letra.modulate = c.lerp(Color.WHITE, 0.35)
	letra.outline_modulate = Color(c * 0.35, 1.0)
	letra.outline_size = 14
	letra.position = Vector3(x, y, 0.32)
	casa.add_child(letra)
	caixa(casa, Vector3(snappedf(w, 0.1), 0.62, 0.16), Vector3(x, y, 0.2), cor(Color(0.03, 0.03, 0.06)))
	placa(casa, Vector2(snappedf(w * 1.9, 0.1), 3.0), Vector3(x, y, 0.36), halo(Color(c, 0.4)))
	# segundo letreiro, de lado, para ler de dentro da rua
	var nome: String = p[2].split(" ")[0]
	var alto_totem := nome.length() * 0.34 + 0.25
	var totem := caixa(casa, Vector3(0.14, snappedf(alto_totem, 0.01), 0.52), Vector3(larg / 2.0 - 0.5, y + 0.6 + alto_totem / 2.0, 0.55), cor(Color(0.04, 0.04, 0.08)))
	for f in [-1.0, 1.0]:
		var v := Label3D.new()
		v.text = "\n".join(nome.split(""))
		v.font_size = 40
		v.line_spacing = -16.0
		v.pixel_size = 0.0085
		v.modulate = c.lerp(Color.WHITE, 0.3)
		v.outline_modulate = Color(c * 0.35, 1.0)
		v.outline_size = 10
		v.position.x = f * 0.09
		v.rotation.y = f * PI / 2.0
		totem.add_child(v)
	placa(totem, Vector2(2.0, 3.6), Vector3(0.12, 0, 0), halo(Color(c, 0.3)), Vector3(0, PI / 2.0, 0))
	# reflexo comprido no asfalto molhado
	placa(casa, Vector2(3.4, 9.0), Vector3(x, -0.12, 5.2), halo(Color(c, 0.34)), Vector3(-PI / 2.0, 0, 0))
	_luz(casa, s, Vector3(x, y - 0.4, 1.6), c, 9.0, 1.7)


func _muro(no: Node3D, de: float, ate: float, lado: float) -> void:
	var m := Node3D.new()
	m.transform = _de_frente((de + ate) / 2.0, lado)
	no.add_child(m)
	caixa(m, Vector3(snappedf(ate - de, 0.5), 3.6, 0.3), Vector3(0, 0.8, 0), cor(Color(0.3, 0.27, 0.3)))


func _poste(no: Node3D, s: float, lado: float) -> void:
	var p := Node3D.new()
	p.transform = _de_frente(s, lado, 5.3)
	no.add_child(p)
	cilindro(p, 0.07, 6.0, Vector3(0, 3.0, 0), cor(Color(0.12, 0.13, 0.17)))
	caixa(p, Vector3(0.08, 0.08, 1.6), Vector3(0, 5.95, 0.75), cor(Color(0.12, 0.13, 0.17)))
	caixa(p, Vector3(0.3, 0.08, 0.6), Vector3(0, 5.88, 1.4), cor(Color(1.0, 0.86, 0.6), 1.0))
	var h := placa(p, Vector2(2.6, 2.6), Vector3(0, 5.8, 1.4), halo(Color(1.0, 0.75, 0.45, 0.45)))
	if leve:
		h.basis = Basis(Vector3.UP, 0.0)  # sem girar para a câmera
	else:
		h.material_override = _virado(Color(1.0, 0.75, 0.45, 0.45))
	placa(p, Vector2(5.0, 6.0), Vector3(0, -0.13, 2.6), halo(Color(1.0, 0.75, 0.45, 0.2)), Vector3(-PI / 2.0, 0, 0))


## Halo que sempre olha para a câmera.
func _virado(c: Color) -> StandardMaterial3D:
	var id := "v" + c.to_html()
	if not _mat.has(id):
		var m: StandardMaterial3D = halo(c).duplicate()
		m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		_mat[id] = m
	return _mat[id]


func _semaforo(no: Node3D, s: float, verde: bool) -> void:
	var p := Node3D.new()
	p.transform = quadro(s, 5.2, 0.16)
	no.add_child(p)
	var ferro := cor(Color(0.1, 0.11, 0.14))
	cilindro(p, 0.09, 5.4, Vector3(0, 2.7, 0), ferro)
	caixa(p, Vector3(4.6, 0.1, 0.1), Vector3(-2.2, 5.3, 0), ferro)
	caixa(p, Vector3(0.42, 1.2, 0.3), Vector3(-4.2, 4.9, 0.05), ferro)
	var c := Color(0.25, 1.0, 0.5) if verde else Color(1.0, 0.22, 0.18)
	bola(p, 0.15, Vector3(-4.2, 4.55 if verde else 5.25, 0.2), cor(c, 1.0))
	placa(p, Vector2(1.8, 1.8), Vector3(-4.2, 4.55 if verde else 5.25, 0.35), halo(Color(c, 0.6)))


func _araucaria(no: Node3D, s: float, x: float, rng: RandomNumberGenerator) -> void:
	var a := Node3D.new()
	a.position = ponto(s, x)
	no.add_child(a)
	var h := snappedf(rng.randf_range(8.0, 11.0), 1.0)
	cilindro(a, 0.28, h, Vector3(0, h / 2.0, 0), cor(Color(0.34, 0.24, 0.2)), Vector3.ZERO, 0.18)
	for i in 3:  # copa em taça, larga em cima
		cilindro(a, 0.5, 0.75, Vector3(0, h - 1.7 + i * 0.85, 0), cor(Color(0.17, 0.34 + i * 0.05, 0.22)), Vector3(0, i * 0.4, 0), 2.1 + i * 0.6)


func _ponto_tubo(no: Node3D, s: float, lado: float) -> void:
	var p := Node3D.new()
	p.transform = quadro(s, lado * 6.35, 0.16)
	no.add_child(p)
	if not _mat.has("vidro"):
		var v := StandardMaterial3D.new()
		v.albedo_color = Color(0.6, 0.85, 1.0, 0.28)
		v.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		v.cull_mode = BaseMaterial3D.CULL_DISABLED
		v.roughness = 0.2
		_mat["vidro"] = v
	if not _malha.has("tubo"):
		var tubo := CylinderMesh.new()
		tubo.top_radius = 1.15
		tubo.bottom_radius = 1.15
		tubo.height = 9.0
		tubo.radial_segments = 16
		tubo.cap_top = false
		tubo.cap_bottom = false
		_malha["tubo"] = tubo
		var aro := TorusMesh.new()
		aro.inner_radius = 1.1
		aro.outer_radius = 1.22
		aro.rings = 18
		aro.ring_segments = 6
		_malha["aro"] = aro
	_peca(p, _malha["tubo"], Vector3(0, 1.55, 0), _mat["vidro"], Vector3(PI / 2.0, 0, 0))
	for i in 7:
		_peca(p, _malha["aro"], Vector3(0, 1.55, -4.5 + i * 1.5), cor(Color(0.6, 0.65, 0.72)), Vector3(PI / 2.0, 0, 0))
	caixa(p, Vector3(1.7, 0.35, 9.0), Vector3(0, 0.3, 0), cor(Color(0.3, 0.32, 0.36)))
	caixa(p, Vector3(0.2, 0.06, 8.6), Vector3(0, 2.5, 0), cor(Color(0.9, 0.97, 1.0), 1.0))
	_luz(p, s, Vector3(-lado * 1.6, 2.4, 0), Color(0.75, 0.9, 1.0), 7.0, 1.2)
