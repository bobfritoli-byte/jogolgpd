class_name Pilotagem
extends Node
## Andar de moto pela cidade aberta. Serve à história (seguir o ônibus, ir atrás
## da Violeta) e ao passeio livre. Quem chama preenche "missao" e espera "acabou",
## que diz como terminou: "chegou", "pulou", "voltar" ou "fase:N".
##
## A moto tem peso: a velocidade continua para onde ia, o pneu segura aos poucos,
## o freio de mão solta a traseira, a rampa joga para cima. O mapa é Cidade3D.
##
## missao = {
##   "titulo", "texto",            # janela do começo (sem eles, começa direto)
##   "tipo": "livre" | "seguir" | "placa",
##   "inicio": [posição, direção],
##   "alvo": "onibus" | "violeta", "esquinas": [[a, b], ...], "frente": metros,
##   "cena": Callable(pilotagem),  # o que acontece quando alcança
##   "falas": {motivo: [frases]},
## }

signal acabou(como: String)

const TOPO := 33.0                # m/s, uns 120 km/h
const RE := 3.5
const ALCANCE_PLACA := 17.0
const TEMPO_LETRA := 1.5
const SUMIU := 130.0
const CARROS := 9
const VOLTAS := [
	[[1, 1], [2, 1], [3, 1], [3, 2], [3, 3], [2, 3], [1, 3], [1, 2]],
	[[0, 0], [1, 0], [2, 0], [3, 0], [4, 0], [4, 1], [4, 2], [3, 2], [2, 2], [2, 1], [1, 1], [0, 1]],
	[[0, 4], [0, 3], [0, 2], [1, 2], [2, 2], [2, 3], [2, 4], [1, 4]],
	[[4, 4], [3, 4], [2, 4], [2, 3], [3, 3], [3, 2], [4, 2], [4, 3]],
	[[0, 2], [0, 1], [1, 1], [1, 2], [1, 3], [0, 3]],
]
const FALAS := {
	"inicio": ["Setenta anos e uma moto. O que pode dar errado?", "Capacete, fivela fechada. A Zaíra ainda manda em mim."],
	"batida": ["Ai, minhas costas!", "Essa lataria sou eu que pago!", "Olha a seta! Ninguém usa seta!", "Foi o sol. Estava no meu olho."],
	"salto": ["Meu joelho não gostou disso.", "De novo! Não. Não de novo.", "Com a minha idade, isso se chama queda."],
	"drift": ["Foi de propósito.", "O cachecol fez a curva primeiro."],
	"empinou": ["A roda da frente pediu folga.", "Se a Lourdes me vê..."],
	"longe": ["Está abrindo distância!", "Acelera, velho!"],
	"perto": ["Agora eu colo.", "Te achei."],
	"ficha": ["Mais uma voz de volta.", "Essa eu recolho.", "Voz não é panfleto!"],
	"letra": ["Cadê meus óculos...", "Isso é um X ou um V?", "Devagar, que estou anotando!"],
}

static var volta_para := 1        # a fase de onde o passeio saiu

var missao := {"tipo": "livre"}
var cidade: Cidade3D
var moto: Moto3D
var pos := Vector3.ZERO
var rumo := 0.0                   # 0 olha para -Z
var vel := Vector3.ZERO           # no chão
var altura := 0.0
var subindo := 0.0                # velocidade vertical
var no_ar := false
var andando := false
var fixa: Array = []              # câmera parada, nas cenas
var alvo := {}                    # {"no", "c", "d", "v", "pos", "dir"}
var carros: Array = []
var fichas: Array = []
var placa := ""
var lidas := 0
var recolhidas := 0
var acompanhou := 0.0             # de 0 a 1, no "seguir"
var marco := Vector3.INF          # o cilindro de luz onde se desce
var batidas := 0
var tempo := 0.0

var _mundo: SubViewport
var _camera: Camera3D
var _tela: CanvasLayer
var _painel: PanelContainer
var _pronta := 0.0
var _toque := false
var _vira := 0.0
var _deitada := 0.0
var _empina := 0.0
var _cam_rumo := 0.0
var _cam_gira := 0.0
var _tremor := 0.0
var _leitura := 0.0
var _longe := 0.0
var _invencivel := 0.0
var _no_ar_desde := 0.0
var _cam_alto := 0.0              # a câmera sobe e desce atrasada: o salto aparece
var _salto_de := Vector3.ZERO
var _tempo_empinado := 0.0
var _derrapa := 0.0
var _fala := ""
var _fala_t := 0.0
var _quieto := 0.0
var _avisos: Array = []
var _prox_ficha := 2.0
var _motor: AudioStreamPlayer
var _fumacas: Array = []
var _riscos: MultiMeshInstance3D
var _risco_n := 0
var _risco_de := Vector3.INF
var _marco_no: Node3D
var _marcos: Array = []
var _dedos := {}
var _manche := 0.0
var _dedo_guidao := -1
var _centro := 0.0
var _gomos: Array = []            # as três partes do biarticulado
var _terminando := false
var _vai_parar := false           # o alvo já procura onde encostar
var gente := {}                   # nome na conversa -> boneco, nas cenas


func _ready() -> void:
	_toque = DisplayServer.is_touchscreen_available()
	_montar()
	if missao.get("tipo", "livre") == "livre" and not missao.has("inicio"):
		missao["inicio"] = [Vector3(2.9, 0, 30.0), Vector3(0, 0, -1)]


func _exit_tree() -> void:
	if is_instance_valid(_motor):
		_motor.stop()


# ---------------------------------------------------------------- montagem

func _montar() -> void:
	var fundo := CanvasLayer.new()
	fundo.layer = 1
	add_child(fundo)
	var moldura := SubViewportContainer.new()
	moldura.size = Vector2(640, 360)
	moldura.stretch = true
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.add_child(moldura)
	_mundo = SubViewport.new()
	_mundo.size = Vector2i(640, 360)
	_mundo.own_world_3d = true
	moldura.add_child(_mundo)
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = Color(0.30, 0.34, 0.68)
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(1.0, 0.90, 0.88)
	amb.fog_enabled = true
	amb.fog_light_color = Color(0.94, 0.60, 0.62)
	amb.fog_density = 0.0016
	amb.fog_sky_affect = 0.0
	var ceu := WorldEnvironment.new()
	ceu.environment = amb
	_mundo.add_child(ceu)
	var sol := DirectionalLight3D.new()
	sol.rotation = Vector3(-0.5, -1.2, 0)
	sol.light_color = Color(1.0, 0.82, 0.68)
	sol.light_energy = 0.7
	_mundo.add_child(sol)
	cidade = Cidade3D.new()
	_mundo.add_child(cidade)
	cidade.construir()
	_camera = Camera3D.new()
	_camera.near = 0.2
	_camera.far = 900.0
	_mundo.add_child(_camera)
	_camera.make_current()
	_tela = CanvasLayer.new()
	_tela.layer = 11
	add_child(_tela)
	_tela.add_child(Desenho.new(_desenhar, 0.0, true))


## O resto da cena, depois que a cidade ficou pronta.
func _povoar() -> void:
	moto = Moto3D.criar(cidade, Color(0.16, 0.36, 0.32), "detetive")
	_mundo.add_child(moto)
	moto.piloto.ambiente("rua_velha")
	_fumacas = [Veiculos3D.fumaca(moto, Vector3(-0.2, 0.34, 1.0)), Veiculos3D.fumaca(moto, Vector3(0.2, 0.34, 1.0))]
	for f in _fumacas:
		f.amount = 8
	# marcas de pneu: uma malha só, repetida
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var q := QuadMesh.new()
	q.size = Vector2(0.15, 0.7)
	q.orientation = PlaneMesh.FACE_Y
	mm.mesh = q
	mm.instance_count = 120
	for i in 120:
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(0, -5, 0)))
	_riscos = MultiMeshInstance3D.new()
	_riscos.multimesh = mm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.08, 0.06, 0.09, 0.6)
	_riscos.material_override = m
	_mundo.add_child(_riscos)
	_marco_no = _fazer_marco(Color(1.0, 0.45, 0.85))
	_marco_no.visible = false
	for i in CARROS:
		var c := cidade.caminho(VOLTAS[i % VOLTAS.size()], true)
		var tipo: String = ["carro_seda", "taxi", "carro_furgao"][i % 3]
		var v := i % 3
		var no := cidade.pronto("%s%d" % [tipo, v], func(): return Veiculos3D.carro(cidade, tipo, v))
		_mundo.add_child(no)
		carros.append({"no": no, "c": c, "d": c["total"] * fmod(i * 0.377 + 0.1, 1.0), "v": 0.0, "quer": 8.5 + i % 3 * 1.3, "pos": Vector3.ZERO, "dir": Vector3.FORWARD})
	if missao.get("tipo") == "livre":
		for l in Cidade3D.LUGARES:
			var no := _fazer_marco(l[3])
			no.position = l[2]
			_marcos.append([no, l])
	_criar_alvo()
	pos = missao["inicio"][0]
	rumo = _rumo_de(missao["inicio"][1])
	_cam_rumo = rumo
	placa = Perseguicao.sortear_placa()
	var p := Perseguicao.new()  # aproveita o ronco já sintetizado
	p._criar_som()
	_motor = p._motor
	p.remove_child(_motor)
	add_child(_motor)
	p.free()


func _fazer_marco(c: Color) -> Node3D:
	var no := Node3D.new()
	_mundo.add_child(no)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(c, 0.2)
	for k in 2:
		var malha := CylinderMesh.new()
		malha.top_radius = 2.3 - k * 0.5
		malha.bottom_radius = 2.3 - k * 0.5
		malha.height = 1.6 + k * 1.4
		malha.cap_top = false
		malha.cap_bottom = false
		malha.radial_segments = 24
		var i := MeshInstance3D.new()
		i.mesh = malha
		i.position.y = malha.height / 2.0
		i.material_override = m
		no.add_child(i)
	return no


func _criar_alvo() -> void:
	if not missao.has("alvo"):
		return
	var c := cidade.caminho(missao["esquinas"], true)
	alvo = {"c": c, "d": missao.get("frente", 45.0), "v": 0.0, "pos": Vector3.ZERO, "dir": Vector3.FORWARD, "no": null}
	if missao["alvo"] == "onibus":
		for k in 3:
			var parte := Node3D.new()
			_mundo.add_child(parte)
			var t := Node3D.new()
			cidade._quente = true
			_gomo(t, k)
			cidade._quente = false
			parte.add_child(cidade.fundir(t))
			t.free()
			_gomos.append(parte)
		alvo["no"] = _gomos[0]
	else:
		var v := Moto3D.criar(cidade, Color(0.60, 0.26, 0.74), "violeta")
		_mundo.add_child(v)
		v.piloto.ambiente("rua_velha")
		alvo["no"] = v
		alvo["moto"] = v


## Uma das três partes do biarticulado.
func _gomo(t: Node3D, k: int) -> void:
	var verm := cidade.cor(Color(0.90, 0.16, 0.18))
	var escuro := cidade.cor(Color(0.18, 0.18, 0.26))
	var amarelo := cidade.cor(Color(0.98, 0.84, 0.28))
	cidade.caixa(t, Vector3(2.5, 1.0, 7.6), Vector3(0, 0.95, 0), verm)
	cidade.caixa(t, Vector3(2.46, 1.0, 7.5), Vector3(0, 1.9, 0), escuro)
	cidade.caixa(t, Vector3(2.5, 0.55, 7.6), Vector3(0, 2.62, 0), verm)
	cidade.caixa(t, Vector3(2.54, 0.12, 7.6), Vector3(0, 1.36, 0), amarelo)
	for l in [-1.0, 1.0]:
		for j in 5:
			cidade.caixa(t, Vector3(0.05, 1.0, 0.1), Vector3(l * 1.24, 1.9, -3.0 + j * 1.5), verm)
		cidade.cilindro(t, 0.46, 0.26, Vector3(l * 1.13, 0.46, 1.9 if k else -2.2), cidade.cor(Color(0.08, 0.08, 0.10)), Vector3(0, 0, PI / 2.0))
		if k == 0:
			cidade.caixa(t, Vector3(0.36, 0.18, 0.05), Vector3(l * 0.9, 0.85, -3.82), cidade.cor(Color(1.0, 0.97, 0.85), 1.0))
		if k == 2:
			cidade.caixa(t, Vector3(0.3, 0.3, 0.05), Vector3(l * 1.0, 0.95, 3.82), cidade.cor(Color(1.0, 0.2, 0.15), 1.0))
	if k == 0:
		cidade.caixa(t, Vector3(2.3, 1.2, 0.05), Vector3(0, 1.85, -3.82), cidade.cor(Color(0.50, 0.46, 0.62)))
	if k == 2:  # o vulto de capuz no vidro de trás
		cidade.caixa(t, Vector3(2.2, 0.95, 0.05), Vector3(0, 1.9, 3.82), cidade.cor(Color(0.98, 0.86, 0.62), 1.0))
		cidade.bola(t, 0.2, Vector3(0.3, 2.0, 3.84), cidade.cor(Color(0.13, 0.12, 0.18), 1.0))
		cidade.bola(t, 0.34, Vector3(0.3, 1.66, 3.84), cidade.cor(Color(0.15, 0.14, 0.21), 1.0)).scale = Vector3(1.0, 0.8, 0.5)
	else:
		for j in 4:
			cidade.caixa(t, Vector3(2.3, 2.1, 0.14), Vector3(0, 1.75, 3.86 + j * 0.2), cidade.cor(Color(0.22, 0.22, 0.25) if j % 2 else Color(0.34, 0.34, 0.38)))


# ---------------------------------------------------------------- janelas

func _janela(titulo: String, texto: String, botoes: Array) -> void:
	_soltar_tudo()
	_painel = PanelContainer.new()
	_painel.custom_minimum_size = Vector2(450, 0)
	_tela.add_child(_painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_painel.add_child(v)
	for l in [[titulo, 16, Color(1.0, 0.55, 0.75)], [texto, 12, Color(0.90, 0.93, 0.96)]]:
		var r := Label.new()
		r.text = l[0]
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size = Vector2(434, 0)
		r.add_theme_font_size_override("font_size", l[1])
		r.add_theme_color_override("font_color", l[2])
		v.add_child(r)
	var linha := HFlowContainer.new()
	linha.add_theme_constant_override("h_separation", 6)
	linha.add_theme_constant_override("v_separation", 5)
	for i in botoes.size():
		var b := Button.new()
		b.text = botoes[i][0]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(botoes[i][1])
		(v if i == 0 else linha).add_child(b)
		if i == 0:
			Abertura.destacar(b)
			b.grab_focus()
	v.add_child(linha)
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_painel):
		_painel.position = ((Vector2(640, 360) - _painel.size) / 2.0).round()


func _fechar_janela() -> void:
	if is_instance_valid(_painel):
		_painel.queue_free()
		_painel = null
	get_viewport().gui_release_focus()


func _convidar() -> void:
	if not missao.has("titulo"):
		partir()
		return
	var teclas := "W acelera, S freia, A e D viram. Espaço: freio de mão, para derrapar. Shift: empinar. Arraste o mouse para olhar."
	if _toque:
		teclas = "Deite o celular. À esquerda, arraste o polegar para virar. À direita, ACELERAR, FREAR e DERRAPAR."
	var botoes := [["Ligar a moto", partir]]
	if missao["tipo"] == "livre":
		botoes.append(["Voltar", _terminar.bind("voltar")])
	else:
		botoes.append(["Pular esta parte", _terminar.bind("pulou")])
	_janela(missao["titulo"], missao["texto"] + "\n\n" + teclas, botoes)


func partir() -> void:
	if andando or _terminando:
		return
	_fechar_janela()
	andando = true
	Jogo.som("moto", -8.0)
	_motor.play()
	falar("inicio", 1.0, true)


func _pausar() -> void:
	if not andando or _painel:
		return
	andando = false
	var botoes := [["Continuar", func():
		_fechar_janela()
		andando = true]]
	if missao["tipo"] == "livre":
		botoes.append(["Voltar à história", _terminar.bind("voltar")])
	else:
		botoes.append(["Pular esta parte", _terminar.bind("pulou")])
	_janela("PARADA", "O motor continua ligado. O detetive, mais ou menos.", botoes)


func _perdeu() -> void:
	andando = false
	_janela("SUMIU NA CIDADE", missao.get("perdeu", "Ficou longe demais. Nas retas, acelere até o fim. Nas esquinas, solte o acelerador e use o freio de mão para virar."), [
		["Tentar de novo", _recomecar], ["Pular esta parte", _terminar.bind("pulou")]])


func _recomecar() -> void:
	_fechar_janela()
	pos = missao["inicio"][0]
	rumo = _rumo_de(missao["inicio"][1])
	_cam_rumo = rumo
	vel = Vector3.ZERO
	altura = 0.0
	no_ar = false
	alvo["d"] = missao.get("frente", 45.0)
	alvo["v"] = 0.0
	acompanhou = 0.0
	_longe = 0.0
	marco = Vector3.INF
	_vai_parar = false
	andando = true
	falar("inicio", 1.0, true)


func _terminar(como: String) -> void:
	if _terminando:
		return
	_terminando = true
	andando = false
	_fechar_janela()
	Jogo.som("blip")
	await create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.5).finished
	acabou.emit(como)


# ---------------------------------------------------------------- comandos

func _soltar_tudo() -> void:
	_dedos.clear()
	_dedo_guidao = -1
	_manche = 0.0


func _botoes() -> Dictionary:
	return {"ACELERAR": Rect2(544, 262, 90, 90), "FREAR": Rect2(462, 290, 76, 62), "DERRAPAR": Rect2(544, 200, 90, 56)}


func _botao_em(p: Vector2) -> String:
	for b in _botoes():
		if _botoes()[b].grow(5).has_point(p):
			return b
	return ""


func _tecla(a: Key, b: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0


func _unhandled_input(ev: InputEvent) -> void:
	if not andando:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.physical_keycode == KEY_ESCAPE:
			_pausar()
		elif ev.physical_keycode == KEY_E:
			descer()
	elif ev is InputEventScreenTouch:
		if not ev.pressed:
			_dedos.erase(ev.index)
			if ev.index == _dedo_guidao:
				_dedo_guidao = -1
				_manche = 0.0
			return
		var b := _botao_em(ev.position)
		if _pode_descer() and Rect2(250, 300, 140, 44).grow(6).has_point(ev.position):
			descer()
		elif Rect2(584, 4, 52, 28).has_point(ev.position):
			_pausar()
		elif b != "":
			_dedos[ev.index] = b
		elif ev.position.x < 300.0 and _dedo_guidao < 0:
			_dedo_guidao = ev.index
			_centro = ev.position.x
		else:
			_dedos[ev.index] = "olhar"
	elif ev is InputEventScreenDrag:
		if ev.index == _dedo_guidao:
			_manche = clampf((ev.position.x - _centro) / 46.0, -1.0, 1.0)
			if absf(ev.position.x - _centro) > 60.0:  # o centro acompanha o dedo
				_centro = ev.position.x - signf(ev.position.x - _centro) * 60.0
		elif _dedos.get(ev.index, "") == "olhar":
			_cam_gira -= ev.relative.x * 0.01
	elif ev is InputEventMouseButton and not _toque and ev.pressed and Rect2(584, 4, 52, 28).has_point(ev.position):
		_pausar()
	elif ev is InputEventMouseMotion and not _toque and ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_cam_gira -= ev.relative.x * 0.008


func _pode_descer() -> bool:
	return missao["tipo"] == "livre" and andando and _lugar_perto().size() > 0 and vel.length() < 4.0


func _lugar_perto() -> Array:
	for l in Cidade3D.LUGARES:
		if Vector2(pos.x - l[2].x, pos.z - l[2].z).length() < 4.0:
			return l
	return []


func descer() -> void:
	if _pode_descer():
		_terminar("fase:%d" % _lugar_perto()[1])


# ---------------------------------------------------------------- a cada quadro

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if _pronta < 1.0:
		_pronta = cidade.preparar_cidade()
		if _pronta >= 1.0:
			_povoar()
			_posicionar(1.0)
			_convidar()
			create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.4)
		return
	if andando:
		var d := _dedos.values()
		var gas := maxf(_tecla(KEY_W, KEY_UP), float("ACELERAR" in d))
		var freio := maxf(_tecla(KEY_S, KEY_DOWN), float("FREAR" in d))
		passo(dt, clampf(Input.get_axis("esquerda", "direita") + _manche, -1.0, 1.0), gas, freio, Input.is_physical_key_pressed(KEY_SPACE) or "DERRAPAR" in d, Input.is_physical_key_pressed(KEY_SHIFT))
	elif fixa.is_empty() and not _terminando:
		vel = vel.move_toward(Vector3.ZERO, 14.0 * dt)
	_posicionar(dt)


func frente() -> Vector3:
	return Vector3(-sin(rumo), 0, -cos(rumo))


func _rumo_de(d: Vector3) -> float:
	return atan2(-d.x, -d.z)


## Velocidade para a frente, em m/s (negativa de ré).
func rapidez() -> float:
	return vel.dot(frente())


## Um passo da simulação. lado: -1 esquerda, 1 direita.
func passo(dt: float, lado: float, gas: float, freio: float, mao: bool, empinar := false) -> void:
	tempo += dt
	_invencivel -= dt
	var v := rapidez()
	var grama := cidade.no_quarteirao(pos) and not no_ar
	_vira = lerpf(_vira, lado, 1.0 - exp(-(9.0 if absf(lado) > absf(_vira) else 13.0) * dt))
	if not no_ar:
		# motor: puxa forte embaixo e perde fôlego em cima
		var topo := TOPO * (0.62 if grama else 1.0)
		if gas > 0.0:
			v += gas * 15.5 * (1.0 - pow(clampf(v / topo, 0.0, 1.2), 1.7)) * dt
		if freio > 0.0:
			v = move_toward(v, 0.0, 25.0 * freio * dt) if v > 0.3 else maxf(v - 6.0 * freio * dt, -RE)
		if gas == 0.0 and freio == 0.0:
			v = move_toward(v, 0.0, (3.0 + absf(v) * 0.10 + (4.0 if grama else 0.0)) * dt)
		if mao:
			v = move_toward(v, 0.0, 7.0 * dt)
		# guidão: fecha muito devagar, abre com a velocidade; solto, a traseira escorrega
		var giro := lerpf(2.9, 1.25, smoothstep(4.0, TOPO, absf(v))) * clampf(absf(v) / 3.5, 0.0, 1.0) * signf(v if absf(v) > 0.05 else 1.0)
		rumo -= _vira * giro * (1.45 if mao and absf(v) > 7.0 else 1.0) * dt
		var de_lado := vel - frente() * vel.dot(frente())
		de_lado *= exp(-(1.5 if mao else (4.5 if grama else 8.5)) * dt)
		# o que escorrega vira velocidade na nova direção: a curva não mata a moto
		var antes := vel.length()
		vel = frente() * v + de_lado
		if vel.length() > antes and gas == 0.0 and antes > 1.0:
			vel = vel.normalized() * antes
		_derrapa = de_lado.length() if absf(v) > 5.0 else 0.0
		if (mao and v > 6.0) or _derrapa > 3.2:
			_riscar()
		else:
			_risco_de = Vector3.INF
		if _derrapa > 5.5:
			falar("drift", 0.01)
	pos += vel * dt
	_bater_na_cidade()
	_subir_e_descer(dt)
	_empinar(dt, gas, freio, empinar, v)
	_mover_carros(dt)
	_bater_nos_carros()
	_mover_alvo(dt)
	_mover_fichas(dt)
	_andar_missao(dt)
	_fala_t -= dt
	_quieto -= dt


func _subir_e_descer(dt: float) -> void:
	var chao := cidade.chao(pos)
	if no_ar:
		subindo -= 15.0 * dt
		altura += subindo * dt
		_no_ar_desde += dt
		if altura <= chao:
			altura = chao
			no_ar = false
			_tremor = minf(0.3, -subindo * 0.03)
			Jogo.som("passo_molhado", -2.0)
			var longe := Vector2(pos.x - _salto_de.x, pos.z - _salto_de.z).length()
			if _no_ar_desde > 0.55:
				_avisos.append(["SALTO! %d metros" % roundi(longe), Color(1.0, 0.85, 0.4), 0.0])
				Jogo.som("vitoria", -6.0)
				falar("salto", 1.0)
			subindo = 0.0
	elif altura - chao > 0.45:  # acabou a rampa: voa com o embalo que tinha
		no_ar = true
		_no_ar_desde = 0.0
		_salto_de = pos
		subindo = minf(vel.length() * 0.30, 8.5)
	else:
		altura = move_toward(altura, chao, maxf(3.0, vel.length() * 0.5) * dt) if chao < altura + 0.5 else altura
		if chao > altura + 0.5:  # a lateral da rampa não se sobe de lado
			pos -= vel * dt
			vel *= -0.2


func _empinar(dt: float, gas: float, freio: float, quer: bool, v: float) -> void:
	var alvo_dela := 0.0
	if no_ar:
		alvo_dela = clampf(subindo * 0.05, -0.28, 0.35)
	elif quer and gas > 0.0 and v > 3.0:
		alvo_dela = 0.62
	elif gas > 0.0:
		alvo_dela = 0.13 * (1.0 - clampf(v / 14.0, 0.0, 1.0))
	elif freio > 0.0 and v > 4.0:
		alvo_dela = -0.09
	_empina = lerpf(_empina, alvo_dela, 1.0 - exp(-5.0 * dt))
	if _empina > 0.4 and not no_ar:
		_tempo_empinado += dt
	else:
		if _tempo_empinado > 1.2:
			_avisos.append(["EMPINOU POR %.1f s" % _tempo_empinado, Color(0.6, 1.0, 0.9), 0.0])
			falar("empinou", 1.0)
		_tempo_empinado = 0.0


func _bater_na_cidade() -> void:
	if altura > 3.0:
		return
	var r := cidade.bater(pos, 0.5)
	if r[1] == Vector3.ZERO:
		return
	pos = Vector3(r[0].x, pos.y, r[0].z)
	var contra: float = -vel.dot(r[1])
	if contra <= 0.0:
		return
	# de raspão, desliza na parede; de frente, devolve
	vel += r[1] * contra * (1.0 if contra < 6.0 else 1.28)
	if contra > 6.0:
		vel *= 0.55
		_pancada(contra)
	else:
		vel *= 0.985


func _pancada(forca: float) -> void:
	if _invencivel > 0.0:
		return
	_invencivel = 0.8
	batidas += 1
	_tremor = clampf(forca * 0.025, 0.12, 0.5)
	Jogo.som("porta", 0.0)
	falar("batida", 0.7, forca > 14.0)


func _riscar() -> void:
	var tras := pos - frente() * -0.0 + frente() * -0.7
	if _risco_de != Vector3.INF and _risco_de.distance_to(tras) < 0.6:
		return
	_risco_de = tras
	_riscos.multimesh.set_instance_transform(_risco_n, Transform3D(Basis(Vector3.UP, _rumo_de(vel.normalized()) if vel.length() > 1.0 else rumo), Vector3(tras.x, altura + 0.03, tras.z)))
	_risco_n = (_risco_n + 1) % _riscos.multimesh.instance_count


# ---------------------------------------------------------------- trânsito

func _mover_carros(dt: float) -> void:
	for c in carros:
		var na_frente := 99.0
		for o in carros:
			if o != c:
				na_frente = minf(na_frente, _vao(c, o["pos"]))
		na_frente = minf(na_frente, _vao(c, pos))
		if not alvo.is_empty():
			na_frente = minf(na_frente, _vao(c, alvo["pos"]))
		var quer: float = c["quer"] * clampf((na_frente - 7.0) / 9.0, 0.0, 1.0)
		c["v"] = move_toward(c["v"], quer, (14.0 if quer < c["v"] else 4.0) * dt)
		c["d"] += c["v"] * dt
		_por_no_caminho(c, c["no"])


## Espaço livre até um ponto que esteja na frente do carro.
func _vao(c: Dictionary, p: Vector3) -> float:
	var l: Vector3 = p - c["pos"]
	var f: float = l.dot(c["dir"])
	if f <= 0.0 or f > 22.0 or absf(l.dot(Vector3(-c["dir"].z, 0, c["dir"].x))) > 1.9:
		return 99.0
	return f


func _por_no_caminho(c: Dictionary, no: Node3D) -> void:
	var q := cidade.no_caminho(c["c"], c["d"])
	c["pos"] = q[0]
	c["dir"] = q[1]
	no.position = q[0]
	no.rotation.y = lerp_angle(no.rotation.y, _rumo_de(q[1]), 0.25)
	no.visible = q[0].distance_to(pos) < 170.0


func _bater_nos_carros() -> void:
	if altura > 1.3:
		return
	var lista: Array = carros.map(func(c): return [c["pos"], c["dir"], c["v"], 1.25, 2.5])
	for k in _gomos.size():
		lista.append([_gomos[k].position, -_gomos[k].basis.z, alvo["v"], 1.55, 4.2])
	for c in lista:
		var l: Vector3 = pos - c[0]
		var lado := Vector3(-c[1].z, 0, c[1].x)
		var x := l.dot(lado)
		var z := l.dot(c[1])
		if absf(x) > c[3] or absf(z) > c[4]:
			continue
		var n: Vector3 = lado * signf(x) if c[3] - absf(x) < c[4] - absf(z) else (c[1] as Vector3) * signf(z)
		pos += n * minf(c[3] - absf(x), c[4] - absf(z))
		var relativa: Vector3 = vel - (c[1] as Vector3) * c[2]
		var contra := -relativa.dot(n)
		if contra > 0.0:
			vel += n * contra * 1.25
			if contra > 5.0:
				vel *= 0.6
				_pancada(contra)


# ---------------------------------------------------------------- a missão

func distancia() -> float:
	return pos.distance_to(alvo["pos"]) if not alvo.is_empty() else 0.0


func _mover_alvo(dt: float) -> void:
	if alvo.is_empty():
		return
	var longe := distancia()
	var curva: float = cidade.no_caminho(alvo["c"], alvo["d"] + 9.0)[1].dot(alvo["dir"])
	var quer := 0.0
	if missao["alvo"] == "onibus":
		quer = 14.5 - 3.0 * smoothstep(50.0, 110.0, longe)
		if curva < 0.95:
			quer = 8.0
		if marco != Vector3.INF:  # chegou ao ponto: encosta
			quer = 0.0
	else:  # foge mais quando ele cola, e espera um pouco se ele ficou para trás
		quer = 21.0 + 5.0 * smoothstep(16.0, 6.0, longe) - 8.0 * smoothstep(40.0, 100.0, longe)
		if curva < 0.95:
			quer = minf(quer, 13.5)
		if marco != Vector3.INF:
			quer = 0.0
	for c in carros:  # não atravessa o carro da frente
		if alvo["pos"] != Vector3.ZERO and _vao(alvo, c["pos"]) < 11.0:
			quer = minf(quer, c["v"])
	alvo["v"] = move_toward(alvo["v"], quer, (16.0 if quer < alvo["v"] else 9.0) * dt)
	alvo["d"] += alvo["v"] * dt
	if missao["alvo"] == "onibus":
		for k in 3:
			var q := cidade.no_caminho(alvo["c"], alvo["d"] - k * 8.5)
			var r := cidade.no_caminho(alvo["c"], alvo["d"] - k * 8.5 + 3.0)
			_gomos[k].position = q[0]
			var d: Vector3 = (r[0] - q[0]).normalized()
			_gomos[k].rotation.y = _rumo_de(d)
		var f := cidade.no_caminho(alvo["c"], alvo["d"])
		alvo["pos"] = cidade.no_caminho(alvo["c"], alvo["d"] - 17.0)[0]  # a traseira, onde ele vai sentado
		alvo["dir"] = f[1]
	else:
		var antes: Vector3 = alvo["dir"]
		_por_no_caminho(alvo, alvo["no"])
		var m: Moto3D = alvo["moto"]
		var vira := antes.cross(alvo["dir"]).y / maxf(dt, 0.001)
		alvo["lean"] = lerpf(alvo.get("lean", 0.0), clampf(vira * 0.55, -0.6, 0.6), 1.0 - exp(-7.0 * dt))
		m.inclinar(alvo["lean"], 0.0, 0.0)
		m.rodar(alvo["v"] * dt)


func _andar_missao(dt: float) -> void:
	if alvo.is_empty() or _vai_parar:
		if marco != Vector3.INF and Vector2(pos.x - marco.x, pos.z - marco.z).length() < 4.5 and vel.length() < 5.0:
			_chegar()
		return
	var longe := distancia()
	if longe > SUMIU:
		_longe += dt
		if _longe > 3.0:
			_perdeu()
			return
	else:
		_longe = 0.0
	if longe > 75.0:
		falar("longe", 0.01)
	if missao["tipo"] == "seguir":
		if longe < 20.0:
			if acompanhou == 0.0:
				falar("perto", 1.0)
			acompanhou += dt / 11.0
		else:
			acompanhou = maxf(0.0, acompanhou - dt / 40.0)
		if acompanhou >= 1.0:
			_avisos.append(["O MOTORISTA VIU VOCÊ!  Pare atrás do ônibus", Color(1.0, 0.85, 0.4), 0.0])
			Jogo.som("vitoria", -4.0)
			_marcar_atras(34.0)
	elif lidas < placa.length():
		if longe < ALCANCE_PLACA:
			_leitura += dt
			if _leitura >= TEMPO_LETRA:
				_leitura = 0.0
				lidas += 1
				Jogo.som("anotar", -4.0)
				falar("letra", 0.4)
				if lidas == placa.length():
					_avisos.append(["PLACA ANOTADA!  A Helena fechou a rua", Color(1.0, 0.85, 0.4), 0.0])
					Jogo.som("vitoria", -4.0)
					_marcar_atras(46.0)
		else:
			_leitura = maxf(0.0, _leitura - dt * 0.4)
		_prox_ficha -= dt
		if _prox_ficha <= 0.0 and longe < 70.0:
			_prox_ficha = randf_range(1.1, 1.9)
			_soltar_ficha()


## Põe alguém na cena, de pé na rua.
func por_gente(nome: String, quem: String, onde: Vector3, olha: Vector3) -> Boneco3D:
	var b := Boneco3D.criar(quem)
	_mundo.add_child(b)
	b.ambiente("rua_velha")
	b.position = onde
	b.encarar(olha)
	b.mover(0.0, 0.0)
	gente[nome] = b
	return b


## O alvo vai parar daqui a alguns metros; o marco fica logo atrás dele.
func _marcar_atras(adiante: float) -> void:
	_vai_parar = true
	var fim: float = alvo["d"] + adiante
	# parar numa reta, longe das esquinas
	for k in 30:
		var q := cidade.no_caminho(alvo["c"], fim)
		var w := cidade.no_caminho(alvo["c"], fim - 26.0)
		if q[1].dot(w[1]) > 0.99 and cidade.no_caminho(alvo["c"], fim + 12.0)[1].dot(q[1]) > 0.99:
			break
		fim += 4.0
	_parar_em(fim)


func _parar_em(fim: float) -> void:
	while is_inside_tree() and alvo["d"] < fim - 6.0 and not _terminando:
		if not andando:
			await get_tree().process_frame
			continue
		await get_tree().process_frame
	if not is_inside_tree() or _terminando:
		return
	var atras := 26.0 if missao["alvo"] == "onibus" else 7.0
	marco = cidade.no_caminho(alvo["c"], alvo["d"] + 4.0 - atras)[0]
	_marco_no.position = marco
	_marco_no.visible = true


func _chegar() -> void:
	andando = false
	vel = Vector3.ZERO
	_soltar_tudo()
	_marco_no.visible = false
	Jogo.som("acerto")
	if missao.has("cena"):
		await missao["cena"].call(self)
	_terminar("chegou")


func _soltar_ficha() -> void:
	var no := cidade.pronto("envelope", func():
		var n := Node3D.new()
		cidade.caixa(n, Vector3(0.62, 0.44, 0.05), Vector3.ZERO, cidade.cor(Color(0.92, 0.84, 1.0), 1.0))
		cidade.caixa(n, Vector3(0.16, 0.16, 0.07), Vector3.ZERO, cidade.cor(Color(0.72, 0.30, 0.86), 1.0))
		return n)
	_mundo.add_child(no)
	var d: Vector3 = alvo["dir"]
	no.position = alvo["pos"] - d * 1.5 + Vector3(-d.z, 0, d.x) * randf_range(-1.6, 1.0) + Vector3(0, 0.9, 0)
	fichas.append([no, 0.0])


func _mover_fichas(dt: float) -> void:
	for f in fichas:
		f[1] += dt
		f[0].rotation.y += dt * 3.0
		if Vector2(f[0].position.x - pos.x, f[0].position.z - pos.z).length() < 1.9 and altura < 1.5:
			recolhidas += 1
			f[1] = 99.0
			Jogo.som("acerto", -8.0)
			falar("ficha", 0.25)
	for f in fichas:
		if f[1] > 14.0:
			f[0].queue_free()
	fichas = fichas.filter(func(f): return f[1] <= 14.0)


func falar(motivo: String, chance := 1.0, urgente := false) -> void:
	if not urgente and (_quieto > 0.0 or randf() > chance):
		return
	var lista: Array = missao.get("falas", {}).get(motivo, FALAS.get(motivo, []))
	if lista.is_empty():
		return
	_fala = lista[randi() % lista.size()]
	_fala_t = 1.6 + _fala.length() * 0.045
	_quieto = _fala_t + 3.0


## Para a demonstração e para o teste: dirige atrás do alvo (ou até um ponto).
func piloto_automatico(ate := Vector3.INF) -> Array:
	var mira := ate
	if mira == Vector3.INF:
		if marco != Vector3.INF:
			mira = marco
		var melhor := INF
		var onde := 0.0
		for k in 40:  # o pedaço do caminho dele mais perto de mim
			var d: float = alvo["d"] - 150.0 + k * 4.0
			var q: Vector3 = cidade.no_caminho(alvo["c"], d)[0]
			if q.distance_to(pos) < melhor:
				melhor = q.distance_to(pos)
				onde = d
		if marco == Vector3.INF or marco.distance_to(pos) > 16.0:
			mira = cidade.no_caminho(alvo["c"], onde + 7.0 + absf(rapidez()) * 0.35)[0]
	var l := mira - pos
	var falta := wrapf(_rumo_de(l.normalized()) - rumo, -PI, PI)
	var quer := 27.0 if absf(falta) < 0.2 else 11.0
	if marco != Vector3.INF:
		quer = minf(quer, maxf(2.5, marco.distance_to(pos) * 0.6))
	elif not alvo.is_empty():
		quer = minf(quer, alvo["v"] + (distancia() - 11.0) * 0.9)
	return [clampf(-falta * 3.0, -1.0, 1.0), 1.0 if rapidez() < quer else 0.0, 1.0 if rapidez() > quer + 2.0 else 0.0]


# ---------------------------------------------------------------- imagem

func _posicionar(dt: float) -> void:
	var v := rapidez()
	moto.position = Vector3(pos.x, altura, pos.z)
	moto.rotation.y = rumo
	moto.pousar_sombra(altura - cidade.chao(pos))
	var quer := -_vira * clampf(absf(v) / 16.0, 0.0, 1.0) * 0.62
	_deitada = lerpf(_deitada, quer, 1.0 - exp(-7.0 * dt))
	moto.inclinar(_deitada, _empina, -_vira * lerpf(0.5, 0.08, clampf(absf(v) / 14.0, 0.0, 1.0)))
	moto.rodar(v * dt)
	moto.respirar(dt, alvo["pos"] + Vector3(0, 1.4, 0) if not alvo.is_empty() and distancia() < 40.0 else Vector3.INF)
	if not alvo.is_empty() and alvo.has("moto"):
		alvo["moto"].respirar(dt, pos + Vector3(0, 1.4, 0) if distancia() < 16.0 and fmod(tempo, 4.0) < 1.3 else Vector3.INF)
	for m in _marcos:
		m[0].scale = Vector3.ONE * (1.0 + 0.06 * sin(tempo * 3.0))
		m[0].visible = m[0].position.distance_to(pos) < 200.0
	_marco_no.scale = Vector3.ONE * (1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.004))
	for f in _fumacas:
		f.color.a = 0.9 if (_derrapa > 3.0 or (v < 6.0 and andando)) else 0.25
	for g in gente:
		gente[g].falando = Jogo.dialogo.visible and Jogo.dialogo._nome.text == g and Jogo.dialogo._digitando
		gente[g].mover(dt, 0.0)
	_motor.pitch_scale = clampf(0.55 + absf(v) / 24.0 + (0.25 if no_ar else 0.0), 0.5, 2.1)
	cidade.mostrar(pos)
	_tremor = move_toward(_tremor, 0.0, 0.9 * dt)
	var agora := Time.get_ticks_msec() / 1000.0
	var trem := Vector3(sin(agora * 71.0), sin(agora * 93.0), 0) * _tremor
	if not fixa.is_empty():
		_camera.fov = 55.0
		_camera.look_at_from_position(fixa[0] + trem, fixa[1], Vector3.UP)
		return
	# a câmera segue a direção do movimento com atraso: a curva aparece de lado
	var para := _rumo_de(vel.normalized()) if vel.length() > 5.0 and v > 0.0 else rumo
	_cam_rumo = lerp_angle(_cam_rumo, lerp_angle(rumo, para, 0.45), 1.0 - exp(-(2.2 + absf(v) * 0.09) * dt))
	if vel.length() > 3.0 and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not "olhar" in _dedos.values():
		_cam_gira = lerp_angle(_cam_gira, 0.0, 1.0 - exp(-2.0 * dt))
	var atras := Vector3(sin(_cam_rumo + _cam_gira), 0, cos(_cam_rumo + _cam_gira))
	_cam_alto = lerpf(_cam_alto, altura * 0.35, 1.0 - exp(-5.0 * dt))
	var dist := 4.3 + absf(v) * 0.05 + clampf(altura - 0.4, 0.0, 4.0) * 0.55
	while dist > 1.6 and cidade.solido_em(pos + atras * dist):  # não entra nos prédios
		dist -= 0.3
	var centro := Vector3(pos.x, _cam_alto, pos.z)
	_camera.look_at_from_position(centro + atras * dist + Vector3(0, 1.95 + absf(v) * 0.012, 0) + trem, centro - atras * 3.0 + Vector3(0, 1.1 + (altura - _cam_alto) * 0.9, 0), Vector3.UP)
	_camera.rotate_object_local(Vector3.FORWARD, -_deitada * 0.12)
	_camera.fov = lerpf(_camera.fov, 60.0 + clampf(absf(v) - 9.0, 0.0, 26.0) * 0.85, 1.0 - exp(-4.0 * dt))
	for a in _avisos:
		a[2] += dt
	_avisos = _avisos.filter(func(a): return a[2] < 2.6)


func _texto(ci: CanvasItem, p: Vector2, txt: String, tam: int, c: Color, larg := -1.0, onde := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_string_outline(f, p, txt, onde, larg, tam, 5, Color(0.05, 0.03, 0.10, 0.95))
	ci.draw_string(f, p, txt, onde, larg, tam, c)


func _desenhar(ci: CanvasItem) -> void:
	if _pronta < 1.0:
		ci.draw_rect(Rect2(0, 0, 640, 360), Color(0.10, 0.06, 0.16))
		_texto(ci, Vector2(0, 170), "Esquentando o motor...", 15, Color(1.0, 0.75, 0.85), 640, HORIZONTAL_ALIGNMENT_CENTER)
		ci.draw_rect(Rect2(220, 186, 200, 8), Color(0.25, 0.16, 0.34))
		ci.draw_rect(Rect2(220, 186, 200.0 * _pronta, 8), Color(1.0, 0.50, 0.72))
		return
	if not andando:
		return
	_mapa(ci, Rect2(10, 10, 104, 104) if _toque else Rect2(10, 246, 104, 104))
	var x := 124.0 if _toque else 10.0
	match missao["tipo"]:
		"seguir":
			_texto(ci, Vector2(x, 22), "Alcance o ônibus e fique perto dele" if marco == Vector3.INF else "Pare no círculo de luz", 12, Color(1.0, 0.92, 0.7))
			ci.draw_rect(Rect2(x, 29, 152, 8), Color(0.08, 0.05, 0.14, 0.9))
			ci.draw_rect(Rect2(x + 1, 30, 150.0 * clampf(acompanhou, 0.0, 1.0), 6), Color(1.0, 0.50, 0.72))
		"placa":
			_placa(ci, Vector2(x, 10))
			_texto(ci, Vector2(x, 72), "Vozes recuperadas: %d" % recolhidas, 11, Color(0.92, 0.80, 1.0))
			var dica := "Pare no círculo de luz" if marco != Vector3.INF else ("Anotando a placa..." if distancia() < ALCANCE_PLACA else "Chegue mais perto para ler a placa")
			_texto(ci, Vector2(x, 86), dica, 11, Color(1.0, 0.92, 0.7))
		_:
			_texto(ci, Vector2(x, 22), "Passeio livre", 13, Color(1.0, 0.92, 0.7))
			_texto(ci, Vector2(x, 38), "Pare num círculo de luz para descer da moto", 10, Color(0.95, 0.90, 0.98))
	if not alvo.is_empty() and marco == Vector3.INF:
		var d := distancia()
		_texto(ci, Vector2(x + (0.0 if missao["tipo"] == "seguir" else 196.0), 52 if missao["tipo"] == "seguir" else 24), "%d m" % int(d), 13, Color(1.0, 0.5, 0.5) if d > 75.0 else Color(0.85, 1.0, 0.95))
	_seta(ci)
	_velocimetro(ci, Vector2(420, 314) if _toque else Vector2(590, 312))
	var b := Rect2(584, 4, 52, 26)
	ci.draw_rect(b, Color(0.08, 0.05, 0.14, 0.8))
	ci.draw_rect(b, Color(1.0, 0.6, 0.8, 0.7), false, 1.0)
	_texto(ci, b.position + Vector2(0, 17), "Pausa", 11, Color.WHITE, 52, HORIZONTAL_ALIGNMENT_CENTER)
	if _toque:
		var usados := _dedos.values()
		for nome in _botoes():
			var r: Rect2 = _botoes()[nome]
			ci.draw_rect(r, Color(0.55, 0.20, 0.42, 0.75) if nome in usados else Color(0.10, 0.05, 0.16, 0.5))
			ci.draw_rect(r, Color(1.0, 0.6, 0.8, 0.8), false, 1.0)
			_texto(ci, r.position + Vector2(0, r.size.y / 2.0 + 4), nome, 12, Color.WHITE, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		var g := Vector2(_centro if _dedo_guidao >= 0 else 96.0, 300)
		ci.draw_rect(Rect2(g.x - 62, g.y - 16, 124, 32), Color(0.10, 0.05, 0.16, 0.45))
		ci.draw_rect(Rect2(g.x - 62, g.y - 16, 124, 32), Color(1.0, 0.6, 0.8, 0.7), false, 1.0)
		ci.draw_circle(g + Vector2(_manche * 46.0, 0), 15, Color(1.0, 0.6, 0.8, 0.85))
	if _pode_descer():
		var r := Rect2(210, 296, 220, 40)
		ci.draw_rect(r, Color(0.10, 0.05, 0.16, 0.9))
		ci.draw_rect(r, _lugar_perto()[3], false, 2.0)
		_texto(ci, r.position + Vector2(0, 17), ("Toque para descer" if _toque else "E · Descer da moto"), 12, Color.WHITE, 220, HORIZONTAL_ALIGNMENT_CENTER)
		_texto(ci, r.position + Vector2(0, 32), _lugar_perto()[0], 11, _lugar_perto()[3], 220, HORIZONTAL_ALIGNMENT_CENTER)
	for i in _avisos.size():
		var a: Array = _avisos[i]
		_texto(ci, Vector2(0, 118 + i * 24 - a[2] * 6.0), a[0], 18, Color(a[1], clampf((2.6 - a[2]) * 2.0, 0.0, 1.0)), 640, HORIZONTAL_ALIGNMENT_CENTER)
	if _fala_t > 0.0 and _fala != "":
		var f := ThemeDB.fallback_font
		var w := f.get_string_size(_fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 16.0
		var cab := _camera.unproject_position(moto.position + Vector3(0, 1.95, 0))
		var r := Rect2(clampf(cab.x - w - 20.0, 120.0, 632.0 - w), clampf(cab.y - 30.0, 92.0, 300.0), w, 21)
		var a := clampf(_fala_t * 4.0, 0.0, 1.0)
		ci.draw_rect(r.grow(1), Color(0.07, 0.07, 0.13, a))
		ci.draw_rect(r, Color(0.97, 0.96, 0.9, a))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x - 16, r.end.y - 1), Vector2(r.end.x - 4, r.end.y - 1), Vector2(r.end.x + 6, r.end.y + 9)]), Color(0.97, 0.96, 0.9, a))
		ci.draw_string(f, r.position + Vector2(8, 15), _fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.1, 0.1, 0.17, a))


func _placa(ci: CanvasItem, o: Vector2) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_rect(Rect2(o - Vector2(2, 2), Vector2(188, 50)), Color(0.05, 0.03, 0.10, 0.9))
	ci.draw_rect(Rect2(o, Vector2(184, 46)), Color(0.94, 0.94, 0.9))
	ci.draw_rect(Rect2(o, Vector2(184, 12)), Color(0.16, 0.3, 0.72))
	ci.draw_string(f, o + Vector2(0, 10), "NOVA AURORA", HORIZONTAL_ALIGNMENT_CENTER, 184, 9, Color.WHITE)
	for i in placa.length():
		var c := o + Vector2(6 + i * 25, 0)
		if i < lidas:
			ci.draw_string(f, c + Vector2(0, 38), placa[i], HORIZONTAL_ALIGNMENT_CENTER, 22, 24, Color(0.08, 0.08, 0.14))
		else:
			ci.draw_rect(Rect2(c + Vector2(3, 18), Vector2(16, 22)), Color(0.72, 0.74, 0.76))
			if i == lidas:
				ci.draw_rect(Rect2(c + Vector2(3, 40), Vector2(16.0 * _leitura / TEMPO_LETRA, 3)), Color(0.85, 0.25, 0.55))


## Mapa redondo que gira com a moto: a frente é sempre para cima.
func _mapa(ci: CanvasItem, r: Rect2) -> void:
	var c := r.get_center()
	var raio := r.size.x / 2.0
	var k := raio / 120.0
	var vira := func(p: Vector3) -> Vector2:
		var l := (p - pos).rotated(Vector3.UP, -_cam_rumo)
		return Vector2(l.x, l.z) * k
	ci.draw_circle(c, raio + 2.0, Color(0.06, 0.03, 0.12, 0.95))
	ci.draw_circle(c, raio, Color(0.30, 0.22, 0.36))
	for l in Cidade3D.LINHAS:
		for eixo in 2:
			var a := Vector3(l, 0, -166) if eixo == 0 else Vector3(-166, 0, l)
			var b := Vector3(l, 0, 166) if eixo == 0 else Vector3(166, 0, l)
			var s := _cortar(vira.call(a), vira.call(b), raio - 1.0)
			if s.size() == 2:
				ci.draw_line(c + s[0], c + s[1], Color(0.84, 0.78, 0.88), 13.0 * k)
	for q in [[Vector3(-120, 0, -135), Color(0.55, 1.0, 0.85)], [Vector3(120, 0, -120), Color(1.0, 0.95, 0.9)], [Vector3(-120, 0, 112), Color(0.95, 0.6, 1.0)], [Vector3(40, 0, 40), Color(1.0, 0.8, 0.35)], [Vector3(-46, 0, -46), Color(0.45, 0.75, 1.0)]]:
		var p: Vector2 = vira.call(q[0])
		if p.length() < raio - 5.0:
			ci.draw_rect(Rect2(c + p - Vector2(4, 4), Vector2(8, 8)), Color(q[1], 0.75))
	var pontos: Array = []
	if marco != Vector3.INF:
		pontos.append([marco, Color(1.0, 0.45, 0.85)])
	elif not alvo.is_empty():
		pontos.append([alvo["pos"], Color(1.0, 0.25, 0.30)])
	for m in _marcos:
		pontos.append([m[1][2], m[1][3]])
	for q in pontos:
		var p: Vector2 = (vira.call(q[0]) as Vector2).limit_length(raio - 5.0)
		ci.draw_circle(c + p, 4.5, Color(0.05, 0.03, 0.10))
		ci.draw_circle(c + p, 3.5, q[1])
	var g := rumo - _cam_rumo
	ci.draw_set_transform(c, -g, Vector2.ONE)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(0, -8), Vector2(5, 6), Vector2(0, 3), Vector2(-5, 6)]), Color.WHITE)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	ci.draw_arc(c, raio + 1.0, 0, TAU, 40, Color(1.0, 0.6, 0.8, 0.9), 1.5)


## O pedaço de uma reta que cabe no círculo.
func _cortar(a: Vector2, b: Vector2, raio: float) -> Array:
	var d := b - a
	var t := -a.dot(d) / d.length_squared()
	var perto := a + d * t
	if perto.length() >= raio:
		return []
	var m := sqrt(raio * raio - perto.length_squared()) / d.length()
	var t0 := clampf(t - m, 0.0, 1.0)
	var t1 := clampf(t + m, 0.0, 1.0)
	return [a + d * t0, a + d * t1] if t1 > t0 else []


## Seta em cima do alvo, ou na beirada da tela quando ele saiu de vista.
func _seta(ci: CanvasItem) -> void:
	var p3: Vector3 = marco if marco != Vector3.INF else (alvo["pos"] if not alvo.is_empty() else Vector3.INF)
	if p3 == Vector3.INF:
		return
	p3 += Vector3(0, 3.7 if missao.get("alvo") == "onibus" and marco == Vector3.INF else 2.6, 0)
	var q := _camera.unproject_position(p3)
	var c := Color(1.0, 0.45, 0.85)
	if not _camera.is_position_behind(p3) and Rect2(20, 60, 600, 240).has_point(q):
		q.y += 3.0 * sin(tempo * 5.0)
		ci.draw_colored_polygon(PackedVector2Array([q, q + Vector2(-7, -11), q + Vector2(7, -11)]), c)
		return
	var l: Vector3 = (p3 - _camera.global_position).rotated(Vector3.UP, -_cam_rumo)
	var d := Vector2(l.x, l.z).normalized()
	var o := Vector2(320, 170) + Vector2(d.x * 190.0, d.y * 92.0)
	ci.draw_set_transform(o, d.angle(), Vector2.ONE)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(13, 0), Vector2(-7, -9), Vector2(-7, 9)]), c)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _velocimetro(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_circle(c, 38, Color(0.06, 0.03, 0.12, 0.65))
	ci.draw_arc(c, 36, PI * 0.75, PI * 2.25, 32, Color(1.0, 0.75, 0.88, 0.9), 1.5)
	for i in 8:
		var d := Vector2.from_angle(PI * (0.75 + 1.5 * i / 7.0))
		ci.draw_line(c + d * 30, c + d * 35, Color.WHITE if i < 6 else Color(1.0, 0.4, 0.5), 1.5)
	var kmh := absf(rapidez()) * 3.6
	ci.draw_line(c, c + Vector2.from_angle(PI * (0.75 + 1.5 * clampf(kmh / 140.0, 0.0, 1.0))) * 28.0, Color(1.0, 0.45, 0.70), 2.0)
	_texto(ci, c + Vector2(-30, 24), "%d" % kmh, 13, Color.WHITE, 60, HORIZONTAL_ALIGNMENT_CENTER)
	_texto(ci, c + Vector2(-30, 34), "km/h", 8, Color(1.0, 0.85, 0.92), 60, HORIZONTAL_ALIGNMENT_CENTER)
