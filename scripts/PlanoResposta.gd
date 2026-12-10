class_name PlanoResposta
extends CanvasLayer
## Minigame do Caso 3: montar, na ordem, o plano de resposta ao incidente
## com a encarregada de dados (Juliana). Há cartas-armadilha no meio.

signal concluido

const PASSOS := [
	["Tirar o computador da rede e encerrar o acesso remoto",
		"Primeiro, conter: sem rede, o golpista perde o acesso. Não desligue nem formate: a TI precisa examinar."],
	["Trocar as senhas e encerrar as sessões das contas usadas",
		"Com a senha e o código, o golpista pode voltar por outro computador. Troque e derrube as sessões abertas."],
	["Registrar o incidente: o que, quando, sistemas e dados",
		"O registro guia a investigação e é exigido: a clínica precisa documentar o incidente, mesmo que não precise comunicar."],
	["Avaliar quais dados de pacientes foram acessados e o risco",
		"Agenda com nomes e exames tem dado de saúde, que é sensível. Isso pesa na avaliação de risco aos pacientes."],
	["Comunicar a ANPD e os pacientes afetados, se houver risco",
		"Incidente que pode causar risco ou dano relevante aos titulares deve ser comunicado à ANPD e a eles (LGPD, art. 48)."],
	["Orientar a equipe e reforçar o processo de suporte",
		"Para não se repetir: aviso no mural, treinamento e a regra clara de que o suporte nunca pede código."],
]
const ARMADILHAS := [
	["Apagar os registros para ninguém descobrir",
		"Esconder o incidente piora tudo: apaga provas, atrasa a resposta e descumpre a LGPD."],
	["Esperar para ver se o golpista usa os dados",
		"Cada hora conta. Esperar dá tempo ao golpista e pode estourar o prazo de comunicação."],
	["Formatar o computador antes de a TI examinar",
		"Formatar apaga as pistas do que foi acessado. Isole da rede e deixe a TI investigar."],
]

var passos: Array = PASSOS
var armadilhas_lista: Array = ARMADILHAS
var categoria := "plano"
var tema := "resposta_incidente"
## Configuração (casos por roteiro): titulo, instrucao, mesa, notas.
var config := {}
var _errou_passo := false
var feitos := 0
var erros_ordem := 0
var armadilhas := 0
var _slots: Array = []
var _retorno: Label
var _cartas: VBoxContainer
var _fim: Button


func _ready() -> void:
	layer = 15
	Jogo.bloquear()
	Jogo.esconder_aviso()
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.02, 0.04, 0.9)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	var esq := PanelContainer.new()
	esq.position = Vector2(12, 12)
	esq.custom_minimum_size = Vector2(290, 336)
	add_child(esq)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	esq.add_child(v)
	var t := Label.new()
	t.text = str(config.get("titulo", "PLANO DE RESPOSTA"))
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	t.add_theme_font_size_override("font_size", 14)
	v.add_child(t)
	var instr := Label.new()
	instr.text = str(config.get("instrucao", "Monte com a Juliana o plano, na ordem certa. Cuidado com as armadilhas!"))
	instr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instr.custom_minimum_size = Vector2(274, 0)
	instr.add_theme_font_size_override("font_size", 10)
	v.add_child(instr)
	for i in passos.size():
		var s := Label.new()
		s.text = "%d. ..." % (i + 1)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s.custom_minimum_size = Vector2(274, 0)
		s.add_theme_font_size_override("font_size", 10)
		s.add_theme_color_override("font_color", Color(0.45, 0.5, 0.55))
		v.add_child(s)
		_slots.append(s)
	_retorno = Label.new()
	_retorno.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_retorno.custom_minimum_size = Vector2(274, 0)
	_retorno.add_theme_font_size_override("font_size", 10)
	_retorno.text = "Qual é o primeiro passo?"
	v.add_child(_retorno)

	var dir := PanelContainer.new()
	dir.position = Vector2(312, 12)
	dir.custom_minimum_size = Vector2(316, 336)
	add_child(dir)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 4)
	dir.add_child(dv)
	var tc := Label.new()
	tc.text = str(config.get("mesa", "Cartas na mesa da Juliana"))
	tc.add_theme_color_override("font_color", Color(1.0, 0.78, 0.45))
	tc.add_theme_font_size_override("font_size", 11)
	dv.add_child(tc)
	_cartas = VBoxContainer.new()
	_cartas.add_theme_constant_override("separation", 4)
	dv.add_child(_cartas)
	var todas: Array = []
	for i in passos.size():
		todas.append(["p", i])
	for i in armadilhas_lista.size():
		todas.append(["a", i])
	todas.shuffle()
	for c in todas:
		var b := Button.new()
		b.text = (passos if c[0] == "p" else armadilhas_lista)[c[1]][0]
		b.custom_minimum_size = Vector2(300, 27)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 9)
		b.pressed.connect(escolher.bind(c[0], c[1], b))
		b.set_meta("carta", c)
		_cartas.add_child(b)
	_fim = Button.new()
	_fim.text = "Concluir o plano"
	_fim.visible = false
	_fim.pressed.connect(sair)
	dv.add_child(_fim)


func escolher(tipo: String, i: int, b: Button) -> void:
	if feitos >= passos.size():
		return
	if tipo == "a":
		Jogo.responder("%s.armadilha.%d" % [categoria, i], tema, false)
		armadilhas += 1
		Jogo.som("erro")
		b.disabled = true
		b.add_theme_stylebox_override("disabled", Jogo.caixa(Color(0.25, 0.05, 0.07), Color(0.9, 0.3, 0.35)))
		b.text = "ARMADILHA: " + b.text
		_aviso("Armadilha! " + str(armadilhas_lista[i][1]), Color(1, 0.5, 0.45))
		return
	if i != feitos:
		_errou_passo = true
		erros_ordem += 1
		Jogo.som("erro")
		_aviso("Ainda não. Esse passo vem depois. Pense: o que precisa acontecer antes?", Color(1, 0.75, 0.45))
		if not Jogo.perdidas.has(passos[feitos][0]):
			Jogo.perdidas.append(passos[feitos][0])
		return
	Jogo.responder("%s.passo.%d" % [categoria, i + 1], tema, not _errou_passo)
	_errou_passo = false
	Jogo.som("acerto")
	var s: Label = _slots[feitos]
	s.text = "%d. %s" % [feitos + 1, passos[i][0]]
	s.add_theme_color_override("font_color", Color(0.55, 0.95, 0.75))
	b.disabled = true
	b.visible = false
	_aviso(str(passos[i][1]), Color(0.75, 0.9, 0.9))
	feitos += 1
	if feitos == passos.size():
		Jogo.som("vitoria")
		for c in _cartas.get_children():
			(c as Button).disabled = true
		_aviso("Plano completo! " + str(passos[i][1]), Color(0.5, 0.95, 0.6))
		_fim.visible = true
		_fim.call_deferred("grab_focus")


## Clica na carta do passo i (usado pelo teste).
func carta_do_passo(i: int) -> Button:
	for c in _cartas.get_children():
		var m: Array = c.get_meta("carta")
		if m[0] == "p" and m[1] == i:
			return c
	return null


func _aviso(texto: String, cor: Color) -> void:
	_retorno.text = texto
	_retorno.add_theme_color_override("font_color", cor)


func pontos() -> int:
	return 10 * passos.size() - 3 * erros_ordem - 8 * armadilhas


func sair() -> void:
	Jogo.registrar(categoria, pontos())
	if config.has("notas"):
		for n in config["notas"]:
			Jogo.anotar(n[0], n[1], n[2], true)
		Jogo.som("blip")
		Jogo.liberar()
		concluido.emit()
		queue_free()
		return
	Jogo.anotar("conter", "Incidente: conter primeiro",
		"Diante de um incidente, primeiro corte o acesso do atacante (tire da rede, encerre o acesso remoto, troque senhas). Não apague nem formate nada: as provas mostram o que foi acessado.", true)
	Jogo.anotar("registro", "Registre o incidente",
		"Documente o que aconteceu, quando, quais sistemas e quais dados pessoais foram afetados e o que foi feito. O registro é obrigação do controlador, mesmo quando não é preciso comunicar.", true)
	Jogo.anotar("comunicar", "Comunique a ANPD e os titulares",
		"Se o incidente pode causar risco ou dano relevante aos titulares (por exemplo, com dados de saúde), o controlador comunica a ANPD e as pessoas afetadas (LGPD, art. 48). Pela Resolução CD/ANPD nº 15/2024, o prazo é de 3 dias úteis.", true)
	Jogo.som("blip")
	Jogo.liberar()
	concluido.emit()
	queue_free()
