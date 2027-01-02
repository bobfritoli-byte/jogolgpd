class_name Perseguicao
extends Node2D
## Perseguição de moto: o vazador foge com uma mochila de fichas de pacientes.
## O jogador desvia, salta, recolhe fichas e chega perto para anotar a placa,
## que depois vai para o boletim de ocorrência (Boletim.gd). Não exige cadastro.

const CHAO := 262.0
const FAIXAS := [292.0, 320.0, 349.0]
const DURACAO := 75.0
const PISTA := 33000.0
const X_TELA := 142.0            # onde a moto do detetive fica na tela
const DIST_INICIAL := 330.0
const DIST_MIN := 125.0
const DIST_LER := 235.0          # a esta distância já dá para ler a placa
const DIST_PERDEU := 640.0
const TEMPO_LETRA := 2.0
const SALTO := 0.72
const ALTURA := 46.0
const PASTA := "res://assets/cenario/rua/"
const ARQ := "user://perseguicao.cfg"
## Sem letras e números que se confundem. O formato LLLLNLN não existe no
## Brasil: assim a placa do jogo nunca é a de uma pessoa de verdade.
const LETRAS := "ACEHJKLMNPRTUVXY"
const NUMEROS := "2345679"
## [imagem, sobra à esquerda] e, nas lojas, [letreiro, cor, tamanho, x e y]
const PREDIOS := [
	["clinica", 4, "CLÍNICA HORIZONTE", Color(0.4, 1.0, 0.9), 14, 175, 222],
	["celular", 10, "CONSERTO DE CELULAR", Color(0.35, 0.75, 1.0), 10, 135, 215],
	["tijolo", 4],
	["ramen", 3, "RAMEN 24H", Color(1.0, 0.35, 0.6), 14, 130, 211],
	["sobrados", 1],
	["bar", 4, "BAR NOIR", Color(1.0, 0.65, 0.25), 14, 122, 217],
	["condominio", 0],
	["mercearia", 7, "MERCEARIA", Color(1.0, 0.85, 0.4), 12, 120, 196],
	["cortico", 5],
	["farmacia", 10, "FARMÁCIA", Color(0.35, 1.0, 0.55), 14, 138, 217],
	["popular", 4],
	["cambio", 10, "CÂMBIO", Color(0.95, 0.9, 0.35), 11, 129, 216],
]

## Resmungos do detetive. Curtos, para dar tempo de ler sem bater.
const RESMUNGOS := {
	"inicio": ["Eu só queria um café quente...", "Na minha idade, correndo de moto na chuva.", "Era para ser uma noite tranquila."],
	"batida": ["Ai, minhas costas!", "Tirou a carteira onde, hein?", "Essa lataria sou eu que pago!", "Olha a seta! Ninguém usa seta!"],
	"salto": ["Meu joelho não gostou disso.", "Cadê o imposto dessa rua?", "Buraco novo. Que surpresa."],
	"ficha": ["Prontuário não é panfleto!", "Isso é dado sensível, seu animal!", "Volta aqui, papelada!", "Recolhendo papel. Que glamour."],
	"letra": ["Cadê meus óculos...", "Letra miúda dos infernos.", "Devagar, que estou anotando!", "Isso é um X ou um V?"],
	"placa": ["Peguei você, espertinho!", "Anotado. Agora sorria pra polícia."],
	"longe": ["Ei! Isso não é corrida!", "Não me faça acelerar...", "Volta aqui, moleque!"],
	"tempo": ["Chuva. Claro que tinha que chover.", "O cachecol encharcou. Ótimo.", "Eu podia estar no Bar Noir.", "Ninguém mais tranca gaveta nessa cidade?", "Bom mesmo era arquivo com cadeado.", "Depois dizem que LGPD é frescura."],
}

## Resultado da última perseguição, lido pelo boletim.
static var resultado := {}

signal terminou

var correndo := false
var acabou := false
var t := 0.0
var x := 300.0
var vel := 0.0
var faixa := 1
var y_pista := 320.0
var salto := -1.0
var dist := DIST_INICIAL
var invencivel := 0.0
var placa := ""
var lidas := 0
var leitura := 0.0
var pegas := 0
var caidas := 0
var batidas := 0
var v_faixa := 1
var v_y := 320.0
## {tipo, x, faixa, v, no, meia}
var obstaculos: Array = []
## {x, y, alto, vx, giro, cor, fim}
var fichas: Array = []

var _prox_obst := 1.6
var _prox_ficha := 0.8
var _prox_troca := 3.0
var _camera: Camera2D
var _det: Node2D
var _vaz: Node2D
var _tela: CanvasLayer
var _hud: Desenho
var _motor: AudioStreamPlayer
var _musica: AudioStreamPlayer
var _dedos := {}
var _toque := false
var _tremor := 0.0
var _gotas: Array = []
var _avisos: Array = []
var _painel: PanelContainer
var fala := ""
var _fala_t := 0.0
var _quieto := 0.0
var _sacos := {}
var _sair: Button


func _ready() -> void:
	Jogo.ambiente(-9.0)
	Jogo.reiniciar()
	_toque = DisplayServer.is_touchscreen_available()
	placa = sortear_placa()
	_montar_rua()
	_det = _moto("moto_detetive", 32, -42)
	_vaz = _moto("moto_vazador", 35, -38)
	var rasto := Desenho.new(_desenhar_soltos, 0.0, true)
	rasto.z_index = 12
	add_child(rasto)
	_camera = Camera2D.new()
	_camera.limit_top = 0
	_camera.limit_bottom = 360
	add_child(_camera)
	_camera.make_current()

	var camada := CanvasLayer.new()
	camada.layer = 2
	add_child(camada)
	var chuva := Chuva.new()
	chuva.quantidade = 170
	chuva.inclinacao = 0.75
	chuva.area = Rect2(-20, -20, 960, 380)
	camada.add_child(chuva)
	_tela = CanvasLayer.new()
	_tela.layer = 10
	add_child(_tela)
	_hud = Desenho.new(_desenhar_hud, 0.0, true)
	_tela.add_child(_hud)
	_sair = Button.new()
	_sair.text = "Sair"
	_sair.focus_mode = Control.FOCUS_NONE
	_sair.position = Vector2(594, 6)
	_sair.add_theme_font_size_override("font_size", 10)
	_sair.pressed.connect(_voltar)
	_tela.add_child(_sair)

	_criar_som()
	_posicionar()
	_convidar()


func _exit_tree() -> void:
	Jogo.calar_fundo(false)


# ---------------------------------------------------------------- cenário

func _montar_rua() -> void:
	var limite := Vector2(0, PISTA)
	add_child(Desenho.new(func(ci):
		for i in 20:
			ci.draw_rect(Rect2(0, i * 14, PISTA, 15), Cenarios.CEU_TOPO.lerp(Cenarios.CEU_BAIXO, i / 19.0))))
	var fundo := Desenho.new(func(ci): Cenarios.silhuetas(ci, 9, 0, 4200, 252, 90, 210, Color(0.09, 0.08, 0.17), Color(1.0, 0.8, 0.5, 0.45), 0.12), 0.9)
	add_child(fundo)
	var px := 0.0
	var i := 0
	while px < limite.y:
		var p: Array = PREDIOS[i % PREDIOS.size()]
		var tex: Texture2D = load(PASTA + p[0] + ".png")
		for luz in ["", "_luz"]:
			var spr := Sprite2D.new()
			spr.texture = load(PASTA + p[0] + luz + ".png")
			spr.centered = false
			spr.position = Vector2(px - p[1], CHAO - 10 - spr.texture.get_height())
			if luz != "":
				spr.material = Atmosfera.sem_sombra()
			add_child(spr)
		if p.size() > 2:
			var n := Neon.new(p[2], p[3], p[4], true, false)
			n.position = Vector2(px + p[5] - round(n.largura() / 2.0), p[6] + CHAO - 306.0)
			n.z_index = 1
			n.material = Atmosfera.sem_sombra()
			add_child(n)
		px += tex.get_width() - p[1] * 2
		i += 1
		if i % 3 == 0:
			px += 130.0  # esquina: aparece a cidade ao fundo
	# o chão é feito em trechos, para o motor só desenhar os que estão na tela
	for k in int(PISTA / 660.0):
		var trecho := Desenho.new(_trecho)
		trecho.position.x = k * 660.0
		add_child(trecho)
	var clima := Atmosfera.new().montar(PISTA, CHAO + 9)
	clima.relampagos = false
	add_child(clima)


func _trecho(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, CHAO - 10, 660, 16), Color(0.16, 0.17, 0.22))
	for i in 30:
		ci.draw_rect(Rect2(i * 22, CHAO - 10, 1, 16), Color(0.11, 0.12, 0.16))
	ci.draw_rect(Rect2(0, CHAO + 6, 660, 3), Color(0.3, 0.31, 0.37))
	ci.draw_rect(Rect2(0, CHAO + 9, 660, 90), Color(0.07, 0.075, 0.105))
	for y in [298, 327]:
		for i in 11:
			ci.draw_rect(Rect2(10 + i * 60, y, 28, 2), Color(0.75, 0.68, 0.4, 0.5))
	Cenarios.poste(ci, 330, CHAO - 4)


func _moto(nome: String, farol_x: float, farol_y: float) -> Node2D:
	var v := Veiculos.novo(self, nome, 8)
	Veiculos.farois(v, farol_x, farol_y)
	return v


## Som contínuo do motor (o tom acompanha a velocidade) e uma batida simples.
func _criar_som() -> void:
	var taxa := 22050
	var a := PackedFloat32Array()
	for i in int(taxa * 0.5):  # 30 ciclos inteiros: emenda sem estalo
		var f := fmod(60.0 * i / taxa, 1.0)
		a.append((exp(-5.0 * f) - 0.2) * 0.35 + sin(TAU * f) * 0.25)
	_motor = AudioStreamPlayer.new()
	_motor.stream = Jogo._wav(a, taxa, true)
	_motor.volume_db = -20.0
	add_child(_motor)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var notas := [55.0, 55.0, 65.41, 55.0, 73.42, 65.41, 55.0, 49.0]
	var colcheia := int(taxa * 0.2)
	var b := PackedFloat32Array()
	for i in colcheia * 16:
		var n := int(float(i) / colcheia)
		var s := float(i % colcheia) / taxa
		var fase := fmod(notas[(n / 2) % 8] * (2.0 if n % 2 else 1.0) * s, 1.0)
		var v := (0.5 if fase < 0.5 else -0.5) * exp(-9.0 * s) * 0.5
		if n % 4 == 0:
			v += sin(TAU * (48.0 * s + 3.0 * (1.0 - exp(-30.0 * s)))) * exp(-14.0 * s) * 0.8
		if n % 4 == 2:
			v += rng.randf_range(-1.0, 1.0) * exp(-22.0 * s) * 0.35
		v += rng.randf_range(-1.0, 1.0) * exp(-90.0 * s) * 0.15
		b.append(v * minf(1.0, s * 800.0))
	_musica = AudioStreamPlayer.new()
	_musica.add_to_group("musica")
	_musica.stream = Jogo._wav(b, taxa, true)
	_musica.volume_db = -11.0
	add_child(_musica)


# ---------------------------------------------------------------- começo e fim

func _janela(titulo: String, texto: String, botoes: Array) -> void:
	if _painel:
		_painel.queue_free()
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
	for i in botoes.size():
		var b := Button.new()
		b.text = botoes[i][0]
		b.pressed.connect(botoes[i][1])
		v.add_child(b)
		if i == 0:
			Abertura.destacar(b)
			b.grab_focus()
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_painel):
		_painel.position = ((Vector2(640, 360) - _painel.size) / 2.0).round()


func _convidar() -> void:
	var teclas := "Setas ou W/S trocam de faixa. D ou seta direita acelera, A freia. Espaço salta."
	if _toque:
		teclas = "Use os botões da tela: faixas à esquerda, SALTAR e ACELERAR à direita."
	_janela("A FUGA DO VAZADOR", "Alguém saiu da Clínica Horizonte com uma mochila cheia de fichas de pacientes, e elas estão voando pela rua!\n\n• Chegue perto dele, na mesma faixa, para ANOTAR A PLACA.\n• Recolha as fichas antes que caiam em mãos erradas.\n• Desvie dos carros. Buracos e cavaletes dá para saltar.\n\n" + teclas,
		[["Ligar a moto", comecar], ["Voltar", _voltar]])


func comecar() -> void:
	if correndo or acabou:
		return
	_painel.queue_free()
	_painel = null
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
	Jogo.ir("res://cenas/Casos.tscn")


func _terminar(perdeu: bool) -> void:
	correndo = false
	acabou = true
	_dedos.clear()
	resultado = {"placa": placa, "lidas": lidas, "pegas": pegas, "caidas": caidas}
	var recorde := ler_recorde()
	var novo := pegas > recorde
	if novo:
		var cf := ConfigFile.new()
		cf.set_value("recorde", "fichas", pegas)
		cf.save(ARQ)
	Jogo.som("motor", -8.0)
	var tw := create_tween()
	tw.tween_property(_musica, "volume_db", -40.0, 1.6)
	tw.parallel().tween_property(_motor, "volume_db", -40.0, 1.6)
	await get_tree().create_timer(1.7).timeout
	_musica.stop()
	_motor.stop()
	var perdidas := caidas - pegas
	var txt := "Ele abriu distância e sumiu na chuva." if perdeu else "Ele entrou na contramão e sumiu no túnel. Seguir seria colocar mais gente em risco."
	if lidas >= placa.length():
		txt += "\n\nMas a placa está no caderno: %s" % placa
	elif lidas > 0:
		txt += "\n\nVocê só conseguiu anotar parte da placa: %s" % placa_lida()
	else:
		txt += "\n\nVocê não conseguiu ler a placa. Ainda dá para registrar o que viu."
	txt += "\n\nFichas recuperadas: %d de %d%s" % [pegas, caidas, "  ·  novo recorde!" if novo and pegas > 0 else ""]
	if perdidas > 0:
		txt += "\nAs outras %d ficaram pela rua. Dado que vaza não volta." % perdidas
	Jogo.som("anotar")
	_janela("ELE ESCAPOU... POR ENQUANTO", txt, [["Ir ao escritório registrar o B.O.", _ir_boletim], ["Tentar de novo", _de_novo], ["Voltar ao quadro", _voltar]])
	terminou.emit()


func _ir_boletim() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Boletim.tscn")


func _de_novo() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Perseguicao.tscn")


static func ler_recorde() -> int:
	var cf := ConfigFile.new()
	return int(cf.get_value("recorde", "fichas", 0)) if cf.load(ARQ) == OK else 0


static func sortear_placa() -> String:
	var s := ""
	for c in "LLLLNLN":
		var fonte: String = LETRAS if c == "L" else NUMEROS
		var novo := fonte[randi() % fonte.length()]
		while s.contains(novo):  # sem repetir: as opções do B.O. ficam diferentes
			novo = fonte[randi() % fonte.length()]
		s += novo
	return s


func placa_lida() -> String:
	return placa.left(lidas) + "?".repeat(placa.length() - lidas)


# ---------------------------------------------------------------- resmungos

## O detetive reclama. Só fala se já se calou há um tempo, a não ser que seja
## "urgente"; "chance" evita que ele comente tudo. Não repete até usar todas.
func resmungar(motivo: String, chance := 1.0, urgente := false) -> void:
	if not urgente and (_quieto > 0.0 or randf() > chance):
		return
	if not _sacos.has(motivo) or _sacos[motivo].is_empty():
		_sacos[motivo] = RESMUNGOS[motivo].duplicate()
		_sacos[motivo].shuffle()
	fala = _sacos[motivo].pop_back()
	_fala_t = 1.6 + fala.length() * 0.045
	_quieto = _fala_t + 2.5
	Jogo.som("tecla", -4.0)


func _resmungos(dt: float) -> void:
	_fala_t -= dt
	_quieto -= dt
	if dist > 470.0:
		resmungar("longe", 0.02)
	elif _quieto < -4.0:
		resmungar("tempo")


func _desenhar_fala(ci: CanvasItem) -> void:
	if _fala_t <= 0.0 or fala == "":
		return
	var f := ThemeDB.fallback_font
	var w := f.get_string_size(fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 16.0
	var topo := Vector2(X_TELA + 6.0, y_pista - 80.0 - altura())
	var r := Rect2(maxf(8.0, topo.x - 40.0), topo.y - 30.0, w, 21)
	var a := clampf(_fala_t * 4.0, 0.0, 1.0)
	var papel := Color(0.97, 0.96, 0.9, a)
	ci.draw_rect(r.grow(1), Color(0.07, 0.07, 0.13, a))
	ci.draw_rect(r, papel)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(topo.x - 4, r.end.y - 1), Vector2(topo.x + 6, r.end.y - 1), Vector2(topo.x - 2, r.end.y + 7)]), papel)
	ci.draw_string(f, r.position + Vector2(8, 15), fala, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.1, 0.1, 0.17, a))


# ---------------------------------------------------------------- comandos

func mudar_faixa(d: int) -> void:
	if correndo and clampi(faixa + d, 0, 2) != faixa:
		faixa += d
		Jogo.som("tecla", -6.0)


func saltar() -> void:
	if correndo and salto < 0.0:
		salto = 0.0
		Jogo.som("passo_molhado", -6.0)
		resmungar("salto", 0.5)


func _unhandled_input(ev: InputEvent) -> void:
	if not correndo or _toque and ev is InputEventMouse:
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.physical_keycode:
			KEY_UP, KEY_W:
				mudar_faixa(-1)
			KEY_DOWN, KEY_S:
				mudar_faixa(1)
			KEY_SPACE, KEY_E:
				saltar()
	elif ev is InputEventScreenTouch:
		if not ev.pressed:
			_dedos.erase(ev.index)
			return
		for nome in _botoes():
			if _botoes()[nome].grow(6).has_point(ev.position):
				_dedos[ev.index] = nome
				match nome:
					"SOBE":
						mudar_faixa(-1)
					"DESCE":
						mudar_faixa(1)
					"SALTAR":
						saltar()


func _botoes() -> Dictionary:
	return {"SOBE": Rect2(8, 214, 66, 62), "DESCE": Rect2(8, 288, 66, 62), "SALTAR": Rect2(552, 214, 80, 62), "ACELERAR": Rect2(552, 288, 80, 62)}


func _eixo() -> float:
	if "ACELERAR" in _dedos.values():
		return 1.0
	return Input.get_axis("esquerda", "direita")


# ---------------------------------------------------------------- regras

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	if correndo:
		passo(delta, _eixo())
	elif acabou:
		dist += 420.0 * delta
		vel = move_toward(vel, 0.0, 170.0 * delta)
		x += vel * delta
	_tremor = move_toward(_tremor, 0.0, 9.0 * delta)
	_animar(delta)
	_posicionar()


## Um passo da simulação. O teste automático chama direto, sem esperar o relógio.
func passo(dt: float, eixo: float) -> void:
	t += dt
	var base := 250.0 + 75.0 * t / DURACAO
	var alvo := base - 7.0 + (62.0 * eixo if eixo > 0.0 else 70.0 * eixo)
	vel = move_toward(vel, alvo, 260.0 * dt)
	x += vel * dt
	dist = maxf(DIST_MIN, dist + (base - vel) * dt)
	y_pista = move_toward(y_pista, FAIXAS[faixa], 150.0 * dt)
	v_y = move_toward(v_y, FAIXAS[v_faixa], 120.0 * dt)
	invencivel -= dt
	if salto >= 0.0:
		salto += dt / SALTO
		if salto >= 1.0:
			salto = -1.0
			Jogo.som("passo_molhado", -8.0)
	_vazador(dt)
	_mover_obstaculos(dt)
	_mover_fichas(dt)
	_ler_placa(dt)
	_resmungos(dt)
	if t >= DURACAO:
		_terminar(false)
	elif dist > DIST_PERDEU:
		_terminar(true)


func altura() -> float:
	return 0.0 if salto < 0.0 else sin(PI * salto) * ALTURA


func _vazador(dt: float) -> void:
	var vx := x + dist
	_prox_troca -= dt
	var perigo := false
	for o in obstaculos:
		if o["faixa"] == v_faixa and o["x"] > vx - 30 and o["x"] - vx < 190:
			perigo = true
	if perigo or _prox_troca <= 0.0:
		var livres := []
		for f in 3:
			if absi(f - v_faixa) == 1 and obstaculos.all(func(o): return o["faixa"] != f or o["x"] < vx - 130 or o["x"] - vx > 240):
				livres.append(f)
		if not livres.is_empty():
			v_faixa = livres[randi() % livres.size()]
		_prox_troca = randf_range(2.6, 4.6)
	_prox_ficha -= dt
	if _prox_ficha <= 0.0 and t < DURACAO - 3.0:
		_prox_ficha = randf_range(0.9, 1.5)
		var alto := 44.0 if randf() < 0.22 else 12.0
		for i in 1 + randi() % 3:
			caidas += 1
			fichas.append({"x": vx - 36 - i * 24, "y": v_y, "faixa": v_faixa, "alto": alto, "de": 40.0, "vx": 120.0, "giro": randf() * TAU, "idade": 0.0})


## Segundos até a moto alcançar algo que está em "ox" andando a "ov".
func _chegada(ox: float, ov: float) -> float:
	return (ox - x) / maxf(60.0, vel - ov)


func _mover_obstaculos(dt: float) -> void:
	_prox_obst -= dt
	if _prox_obst <= 0.0 and t < DURACAO - 3.0:
		_prox_obst = lerpf(1.25, 0.72, t / DURACAO) * randf_range(0.85, 1.25)
		_novo_obstaculo()
	for o in obstaculos:
		o["x"] += o["v"] * dt
		if invencivel <= 0.0 and o["faixa"] == faixa and absf(o["x"] - x) < o["meia"] + 26.0 and absf(y_pista - FAIXAS[faixa]) < 12.0:
			if o["v"] > 0.0 or altura() < 13.0:
				_bater()
	for o in obstaculos:
		if o["x"] < x - 330.0:
			o["no"].queue_free()
	obstaculos = obstaculos.filter(func(o): return o["x"] >= x - 330.0)


func _novo_obstaculo() -> void:
	var tipo: String = ["carro_seda", "carro_furgao", "taxi", "buraco", "cavalete"][randi() % 5]
	var carro := not tipo in ["buraco", "cavalete"]
	var ox := maxf(x + 640.0, x + dist + 260.0)
	var ov := randf_range(85.0, 120.0) if carro else 0.0
	var f := randi() % 3
	var chega := _chegada(ox, ov)
	# sempre sobra uma faixa: nunca três obstáculos chegando juntos
	var juntas := {f: true}
	for o in obstaculos:
		if absf(_chegada(o["x"], o["v"]) - chega) < 0.95:
			juntas[o["faixa"]] = true
		if o["faixa"] == f and absf(o["x"] - ox) < 260.0:
			return
	if juntas.size() > 2:
		return
	var no: Node2D
	if carro:
		no = Veiculos.novo(self, tipo, 7 + f)
		Veiculos.farois(no, 72, -22)
	else:
		no = Desenho.new(_buraco if tipo == "buraco" else _cavalete)
		no.z_index = 1 if tipo == "buraco" else 7 + f
		add_child(no)
	no.position = Vector2(ox, FAIXAS[f])
	obstaculos.append({"tipo": tipo, "x": ox, "faixa": f, "v": ov, "no": no, "meia": 66.0 if carro else (20.0 if tipo == "buraco" else 10.0)})


func _bater() -> void:
	invencivel = 1.7
	batidas += 1
	vel *= 0.45
	_tremor = 4.0
	leitura = 0.0
	resmungar("batida", 1.0, true)
	Jogo.som("erro", -2.0)
	Jogo.som("porta", 0.0)
	var perdeu := mini(2, pegas)
	pegas -= perdeu
	for i in 14:
		_gotas.append([x + randf_range(0, 40), y_pista - randf() * 20, randf_range(-90, 160), randf_range(-150, -40), 0.0, Color(1.0, 0.75, 0.3)])
	_avisar("BATEU!" + ("  -%d fichas" % perdeu if perdeu else ""), Color(1.0, 0.45, 0.4))


func _mover_fichas(dt: float) -> void:
	for f in fichas:
		f["idade"] += dt
		f["x"] += f["vx"] * dt
		f["vx"] = move_toward(f["vx"], 0.0, 150.0 * dt)
		f["giro"] += dt * 4.0
		f["y"] = FAIXAS[f["faixa"]] if f["idade"] > 0.4 else lerpf(f["y"], FAIXAS[f["faixa"]], 0.2)
		var h := lerpf(f["de"], f["alto"], minf(1.0, f["idade"] * 2.0))
		f["h"] = h + sin(f["giro"]) * 3.0
		# a do alto só se pega saltando; a baixa, também no chão
		if f["faixa"] == faixa and absf(f["x"] - x) < 42.0 and (altura() > 16.0 or f["alto"] < 30.0):
			f["pega"] = true
			pegas += 1
			Jogo.som("acerto", -9.0)
			resmungar("ficha", 0.2)
			for i in 5:
				_gotas.append([f["x"], f["y"] - h, randf_range(20, 200), randf_range(-90, 10), 0.0, Color(0.7, 1.0, 0.9)])
	fichas = fichas.filter(func(f): return not f.get("pega", false) and f["x"] > x - 200.0)


func lendo() -> bool:
	return correndo and lidas < placa.length() and dist < DIST_LER and faixa == v_faixa and invencivel <= 0.0


func _ler_placa(dt: float) -> void:
	if not lendo():
		leitura = maxf(0.0, leitura - dt * 0.3)
		return
	leitura += dt
	if leitura >= TEMPO_LETRA:
		leitura = 0.0
		lidas += 1
		Jogo.som("anotar", -4.0)
		if lidas in [2, 5]:
			resmungar("letra")
		if lidas == placa.length():
			Jogo.som("vitoria", -4.0)
			resmungar("placa", 1.0, true)
			_avisar("PLACA ANOTADA!  Agora, as fichas", Color(1.0, 0.88, 0.4))


# ---------------------------------------------------------------- imagem

func _posicionar() -> void:
	var trem := Vector2(sin(t * 71.0), sin(t * 93.0)) * _tremor
	_camera.position = Vector2(x - X_TELA + 320.0, 180.0) + trem.round()
	var ginga := sin(x * 0.09) * 0.6
	for d in [[_det, x, y_pista, faixa, altura()], [_vaz, x + dist, v_y, v_faixa, 0.0]]:
		var no: Node2D = d[0]
		no.position = Vector2(d[1], d[2])
		no.z_index = 7 + int(d[3])
		var spr: Sprite2D = no.get_node("Imagem")
		spr.position.y = round(-spr.texture.get_height() - float(d[4]) + (ginga if correndo else 0.0))
	_det.get_node("Imagem").rotation = -0.16 * cos(PI * salto) if salto >= 0.0 else 0.0
	_det.modulate.a = 1.0 if invencivel <= 0.0 or acabou else 0.6 + 0.25 * sin(invencivel * 9.0)
	for o in obstaculos:
		o["no"].position.x = o["x"]
	if _motor:
		_motor.pitch_scale = clampf(0.55 + vel / 330.0, 0.5, 1.7)


func _animar(delta: float) -> void:
	if (correndo or vel > 40.0) and altura() < 2.0 and _gotas.size() < 90:
		for m in [[x - 28, y_pista], [x + dist - 28, v_y]]:
			_gotas.append([m[0], m[1] - 1, vel * 0.55 + randf_range(-40, 20), randf_range(-75, -20), 0.0, Color(0.75, 0.85, 1.0, 0.7)])
	for g in _gotas:
		g[0] += g[2] * delta
		g[1] += g[3] * delta
		g[3] += 330.0 * delta
		g[4] += delta
	_gotas = _gotas.filter(func(g): return g[4] < 0.45)
	for a in _avisos:
		a[2] += delta
	_avisos = _avisos.filter(func(a): return a[2] < 1.6)


func _avisar(texto: String, cor: Color) -> void:
	_avisos = [[texto, cor, 0.0]]


func _buraco(ci: CanvasItem) -> void:
	ci.draw_set_transform(Vector2(0, -3), 0.0, Vector2(1.0, 0.24))
	ci.draw_circle(Vector2.ZERO, 31, Color(0.24, 0.25, 0.32))
	ci.draw_circle(Vector2(0, 5), 27, Color(0.01, 0.01, 0.025))
	ci.draw_set_transform(Vector2.ZERO)


func _cavalete(ci: CanvasItem) -> void:
	for px in [-14, 11]:
		ci.draw_rect(Rect2(px, -20, 3, 20), Color(0.5, 0.52, 0.58))
	ci.draw_rect(Rect2(-19, -24, 38, 10), Color(0.95, 0.95, 0.9))
	for i in 4:
		ci.draw_rect(Rect2(-19 + i * 10, -24, 5, 10), Color(0.95, 0.4, 0.12))
	ci.draw_rect(Rect2(-19, -24, 38, 10), Color(0.08, 0.06, 0.08), false, 1.0)
	ci.draw_circle(Vector2(0, -28), 3, Color(1.0, 0.75, 0.25))


func _desenhar_soltos(ci: CanvasItem) -> void:
	for g in _gotas:
		ci.draw_rect(Rect2(round(g[0]), round(g[1]), 2, 1), g[5])
	for f in fichas:
		if not f.has("h"):
			continue
		var larg := maxf(3.0, absf(cos(f["giro"] * 0.7)) * 13.0)
		var c := Vector2(round(f["x"]), round(f["y"] - f["h"] - 6))
		ci.draw_rect(Rect2(f["x"] - 6, f["y"] - 1, 12, 2), Color(0, 0, 0, 0.35))
		ci.draw_rect(Rect2(c - Vector2(larg / 2 + 1, 9), Vector2(larg + 2, 18)), Color(0.1, 0.12, 0.2))
		ci.draw_rect(Rect2(c - Vector2(larg / 2, 8), Vector2(larg, 16)), Color(0.98, 0.97, 0.9))
		if larg > 8:
			ci.draw_rect(Rect2(c + Vector2(-larg / 2 + 1, -6), Vector2(4, 4)), Color(0.85, 0.25, 0.3))
			for i in 3:
				ci.draw_rect(Rect2(c + Vector2(-larg / 2 + 1, i * 3), Vector2(larg - 3, 1)), Color(0.5, 0.55, 0.65))
	if lendo():
		var alvo := Vector2(x + dist - 47, v_y - 29)
		ci.draw_arc(alvo, 14, 0, TAU, 24, Color(1.0, 0.85, 0.4), 2.0)
		ci.draw_arc(alvo, 18, -PI / 2, -PI / 2 + TAU * leitura / TEMPO_LETRA, 24, Color(0.5, 1.0, 0.8), 2.0)
	ci.draw_rect(Rect2(x + dist - 52, v_y - 33, 7, 8), Color(0.95, 0.95, 0.92))
	ci.draw_rect(Rect2(x + dist - 52, v_y - 33, 7, 2), Color(0.2, 0.35, 0.8))


func _texto(ci: CanvasItem, p: Vector2, s: String, tam: int, cor: Color, larg := -1.0, onde := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var f := ThemeDB.fallback_font
	ci.draw_string_outline(f, p, s, onde, larg, tam, 5, Color(0.02, 0.03, 0.07, 0.95))
	ci.draw_string(f, p, s, onde, larg, tam, cor)


func _desenhar_hud(ci: CanvasItem) -> void:
	if not correndo:
		return
	var f := ThemeDB.fallback_font
	# placa: as letras aparecem conforme são lidas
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
	var dica := ""
	if lidas < placa.length():
		if lendo():
			dica = "Anotando... fique atrás dele!"
		elif dist >= DIST_LER:
			dica = "Acelere para ler a placa"
		else:
			dica = "Entre na mesma faixa que ele"
	_texto(ci, o + Vector2(0, 62), dica, 11, Color(1.0, 0.9, 0.55), 184, HORIZONTAL_ALIGNMENT_CENTER)
	_texto(ci, Vector2(10, 20), "Fichas: %d" % pegas, 14, Color(0.75, 1.0, 0.95))
	_texto(ci, Vector2(10, 36), "Distância: %d m" % int(dist / 14.0), 11, Color(1.0, 0.55, 0.5) if dist > 480 else Color(0.85, 0.9, 0.95))
	# tempo que falta até o túnel
	ci.draw_rect(Rect2(440, 14, 130, 5), Color(0.05, 0.06, 0.1, 0.85))
	ci.draw_rect(Rect2(440, 14, 130.0 * t / DURACAO, 5), Color(0.95, 0.4, 0.45))
	_texto(ci, Vector2(440, 32), "Túnel", 10, Color(0.85, 0.9, 0.95), 130, HORIZONTAL_ALIGNMENT_RIGHT)
	if dist > 490.0:  # saiu da tela: seta na faixa dele
		var y := v_y - 30
		ci.draw_colored_polygon(PackedVector2Array([Vector2(612, y - 9), Vector2(630, y), Vector2(612, y + 9)]), Color(1.0, 0.4, 0.45))
	_desenhar_fala(ci)
	for a in _avisos:
		_texto(ci, Vector2(0, 110 - a[2] * 8.0), a[0], 18, Color(a[1], 1.0 - maxf(0.0, a[2] - 1.1) * 2.0), 640, HORIZONTAL_ALIGNMENT_CENTER)
	if _toque:
		var usados := _dedos.values()
		var b := _botoes()
		for nome in b:
			var r: Rect2 = b[nome]
			ci.draw_rect(r, Color(0.1, 0.5, 0.52, 0.75) if nome in usados else Color(0.04, 0.07, 0.11, 0.55))
			ci.draw_rect(r, Color(0.4, 0.95, 0.9, 0.8), false, 1.0)
			_texto(ci, r.position + Vector2(0, 36), nome, 12, Color.WHITE, r.size.x, HORIZONTAL_ALIGNMENT_CENTER)
