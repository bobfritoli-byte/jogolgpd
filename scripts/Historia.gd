class_name Historia
extends Node
## Modo História em 3ª pessoa: andar pela quadra, entrar nos lugares, procurar
## objetos e juntar anotações. Aqui fica a mecânica; o enredo, os papéis e as
## conversas ficam em Fase1.gd, Fase2.gd...

const ARQ := "user://historia.cfg"
const RAIO := 0.32
const ALCANCE := 1.75
const ANDAR := 1.65
const CORRER := 3.75

signal chegou(lugar: String)

static var qual := 1              # a fase escolhida

var fase: Fase
var lugar := ""
var pos := Vector3.ZERO
var olhando := Vector3(0, 0, -1)
var giro := 0.0                   # direção da câmera
var jogando := false
var tempo := 0.0
var pontos: Array = []            # {id, pos, texto, acao, item, raio, no}
var rua: Quadra3D
var hud: Hud

var _dentro: Quadra3D
var _salas := {}
var _barreiras := {}
var _mundo: SubViewport
var _amb: Environment
var _camera: Camera3D
var boneco: Boneco3D
var _corpo: Node3D
var _tela: CanvasLayer
var _painel: PanelContainer
var _chuva: CanvasLayer
var _olho := Vector3.ZERO
var _alvo := Vector3.ZERO
var _ritmo := 0.0
var _gente := {}                  # id do ponto -> boneco
var _toque := false
var _leve := false
var _dedo_anda := -1
var _dedo_olha := -1
var _centro := Vector2.ZERO
var _manche := Vector2.ZERO
var _passeio: Array = []          # pedestres: {no, pasta, x, s, de, ate, dir}
var _capuz := {}
var _bar := {}                    # nome na conversa -> boneco sentado no bar
var roda := {}                    # nome na conversa -> boneco, quando há mais de um por perto
var _garcom: Boneco3D
var _bichos := {}                 # {no, fig, v, casa, medo}
var _guia: MeshInstance3D         # a guia do cachorro que passeia
var _brilhos := {}
var apresenta := false             # o detetive apresenta alguém: a câmera mostra a pessoa
var _foco: Boneco3D               # com quem ele está conversando
var _quem_fala := ""
var _soltos: Array = []           # bola e latinha: {no, raio, v}
var _ocupado := false
var _moto: Moto3D                 # a dele, estacionada
var pilotagem: Pilotagem          # enquanto ele está na moto
var _andando_so := false          # indo sozinho até alguém
var clareza := 100.0              # poder de análise: gasta errando, volta pensando
var grafo: Array = []             # provas já ligadas na cabeça dele
var _fixa: Array = []             # câmera parada: [olho, alvo]
var _alma: Boneco3D
var _pingou := true
var _vilao := {}                  # {no, fig}: quem veio brigar
var _duelo := {}                  # {lado, resposta, falta, feitos}: a investida da vez
var _tremor := 0.0
var _ideia: Nuvem                 # pensamento solto, enquanto ele anda
var _ideia_falta := 0.0


class HudHistoria extends Hud:
	func _toque() -> void:
		pass  # aqui se anda com o manche


func _ready() -> void:
	Jogo.reiniciar()
	Jogo.ambiente(-16.0)
	Jogo.trilha("ultima_ficha")
	_toque = DisplayServer.is_touchscreen_available()
	_leve = Perseguicao3D.leve_sozinho() if Perseguicao3D.escolha_leve < 0 else Perseguicao3D.escolha_leve == 1
	fase = [Fase1, Fase2, Fase3, Fase4, Fase5, Fase6][qual - 1].new()
	fase.h = self
	_montar()
	hud.visible = false
	_colocar("rua", fase.inicio[0], fase.inicio[1])
	_convidar()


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
	_amb = Environment.new()
	_amb.background_mode = Environment.BG_COLOR
	_amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_amb.ambient_light_color = fase.luz_geral[0]
	_amb.ambient_light_energy = fase.luz_geral[1]
	_amb.fog_light_color = fase.ceu[1]
	_amb.fog_density = fase.ceu[2]
	_amb.fog_sky_affect = 0.0
	var ceu := WorldEnvironment.new()
	ceu.environment = _amb
	_mundo.add_child(ceu)

	rua = fase.criar_rua()
	rua.leve = _leve or rua.leve  # o calçadão é sempre montado do jeito leve
	_mundo.add_child(rua)
	rua.construir()
	_barreiras["rua"] = rua.barreiras
	fase.enfeitar()
	if not fase.moto_em.is_empty():
		var m := Moto3D.criar(rua, Color(0.16, 0.36, 0.32))
		rua.add_child(m)
		m.position = fase.moto_em[0]
		m.rotation = Vector3(0, atan2(-fase.moto_em[1].x, -fase.moto_em[1].z), 0)
		m.inclinar(0.13, 0.0, 0.25)  # no descanso
		_moto = m
	_dentro = fase.criar_rua()
	_dentro.leve = true  # nos interiores a luz é toda pintada
	_mundo.add_child(_dentro)
	for s in fase.salas:
		_barreiras[s] = []
		_salas[s] = _dentro.call(s, _barreiras[s])
		_salas[s].visible = false

	_corpo = Node3D.new()
	_mundo.add_child(_corpo)
	boneco = Boneco3D.criar("detetive")
	boneco.pisou.connect(func(): Jogo.passo(_piso(pos), 1.0 if _ritmo > 2.5 else -2.5))
	_corpo.add_child(boneco)
	rua.sombra(_corpo, 1.1)
	_camera = Camera3D.new()
	_camera.near = 0.1
	_camera.far = fase.longe
	_camera.fov = 58.0
	_mundo.add_child(_camera)
	_camera.make_current()

	_chuva = CanvasLayer.new()
	_chuva.layer = 2
	add_child(_chuva)
	_chuva.add_child(Desenho.new(_desenhar_chuva, 0.0, true))
	_tela = CanvasLayer.new()
	_tela.layer = 9
	add_child(_tela)
	_tela.add_child(Desenho.new(_desenhar_tela, 0.0, true))
	_ideia = Nuvem.new()
	_ideia.visible = false
	_tela.add_child(_ideia)
	hud = HudHistoria.new()
	add_child(hud)
	var sair := Button.new()
	sair.text = "Sair"
	sair.focus_mode = Control.FOCUS_NONE
	sair.add_theme_font_size_override("font_size", 10)
	sair.position = Vector2(594, 34)
	sair.pressed.connect(func():
		if Jogo.pode_agir():
			_salvar()
			Jogo.ir("res://cenas/Titulo.tscn"))
	hud.add_child(sair)
	var som := Jogo.botao_musica()
	som.position = Vector2(550, 60)
	som.size = Vector2(84, 0)
	hud.add_child(som)


## Em que se pisa: muda o som do passo.
func _piso(p: Vector3) -> String:
	if lugar != "rua":
		return fase.pisos[lugar]
	for q in rua.pocas:
		if absf(-p.z - q["s"]) < q["rz"] and absf(p.x - q["x"]) < q["rx"]:
			return "poca"
	return "calcada" if rua.altura(p) > 0.0 else "asfalto"


func _boneco(pai: Node3D, quem: String) -> Boneco3D:
	var b := Boneco3D.criar(quem)
	pai.add_child(b)
	# os passos dos outros também se ouvem, mais baixos conforme a distância
	b.pisou.connect(func():
		var d := b.global_position.distance_to(pos)
		if lugar == "rua" and d < 14.0:
			Jogo.passo(_piso(b.global_position), -8.0 - d * 1.5))
	return b


func _enfeitar_rua() -> void:
	_barreiras["rua"].append(Rect2(3.7, -87.6, 1.3, 1.2))
	var banco := rua.figura(rua, rua.lisa("historia/banco"), Vector3(7.15, 0.16, -107.0))
	banco.rotation.y = -PI / 2.0
	_barreiras["rua"].append(Rect2(6.7, -108.1, 0.9, 2.2))
	rua.figura(rua, rua.lisa("historia/lixeira"), Vector3(5.4, 0.16, -114.0), true)
	for o in [[true, 0.12, Vector3(-3.0, 0.12, -92.5)], [false, 0.05, Vector3(4.9, 0.21, -111.8)]]:
		var no := Node3D.new()
		no.position = o[2]
		rua.add_child(no)
		if o[0]:
			rua.bola(no, 0.12, Vector3.ZERO, rua.cor(Color(0.93, 0.93, 0.9), 0.8))
			for g in 6:  # gomos pretos
				rua.bola(no, 0.05, Vector3([1, -1, 0, 0, 0, 0][g], [0, 0, 1, -1, 0, 0][g], [0, 0, 0, 0, 1, -1][g]) * 0.078, rua.cor(Color(0.08, 0.08, 0.1), 1.0))
		else:
			rua.cilindro(no, 0.045, 0.13, Vector3.ZERO, rua.cor(Color(0.85, 0.15, 0.15), 0.9), Vector3(0, 0, PI / 2.0))
			rua.cilindro(no, 0.04, 0.134, Vector3.ZERO, rua.cor(Color(0.8, 0.82, 0.86), 0.9), Vector3(0, 0, PI / 2.0))
		_soltos.append({"no": no, "raio": o[1], "bola": o[0], "v": Vector3.ZERO})
	_povoar()
	for p in [["pedestre_a", -6.0, 96.0, 86.0, 102.5, 1.0], ["pedestre_b", 6.2, 142.0, 121.0, 151.0, -1.0], ["pedestre_c", 6.15, 99.0, 96.5, 105.0, 1.0], ["pedestre_d", -5.72, 144.5, 135.5, 148.5, -1.0]]:
		var no := Node3D.new()
		rua.add_child(no)
		rua.sombra(no, 0.9)
		_passeio.append({"no": no, "fig": _boneco(no, p[0]), "x": p[1], "s": p[2], "de": p[3], "ate": p[4], "dir": p[5]})


## Gente no bar, garçom, cachorros e gatos.
func _povoar() -> void:
	for g in [["Seu Nestor", "nestor", 0, 1.0, ["papo", "rindo", "bebendo", "sentado_fala"]], ["Beto", "beto", 0, -1.0, ["papo", "bebendo", "rindo"]], ["Ivone", "ivone", 1, 1.0, ["papo", "sentado", "rindo"]], ["Carla", "carla", 1, -1.0, ["bebendo", "papo", "sentado"]]]:
		var b := _boneco(rua, g[1])
		b.position = Vector3(-6.6, 0.12, -Quadra3D.MESAS[g[2]] - g[3] * 0.7)
		b.sentado = true
		b.rotina = g[4]
		b.encarar(Vector3(0, 0, g[3]))
		b.mover(0.0, 0.0)
		if "bebendo" in g[4]:
			b.dar_copo()
		_bar[g[0]] = b
	_garcom = _boneco(rua, "garcom")
	_garcom.position = Vector3(-7.2, 0.16, -110.0)
	_garcom.encarar(Vector3(1, 0, 0.1))
	for b in [["caramelo", Vector3(-5.6, 0.16, -109.6), Vector3(-1, 0, 0.4)], ["malhado", Vector3(-5.4, 0.16, -143.0), Vector3(0, 0, 1)], ["gato_preto", Vector3(-6.55, 0.16, -148.7), Vector3(0.7, 0, 0.7)], ["gato_laranja", Vector3(-6.62, 0.89, -113.72), Vector3(0.8, 0, 0.5)]]:
		var no := Node3D.new()
		no.position = b[1]
		rua.add_child(no)
		rua.sombra(no, 0.5)
		var f := Bicho3D.criar(b[0])
		no.add_child(f)
		f.encarar(b[2])
		_bichos[b[0]] = {"no": no, "fig": f, "v": 0.0, "casa": b[1], "medo": 0.0}
	_guia = rua.caixa(rua, Vector3(0.012, 0.012, 1.0), Vector3.ZERO, rua.cor(Color(0.8, 0.2, 0.2), 0.6))


## O caramelo: depois do primeiro carinho, anda ao lado do detetive.
func _mover_caramelo(dt: float) -> void:
	var c: Dictionary = _bichos["caramelo"]
	var no: Node3D = c["no"]
	# anda do lado, não na frente da câmera
	var lado := olhando.rotated(Vector3.UP, -PI / 2.0) * 0.95 - olhando * 0.15 if fase.caramelo else Vector3.ZERO
	var falta := pos + lado - no.position
	falta.y = 0.0
	var longe := falta.length()
	var quer := 0.0
	if fase.caramelo:
		if longe > (0.25 if c["v"] > 0.1 else 0.9):
			quer = clampf(longe * 1.9, 0.5, 4.6)
		c["fig"].cheirando = fmod(tempo_real(), 13.0) > 9.0
	else:
		c["fig"].cheirando = longe > 3.0
	c["v"] = move_toward(c["v"], quer, 6.0 * dt)
	if c["v"] > 0.05:
		var antes := no.position
		var p := _desviar(no.position + falta.normalized() * c["v"] * dt)
		no.position = Vector3(p.x, move_toward(no.position.y, rua.altura(p), 1.2 * dt), p.z)
		if longe > 14.0:  # ficou preso: aparece mais perto, fora da vista
			no.position = pos + Vector3(0, 0, 4.0).rotated(Vector3.UP, giro)
		c["fig"].mover(dt, Vector2(p.x - antes.x, p.z - antes.z).length() / maxf(dt, 0.0001), falta)
	else:
		c["fig"].mover(dt, 0.0, pos - no.position if fase.caramelo or longe < 3.0 else Vector3.ZERO, longe)


func _mover_bichos(dt: float) -> void:
	_mover_caramelo(dt)
	# o malhado vai na guia, à frente da dona
	var dona: Dictionary = _passeio[3]
	var m: Dictionary = _bichos["malhado"]
	var alvo: Vector3 = dona["no"].position + Vector3(0.42, 0, -dona["dir"] * 0.95)
	var anda: Vector3 = alvo - m["no"].position
	anda.y = 0.0
	var vel := clampf(anda.length() * 4.0, 0.0, 3.0)
	if anda.length() > 0.03:
		m["no"].position += anda.normalized() * minf(anda.length(), vel * dt)
	m["fig"].mover(dt, vel if anda.length() > 0.05 else 0.0, anda if anda.length() > 0.15 else Vector3.ZERO, m["no"].position.distance_to(pos))
	var mao: Vector3 = dona["no"].position + Vector3(0.24, 0.86, -dona["dir"] * 0.12)
	var coleira: Vector3 = m["no"].position + Vector3(0, 0.42, 0) - m["fig"].global_basis.z * 0.2
	_guia.look_at_from_position((mao + coleira) / 2.0, coleira, Vector3.UP)
	_guia.scale = Vector3(1, 1, mao.distance_to(coleira))
	# o gato preto foge de quem chega correndo e volta para a porta da tenda
	var g: Dictionary = _bichos["gato_preto"]
	var gn: Node3D = g["no"]
	var dg := gn.position - pos
	dg.y = 0.0
	if dg.length() < 3.0 and _ritmo > 2.4 and g["medo"] <= 0.0:
		g["medo"] = 6.0
		Jogo.som("miado", -6.0)
	g["medo"] = maxf(0.0, g["medo"] - dt)
	var ate: Vector3 = Vector3(-7.4, 0.16, -153.2) if g["medo"] > 0.0 else g["casa"]
	var vai := ate - gn.position
	vai.y = 0.0
	var vg := 0.0
	if vai.length() > 0.08:
		vg = 2.6 if g["medo"] > 0.0 else 0.6
		gn.position += vai.normalized() * minf(vai.length(), vg * dt)
	g["fig"].mover(dt, vg, vai if vg > 0.0 else (-dg if dg.length() < 5.0 else Vector3.ZERO), dg.length())
	var l: Dictionary = _bichos["gato_laranja"]
	l["fig"].mover(dt, 0.0, Vector3.ZERO, l["no"].position.distance_to(pos))
	_ver_bichos()


func _ver_bichos() -> void:
	for b in _bichos.values():
		b["no"].visible = absf(b["no"].position.z - pos.z) < (20.0 if _leve else 36.0)
		if Engine.get_process_frames() % 6 == 0 and b["no"].visible:
			b["fig"].iluminar(rua.fontes)


func _mover_bar(dt: float, quem: String) -> void:
	var longe := absf(pos.z + 111.0)
	var ve := longe < (24.0 if _leve else 40.0)
	for nome in _bar:
		var b: Boneco3D = _bar[nome]
		b.visible = ve
		if ve:
			b.falando = quem == nome and Jogo.dialogo._digitando
			b.alvo_olhar = pos + Vector3(0, 1.6 + _altura(), 0) if quem != "" and _foco in _bar.values() else Vector3.INF
			b.iluminar(rua.fontes, dt)
			b.mover_de_longe(dt, 0.0, Vector3.ZERO, b.position.distance_to(pos))
	_garcom.visible = ve
	if ve:
		_garcom.iluminar(rua.fontes, dt)
		_garcom.mover_de_longe(dt, 0.0, Vector3.ZERO, _garcom.position.distance_to(pos))


func _exit_tree() -> void:
	Jogo.trilha("fundo")


# ---------------------------------------------------------------- começo

func _convidar() -> void:
	var guardado := ConfigFile.new()
	var tem := guardado.load(ARQ) == OK and int(guardado.get_value(_secao(), "etapa", 0)) in range(1, fase.fim)
	var teclas := "Andar: WASD ou setas · Correr: segure Shift · Olhar em volta: arraste o mouse · Investigar: E · Caderno: Tab · Música: M"
	if _toque:
		teclas = "Deite o celular. Polegar esquerdo: um pouco anda, até o fim corre. Arraste do lado direito para olhar em volta e toque em INVESTIGAR."
	var botoes := [["Continuar", comecar.bind(guardado)], ["Começar do início", comecar]] if tem else [["Começar", comecar]]
	for n in range(1, 7):
		if n != fase.numero:
			botoes.append(["Fase %d" % n, trocar_fase.bind(n)])
	botoes += [["Modo leve: %s" % ("ligado" if _leve else "desligado"), func():
		Perseguicao3D.escolha_leve = 0 if _leve else 1
		Jogo.som("blip")
		Jogo.ir("res://cenas/Historia.tscn")], ["Voltar", func():
		Jogo.som("blip")
		Jogo.ir("res://cenas/Titulo.tscn")]]
	janela(fase.titulo, fase.convite + "\n\n" + teclas, botoes)


func _secao() -> String:
	return "fase%d" % fase.numero


func trocar_fase(n: int) -> void:
	qual = n
	Jogo.som("blip")
	Jogo.ir("res://cenas/Historia.tscn")


func janela(titulo: String, texto: String, botoes: Array, tam := 12) -> void:
	_painel = PanelContainer.new()
	_painel.custom_minimum_size = Vector2(470, 0)
	var camada := CanvasLayer.new()
	camada.layer = 16
	add_child(camada)
	camada.add_child(_painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	_painel.add_child(v)
	for l in [[titulo, 16, Color(1.0, 0.5, 0.55)], [texto, tam, Color(0.88, 0.93, 0.95)]]:
		var r := Label.new()
		r.text = l[0]
		r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		r.custom_minimum_size = Vector2(454, 0)
		r.add_theme_font_size_override("font_size", l[1])
		r.add_theme_color_override("font_color", l[2])
		v.add_child(r)
	var linha := HFlowContainer.new()  # com muitos botões, vai para a linha de baixo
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


func fechar_janela() -> void:
	if is_instance_valid(_painel):
		_painel.get_parent().queue_free()
	_painel = null


func comecar(guardado: ConfigFile = null) -> void:
	if jogando:
		return
	fechar_janela()
	get_viewport().gui_release_focus()
	hud.visible = true
	jogando = true
	if Jogo.musica_ligada:
		Jogo.aviso("Tocando agora: A Última Ficha", Color(1.0, 0.82, 0.4))
	if guardado:
		var ler := func(chave: String, senao): return guardado.get_value(_secao(), chave, senao)
		fase.etapa = ler.call("etapa", 0)
		fase.pistas = ler.call("pistas", [])
		tempo = ler.call("tempo", 0.0)
		Jogo.caderno = ler.call("caderno", [])
		Jogo.caderno_mudou.emit()
		clareza = ler.call("clareza", 100.0)
		grafo = ler.call("grafo", [])
		fase.recuperar(ler)
		entrar(ler.call("lugar", "rua"), true)
	else:
		_ao_chegar()
		fase.abertura()


func _salvar() -> void:
	if not jogando:
		return
	var cf := ConfigFile.new()
	cf.load(ARQ)  # o que já há das outras fases continua lá
	var tudo := fase.guardar().merged({"etapa": fase.etapa, "pistas": fase.pistas, "tempo": tempo, "caderno": Jogo.caderno, "lugar": lugar, "clareza": clareza, "grafo": grafo})
	for c in tudo:
		cf.set_value(_secao(), c, tudo[c])
	cf.save(ARQ)


# ---------------------------------------------------------------- lugares

func entrar(novo: String, direto := false) -> void:
	if _ocupado:
		return
	_ocupado = true
	Jogo.bloquear()
	var antes := lugar
	_salvar()  # antes da parte pesada: se o navegador cair, continua daqui
	if not direto:
		Jogo.som("porta")
		await create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.3).finished
	if novo == "rua":
		var porta: Vector3 = rua.portas.get(fase.portas.get(antes, ""), fase.inicio[0])
		var fora := Vector3(-signf(porta.x), 0, 0)
		# sai já virado para o outro lado da quadra
		_colocar("rua", Vector3(porta.x, 0, porta.z) + fora * 0.9, Vector3(0, 0, -1 if antes == "casa" else 1))
	else:
		_colocar(novo, fase.entradas.get(novo + "<" + antes, fase.entradas[novo]), Vector3(0.3, 0, 1))
	_ao_chegar()
	if not direto:
		await create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.35).finished
	Jogo.liberar()
	_ocupado = false
	_salvar()
	chegou.emit(novo)
	fase.entrou(novo)


func _colocar(novo: String, onde: Vector3, olha: Vector3) -> void:
	lugar = novo
	pos = onde
	olhando = olha.normalized()
	giro = atan2(-olhando.x, -olhando.z) if novo == "rua" else 0.0
	rua.visible = novo == "rua"
	for s in _salas:
		_salas[s].visible = s == novo
	_chuva.visible = novo == "rua" and fase.chove
	# dentro de casa a música fica lá fora, mais baixa
	# e na tenda toca a da Zaíra, no radinho dela
	var qual_trilha := fase.trilha_de(novo)
	Jogo.trilha(qual_trilha, 0.0 if novo == "rua" or qual_trilha != "ultima_ficha" else 8.0)
	_amb.fog_enabled = novo == "rua"
	_amb.background_color = fase.ceu[0] if novo == "rua" else Color(0.03, 0.025, 0.04)
	Jogo.ambiente(fase.som_da_rua if novo == "rua" else fase.som_da_rua - 10.0)
	_ritmo = 0.0
	_corpo.position = Vector3(pos.x, _altura(), pos.z)
	if novo == "rua" and fase and fase.caramelo:  # ele esperou na porta
		_bichos["caramelo"]["no"].position = Vector3(pos.x, _altura(), pos.z) + olhando.rotated(Vector3.UP, -PI / 2.0) * 0.95
	boneco.encarar(olhando)
	boneco.mover(0.0, 0.0)
	boneco.ambiente(fase.ambiente_de(novo))
	boneco.iluminar(_fontes(), 0.0)
	_camera_para(1.0)


func _ao_chegar() -> void:
	refazer_pontos()
	hud.objetivo(fase.objetivo())


## Monta de novo a lista do que dá para fazer neste lugar.
func refazer_pontos() -> void:
	for p in pontos:
		if p.get("no") != null:
			p["no"].queue_free()
	for b in _brilhos.values():
		b.queue_free()
	_brilhos.clear()
	_gente.clear()
	pontos = fase.pontos(lugar)
	if lugar == "rua" and not fase.moto_em.is_empty():
		pontos.append({"id": "moto", "pos": fase.moto_em[0], "texto": "Subir na moto", "acao": _passear, "alto": 1.25, "raio": 1.5, "peso": 0.35})
	var pai: Node3D = rua if lugar == "rua" else _salas[lugar]
	for p in pontos:
		p["no"] = null
		if p.has("boneco"):
			var b := _boneco(pai, p["boneco"])
			b.position = p["pos"]
			b.sentado = p.get("sentado", false)
			b.rotina = p.get("rotina", [])
			if p.get("fone", false):
				b.dar_fone()
			b.encarar(p.get("vira", Vector3(0, 0, 1)))
			b.ambiente(fase.ambiente_de(lugar))
			if p.has("pose"):
				b.posar(p["pose"][0], p["pose"][1])
			b.mover(0.0, 0.0)
			b.iluminar(_fontes(), 0.0)
			p["no"] = b
			_gente[p["id"]] = b
		elif p.has("img"):
			p["no"] = rua.figura(pai, rua.lisa("historia/" + p["img"]), p["pos"], true)
		if p.get("item", false) and not fase.pistas.has(p["id"]):
			_brilhos[p["id"]] = rua.placa(pai, Vector2(0.9, 0.9), p["pos"] + Vector3(0, 0.2, 0.1), rua._virado(Color(1.0, 0.85, 0.4, 0.75)))


func ponto_perto() -> Dictionary:
	var melhor := {}
	var nota := INF
	for p in pontos:
		var d := Vector2(p["pos"].x - pos.x, p["pos"].z - pos.z).length()
		if d < p.get("raio", ALCANCE):
			d += p.get("peso", 0.0)
			d -= 0.5 if p.get("item", false) and not fase.pistas.has(p["id"]) else 0.0
			if d < nota:
				nota = d
				melhor = p
	return melhor


func agir() -> void:
	if not jogando or _ocupado or not Jogo.pode_agir():
		return
	var p := ponto_perto()
	if p.is_empty():
		return
	_soltar_dedos()
	if p.has("ao_lado"):  # não fica na frente de quem está falando
		await _ir_ate(p["ao_lado"])
	var dir: Vector3 = p["pos"] - pos
	dir.y = 0.0
	if dir.length() > 0.05:
		olhando = dir.normalized()
	_foco = p.get("foco", _gente.get(p["id"]))
	await p["acao"].call()
	_foco = null
	if is_inside_tree() and lugar != "" and not _ocupado:
		_ao_chegar()
		_salvar()


## Dá os passos que faltam até um ponto, antes de uma conversa.
func _ir_ate(onde: Vector3) -> void:
	_ocupado = true
	_andando_so = true
	Jogo.bloquear()
	for i in 90:
		var falta := onde - pos
		falta.y = 0.0
		if falta.length() < 0.08 or not is_inside_tree():
			break
		var dt := minf(get_process_delta_time(), 0.05)
		olhando = falta.normalized()
		var antes := pos
		pos = _desviar(pos + olhando * minf(ANDAR * dt, falta.length()))
		boneco.mover(dt, pos.distance_to(antes) / maxf(dt, 0.0001), olhando)
		_corpo.position = Vector3(pos.x, _altura(), pos.z)
		await get_tree().process_frame
	pos = onde
	_corpo.position = Vector3(pos.x, _altura(), pos.z)
	Jogo.liberar()
	_andando_so = false
	_ocupado = false


## Se abaixa (ou estende a mão) e abre o papel. Devolve quando a pessoa fecha.
func examinar(id: String) -> void:
	var ja: bool = fase.pistas.has(id)
	if not ja:
		Jogo.bloquear()
		_ocupado = true
		var alto: float = pontos.filter(func(p): return p["id"] == id)[0]["pos"].y
		# no chão ele se agacha; na mesa, estende a mão
		if alto < 0.5:
			await boneco.gesto("agachar", 2.3, 0.04, 0.9)
		else:
			await boneco.gesto("pegar", 2.4, 0.12, 0.5)
		_ocupado = false
		Jogo.liberar()
	var doc := Documento.new()
	doc.clareza = clareza
	doc.gastou.connect(func(quanto): clareza = maxf(0.0, clareza - quanto))
	add_child(doc)
	doc.abrir(fase.papeis[id], ja)
	await doc.fechado
	if not ja:
		_recompor()
		achou(id, fase.papeis[id]["nota"][0], fase.papeis[id]["nota"][1])


## Levanta ou recolhe a mão, sem prender quem já quer sair andando.
func _recompor() -> void:
	if boneco._gesto == "agachar":
		_ocupado = true
		await boneco.gesto("levantar", 2.2, 0.1, 0.72)
		_ocupado = false
	boneco.soltar()
	if jogando and is_inside_tree() and Jogo.pode_agir():  # passou as falas antes de ele ficar de pé
		_ao_chegar()


func achou(id: String, titulo: String, texto: String) -> void:
	if fase.pistas.has(id):
		return
	fase.pistas.append(id)
	Jogo.anotar(id, titulo, texto)


## Senta (na almofada ou no banco da praça), fecha os olhos e monta o grafo das provas. Descansa: a
## clareza volta inteira. Devolve se o caminho do dado ficou completo.
func pensar() -> bool:
	_ocupado = true
	Jogo.bloquear()
	await create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.35).finished
	var onde := fase.pensar_em
	pos = onde["pos"]
	olhando = onde["olha"]
	_corpo.position = Vector3(pos.x, _altura(), pos.z)
	hud.visible = false
	boneco.pensando = true
	boneco.encarar(olhando)
	boneco.mover(0.0, 0.0)
	_fixa = onde["fixa"]
	_camera_para(1.0)
	await create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.5).finished
	await create_tween().tween_method(boneco.fechar_olhos, 0.0, 1.0, 0.8).finished
	var completo := false
	var tem := fase.pistas.any(func(p): return fase.quadro["ligacoes"].has(p))
	if tem:
		var m := Mente.new()
		add_child(m)
		m.abrir(fase.pistas, grafo, func(i): return rua.lisa("historia/" + i), fase.quadro)
		await m.fechou
		grafo = m.feitas.duplicate()
		completo = m.completo
	else:
		Jogo.liberar()
		await Jogo.dialogo.falar([["Detetive", "Ainda não tenho prova nenhuma para pensar. Só saudade."]])
		Jogo.bloquear()
	if clareza < 100.0:
		Jogo.aviso("Clareza recuperada", Color(0.8, 0.65, 1.0))
	clareza = 100.0
	return completo


## Ela aparece atrás dele, enquanto os olhos estão fechados.
func aparicao(sim: bool) -> void:
	if sim:
		_alma = Boneco3D.criar("zaira")
		(rua if lugar == "rua" else _salas[lugar]).add_child(_alma)
		_alma.position = fase.pensar_em["alma"]
		_alma.encarar(fase.pensar_em["alma_olha"])
		_alma.assombrar(0.0)
		_alma.mover(0.0, 0.0)
		_gente["alma"] = _alma
		Jogo.som("sino", -6.0)
		Jogo.volume_trilha(9.0, 1.5)  # a música recua para ela falar
		await create_tween().tween_method(_alma.assombrar, 0.0, 0.85, 1.8).finished
	elif is_instance_valid(_alma):
		await create_tween().tween_method(_alma.assombrar, 0.85, 0.0, 1.2).finished
		Jogo.volume_trilha(0.0, 1.5)
		_gente.erase("alma")
		_alma.queue_free()


## Abre os olhos e fica de pé ao lado da almofada.
func acordar() -> void:
	await create_tween().tween_method(boneco.fechar_olhos, 1.0, 0.0, 0.3).finished
	await create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.3).finished
	_fixa = []
	boneco.pensando = false
	hud.visible = true
	_colocar(lugar, fase.pensar_em["volta"], fase.pensar_em["virado"])
	await create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.35).finished
	Jogo.liberar()
	_ocupado = false


## Sobe na moto e sai para a cidade aberta. Devolve como a viagem terminou.
func pilotar(missao: Dictionary) -> String:
	_ocupado = true
	Jogo.bloquear()
	_soltar_dedos()
	_salvar()
	await create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.4).finished
	_palco(false)
	pilotagem = Pilotagem.new()
	pilotagem.missao = missao
	add_child(pilotagem)
	var como: String = await pilotagem.acabou
	if como.begins_with("fase:") and int(como.trim_prefix("fase:")) != fase.numero:
		pilotagem = null
		trocar_fase(int(como.trim_prefix("fase:")))
		return como
	pilotagem.queue_free()
	pilotagem = null
	_palco(true)
	_camera_para(1.0)
	create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.4)
	Jogo.liberar()
	_ocupado = false
	return como


## Recolhe ou devolve o mundo a pé, enquanto a moto usa a tela.
func _palco(sim: bool) -> void:
	_mundo.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE if sim else SubViewport.UPDATE_DISABLED
	(_mundo.get_parent() as Control).visible = sim
	_tela.visible = sim
	hud.visible = sim
	_chuva.visible = sim and lugar == "rua" and fase.chove
	set_process(sim)


func _passear() -> void:
	await Jogo.dialogo.falar([["Detetive", fase.frase_da_moto]])
	await pilotar({"tipo": "livre", "titulo": "PASSEIO LIVRE", "texto": "A cidade inteira, no fim da tarde. Cada círculo de luz é um lugar da história: pare dentro dele e desça da moto para continuar de lá.\n\nTem rampa nas praças. O detetive nega que saiba disso.", "inicio": Cidade3D.saida_de(fase.numero)})


## Mostra uma imagem grande enquanto as falas correm embaixo.
func com_imagem(img: String, falas: Array) -> void:
	var c := CanvasLayer.new()
	c.layer = 14
	add_child(c)
	var veu := ColorRect.new()
	veu.color = Color(0.03, 0.02, 0.03, 0.8)
	veu.size = Vector2(640, 360)
	c.add_child(veu)
	var q := TextureRect.new()
	q.texture = rua.lisa("historia/" + img)
	q.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	q.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	q.size = Vector2(288, 216)
	q.position = Vector2(176, 22)
	c.add_child(q)
	await Jogo.dialogo.falar(falas)
	c.queue_free()


## O sujeito de capuz vigia a rua e foge quando o detetive chega perto.
func por_capuz(s: float, x: float) -> void:
	if not _capuz.is_empty():
		return
	var no := Node3D.new()
	rua.add_child(no)
	rua.sombra(no, 0.9)
	_capuz = {"no": no, "fig": _boneco(no, "capuz"), "x": x, "s": s, "foge": false, "v": 0.0}
	no.position = Vector3(x, 0.02, -s)


# ---------------------------------------------------------------- briga

func por_vilao(quem: String, onde: Vector3, olha: Vector3) -> void:
	var no := Node3D.new()
	rua.add_child(no)
	rua.sombra(no, 0.9)
	var fig := _boneco(no, quem)
	fig.dar_taco()
	fig.ambiente(fase.ambiente_de("rua"))
	fig.encarar(olha)
	no.position = Vector3(onde.x, rua.altura(onde), onde.z)
	_vilao = {"no": no, "fig": fig}


func sumir_vilao() -> void:
	if _vilao.is_empty():
		return
	Jogo.bloquear()
	await create_tween().tween_property(Jogo._fade, "color:a", 1.0, 0.35).finished
	_vilao["no"].queue_free()
	_vilao = {}
	await create_tween().tween_property(Jogo._fade, "color:a", 0.0, 0.35).finished
	Jogo.liberar()


## Plano fixo para uma cena: de onde se olha e para onde. Sem nada, volta ao normal.
func plano(olho := Vector3.INF, alvo := Vector3.INF) -> void:
	_fixa = [] if olho == Vector3.INF else [olho, alvo]


## Muda o detetive de lugar na mesma rua, sem cortar a conversa.
func _colocar_perto(onde: Vector3, olha: Vector3) -> void:
	pos = onde
	olhando = olha.normalized()
	giro = atan2(-olhando.x, -olhando.z)
	_corpo.position = Vector3(pos.x, _altura(), pos.z)
	boneco.soltar()
	boneco.encarar(olhando)


## Ele corre de taco na mão e o detetive desvia para o lado da seta. Levou uma,
## perde clareza e tenta de novo: ninguém fica preso aqui. Devolve quantas levou.
func duelo(centro: Vector3, vezes := 3) -> int:
	_ocupado = true
	_andando_so = true
	Jogo.bloquear()
	hud.visible = false
	var no: Node3D = _vilao["no"]
	var fig: Boneco3D = _vilao["fig"]
	var vem := 1.0  # de que ponta da rua ele vem
	var feitos := 0
	var tomou := 0
	while feitos < vezes and is_inside_tree():
		pos = centro
		olhando = Vector3(0, 0, -vem)
		boneco.soltar()
		boneco.encarar(olhando)
		_corpo.position = Vector3(pos.x, _altura(), pos.z)
		var direita := Vector3(vem, 0, 0)
		_fixa = [centro - olhando * 3.3 + Vector3(0, 2.35, 0) + direita * 1.75, centro + olhando * 3.4 + Vector3(0, 0.95, 0) + direita * 0.1]
		fig.encarar(-olhando)
		var d := 7.6
		var lado := 1 if (feitos + tomou * 2 + randi() % 2) % 2 else -1
		_duelo = {"lado": lado, "resposta": 0, "falta": 1.0, "feitos": feitos, "vezes": vezes, "certo": 0}
		Jogo.som("blip", -2.0)
		var mira := 0.75
		var ritmo := 5.0 + feitos * 0.7
		var passou := false
		var desvio := 0.0
		while d > -2.6 and is_inside_tree():
			var dt := minf(get_process_delta_time(), 0.05)
			mira -= dt
			if mira > 0.0:
				fig.mover(dt, 0.0, -olhando)
			else:
				d -= ritmo * dt
				fig.mover(dt, ritmo, -olhando)
			no.position = centro + olhando * d - direita * 0.12
			no.position.y = rua.altura(no.position)
			if _duelo["resposta"] == 0 and d > 1.5:
				_duelo["resposta"] = _ler_lado()
				if _duelo["resposta"] != 0:
					_duelo["certo"] = 1 if _duelo["resposta"] == lado else -1
					Jogo.som("acerto" if _duelo["certo"] > 0 else "erro", -8.0)
			_duelo["falta"] = clampf((d - 1.5) / 6.1, 0.0, 1.0)
			if _duelo["certo"] > 0 and d < 3.4:  # o passo de lado
				desvio = move_toward(desvio, 1.3, 4.2 * dt)
				boneco.mover(dt, 2.4 if desvio < 1.3 else 0.0, olhando)
			else:
				boneco.mover(dt, 0.0, olhando)
			if d < 0.75 and not passou:
				passou = true
				if _duelo["certo"] > 0:
					feitos += 1
					_duelo["feitos"] = feitos
					Jogo.som("chute", -2.0)
				else:
					tomou += 1
					_tremor = 0.5
					clareza = maxf(0.0, clareza - 12.0)
					Jogo.som("lata", 0.0)
					Jogo.aviso(["Ai, minhas costas!", "Essa doeu até na certidão.", "Meu joelho não gostou disso."][tomou % 3], Color(1.0, 0.5, 0.45))
					boneco.gesto("agachar", 2.6, 0.04, 0.8)
			pos = centro + direita * (lado * desvio)
			_corpo.position = Vector3(pos.x, _altura(), pos.z)
			await get_tree().process_frame
		if not is_inside_tree():
			return tomou
		if boneco._gesto == "agachar":
			await boneco.gesto("levantar", 2.6, 0.1, 0.72)
			boneco.soltar()
		vem = -vem
	_duelo = {}
	_fixa = []
	hud.visible = true
	_andando_so = false
	_ocupado = false
	Jogo.liberar()
	return tomou


func _ler_lado() -> int:
	if _duelo.get("toque", 0) != 0:
		return _duelo["toque"]
	var v := Input.get_axis("esquerda", "direita")
	return int(signf(v)) if absf(v) > 0.4 else 0


func _desenhar_duelo(ci: CanvasItem) -> void:
	var lado: int = _duelo["lado"]
	var certo: int = _duelo["certo"]
	var c := Color(1.0, 0.82, 0.35) if certo == 0 else (Color(0.45, 1.0, 0.6) if certo > 0 else Color(1.0, 0.4, 0.4))
	var x := 320.0 + lado * 190.0
	var pula := 8.0 * sin(Time.get_ticks_msec() / 90.0) if certo == 0 else 0.0
	var p := Vector2(x + lado * pula, 176)
	ci.draw_circle(p, 46, Color(0.03, 0.05, 0.09, 0.62))
	ci.draw_arc(p, 46, -PI / 2.0, -PI / 2.0 + TAU * float(_duelo["falta"]), 40, c, 5.0)
	ci.draw_colored_polygon(PackedVector2Array([p + Vector2(26 * lado, 0), p + Vector2(-2 * lado, -26), p + Vector2(-2 * lado, -11), p + Vector2(-26 * lado, -11), p + Vector2(-26 * lado, 11), p + Vector2(-2 * lado, 11), p + Vector2(-2 * lado, 26)]), c)
	_texto(ci, Vector2(p.x - 90, p.y - 58), "DESVIE!" if certo == 0 else ("BOA!" if certo > 0 else "LADO ERRADO!"), 20, c, 180, HORIZONTAL_ALIGNMENT_CENTER)
	_texto(ci, Vector2(p.x - 90, p.y + 66), ("toque deste lado" if _toque else ("tecla D ou →" if lado > 0 else "tecla A ou ←")), 11, Color(0.92, 0.95, 1.0), 180, HORIZONTAL_ALIGNMENT_CENTER)
	for i in int(_duelo["vezes"]):
		var q := Vector2(320 + (i - (int(_duelo["vezes"]) - 1) / 2.0) * 20.0, 30)
		ci.draw_circle(q, 7, Color(0.03, 0.05, 0.09, 0.8))
		ci.draw_circle(q, 5, Color(0.45, 1.0, 0.6) if i < int(_duelo["feitos"]) else Color(1, 1, 1, 0.25))


# ---------------------------------------------------------------- comandos

func _entrada() -> Vector2:
	var v := Vector2(Input.get_axis("esquerda", "direita"), _tecla(KEY_W, KEY_UP) - _tecla(KEY_S, KEY_DOWN)) + _manche
	return v.limit_length(1.0)


func _tecla(a: Key, b: Key) -> float:
	return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0


func _botao_agir() -> Rect2:
	return Rect2(528, 276, 104, 70)


func _soltar_dedos() -> void:
	_dedo_anda = -1
	_dedo_olha = -1
	_manche = Vector2.ZERO


func _unhandled_input(ev: InputEvent) -> void:
	if not _duelo.is_empty() and (ev is InputEventScreenTouch or (ev is InputEventMouseButton and not _toque)) and ev.pressed:
		_duelo["toque"] = -1 if ev.position.x < 320.0 else 1
		return
	if not jogando or not Jogo.pode_agir():
		return
	if ev.is_action_pressed("interagir"):
		agir()
	elif ev is InputEventScreenTouch:
		if not ev.pressed:
			if ev.index == _dedo_anda:
				_dedo_anda = -1
				_manche = Vector2.ZERO
			elif ev.index == _dedo_olha:
				_dedo_olha = -1
		elif _botao_agir().grow(6).has_point(ev.position):
			agir()
		elif ev.position.x < 290.0 and _dedo_anda < 0:
			_dedo_anda = ev.index
			_centro = ev.position
		elif _dedo_olha < 0:
			_dedo_olha = ev.index
	elif ev is InputEventScreenDrag:
		if ev.index == _dedo_anda:
			var d: Vector2 = (ev.position - _centro) / 38.0
			_manche = Vector2(d.x, -d.y).limit_length(1.0)
			if _manche.length() < 0.2:
				_manche = Vector2.ZERO
		elif ev.index == _dedo_olha and lugar == "rua":
			giro -= ev.relative.x * 0.009
	elif ev is InputEventMouseMotion and not _toque and ev.button_mask & MOUSE_BUTTON_MASK_LEFT and lugar == "rua":
		giro -= ev.relative.x * 0.007


# ---------------------------------------------------------------- mundo

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var anda := jogando and not _ocupado and Jogo.pode_agir()
	if anda:
		tempo += delta
		passo(delta, _entrada())
	else:
		if not Jogo.pode_agir():
			_soltar_dedos()
		_ritmo = move_toward(_ritmo, 0.0, 14.0 * delta)
		if not _andando_so:
			boneco.mover(delta, 0.0, olhando)
	_mover_gente(delta)
	if lugar == "tenda":
		_dentro.piscar(tempo_real(), true)
		(_dentro.brilho_cristal as Node3D).scale = Vector3.ONE * (1.0 + 0.12 * sin(tempo_real() * 1.3))
	elif lugar == "rua":
		rua.piscar(tempo_real(), false)
	elif lugar != "":
		fase.mover_dentro(delta, _dentro)
	_mostrar_ideia(delta)
	_camera_para(1.0 - exp(-7.0 * delta))
	if lugar == "rua":
		rua.acompanhar(-pos.z)
		rua.horizonte(_camera.unproject_position(_camera.global_position + Vector3(0, 0, -100).rotated(Vector3.UP, giro)).y / 360.0)
	var pulso := 1.0 + 0.25 * sin(Time.get_ticks_msec() / 230.0)
	for b in _brilhos.values():
		b.scale = Vector3.ONE * pulso


## Um pensamento solto, que aparece sobre a cabeça e some sozinho.
func pensa(texto: String, dura := 4.5) -> void:
	_ideia.escrever(texto)
	_ideia_falta = dura


func _mostrar_ideia(dt: float) -> void:
	_ideia_falta -= dt
	var topo := _corpo.global_position + Vector3(0, 1.66, 0)
	var q := Vector2(320, 150) if _camera.is_position_behind(topo) else _camera.unproject_position(topo)
	q = Vector2(clampf(q.x, 40.0, 600.0), clampf(q.y, 70.0, 230.0))
	_ideia.cabeca = q
	Jogo.dialogo.nuvem.cabeca = q
	_ideia.visible = _ideia_falta > 0.0 and not Jogo.dialogo.visible and jogando and _fixa.is_empty() and Jogo.pode_agir()


func tempo_real() -> float:
	return Time.get_ticks_msec() / 1000.0


## Um passo da caminhada. v é o comando: x para a direita, y para a frente.
func passo(dt: float, v: Vector2, corre := false) -> void:
	corre = lugar == "rua" and (corre or Input.is_physical_key_pressed(KEY_SHIFT) or (_toque and v.length() > 0.93))
	var alvo := 0.0
	if v.length() >= 0.1:
		olhando = Vector3(v.x, 0, -v.y).normalized().rotated(Vector3.UP, giro)
		alvo = CORRER if corre else ANDAR * clampf(v.length() * 1.15, 0.45, 1.0)
		# primeiro o corpo vira, depois ganha velocidade
		alvo *= clampf(boneco.alinhado(olhando) * 1.4, 0.12, 1.0)
		if lugar == "rua":  # a câmera vai virando junto nas curvas
			giro -= signf(v.x) * maxf(0.0, absf(v.x) - 0.3) * (1.6 if corre else 1.1) * dt
	_ritmo = move_toward(_ritmo, alvo, (9.0 if alvo > _ritmo else 14.0) * dt)
	var antes := pos
	if _ritmo > 0.01:
		pos = _desviar(pos + olhando * _ritmo * dt)
	# anima pela distância andada de fato: encostado na parede, ele para
	boneco.mover(dt, pos.distance_to(antes) / maxf(dt, 0.0001), olhando)
	_corpo.position = Vector3(pos.x, move_toward(_corpo.position.y, _altura(), 0.9 * dt), pos.z)


func _desviar(p: Vector3) -> Vector3:
	if lugar == "rua":
		p = rua.limitar(p)
	else:
		var meia: float = fase.meias[lugar]
		p.x = clampf(p.x, -meia, meia)
		p.z = clampf(p.z, 0.45, 4.4)
	for r in _barreiras[lugar]:
		var g: Rect2 = r.grow(RAIO)
		if g.has_point(Vector2(p.x, p.z)):
			var saidas := [[p.x - g.position.x, Vector3(g.position.x, 0, p.z)], [g.end.x - p.x, Vector3(g.end.x, 0, p.z)], [p.z - g.position.y, Vector3(p.x, 0, g.position.y)], [g.end.y - p.z, Vector3(p.x, 0, g.end.y)]]
			saidas.sort_custom(func(a, b): return a[0] < b[0])
			p = saidas[0][1]
	return p


func _altura() -> float:
	return rua.altura(pos) if lugar == "rua" else 0.0


func _fontes() -> Array:
	return rua.fontes if lugar == "rua" else _dentro.luzes_da_sala.get(lugar, [])


## A bola e a latinha saem rolando quando alguém encosta nelas.
func _rolar(dt: float) -> void:
	for o in _soltos:
		var no: Node3D = o["no"]
		var falta := no.position - pos
		falta.y = 0.0
		if falta.length() < 0.36 + o["raio"] and _ritmo > 0.3:
			var chute := _ritmo * (1.9 if o["bola"] else 1.5) + 0.8
			o["v"] = (falta.normalized() * 0.45 + olhando * 0.55).normalized() * chute
			if chute > 2.0:
				Jogo.som("chute" if o["bola"] else "lata", -3.0)
		var v: Vector3 = o["v"]
		if v.length() < 0.05:
			continue
		var quer := no.position + v * dt
		var livre := _desviar(Vector3(quer.x, 0, quer.z))
		if absf(livre.x - quer.x) > 0.001:
			v.x *= -0.55
		if absf(livre.z - quer.z) > 0.001:
			v.z *= -0.55
		var chao := rua.altura(livre)
		no.position = Vector3(livre.x, move_toward(no.position.y, chao + o["raio"], 1.6 * dt), livre.z)
		no.rotate(Vector3.UP.cross(v).normalized(), v.length() * dt / o["raio"])
		o["v"] = v.move_toward(Vector3.ZERO, (1.1 if o["bola"] else 2.0) * dt)


func _mover_gente(dt: float) -> void:
	var quem: String = Jogo.dialogo._nome.text if Jogo.dialogo.visible else ""
	boneco.falando = quem == "Detetive" and Jogo.dialogo._digitando
	boneco.alvo_olhar = _foco.global_position + Vector3(0, 1.15 if _foco.sentado else 1.6 * _foco.proporcao, 0) if is_instance_valid(_foco) else Vector3.INF
	var luzes := _fontes()
	boneco.iluminar(luzes, dt)
	for r in [_bar, roda]:  # conversa com mais gente: a câmera procura quem está falando
		if is_instance_valid(r.get(quem)):
			_foco = r[quem]
	var cara := pos + Vector3(0, 1.6 + _altura(), 0)
	for id in _gente:  # quem está perto acompanha o detetive com os olhos
		var b: Boneco3D = _gente[id]
		b.alvo_olhar = cara if b.global_position.distance_to(pos) < 5.0 else Vector3.INF
		b.falando = b == _foco and quem != "" and quem != "Detetive" and quem != "Narrador" and Jogo.dialogo._digitando
		b.mover_de_longe(dt, 0.0, Vector3.ZERO, b.global_position.distance_to(pos))
	if lugar != "rua":
		return
	_rolar(dt)
	fase.mover(dt, quem)
	for p in pontos:
		if p.has("bicho"):
			p["pos"] = _bichos[p["bicho"]]["no"].position + Vector3(0, 0.3, 0)
	for p in _passeio:
		p["no"].visible = absf(-p["s"] - pos.z) < (24.0 if _leve else 40.0)
		var perto := Vector2(p["x"] - pos.x, -p["s"] - pos.z).length() < 1.5
		if not perto:
			p["s"] += p["dir"] * 1.3 * dt
			if p["s"] > p["ate"] or p["s"] < p["de"]:
				p["dir"] *= -1.0
		p["no"].position = Vector3(p["x"], 0.16, -p["s"])
		p["fig"].alvo_olhar = cara if perto else Vector3.INF
		p["fig"].mover_de_longe(dt, 0.0 if perto else 1.3, Vector3(0, 0, -p["dir"]), absf(-p["s"] - pos.z))
		p["fig"].iluminar(luzes, dt)
	if not _vilao.is_empty() and _duelo.is_empty():
		var v: Boneco3D = _vilao["fig"]
		v.falando = quem == "Conta Corrente" and Jogo.dialogo._digitando
		v.alvo_olhar = cara
		v.mover(dt, 0.0)
	if _capuz.is_empty():
		return
	var c := _capuz
	c["fig"].iluminar(luzes, dt)
	var falta: Vector3 = pos - (c["no"] as Node3D).position
	falta.y = 0.0
	if not c["foge"]:
		c["fig"].mover(dt, 0.0, falta.normalized())
		if absf(falta.z) < 8.0 and jogando and Jogo.pode_agir():
			c["foge"] = true
			fase.capuz_viu()
	else:
		c["v"] = move_toward(c["v"], 5.4, 9.0 * dt)
		c["s"] -= c["v"] * dt
		c["no"].position = Vector3(c["x"], 0.02, -c["s"])
		c["fig"].mover(dt, c["v"], Vector3(0, 0, 1))
		if c["s"] < 60.0:
			c["no"].queue_free()
			_capuz = {}


func _camera_para(k: float) -> void:
	var olho: Vector3
	var alvo: Vector3
	if not _fixa.is_empty():
		_tremor = move_toward(_tremor, 0.0, get_process_delta_time())
		_olho = _fixa[0] + Vector3(sin(tempo_real() * 0.35) * 0.05, 0, 0) + Vector3(sin(tempo_real() * 71.0), sin(tempo_real() * 93.0), 0) * _tremor * 0.16
		_alvo = _fixa[1]
		_camera.look_at_from_position(_olho, _alvo, Vector3.UP)
		return
	if is_instance_valid(_foco) and Jogo.dialogo.visible:
		_camera_conversa()
		return
	if _quem_fala != "":  # acabou a conversa: volta sem atravessar o cenário
		_quem_fala = ""
		k = 1.0
	if lugar == "rua":
		var tras := Vector3(0, 0, 1).rotated(Vector3.UP, giro)
		var dist := 3.8
		# não atravessa as fachadas
		if absf(tras.x) > 0.01:
			dist = clampf((signf(tras.x) * rua.parede_em(pos) - pos.x) / tras.x, 1.6, 3.8)
		olho = pos + tras * dist + Vector3(0, 2.0 + 0.9 * (1.0 - dist / 3.8), 0)
		alvo = pos + Vector3(0, 1.35, 0) - tras * 1.2
	else:
		var meia: float = fase.meias_camera[lugar]
		var x := clampf(pos.x, -meia, meia)
		olho = Vector3(x, 2.25, minf(pos.z + 4.2, 7.2))
		alvo = Vector3(x, 1.1, minf(pos.z, 2.6) - 0.8)
	_olho = _olho.lerp(olho, k)
	_alvo = _alvo.lerp(alvo, k)
	_camera.look_at_from_position(_olho, _alvo, Vector3.UP)


## Conversa filmada: por cima do ombro quando o outro fala, de lado quando fala o
## detetive. Corta de um para o outro, como no cinema.
func _camera_conversa() -> void:
	var quem: String = Jogo.dialogo._nome.text if Jogo.dialogo._nome.visible else "Narrador"
	var plano := quem + ("+" if apresenta else "")
	if plano == _quem_fala:
		return
	_quem_fala = plano
	var det := pos + Vector3(0, _altura(), 0)
	var npc := _foco.global_position
	var alto := 1.18 if _foco.sentado else (0.98 if _foco.agachado else 1.56) * _foco.proporcao
	var rosto := npc + Vector3(0, alto, 0)
	var linha := npc - det
	linha.y = 0.0
	linha = linha.normalized()
	# lado aberto: para fora da parede
	var lado := Vector3(-linha.z, 0, linha.x)
	var aberto := Vector3(-signf(pos.x), 0, 0) if lugar == "rua" else Vector3(0, 0, 1)
	if lado.dot(aberto) < 0.0:
		lado = -lado
	if apresenta:  # mais aberta, para caber a pessoa e o que está em volta
		_olho = npc - linha * 2.5 + lado * 0.85 + Vector3(0, 1.55, 0)
		_alvo = npc + lado * 0.35 + Vector3(0, 1.12, 0)
	elif quem in ["Detetive", "Narrador", "Pensamento"]:
		var cara := det + Vector3(0, 1.62, 0)
		_olho = cara + lado * 1.35 + linha * 0.95 + Vector3(0, -0.02, 0)
		_alvo = cara + linha * 0.12 + Vector3(0, -0.24, 0)
	else:
		var longe := Vector2(npc.x - det.x, npc.z - det.z).length()
		_olho = det + linha * maxf(longe - 1.45, 0.3) + lado * 0.58 + Vector3(0, 1.5 if _foco.sentado else alto + 0.06, 0)
		_alvo = rosto + Vector3(0, -0.17, 0)
	if lugar != "rua":
		_olho.z = clampf(_olho.z, 0.4, 7.0)
	_camera.look_at_from_position(_olho, _alvo, Vector3.UP)


# ---------------------------------------------------------------- tela

func _desenhar_chuva(ci: CanvasItem) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	for i in 40 if _leve else 90:
		var prof := 0.4 + fmod(i * 0.381966, 0.6)
		var y := fposmod(agora * (420.0 + 380.0 * prof) + i * 97.0, 400.0) - 20.0
		var x := fposmod(i * 61.803 + y * -0.12 - giro * 420.0 * prof, 660.0) - 10.0
		ci.draw_line(Vector2(x, y), Vector2(x - 1.6, y + 9.0 + 9.0 * prof), Color(0.72, 0.82, 1.0, 0.12 + 0.2 * prof), 1.0)


func _texto(ci: CanvasItem, p: Vector2, txt: String, tam: int, c: Color, larg := -1.0, onde := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_string_outline(f, p, txt, onde, larg, tam, 5, Color(0.02, 0.03, 0.07, 0.95))
	ci.draw_string(f, p, txt, onde, larg, tam, c)


## Poeira suspensa e a goteira, dentro da tenda.
func _poeira(ci: CanvasItem) -> void:
	var t := tempo_real()
	for i in 26:
		var p := Vector2(fposmod(i * 61.8 + t * (4.0 + i % 5), 640.0), 90.0 + fposmod(i * 37.7 + sin(t * 0.4 + i) * 14.0 + t * 2.0, 230.0))
		ci.draw_circle(p, 0.8 + 0.5 * (i % 3), Color(0.8, 0.8, 1.0, 0.1 + 0.08 * sin(t + i)))
	var k := fmod(t, 1.7) / 0.5
	if k < 1.0:
		var g := Vector3(-1.75, lerpf(3.4, 0.3, k * k), 1.35)
		if not _camera.is_position_behind(g):
			var q := _camera.unproject_position(g)
			ci.draw_line(q, q + Vector2(0, 6), Color(0.7, 0.85, 1.0, 0.7), 1.0)
	elif not _pingou:
		_pingou = true
		Jogo.som("gota", -14.0)
	if k < 1.0:
		_pingou = false


func _desenhar_tela(ci: CanvasItem) -> void:
	fase.desenhar(ci)
	if not _duelo.is_empty():
		_desenhar_duelo(ci)
		return
	if not jogando or not _fixa.is_empty():
		return
	_texto(ci, Vector2(10, 62), "Pistas: %d de %d" % [fase.pistas.size(), fase.total], 11, Color(1.0, 0.88, 0.5))
	if _fixa.is_empty():
		var cl := Color(0.75, 0.6, 1.0) if clareza >= 35.0 else Color(1.0, 0.45, 0.45)
		_texto(ci, Vector2(10, 77), "Clareza", 10, cl)
		ci.draw_rect(Rect2(52, 69, 62, 8), Color(0.03, 0.03, 0.08, 0.85))
		ci.draw_rect(Rect2(53, 70, 60.0 * clareza / 100.0, 6), cl)
	if _toque:
		_texto(ci, Vector2(10, 91), "FPS: %d" % Engine.get_frames_per_second(), 9, Color(0.75, 0.85, 0.95))
	if lugar == "tenda":
		_poeira(ci)
	if _ocupado or not Jogo.pode_agir():
		return
	_seta(ci)
	var p := ponto_perto()
	var f := ThemeDB.fallback_font
	if not p.is_empty():
		var alvo: Vector3 = p["pos"] + Vector3(0, p.get("alto", 0.75), 0)
		if not _camera.is_position_behind(alvo):
			var txt: String = ("" if _toque else "E · ") + str(p["texto"])
			var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0
			var q := _camera.unproject_position(alvo)
			var r := Rect2(clampf(q.x - w / 2.0, 6.0, 634.0 - w), clampf(q.y - 20.0, 84.0, 250.0), w, 20)
			ci.draw_rect(r, Color(0.03, 0.05, 0.09, 0.92))
			ci.draw_rect(r, Color(1.0, 0.82, 0.4), false, 1.0)
			ci.draw_string(f, r.position + Vector2(7, 14), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
	if _toque:
		var b := _botao_agir()
		ci.draw_rect(b, Color(0.1, 0.5, 0.52, 0.8) if not p.is_empty() else Color(0.04, 0.07, 0.11, 0.4))
		ci.draw_rect(b, Color(0.4, 0.95, 0.9, 0.9 if not p.is_empty() else 0.35), false, 1.0)
		_texto(ci, b.position + Vector2(0, 40), "INVESTIGAR", 13, Color(1, 1, 1, 1.0 if not p.is_empty() else 0.45), b.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		var c := _centro if _dedo_anda >= 0 else Vector2(70, 290)
		ci.draw_circle(c, 40, Color(0.04, 0.07, 0.11, 0.35))
		ci.draw_arc(c, 40, 0, TAU, 32, Color(0.4, 0.95, 0.9, 0.6), 1.5)
		ci.draw_circle(c + Vector2(_manche.x, -_manche.y) * 30.0, 16, Color(0.4, 0.95, 0.9, 0.55))


## Losango que aponta o próximo lugar, com a distância; some quando está perto.
func _seta(ci: CanvasItem) -> void:
	var alvo := fase.alvo(lugar)
	if alvo == Vector3.INF:
		return
	var d := Vector2(alvo.x - pos.x, alvo.z - pos.z).length()
	if d < 2.4:
		return
	var l := _camera.global_transform.affine_inverse() * (alvo + Vector3(0, 1.9, 0))
	var q: Vector2
	if l.z < -0.5:
		q = _camera.unproject_position(alvo + Vector3(0, 1.9, 0))
	else:
		q = Vector2(-10.0 if l.x < 0.0 else 650.0, 170.0)
	var fora := q.x < 20.0 or q.x > 620.0
	q = Vector2(clampf(q.x, 20.0, 620.0), clampf(q.y, 90.0, 230.0))
	var c := Color(1.0, 0.82, 0.35)
	var pts := PackedVector2Array([q + Vector2(0, -7), q + Vector2(6, 0), q + Vector2(0, 7), q + Vector2(-6, 0)])
	if fora:
		var s := 1.0 if q.x > 320.0 else -1.0
		pts = PackedVector2Array([q + Vector2(8 * s, 0), q + Vector2(-6 * s, -9), q + Vector2(-6 * s, 9)])
	ci.draw_colored_polygon(pts, c)
	_texto(ci, Vector2(clampf(q.x - 30.0, 2.0, 578.0), q.y + 21.0), "%d m" % int(d), 10, c, 60, HORIZONTAL_ALIGNMENT_CENTER)
