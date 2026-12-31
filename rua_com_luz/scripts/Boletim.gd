extends Cena
## Depois da perseguição: o detetive volta ao escritório e registra o boletim
## de ocorrência com o que anotou. Cada campo ensina o que é um bom relato.

const LARGURA := 760.0
const CHAO := 300.0
const X_MESA := 392.0

var campos: Array = []
var atual := 0
var de_primeira := 0
var pronto := false
var _errou := false
var _camada: CanvasLayer
var _linhas: VBoxContainer
var _pergunta: Label
var _opcoes: VBoxContainer
var _retorno: Label


func _ready() -> void:
	Jogo.ambiente(-12.0)
	Interior.escritorio(self, X_MESA, true)
	preparar(LARGURA, 640.0, CHAO)
	detetive.olhar_para(0.0)
	if Perseguicao.resultado.is_empty():
		Perseguicao.resultado = {"placa": Perseguicao.sortear_placa(), "lidas": 7, "pegas": 20, "caidas": 40}
	campos = montar_campos(Perseguicao.resultado)
	adicionar(X_MESA, 45.0, "Registrar o B.O.", abrir, func(): return not pronto and _camada == null)
	hud.objetivo("« Registre a ocorrência na mesa")
	var r := Perseguicao.resultado
	var visto := texto_placa(r)
	Jogo.anotar("placa", "Placa da moto", visto + ". Moto escura, piloto de capacete preto e casaco roxo, mochila marrom.", true)
	await get_tree().create_timer(0.6).timeout
	await Jogo.dialogo.falar([
		["Narrador", "Escritório do detetive, 1h40."],
		["Detetive", "Encharcado, mas com informação boa. %s." % visto],
		["Detetive", "Agora é registrar tudo enquanto está fresco na memória. Quem vai atrás dele é a polícia."],
	])


static func texto_placa(r: Dictionary) -> String:
	var n := int(r["lidas"])
	if n >= 7:
		return "Placa " + r["placa"]
	if n == 0:
		return "Não deu para ler a placa"
	return "Placa incompleta: " + str(r["placa"]).left(n) + "?".repeat(7 - n)


## Troca de lugar duas letras vizinhas: é o erro mais comum de quem anota correndo.
static func trocar(s: String, i: int) -> String:
	return s.left(i) + s[i + 1] + s[i] + s.substr(i + 2)


static func montar_campos(r: Dictionary) -> Array:
	var placa: String = r["placa"]
	var n := int(r["lidas"])
	var faltam := int(r["caidas"]) - int(r["pegas"])
	var op_placa: Array
	var fb_placa: Array
	var ex_placa := ""
	if n >= 7:
		op_placa = [placa, trocar(placa, 1), trocar(placa, 4)]
		fb_placa = ["", "Confira no caderno (Tab): há duas letras trocadas.", "Confira no caderno (Tab): o fim está trocado."]
		ex_placa = "Uma letra trocada levaria a polícia até outra pessoa. Conferir no caderno vale a pena."
	elif n > 0:
		op_placa = [placa.left(n) + "?".repeat(7 - n) + " (incompleta)", placa + " (acho que era isso)", "Não vi nenhuma parte da placa"]
		fb_placa = ["", "Você não leu tudo. Completar no chute pode acusar um inocente.", "Você anotou uma parte. Placa parcial também ajuda."]
		ex_placa = "Placa incompleta ajuda, com a cor da moto e o horário. Chute atrapalha."
	else:
		op_placa = ["Não consegui ler. Moto escura, mochila marrom, rumo ao túnel", placa + " (acho que era isso)", "Deixar em branco, sem descrever nada"]
		fb_placa = ["", "Você não leu a placa. Um chute pode acusar um inocente.", "Mesmo sem placa, cor, roupa, direção e horário ajudam."]
		ex_placa = "Sem placa, a descrição, a direção e o horário são o que a polícia tem para começar."
	return [
		{"nome": "O que aconteceu", "p": "Como descrever o fato?", "c": "Levou fichas de pacientes da clínica e fugiu de moto", "e": "Relato bom é objetivo: o que você viu, onde e quando.",
			"o": ["Levou fichas de pacientes da clínica e fugiu de moto", "Foi um ex-funcionário, tenho certeza", "Um sujeito passou correndo de moto"],
			"fb": ["", "Isso é suspeita, não fato. No boletim entra o que você viu.", "Faltou o principal: ele levou fichas de pacientes."]},
		{"nome": "Placa do veículo", "p": "Qual placa você anotou?", "c": op_placa[0], "o": op_placa, "fb": fb_placa, "e": ex_placa},
		{"nome": "Dados envolvidos", "p": "Como informar as %d fichas que faltam?" % faltam if faltam > 0 else "Como informar as fichas levadas?", "c": "A quantidade e os tipos: nome, CPF e diagnóstico",
			"o": ["A quantidade e os tipos: nome, CPF e diagnóstico", "Colar o nome e o diagnóstico de cada paciente", "Dizer só que eram \"uns papéis\""],
			"fb": ["", "Isso espalha ainda mais os dados. Informe o necessário; se a polícia precisar de mais, ela pede.", "Dado de saúde é sensível. Quem lê precisa saber a gravidade."],
			"e": "Informar o necessário, sem espalhar mais dados. A LGPD chama isso de princípio da necessidade."},
		{"nome": "Provas", "p": "O que fazer com as fichas recuperadas e as fotos da rua?", "c": "Guardar tudo como está, em lugar seguro",
			"o": ["Guardar tudo como está, em lugar seguro", "Postar a foto da placa no grupo do bairro", "Rasgar as fichas para ninguém ler"],
			"fb": ["", "Expor a placa pode virar perseguição a um inocente e avisa o suspeito.", "Aí some a prova. Guarde em lugar trancado e devolva à clínica com registro."],
			"e": "Prova preservada ajuda a investigação, e ficha trancada não vaza de novo."},
		{"nome": "Dono da moto", "p": "Como descobrir de quem é a moto?", "c": "A polícia consulta, dentro da investigação",
			"o": ["A polícia consulta, dentro da investigação", "Pedir a um conhecido que tem acesso ao sistema", "Comprar a consulta num site que vende dados"],
			"fb": ["", "Consultar por favor é uso indevido do sistema, e quem consultou também responde.", "Isso alimenta o mesmo mercado de dados vazados que você está combatendo."],
			"e": "Correr atrás de um vazador não autoriza usar dado vazado."},
		{"nome": "E a clínica?", "p": "Com o B.O. feito, a clínica precisa de mais alguma coisa?", "c": "Avisar a ANPD e os pacientes em até 3 dias úteis",
			"o": ["Avisar a ANPD e os pacientes em até 3 dias úteis", "Não, o boletim já resolve tudo", "Esperar a polícia prender alguém para avisar"],
			"fb": ["", "O B.O. vai para a polícia. O aviso à ANPD e aos pacientes é outra obrigação.", "O prazo conta de quando a clínica soube do incidente, não da prisão."],
			"e": "Quando há risco ou dano relevante, o prazo é de 3 dias úteis (Resolução CD/ANPD nº 15/2024)."},
	]


# ---------------------------------------------------------------- formulário

func abrir() -> void:
	await examinar_em(X_MESA)
	Jogo.bloquear()
	_camada = CanvasLayer.new()
	_camada.layer = 9
	add_child(_camada)
	var veu := ColorRect.new()
	veu.color = Color(0.01, 0.02, 0.05, 0.72)
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_camada.add_child(veu)
	var folha := PanelContainer.new()
	folha.add_theme_stylebox_override("panel", Jogo.caixa(Color(0.93, 0.92, 0.86), Color(0.35, 0.36, 0.42), 2))
	folha.position = Vector2(12, 50)
	folha.custom_minimum_size = Vector2(286, 296)
	_camada.add_child(folha)
	_linhas = VBoxContainer.new()
	_linhas.add_theme_constant_override("separation", 1)
	folha.add_child(_linhas)
	_rotulo(_linhas, "BOLETIM DE OCORRÊNCIA", 14, Color(0.12, 0.14, 0.25), 266)
	_rotulo(_linhas, "Delegacia Virtual de Nova Aurora (fictícia)", 9, Color(0.4, 0.42, 0.5), 266)

	var painel := PanelContainer.new()
	painel.position = Vector2(308, 50)
	painel.custom_minimum_size = Vector2(320, 296)
	_camada.add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	painel.add_child(v)
	_pergunta = _rotulo(v, "", 13, Color(0.75, 1.0, 0.97), 302)
	_opcoes = VBoxContainer.new()
	_opcoes.add_theme_constant_override("separation", 5)
	v.add_child(_opcoes)
	_retorno = _rotulo(v, "", 11, Color(1.0, 0.75, 0.5), 302)
	_mostrar()


func _rotulo(pai: Node, texto: String, tam: int, cor: Color, larg: float) -> Label:
	var l := Label.new()
	l.text = texto
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(larg, 0)
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	return l


func _limpar() -> void:
	for c in _opcoes.get_children():
		_opcoes.remove_child(c)
		c.queue_free()


func _botao(texto: String, acao: Callable) -> Button:
	var b := Button.new()
	b.text = texto
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(302, 0)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 11)
	b.pressed.connect(acao)
	_opcoes.add_child(b)
	return b


func _mostrar() -> void:
	_errou = false
	_limpar()
	_retorno.text = ""
	var c: Dictionary = campos[atual]
	_pergunta.text = "%d de %d · %s" % [atual + 1, campos.size(), c["p"]]
	var ordem: Array = c["o"].duplicate()
	ordem.shuffle()
	for o in ordem:
		var b := _botao(o, func(): responder(o))
		b.set_meta("opcao", o)
	if c["nome"] == "Placa do veículo":
		_retorno.text = "Não lembra? Aperte Tab ou abra o Caderno, no alto."
		Jogo.liberar()  # deixa consultar o caderno durante esta pergunta
		detetive.ocupado = true
	(_opcoes.get_child(0) as Button).grab_focus()


func responder(o: String) -> void:
	if hud._aberto or atual >= campos.size() or _opcoes.get_child_count() == 1:
		return
	var c: Dictionary = campos[atual]
	if o != c["c"]:
		_errou = true
		Jogo.som("erro")
		_retorno.add_theme_color_override("font_color", Color(1.0, 0.7, 0.5))
		_retorno.text = c["fb"][c["o"].find(o)]
		for b in _opcoes.get_children():
			if b.get_meta("opcao") == o:
				b.disabled = true
		return
	Jogo.som("acerto")
	if not _errou:
		de_primeira += 1
	if c["nome"] == "Placa do veículo":
		Jogo.bloquear()
		detetive.ocupado = false
	_rotulo(_linhas, c["nome"].to_upper(), 8, Color(0.45, 0.3, 0.32), 266)
	_rotulo(_linhas, o, 10, Color(0.1, 0.12, 0.2), 266)
	_limpar()
	_retorno.add_theme_color_override("font_color", Color(0.65, 1.0, 0.8))
	_retorno.text = c["e"]
	_botao("Continuar", continuar).grab_focus()


func continuar() -> void:
	atual += 1
	if atual < campos.size():
		_mostrar()
	else:
		_registrar()


func _registrar() -> void:
	pronto = true
	if not Perseguicao3D.veio_daqui:  # é o caso extra da Academia: leva carimbo
		var extra: int = load("res://scripts/Casos.gd").EXTRA
		var nota := int(round(100.0 * de_primeira / campos.size()))
		Jogo.melhores[extra] = maxi(int(Jogo.melhores.get(extra, 0)), nota)
		Jogo.salvar_participante()
	_limpar()
	Jogo.som("porta", 2.0)
	Jogo.som("vitoria", -4.0)
	var carimbo := Desenho.new(func(ci):
		ci.draw_set_transform(Vector2(206, 74), -0.16)
		ci.draw_rect(Rect2(-58, -15, 116, 27), Color(0.75, 0.12, 0.16, 0.9), false, 2.0)
		ci.draw_string(ThemeDB.fallback_font, Vector2(-58, 5), "REGISTRADO", HORIZONTAL_ALIGNMENT_CENTER, 116, 15, Color(0.75, 0.12, 0.16, 0.9)))
	carimbo.position = Vector2(14, 14)
	_camada.add_child(carimbo)
	hud.objetivo("Ocorrência registrada")
	_pergunta.text = "Ocorrência registrada! Você acertou %d de %d de primeira." % [de_primeira, campos.size()]
	_retorno.text = "Agora a polícia tem por onde começar. Mas como ele conseguiu entrar na clínica? Alguém recebeu uma mensagem estranha naquela noite..."
	_retorno.add_theme_color_override("font_color", Color(0.88, 0.93, 0.95))
	var b := _botao("Investigar o que aconteceu na clínica", _investigar)
	Abertura.destacar(b)
	_botao("Perseguir de novo", func(): Jogo.ir("res://cenas/Perseguicao%s.tscn" % ("3D" if Perseguicao3D.veio_daqui else "")))
	if Perseguicao3D.veio_daqui:
		_botao("Voltar ao início", func(): Jogo.ir("res://cenas/Titulo.tscn"))
	else:
		_botao("Voltar ao quadro da Academia", func(): Jogo.ir("res://cenas/Casos.tscn"))
	b.grab_focus()


## O gancho: leva ao primeiro caso.
func _investigar() -> void:
	Jogo.som("blip")
	Jogo.caso = 2
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])
