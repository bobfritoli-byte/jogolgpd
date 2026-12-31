extends Node2D
## Relatório do caso: nota, desempenho por etapa, caderno para revisão e fonte.

var _envio: Label


func _ready() -> void:
	Jogo.ambiente(-10.0)
	add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0, 360.0)))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 5, -10, 660, 360, 80, 220, Color(0.07, 0.07, 0.13), Color(0.95, 0.7, 0.45, 0.5), 0.2)))
	add_child(Chuva.new())
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)

	var painel := PanelContainer.new()
	painel.position = Vector2(30, 10)
	painel.custom_minimum_size = Vector2(580, 340)
	ui.add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	painel.add_child(v)

	var titulo := Label.new()
	var dc := Jogo.dados_caso()
	titulo.text = "RELATÓRIO DO " + str(dc["titulo"]).to_upper()
	if Jogo.participante.has("nome"):
		titulo.text += "  ·  " + str(Jogo.participante["nome"])
	titulo.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	titulo.add_theme_font_size_override("font_size", 13)
	v.add_child(titulo)
	var nota := Jogo.nota()
	var cargo := "Estagiário(a) do caso: releia o caderno e tente de novo!"
	if nota >= 90:
		cargo = "Detetive-chefe: nenhum golpista passa por você!"
	elif nota >= 70:
		cargo = "Investigador(a): faro afiado, falta pouco!"
	elif nota >= 50:
		cargo = "Detetive em treinamento: bom começo."
	var nl := Label.new()
	nl.text = "Nota: %d/100   ·   %s" % [nota, cargo]
	nl.add_theme_font_size_override("font_size", 14)
	nl.add_theme_color_override("font_color", Color(1, 0.85, 0.35))
	v.add_child(nl)
	var pl := Label.new()
	var ok := 0
	for r in Jogo.respostas:
		if r["ok"]:
			ok += 1
	pl.text = "Acertos de primeira: %d%%  (%d de %d decisões)" % [Jogo.percentual(), ok, Jogo.respostas.size()]
	pl.add_theme_font_size_override("font_size", 11)
	pl.add_theme_color_override("font_color", Color(0.6, 0.95, 0.75))
	v.add_child(pl)

	var rolagem := ScrollContainer.new()
	rolagem.custom_minimum_size = Vector2(564, 204)
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(rolagem)
	var conteudo := VBoxContainer.new()
	conteudo.add_theme_constant_override("separation", 3)
	rolagem.add_child(conteudo)

	_secao(conteudo, "Desempenho")
	var maximos := Jogo.maximos()
	for k in maximos:
		var feito := int(Jogo.pontos.get(k, 0))
		_texto(conteudo, "%s %s: %d/%d" % ["+" if feito > 0 else "-", dc["nomes"][k], feito, maximos[k]], Color(0.75, 0.9, 0.9) if feito > 0 else Color(0.55, 0.6, 0.62))
	var por_tema := Jogo.acertos_por_tema()
	if not por_tema.is_empty():
		_secao(conteudo, "Acertos por tema")
		for tema in por_tema:
			var a: Array = por_tema[tema]
			_texto(conteudo, "%s: %d de %d (%d%%)" % [Jogo.TEMAS.get(tema, tema), a[0], a[1], int(round(100.0 * a[0] / a[1]))], Color(0.75, 0.9, 0.9) if a[0] == a[1] else Color(1, 0.8, 0.6))
	if not Jogo.perdidas.is_empty():
		_secao(conteudo, dc["perdidas"])
		for p in Jogo.perdidas:
			_texto(conteudo, "• " + str(p), Color(1, 0.7, 0.6))
	_secao(conteudo, "Caderno do detetive (para revisar)")
	for e in Jogo.caderno:
		_texto(conteudo, "• " + str(e["titulo"]), Color(0.55, 0.95, 0.85))
		_texto(conteudo, str(e["texto"]), Color(0.85, 0.9, 0.92))
	_secao(conteudo, "Epílogo")
	_texto(conteudo, dc["epilogo"], Color(0.85, 0.9, 0.92))
	_secao(conteudo, "Fonte e avisos")
	_texto(conteudo, str(dc["fonte"]) + " Empresas, lugares e pessoas deste jogo são fictícios.", Color(0.65, 0.7, 0.72))

	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	v.add_child(botoes)
	var de_novo := Button.new()
	de_novo.text = "Jogar novamente"
	de_novo.pressed.connect(_de_novo)
	botoes.add_child(de_novo)
	var saiba := Button.new()
	saiba.text = "Saiba mais: cartilha.cert.br"
	saiba.pressed.connect(func(): OS.shell_open("https://cartilha.cert.br/"))
	botoes.add_child(saiba)
	var menu := Button.new()
	menu.text = "Voltar ao quadro"
	menu.pressed.connect(func(): Jogo.ir("res://cenas/Casos.tscn"))
	botoes.add_child(menu)
	de_novo.call_deferred("grab_focus")
	_envio = Label.new()
	_envio.add_theme_font_size_override("font_size", 9)
	_envio.add_theme_color_override("font_color", Color(0.6, 0.65, 0.7))
	_envio.text = "Enviando o resultado..."
	v.add_child(_envio)
	var enviado: bool = await Jogo.enviar_resultado()
	if is_instance_valid(_envio):
		if not Jogo.participante.has("id"):
			_envio.text = "Caso resolvido! Seu progresso fica guardado neste aparelho."
			return
		_envio.text = "Resultado registrado." if enviado else "Não foi possível enviar o resultado agora (sem conexão com o servidor)."


func _de_novo() -> void:
	Jogo.reiniciar()
	Jogo.ir(Jogo.dados_caso()["inicio"])


func _secao(pai: Control, t: String) -> void:
	var l := Label.new()
	l.text = t.to_upper()
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	pai.add_child(l)


func _texto(pai: Control, t: String, cor: Color) -> void:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(548, 0)
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
