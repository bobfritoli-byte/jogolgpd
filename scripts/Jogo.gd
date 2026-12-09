extends Node
## Autoload: estado do caso, pontuação, caderno de pistas, sons gerados
## por código, tema visual, transição entre cenas e avisos rápidos.

signal caderno_mudou

## Pontuação máxima de cada parte do caso (soma = 195, mostrada em %).
const MAXIMOS := {
	"telao": 5,
	"golpista": 10,
	"cartaz": 5,
	"lupa": 60,
	"quiz": 40,
	"acao": 75,
}
const NOMES := {
	"telao": "Leu a notícia do vazamento",
	"golpista": "Recusou a \"consulta\" de dados vazados",
	"cartaz": "Entendeu por que dado de saúde é sensível",
	"lupa": "Lupa: sinais de golpe no SMS",
	"quiz": "Perguntas da analista de segurança",
	"acao": "Atue rapidamente",
}
const FONTE := "Conteúdo baseado no fascículo \"Vazamento de Dados\" da Cartilha de Segurança para Internet (CERT.br/NIC.br, 2024), cartilha.cert.br, licença Creative Commons. Não é material oficial do CERT.br nem da ANPD."

var pontos := {}
var caderno: Array = []
var flags := {}
var perdidas: Array = []
var bloqueios := 0
var toque_eixo := 0.0

var tema: Theme
var dialogo: Node
var _livre_a_partir := 0
var _fade: ColorRect
var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _sons := {}
var _players: Array = []
var _proximo_player := 0
var _chuva: AudioStreamPlayer
var _musica: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_criar_acoes()
	tema = _criar_tema()
	get_tree().root.theme = tema  # o mesmo tema também está salvo em res://tema.tres (gui/theme/custom)

	var camada := CanvasLayer.new()
	camada.layer = 100
	add_child(camada)
	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", caixa(Color(0.1, 0.16, 0.12, 0.95), Color(0.5, 0.95, 0.6)))
	_toast.position = Vector2(400, 30)
	_toast.modulate.a = 0.0
	camada.add_child(_toast)
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 10)
	_toast.add_child(_toast_label)

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(_fade)

	dialogo = preload("res://scripts/Dialogo.gd").new()
	add_child(dialogo)
	_criar_sons()


# ---------------------------------------------------------------- estado

func reiniciar() -> void:
	pontos.clear()
	caderno.clear()
	flags.clear()
	perdidas.clear()
	bloqueios = 0
	caderno_mudou.emit()


func registrar(categoria: String, valor: int) -> void:
	pontos[categoria] = clampi(valor, 0, int(MAXIMOS[categoria]))


func total() -> int:
	var t := 0
	for k in pontos:
		t += int(pontos[k])
	return t


func maximo() -> int:
	var t := 0
	for k in MAXIMOS:
		t += int(MAXIMOS[k])
	return t


func nota() -> int:
	return int(round(100.0 * total() / maximo()))


func anotar(id: String, titulo: String, texto: String, silencioso := false) -> void:
	for e in caderno:
		if e["id"] == id:
			return
	caderno.append({"id": id, "titulo": titulo, "texto": texto})
	caderno_mudou.emit()
	if not silencioso:
		som("anotar")
		aviso("Anotado no caderno: " + titulo)


func bloquear() -> void:
	bloqueios += 1


func liberar() -> void:
	bloqueios = maxi(0, bloqueios - 1)
	_livre_a_partir = Engine.get_process_frames() + 2


func pode_agir() -> bool:
	return bloqueios == 0 and Engine.get_process_frames() >= _livre_a_partir


# ---------------------------------------------------------------- cenas

func ir(caminho: String) -> void:
	bloquear()
	var t := create_tween()
	t.tween_property(_fade, "color:a", 1.0, 0.45)
	await t.finished
	get_tree().change_scene_to_file(caminho)
	bloqueios = 0
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_fade, "color:a", 0.0, 0.5)


func aviso(texto: String, cor := Color(0.5, 0.95, 0.6)) -> void:
	_toast_label.text = texto
	_toast.add_theme_stylebox_override("panel", caixa(Color(0.05, 0.08, 0.1, 0.95), cor))
	_toast.reset_size()
	_toast.position = Vector2(634.0 - _toast.size.x, 30.0)
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)


# ---------------------------------------------------------------- entrada

func _criar_acoes() -> void:
	var mapa := {
		"esquerda": [KEY_A, KEY_LEFT],
		"direita": [KEY_D, KEY_RIGHT],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"caderno": [KEY_TAB, KEY_C],
	}
	for acao in mapa:
		if not InputMap.has_action(acao):
			InputMap.add_action(acao)
		for k in mapa[acao]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(acao, ev)


# ---------------------------------------------------------------- visual

func caixa(fundo: Color, borda: Color, largura := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_corner_radius_all(3)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s


func _criar_tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 12
	var borda := Color(0.27, 0.82, 0.78)
	t.set_stylebox("panel", "Panel", caixa(Color(0.04, 0.06, 0.1, 0.95), borda))
	t.set_stylebox("panel", "PanelContainer", caixa(Color(0.04, 0.06, 0.1, 0.95), borda))
	t.set_stylebox("normal", "Button", caixa(Color(0.07, 0.11, 0.15), Color(0.2, 0.48, 0.5)))
	t.set_stylebox("hover", "Button", caixa(Color(0.1, 0.2, 0.25), borda))
	t.set_stylebox("pressed", "Button", caixa(Color(0.05, 0.3, 0.32), borda))
	t.set_stylebox("focus", "Button", caixa(Color(0, 0, 0, 0), Color(0.95, 0.4, 0.45), 1))
	t.set_stylebox("disabled", "Button", caixa(Color(0.05, 0.06, 0.07), Color(0.18, 0.2, 0.22)))
	t.set_color("font_color", "Button", Color(0.86, 0.95, 0.95))
	t.set_color("font_hover_color", "Button", Color(1, 1, 1))
	t.set_color("font_focus_color", "Button", Color(1, 1, 1))
	t.set_color("font_disabled_color", "Button", Color(0.42, 0.47, 0.48))
	t.set_color("font_color", "Label", Color(0.88, 0.93, 0.95))
	t.set_color("default_color", "RichTextLabel", Color(0.88, 0.93, 0.95))
	return t


# ---------------------------------------------------------------- som
# Todos os sons são sintetizados aqui: nenhum arquivo de áudio externo.

func som(nome: String, volume_db := 0.0) -> void:
	if not _sons.has(nome):
		return
	var p: AudioStreamPlayer = _players[_proximo_player]
	_proximo_player = (_proximo_player + 1) % _players.size()
	p.stream = _sons[nome]
	p.volume_db = volume_db
	p.play()


func ambiente(chuva_db: float, musica := true) -> void:
	if not _chuva.playing:
		_chuva.play()
	_chuva.volume_db = chuva_db
	if musica and not _musica.playing:
		_musica.play()


func _wav(a: PackedFloat32Array, taxa := 22050, loop := false) -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(a.size() * 2)
	for i in a.size():
		b.encode_s16(i * 2, int(clampf(a[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = taxa
	w.stereo = false
	w.data = b
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = a.size()
	return w


func _tom(notas: Array, dur: float, forma := "seno", vol := 0.35) -> AudioStreamWAV:
	var taxa := 22050
	var n := int(dur * taxa)
	var a := PackedFloat32Array()
	for f in notas:
		for i in n:
			var t := float(i) / taxa
			var env := minf(1.0, i / 120.0) * exp(-4.0 * t / dur)
			var fase := fmod(t * float(f), 1.0)
			var v := sin(TAU * fase)
			if forma == "quadrada":
				v = 1.0 if fase < 0.5 else -1.0
				v *= 0.5
			a.append(v * env * vol)
	return _wav(a, taxa)


func _criar_sons() -> void:
	for i in 5:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	var taxa := 22050
	var rng := RandomNumberGenerator.new()
	rng.seed = 7

	# Chuva: ruído filtrado com cruzamento no fim para o loop não estalar.
	var n := taxa * 4
	var c := PackedFloat32Array()
	c.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var pingo := 0.0
	for i in n:
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.3
		lp2 += (lp - lp2) * 0.45
		if rng.randf() < 0.0012:
			pingo = rng.randf_range(0.15, 0.4)
		pingo *= 0.985
		c[i] = lp2 * 0.75 + pingo * sin(i * 0.9)
	var cruz := 3000
	for i in cruz:
		var k := float(i) / cruz
		c[i] = c[i] * k + c[n - cruz + i] * (1.0 - k)
	c.resize(n - cruz)
	_chuva = AudioStreamPlayer.new()
	_chuva.stream = _wav(c, taxa, true)
	add_child(_chuva)

	# Trilha: drone noir de 8 s com frequências que fecham ciclos inteiros.
	var m := PackedFloat32Array()
	var dur := 8.0
	m.resize(int(taxa * dur))
	for i in m.size():
		var t := float(i) / taxa
		var lfo1 := 0.6 + 0.4 * sin(TAU * 0.125 * t)
		var lfo2 := 0.5 + 0.5 * sin(TAU * 0.25 * t + 1.0)
		var v := sin(TAU * 55.0 * t) * 0.5 * lfo1
		v += sin(TAU * 82.5 * t) * 0.3 * lfo2
		v += sin(TAU * 131.25 * t) * 0.12 * (1.0 - lfo1 * 0.5)
		v += sin(TAU * 196.875 * t) * 0.05 * lfo2
		m[i] = v * 0.22
	_musica = AudioStreamPlayer.new()
	_musica.stream = _wav(m, taxa, true)
	_musica.volume_db = -6.0
	# Se existir uma trilha em arquivo (ex.: feita no Gemini), ela substitui o drone.
	for caminho in ["res://assets/musica/fundo.ogg", "res://assets/musica/fundo.mp3"]:
		if ResourceLoader.exists(caminho):
			var trilha = load(caminho)
			trilha.loop = true
			_musica.stream = trilha
			_musica.volume_db = -12.0
			break
	add_child(_musica)

	_sons["blip"] = _tom([880], 0.05, "quadrada", 0.18)
	_sons["tecla"] = _tom([1500], 0.012, "quadrada", 0.08)
	_sons["acerto"] = _tom([660, 990], 0.08, "seno", 0.4)
	_sons["erro"] = _tom([220, 150], 0.11, "quadrada", 0.3)
	_sons["anotar"] = _tom([523, 659, 784], 0.07, "seno", 0.35)
	_sons["vitoria"] = _tom([523, 659, 784, 1046], 0.13, "seno", 0.4)
	var porta := PackedFloat32Array()
	var f := 0.0
	for i in int(taxa * 0.35):
		f += (rng.randf_range(-1.0, 1.0) - f) * 0.08
		porta.append(f * 2.0 * exp(-6.0 * i / (taxa * 0.35)))
	_sons["porta"] = _wav(porta, taxa)
