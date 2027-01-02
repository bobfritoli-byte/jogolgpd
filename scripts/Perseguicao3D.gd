class_name Perseguicao3D
extends Node
## Protótipo da perseguição vista por trás da moto, só para computador. A versão
## 2D (Perseguicao.gd) segue valendo no celular. As duas geram o mesmo resultado
## e terminam no mesmo boletim. A cena é desenhada em 640x360, no tamanho do
## pixel art, o que também a deixa leve.

const DURACAO := 75.0
const COMPRIMENTO := 2350.0      # maior distância possível, mais a vista
const DIST_INICIAL := 26.0
const DIST_MIN := 7.0
const DIST_LER := 15.0
const DIST_PERDEU := 80.0
const TEMPO_LETRA := 2.0
const SALTO := 0.75
const ALTURA := 1.25
const LIMITE := 4.2
const RESMUNGOS_POCA := ["Lá se vai a meia seca.", "Sapato novo. Era novo.", "Bueiro entupido, claro.", "Agora sim, banho tomado."]
const FAIXAS := [-3.1, 0.0, 3.1]
const ARQ := "user://perseguicao3d.cfg"

## Para o boletim saber a qual versão voltar em "Perseguir de novo".
static var veio_daqui := false
## Modo leve: -1 decide sozinho (ligado em tela de toque e no navegador), 0 não, 1 sim.
static var escolha_leve := -1

signal terminou

var rua: Rua3D
var correndo := false
var acabou := false
var t := 0.0
var s := 12.0
var x := 0.0
var vx := 0.0
var vel := 0.0
var salto := -1.0
var dist := DIST_INICIAL
var invencivel := 0.0
var placa := ""
var lidas := 0
var leitura := 0.0
var pegas := 0
var caidas := 0
var batidas := 0
var v_x := 0.0
var v_faixa := 1
## {s, x, v, no, tipo, meia (comprimento), larg}
var obstaculos: Array = []
## {s, x, h, v, idade, no}
var fichas: Array = []
var fala := ""

var _det: Dictionary
var _vaz: Dictionary
var _apoio: OmniLight3D
var _camera: Camera3D
var _mundo: SubViewport
var _tela: CanvasLayer
var _motor: AudioStreamPlayer
var _musica: AudioStreamPlayer
var _painel: PanelContainer
var _tremor := 0.0
var _cam_x := 0.0
var _prox_obst := 2.0
var _prox_ficha := 1.0
var _prox_troca := 3.5
var _avisos: Array = []
var _sacos := {}
var _fala_t := 0.0
var _quieto := 0.0
var _punho := false
var _toque := false
var _leve := false
var _pronta := 1.0               # quanto da rua já foi montada, no modo leve
var _dedos := {}                  # dedo -> botão que ele está segurando
var _escorrega := 0.0
var _fumacas: Array = []
var _espirros: Array = []
var _acelerando := 0.0
var _v_inclina := 0.0


## No navegador a rua completa pode aparecer vazia em algumas placas de vídeo.
static func leve_sozinho() -> bool:
	return DisplayServer.is_touchscreen_available() or OS.has_feature("web")


func _ready() -> void:
	veio_daqui = true
	Jogo.ambiente(-9.0)
	Jogo.reiniciar()
	placa = Perseguicao.sortear_placa()
	_toque = DisplayServer.is_touchscreen_available()
	_leve = leve_sozinho() if escolha_leve < 0 else escolha_leve == 1
	_montar()
	_sons()
	_posicionar(0.016)
	_convidar()


func _exit_tree() -> void:
	Jogo.calar_fundo(false)


# ---------------------------------------------------------------- montagem

func _montar() -> void:
	var fundo := CanvasLayer.new()
	fundo.layer = 0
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
	amb.background_color = Color(0.045, 0.045, 0.11)
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(0.55, 0.56, 0.85)
	amb.ambient_light_energy = 0.62
	amb.fog_enabled = true
	amb.fog_light_color = Color(0.075, 0.075, 0.16)
	amb.fog_density = 0.013
	amb.fog_sky_affect = 0.0
	var ceu := WorldEnvironment.new()
	ceu.environment = amb
	_mundo.add_child(ceu)
	rua = Rua3D.new()
	rua.leve = _leve
	_mundo.add_child(rua)
	for i in 5:
		if _leve:
			_pronta = rua.preparar(COMPRIMENTO)
		rua.acompanhar(s)

	_det = Veiculos3D.moto(rua, false)
	_vaz = Veiculos3D.moto(rua, true, placa)
	_mundo.add_child(_det["no"])
	_mundo.add_child(_vaz["no"])
	for m in [_det, _vaz]:
		if _leve:  # farol desenhado no chão
			rua.placa(m["no"], Vector2(5.5, 13.0), Vector3(0, 0.04, -7.2), rua.halo(Color(1.0, 0.9, 0.7, 0.36)), Vector3(-PI / 2.0, 0, 0))
			continue
		var f := SpotLight3D.new()
		f.position = Vector3(0, 1.0, -0.9)
		f.rotation.x = -0.13
		f.spot_range = 42.0
		f.spot_angle = 30.0
		f.spot_attenuation = 0.7
		f.light_energy = 14.0
		f.light_specular = 0.2
		f.light_color = Color(1.0, 0.93, 0.76)
		m["corpo"].add_child(f)
	_fumacas = [Veiculos3D.fumaca(_det["no"], Vector3(-0.27, 0.36, 0.15)), Veiculos3D.fumaca(_det["no"], Vector3(0.27, 0.36, 0.15))]
	if _leve:
		for f in _fumacas:
			f.amount = 7
	else:
		Veiculos3D.fumaca(_vaz["no"], Vector3(0.3, 0.45, 0.15))
	for i in 3:
		_espirros.append(Veiculos3D.espirro(_mundo))
		if _leve:
			_espirros[-1].amount = 26
	_apoio = OmniLight3D.new()  # luz fraca da câmera, para as motos não sumirem
	_apoio.omni_range = 13.0
	_apoio.light_energy = 1.0
	_apoio.light_specular = 0.0
	_apoio.light_color = Color(0.75, 0.82, 1.0)
	_apoio.visible = not _leve
	_mundo.add_child(_apoio)
	_camera = Camera3D.new()
	_camera.near = 0.2
	_camera.far = 230.0
	_mundo.add_child(_camera)
	_camera.make_current()

	var chuva := CanvasLayer.new()
	chuva.layer = 2
	add_child(chuva)
	chuva.add_child(Desenho.new(_desenhar_chuva, 0.0, true))
	_tela = CanvasLayer.new()
	_tela.layer = 10
	add_child(_tela)
	_tela.add_child(Desenho.new(_desenhar_hud, 0.0, true))
	var sair := Button.new()
	sair.text = "Sair"
	sair.focus_mode = Control.FOCUS_NONE
	sair.position = Vector2(594, 6)
	sair.add_theme_font_size_override("font_size", 10)
	sair.pressed.connect(_voltar)
	_tela.add_child(sair)


## Aproveita o motor e a música já sintetizados pela versão 2D.
func _sons() -> void:
	var p := Perseguicao.new()
	p._criar_som()
	_motor = p._motor
	_musica = p._musica
	for som in [_motor, _musica]:
		p.remove_child(som)
		add_child(som)
	p.free()


# ---------------------------------------------------------------- começo e fim

func _janela(titulo: String, texto: String, botoes: Array) -> void:
	_painel = PanelContainer.new()
	_painel.custom_minimum_size = Vector2(440, 0)
	_tela.add_child(_painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_painel.add_child(v)
	for l in [[titulo, 17, Color(1.0, 0.5, 0.55)], [texto, 12, Color(0.88, 0.93, 0.95)]]:
		var r := Label.new()
		r.text = l[0]
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size = Vector2(424, 0)
		r.add_theme_font_size_override("font_size", l[1])
		r.add_theme_color_override("font_color", l[2])
		v.add_child(r)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 6)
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


func _convidar() -> void:
	var teclas := "A e D (ou setas) viram, W acelera, S freia, Espaço salta."
	if _toque:
		teclas = "Deite o celular. À esquerda, os botões viram a moto; à direita, ACELERAR (segure) e SALTAR."
	_janela("A FUGA DO VAZADOR", "Alguém saiu da Clínica Horizonte com uma mochila cheia de fichas de pacientes!\n\n• Cole atrás dele para ANOTAR A PLACA.\n• Passe por cima das fichas para recolher.\n• Desvie dos carros. Buracos e cavaletes dá para saltar.\n\n" + teclas,
		[["Ligar a moto", comecar], ["Modo leve: %s" % ("ligado" if _leve else "desligado"), _trocar_leve], ["Voltar", _voltar]])


## Recomeça a cena com ou sem o modo leve.
func _trocar_leve() -> void:
	escolha_leve = 0 if _leve else 1
	Jogo.som("blip")
	Jogo.ir("res://cenas/Perseguicao3D.tscn")


func comecar() -> void:
	while _pronta < 1.0:  # termina de montar a rua, se a pessoa foi mais rápida
		_pronta = rua.preparar(COMPRIMENTO)
	if correndo or acabou:
		return
	_painel.queue_free()
	get_viewport().gui_release_focus()
	Jogo.calar_fundo(true)
	Jogo.som("moto", -10.0)
	_motor.play()
	_musica.play()
	Jogo._aplicar_musica()
	correndo = true
	resmungar("inicio", 1.0, true)


func _voltar() -> void:
	set_process(false)
	Jogo.som("blip")
	Jogo.ir("res://cenas/Titulo.tscn")


func _terminar(perdeu: bool) -> void:
	correndo = false
	acabou = true
	_dedos.clear()
	Perseguicao.resultado = {"placa": placa, "lidas": lidas, "pegas": pegas, "caidas": caidas}
	var cf := ConfigFile.new()
	var recorde := int(cf.get_value("recorde", "fichas", 0)) if cf.load(ARQ) == OK else 0
	if pegas > recorde:
		cf.set_value("recorde", "fichas", pegas)
		cf.save(ARQ)
	Jogo.som("motor", -8.0)
	var tw := create_tween()
	tw.tween_property(_musica, "volume_db", -40.0, 1.6)
	tw.parallel().tween_property(_motor, "volume_db", -40.0, 1.6)
	await get_tree().create_timer(1.9).timeout
	_musica.stop()
	_motor.stop()
	var txt := "Ele abriu distância e sumiu na chuva." if perdeu else "Ele entrou na contramão e sumiu no túnel. Seguir seria colocar mais gente em risco."
	if lidas >= placa.length():
		txt += "\n\nMas a placa está no caderno: %s" % placa
	elif lidas > 0:
		txt += "\n\nVocê só conseguiu anotar parte da placa: %s" % (placa.left(lidas) + "?".repeat(placa.length() - lidas))
	else:
		txt += "\n\nVocê não conseguiu ler a placa. Ainda dá para registrar o que viu."
	txt += "\n\nFichas recuperadas: %d de %d%s" % [pegas, caidas, "  ·  novo recorde!" if pegas > recorde else ""]
	if caidas > pegas:
		txt += "\nAs outras %d ficaram pela rua. Dado que vaza não volta." % (caidas - pegas)
	Jogo.som("anotar")
	_janela("ELE ESCAPOU... POR ENQUANTO", txt, [
		["Ir ao escritório registrar o B.O.", func(): Jogo.ir("res://cenas/Boletim.tscn")],
		["Tentar de novo", func(): Jogo.ir("res://cenas/Perseguicao3D.tscn")], ["Voltar ao início", _voltar]])
	terminou.emit()


# ---------------------------------------------------------------- comandos

func saltar() -> void:
	if correndo and salto < 0.0:
		salto = 0.0
		Jogo.som("passo_molhado", -6.0)
		resmungar("salto", 0.5)


func _botoes() -> Dictionary:
	return {"ESQ": Rect2(8, 282, 72, 70), "DIR": Rect2(86, 282, 72, 70), "SALTAR": Rect2(548, 206, 84, 68), "ACELERAR": Rect2(548, 282, 84, 70)}


func _botao_em(p: Vector2) -> String:
	for nome in _botoes():
		if _botoes()[nome].grow(6).has_point(p):
			return nome
	return ""


func _tocar(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if not ev.pressed:
			_dedos.erase(ev.index)
			return
		var nome := _botao_em(ev.position)
		if nome != "":
			_dedos[ev.index] = nome
		if nome == "SALTAR":
			saltar()
	elif ev is InputEventScreenDrag and _dedos.get(ev.index, "") in ["ESQ", "DIR"]:
		var nome := _botao_em(ev.position)  # o dedo pode escorregar de um lado para o outro
		if nome in ["ESQ", "DIR"]:
			_dedos[ev.index] = nome


func _lado() -> float:
	var d := _dedos.values()
	return clampf(Input.get_axis("esquerda", "direita") + float("DIR" in d) - float("ESQ" in d), -1.0, 1.0)


func _acelera() -> float:
	return maxf(_tecla(KEY_W, KEY_UP), float("ACELERAR" in _dedos.values())) - _tecla(KEY_S, KEY_DOWN)


func _unhandled_input(ev: InputEvent) -> void:
	if correndo:
		_tocar(ev)
	if correndo and ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_SPACE:
		saltar()


func _tecla(a: Key, b: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0


# ---------------------------------------------------------------- regras

func _process(delta: float) -> void:
	if _pronta < 1.0:
		_pronta = rua.preparar(COMPRIMENTO)
	delta = minf(delta, 0.05)
	if correndo:
		passo(delta, _lado(), _acelera())
	elif acabou:
		dist += 26.0 * delta
		vel = move_toward(vel, 0.0, 11.0 * delta)
		s += vel * delta
	rua.acompanhar(s)
	_posicionar(delta)


## Um passo da simulação: lado de -1 a 1, acelera de -1 (freio) a 1.
func passo(dt: float, lado: float, acelera: float) -> void:
	t += dt
	var base := 19.0 + 7.0 * t / DURACAO
	vel = move_toward(vel, base - 0.6 + (5.5 if acelera > 0.0 else 7.0) * acelera, 12.0 * dt)
	s += vel * dt
	dist = maxf(DIST_MIN, dist + (base - vel) * dt)
	# numa curva a moto escapa um pouco para fora
	var curva := (rua.rumo(s + 2.0) - rua.rumo(s - 2.0)) / 4.0
	vx = lerpf(vx, lado * 6.4 - curva * vel * 7.0, 1.0 - exp(-(2.0 if _escorrega > 0.0 else 7.0) * dt))
	_escorrega -= dt
	_acelerando = acelera
	x = clampf(x + vx * dt, -LIMITE, LIMITE)
	invencivel -= dt
	if salto >= 0.0:
		salto += dt / SALTO
		if salto >= 1.0:
			salto = -1.0
			Jogo.som("passo_molhado", -8.0)
	_vazador(dt)
	_mover_obstaculos(dt)
	_mover_fichas(dt)
	_passar_nas_pocas()
	_ler_placa(dt)
	_fala_t -= dt
	_quieto -= dt
	if dist > 50.0:
		resmungar("longe", 0.02)
	elif _quieto < -4.0:
		resmungar("tempo")
	if t >= DURACAO:
		_terminar(false)
	elif dist > DIST_PERDEU:
		_terminar(true)


func altura() -> float:
	return 0.0 if salto < 0.0 else sin(PI * salto) * ALTURA


func _vazador(dt: float) -> void:
	var vs := s + dist
	v_x = move_toward(v_x, FAIXAS[v_faixa], 4.6 * dt)
	_prox_troca -= dt
	var perigo := obstaculos.any(func(o): return absf(o["x"] - FAIXAS[v_faixa]) < 1.5 and o["s"] > vs - 3.0 and o["s"] - vs < 17.0)
	if perigo or _prox_troca <= 0.0:
		var livres := [0, 1, 2].filter(func(f): return absi(f - v_faixa) == 1 and obstaculos.all(func(o): return absf(o["x"] - FAIXAS[f]) > 1.5 or o["s"] < vs - 6.0 or o["s"] - vs > 22.0))
		if not livres.is_empty():
			v_faixa = livres[randi() % livres.size()]
		_prox_troca = randf_range(2.8, 4.8)
	_prox_ficha -= dt
	if _prox_ficha <= 0.0 and t < DURACAO - 3.0:
		_prox_ficha = randf_range(1.0, 1.6)
		for i in 1 + randi() % 3:
			caidas += 1
			var no := rua.pronto("ficha", _fazer_ficha)
			_mundo.add_child(no)
			fichas.append({"s": vs - 1.4 - i * 1.6, "x": v_x, "x1": clampf(v_x + randf_range(-0.7, 0.7), -4.0, 4.0), "v": 9.0, "h": 1.5, "idade": 0.0, "giro": randf() * TAU, "no": no})


func _fazer_ficha() -> Node3D:
	var no := Node3D.new()
	rua.caixa(no, Vector3(0.42, 0.56, 0.02), Vector3.ZERO, rua.cor(Color(0.97, 0.96, 0.88), 1.0))
	rua.caixa(no, Vector3(0.13, 0.13, 0.03), Vector3(-0.11, 0.18, 0), rua.cor(Color(0.85, 0.25, 0.3), 1.0))
	for k in 3:
		rua.caixa(no, Vector3(0.3, 0.03, 0.03), Vector3(0, 0.02 - k * 0.1, 0), rua.cor(Color(0.45, 0.5, 0.6), 1.0))
	return no


func _chegada(o: Dictionary) -> float:
	return (o["s"] - s) / maxf(4.0, vel - o["v"])


func _mover_obstaculos(dt: float) -> void:
	_prox_obst -= dt
	if _prox_obst <= 0.0 and t < DURACAO - 3.0:
		_prox_obst = lerpf(1.35, 0.8, t / DURACAO) * randf_range(0.85, 1.25)
		_novo_obstaculo()
	for o in obstaculos:
		o["s"] += o["v"] * dt
		if invencivel <= 0.0 and absf(o["s"] - s) < o["meia"] + 0.9 and absf(o["x"] - x) < o["larg"] + 0.28:
			if o["v"] > 0.0 or altura() < 0.45:
				_bater(o)
	for o in obstaculos:
		if o["s"] < s - 14.0:
			o["no"].queue_free()
	obstaculos = obstaculos.filter(func(o): return o["s"] >= s - 14.0)


func _novo_obstaculo() -> void:
	var tipo: String = ["carro_seda", "carro_furgao", "taxi", "buraco", "cavalete"][randi() % 5]
	var carro := not tipo in ["buraco", "cavalete"]
	var f := randi() % 3
	var o := {"tipo": tipo, "s": maxf(s + 95.0, s + dist + 45.0), "x": FAIXAS[f], "v": randf_range(7.0, 10.0) if carro else 0.0,
		"meia": 2.15 if carro else (0.5 if tipo == "buraco" else 0.15), "larg": 0.88 if carro else (0.6 if tipo == "buraco" else 0.8)}
	# sempre sobra uma faixa livre
	var juntas := {f: true}
	for q in obstaculos:
		if absf(_chegada(q) - _chegada(o)) < 1.0:
			juntas[FAIXAS.find(q["x"])] = true
		if q["x"] == o["x"] and absf(q["s"] - o["s"]) < 17.0:
			return
	if juntas.size() > 2:
		return
	o["no"] = _fazer_obstaculo(tipo)
	_mundo.add_child(o["no"])
	obstaculos.append(o)


func _fazer_obstaculo(tipo: String) -> Node3D:
	match tipo:
		"buraco":
			return rua.pronto(tipo, func(): return Veiculos3D.buraco(rua))
		"cavalete":
			return rua.pronto(tipo, func(): return Veiculos3D.cavalete(rua))
	var v := randi() % 6
	return rua.pronto("%s%d" % [tipo, v % 3], func(): return Veiculos3D.carro(rua, tipo, v % 3))


func _bater(o: Dictionary) -> void:
	invencivel = 1.7
	batidas += 1
	vel *= 0.45
	vx = 5.0 * (signf(x - o["x"]) if x != o["x"] else 1.0)
	_tremor = 0.35
	leitura = 0.0
	resmungar("batida", 1.0, true)
	Jogo.som("erro", -2.0)
	Jogo.som("porta", 0.0)
	var perdeu := mini(2, pegas)
	pegas -= perdeu
	_avisos = [["BATEU!" + ("  -%d fichas" % perdeu if perdeu else ""), Color(1.0, 0.45, 0.4), 0.0]]


func _mover_fichas(dt: float) -> void:
	for f in fichas:
		f["idade"] += dt
		f["s"] += f["v"] * dt
		f["v"] = move_toward(f["v"], 0.0, 9.0 * dt)
		f["x"] = move_toward(f["x"], f["x1"], 1.5 * dt)
		f["h"] = move_toward(f["h"], 0.85, 0.9 * dt)
		f["giro"] += dt * 3.2
		if absf(f["s"] - s) < 1.4 and absf(f["x"] - x) < 1.05 and altura() < 1.0:
			f["pega"] = true
			pegas += 1
			Jogo.som("acerto", -9.0)
			resmungar("ficha", 0.2)
	for f in fichas:
		if f.has("pega") or f["s"] < s - 8.0:
			f["fim"] = true
			f["no"].queue_free()
	fichas = fichas.filter(func(f): return not f.has("fim"))


## Cada um espirra água uma vez por poça; o detetive ainda perde aderência.
func _passar_nas_pocas() -> void:
	for p in rua.pocas:
		if not p.has("det") and absf(p["s"] - s) < p["rz"] and absf(p["x"] - x) < p["rx"] and altura() < 0.2:
			p["det"] = true
			_escorrega = 0.55
			vel *= 0.95
			_espirrar(s, x, vel)
			Jogo.som("passo_molhado", 2.0)
			resmungar("poca", 0.45)
		if not p.has("vaz") and absf(p["s"] - s - dist) < p["rz"] and absf(p["x"] - v_x) < p["rx"]:
			p["vaz"] = true
			_espirrar(s + dist, v_x, vel)


func _espirrar(onde_s: float, onde_x: float, v: float) -> void:
	var e: CPUParticles3D = _espirros.pop_front()
	_espirros.append(e)
	var frente := -rua.quadro(onde_s).basis.z
	e.position = rua.ponto(onde_s, onde_x, 0.1)
	# parte da velocidade da moto vai junto, senão a água fica para trás da câmera
	e.direction = (Vector3.UP * 3.0 + frente * v * 0.8).normalized()
	e.spread = 14.0
	e.initial_velocity_min = v * 0.72
	e.initial_velocity_max = v * 1.05
	e.restart()


func lendo() -> bool:
	return correndo and lidas < placa.length() and dist < DIST_LER and absf(x - v_x) < 1.25 and invencivel <= 0.0


func _ler_placa(dt: float) -> void:
	if not lendo():
		leitura = maxf(0.0, leitura - dt * 0.3)
		return
	leitura += dt
	if leitura < TEMPO_LETRA:
		return
	leitura = 0.0
	lidas += 1
	Jogo.som("anotar", -4.0)
	if lidas in [2, 5]:
		resmungar("letra")
	if lidas == placa.length():
		Jogo.som("vitoria", -4.0)
		resmungar("placa", 1.0, true)
		_avisos = [["PLACA ANOTADA!  Agora, as fichas", Color(1.0, 0.88, 0.4), 0.0]]


func resmungar(motivo: String, chance := 1.0, urgente := false) -> void:
	if not urgente and (_quieto > 0.0 or randf() > chance):
		return
	if not _sacos.has(motivo) or _sacos[motivo].is_empty():
		_sacos[motivo] = (RESMUNGOS_POCA if motivo == "poca" else Perseguicao.RESMUNGOS[motivo]).duplicate()
		_sacos[motivo].shuffle()
	fala = _sacos[motivo].pop_back()
	_fala_t = 1.6 + fala.length() * 0.045
	_quieto = _fala_t + 2.5
	_punho = motivo in ["batida", "ficha", "longe", "tempo", "poca"]
	Jogo.som("tecla", -4.0)


# ---------------------------------------------------------------- imagem

func _posicionar(delta: float) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	_det["no"].transform = rua.quadro(s, x, altura())
	_det["corpo"].position.y = absf(sin(s * 1.7)) * 0.012
	# levanta o punho enquanto reclama
	Veiculos3D.posar(_det, -vx * 0.07, "punho" if correndo and _fala_t > 0.7 and _punho else "")
	_det["no"].get_node("Sombra").position.y = 0.03 - altura()
	_det["corpo"].visible = invencivel <= 0.0 or acabou or fmod(invencivel, 0.34) > 0.1
	var dx := FAIXAS[v_faixa] - v_x as float
	_vaz["no"].transform = rua.quadro(s + dist, v_x)
	_v_inclina = lerpf(_v_inclina, -clampf(dx, -1.0, 1.0) * 0.4, 1.0 - exp(-8.0 * delta))
	# olha para trás de vez em quando, se o detetive está colado
	Veiculos3D.posar(_vaz, _v_inclina, "olha" if correndo and dist < 13.0 and fmod(t, 3.4) < 1.1 else "")
	for o in obstaculos:
		o["no"].transform = rua.quadro(o["s"], o["x"])
	for f in fichas:
		f["no"].transform = rua.quadro(f["s"], f["x"], f["h"] + sin(f["giro"]) * 0.12)
		f["no"].rotate_object_local(Vector3.UP, sin(f["giro"] * 0.8) * 0.9)
	_cam_x = lerpf(_cam_x, x * 0.8, 1.0 - exp(-6.0 * delta))
	_tremor = move_toward(_tremor, 0.0, 0.9 * delta)
	var trem := Vector3(sin(agora * 71.0), sin(agora * 93.0), 0) * _tremor
	var olho := rua.ponto(s - 4.6, _cam_x, 3.15 + altura() * 0.35)
	_camera.look_at_from_position(olho + trem, rua.ponto(s + 9.0, _cam_x * 0.8 + x * 0.12, 0.75), Vector3.UP)
	_camera.rotate_object_local(Vector3.FORWARD, vx * 0.008)
	_camera.fov = lerpf(_camera.fov, 62.0 + clampf(vel - 12.0, 0.0, 20.0) * 0.9, 1.0 - exp(-4.0 * delta))
	rua.horizonte(_camera.unproject_position(_camera.global_position + (rua.ponto(s + 40.0) - rua.ponto(s)).normalized() * 100.0).y / 360.0)
	for f in _fumacas:  # mais fumaça ao acelerar
		f.color.a = lerpf(f.color.a, 1.0 if _acelerando > 0.0 or not correndo else 0.45, 1.0 - exp(-5.0 * delta))
	_apoio.position = rua.ponto(s + 1.0, _cam_x, 4.2)
	_motor.pitch_scale = clampf(0.55 + vel / 26.0, 0.5, 1.8)
	for a in _avisos:
		a[2] += delta
	_avisos = _avisos.filter(func(a): return a[2] < 1.6)


## Riscos de chuva que abrem a partir do fim da rua, mais longos com a velocidade.
func _desenhar_chuva(ci: CanvasItem) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	var foco := Vector2(320, 105)
	for i in 45 if _leve else 110:
		var fase := fposmod(agora * (0.9 + fmod(i * 0.37, 0.7)) + i * 0.618034, 1.0)
		var dir := Vector2.from_angle(i * 2.39996)
		var p := foco + dir * Vector2(1.0, 0.75) * (50.0 + 420.0 * fase * fase) + Vector2(0, 60.0 * fase)
		var c := (dir + Vector2(0, 0.55)) * (3.0 + (6.0 + vel * 0.5) * fase)
		ci.draw_line(p, p + c, Color(0.72, 0.82, 1.0, 0.1 + 0.3 * fase), 1.0)


func _texto(ci: CanvasItem, p: Vector2, txt: String, tam: int, c: Color, larg := -1.0, onde := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_string_outline(f, p, txt, onde, larg, tam, 5, Color(0.02, 0.03, 0.07, 0.95))
	ci.draw_string(f, p, txt, onde, larg, tam, c)


func _desenhar_hud(ci: CanvasItem) -> void:
	if not correndo:
		return
	var f := ThemeDB.fallback_font
	var o := Vector2(228, 6)
	ci.draw_rect(Rect2(o - Vector2(2, 2), Vector2(188, 50)), Color(0.02, 0.03, 0.07, 0.9))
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
				ci.draw_rect(Rect2(c + Vector2(3, 40), Vector2(16.0 * leitura / TEMPO_LETRA, 3)), Color(0.1, 0.65, 0.5))
	if lidas < placa.length():
		var dica := "Anotando... fique atrás dele!" if lendo() else ("Acelere para ler a placa" if dist >= DIST_LER else "Fique bem atrás dele")
		_texto(ci, o + Vector2(0, 62), dica, 11, Color(1.0, 0.9, 0.55), 184, HORIZONTAL_ALIGNMENT_CENTER)
	if lendo():
		var alvo: Vector3 = _vaz["placa"].global_position
		if not _camera.is_position_behind(alvo):
			var p := _camera.unproject_position(alvo)
			ci.draw_arc(p, 20, 0, TAU, 28, Color(1.0, 0.85, 0.4, 0.9), 1.5)
			ci.draw_arc(p, 24, -PI / 2, -PI / 2 + TAU * leitura / TEMPO_LETRA, 28, Color(0.5, 1.0, 0.8), 2.5)
	_texto(ci, Vector2(10, 20), "Fichas: %d" % pegas, 14, Color(0.75, 1.0, 0.95))
	_texto(ci, Vector2(10, 36), "Distância: %d m" % int(dist), 11, Color(1.0, 0.55, 0.5) if dist > 50.0 else Color(0.85, 0.9, 0.95))
	ci.draw_rect(Rect2(440, 14, 130, 5), Color(0.05, 0.06, 0.1, 0.85))
	ci.draw_rect(Rect2(440, 14, 130.0 * t / DURACAO, 5), Color(0.95, 0.4, 0.45))
	_texto(ci, Vector2(440, 32), "Túnel", 10, Color(0.85, 0.9, 0.95), 130, HORIZONTAL_ALIGNMENT_RIGHT)
	_velocimetro(ci, Vector2(498 if _toque else 588, 312))
	if _toque:
		_texto(ci, Vector2(10, 51), "FPS: %d" % Engine.get_frames_per_second(), 10, Color(0.75, 0.85, 0.95))
		var usados := _dedos.values()
		var b := _botoes()
		for nome in b:
			var r: Rect2 = b[nome]
			ci.draw_rect(r, Color(0.1, 0.5, 0.52, 0.75) if nome in usados else Color(0.04, 0.07, 0.11, 0.5))
			ci.draw_rect(r, Color(0.4, 0.95, 0.9, 0.8), false, 1.0)
			if nome in ["ESQ", "DIR"]:
				var l := -1.0 if nome == "ESQ" else 1.0
				var m := r.get_center()
				ci.draw_colored_polygon(PackedVector2Array([m + Vector2(l * 16, 0), m + Vector2(-l * 10, -16), m + Vector2(-l * 10, 16)]), Color.WHITE)
			else:
				_texto(ci, r.position + Vector2(0, r.size.y / 2.0 + 4), nome, 12, Color.WHITE, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
	for a in _avisos:
		_texto(ci, Vector2(0, 110 - a[2] * 8.0), a[0], 18, Color(a[1], 1.0 - maxf(0.0, a[2] - 1.1) * 2.0), 640, HORIZONTAL_ALIGNMENT_CENTER)
	if _fala_t > 0.0 and fala != "":
		var w := f.get_string_size(fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 16.0
		var cabeca := _camera.unproject_position(_det["no"].global_position + Vector3(0, 2.05, 0))
		var r := Rect2(clampf(cabeca.x - w - 24.0, 8.0, 632.0 - w), clampf(cabeca.y - 30.0, 84.0, 300.0), w, 21)
		var a := clampf(_fala_t * 4.0, 0.0, 1.0)
		ci.draw_rect(r.grow(1), Color(0.07, 0.07, 0.13, a))
		ci.draw_rect(r, Color(0.97, 0.96, 0.9, a))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(r.end.x - 16, r.end.y - 1), Vector2(r.end.x - 4, r.end.y - 1), Vector2(r.end.x + 8, r.end.y + 9)]), Color(0.97, 0.96, 0.9, a))
		ci.draw_string(f, r.position + Vector2(8, 15), fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.1, 0.1, 0.17, a))


func _velocimetro(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_circle(c, 40, Color(0.02, 0.03, 0.07, 0.6))
	ci.draw_arc(c, 38, PI * 0.75, PI * 2.25, 32, Color(0.75, 0.85, 0.95, 0.8), 1.5)
	for i in 9:
		var d := Vector2.from_angle(PI * (0.75 + 1.5 * i / 8.0))
		ci.draw_line(c + d * 32, c + d * 37, Color(1, 1, 1, 0.9) if i < 7 else Color(1.0, 0.4, 0.4), 1.5)
	var kmh := vel * 3.6
	ci.draw_line(c, c + Vector2.from_angle(PI * (0.75 + 1.5 * clampf(kmh / 160.0, 0.0, 1.0))) * 30.0, Color(1.0, 0.4, 0.45), 2.0)
	_texto(ci, c + Vector2(-30, 24), "%d" % kmh, 13, Color.WHITE, 60, HORIZONTAL_ALIGNMENT_CENTER)
	_texto(ci, c + Vector2(-30, 35), "km/h", 8, Color(0.75, 0.85, 0.95), 60, HORIZONTAL_ALIGNMENT_CENTER)
