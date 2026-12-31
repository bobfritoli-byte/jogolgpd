class_name AtueRapido
extends CanvasLayer
## "Atue rapidamente": escolher as ações certas antes que o prejuízo cresça.

signal concluido

const TEMPO := 45.0
const ACOES := [
	["Trocar a senha do app e de todo serviço onde ela se repete", true,
		"Senha vazada se troca em TODOS os serviços onde é usada. E nada de repetir senhas."],
	["Ativar a verificação em duas etapas", true,
		"Com a verificação em duas etapas, só a senha não basta para invadir a conta."],
	["Avisar o banco e bloquear ou substituir o cartão", true,
		"Dados de cartão vazados podem virar fraude. Avise a instituição e bloqueie ou troque o cartão."],
	["Revisar extratos e contestar compras estranhas pelos canais oficiais", true,
		"Revise extratos e conteste lançamentos irregulares pelos canais oficiais do banco."],
	["Avisar o encarregado de dados (DPO) e a segurança da clínica", true,
		"Bia usou dados ligados ao trabalho: o encarregado e a segurança precisam saber para agir."],
	["Avisar os contatos para não caírem em golpes em nome dela", true,
		"Com o e-mail invadido, o golpista pode se passar por Bia. Avisar os contatos evita novas vítimas."],
	["Pagar a taxa para evitar o cancelamento do plano", false,
		"Pagar o golpista só aumenta o prejuízo. A empresa de verdade não cobra \"taxa\" por SMS."],
	["Responder o SMS pedindo para cancelar o cadastro", false,
		"Responder confirma ao golpista que o número está ativo e abre espaço para mais golpes."],
	["Entrar num site que \"consulta se seus dados vazaram\"", false,
		"Esses sites podem ser armadilha para capturar mais dados ou instalar vírus."],
	["Apagar a mensagem e não contar nada a ninguém, por vergonha", false,
		"Esconder o problema atrasa a resposta. Quanto antes avisar, menor o estrago."],
]

var _restante := TEMPO
var _prejuizo := 0.0
var _certas: Array = []
var _erros := 0
var _rodando := false
var _barra: ProgressBar
var _rotulo_prejuizo: Label
var _feedback: Label
var _grade: GridContainer
var _instrucoes: PanelContainer
var _resultado: PanelContainer


func _ready() -> void:
	layer = 15
	Jogo.bloquear()
	Jogo.esconder_aviso()
	var fundo := ColorRect.new()
	fundo.color = Color(0.03, 0.02, 0.04, 0.97)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var titulo := Label.new()
	titulo.text = "ATUE RAPIDAMENTE"
	titulo.position = Vector2(12, 6)
	titulo.add_theme_font_size_override("font_size", 18)
	titulo.add_theme_color_override("font_color", Color(1, 0.45, 0.4))
	add_child(titulo)
	var sub := Label.new()
	sub.text = "Bia digitou a senha (a mesma do e-mail) e o cartão num link falso. Escolha as 6 ações certas."
	sub.position = Vector2(12, 30)
	sub.add_theme_font_size_override("font_size", 10)
	add_child(sub)
	_barra = ProgressBar.new()
	_barra.position = Vector2(12, 48)
	_barra.size = Vector2(400, 12)
	_barra.max_value = TEMPO
	_barra.value = TEMPO
	_barra.show_percentage = false
	var cheio := StyleBoxFlat.new()
	cheio.bg_color = Color(1, 0.5, 0.3)
	_barra.add_theme_stylebox_override("fill", cheio)
	var vazio := StyleBoxFlat.new()
	vazio.bg_color = Color(0.15, 0.1, 0.1)
	_barra.add_theme_stylebox_override("background", vazio)
	add_child(_barra)
	_rotulo_prejuizo = Label.new()
	_rotulo_prejuizo.position = Vector2(424, 42)
	_rotulo_prejuizo.add_theme_color_override("font_color", Color(1, 0.75, 0.3))
	add_child(_rotulo_prejuizo)

	_grade = GridContainer.new()
	_grade.columns = 2
	_grade.position = Vector2(12, 68)
	_grade.add_theme_constant_override("h_separation", 8)
	_grade.add_theme_constant_override("v_separation", 6)
	add_child(_grade)
	var ordem := range(ACOES.size())
	ordem.shuffle()
	for i in ordem:
		var b := Button.new()
		b.text = ACOES[i][0]
		b.custom_minimum_size = Vector2(304, 36)
		b.add_theme_font_size_override("font_size", 10)
		b.set("autowrap_mode", TextServer.AUTOWRAP_WORD_SMART)
		b.pressed.connect(_escolheu.bind(i, b))
		_grade.add_child(b)

	_feedback = Label.new()
	_feedback.position = Vector2(12, 286)
	_feedback.size = Vector2(616, 66)
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_feedback.add_theme_font_size_override("font_size", 11)
	add_child(_feedback)
	_atualizar_prejuizo()

	_instrucoes = _janela("Cada segundo conta!",
		"Clique nas ações CERTAS para proteger Bia. O tempo é de %d segundos e o prejuízo em risco cresce enquanto houver ações pendentes. Ações erradas aumentam o prejuízo e tiram pontos." % int(TEMPO),
		"Começar!", _comecar)


func _janela(titulo: String, texto: String, botao: String, acao: Callable) -> PanelContainer:
	var escuro := ColorRect.new()
	escuro.color = Color(0, 0, 0, 0.6)
	escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(escuro)
	var p := PanelContainer.new()
	p.position = Vector2(120, 60)
	p.custom_minimum_size = Vector2(400, 0)
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	var t := Label.new()
	t.text = titulo
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color(1, 0.6, 0.4))
	v.add_child(t)
	var tx := Label.new()
	tx.text = texto
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tx.custom_minimum_size = Vector2(384, 0)
	tx.add_theme_font_size_override("font_size", 11)
	v.add_child(tx)
	var b := Button.new()
	b.text = botao
	b.pressed.connect(acao)
	v.add_child(b)
	b.call_deferred("grab_focus")
	p.set_meta("escuro", escuro)
	return p


func _comecar() -> void:
	Jogo.som("blip")
	_instrucoes.get_meta("escuro").queue_free()
	_instrucoes.queue_free()
	_rodando = true


func _process(delta: float) -> void:
	if not _rodando:
		return
	_restante -= delta
	_prejuizo += delta * 14.0 * (6 - _certas.size())
	_barra.value = _restante
	_atualizar_prejuizo()
	if _restante <= 0.0:
		_terminar(false)


func _atualizar_prejuizo() -> void:
	_rotulo_prejuizo.text = "Prejuízo em risco: R$ %d" % int(_prejuizo)


func _escolheu(i: int, b: Button) -> void:
	if not _rodando:
		return
	var a: Array = ACOES[i]
	b.disabled = true
	if not a[1]:
		Jogo.responder("acao_errada.%d" % i, "resposta_incidente", false)
	if a[1]:
		_certas.append(i)
		Jogo.som("acerto")
		b.text = "CERTO: " + str(a[0])
		b.add_theme_stylebox_override("disabled", Jogo.caixa(Color(0.06, 0.2, 0.12), Color(0.4, 0.95, 0.55)))
		b.add_theme_color_override("font_disabled_color", Color(0.75, 1, 0.8))
		_feedback.add_theme_color_override("font_color", Color(0.6, 1, 0.7))
		_feedback.text = "Certo! " + str(a[2])
		if _certas.size() == 6:
			_terminar(true)
	else:
		_erros += 1
		_prejuizo += 250.0
		Jogo.som("erro")
		b.text = "ERRADO: " + str(a[0])
		b.add_theme_stylebox_override("disabled", Jogo.caixa(Color(0.22, 0.05, 0.07), Color(1, 0.4, 0.4)))
		b.add_theme_color_override("font_disabled_color", Color(1, 0.75, 0.75))
		_feedback.add_theme_color_override("font_color", Color(1, 0.7, 0.6))
		_feedback.text = "Errado! " + str(a[2]) + " (+R$ 250 de prejuízo)"
	_atualizar_prejuizo()


func _terminar(completo: bool) -> void:
	_rodando = false
	var bonus := int(round(maxf(_restante, 0.0) / TEMPO * 15.0)) if completo else 0
	Jogo.registrar("acao", 10 * _certas.size() - 5 * _erros + bonus)
	for k in ACOES.size():
		if ACOES[k][1]:
			Jogo.responder("acao.%d" % k, "resposta_incidente", _certas.has(k))
	Jogo.perdidas.clear()
	var plano := ""
	var n := 1
	for i in _certas:
		plano += "%d. %s\n" % [n, ACOES[i][0]]
		n += 1
	for i in ACOES.size():
		if ACOES[i][1] and not _certas.has(i):
			Jogo.perdidas.append(ACOES[i][0])
	for b in _grade.get_children():
		(b as Button).disabled = true
	var texto := ""
	if completo:
		Jogo.som("vitoria")
		texto = "Bia está protegida! Prejuízo evitado com %d segundos de sobra.\n\n" % int(_restante)
	else:
		Jogo.som("erro")
		texto = "O tempo acabou. Faltaram %d ações importantes; elas estão no relatório.\n\n" % Jogo.perdidas.size()
	texto += "Plano de ação de Bia:\n" + plano
	Jogo.anotar("atue", "Dados vazados? Atue rapidamente",
		"Troque a senha vazada em todos os serviços e ative a verificação em duas etapas. Avise o banco, bloqueie ou troque o cartão e conteste lançamentos irregulares pelos canais oficiais. Avise o encarregado (DPO) e os seus contatos. Nunca pague \"taxas\" nem responda ao golpista.")
	_resultado = _janela("Resultado", texto, "Continuar", _sair)


func _sair() -> void:
	Jogo.som("blip")
	Jogo.liberar()
	concluido.emit()
	queue_free()
