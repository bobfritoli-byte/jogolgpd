extends CanvasLayer
## Caixa de diálogo com retrato, texto digitado e escolhas.
## Uso: await Jogo.dialogo.falar([["Bia", "texto"], ...])
## Quem fala "Pensamento" não fala: o texto vai para o balãozinho do detetive.
##      var i: int = await Jogo.dialogo.escolher("Íris", "Pergunta?", ["a", "b"])

signal _avancar
signal _escolheu(indice: int)

const PERSONAGENS := {
	"Detetive": {"cor": Color(0.96, 0.42, 0.44), "pasta": "detetive"},
	"Bia": {"cor": Color(0.55, 0.8, 1.0), "pasta": "recepcionista"},
	"Íris": {"cor": Color(0.55, 0.95, 0.62), "pasta": "informante"},
	"Sujeito de capuz": {"cor": Color(1.0, 0.38, 0.85), "pasta": "golpista"},
	"Juliana": {"cor": Color(1.0, 0.78, 0.45), "pasta": "juliana"},
	"Dona Lourdes": {"cor": Color(1.0, 0.72, 0.78), "imagem": "historia/lourdes"},
	"Tião": {"cor": Color(0.62, 0.9, 0.7), "imagem": "historia/tiao"},
	"Célia": {"cor": Color(0.95, 0.62, 0.62), "imagem": "historia/celia"},
	"Seu Nestor": {"cor": Color(0.85, 0.8, 0.6), "pasta": ""},
	"Beto": {"cor": Color(1.0, 0.55, 0.45), "pasta": ""},
	"Ivone": {"cor": Color(0.65, 0.75, 1.0), "pasta": ""},
	"Zaíra": {"cor": Color(0.82, 0.62, 1.0), "imagem": "historia/zaira_rosto"},
	"Rodgers": {"cor": Color(0.5, 0.72, 1.0), "imagem": "historia/rodgers_rosto"},
	"Otávio": {"cor": Color(0.72, 0.82, 0.70), "imagem": "historia/rosto/gerente"},
	"Jéferson": {"cor": Color(1.0, 0.58, 0.48), "imagem": "historia/rosto/jeferson"},
	"Dona Cida": {"cor": Color(1.0, 0.85, 0.55), "imagem": "historia/rosto/cida"},
	"Seu Jair": {"cor": Color(0.70, 0.78, 0.92), "imagem": "historia/rosto/vigia"},
	"Conta Corrente": {"cor": Color(0.85, 0.62, 1.0), "imagem": "historia/rosto/corrente"},
	"Ajudante nº 1": {"cor": Color(0.45, 0.75, 1.0), "imagem": "historia/rosto/ajudante_a"},
	"Ajudante nº 2": {"cor": Color(1.0, 0.55, 0.95), "imagem": "historia/rosto/ajudante_b"},
	"Voz no telefone": {"cor": Color(1.0, 0.38, 0.85), "pasta": ""},
	"Botelho": {"cor": Color(0.55, 0.95, 0.60), "imagem": "historia/rosto/botelho"},
	"Suélen": {"cor": Color(1.0, 0.55, 0.78), "imagem": "historia/rosto/suelen"},
	"Neide": {"cor": Color(0.95, 0.82, 0.55), "imagem": "historia/rosto/neide"},
	"Wellington": {"cor": Color(0.60, 0.80, 1.0), "imagem": "historia/rosto/wellington"},
	"Priscila": {"cor": Color(0.55, 0.92, 0.75), "imagem": "historia/rosto/priscila"},
	"Seu Gilberto": {"cor": Color(0.82, 0.80, 0.92), "imagem": "historia/rosto/gilberto"},
	"Seu Anselmo": {"cor": Color(0.85, 0.75, 0.55), "imagem": "historia/rosto/anselmo"},
	"Irene": {"cor": Color(0.92, 0.88, 0.72), "imagem": "historia/rosto/irene"},
	"Amina": {"cor": Color(0.62, 0.86, 0.92), "imagem": "historia/rosto/amina"},
	"Davi": {"cor": Color(0.55, 0.85, 1.0), "imagem": "historia/rosto/davi"},
	"Ademir": {"cor": Color(1.0, 0.55, 0.50), "imagem": "historia/rosto/ademir"},
	"Passageira": {"cor": Color(0.85, 0.80, 0.92), "imagem": "historia/rosto/pedestre_a"},
	"Zaíra, na cabine": {"cor": Color(0.82, 0.62, 1.0), "imagem": "historia/zaira_rosto"},
	"Zaíra, na fita": {"cor": Color(0.82, 0.62, 1.0), "imagem": "historia/zaira_rosto"},
	"Dona Lourdes, na fita": {"cor": Color(1.0, 0.72, 0.78), "imagem": "historia/lourdes"},
	"Voz igual à dela": {"cor": Color(1.0, 0.45, 0.60), "pasta": ""},
	"Norberto": {"cor": Color(0.80, 0.84, 1.0), "imagem": "historia/rosto/norberto"},
	"Dr. Couto": {"cor": Color(0.70, 0.78, 0.95), "imagem": "historia/rosto/couto"},
	"Motorista": {"cor": Color(0.90, 0.88, 0.80), "imagem": "historia/rosto/porteiro"},
	"Violeta": {"cor": Color(0.80, 0.55, 1.0), "imagem": "historia/rosto/violeta"},
	"Voz igual à sua": {"cor": Color(1.0, 0.38, 0.85), "pasta": "detetive"},
	"Teclado": {"cor": Color(0.5, 1.0, 0.9), "pasta": ""},
	"Louro": {"cor": Color(0.55, 1.0, 0.45), "pasta": ""},
	"Camila 01": {"cor": Color(0.55, 0.95, 1.0), "pasta": ""},
	"Delegada Helena": {"cor": Color(0.70, 0.80, 1.0), "imagem": "historia/rosto/helena"},
	"Rádio": {"cor": Color(1.0, 0.80, 0.45), "pasta": ""},
}
const VELOCIDADE := 55.0

var _painel: PanelContainer
var _retrato: TextureRect
var _moldura: PanelContainer
var _nome: Label
var _texto: Label
var _opcoes: VBoxContainer
var _seta: Label
var _digitando := false
var _esperando_escolha := false
var _t := 0.0
var _retratos := {}
var nuvem: Nuvem


func _ready() -> void:
	layer = 20
	visible = false
	_painel = PanelContainer.new()
	_painel.anchor_left = 0.0
	_painel.anchor_right = 1.0
	_painel.anchor_top = 1.0
	_painel.anchor_bottom = 1.0
	_painel.offset_left = 8
	_painel.offset_right = -8
	_painel.offset_top = -8
	_painel.offset_bottom = -8
	_painel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_painel)

	nuvem = Nuvem.new()
	nuvem.visible = false
	add_child(nuvem)

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	_painel.add_child(linha)

	_moldura = PanelContainer.new()
	_moldura.add_theme_stylebox_override("panel", Jogo.caixa(Color(0.09, 0.1, 0.16), Color(0.3, 0.3, 0.4)))
	_moldura.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	linha.add_child(_moldura)
	_retrato = TextureRect.new()
	_retrato.custom_minimum_size = Vector2(60, 56)
	_retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_retrato.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_moldura.add_child(_retrato)

	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.add_theme_constant_override("separation", 3)
	linha.add_child(coluna)
	_nome = Label.new()
	_nome.add_theme_font_size_override("font_size", 12)
	coluna.add_child(_nome)
	_texto = Label.new()
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(0, 46)
	_texto.add_theme_font_size_override("font_size", 12)
	coluna.add_child(_texto)
	_opcoes = VBoxContainer.new()
	_opcoes.add_theme_constant_override("separation", 3)
	_opcoes.visible = false
	coluna.add_child(_opcoes)
	_seta = Label.new()
	_seta.text = "clique ou E »"
	_seta.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_seta.add_theme_font_size_override("font_size", 9)
	_seta.add_theme_color_override("font_color", Color(0.5, 0.75, 0.75))
	coluna.add_child(_seta)


func _retrato_de(pasta: String) -> Texture2D:
	if pasta == "":
		return null
	if not _retratos.has(pasta):
		var a := AtlasTexture.new()
		a.atlas = load("res://assets/%s.png" % (pasta if "/" in pasta else "personagens/%s/south" % pasta))
		a.region = Rect2(17, 0, 30, 28)
		_retratos[pasta] = a
	return _retratos[pasta]


func _mostrar(quem: String, texto: String) -> void:
	var info: Dictionary = PERSONAGENS.get(quem, {"cor": Color(0.85, 0.85, 0.7), "pasta": ""})
	var tex := _retrato_de(info.get("imagem", info.get("pasta", "")))
	_moldura.visible = tex != null
	_retrato.texture = tex
	_nome.text = "" if quem == "Narrador" else quem
	_nome.visible = quem != "Narrador"
	_nome.add_theme_color_override("font_color", info["cor"])
	_texto.text = texto
	_texto.visible_characters = 0
	_t = 0.0
	_digitando = true
	nuvem.visible = quem == "Pensamento"
	_painel.visible = not nuvem.visible
	if nuvem.visible:
		nuvem.letras = 0
		nuvem.escrever(texto)
	_seta.modulate.a = 0.0


func _fim_digitacao() -> void:
	_digitando = false
	_texto.visible_characters = -1
	nuvem.letras = -1
	_seta.modulate.a = 1.0


func _process(delta: float) -> void:
	if not visible:
		return
	if _digitando:
		_t += delta * VELOCIDADE
		var n := int(_t)
		if n != _texto.visible_characters:
			if n % 3 == 0:
				Jogo.som("tecla", -8.0)
			_texto.visible_characters = n
			nuvem.letras = n
		if n >= _texto.text.length():
			_fim_digitacao()
	elif not _esperando_escolha:
		_seta.modulate.a = 0.5 + 0.5 * sin(Time.get_ticks_msec() / 180.0)


func _input(ev: InputEvent) -> void:
	if not visible:
		return
	if _esperando_escolha:
		if ev is InputEventKey and ev.pressed and not ev.echo:
			var k: int = ev.physical_keycode - KEY_1
			if k >= 0 and k < _opcoes.get_child_count():
				get_viewport().set_input_as_handled()
				_escolheu.emit(k)
		return
	var apertou := ev.is_action_pressed("interagir")
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		apertou = true
	if apertou:
		get_viewport().set_input_as_handled()
		if _digitando:
			_fim_digitacao()
		else:
			_avancar.emit()


func falar(linhas: Array) -> void:
	Jogo.bloquear()
	visible = true
	_opcoes.visible = false
	for l in linhas:
		_mostrar(l[0], l[1])
		await _avancar
		Jogo.som("blip", -10.0)
	visible = false
	Jogo.liberar()


func escolher(quem: String, pergunta: String, opcoes: Array) -> int:
	Jogo.bloquear()
	visible = true
	_mostrar(quem, pergunta)
	_fim_digitacao()
	_seta.modulate.a = 0.0
	_esperando_escolha = true
	for c in _opcoes.get_children():
		c.queue_free()
	for i in opcoes.size():
		var b := Button.new()
		b.text = "%d. %s" % [i + 1, opcoes[i]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(func(): _escolheu.emit(i))
		_opcoes.add_child(b)
	_opcoes.visible = true
	await get_tree().process_frame
	(_opcoes.get_child(0) as Button).grab_focus()
	var r: int = await _escolheu
	_esperando_escolha = false
	_opcoes.visible = false
	for c in _opcoes.get_children():
		c.queue_free()
	visible = false
	Jogo.som("blip")
	Jogo.liberar()
	return r
