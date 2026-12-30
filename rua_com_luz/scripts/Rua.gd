extends Cena
## Rua chuvosa de Nova Aurora: telão com a notícia do vazamento,
## o sujeito de capuz que vende "consultas" e a porta da clínica.

const LARGURA := 1800.0
const CHAO := 306.0
const X_TELAO := 470.0
const X_GOLPISTA := 905.0
const X_PORTA := 1572.0

var golpista: Npc
var clima: Atmosfera


func _ready() -> void:
	Jogo.ambiente(-4.0)
	add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0), 1.0))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 11, -20, 1000, 250, 70, 190, Color(0.07, 0.07, 0.14), Color(0.95, 0.7, 0.45, 0.45), 0.18), 0.85))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 23, -20, 1300, 270, 60, 150, Color(0.1, 0.1, 0.18), Color(0.95, 0.75, 0.5, 0.6), 0.22), 0.6))
	add_child(Desenho.new(_desenhar_rua))
	clima = Atmosfera.new().montar(LARGURA, CHAO + 9)
	add_child(clima)
	_letreiros()
	_telao()
	_luzes()

	golpista = Npc.new().configurar("golpista", "south-west")
	golpista.position = Vector2(X_GOLPISTA, CHAO - 2)
	golpista.z_index = 4
	add_child(golpista)
	var brilho := Desenho.new(func(ci): ci.draw_circle(Vector2(-6, -34), 9, Color(1, 0.3, 0.85, 0.12 + 0.05 * sin(Time.get_ticks_msec() / 300.0))), 0.0, true)
	golpista.add_child(brilho)

	var camada := CanvasLayer.new()
	camada.layer = 2
	add_child(camada)
	camada.add_child(Chuva.new())

	preparar(LARGURA, 60.0, CHAO)
	detetive.molhado = true
	# luz fraca que acompanha o detetive, para ele nunca sumir no escuro
	var apoio := PointLight2D.new()
	apoio.texture = Atmosfera.textura_halo()
	apoio.texture_scale = 1.1
	apoio.color = Color(0.85, 0.88, 1.0)
	apoio.energy = 0.45
	apoio.position = Vector2(0, -36)
	detetive.add_child(apoio)
	adicionar(X_TELAO, 90.0, "Ler o telão", _ler_telao)
	adicionar(X_GOLPISTA, 55.0, "Falar com o sujeito", _falar_golpista, func(): return not Jogo.flags.has("golpista"))
	adicionar(X_PORTA, 40.0, "Entrar na clínica", _entrar)
	hud.objetivo("Investigue a rua e vá até a Clínica Horizonte (à direita) »")

	if not Jogo.flags.has("intro"):
		Jogo.flags["intro"] = true
		await get_tree().create_timer(0.8).timeout
		await Jogo.dialogo.falar([
			["Narrador", "Nova Aurora, 23h47. Chove sem parar."],
			["Narrador", "Há dois dias, a Horizonte Saúde, uma cooperativa de saúde, confirmou um vazamento de dados de pacientes."],
			["Detetive", "Desde então, mensagens estranhas não param de chegar. Uma recepcionista da Clínica Horizonte pediu minha ajuda."],
			["Narrador", "Ande com A/D ou as setas. Aperte E (ou clique no balão) para investigar. Tab abre o caderno de pistas."],
		])


# ---------------------------------------------------------------- ações

func _ler_telao() -> void:
	await examinar_em(X_TELAO)
	await Jogo.dialogo.falar([
		["Narrador", "PLANTÃO: Horizonte Saúde confirma vazamento de nomes, CPFs, telefones e datas de consultas de pacientes."],
		["Narrador", "A empresa diz que vai avisar os afetados pelos canais oficiais: o aplicativo, o site e o telefone impresso no cartão do plano."],
		["Detetive", "Primeira regra: soube de um vazamento? Confirme pelos canais oficiais. E fique alerta, porque depois de um vazamento os golpes aumentam."],
	])
	Jogo.registrar("telao", 5)
	Jogo.anotar("oficial", "Confirme pelos canais oficiais",
		"Recebeu um aviso de vazamento ou soube por terceiros? Confirme se é verdade nos canais oficiais da empresa: o app, o site digitado por você ou o telefone do cartão. Nunca use o contato que veio na própria mensagem.")


func _falar_golpista() -> void:
	detetive.olhar_para(X_GOLPISTA)
	await Jogo.dialogo.falar([
		["Sujeito de capuz", "Psiu, detetive. Soube do vazamento da Horizonte? Eu tenho a lista completa."],
		["Sujeito de capuz", "Por cinco pratas eu vejo se o seu nome está nela. Ou te passo o link do meu site de consulta, de graça."],
	])
	var i: int = await Jogo.dialogo.escolher("Detetive", "O que você faz?", [
		"Pagar R$ 5 pela consulta",
		"Pegar o link do site \"grátis\"",
		"Recusar: comprar dados vazados alimenta o crime",
	])
	Jogo.responder("golpista", "dados_vazados", i == 2)
	Jogo.responder("telao_lido", "canais_oficiais", Jogo.pontos.has("telao"))
	if i == 2:
		Jogo.registrar("golpista", 10)
		Jogo.som("acerto")
		await Jogo.dialogo.falar([
			["Detetive", "Não, obrigado. Quem compra dado vazado financia o próximo vazamento."],
		])
	elif i == 0:
		Jogo.som("erro")
		await Jogo.dialogo.falar([
			["Detetive", "...Pensando bem, não. Comprar dados vazados incentiva novos vazamentos e me tornaria parte do problema."],
		])
	else:
		Jogo.som("erro")
		await Jogo.dialogo.falar([
			["Detetive", "...Pensando bem, não. Site que \"confirma\" se seu dado vazou pode ser armadilha para roubar mais dados ou instalar vírus."],
		])
	await Jogo.dialogo.falar([["Sujeito de capuz", "Tsc. Ninguém mais quer fazer negócio..."]])
	Jogo.anotar("compra", "Não compre dados vazados",
		"Comprar dados de vazamentos incentiva novos vazamentos e coloca todos em risco. Evite sites e arquivos que dizem mostrar ou confirmar dados vazados: podem ser armadilha para capturar mais dados ou espalhar códigos maliciosos.")
	Jogo.flags["golpista"] = true
	golpista.olhar("east")
	var tw := create_tween()
	tw.tween_property(golpista, "position:x", X_GOLPISTA + 40.0, 1.0)
	tw.parallel().tween_property(golpista, "modulate:a", 0.0, 1.0)


func _entrar() -> void:
	Jogo.som("porta")
	Jogo.ir("res://cenas/Clinica.tscn")


# ---------------------------------------------------------------- cenário

func _letreiros() -> void:
	var lista := [
		["RAMEN 24H", Color(1.0, 0.35, 0.6), 14, Vector2(70, 196)],
		["FARMÁCIA", Color(0.35, 1.0, 0.55), 12, Vector2(345, 238)],
		["CONSERTO DE CELULAR", Color(0.35, 0.75, 1.0), 10, Vector2(640, 220)],
		["BAR NOIR", Color(1.0, 0.65, 0.25), 14, Vector2(1010, 205)],
		["CÂMBIO", Color(0.95, 0.9, 0.35), 11, Vector2(1230, 232)],
		["CLÍNICA HORIZONTE", Color(0.4, 1.0, 0.9), 14, Vector2(1478, 128)],
	]
	for l in lista:
		var n := Neon.new(l[0], l[1], l[2], true, l[0] != "CLÍNICA HORIZONTE")
		n.position = l[3]
		n.z_index = 1
		n.material = Atmosfera.sem_sombra()
		add_child(n)
		clima.luz(l[3] + Vector2(n.largura() / 2.0, -4), l[1], 105.0, 1.0, 0.0, 0.3, n)
	var cruz := Desenho.new(_desenhar_cruz)
	cruz.position = Vector2(1448, 122)
	cruz.z_index = 1
	cruz.material = Atmosfera.sem_sombra()
	add_child(cruz)


func _desenhar_cruz(ci: CanvasItem) -> void:
	var c := Color(0.35, 1.0, 0.55)
	ci.draw_rect(Rect2(-14, -14, 28, 28), Color(c, 0.12))
	ci.draw_rect(Rect2(-4, -11, 8, 22), c)
	ci.draw_rect(Rect2(-11, -4, 22, 8), c)
	ci.draw_rect(Rect2(-2, -9, 4, 18), Color(0.85, 1, 0.9))


## Luzes sem letreiro: postes, telão e a porta da clínica.
func _luzes() -> void:
	for x in [250, 760, 1330, 1700]:
		clima.luz(Vector2(x + 14, 215), Color(1.0, 0.8, 0.5), 150.0, 1.5, 0.08, 0.0)
	clima.luz(Vector2(477, 190), Color(0.45, 0.6, 1.0), 190.0, 0.8, 0.2, 0.12)
	clima.luz(Vector2(1572, 262), Color(0.7, 1.0, 1.0), 130.0, 0.8, 0.0, 0.12)


func _telao() -> void:
	var tela := Control.new()
	tela.position = Vector2(392, 66)
	tela.size = Vector2(170, 86)
	tela.clip_contents = true
	tela.z_index = 1
	tela.material = Atmosfera.sem_sombra()
	add_child(tela)
	var fundo := ColorRect.new()
	fundo.color = Color(0.05, 0.09, 0.2)
	fundo.size = tela.size
	fundo.use_parent_material = true
	tela.add_child(fundo)
	var faixa := ColorRect.new()
	faixa.color = Color(0.8, 0.1, 0.15)
	faixa.size = Vector2(170, 16)
	faixa.use_parent_material = true
	tela.add_child(faixa)
	var plantao := Label.new()
	plantao.text = "PLANTÃO NAC 24"
	plantao.position = Vector2(4, 0)
	plantao.add_theme_font_size_override("font_size", 10)
	plantao.use_parent_material = true
	tela.add_child(plantao)
	var manchete := Label.new()
	manchete.text = "VAZAMENTO DE DADOS\nNA HORIZONTE SAÚDE"
	manchete.position = Vector2(6, 22)
	manchete.add_theme_font_size_override("font_size", 13)
	manchete.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	manchete.use_parent_material = true
	tela.add_child(manchete)
	var rodape := Label.new()
	rodape.text = "• Pacientes devem confirmar avisos só pelos canais oficiais • Especialistas alertam para golpes por SMS e e-mail • Nunca informe senhas por mensagem •"
	rodape.position = Vector2(170, 66)
	rodape.add_theme_font_size_override("font_size", 10)
	rodape.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
	rodape.use_parent_material = true
	tela.add_child(rodape)
	var tw := create_tween().set_loops()
	tw.tween_property(rodape, "position:x", -760.0, 22.0).from(170.0)


func _desenhar_rua(ci: CanvasItem) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	Cenarios.predio(ci, rng, 0, 180, 250, Color(0.13, 0.12, 0.19), CHAO - 10, Color(1.0, 0.6, 0.45), Color(0.55, 0.1, 0.25))
	Cenarios.predio(ci, rng, 180, 140, 200, Color(0.11, 0.13, 0.2), CHAO - 10, Color(0.9, 0.85, 0.6), Color(0.2, 0.3, 0.5))
	# prédio do telão
	ci.draw_rect(Rect2(320, 30, 300, CHAO - 40), Color(0.1, 0.1, 0.15))
	ci.draw_rect(Rect2(320, 30, 300, 2), Color(0.2, 0.2, 0.27))
	ci.draw_rect(Rect2(384, 58, 186, 102), Color(0.05, 0.05, 0.07))
	ci.draw_rect(Rect2(386, 60, 182, 98), Color(0.2, 0.3, 0.6, 0.3))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(392, 152), Vector2(562, 152), Vector2(600, CHAO - 10), Vector2(350, CHAO - 10)]), Color(0.4, 0.55, 1.0, 0.05))
	ci.draw_rect(Rect2(330, CHAO - 56, 120, 46), Color(0.05, 0.08, 0.06))
	ci.draw_rect(Rect2(334, CHAO - 50, 112, 38), Color(0.4, 1.0, 0.6, 0.35))
	ci.draw_rect(Rect2(470, CHAO - 56, 140, 46), Color(0.07, 0.07, 0.1))
	ci.draw_rect(Rect2(476, CHAO - 48, 40, 38), Color(0.15, 0.15, 0.2))
	Cenarios.predio(ci, rng, 620, 200, 230, Color(0.12, 0.11, 0.17), CHAO - 10, Color(0.45, 0.75, 1.0), Color(0.1, 0.25, 0.45))
	# beco
	ci.draw_rect(Rect2(820, 60, 150, CHAO - 70), Color(0.035, 0.035, 0.06))
	ci.draw_rect(Rect2(840, 120, 110, CHAO - 130), Color(0.05, 0.05, 0.08))
	for i in 5:
		ci.draw_rect(Rect2(846, 140 + i * 28, 16, 2), Color(0.15, 0.15, 0.2))
		ci.draw_rect(Rect2(928, 132 + i * 30, 14, 2), Color(0.15, 0.15, 0.2))
	ci.draw_rect(Rect2(930, CHAO - 34, 34, 24), Color(0.12, 0.2, 0.16))
	ci.draw_rect(Rect2(928, CHAO - 36, 38, 4), Color(0.16, 0.26, 0.2))
	ci.draw_rect(Rect2(848, 200, 4, 96), Color(0.12, 0.12, 0.16))
	Cenarios.predio(ci, rng, 970, 220, 240, Color(0.14, 0.1, 0.15), CHAO - 10, Color(1.0, 0.7, 0.35), Color(0.45, 0.2, 0.1))
	Cenarios.predio(ci, rng, 1190, 220, 190, Color(0.1, 0.12, 0.16), CHAO - 10, Color(0.95, 0.9, 0.5), Color(0.35, 0.3, 0.1))
	# clínica
	ci.draw_rect(Rect2(1410, 70, 390, CHAO - 80), Color(0.2, 0.28, 0.31))
	ci.draw_rect(Rect2(1410, 70, 390, 3), Color(0.35, 0.48, 0.5))
	var y := 160
	while y < 220:
		var x := 1430
		while x < 1790:
			ci.draw_rect(Rect2(x, y, 28, 16), Color(0.75, 0.95, 1.0, 0.45))
			ci.draw_rect(Rect2(x + 13, y, 2, 16), Color(0.2, 0.28, 0.31))
			x += 42
		y += 30
	ci.draw_rect(Rect2(1424, CHAO - 76, 366, 66), Color(0.1, 0.15, 0.17))
	ci.draw_rect(Rect2(1430, CHAO - 70, 354, 60), Color(0.75, 0.97, 1.0, 0.55))
	ci.draw_rect(Rect2(1548, CHAO - 72, 48, 62), Color(0.1, 0.15, 0.17))
	ci.draw_rect(Rect2(1551, CHAO - 69, 20, 59), Color(0.9, 1.0, 1.0, 0.7))
	ci.draw_rect(Rect2(1573, CHAO - 69, 20, 59), Color(0.9, 1.0, 1.0, 0.7))
	ci.draw_rect(Rect2(1430, CHAO - 10, 354, 12), Color(0.75, 0.97, 1.0, 0.12))
	# calçada, rua, poças e reflexos
	Cenarios.calcada_e_rua(ci, LARGURA, CHAO)
	for r in [[90, Color(1, 0.35, 0.6)], [372, Color(0.35, 1, 0.55)], [690, Color(0.35, 0.75, 1)], [1030, Color(1, 0.65, 0.25)], [1500, Color(0.4, 1, 0.9)]]:
		Cenarios.reflexo(ci, r[0], 70, r[1], CHAO)
	for p in [[140, 340, 40, Color(1, 0.35, 0.6)], [470, 330, 55, Color(0.4, 0.55, 1)], [760, 350, 35, Color(0.35, 0.75, 1)], [1120, 336, 50, Color(1, 0.65, 0.25)], [1600, 344, 60, Color(0.4, 1, 0.9)]]:
		Cenarios.poca(ci, Vector2(p[0], p[1]), p[2], p[3])
	for x in [250, 760, 1330, 1700]:
		Cenarios.poste(ci, x, CHAO - 4)
