extends Node
## Teste de ponta a ponta sem tela: joga o caso inteiro e confere o resultado.
## godot --headless --path . res://tests/teste.tscn

var falhas := 0
var _escolha := 0
var jogo: Node
var piloto := true
var pasta_fotos := OS.get_environment("FOTOS")


func ok(cond: bool, msg: String) -> void:
	if cond:
		print("ok   ", msg)
	else:
		falhas += 1
		print("FALHA ", msg)


func _ready() -> void:
	_rodar.call_deferred()


func _process(_d: float) -> void:
	# Piloto automático dos diálogos: avança falas e escolhe opções em rodízio.
	if jogo == null or not piloto:
		return
	var d = jogo.dialogo
	if d.visible:
		if d._esperando_escolha:
			var n: int = d._opcoes.get_child_count()
			if n > 0:
				d._escolheu.emit(_escolha % n)
				_escolha += 1
		else:
			d._fim_digitacao()
			d._avancar.emit()


## Com a variável de ambiente FOTOS (e sem --headless), salva capturas.
func foto(nome: String, quadros := 40) -> void:
	if pasta_fotos == "" or DisplayServer.get_name() == "headless":
		return
	piloto = false
	await esperar(quadros)
	var d = jogo.dialogo
	if d.visible and d._digitando:
		d._fim_digitacao()
	await esperar(2)
	get_viewport().get_texture().get_image().save_png(pasta_fotos.path_join(nome + ".png"))
	piloto = true


func aguardar(cond: Callable, maximo := 3000) -> void:
	for i in maximo:
		if cond.call():
			return
		await get_tree().process_frame


func esperar(n := 10) -> void:
	for i in n:
		await get_tree().process_frame


func esperar_cena(nome: String) -> Node:
	for i in 400:
		await get_tree().process_frame
		if get_tree().current_scene and get_tree().current_scene.name == nome:
			await esperar(5)
			return get_tree().current_scene
	ok(false, "cena %s não carregou" % nome)
	return null


func _rodar() -> void:
	var vazio := Node.new()
	get_tree().root.add_child(vazio)
	get_tree().current_scene = vazio
	reparent(get_tree().root)
	jogo = get_tree().root.get_node("Jogo")
	get_tree().change_scene_to_file("res://cenas/Titulo.tscn")
	var titulo := await esperar_cena("Titulo")
	ok(titulo != null, "título abre")
	await foto("01_titulo")
	titulo._comecar()

	var rua := await esperar_cena("Rua")
	ok(rua != null, "rua abre")
	await esperar(200)  # intro
	ok(rua.detetive != null and rua.detetive.spr.sprite_frames.get_frame_count("examinar") == 9, "detetive com 3 animações")
	rua.detetive.position.x = 440
	rua._ler_telao()
	await foto("02_telao", 90)
	await aguardar(func(): return jogo.pontos.has("telao") and jogo.pode_agir())
	ok(jogo.pontos.get("telao", 0) == 5, "telão pontua")
	_escolha = 2
	rua.detetive.position.x = 870
	rua._falar_golpista()
	await foto("03_golpista", 30)
	await aguardar(func(): return jogo.flags.has("golpista") and jogo.pode_agir())
	await esperar(70)
	rua.detetive.position.x = 1540
	await foto("04_clinica_fora", 20)
	ok(jogo.pontos.get("golpista", 0) == 10, "recusar o golpista pontua")
	ok(jogo.flags.has("golpista"), "golpista sai de cena")
	rua._entrar()

	var cli := await esperar_cena("Clinica")
	ok(cli != null, "clínica abre")
	cli.detetive.position.x = 300
	await foto("05_recepcao", 20)
	await cli._ler_cartaz()
	ok(jogo.pontos.get("cartaz", 0) == 5, "cartaz pontua")
	cli._falar_bia()
	var lupa: Node = null
	for i in 300:
		await get_tree().process_frame
		lupa = cli.get_node_or_null("Lupa")
		for c in cli.get_children():
			if c is Lupa:
				lupa = c
		if lupa:
			break
	ok(lupa != null, "lupa abre")
	if lupa == null:
		print("debug: dialogo visivel=", jogo.dialogo.visible, " bloqueios=", jogo.bloqueios, " ocupado=", cli.detetive.ocupado, " anim=", cli.detetive.spr.animation, " texto=", jogo.dialogo._texto.text)
		get_tree().quit(1)
		return
	lupa._clicou("hora")
	lupa._clicou("link")
	lupa._clicou("urgencia")
	await foto("06_lupa", 10)
	for id in Lupa.PISTAS:
		lupa._clicou(id)
	ok(lupa.achadas.size() == 6 and lupa.erros == 1, "lupa conta pistas e erros")
	ok(not lupa._bt_fim.disabled, "lupa libera conclusão")
	lupa._concluir()
	ok(jogo.pontos.get("lupa", 0) == 57, "lupa pontua 60 - 3")
	for i in 300:
		await get_tree().process_frame
		if cli.etapa == 1:
			break
	ok(cli.etapa == 1, "depois da lupa, falar com Íris")

	_escolha = 0
	cli.detetive.position.x = 650
	cli._falar_iris()
	await esperar(3)
	await foto("07_iris", 40)
	for i in 600:
		await get_tree().process_frame
		if jogo.dialogo._esperando_escolha:
			break
	await foto("08_quiz", 5)
	var atue: Node = null
	for i in 2000:
		await get_tree().process_frame
		for c in cli.get_children():
			if c is AtueRapido:
				atue = c
		if atue:
			break
	ok(atue != null, "atue rapidamente abre")
	ok(jogo.pontos.has("quiz"), "quiz registrado: %d" % jogo.pontos.get("quiz", -1))
	atue._comecar()
	await esperar(3)
	var botoes: Array = atue._grade.get_children()
	ok(botoes.size() == 10, "10 ações na tela")
	# um erro e depois todas as certas
	for i in AtueRapido.ACOES.size():
		if not AtueRapido.ACOES[i][1]:
			for b in botoes:
				if b.text == AtueRapido.ACOES[i][0]:
					atue._escolheu(i, b)
			break
	for i in AtueRapido.ACOES.size():
		if AtueRapido.ACOES[i][1]:
			for b in botoes:
				if b.text == AtueRapido.ACOES[i][0]:
					atue._escolheu(i, b)
	await foto("09_atue_fim", 10)
	ok(atue._certas.size() == 6 and atue._erros == 1, "ações certas e erro contados")
	ok(jogo.pontos.get("acao", 0) >= 55, "ação pontua: %d" % jogo.pontos.get("acao", 0))
	atue._sair()

	var rel := await esperar_cena("Relatorio")
	ok(rel != null, "relatório abre")
	await foto("10_relatorio", 30)
	ok(jogo.nota() > 0 and jogo.nota() <= 100, "nota: %d" % jogo.nota())
	ok(jogo.caderno.size() >= 12, "caderno com %d anotações" % jogo.caderno.size())
	print("RESULTADO: %d falha(s)" % falhas)
	get_tree().quit(1 if falhas > 0 else 0)
