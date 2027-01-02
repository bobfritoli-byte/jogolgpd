extends Node2D
## Academia: o quadro de investigação do escritório. Cada caso é uma foto presa
## na cortiça; os resolvidos levam carimbo. Um toque escolhe, outro abre.

const SINOPSES := {
	2: "Depois de um vazamento, toda a cidade recebe o mesmo SMS com um link. É aviso ou armadilha?",
	3: "O \"suporte de TI\" ligou para a clínica e pediu um código. O que veio depois não foi suporte.",
	4: "O exame \"deu alteração grave\", diz o WhatsApp, e a solução urgente custa R$ 280 por Pix.",
	5: "Uma da manhã, a mãe da Bia na UTI, e o telefone toca: é o \"médico\", com pressa.",
	6: "30% de desconto para quitar o plano hoje. O boleto tem até o número do contrato certo.",
	7: "Um cartaz oferece exames grátis por QR code. O cadastro pede muito mais do que devia.",
	8: "Sexta à noite na recepção do hospital: um golpe atrás do outro, e a fila não para.",
	9: "O reembolso saiu! Só falta pagar uma pequena taxa antes de receber.",
	10: "Lara liga chorando, e a voz é dela. Mas será que é ela mesmo?",
	11: "O diretor-geral pede a planilha de pacientes por vídeo. O rosto é dele. O pedido, não.",
}
## A perseguição 2D, que termina no boletim. Entra no quadro como caso extra:
## tem carimbo, mas não conta no "x de 10".
const EXTRA := 100
const COLUNAS := 6
const TAM := Vector2(94, 104)
const FOTO := Rect2(5, 5, 84, 53)

var escolhido := 0
var _cartoes := {}
var _escolhido_em := 0
var _det_titulo: Label
var _det_texto: Label
var _abrir: Button


func _ready() -> void:
	Jogo.ambiente(-12.0)
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var cortica: Texture2D = load("res://assets/menu/cortica.png")
	var ids := ordem()
	ids.append(EXTRA)
	var fundo := Control.new()
	fundo.size = Vector2(640, 360)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.draw.connect(func():
		fundo.draw_rect(Rect2(0, 0, 640, 360), Color(0.1, 0.13, 0.14))
		fundo.draw_rect(Rect2(8, 30, 624, 252), Color(0.2, 0.11, 0.07))
		fundo.draw_rect(Rect2(10, 32, 620, 248), Color(0.4, 0.23, 0.13))
		fundo.draw_rect(Rect2(15, 37, 610, 238), Color(0.14, 0.08, 0.05))
		fundo.draw_texture_rect(cortica, Rect2(17, 39, 606, 234), true, Color(0.82, 0.8, 0.84))
		for i in 6:  # sombra da moldura na cortiça
			fundo.draw_rect(Rect2(17, 39 + i, 606, 1), Color(0, 0, 0, 0.3 - i * 0.05)))
	ui.add_child(fundo)
	var vago := _lugar(ids.size())  # bilhete no lugar do próximo caso
	fundo.draw.connect(func():
		fundo.draw_set_transform(vago + Vector2(14, 20), 0.07)
		fundo.draw_rect(Rect2(2, 3, 62, 58), Color(0, 0, 0, 0.3))
		fundo.draw_rect(Rect2(0, 0, 62, 58), Color(0.95, 0.85, 0.42))
		fundo.draw_string(ThemeDB.fallback_font, Vector2(0, 22), "Próximo", HORIZONTAL_ALIGNMENT_CENTER, 62, 11, Color(0.25, 0.2, 0.1))
		fundo.draw_string(ThemeDB.fallback_font, Vector2(0, 47), "caso?", HORIZONTAL_ALIGNMENT_CENTER, 62, 15, Color(0.7, 0.12, 0.15))
		fundo.draw_set_transform(Vector2.ZERO))

	for i in ids.size():
		_cartao(ui, ids[i], i)
	var fios := Control.new()
	fios.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fios.size = Vector2(640, 360)
	fios.draw.connect(func():
		for i in ids.size() - 1:
			if i % COLUNAS == COLUNAS - 1:
				continue  # um fio por fileira, para não riscar os títulos
			var a := _alfinete(i)
			var b := _alfinete(i + 1)
			var pontos := PackedVector2Array()
			for k in 13:
				var t := k / 12.0
				pontos.append(a.lerp(b, t) + Vector2(0, sin(PI * t) * 5.0))
			for k in pontos.size():
				pontos[k] += Vector2(1, 2)
			fios.draw_polyline(pontos, Color(0, 0, 0, 0.3), 1.5)
			for k in pontos.size():
				pontos[k] -= Vector2(1, 2)
			fios.draw_polyline(pontos, Color(0.85, 0.13, 0.18), 1.5)
		for i in ids.size():
			var p := _alfinete(i)
			var c := Color(0.3, 0.85, 0.5) if Jogo.melhores.has(ids[i]) else Color(0.95, 0.75, 0.2)
			fios.draw_circle(p + Vector2(1, 2), 3.5, Color(0, 0, 0, 0.4))
			fios.draw_circle(p, 3.5, c)
			fios.draw_circle(p - Vector2(1, 1), 1.2, Color(1, 1, 1, 0.8)))
	ui.add_child(fios)

	var topo := _texto(ui, "ACADEMIA", 17, Vector2(12, 3), Color(0.55, 0.95, 0.92))
	topo.size.x = 200
	var feitos := ordem().filter(func(c): return Jogo.melhores.has(c)).size()
	var prog := _texto(ui, "%d de %d casos resolvidos" % [feitos, ordem().size()], 12, Vector2(428, 7), Color(1, 0.85, 0.35))
	prog.size.x = 200
	prog.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_det_titulo = _texto(ui, "", 14, Vector2(14, 288), Color(1, 0.62, 0.66))
	_det_titulo.size.x = 450
	_det_texto = _texto(ui, "", 11, Vector2(14, 309), Color(0.88, 0.93, 0.95))
	_det_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_det_texto.size = Vector2(452, 44)
	_abrir = Button.new()
	_abrir.position = Vector2(480, 288)
	_abrir.size = Vector2(150, 34)
	_abrir.add_theme_font_size_override("font_size", 13)
	Abertura.destacar(_abrir)
	_abrir.pressed.connect(func(): _jogar(escolhido))
	ui.add_child(_abrir)
	var voltar := Button.new()
	voltar.text = "Voltar ao início"
	voltar.position = Vector2(480, 326)
	voltar.size = Vector2(150, 26)
	voltar.add_theme_font_size_override("font_size", 11)
	voltar.pressed.connect(_voltar)
	ui.add_child(voltar)

	# começa no próximo caso ainda sem carimbo
	var abertos := ids.filter(func(c): return not Jogo.melhores.has(c))
	var alvo: int = abertos[0] if not abertos.is_empty() else ids[0]
	escolher(alvo)
	_cartoes[alvo].grab_focus.call_deferred()


static func ordem() -> Array:
	var ids: Array = Jogo.casos.keys()
	ids.sort()
	return ids


func _lugar(i: int) -> Vector2:
	return Vector2(20 + (i % COLUNAS) * 101.5, 46 + (i / COLUNAS) * 115 + [0, 5, 1, 6, 2, 4][i % COLUNAS])


func _alfinete(i: int) -> Vector2:
	return _lugar(i) + Vector2(TAM.x / 2.0, 3)


func _texto(pai: Node, t: String, tam: int, onde: Vector2, cor: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.position = onde
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	return l


func _cartao(pai: Node, c: int, i: int) -> void:
	var b := Button.new()
	b.position = _lugar(i)
	b.size = TAM
	b.pivot_offset = Vector2(TAM.x / 2.0, 3)
	b.rotation = [-0.03, 0.025, -0.015, 0.035, -0.03, 0.02, 0.03, -0.025, 0.02, -0.03, 0.03, 0.0][i % 12]
	for estado in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(estado, StyleBoxEmpty.new())
	var foto: Texture2D = null
	var arquivo := "res://assets/menu/extra.png" if c == EXTRA else "res://assets/menu/caso%02d.png" % c
	if ResourceLoader.exists(arquivo):
		foto = load(arquivo)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	b.draw.connect(func(): _desenhar_cartao(b, c, i, foto))
	b.focus_entered.connect(escolher.bind(c))
	b.pressed.connect(func():
		# o toque que acabou de escolher não abre; o seguinte (ou o Enter) abre
		if c == escolhido and Time.get_ticks_msec() - _escolhido_em > 350:
			_jogar(c)
		else:
			escolher(c))
	pai.add_child(b)
	_cartoes[c] = b


func _desenhar_cartao(b: Button, c: int, i: int, foto: Texture2D) -> void:
	var f := ThemeDB.fallback_font
	var r := Rect2(Vector2.ZERO, TAM)
	b.draw_rect(Rect2(3, 4, TAM.x, TAM.y), Color(0, 0, 0, 0.35))
	b.draw_rect(r, Color(0.95, 0.94, 0.88) if b.is_hovered() or c == escolhido else Color(0.84, 0.83, 0.78))
	b.draw_rect(FOTO, Color(0.12, 0.12, 0.18))
	if foto:
		b.draw_texture_rect(foto, FOTO, false)
	b.draw_rect(FOTO, Color(0, 0, 0, 0.35), false, 1.0)
	var w := 36.0 if c == EXTRA else 17.0
	b.draw_rect(Rect2(5, 46, w, 12), Color(0.85, 0.5, 0.05) if c == EXTRA else Color(0.75, 0.13, 0.17))
	b.draw_string(f, Vector2(5, 56), "EXTRA" if c == EXTRA else str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, w, 10, Color.WHITE)
	b.draw_multiline_string(f, Vector2(3, 72), "A Fuga do Vazador" if c == EXTRA else str(Jogo.casos[c]["nome"]), HORIZONTAL_ALIGNMENT_CENTER, TAM.x - 6, 10, 2, Color(0.12, 0.13, 0.22))
	if Jogo.melhores.has(c):
		b.draw_set_transform(Vector2(47, 33), -0.24)
		b.draw_rect(Rect2(-43, -11, 86, 20), Color(0.95, 0.93, 0.88, 0.78))
		b.draw_rect(Rect2(-43, -11, 86, 20), Color(0.78, 0.1, 0.15), false, 2.0)
		b.draw_string(f, Vector2(-43, 4), "RESOLVIDO", HORIZONTAL_ALIGNMENT_CENTER, 86, 13, Color(0.78, 0.1, 0.15))
		b.draw_set_transform(Vector2.ZERO)
	if c == escolhido:
		b.draw_rect(r.grow(2), Color(0.35, 1.0, 0.95), false, 2.0)


func escolher(c: int) -> void:
	if c == escolhido:
		return
	escolhido = c
	_escolhido_em = Time.get_ticks_msec()
	if c == EXTRA:
		_det_titulo.text = "Caso extra · A Fuga do Vazador"
		_det_texto.text = "Persiga o vazador de moto pela rua, anote a placa e registre o boletim de ocorrência."
	else:
		var d: Dictionary = Jogo.casos[c]
		_det_titulo.text = d["titulo"]
		_det_texto.text = str(SINOPSES.get(c, d.get("foco", "")))
	if Jogo.melhores.has(c):
		_det_texto.text += "  Sua melhor nota: %d." % int(Jogo.melhores[c])
	_abrir.text = "Rever o caso" if Jogo.melhores.has(c) else "Investigar"
	for x in _cartoes.values():
		x.queue_redraw()


func _jogar(c: int) -> void:
	Jogo.som("blip")
	Jogo.ambiente(-4.0)
	if c == EXTRA:
		Perseguicao3D.veio_daqui = false
		Jogo.ir("res://cenas/Perseguicao.tscn")
		return
	Jogo.caso = c
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])


func _voltar() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Titulo.tscn")
