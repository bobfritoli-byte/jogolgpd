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


func aguardar(cond: Callable, _maximo := 0) -> void:
	var limite := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < limite:
		if cond.call():
			return
		await get_tree().process_frame


func esperar(n := 10) -> void:
	for i in n:
		await get_tree().process_frame


func esperar_cena(nome: String) -> Node:
	var limite := Time.get_ticks_msec() + 15000
	while Time.get_ticks_msec() < limite:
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
	if OS.get_environment("SO").begins_with("historia"):  # só o Modo História, uma fase ou as duas
		for n in [["1", historia], ["2", historia2], ["3", historia3], ["4", historia4], ["5", historia5], ["6", historia6], ["m", pilotagem]]:
			if OS.get_environment("SO") in ["historia", "historia" + n[0]]:
				await n[1].call()
		print("RESULTADO: %d falha(s)" % falhas)
		get_tree().quit(1 if falhas > 0 else 0)
		return
	var com_servidor := OS.get_environment("SERVIDOR") != ""
	jogo.sair_participante()
	get_tree().change_scene_to_file("res://cenas/Titulo.tscn")
	var inicio := await esperar_cena("Titulo")
	ok(inicio != null and not jogo.participante.has("id"), "a tela inicial abre sem pedir cadastro")
	ProjectSettings.set_setting("detetive/cadastro_obrigatorio", true)
	jogo.ir("res://cenas/Titulo.tscn")
	var cad := await esperar_cena("Cadastro")
	ok(cad != null, "com cadastro obrigatório ligado, o título leva ao cadastro")
	ProjectSettings.set_setting("detetive/cadastro_obrigatorio", false)
	await foto("00_cadastro", 20)
	ok(cad.validar() != "", "cadastro vazio é recusado")
	cad.nome.text = "Teste da Silva"
	cad.origem.text = "Unidade Centro"
	cad.email.text = "email-ruim"
	ok(cad.validar().contains("e-mail"), "e-mail inválido é recusado")
	cad.email.text = "teste@exemplo.com"
	ok(cad.validar().contains("aviso"), "exige aceite do aviso de privacidade")
	cad.aceite.button_pressed = true
	ok(cad.validar() == "", "cadastro completo é aceito")
	if com_servidor:
		cad._enviar()
		await aguardar(func(): return jogo.participante.has("id"), 600)
		ok(jogo.participante.has("id"), "servidor devolveu id do participante")
	else:
		jogo.participante = {"id": "teste", "nome": "Teste da Silva", "origem": "Unidade Centro", "email": "teste@exemplo.com"}
		jogo.salvar_participante()
		jogo.ir("res://cenas/Titulo.tscn")
	var titulo := await esperar_cena("Titulo")
	ok(titulo != null, "título abre")
	await foto("01_titulo")
	titulo._comecar(2)

	var rua := await esperar_cena("Rua")
	ok(rua != null, "rua abre")
	await aguardar(func(): return rua.chegou and jogo.pode_agir())  # chegada de moto e intro
	ok(rua.chegou and rua.detetive.visible and not rua.detetive.ocupado, "detetive chega de moto e desce")
	ok(rua.detetive != null and rua.detetive.spr.sprite_frames.get_frame_count("examinar") == 9, "detetive com 3 animações")
	rua.detetive.position.x = rua.X_TELAO - 30
	rua._ler_telao()
	await foto("02_telao", 90)
	await aguardar(func(): return jogo.pontos.has("telao") and jogo.pode_agir())
	ok(jogo.pontos.get("telao", 0) == 5, "telão pontua")
	_escolha = 2
	rua.detetive.position.x = rua.X_GOLPISTA - 35
	rua._falar_golpista()
	await foto("03_golpista", 30)
	await aguardar(func(): return jogo.flags.has("golpista") and jogo.pode_agir())
	await esperar(70)
	rua.detetive.position.x = rua.X_PORTA - 32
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
	for i in 200000:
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
	for i in 200000:
		await get_tree().process_frame
		if cli.etapa == 1:
			break
	ok(cli.etapa == 1, "depois da lupa, falar com Íris")

	_escolha = 0
	cli.detetive.position.x = cli.X_IRIS - 40
	cli._falar_iris()
	await esperar(3)
	await foto("07_iris", 40)
	for i in 200000:
		await get_tree().process_frame
		if jogo.dialogo._esperando_escolha:
			break
	await foto("08_quiz", 5)
	var atue: Node = null
	for i in 200000:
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
	await aguardar(func(): return rel._envio.text != "Enviando o resultado...", 600)
	if com_servidor:
		ok(rel._envio.text == "Resultado registrado.", "resultado do caso 2 enviado ao servidor")
	ok(int(jogo.melhores.get(2, 0)) == jogo.nota(), "melhor nota do caso 2 guardada")
	await caso3(com_servidor)
	await roteiros(com_servidor)
	await telas(com_servidor)
	await perseguicao()
	await perseguicao_3d()
	await historia()
	await historia2()
	await historia3()
	await historia4()
	await historia5()
	await historia6()
	await pilotagem()
	print("RESULTADO: %d falha(s)" % falhas)
	get_tree().quit(1 if falhas > 0 else 0)


func achar(pai: Node, tipo) -> Node:
	for i in 200000:
		for c in pai.get_children():
			if is_instance_of(c, tipo):
				return c
		await get_tree().process_frame
	return null


func caso3(com_servidor: bool) -> void:
	jogo.ir("res://cenas/Titulo.tscn")
	var titulo := await esperar_cena("Titulo")
	titulo._comecar(3)
	var ag := await esperar_cena("Agencia")
	ok(ag != null, "caso 3: escritório do detetive abre")
	await esperar(120)
	ag.detetive.position.x = 380
	await foto("11_agencia", 20)
	await ag._ouvir_recado()
	ok(jogo.pontos.get("recado", 0) == 5, "recado pontua")
	ag._sair()

	var adm := await esperar_cena("Administrativo")
	ok(adm != null, "administrativo abre")
	await esperar(120)
	adm.detetive.position.x = 236
	await adm._ler_mural()
	ok(jogo.pontos.get("mural", 0) == 5, "mural pontua")
	adm.detetive.position.x = 430
	await foto("12_administrativo", 20)
	adm._falar_bia()
	var lig = await achar(adm, Ligacao)
	ok(lig != null, "ligação ao vivo abre")
	await esperar(5)
	await foto("13_ligacao", 10)
	# primeira rodada errada, as outras certas
	lig.responder((lig.certa() + 1) % 3)
	await foto("14_ligacao_erro", 5)
	for r in 4:
		lig.continuar()
		await esperar(2)
		lig.responder(lig.certa())
	lig.continuar()
	ok(lig.acertos == 4, "ligação conta 4 acertos de 5")
	lig.sair()
	ok(jogo.pontos.get("ligacao", 0) == 40, "ligação pontua 40")

	var esc = await achar(adm, Lupa)
	ok(esc != null and esc.modelo == "escuta", "escuta da gravação abre")
	esc._clicou("marca")
	esc._clicou("remoto")
	esc._clicou("codigo")
	await foto("15_escuta", 10)
	for id in Lupa.PISTAS_ESCUTA:
		esc._clicou(id)
	ok(esc.achadas.size() == 6 and esc.erros == 1, "escuta conta pistas e erros")
	esc._concluir()
	ok(jogo.pontos.get("escuta", 0) == 57, "escuta pontua 57")
	await aguardar(func(): return adm.etapa == 1 and jogo.pode_agir())
	ok(adm.etapa == 1, "depois da escuta, falar com Íris")
	adm.detetive.position.x = 826
	await adm._examinar_pc()
	_escolha = 0
	adm.detetive.position.x = 890
	adm._falar_iris()
	await aguardar(func(): return jogo.dialogo._esperando_escolha)
	await foto("16_quiz_iris", 5)
	await aguardar(func(): return adm.etapa == 2 and jogo.pode_agir())
	ok(jogo.pontos.has("quiz3"), "quiz da Íris registrado: %d" % jogo.pontos.get("quiz3", -1))
	adm.detetive.position.x = 1100
	await foto("17_ti", 20)
	adm._ir_dpo()

	var sala := await esperar_cena("SalaDPO")
	ok(sala != null, "sala da encarregada abre")
	await esperar(30)
	sala.detetive.position.x = 470
	await foto("18_sala_dpo", 20)
	sala._falar_juliana()
	var plano = await achar(sala, PlanoResposta)
	ok(plano != null, "plano de resposta abre")
	await esperar(3)
	for c in plano._cartas.get_children():
		if c.get_meta("carta")[0] == "a":
			plano.escolher("a", c.get_meta("carta")[1], c)
			break
	plano.escolher("p", 2, plano.carta_do_passo(2))
	ok(plano.feitos == 0 and plano.armadilhas == 1 and plano.erros_ordem == 1, "armadilha e ordem errada contadas")
	for i in PlanoResposta.PASSOS.size():
		plano.escolher("p", i, plano.carta_do_passo(i))
	await foto("19_plano", 10)
	ok(plano.feitos == 6, "plano completo")
	plano.sair()
	ok(jogo.pontos.get("plano", 0) == 49, "plano pontua 60 - 3 - 8")

	var rel := await esperar_cena("Relatorio")
	ok(rel != null, "relatório do caso 3 abre")
	await foto("20_relatorio3", 30)
	await aguardar(func(): return rel._envio.text != "Enviando o resultado...", 600)
	if com_servidor:
		ok(rel._envio.text == "Resultado registrado.", "resultado do caso 3 enviado ao servidor")
	ok(jogo.caderno.size() >= 10, "caderno do caso 3 com %d anotações" % jogo.caderno.size())
	print("nota do caso 3: ", jogo.nota())


## Joga sozinho cada caso por roteiro (casos 4 em diante), resolvendo os minijogos
## com uma escolha errada no começo para conferir que o erro é registrado.
func roteiros(com_servidor: bool) -> void:
	var ids: Array = jogo.casos.keys()
	ids.sort()
	for c in ids:
		if not jogo.casos[c].get("roteiro", false):
			continue
		jogo.caso = c
		jogo.reiniciar()
		jogo.ir(jogo.dados_caso()["inicio"])
		var inv := await esperar_cena("Investigacao")
		ok(inv != null, "caso %d: cena abre" % c)
		if inv == null:
			continue
		await aguardar(func(): return jogo.pode_agir())
		var etapas: Array = inv.d["etapas"]
		inv.detetive.position.x = float(etapas[0]["x"]) - 60
		await foto("c%02d_cena" % c, 20)
		for i in etapas.size():
			inv.detetive.position.x = float(etapas[i]["x"])
			_escolha = 1
			inv._executar(i)
			var fim := i == etapas.size() - 1
			var limite := Time.get_ticks_msec() + 60000
			var fotografado := false
			while Time.get_ticks_msec() < limite:
				await get_tree().process_frame
				if fim and get_tree().current_scene and get_tree().current_scene.name == "Relatorio":
					break
				if not fim and inv.etapa > i:
					break
				for m in inv.get_children():
					if m is Lupa and not m.get_meta("feito", false):
						m.set_meta("feito", true)
						await esperar(3)
						m._clicou(m.neutros.keys()[0])
						for id in m.pistas:
							m._clicou(id)
						if not fotografado:
							fotografado = true
							await foto("c%02d_lupa" % c, 5)
						ok(m.achadas.size() == m.pistas.size() and m.erros == 1, "caso %d: lupa com %d pistas" % [c, m.pistas.size()])
						m._concluir()
					elif m is Ligacao and not m.get_meta("feito", false):
						m.set_meta("feito", true)
						await esperar(5)
						for r in m.rodadas.size():
							if r > 0:
								m.continuar()
								await esperar(2)
							m.responder(m.certa() if r > 0 else (m.certa() + 1) % 3)
							if r == 1 and not fotografado:
								fotografado = true
								await foto("c%02d_ligacao" % c, 5)
						m.continuar()
						ok(m.acertos == m.rodadas.size() - 1, "caso %d: ligação %d/%d" % [c, m.acertos, m.rodadas.size()])
						m.sair()
					elif m is PlanoResposta and not m.get_meta("feito", false):
						m.set_meta("feito", true)
						await esperar(3)
						for i2 in m.passos.size():
							m.escolher("p", i2, m.carta_do_passo(i2))
						await foto("c%02d_ordem" % c, 5)
						ok(m.feitos == m.passos.size(), "caso %d: ordem completa" % c)
						m.sair()
			ok(fim or inv.etapa > i, "caso %d: etapa %d concluída" % [c, i + 1])
		var rel := await esperar_cena("Relatorio")
		ok(rel != null, "caso %d: relatório abre" % c)
		if rel == null:
			continue
		await foto("c%02d_relatorio" % c, 30)
		await aguardar(func(): return rel._envio.text != "Enviando o resultado...")
		if com_servidor:
			ok(rel._envio.text == "Resultado registrado.", "caso %d: resultado enviado" % c)
		var erradas: int = jogo.respostas.filter(func(r): return not r["ok"]).size()
		ok(jogo.respostas.size() >= 6 and erradas >= 1, "caso %d: %d respostas registradas, %d erradas" % [c, jogo.respostas.size(), erradas])
		for r in jogo.respostas:
			if not Jogo.TEMAS.has(r["tema"]):
				ok(false, "caso %d: tema sem nome %s" % [c, r["tema"]])
		print("caso %d: nota %d, acertos %d%%" % [c, jogo.nota(), jogo.percentual()])


func telas(com_servidor: bool) -> void:
	jogo.ir("res://cenas/Casos.tscn")
	var casos := await esperar_cena("Casos")
	ok(casos != null, "quadro da Academia abre")
	ok(casos._cartoes.size() == 11 and jogo.casos[2]["titulo"].begins_with("Caso 1 ·") and jogo.casos[11]["titulo"].begins_with("Caso 10 ·"), "dez casos, numerados de 1 a 10, mais o extra")
	ok(jogo.casos[2]["titulo_servidor"].begins_with("Caso 2 ·"), "o servidor recebe o título de sempre")
	for c in jogo.casos:
		ok(casos.SINOPSES.has(c) and ResourceLoader.exists("res://assets/menu/caso%02d.png" % c), "caso %d tem foto e sinopse" % c)
	casos.escolher(9)
	ok(casos._det_titulo.text.contains("Reembolso"), "escolher mostra o caso embaixo")
	casos._cartoes[4].pressed.emit()
	ok(casos.escolhido == 4 and get_tree().current_scene == casos, "primeiro toque só escolhe")
	await foto("21_casos", 20)
	jogo.ir("res://cenas/Ranking.tscn")
	var rk := await esperar_cena("Ranking")
	ok(rk != null, "ranking abre")
	if com_servidor:
		await aguardar(func(): return rk._voce.text != "")
		ok(rk._voce.text.begins_with("Sua posição"), "ranking mostra sua posição: " + rk._voce.text)
	await foto("22_ranking", 20)
	jogo.ir("res://cenas/Titulo.tscn")
	await esperar_cena("Titulo")
	await foto("23_titulo", 20)


## Piloto da perseguição: desvia, salta e, se "atras", cola no vazador.
static func pilotar(p: Perseguicao, atras: bool) -> float:
	var risco := func(f: int) -> float:
		var pior := 9.0
		for o in p.obstaculos:
			if o["faixa"] == f and o["x"] > p.x - 100.0:
				pior = minf(pior, maxf(0.0, p._chegada(o["x"] - o["meia"], o["v"])))
		return pior
	if absf(p.y_pista - p.FAIXAS[p.faixa]) < 2.0 and p.salto < 0.0:
		var melhor := p.faixa
		var nota := -1.0
		for f in 3:
			var n: float = minf(risco.call(f), 1.6) * 10.0 - absi(f - p.faixa)
			if atras and f == p.v_faixa:
				n += 4.0
			if absi(f - p.faixa) == 2 and risco.call(1) < 0.7:
				n -= 9.0
			if n > nota:
				nota = n
				melhor = f
		if melhor != p.faixa:
			p.mudar_faixa(signi(melhor - p.faixa))
		elif risco.call(p.faixa) < 0.28:
			p.saltar()
	return 1.0 if atras and p.dist > 170.0 else 0.0


## Abre a cena e espera a nova, mesmo que a atual tenha o mesmo nome.
func abrir_nova(nome: String) -> Node:
	var antes := get_tree().current_scene.get_instance_id()
	jogo.ir("res://cenas/%s.tscn" % nome)
	await aguardar(func(): return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != antes)
	return await esperar_cena(nome)


func perseguicao() -> void:
	var completas := 0
	for motivo in Perseguicao.RESMUNGOS:
		for f in Perseguicao.RESMUNGOS[motivo]:
			ok(ThemeDB.fallback_font.get_string_size(f, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x < 330.0, "resmungo cabe no balão: " + f)
	for rodada in 6:
		seed(100 + rodada)
		var p: Perseguicao = await abrir_nova("Perseguicao")
		if p == null:
			return
		p.set_process(false)
		p.comecar()
		var boa := rodada < 5  # na última, ninguém pilota
		if rodada == 0:  # dois dedos ao mesmo tempo: acelera e troca de faixa
			p._toque = true
			for d in [[0, "ACELERAR"], [1, "SOBE"]]:
				var ev := InputEventScreenTouch.new()
				ev.index = d[0]
				ev.pressed = true
				ev.position = p._botoes()[d[1]].get_center()
				p._unhandled_input(ev)
			ok(p._eixo() == 1.0 and p.faixa == 0, "botões de toque aceleram e trocam de faixa juntos")
			p._dedos.clear()
		for i in 60 * 80:
			if not p.correndo:
				break
			p.passo(1.0 / 60.0, pilotar(p, true) if boa else 0.0)
		ok(p.acabou, "perseguição %d termina (%.0f s, %d letras, %d de %d fichas, %d batidas)" % [rodada + 1, p.t, p.lidas, p.pegas, p.caidas, p.batidas])
		ok(p._sacos.has("inicio") and p._sacos.has("batida") == (p.batidas > 0), "o detetive resmunga (%d motivos)" % p._sacos.size())
		if p.lidas == 7:
			completas += 1
		await aguardar(func(): return p._painel != null)
	ok(completas >= 3, "dá para anotar a placa inteira (%d de 5)" % completas)
	for lidas in [7, 3, 0]:
		Perseguicao.resultado = {"placa": "ACEH2K3", "lidas": lidas, "pegas": 10, "caidas": 30}
		var b := await abrir_nova("Boletim")
		await aguardar(func(): return jogo.pode_agir() and jogo.caderno.size() > 0)
		await esperar(60)
		b.abrir()
		await aguardar(func(): return b._camada != null)
		for c in b.campos:
			ok(c["o"].size() == 3 and c["o"][0] != c["o"][1] and c["o"][1] != c["o"][2] and c["o"][0] == c["c"], "B.O. com %d letras: campo %s" % [lidas, c["nome"]])
			b.responder(c["o"][1])
			ok(b._retorno.text == c["fb"][1], "erro explicado")
			b.responder(c["c"])
			b.continuar()
		ok(b.pronto and b.de_primeira == 0, "B.O. registrado")
		ok(jogo.melhores.has(100), "o caso extra ganha carimbo")


## Piloto da versão 3D: [lado, acelera].
static func pilotar_3d(p: Perseguicao3D, atras: bool) -> Array:
	var alvo := p.x
	var nota := -INF
	for i in 17:
		var cx := -4.0 + i * 0.5
		var n := -absf(cx - p.x) * 1.2
		if atras:
			n -= absf(cx - p.v_x) * (1.0 if p.lidas < 7 else 0.3)
		for f in p.fichas:
			if f["s"] > p.s and f["s"] < p.s + 16.0 and absf(f["x"] - cx) < 0.8:
				n += 1.2
		for o in p.obstaculos:
			var chega := p._chegada(o)
			var ao_lado: bool = absf(o["s"] - p.s) < o["meia"] + 2.0
			if o["s"] < p.s - o["meia"] - 1.5 or chega > 1.7:
				continue
			if absf(o["x"] - cx) < o["larg"] + 0.75:
				n -= 40.0
			elif ao_lado and signf(o["x"] - p.x) != signf(o["x"] - cx):
				n -= 60.0
		if n > nota:
			nota = n
			alvo = cx
	for o in p.obstaculos:
		if o["v"] == 0.0 and o["s"] > p.s and o["s"] - p.s < p.vel * 0.3 and absf(o["x"] - p.x) < o["larg"] + 0.3:
			p.saltar()
	return [clampf((alvo - p.x) * 1.6, -1.0, 1.0), 1.0 if atras and p.dist > 9.0 else 0.0]


func perseguicao_3d() -> void:
	var completas := 0
	for rodada in 4:
		seed(300 + rodada)
		Perseguicao3D.escolha_leve = rodada % 2  # metade das corridas no modo leve
		var p: Perseguicao3D = await abrir_nova("Perseguicao3D")
		if p == null:
			return
		p.set_process(false)
		p.comecar()
		for i in 60 * 80:
			if not p.correndo:
				break
			var c: Array = pilotar_3d(p, true) if rodada < 3 else [0.0, 0.0]
			p.passo(1.0 / 60.0, c[0], c[1])
			if i % 20 == 0:
				p.rua.acompanhar(p.s)
		ok(p.acabou, "perseguição 3D %d termina (%.0f s, %d letras, %d de %d fichas, %d batidas, %.0f m)" % [rodada + 1, p.t, p.lidas, p.pegas, p.caidas, p.batidas, p.s])
		ok(p.s + 200.0 < Rua3D.TOTAL, "a rua 3D não acaba antes")
		if rodada % 2 == 1:
			ok(p.s + 150.0 < p.rua._quarteiroes.size() * Rua3D.QUARTEIRAO, "modo leve: rua montada até o fim (%d quarteirões)" % p.rua._quarteiroes.size())
			var pecas := 0
			for q in p.rua._quarteiroes.values():
				pecas = maxi(pecas, q.get_child_count())
			ok(pecas <= 8, "modo leve: no máximo %d malhas por quarteirão" % pecas)
		if rodada == 0:  # três dedos: vira, acelera e salta ao mesmo tempo
			p.correndo = true
			p.salto = -1.0
			for d in [[0, "DIR"], [1, "ACELERAR"], [2, "SALTAR"]]:
				var ev := InputEventScreenTouch.new()
				ev.index = d[0]
				ev.pressed = true
				ev.position = p._botoes()[d[1]].get_center()
				p._unhandled_input(ev)
			ok(p._lado() == 1.0 and p._acelera() == 1.0 and p.salto >= 0.0, "toque na 3D: vira, acelera e salta juntos")
			p._dedos.clear()
			p.correndo = false
		if rodada == 0:  # a poça espirra, segura a moto por um instante e só vale uma vez
			p.rua.pocas = [{"s": p.s, "x": p.x, "rx": 1.0, "rz": 2.0}]
			p._escorrega = 0.0
			var antes := p.vel
			p._passar_nas_pocas()
			p._passar_nas_pocas()
			ok(p._escorrega > 0.0 and is_equal_approx(p.vel, antes * 0.95), "a poça faz a moto escorregar uma vez")
		if p.lidas == 7:
			completas += 1
		await aguardar(func(): return is_instance_valid(p._painel) and p._painel.is_inside_tree())
	Perseguicao3D.escolha_leve = -1
	ok(completas >= 2, "dá para anotar a placa na versão 3D (%d de 3)" % completas)


## Anda até um ponto da lista pelo caminho livre, como uma pessoa faria.
func caminhar(h: Historia, id: String) -> bool:
	var alvo: Dictionary = {}
	for p in h.pontos:
		if p["id"] == id:
			alvo = p
	if alvo.is_empty():
		return false
	var g := AStarGrid2D.new()
	var area := Rect2i(-60, -640, 120, 320) if h.lugar == "rua" else Rect2i(-40, 1, 80, 18)
	g.region = area
	g.cell_size = Vector2(0.25, 0.25)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	var perto := Vector2i.ZERO
	var nota := INF
	var de := Vector2i(roundi(h.pos.x * 4.0), roundi(h.pos.z * 4.0))
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var q := Vector3(x * 0.25, 0, y * 0.25)
			if h._desviar(q).distance_to(q) > 0.01:
				g.set_point_solid(Vector2i(x, y))
	g.set_point_solid(de, false)
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var d := Vector2(x * 0.25 - alvo["pos"].x, y * 0.25 - alvo["pos"].z).length()
			if d < 1.6 and d < nota and not g.is_point_solid(Vector2i(x, y)) and not g.get_id_path(de, Vector2i(x, y)).is_empty():
				nota = d
				perto = Vector2i(x, y)
	if nota == INF:
		return false
	for c in g.get_point_path(de, perto):
		for i in 40:
			var falta := Vector3(c.x, 0, c.y) - h.pos
			falta.y = 0.0
			if falta.length() < 0.12:
				break
			var l := falta.normalized().rotated(Vector3.UP, -h.giro)
			h.passo(1.0 / 60.0, Vector2(l.x, -l.z) * minf(1.0, falta.length() * 3.0))
			h.tempo += 1.0 / 60.0
		h._mover_gente(1.0 / 60.0)
	h._ritmo = 0.0
	if h.ponto_perto().get("id", "") != id:
		print("     perto de \"%s\", em %s; \"%s\" a %.2f" % [h.ponto_perto().get("id", "nada"), h.pos, id, nota])
	return h.ponto_perto().get("id", "") == id


## Vai até o ponto e faz o que há para fazer, lendo o papel se abrir um.
func investigar(h: Historia, id: String) -> void:
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)
	ok(caminhar(h, id), "história: chega até \"%s\" (%s)" % [id, h.lugar])
	for p in h.pontos:  # se outro ponto estiver colado, ainda assim testa este
		if p["id"] == id and h.ponto_perto().get("id", "") != id:
			h.pos = p["pos"]
	h.agir()
	if h.fase.papeis.has(id):
		await aguardar(func(): return h.get_children().any(func(n): return n is Documento and n._fechar))
		var doc: Documento = h.get_children().filter(func(n): return n is Documento)[0]
		doc.marcar((int(h.fase.papeis[id]["certa"]) + 1) % doc.linhas.size())
		ok(not doc.resolvido, "história: linha errada não vale em %s" % id)
		doc.marcar(int(h.fase.papeis[id]["certa"]))
		await esperar(3)
		doc._sair()
	await esperar(4)
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)


func computador(h: Historia) -> void:
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)
	ok(caminhar(h, "computador"), "história: chega ao computador da Zaíra")
	h.agir()
	await aguardar(func(): return h.get_children().any(func(n): return n is Computador))
	var c: Computador = h.get_children().filter(func(n): return n is Computador)[0]
	c.consultar()
	ok(c.linhas_na_tela().size() > 6, "história: o computador responde")
	c.sair()
	await esperar(4)
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)


## Senta na tenda e liga até "quantas" provas, errando a primeira.
func pensar(h: Historia, quantas: int) -> void:
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)
	ok(caminhar(h, "pensar"), "história: chega ao lugar de pensar")
	h.agir()
	await aguardar(func(): return h.get_children().any(func(n): return n is Mente))
	var m: Mente = h.get_children().filter(func(n): return n is Mente)[0]
	for i in quantas:
		await aguardar(func(): return m.atual != "" or (m.pendentes.is_empty() and m._t > 2.0))
		if m.atual == "":
			break
		var certo: String = m.ligacoes[m.atual][1]
		var antes := m.feitas.size()
		m.ligar("na" if certo != "na" else "lista")
		if m.feitas.size() != antes:
			ok(false, "história: ligação errada não vale")
		m.ligar(certo)
	await esperar(4)
	if quantas > 20:
		await aguardar(func(): return m.completo)
		ok(m.completo, "história: o grafo se completa")
	m.sair()
	await esperar(4)
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)


## Mede quanto o pé apoiado sai do lugar enquanto o corpo anda.
func pes_no_chao() -> void:
	for quem in ["detetive", "celia"]:
		for vel in ([1.0, 1.65, 3.75] if quem == "detetive" else [1.0, 1.3]):
			var b := Boneco3D.criar(quem)
			get_tree().current_scene.add_child(b)
			var passos := [0]
			b.pisou.connect(func(): passos[0] += 1)
			var antes := {}
			var desvios := []
			for i in 360:
				b.position.z -= vel / 60.0
				b.mover(1.0 / 60.0, vel, Vector3(0, 0, -1))
				var agora := {}
				for l in ["L", "R"]:
					agora[l] = b._esq.global_transform * b._esq.get_bone_global_pose(b._esq.find_bone("Bip01 %s Toe0" % l)).origin
				var apoio: String = "L" if agora["L"].y < agora["R"].y else "R"
				if i > 60 and agora[apoio].y < 0.03 and antes[apoio].y < 0.03:
					desvios.append(absf(agora[apoio].z - antes[apoio].z))
				antes = agora
			desvios.sort()
			var tipico: float = desvios[desvios.size() / 2]
			ok(tipico < vel / 60.0 * 0.2, "%s a %.2f m/s: o pé apoiado sai %.1f mm por quadro (o corpo anda %.0f mm)" % [quem, vel, tipico * 1000.0, vel / 60.0 * 1000.0])
			ok(passos[0] in range(6, 40), "%s a %.2f m/s: %d pisadas em 6 s" % [quem, vel, passos[0]])
			b.queue_free()


func historia() -> void:
	pes_no_chao()
	for leve in 2:
		Perseguicao3D.escolha_leve = leve
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
		var h: Historia = await abrir_nova("Historia")
		if h == null:
			return
		h.comecar()
		await aguardar(func(): return jogo.pode_agir())
		ok(jogo._trilha == "ultima_ficha", "música: o Modo História tem a sua")
		jogo.ligar_musica(false)
		ok(jogo._musica.stream_paused, "música: desliga")
		var aj := ConfigFile.new()
		aj.load(jogo.ARQ_AJUSTES)
		ok(aj.get_value("som", "musica") == false, "música: a escolha fica salva")
		jogo.ligar_musica(true)
		ok(not jogo._musica.stream_paused, "música: liga de novo")
		await investigar(h, "p_agencia")
		ok(h.lugar == "rua", "história: a agência só abre na hora certa")
		await investigar(h, "rodgers")
		ok(h.fase.conhece_rodgers and "sobrado" in h.fase.dica(), "história: o Rodgers se apresenta e dá a primeira dica")
		var onde: int = h.fase.etapa
		var dicas := {}
		for e in Fase1.FIM + 1:
			h.fase.etapa = e
			dicas[h.fase.dica()] = true
		h.fase.etapa = onde
		ok(dicas.size() == Fase1.FIM + 1 and not dicas.has(""), "história: cada etapa tem a sua dica")
		for id in ["Olhar o sedã prata", "tiao", "caramelo", "bar", "folheto", "cartaz", "Olhar o ligeirinho", "gato_preto"]:
			await investigar(h, id)
		for i in 240:
			h._mover_bichos(1.0 / 60.0)
		ok(h.fase.caramelo and h._bichos["caramelo"]["no"].position.distance_to(h.pos) < 2.0, "história: o caramelo acompanha o detetive")
		await investigar(h, "p_casa")
		ok(h.lugar == "casa", "história: entra na casa")
		for id in ["lourdes", "bloco", "boleto", "foto", "remedio", "extrato"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase1.AGENCIA, "história: três papéis levam à agência")
		await investigar(h, "sai")
		await investigar(h, "p_agencia")
		await investigar(h, "celia")
		ok(h.fase.etapa == Fase1.PERMISSAO, "história: a atendente pede autorização")
		await investigar(h, "mural")
		await investigar(h, "sai")
		if leve == 1:  # sai no meio e volta de onde parou
			h._salvar()
			h = await abrir_nova("Historia")
			var cf := ConfigFile.new()
			cf.load(Historia.ARQ)
			h.comecar(cf)
			await esperar(5)
			ok(h.fase.etapa == Fase1.PERMISSAO and h.fase.pistas.size() == 9 and jogo.caderno.size() == 9, "história: continua de onde parou")
		await investigar(h, "p_casa")
		await investigar(h, "lourdes")
		await investigar(h, "sai")
		await investigar(h, "p_agencia")
		await investigar(h, "celia")
		for id in ["rascunho", "postit"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase1.VOLTAR, "história: o aviso e a senha fecham a agência")
		await investigar(h, "sai")
		caminhar(h, "folheto")
		await aguardar(func(): return h.fase._largou and jogo.pode_agir())
		await investigar(h, "cracha")
		ok(h.fase.etapa == Fase1.PENSAR and h.clareza < 100.0, "história: com o crachá, é hora de pensar (clareza %d)" % h.clareza)
		await investigar(h, "p_tenda")
		ok(h.lugar == "tenda", "história: entra na tenda da Zaíra")
		await esperar(50)
		ok(jogo._trilha == "zaira" and jogo._musica.stream.resource_path.ends_with("zaira.ogg"), "música: a tenda tem a da Zaíra")
		await computador(h)
		for id in ["Ouvir o radinho", "Olhar o retrato", "Ver a carta no chão", "Olhar a bola de cristal"]:
			await investigar(h, id)
		await pensar(h, 4)
		ok(h.fase.etapa == Fase1.PENSAR and h.grafo.size() == 4 and h.clareza == 100.0, "história: sai no meio do raciocínio e ele fica guardado")
		await pensar(h, 99)
		ok(h.fase.etapa == Fase1.CONTAR and h.grafo.size() == Fase1.TOTAL, "história: %d provas ligadas mostram o caminho do dado" % h.grafo.size())
		await investigar(h, "sai")
		await esperar(50)
		ok(jogo._trilha == "ultima_ficha" and jogo._musica.stream.resource_path.ends_with("ultima_ficha.ogg"), "música: na rua volta A Última Ficha")
		await investigar(h, "p_casa")
		ok(caminhar(h, "lourdes"), "história: volta à Dona Lourdes")
		h.agir()
		await aguardar(func(): return h.fase.etapa == Fase1.FIM and is_instance_valid(h._painel))
		ok(h.fase.pistas.size() == Fase1.TOTAL, "história: %d de %d pistas" % [h.fase.pistas.size(), Fase1.TOTAL])
		print("     andando: %.0f s" % h.tempo)
	Perseguicao3D.escolha_leve = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))


## A Fase 2 inteira: banco, pensão, sala 12, a briga e o grafo do dinheiro.
func historia2() -> void:
	for leve in 2:
		Perseguicao3D.escolha_leve = leve
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
		Historia.qual = 2
		var h: Historia = await abrir_nova("Historia")
		if h == null:
			return
		ok(h.fase is Fase2 and h.rua is Calcadao3D, "fase 2: abre no calçadão")
		ok(Fase2.PAPEIS.values().all(func(p): return p["certa"] < p["linhas"].size() and p["nota"].size() == 2), "fase 2: papéis completos")
		var q: Dictionary = Fase2.QUADRO
		ok(q["ligacoes"].size() == Fase2.TOTAL and q["ligacoes"].keys().all(func(p): return q["volta"].has(p) and q["centros"].has(q["ligacoes"][p][1])), "fase 2: %d provas no quadro" % q["ligacoes"].size())
		h.comecar()
		await aguardar(func(): return jogo.pode_agir())
		for id in ["p_banco", "p_pensao", "p_escritorio"]:
			await investigar(h, id)
			ok(h.lugar == "rua", "fase 2: %s só abre na hora certa" % id)
		await investigar(h, "rodgers")
		ok(h.fase.conhece_rodgers and "Lourdes" in h.fase.dica(), "fase 2: o Rodgers dá a primeira dica")
		var dicas := {}
		for e in Fase2.FIM + 1:
			h.fase.etapa = e
			dicas[h.fase.dica()] = true
		h.fase.etapa = Fase2.CHEGAR
		ok(dicas.size() == Fase2.FIM + 1, "fase 2: cada etapa tem a sua dica")
		for id in ["ajudante_a", "ajudante_b", "Olhar o motor", "vigia", "Olhar as flores", "renda", "placas", "Olhar o cartaz grande", "gato_laranja", "Olhar o bondinho", "capivara", "cida", "caramelo", "Olhar a igreja", "Olhar a estufa"]:
			await investigar(h, id)
		ok(h.fase.caramelo and h.fase.conhece_capivara and h.fase.falou_ajudantes, "fase 2: bichos e ajudantes respondem")
		h.pos = Vector3(2.2, 0, -137.0)
		h._ritmo = 3.0
		h.fase._mover_pombos(0.016)
		ok(h.fase._pombos.any(func(p): return p["voa"] > 0.0), "fase 2: os pombos voam de quem corre")
		h._ritmo = 0.0
		await investigar(h, "lourdes")
		ok(h.fase.etapa == Fase2.PIX, "fase 2: ela conta do Pix")
		await investigar(h, "pix")
		await investigar(h, "p_banco")
		ok(h.lugar == "banco", "fase 2: entra no banco")
		for id in ["gerente", "cartaz_med", "caderneta", "Usar o caixa eletrônico", "Olhar o cofre", "lourdes", "contrato"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase2.RASTRO, "fase 2: o contrato leva ao Jéferson")
		await investigar(h, "sai")
		await investigar(h, "cida")
		if leve == 1:
			h._salvar()
			h = await abrir_nova("Historia")
			var cf := ConfigFile.new()
			cf.load(Historia.ARQ)
			h.comecar(cf)
			await esperar(5)
			ok(h.fase.etapa == Fase2.PENSAO and h.fase.pistas.size() == 7 and h.fase.conhece_capivara, "fase 2: continua de onde parou (%d pistas)" % h.fase.pistas.size())
		await investigar(h, "p_pensao")
		for id in ["jeferson", "Olhar a bolsa de entrega", "Olhar pela janela", "celular", "selfie"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase2.SALA, "fase 2: o celular e a ficha levam à sala 12")
		await investigar(h, "sai")
		await investigar(h, "p_escritorio")
		for id in ["telefone", "Olhar a trituradora", "Ler o quadro", "lista", "recibo"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase2.BRIGA, "fase 2: com as provas, vem encrenca")
		ok(caminhar(h, "sai"), "fase 2: sai do prédio")
		h.agir()
		await aguardar(func(): return not h._duelo.is_empty())
		h.clareza = 60.0
		var antes: float = h.clareza
		h._duelo["toque"] = -int(h._duelo["lado"])  # erra a primeira de propósito
		await aguardar(func(): return h.clareza < antes)
		ok(h.clareza < antes, "fase 2: desviar para o lado errado custa clareza")
		for i in 3:
			await aguardar(func(): return not h._duelo.is_empty() and h._duelo["feitos"] == i and h._duelo["certo"] == 0)
			h._duelo["toque"] = h._duelo["lado"]
			await aguardar(func(): return h._duelo.is_empty() or h._duelo["feitos"] == i + 1)
		await aguardar(func(): return h.fase._brigou and jogo.pode_agir() and not h._ocupado)
		ok(h._duelo.is_empty() and h.hud.visible, "fase 2: três desvios vencem a briga")
		await investigar(h, "mochila")
		ok(h.fase.etapa == Fase2.PENSAR and h._vilao.is_empty(), "fase 2: a mochila entrega o caderno")
		await pensar(h, 4)
		ok(h.fase.etapa == Fase2.PENSAR and h.grafo.size() == 4 and h.clareza == 100.0, "fase 2: o raciocínio fica guardado")
		await pensar(h, 99)
		ok(h.fase.etapa == Fase2.CONTAR and h.grafo.size() == Fase2.TOTAL, "fase 2: %d provas mostram o caminho do dinheiro" % h.grafo.size())
		await investigar(h, "jeferson")
		ok(caminhar(h, "lourdes"), "fase 2: volta à Dona Lourdes")
		h.agir()
		await aguardar(func(): return h.fase.etapa == Fase2.FIM and is_instance_valid(h._painel))
		ok(h.fase.pistas.size() == Fase2.TOTAL, "fase 2: %d de %d pistas" % [h.fase.pistas.size(), Fase2.TOTAL])
		print("     andando: %.0f s" % h.tempo)
	Historia.qual = 1
	Perseguicao3D.escolha_leve = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))


## A Fase 3 inteira: a entrevista, a equipe, as sabotagens, o café e a denúncia.
func historia3() -> void:
	for leve in 2:
		Perseguicao3D.escolha_leve = leve
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
		Historia.qual = 3
		var h: Historia = await abrir_nova("Historia")
		if h == null:
			return
		ok(h.fase is Fase3 and h.rua is Centro3D, "fase 3: abre na rua velha")
		ok(Fase3.PAPEIS.values().all(func(p): return p["certa"] < p["linhas"].size() and p["nota"].size() == 2), "fase 3: papéis completos")
		var q: Dictionary = Fase3.QUADRO
		ok(q["ligacoes"].size() == Fase3.TOTAL and q["ligacoes"].keys().all(func(p): return q["volta"].has(p) and q["centros"].has(q["ligacoes"][p][1]) and ResourceLoader.exists("res://assets/historia/%s.png" % p)), "fase 3: %d provas no quadro" % q["ligacoes"].size())
		h.comecar()
		await aguardar(func(): return jogo.pode_agir())
		for id in ["p_predio", "p_gabinete"]:
			await investigar(h, id)
			ok(h.lugar == "rua", "fase 3: %s só abre na hora certa" % id)
		await investigar(h, "rodgers")
		var dicas := {}
		for e in Fase3.FIM + 1:
			h.fase.etapa = e
			dicas[h.fase.dica()] = true
		h.fase.etapa = Fase3.VAGA
		ok(h.fase.conhece_rodgers and dicas.size() == Fase3.FIM + 1, "fase 3: cada etapa tem a sua dica")
		for id in ["ajudante_a", "ajudante_b", "Olhar a pipa no fio", "beto", "cida", "caramelo", "Olhar a caçamba", "Olhar o sofá", "Olhar a fachada", "vaga"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase3.SITE, "fase 3: a vaga leva à pesquisa")
		await investigar(h, "site")
		ok(h.fase.etapa == Fase3.PREDIO and h.fase.pistas.has("curriculo"), "fase 3: currículo só com o necessário")
		await investigar(h, "p_predio")
		ok(h.lugar == "saguao", "fase 3: entra no Edifício Imperial")
		for id in ["anselmo", "louro", "Olhar o elevador", "Olhar as caixas de correio", "Olhar o balde", "sobe"]:
			await investigar(h, id)
		ok(h.lugar == "central" and h.fase.etapa == Fase3.ENTREVISTA, "fase 3: chega à central")
		for id in ["suelen", "Olhar as caixas de pizza", "Olhar a mesa do chefe", "Olhar as caixas", "botelho"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase3.TESTE and h.fase.medidor.is_empty(), "fase 3: passa na entrevista")
		await investigar(h, "codigo")
		ok(h.fase.etapa == Fase3.EQUIPE, "fase 3: contratado")
		await investigar(h, "desce")
		ok(h.lugar == "central", "fase 3: não some no primeiro dia")
		for id in ["mural", "suelen", "neide", "wellington"]:
			await investigar(h, id)
		ok(h.fase.papos == ["neide", "wellington"], "fase 3: duas conversas")
		if leve == 1:
			h._salvar()
			h = await abrir_nova("Historia")
			var cf := ConfigFile.new()
			cf.load(Historia.ARQ)
			h.comecar(cf)
			await esperar(5)
			ok(h.lugar == "central" and h.fase.etapa == Fase3.EQUIPE and h.fase.papos.size() == 2 and h.fase.viu_suelen, "fase 3: continua de onde parou")
		for id in ["priscila", "gilberto"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase3.SABOTAR and h.fase.medidor.is_empty(), "fase 3: a equipe se abre")
		for id in ["roteiro", "armario", "voz"]:
			await investigar(h, id)
		await investigar(h, "programa")
		ok(h.fase.feitas.is_empty(), "fase 3: o terminal fica por último")
		for id in ["cabo", "musica"]:
			await investigar(h, id)
		ok(h.fase.feitas == ["cabo", "musica"] and h.fase.trilha_de("central") == "zaira", "fase 3: cabo e música")
		ok(caminhar(h, "programa"), "fase 3: vai ao terminal")
		h.clareza = 100.0
		h.agir()
		await aguardar(func(): return h.get_children().any(func(n): return n is Programa))
		var p: Programa = h.get_children().filter(func(n): return n is Programa)[0]
		for i in p.cartas.size():  # as iscas e a última linha não entram agora
			if p.cartas[i][1] != 0:
				p.tocar(i)
		ok(p.feitas == 0 and h.clareza < 100.0, "fase 3: instrução errada custa clareza")
		for k in Fase3.TERMINAL["certas"].size():
			for i in p.cartas.size():
				if p.cartas[i][1] == k:
					p.tocar(i)
		ok(p.pronto, "fase 3: o programa fica pronto")
		p.sair()
		await esperar(6)
		await aguardar(func(): return h.fase.etapa == Fase3.DESCONFIA and jogo.pode_agir() and not h._ocupado and h._fixa.is_empty())
		ok(not h.fase._cochicho_agora and h.fase.feitas.size() == 3, "fase 3: o Botelho desconfia")
		await investigar(h, "suelen")
		await investigar(h, "botelho")
		ok(h.fase.amigo and h.fase.pistas.has("vozes") and h.fase.etapa == Fase3.PROVAS, "fase 3: ganha a amizade e avisa da consulta")
		if leve == 0:
			await investigar(h, "suelen")
			ok(h.fase.pistas.has("visitas"), "fase 3: a Suélen mostra o livro")
		for id in ["extrato", "gravacao"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase3.CAFE, "fase 3: com as provas, café para todos")
		await investigar(h, "desce")
		await investigar(h, "sai")
		ok(h.lugar == "rua", "fase 3: desce para a rua")
		await investigar(h, "cida")
		await investigar(h, "neide")
		ok(h.fase.etapa == Fase3.VOLTAR and h.fase.pistas.has("visitas"), "fase 3: a equipe abre o jogo")
		await investigar(h, "p_gabinete")
		ok(h.lugar == "gabinete" and h.fase.etapa == Fase3.PENSAR, "fase 3: volta ao escritório")
		for id in ["Olhar o arquivo", "Olhar pela janela", "Olhar o chapéu"]:
			await investigar(h, id)
		await pensar(h, 99)
		ok(h.fase.etapa == Fase3.LIGAR and h.grafo.size() == Fase3.TOTAL, "fase 3: %d provas ligadas" % h.grafo.size())
		await investigar(h, "telefone")
		ok(h.fase.etapa == Fase3.EMAIL, "fase 3: a delegada espera o e-mail")
		ok(caminhar(h, "email"), "fase 3: vai ao computador")
		h.agir()
		await aguardar(func(): return h.get_children().any(func(n): return n is Email))
		var e: Email = h.get_children().filter(func(n): return n is Email)[0]
		for i in e.marcados.size():
			e._marcar(true, i)
		e.mandar()
		ok(not e.enviado, "fase 3: a lista aberta não vai")
		for i in e.marcados.size():
			e._marcar(Fase3.CARTA["anexos"][i][1], i)
		e._marcar(false, 0)
		e.mandar()
		ok(not e.enviado, "fase 3: falta prova, não vai")
		e._marcar(true, 0)
		e.mandar()
		ok(e.enviado, "fase 3: denúncia enviada")
		await aguardar(func(): return h.fase.etapa == Fase3.RADIO and jogo.pode_agir() and not h._ocupado)
		ok(caminhar(h, "radio"), "fase 3: vai à poltrona")
		h.agir()
		await aguardar(func(): return h.fase.etapa == Fase3.FIM and is_instance_valid(h._painel))
		ok(h.fase.pistas.size() == Fase3.TOTAL, "fase 3: %d de %d pistas" % [h.fase.pistas.size(), Fase3.TOTAL])
		print("     andando: %.0f s" % h.tempo)
	Historia.qual = 1
	Perseguicao3D.escolha_leve = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))


## Conversa com quem está longe do alcance, como o pessoal do pedalinho.
func de_longe(h: Historia, id: String) -> void:
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)
	var p: Dictionary = h.pontos.filter(func(q): return q["id"] == id)[0]
	h.pos = p["ao_lado"]
	ok(h._desviar(h.pos).distance_to(h.pos) < 0.05 and h.ponto_perto().get("id", "") == id, "história: alcança \"%s\" de longe" % id)
	h.agir()
	await esperar(4)
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)


## Dirige a missão de moto da história, do começo à cena do fim.
func dirigir(h: Historia) -> void:
	await aguardar(func(): return h.pilotagem != null and h.pilotagem._pronta >= 1.0 and h.pilotagem._painel != null)
	var p := h.pilotagem
	p.partir()
	p.set_process(false)
	var voltas := 0
	while p.andando and voltas < 6000:
		for k in 6:
			if p.andando:
				var c := p.piloto_automatico()
				p.passo(1.0 / 60.0, c[0], c[1], c[2], false)
		p._posicionar(0.1)
		voltas += 1
		await get_tree().process_frame
		if p._painel != null:
			break
	p.set_process(true)
	ok(p.marco != Vector3.INF and p._painel == null, "moto: alcança o alvo em %.0f s, com %d batida(s), %d envelope(s)" % [p.tempo, p.batidas, p.recolhidas])
	await aguardar(func(): return h.pilotagem == null)


## A moto sozinha: acelera, vira, derrapa, freia, bate, salta e não sai do mapa.
func pilotagem() -> void:
	var cena := await abrir_nova("Passeio")
	var p: Pilotagem = cena.get_child(0)
	await aguardar(func(): return p._painel != null)
	p.partir()
	p.set_process(false)
	var anda := func(n: int, lado: float, gas: float, freio: float, mao := false):
		for i in n:
			p.passo(1.0 / 60.0, lado, gas, freio, mao)
	p.carros.clear()
	anda.call(120, 0.0, 1.0, 0.0)
	ok(p.rapidez() > 17.0 and absf(p.pos.x - 2.9) < 0.1, "moto: em 2 s, %.0f km/h em linha reta" % (p.rapidez() * 3.6))
	var antes := p.pos
	p.vel = p.frente() * 20.0
	p.pos = Vector3(2.9, 0, 20.0)
	var r0 := p.rumo
	anda.call(40, 1.0, 0.0, 0.0)
	var normal := absf(wrapf(p.rumo - r0, -PI, PI))
	p.rumo = r0
	p.vel = p.frente() * 20.0
	p.pos = Vector3(2.9, 0, 20.0)
	anda.call(40, 1.0, 0.0, 0.0, true)
	var solta := absf(wrapf(p.rumo - r0, -PI, PI))
	ok(solta > normal * 1.2 and p._derrapa > 3.0, "moto: com o freio de mão ela vira mais e escorrega (%.2f contra %.2f)" % [solta, normal])
	anda.call(150, 0.0, 0.0, 1.0)
	ok(absf(p.rapidez()) < 4.0, "moto: freia")
	p.pos = Vector3(0, 0, 20.0)
	p.rumo = PI / 2.0  # de frente para os prédios
	p.vel = p.frente() * 25.0
	p._vira = 0.0
	anda.call(90, 0.0, 1.0, 0.0)
	ok(p.batidas > 0 and not p.cidade.solido_em(p.pos), "moto: bate no prédio e não atravessa")
	for r in p.cidade.rampas:
		p.no_ar = false
		p.rumo = r["giro"]
		p.pos = r["onde"] + Vector3(0, 0, 3.0).rotated(Vector3.UP, r["giro"])
		p.altura = 0.16
		p.vel = p.frente() * 22.0
		p._vira = 0.0
		var alto := 0.0
		for i in 150:
			p.passo(1.0 / 60.0, 0.0, 1.0, 0.0, false)
			alto = maxf(alto, p.altura)
		ok(alto > 2.6 and p.altura < 0.5, "moto: a rampa joga a %.1f m e ela volta ao chão" % alto)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var fora := false
	for i in 4000:
		if i % 40 == 0:
			p._manche = rng.randf_range(-1.0, 1.0)
		p.passo(1.0 / 60.0, p._manche, 1.0, 0.0, i % 300 < 30)
		fora = fora or absf(p.pos.x) > Cidade3D.LIMITE + 0.1 or absf(p.pos.z) > Cidade3D.LIMITE + 0.1 or is_nan(p.pos.x)
	ok(not fora, "moto: um minuto no susto e continua no mapa")
	for l in Cidade3D.LUGARES:
		ok(not p.cidade.solido_em(l[2]), "moto: dá para parar em \"%s\"" % l[0])
	p._manche = 0.0
	p.pos = Cidade3D.LUGARES[4][2]
	p.vel = Vector3.ZERO
	p.set_process(true)
	ok(p._pode_descer(), "moto: no círculo de luz, dá para descer")
	p.descer()
	var h: Historia = await esperar_cena("Historia")
	ok(h != null and h.fase is Fase5, "moto: descer no museu abre a fase 5")
	Historia.qual = 1


## Resolve a comparação de ondas, errando a primeira de cada rodada.
func comparar_ondas(h: Historia) -> void:
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)
	ok(caminhar(h, "cabine_3"), "história: chega à cabine 3")
	h.agir()
	await aguardar(func(): return h.get_children().any(func(n): return n is Ondas))
	var o: Ondas = h.get_children().filter(func(n): return n is Ondas)[0]
	for rodada in 2:
		o.tocar(0)
		ok(o.passo == rodada and not o.pronto, "história: onda errada não encaixa")
		o.tocar(o.certa)
		await esperar(2)
	ok(o.pronto, "história: a faixa 1 encaixa na cabine 3")
	var iguais := 0
	for c in 2:  # as cabines têm de ser diferentes de verdade
		for i in Ondas.CURTA:
			iguais += int(absf(Ondas.barra(c, Ondas.INICIO + i) - Ondas.barra(2, Ondas.INICIO + i)) < 0.08)
	ok(iguais < 14, "história: dá para distinguir as ondas (%d parecidas)" % iguais)
	o.sair()
	await esperar(4)
	await aguardar(func(): return jogo.pode_agir() and not h._ocupado)


func quadro_certo(q: Dictionary, n: int) -> void:
	ok(q["ligacoes"].keys().all(func(p): return q["volta"].has(p) and q["centros"].has(q["ligacoes"][p][1]) and ResourceLoader.exists("res://assets/historia/%s.png" % p)) and q["caminho"].all(func(c): return c[3].all(func(p): return q["ligacoes"].has(p))), "fase %d: %d provas no quadro" % [n, q["ligacoes"].size()])


## A Fase 5 inteira: o museu, as ondas, o acervo, o ônibus e a ligação.
func historia5() -> void:
	for leve in 2:
		Perseguicao3D.escolha_leve = leve
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
		Historia.qual = 5
		var h: Historia = await abrir_nova("Historia")
		if h == null:
			return
		ok(h.fase is Fase5 and h.rua is Museu3D, "fase 5: abre na praça do museu")
		ok(Fase5.PAPEIS.values().all(func(p): return p["certa"] < p["linhas"].size() and p["nota"].size() == 2), "fase 5: papéis completos")
		quadro_certo(Fase5.QUADRO, 5)
		h.comecar()
		await aguardar(func(): return jogo.pode_agir())
		var dicas := {}
		for e in Fase5.FIM + 1:
			h.fase.etapa = e
			dicas[h.fase.dica()] = true
		h.fase.etapa = Fase5.FAIXA
		ok(dicas.size() == Fase5.FIM + 1 and h.fase.pistas.size() == 2, "fase 5: cada etapa tem a sua dica")
		for id in ["cida", "amina", "Olhar a escultura", "Ver o cartaz da exposição", "Olhar a torre no horizonte", "caramelo", "malhado", "p_onibus", "wellington", "faixa"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase5.MUSEU and h.lugar == "rua", "fase 5: a ficha leva ao museu")
		await investigar(h, "p_olho")
		ok(h.lugar == "olho" and h.fase.viu_salao, "fase 5: sobe a rampa e entra")
		for id in ["rodgers", "ajudante_a", "ajudante_b", "Olhar o pinhão gigante", "violeta", "cabine_1", "cabine_2", "cabine_3", "p_acervo", "exposicao"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase5.ONDAS and h.fase.conhece_rodgers, "fase 5: o texto diz para que eram as vozes")
		await comparar_ondas(h)
		ok(h.fase.etapa == Fase5.LOGIN and h.fase.pistas.has("onda"), "fase 5: ouve a gravação inteira")
		await investigar(h, "p_acervo")
		await aguardar(func(): return h.lugar == "acervo" and jogo.pode_agir() and not h._ocupado)
		ok(h.fase.etapa == Fase5.PROVAS, "fase 5: recusa a senha emprestada e desce")
		for id in ["Olhar o gravador de rolo", "irene", "termo", "acessos", "pedido", "irene"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase5.EMBARCAR, "fase 5: três papéis e uma pista do rapaz")
		if leve == 1:
			h._salvar()
			h = await abrir_nova("Historia")
			var cf := ConfigFile.new()
			cf.load(Historia.ARQ)
			h.comecar(cf)
			await esperar(5)
			ok(h.lugar == "acervo" and h.fase.etapa == Fase5.EMBARCAR and "viuvo" in h.fase.papos, "fase 5: continua de onde parou")
		await investigar(h, "sai")
		await investigar(h, "sai")
		ok(caminhar(h, "p_onibus"), "fase 5: corre até a estação")
		h.agir()
		await dirigir(h)
		await aguardar(func(): return h.lugar == "onibus" and jogo.pode_agir() and not h._ocupado)
		ok(h.lugar == "onibus" and h.fase.etapa == Fase5.CONVERSA, "fase 5: pega o ônibus das cinco")
		for id in ["sai", "ademir", "passageira", "davi", "davi", "cracha_torre"]:
			await investigar(h, id)
		ok(h.lugar == "onibus" and h.fase.etapa == Fase5.PENSAR, "fase 5: o Davi entrega o crachá")
		await pensar(h, 99)
		ok(h.fase.etapa == Fase5.DESCER and h.clareza == 100.0, "fase 5: pensa no banco do ônibus")
		ok(caminhar(h, "sai"), "fase 5: vai até a porta")
		h.agir()
		await aguardar(func(): return h.fase.etapa == Fase5.FIM and is_instance_valid(h._painel))
		ok(h.fase.pistas.size() == Fase5.TOTAL, "fase 5: %d de %d pistas" % [h.fase.pistas.size(), Fase5.TOTAL])
		print("     andando: %.0f s" % h.tempo)
	Historia.qual = 1
	Perseguicao3D.escolha_leve = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))


## A Fase 6 inteira: a estufa, a tenda, a torre, o aviso e a última ficha.
func historia6() -> void:
	for leve in 2:
		Perseguicao3D.escolha_leve = leve
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
		Historia.qual = 6
		var h: Historia = await abrir_nova("Historia")
		if h == null:
			return
		ok(h.fase is Fase6 and h.rua is Jardim3D, "fase 6: abre no jardim")
		ok(Fase6.PAPEIS.values().all(func(p): return p["certa"] < p["linhas"].size() and p["nota"].size() == 2), "fase 6: papéis completos")
		quadro_certo(Fase6.QUADRO, 6)
		ok(Fase6.MENTIRAS.all(func(m): return Fase6.NOMES.has(m[1])) and Fase6.NOMES.keys().all(func(n): return Fase6.ERROS.has(n)), "fase 6: toda mentira tem a sua prova")
		h.comecar()
		await aguardar(func(): return jogo.pode_agir())
		var dicas := {}
		for e in Fase6.FIM + 1:
			h.fase.etapa = e
			dicas[h.fase.dica()] = true
		h.fase.etapa = Fase6.ACHAR
		ok(dicas.size() == Fase6.FIM + 1 and h.fase.pistas.size() == 7, "fase 6: cada etapa tem a sua dica")
		for id in ["p_onibus", "capivara", "caramelo", "Olhar o chafariz", "ajudante_a", "ajudante_b", "Olhar a gralha-azul", "nestor", "orelhao", "Olhar a cerejeira"]:
			await investigar(h, id)
		await de_longe(h, "rodgers")
		ok(h.fase.etapa == Fase6.ACHAR and h.lugar == "rua" and h.fase.conhece_rodgers, "fase 6: a torre e o orelhão esperam a hora")
		await investigar(h, "p_estufa")
		await aguardar(func(): return h.fase.etapa == Fase6.ESCALA and jogo.pode_agir() and not h._ocupado)
		ok(h.lugar == "estufa", "fase 6: a tenda está na estufa")
		for id in ["p_tenda", "Olhar o laguinho", "Olhar as plantas", "ivone", "lourdes", "escala"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase6.COMPUTADOR and h.lugar == "estufa", "fase 6: os amigos confessam")
		await investigar(h, "p_tenda")
		await computador(h)
		ok(h.fase.etapa == Fase6.FICHA, "fase 6: o computador tem recado")
		await investigar(h, "ficha")
		await investigar(h, "pensar")
		ok(h.fase.etapa == Fase6.PENSAR, "fase 6: sem a foto, não fecha")
		await investigar(h, "sai")
		await investigar(h, "lourdes")
		await investigar(h, "baile")
		await investigar(h, "p_tenda")
		await pensar(h, 99)
		ok(h.fase.etapa == Fase6.SUBIR, "fase 6: cinco casos, um caminho")
		if leve == 1:
			h._salvar()
			h = await abrir_nova("Historia")
			var cf := ConfigFile.new()
			cf.load(Historia.ARQ)
			h.comecar(cf)
			await esperar(5)
			ok(h.lugar == "tenda" and h.fase.etapa == Fase6.SUBIR, "fase 6: continua de onde parou")
		await investigar(h, "sai")
		await investigar(h, "sai")
		await investigar(h, "p_onibus")
		ok(h.lugar == "mirante" and h.fase.etapa == Fase6.TORRE, "fase 6: sobe a torre")
		for id in ["sai", "Olhar os armários de máquinas", "Olhar a cidade", "violeta", "planos", "servidor"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase6.TORRE and h.lugar == "mirante", "fase 6: viu as provas da torre")
		ok(caminhar(h, "violeta"), "fase 6: vai falar com a Violeta")
		h.agir()
		for m in Fase6.MENTIRAS:
			for prova in ["disco", m[1]]:
				await aguardar(func(): return h.get_children().any(func(n): return n is Confronto and not n.is_queued_for_deletion()))
				var c: Confronto = h.get_children().filter(func(n): return n is Confronto and not n.is_queued_for_deletion())[0]
				for i in c.cartas.size():
					if c.cartas[i][1] == prova:
						c.tocar(i)
						break
				await esperar(3)
		await dirigir(h)
		await aguardar(func(): return h.fase.etapa == Fase6.DESLIGAR and jogo.pode_agir() and not h._ocupado)
		ok(h.fase.medidor.is_empty() and h._fixa.is_empty(), "fase 6: recusa a oferta e vence o confronto")
		await investigar(h, "helena")
		ok(caminhar(h, "terminal"), "fase 6: chega ao terminal")
		h.agir()
		await aguardar(func(): return h.get_children().any(func(n): return n is Programa))
		var p: Programa = h.get_children().filter(func(n): return n is Programa)[0]
		for i in p.cartas.size():
			if p.cartas[i][1] < 0:
				p.tocar(i)
		ok(p.feitas == 0, "fase 6: apagar tudo não vale")
		for k in Fase6.TERMINAL["certas"].size():
			for i in p.cartas.size():
				if p.cartas[i][1] == k:
					p.tocar(i)
		ok(p.pronto, "fase 6: desligamento seguro")
		p.sair()
		await esperar(3)
		await aguardar(func(): return h.fase.etapa == Fase6.AVISO and jogo.pode_agir() and not h._ocupado)
		await investigar(h, "sai")
		await aguardar(func(): return "chegou_ao_piquenique" in h.fase.papos and jogo.pode_agir() and not h._ocupado)
		await investigar(h, "davi")
		await investigar(h, "wellington")
		ok(caminhar(h, "irene"), "fase 6: vai escrever o aviso")
		h.agir()
		await aguardar(func(): return h.get_children().any(func(n): return n is Email))
		var e: Email = h.get_children().filter(func(n): return n is Email)[0]
		e.mandar()
		ok(not e.enviado, "fase 6: aviso vazio não vai")
		for i in Fase6.CARTA["anexos"].size():
			e._marcar(Fase6.CARTA["anexos"][i][1], i)
		e.mandar()
		await aguardar(func(): return h.fase.etapa == Fase6.LIGAR and jogo.pode_agir() and not h._ocupado)
		await investigar(h, "orelhao")
		ok(h.fase.etapa == Fase6.LUZ, "fase 6: a última ficha")
		await investigar(h, "p_estufa")
		await investigar(h, "p_tenda")
		ok(caminhar(h, "computador"), "fase 6: volta à luz da tenda")
		h.agir()
		await aguardar(func(): return h.fase.etapa == Fase6.FIM and is_instance_valid(h._painel))
		ok(h.fase.pistas.size() == Fase6.TOTAL, "fase 6: %d de %d pistas" % [h.fase.pistas.size(), Fase6.TOTAL])
		print("     andando: %.0f s" % h.tempo)
	Historia.qual = 1
	Perseguicao3D.escolha_leve = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))


## A Fase 4 inteira: a palavra, o leilão, os bastidores, a tenda e o confronto.
func historia4() -> void:
	for leve in 2:
		Perseguicao3D.escolha_leve = leve
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
		Historia.qual = 4
		var h: Historia = await abrir_nova("Historia")
		if h == null:
			return
		ok(h.fase is Fase4 and h.rua is Parque3D, "fase 4: abre no parque")
		ok(Fase4.PAPEIS.values().all(func(p): return p["certa"] < p["linhas"].size() and p["nota"].size() == 2), "fase 4: papéis completos")
		var q: Dictionary = Fase4.QUADRO
		ok(q["ligacoes"].size() == Fase4.TOTAL and q["ligacoes"].keys().all(func(p): return q["volta"].has(p) and q["centros"].has(q["ligacoes"][p][1]) and ResourceLoader.exists("res://assets/historia/%s.png" % p)), "fase 4: %d provas no quadro" % q["ligacoes"].size())
		ok(Fase4.MENTIRAS.all(func(m): return Fase4.NOMES.has(m[1])) and Fase4.NOMES.keys().all(func(n): return Fase4.ERROS.has(n)), "fase 4: toda mentira tem a sua prova")
		h.comecar()
		await aguardar(func(): return jogo.pode_agir())
		ok(h.fase.pistas == ["gravacao", "visitas", "vozes"] and jogo.caderno.size() == 3, "fase 4: começa com três provas da fase 3")
		var dicas := {}
		for e in Fase4.FIM + 1:
			h.fase.etapa = e
			dicas[h.fase.dica()] = true
		h.fase.etapa = Fase4.CONVITE
		ok(dicas.size() == Fase4.FIM + 1, "fase 4: cada etapa tem a sua dica")
		for id in ["cida", "motorista", "caramelo", "capivara", "vigia", "Olhar o cartaz da festa", "Olhar o ipê", "lourdes", "convite", "lourdes"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase4.PORTARIA and h.fase.pistas.has("palavra"), "fase 4: a palavra está combinada")
		await investigar(h, "suelen")
		await investigar(h, "cadastro")
		ok(h.fase.etapa == Fase4.SALAO, "fase 4: entra só com o nome")
		await de_longe(h, "rodgers")
		await de_longe(h, "ajudante_a")
		ok(h.fase.conhece_rodgers and h.fase.falou_ajudantes, "fase 4: o Rodgers dá dica do pedalinho")
		await investigar(h, "p_teatro")
		ok(h.lugar == "salao", "fase 4: entra no teatro")
		for id in ["anselmo", "louro", "neide", "nestor", "gilberto", "violeta", "priscila", "norberto", "p_vip"]:
			await investigar(h, id)
		ok(h.lugar == "salao" and not h.fase.sabe_senha, "fase 4: sem a senha, a porta não abre")
		await investigar(h, "couto")
		await investigar(h, "catalogo")
		ok(h.fase.etapa == Fase4.SENHA and h.fase.pistas.has("cartao"), "fase 4: o Lote 3 é o disco")
		h.clareza = 36.0
		for i in 400:
			h.fase.mover_dentro(0.02, h._dentro)
		ok(h.clareza < 35.0 and h._ideia_falta > 0.0, "fase 4: o barulho gasta a clareza e ele avisa")
		if leve == 1:
			h._salvar()
			h = await abrir_nova("Historia")
			var cf := ConfigFile.new()
			cf.load(Historia.ARQ)
			h.comecar(cf)
			await esperar(5)
			ok(h.lugar == "salao" and h.fase.etapa == Fase4.SENHA and "couto" in h.fase.papos, "fase 4: continua de onde parou")
		await investigar(h, "louro")
		await investigar(h, "p_vip")
		ok(h.lugar == "bastidor" and h.fase.etapa == Fase4.BASTIDOR, "fase 4: abre os bastidores")
		for id in ["wellington", "Olhar as fantasias", "contrato", "disco", "teste"]:
			await investigar(h, id)
		ok(h.fase.etapa == Fase4.TENDA and h.clareza < 20.0, "fase 4: a microfonia zera a cabeça")
		await investigar(h, "sai")
		await investigar(h, "lourdes")
		await investigar(h, "sai")
		await investigar(h, "p_tenda")
		ok(h.lugar == "tenda" and h.fase.tenda_vista, "fase 4: acha a tenda no parque")
		await computador(h)
		await pensar(h, 99)
		ok(h.fase.etapa == Fase4.PLANO and h.clareza == 100.0 and h.grafo.size() == Fase4.TOTAL, "fase 4: recarrega e liga %d provas" % h.grafo.size())
		await investigar(h, "sai")
		await investigar(h, "p_teatro")
		h.fase.mover_dentro(5.0, h._dentro)
		ok(h.clareza == 100.0, "fase 4: depois da tenda, o barulho não pega mais")
		await investigar(h, "helena")
		ok(h.fase.etapa == Fase4.PALCO, "fase 4: plano combinado com a delegada")
		ok(caminhar(h, "priscila"), "fase 4: vai ao palco")
		h.agir()
		for m in Fase4.MENTIRAS:
			for prova in ["convite", m[1]]:  # erra uma vez, depois acerta
				await aguardar(func(): return h.get_children().any(func(n): return n is Confronto and not n.is_queued_for_deletion()))
				var c: Confronto = h.get_children().filter(func(n): return n is Confronto and not n.is_queued_for_deletion())[0]
				for i in c.cartas.size():
					if c.cartas[i][1] == prova:
						c.tocar(i)
						break
				await esperar(3)
		await aguardar(func(): return h.fase.etapa == Fase4.FUGA and jogo.pode_agir() and not h._ocupado)
		ok(h.fase.medidor.is_empty() and h._fixa.is_empty() and h.clareza < 100.0, "fase 4: quatro mentiras, quatro provas")
		await investigar(h, "sai")
		await aguardar(func(): return h.fase.etapa == Fase4.DANCA and jogo.pode_agir() and not h._ocupado)
		ok(not h.rua.fuga.visible and h._fixa.is_empty(), "fase 4: o cisne não vai longe")
		ok(caminhar(h, "lourdes"), "fase 4: volta à Dona Lourdes")
		h.agir()
		await aguardar(func(): return h.fase.etapa == Fase4.FIM and is_instance_valid(h._painel))
		ok(h.fase.pistas.size() == Fase4.TOTAL, "fase 4: %d de %d pistas" % [h.fase.pistas.size(), Fase4.TOTAL])
		print("     andando: %.0f s" % h.tempo)
	Historia.qual = 1
	Perseguicao3D.escolha_leve = -1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Historia.ARQ))
