class_name Ligacao
extends CanvasLayer
## Minigame da ligação ao vivo (Caso 3): o falso suporte liga para a Bia e o
## jogador escolhe o que ela responde, com o relógio correndo.

signal concluido

const TEMPO := 12.0
const RODADAS := [
	{
		"voz": "Bom dia! Aqui é o Rafael, do suporte de TI. Detectamos um problema grave no seu computador.",
		"opcoes": [
			["Me passa seu nome completo e ramal? Vou abrir um chamado e ligar de volta no ramal da TI.", true,
				"Isso! Quem confirma é você, por um canal que VOCÊ procurou: o ramal oficial da TI, que está no mural."],
			["Nossa! Que problema? O que eu faço?", false,
				"Ao entrar no jogo dele, Bia deixa o golpista conduzir a conversa. Primeiro confirme quem está ligando."],
			["Ah, oi Rafael! Pode falar, estou ouvindo.", false,
				"Saber o nome da empresa e dizer um nome qualquer não prova nada. Confirme pelo ramal oficial."],
		],
	},
	{
		"voz": "Não dá tempo de chamado! A Dra. Helena, sua coordenadora, mandou resolver agora, senão o sistema da recepção cai.",
		"opcoes": [
			["Tá bom, não quero problema com a Dra. Helena...", false,
				"Citar a chefia e ameaçar com problemas é engenharia social: pressão para você pular a verificação."],
			["Se é urgente, a TI me liga do ramal interno. Vou confirmar antes.", true,
				"Exato. Urgência não dispensa verificação. Suporte de verdade entende e espera você confirmar."],
			["Então me passa o celular da Dra. Helena para eu falar com ela.", false,
				"O número que o golpista passar é dele mesmo. Confirme só por canais que você já conhece."],
		],
	},
	{
		"voz": "Olha, é simples: você instala um programinha de acesso remoto e eu resolvo tudo daqui.",
		"opcoes": [
			["Qual é o site? Eu instalo, mas fico olhando o que você faz.", false,
				"Acesso remoto dá o controle do computador ao outro lado, com tudo o que você acessa: sistemas, e-mail, dados de pacientes."],
			["Eu instalo, mas só se for rapidinho.", false,
				"Bastam segundos de acesso remoto para copiar dados ou instalar algo malicioso."],
			["Não instalo programa a pedido de quem me ligou.", true,
				"Perfeito. Acesso remoto só com um chamado aberto por você, pela TI oficial."],
		],
	},
	{
		"voz": "Então só me confirma o código de 6 números que chegou no seu celular. É para validar o seu usuário.",
		"opcoes": [
			["O código é só meu. Não passo para ninguém, nem para o suporte.", true,
				"Isso mesmo! O código é a segunda etapa da sua conta: quem tem o código entra como você."],
			["Chegou aqui... é 4, 8, 1...", false,
				"Com o código, o golpista passa pela verificação em duas etapas e entra na conta da Bia."],
			["Te mando o código por WhatsApp, pode ser?", false,
				"Por qualquer canal, o resultado é o mesmo: quem tem o código entra na sua conta."],
		],
	},
	{
		"voz": "Moça, se o sistema cair, a culpa vai ser sua. E não precisa avisar ninguém, tá? É rapidinho.",
		"opcoes": [
			["Tá bom, eu não conto para ninguém.", false,
				"Pedir segredo é para ninguém perceber o golpe. Avisar é exatamente o que a Bia deve fazer."],
			["Vou desligar e avisar a TI e a encarregada de dados agora.", true,
				"Isso! Desligar e avisar logo pelos canais internos: TI (ramal 2020) e a encarregada de dados, a Juliana."],
			["Desculpa, eu vou fazer o que você pediu.", false,
				"A ameaça (\"a culpa vai ser sua\") é pressão. Ninguém é culpado por seguir o processo de segurança."],
		],
	},
]

var rodadas: Array = RODADAS
var categoria := "ligacao"
var tema := "engenharia_social"
## Configuração (casos por roteiro): titulo, instrucao, estado, contato, numero,
## alerta, falante, quem, panico (bool), regra, fim_bom, fim_ruim, notas.
var config := {}
var panico := 0.0
var _barra_panico: ProgressBar
var rodada := -1
var acertos := 0
var erros: Array = []
var _restante := TEMPO
var _respondendo := false
var _ordem: Array = []
var _voz: Label
var _barra: ProgressBar
var _opcoes: VBoxContainer
var _retorno: Label
var _continuar: Button
var _contador: Label
var _relogio: Label
var _inicio := 0.0
var _onda: Node2D


func _ready() -> void:
	layer = 15
	Jogo.bloquear()
	Jogo.esconder_aviso()
	_inicio = Time.get_ticks_msec() / 1000.0
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.02, 0.04, 0.88)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	# telefone em chamada
	var cel := Panel.new()
	cel.position = Vector2(24, 24)
	cel.size = Vector2(190, 312)
	var sc := Jogo.caixa(Color(0.06, 0.07, 0.09), Color(0.35, 0.37, 0.42), 3)
	sc.set_corner_radius_all(16)
	cel.add_theme_stylebox_override("panel", sc)
	add_child(cel)
	var tela := ColorRect.new()
	tela.color = Color(0.08, 0.12, 0.16)
	tela.position = Vector2(8, 14)
	tela.size = Vector2(174, 284)
	cel.add_child(tela)
	var cv := VBoxContainer.new()
	cv.position = Vector2(14, 34)
	cv.size = Vector2(162, 0)
	cv.add_theme_constant_override("separation", 6)
	cel.add_child(cv)
	for item in [[str(config.get("estado", "Chamada em andamento")), 9, Color(0.6, 0.7, 0.75)], [str(config.get("contato", "Suporte TI?")), 16, Color(1, 1, 1)], [str(config.get("numero", "(11) 3090-4417")), 11, Color(1, 0.7, 0.6)]]:
		var l := Label.new()
		l.text = item[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.custom_minimum_size = Vector2(162, 0)
		l.add_theme_font_size_override("font_size", item[1])
		l.add_theme_color_override("font_color", item[2])
		cv.add_child(l)
	_relogio = Label.new()
	_relogio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relogio.custom_minimum_size = Vector2(162, 0)
	_relogio.add_theme_font_size_override("font_size", 10)
	cv.add_child(_relogio)
	_onda = Desenho.new(_desenhar_onda, 0.0, true)
	cel.add_child(_onda)
	var desligar := Panel.new()
	var sd := Jogo.caixa(Color(0.85, 0.2, 0.25), Color(1, 0.5, 0.5))
	sd.set_corner_radius_all(18)
	desligar.add_theme_stylebox_override("panel", sd)
	desligar.position = Vector2(77, 248)
	desligar.size = Vector2(36, 36)
	cel.add_child(desligar)
	var icone := Label.new()
	icone.text = "fim"
	icone.position = Vector2(77, 258)
	icone.size = Vector2(36, 14)
	icone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	icone.add_theme_font_size_override("font_size", 9)
	cel.add_child(icone)
	var aviso := Label.new()
	aviso.text = str(config.get("alerta", "Número externo"))
	aviso.position = Vector2(14, 214)
	aviso.size = Vector2(162, 14)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.add_theme_font_size_override("font_size", 9)
	aviso.add_theme_color_override("font_color", Color(1, 0.55, 0.45))
	cel.add_child(aviso)

	# painel de decisões
	var painel := PanelContainer.new()
	painel.position = Vector2(230, 16)
	painel.custom_minimum_size = Vector2(394, 328)
	add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	painel.add_child(v)
	var topo := HBoxContainer.new()
	v.add_child(topo)
	var t := Label.new()
	t.text = str(config.get("titulo", "LIGAÇÃO AO VIVO"))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	t.add_theme_font_size_override("font_size", 14)
	topo.add_child(t)
	_contador = Label.new()
	_contador.add_theme_color_override("font_color", Color(1, 0.85, 0.35))
	_contador.add_theme_font_size_override("font_size", 11)
	topo.add_child(_contador)
	var instr := Label.new()
	instr.text = str(config.get("instrucao", "Você está ao lado da Bia. Escolha o que ela responde antes que o tempo acabe."))
	instr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instr.custom_minimum_size = Vector2(378, 0)
	instr.add_theme_font_size_override("font_size", 10)
	v.add_child(instr)
	var caixa_voz := PanelContainer.new()
	caixa_voz.add_theme_stylebox_override("panel", Jogo.caixa(Color(0.14, 0.05, 0.12), Color(1.0, 0.38, 0.85)))
	v.add_child(caixa_voz)
	_voz = Label.new()
	_voz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_voz.custom_minimum_size = Vector2(362, 30)
	_voz.add_theme_font_size_override("font_size", 11)
	caixa_voz.add_child(_voz)
	_barra = ProgressBar.new()
	_barra.max_value = TEMPO
	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(378, 6)
	var sb_fundo := StyleBoxFlat.new()
	sb_fundo.bg_color = Color(0.12, 0.13, 0.16)
	var sb_cheio := StyleBoxFlat.new()
	sb_cheio.bg_color = Color(1, 0.6, 0.3)
	_barra.add_theme_stylebox_override("background", sb_fundo)
	_barra.add_theme_stylebox_override("fill", sb_cheio)
	v.add_child(_barra)
	if config.get("panico", false):
		var lp := HBoxContainer.new()
		v.add_child(lp)
		var lt := Label.new()
		lt.text = "Pânico"
		lt.add_theme_font_size_override("font_size", 9)
		lt.add_theme_color_override("font_color", Color(1, 0.5, 0.5))
		lp.add_child(lt)
		_barra_panico = ProgressBar.new()
		_barra_panico.max_value = 100
		_barra_panico.show_percentage = false
		_barra_panico.custom_minimum_size = Vector2(330, 6)
		_barra_panico.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var pf := StyleBoxFlat.new()
		pf.bg_color = Color(0.12, 0.13, 0.16)
		var pc := StyleBoxFlat.new()
		pc.bg_color = Color(0.95, 0.25, 0.3)
		_barra_panico.add_theme_stylebox_override("background", pf)
		_barra_panico.add_theme_stylebox_override("fill", pc)
		lp.add_child(_barra_panico)
	_opcoes = VBoxContainer.new()
	_opcoes.add_theme_constant_override("separation", 4)
	v.add_child(_opcoes)
	_retorno = Label.new()
	_retorno.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_retorno.custom_minimum_size = Vector2(378, 0)
	_retorno.add_theme_font_size_override("font_size", 10)
	v.add_child(_retorno)
	_continuar = Button.new()
	_continuar.text = "Continuar"
	_continuar.visible = false
	_continuar.pressed.connect(continuar)
	v.add_child(_continuar)
	Jogo.som("porta", -6.0)
	continuar()


func _process(delta: float) -> void:
	var s := int(Time.get_ticks_msec() / 1000.0 - _inicio)
	_relogio.text = "%02d:%02d" % [s / 60, s % 60]
	_onda.queue_redraw()
	if not _respondendo:
		return
	_restante -= delta
	_barra.value = maxf(_restante, 0.0)
	if _barra_panico:
		panico = minf(100.0, panico + delta * 2.5)
		_barra_panico.value = panico
	if _restante <= 0.0:
		_resolver(-1)


func _desenhar_onda(ci: CanvasItem) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var forte := 1.0 if _respondendo else 0.3
	for i in 15:
		var h := 4.0 + absf(sin(t * 7.0 + i * 0.9)) * 22.0 * forte
		ci.draw_rect(Rect2(30 + i * 9, 170 - h / 2.0, 5, h), Color(0.4, 1.0, 0.9, 0.8))


## Mostra a próxima fala do golpista (ou o resultado, depois da última).
func continuar() -> void:
	_continuar.visible = false
	rodada += 1
	_contador.text = "Acertos: %d/%d" % [acertos, rodadas.size()]
	for c in _opcoes.get_children():
		c.queue_free()
	if rodada >= rodadas.size():
		_fim()
		return
	var r: Dictionary = rodadas[rodada]
	_voz.text = str(config.get("falante", "Voz no telefone")) + ": " + str(r["voz"])
	_retorno.text = ""
	_ordem = range(r["opcoes"].size())
	_ordem.shuffle()
	for n in _ordem.size():
		var b := Button.new()
		b.text = "%d. %s" % [n + 1, r["opcoes"][_ordem[n]][0]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(378, 0)
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(responder.bind(n))
		_opcoes.add_child(b)
	(_opcoes.get_child(0) as Button).call_deferred("grab_focus")
	_restante = TEMPO
	_barra.value = TEMPO
	_respondendo = true
	Jogo.som("blip")


func _unhandled_input(e: InputEvent) -> void:
	if _respondendo and e is InputEventKey and e.pressed and not e.echo:
		var n: int = e.keycode - KEY_1
		if n >= 0 and n < _ordem.size():
			responder(n)
			get_viewport().set_input_as_handled()


## Botão n na tela (na ordem embaralhada).
func responder(n: int) -> void:
	if _respondendo:
		_resolver(int(_ordem[n]))


## Índice da opção certa da rodada atual (usado pelo teste).
func certa() -> int:
	var ops: Array = rodadas[rodada]["opcoes"]
	for i in ops.size():
		if ops[i][1]:
			return _ordem.find(i)
	return 0


func _resolver(i: int) -> void:
	_respondendo = false
	var r: Dictionary = rodadas[rodada]
	for b in _opcoes.get_children():
		(b as Button).disabled = true
	Jogo.responder("%s.%d" % [categoria, rodada + 1], tema, i >= 0 and r["opcoes"][i][1])
	if i >= 0 and r["opcoes"][i][1]:
		acertos += 1
		Jogo.som("acerto")
		_retorno.add_theme_color_override("font_color", Color(0.5, 0.95, 0.6))
		_retorno.text = "Boa! " + str(r["opcoes"][i][2])
		if _barra_panico:
			panico = maxf(0.0, panico - 15.0)
			_barra_panico.value = panico
	else:
		Jogo.som("erro")
		var certa_txt := ""
		for o in r["opcoes"]:
			if o[1]:
				certa_txt = o[0]
		erros.append(certa_txt)
		_retorno.add_theme_color_override("font_color", Color(1, 0.65, 0.5))
		if _barra_panico:
			panico = minf(100.0, panico + 20.0)
			_barra_panico.value = panico
		var motivo := ("%s hesitou e o golpista continuou pressionando." % str(config.get("quem", "Bia"))) if i < 0 else str(r["opcoes"][i][2])
		_retorno.text = motivo + "\nMelhor resposta: \"" + certa_txt + "\""
	_contador.text = "Acertos: %d/%d" % [acertos, rodadas.size()]
	_continuar.visible = true
	_continuar.call_deferred("grab_focus")


func _fim() -> void:
	_respondendo = false
	_barra.visible = false
	var metade := rodadas.size() / 2.0
	_voz.text = str(config.get("fim_bom", "Ligação encerrada. Bia desligou.")) if acertos > metade else str(config.get("fim_ruim", "Ligação encerrada. Foi por pouco: o golpista quase conseguiu."))
	_retorno.add_theme_color_override("font_color", Color(0.88, 0.93, 0.95))
	_retorno.text = "Você acertou %d de %d respostas.\n\n" % [acertos, rodadas.size()] + str(config.get("regra", "Regra de ouro: suporte de verdade não pede senha nem código, não pede para instalar programa por telefone e não pede segredo. Na dúvida, desligue e ligue você no ramal oficial."))
	_continuar.text = "Concluir"
	_continuar.visible = true
	_continuar.pressed.disconnect(continuar)
	_continuar.pressed.connect(sair)
	_continuar.call_deferred("grab_focus")
	Jogo.som("vitoria" if acertos > metade else "erro")


func sair() -> void:
	Jogo.registrar(categoria, acertos * 10)
	if config.has("notas"):
		for n in config["notas"]:
			Jogo.anotar(n[0], n[1], n[2], true)
		Jogo.som("blip")
		Jogo.liberar()
		concluido.emit()
		queue_free()
		return
	Jogo.anotar("desligue", "Desligue e ligue você",
		"Recebeu ligação \"do suporte\", do banco ou de qualquer empresa? Não confirme nada. Desligue e ligue você no número oficial (ramal da TI, telefone do cartão, site digitado por você).", true)
	Jogo.anotar("codigo", "Código de verificação é só seu",
		"O código que chega por SMS ou aplicativo é a segunda etapa da sua conta. Ninguém de verdade precisa dele: nem a TI, nem o banco. Quem tem o código entra como você.", true)
	Jogo.som("blip")
	Jogo.liberar()
	concluido.emit()
	queue_free()
