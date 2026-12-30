extends Cena
## Rua chuvosa de Nova Aurora: telão com a notícia do vazamento,
## o sujeito de capuz que vende "consultas" e a porta da clínica.

const LARGURA := 2355.0
const CHAO := 306.0
const X_TELAO := 652.0
const X_GOLPISTA := 1150.0
const X_PORTA := 1992.0
const POSTES := [246, 786, 1494, 2230]
const X_MOTO := 112.0
## Carros parados no meio-fio: [imagem, x da esquerda]. Ficam na frente do
## detetive, então longe do telão, do beco e da porta da clínica.
const CARROS := [["carro_seda", 300], ["carro_furgao", 1612]]
const PASTA := "res://assets/cenario/rua/"
## Fachadas, da esquerda para a direita: [imagem, x da parede, sobra], em que
## "sobra" é o quanto toldos e beirais passam da parede para a esquerda. Os
## números saem de tools/preparar_predios.py. O beco vem antes dos vizinhos
## para os toldos deles passarem por cima.
const PREDIOS := [
	["beco", 1072, 0], ["ramen", 0, 3], ["mercearia", 261, 7], ["telao", 502, 15],
	["celular", 802, 10], ["bar", 1264, 4], ["cambio", 1511, 10], ["clinica", 1827, 4],
]

var golpista: Npc
var clima: Atmosfera
## Fica verdadeiro quando a cena de chegada termina e o jogador assume.
var chegou := false
## Só a rua, sem jogador nem HUD: é o fundo da abertura (Abertura.gd).
var so_cenario := false
var _moto: Node2D


func _ready() -> void:
	Jogo.ambiente(-4.0)
	add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0), 1.0))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 11, -20, 1000, 250, 70, 190, Color(0.07, 0.07, 0.14), Color(0.95, 0.7, 0.45, 0.45), 0.18), 0.85))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 23, -20, 1300, 270, 60, 150, Color(0.1, 0.1, 0.18), Color(0.95, 0.75, 0.5, 0.6), 0.22), 0.6))
	_predios()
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

	for c in CARROS:
		var carro := _veiculo(c[0])
		carro.position = Vector2(c[1] + carro.get_meta("largura") / 2.0, CHAO + 19)
	_moto = _veiculo("moto")
	_moto.position = Vector2(X_MOTO, CHAO + 14)

	if so_cenario:
		return
	preparar(LARGURA, X_MOTO + 66.0, CHAO)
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
		await _chegar_de_moto()
		await Jogo.dialogo.falar([
			["Narrador", "Nova Aurora, 23h47. Chove sem parar."],
			["Narrador", "Há dois dias, a Horizonte Saúde, uma cooperativa de saúde, confirmou um vazamento de dados de pacientes."],
			["Detetive", "Desde então, mensagens estranhas não param de chegar. Uma recepcionista da Clínica Horizonte pediu minha ajuda."],
			["Detetive", "A clínica fica no fim da rua. Vou a pé: gosto de caminhar um pouco. É andando que a gente repara nas coisas."],
			["Narrador", "Ande com A/D ou as setas. Aperte E (ou clique no balão) para investigar. Tab abre o caderno de pistas."],
		])
	chegou = true


# ---------------------------------------------------------------- chegada

## Veículo com sombra e reflexo próprio no asfalto. A origem fica no chão, no
## meio da imagem.
func _veiculo(nome: String) -> Node2D:
	var tex: Texture2D = load(PASTA + nome + ".png")
	var v := Node2D.new()
	v.z_index = 7
	v.set_meta("largura", tex.get_width())
	add_child(v)
	var meia := tex.get_width() / 2.0
	v.add_child(Desenho.new(func(ci):
		ci.draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.07))
		ci.draw_circle(Vector2.ZERO, meia, Color(0, 0, 0.03, 0.55))
		ci.draw_set_transform(Vector2.ZERO)))
	for espelho in [true, false]:
		var spr := Sprite2D.new()
		spr.name = "Reflexo" if espelho else "Imagem"
		spr.texture = tex
		spr.centered = false
		spr.flip_v = espelho
		spr.position = Vector2(-meia, 0 if espelho else -tex.get_height())
		if espelho:
			spr.modulate = Color(0.6, 0.65, 0.85, 0.28)
		v.add_child(spr)
	return v


## O detetive chega pilotando, encosta, desliga a moto e desce na calçada.
func _chegar_de_moto() -> void:
	Jogo.bloquear()
	detetive.visible = false
	detetive.ocupado = true
	_moto.visible = false
	var piloto := _veiculo("moto_detetive")
	piloto.position = Vector2(-90, CHAO + 14)
	var facho := Desenho.new(func(ci):
		# as cores somem na ponta, para o facho não terminar num corte seco
		var perto := Color(1.0, 0.93, 0.7, 0.22)
		var longe := Color(1.0, 0.93, 0.7, 0.0)
		ci.draw_polygon(PackedVector2Array([Vector2(26, -41), Vector2(180, -64), Vector2(180, 2), Vector2(26, -36)]), PackedColorArray([perto, longe, longe, perto]))
		ci.draw_polygon(PackedVector2Array([Vector2(26, -40), Vector2(120, -48), Vector2(120, -12), Vector2(26, -37)]), PackedColorArray([perto, longe, longe, perto])))
	facho.material = Atmosfera.sem_sombra(true)
	piloto.add_child(facho)
	var farol := PointLight2D.new()
	farol.texture = Atmosfera.textura_halo()
	farol.texture_scale = 1.5
	farol.color = Color(1.0, 0.92, 0.7)
	farol.energy = 1.3
	farol.position = Vector2(80, -34)
	piloto.add_child(farol)
	var agua := CPUParticles2D.new()
	agua.position = Vector2(-32, -2)
	agua.amount = 36
	agua.lifetime = 0.45
	agua.direction = Vector2(-1, -0.7)
	agua.spread = 22.0
	agua.initial_velocity_min = 40.0
	agua.initial_velocity_max = 95.0
	agua.gravity = Vector2(0, 260)
	agua.color = Color(0.75, 0.85, 1.0, 0.6)
	agua.local_coords = false
	piloto.add_child(agua)

	await get_tree().create_timer(0.5).timeout
	Jogo.som("moto", -7.0)
	var tw := create_tween()
	tw.tween_property(piloto, "position:x", X_MOTO, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_callback(func(): agua.emitting = false).set_delay(1.7)
	# a frente mergulha um pouco na freada e volta
	tw.parallel().tween_property(piloto.get_node("Imagem"), "position:y", 1.0, 0.25).as_relative().set_delay(2.1)
	tw.tween_property(piloto.get_node("Imagem"), "position:y", -1.0, 0.15).as_relative()
	await tw.finished
	await get_tree().create_timer(0.45).timeout
	facho.visible = false
	farol.enabled = false
	Jogo.som("tecla", -4.0)
	await get_tree().create_timer(0.45).timeout

	# desce: a moto fica, o detetive salta para a calçada
	piloto.queue_free()
	_moto.visible = true
	var destino := detetive.position
	var origem := Vector2(X_MOTO + 6.0, CHAO - 14)
	detetive.position = origem
	detetive.visible = true
	var salto := create_tween()
	salto.tween_method(func(k: float):
		detetive.position = origem.lerp(destino, k) - Vector2(0, sin(k * PI) * 12.0), 0.0, 1.0, 0.45)
	await salto.finished
	detetive.position = destino
	Jogo.som("passo_molhado", -12.0)
	await get_tree().create_timer(0.35).timeout
	detetive.ocupado = false
	Jogo.liberar()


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
	# posição do meio do letreiro, na linha de base do texto
	var lista := [
		["RAMEN 24H", Color(1.0, 0.35, 0.6), 14, Vector2(130, 211)],
		["MERCEARIA", Color(1.0, 0.85, 0.4), 12, Vector2(381, 196)],
		["FARMÁCIA", Color(0.35, 1.0, 0.55), 12, Vector2(582, 223)],
		["CONSERTO DE CELULAR", Color(0.35, 0.75, 1.0), 10, Vector2(937, 215)],
		["BAR NOIR", Color(1.0, 0.65, 0.25), 14, Vector2(1386, 217)],
		["CÂMBIO", Color(0.95, 0.9, 0.35), 11, Vector2(1640, 216)],
		["CLÍNICA HORIZONTE", Color(0.4, 1.0, 0.9), 14, Vector2(X_PORTA + 10, 222)],
	]
	for l in lista:
		var n := Neon.new(l[0], l[1], l[2], true, l[0] != "CLÍNICA HORIZONTE")
		n.position = l[3] - Vector2(round(n.largura() / 2.0), 0)
		n.z_index = 1
		n.material = Atmosfera.sem_sombra()
		add_child(n)
		clima.luz(l[3] - Vector2(0, 4), l[1], 105.0, 1.0, 0.0, 0.3, n)
	var cruz := Desenho.new(_desenhar_cruz)
	cruz.position = Vector2(X_PORTA - 88, 217)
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
	for x in POSTES:
		clima.luz(Vector2(x + 14, 215), Color(1.0, 0.8, 0.5), 150.0, 1.5, 0.08, 0.0)
	clima.luz(Vector2(X_TELAO, 190), Color(0.45, 0.6, 1.0), 190.0, 0.8, 0.2, 0.12)
	clima.luz(Vector2(X_PORTA, 262), Color(0.7, 1.0, 1.0), 130.0, 0.8, 0.0, 0.12)


func _telao() -> void:
	var tela := Control.new()
	tela.position = Vector2(569, 35)
	tela.size = Vector2(168, 103)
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
	faixa.position = Vector2(0, 12)
	faixa.size = Vector2(168, 16)
	faixa.use_parent_material = true
	tela.add_child(faixa)
	var plantao := Label.new()
	plantao.text = "PLANTÃO NAC 24"
	plantao.position = Vector2(4, 12)
	plantao.add_theme_font_size_override("font_size", 10)
	plantao.use_parent_material = true
	tela.add_child(plantao)
	var manchete := Label.new()
	manchete.text = "VAZAMENTO DE DADOS\nNA HORIZONTE SAÚDE"
	manchete.position = Vector2(6, 34)
	manchete.add_theme_font_size_override("font_size", 13)
	manchete.add_theme_color_override("font_color", Color(1, 0.95, 0.85))
	manchete.use_parent_material = true
	tela.add_child(manchete)
	var rodape := Label.new()
	rodape.text = "• Pacientes devem confirmar avisos só pelos canais oficiais • Especialistas alertam para golpes por SMS e e-mail • Nunca informe senhas por mensagem •"
	rodape.position = Vector2(170, 80)
	rodape.add_theme_font_size_override("font_size", 10)
	rodape.add_theme_color_override("font_color", Color(1, 0.9, 0.4))
	rodape.use_parent_material = true
	tela.add_child(rodape)
	var tw := create_tween().set_loops()
	tw.tween_property(rodape, "position:x", -760.0, 22.0).from(170.0)


## Fachadas em pixel art. Cada uma tem uma segunda imagem só com as janelas
## acesas, que ignora a escuridão da cena e por isso parece emitir luz.
func _predios() -> void:
	for p in PREDIOS:
		for camada in ["", "_luz"]:
			var spr := Sprite2D.new()
			spr.texture = load(PASTA + p[0] + camada + ".png")
			spr.centered = false
			spr.position = Vector2(p[1] - p[2], CHAO - 10 - spr.texture.get_height())
			if camada == "_luz":
				spr.material = Atmosfera.sem_sombra()
			add_child(spr)


func _desenhar_rua(ci: CanvasItem) -> void:
	# facho do telão na parede
	ci.draw_colored_polygon(PackedVector2Array([Vector2(569, 138), Vector2(735, 138), Vector2(770, CHAO - 10), Vector2(534, CHAO - 10)]), Color(0.4, 0.55, 1.0, 0.05))
	# calçada, rua, poças e reflexos
	Cenarios.calcada_e_rua(ci, LARGURA, CHAO)
	for r in [[95, Color(1, 0.35, 0.6)], [346, Color(1, 0.85, 0.4)], [547, Color(0.35, 1, 0.55)], [902, Color(0.35, 0.75, 1)], [1351, Color(1, 0.65, 0.25)], [1957, Color(0.4, 1, 0.9)]]:
		Cenarios.reflexo(ci, r[0], 70, r[1], CHAO)
	for p in [[140, 340, 40, Color(1, 0.35, 0.6)], [650, 330, 55, Color(0.4, 0.55, 1)], [1000, 350, 35, Color(0.35, 0.75, 1)], [1420, 336, 50, Color(1, 0.65, 0.25)], [2030, 344, 60, Color(0.4, 1, 0.9)]]:
		Cenarios.poca(ci, Vector2(p[0], p[1]), p[2], p[3])
	for x in POSTES:
		Cenarios.poste(ci, x, CHAO - 4)
