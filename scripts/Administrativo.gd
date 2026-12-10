extends Cena
## Caso 3 · andar administrativo da Clínica Horizonte: o mural de ramais,
## a ligação ao vivo para a Bia, a gravação de ontem e a sala de TI da Íris.

const LARGURA := 1160.0
const CHAO := 300.0
const X_MURAL := 236.0
const X_BIA := 470.0
const X_PC := 826.0
const X_IRIS := 930.0
const X_PORTA_DPO := 1120.0

var bia: Npc
var iris: Npc
var etapa := 0
var _tocando := false


func _ready() -> void:
	Jogo.ambiente(-14.0)
	add_child(Desenho.new(_desenhar_andar))
	add_child(Desenho.new(_desenhar_janelas, 0.0, true))
	add_child(Desenho.new(_desenhar_ti, 0.0, true))
	var placa := Neon.new("TI", Color(0.4, 1.0, 0.9), 12, true, false)
	placa.position = Vector2(840, 70)
	add_child(placa)

	bia = Npc.new().configurar("recepcionista", "west")
	bia.position = Vector2(X_BIA, CHAO)
	bia.z_index = 4
	bia.alerta = true
	add_child(bia)
	iris = Npc.new().configurar("informante", "west")
	iris.position = Vector2(X_IRIS, CHAO)
	iris.z_index = 4
	add_child(iris)
	var moveis := Desenho.new(_desenhar_mesas, 0.0, true)
	moveis.z_index = 3
	add_child(moveis)

	preparar(LARGURA, 70.0, CHAO)
	adicionar(X_MURAL, 40.0, "Ler o mural", _ler_mural, func(): return not Jogo.pontos.has("mural"))
	adicionar(X_BIA, 50.0, "Falar com Bia", _falar_bia, func(): return etapa == 0)
	adicionar(X_PC, 34.0, "Examinar o computador da recepção", _examinar_pc, func(): return etapa >= 1)
	adicionar(X_IRIS, 50.0, "Falar com Íris", _falar_iris, func(): return etapa == 1)
	adicionar(X_PORTA_DPO, 36.0, "Entrar na sala da encarregada", _ir_dpo, func(): return etapa == 2)
	hud.objetivo("Fale com Bia, no administrativo")
	await get_tree().create_timer(0.6).timeout
	await Jogo.dialogo.falar([
		["Narrador", "Clínica Horizonte, andar administrativo. 9h12."],
		["Detetive", "Telefones tocando, gente correndo. Primeiro, vou achar a Bia."],
	])


# ---------------------------------------------------------------- etapas

func _ler_mural() -> void:
	await examinar_em(X_MURAL)
	await Jogo.dialogo.falar([
		["Narrador", "Mural: \"RAMAIS OFICIAIS · TI (suporte): 2020 · Encarregada de dados (Juliana): 2050 · Recepção: 2101\""],
		["Narrador", "Embaixo, um aviso da TI: \"Chamados só pelo portal ou pelo ramal 2020. A TI NUNCA pede sua senha ou código por telefone.\""],
		["Detetive", "Ótimo. Se alguém ligar dizendo ser do suporte, é para esse ramal que se liga de volta."],
	])
	Jogo.registrar("mural", 5)
	Jogo.anotar("ramais", "Canais oficiais à mão",
		"Tenha os contatos oficiais anotados antes de precisar: ramal da TI, encarregada de dados, telefone do banco no cartão. Na dúvida, desligue e ligue você nesses números.")


func _falar_bia() -> void:
	detetive.olhar_para(X_BIA)
	bia.alerta = false
	await Jogo.dialogo.falar([
		["Bia", "Detetive! Lembra de mim, do SMS falso? Agora são ligações. Já ligaram duas vezes hoje dizendo ser do suporte."],
		["Detetive", "Se ligarem de novo, atenda no viva-voz. Eu fico do seu lado."],
	])
	_tocando = true
	Jogo.som("porta")
	await get_tree().create_timer(0.7).timeout
	await Jogo.dialogo.falar([
		["Narrador", "TRIIIM! O telefone da Bia toca. No visor: (11) 3090-4417."],
		["Bia", "É ele de novo! O que eu falo?"],
	])
	_tocando = false
	var lig := Ligacao.new()
	add_child(lig)
	await lig.concluido
	await Jogo.dialogo.falar([
		["Bia", "Ele desligou na minha cara! Mas o plantonista de ontem à noite não teve a mesma sorte..."],
		["Bia", "A central grava todas as ligações da recepção. Aqui está a de ontem, das 22h41."],
		["Detetive", "Vamos ouvir com atenção. Cada frase do golpista é uma pista."],
	])
	await examinar_em(X_BIA)
	var lupa := Lupa.new().para_escuta()
	add_child(lupa)
	await lupa.concluido
	await Jogo.dialogo.falar([
		["Detetive", "Achei %d sinais de golpe na gravação. O plantonista instalou o programa e passou o código." % lupa.achadas.size()],
		["Detetive", "Preciso saber o que o golpista fez lá dentro. A Íris, na sala de TI, deve ter os registros."],
	])
	etapa = 1
	iris.alerta = true
	hud.objetivo("Leve a gravação para a Íris, na sala de TI »")


func _examinar_pc() -> void:
	await examinar_em(X_PC)
	await Jogo.dialogo.falar([
		["Narrador", "Etiqueta: PC-RECEPCAO-02. O cabo de rede está solto, de propósito. Na tela: \"AcessoFácil · sessão encerrada 23:30\"."],
		["Detetive", "Desconectado da rede, mas ligado e intacto. Assim o golpista perde o acesso e as provas continuam lá."],
	])


func _falar_iris() -> void:
	detetive.olhar_para(X_IRIS)
	iris.alerta = false
	await Jogo.dialogo.falar([
		["Íris", "Detetive. Já tirei o PC da recepção da rede, mas sem desligar nem formatar: preciso das provas."],
		["Íris", "Os registros mostram: às 22h47 instalaram o programa de acesso remoto. Às 22h52, com a senha e o código do plantonista, entraram no sistema de agenda."],
		["Íris", "Ficaram lá até 23h30 e abriram a agenda da semana: nomes, telefones e tipos de exame de uns 300 pacientes."],
		["Detetive", "Tipo de exame é dado de saúde. Isso é dado pessoal sensível."],
		["Íris", "Exato. Antes de levarmos isso à Juliana, deixa eu ver se a lição ficou."],
	])
	await _quiz()
	etapa = 2
	await Jogo.dialogo.falar([
		["Íris", "Já troquei a senha do plantonista e derrubei as sessões. Agora é com a Juliana: ela coordena a resposta ao incidente."],
		["Íris", "A sala dela é a última porta, no fim do corredor."],
	])
	hud.objetivo("Vá à sala da encarregada de dados (Juliana) »")


func _ir_dpo() -> void:
	Jogo.som("porta")
	Jogo.ir("res://cenas/SalaDPO.tscn")


func _quiz() -> void:
	var perguntas := [
		{
			"p": "Como reconhecer um contato legítimo do suporte de TI?",
			"o": ["Quem liga sabe meu nome e o nome da minha chefe", "Eu abro o chamado ou ligo no ramal oficial; a TI nunca pede senha nem código", "A pessoa fala com segurança e usa termos técnicos"],
			"c": 1,
			"e": "Legítimo é o contato que segue o processo: chamado aberto por você ou ligação para o ramal oficial. Nome, cargo e jargão técnico qualquer golpista consegue.",
		},
		{
			"p": "Para que serve o código que chega por SMS quando você entra no sistema?",
			"o": ["É a segunda etapa da SUA conta: quem tem o código entra como você", "É só um aviso, pode passar para quem pedir", "Serve para a TI validar o computador a distância"],
			"c": 0,
			"e": "A verificação em duas etapas protege a conta mesmo se a senha vazar. Mas ela só funciona se o código ficar só com você.",
		},
		{
			"p": "Um computador recebeu acesso remoto de um golpista. O que fazer com ele primeiro?",
			"o": ["Formatar logo para apagar o programa", "Desligar e voltar a usar amanhã", "Tirar da rede (cabo e Wi-Fi) e chamar a TI, sem apagar nada"],
			"c": 2,
			"e": "Tirar da rede corta o acesso do golpista. Formatar ou mexer apaga as provas do que foi acessado: deixe a TI investigar.",
		},
	]
	await Jogo.quiz("Íris", perguntas, "quiz3", "engenharia_social")
	Jogo.anotar("suporte", "Suporte de verdade segue o processo",
		"A TI legítima atende por chamado ou pelo ramal oficial, não pede senha nem código e não pede segredo. Ligação inesperada pedindo acesso remoto é sinal de golpe.")
	Jogo.anotar("isolar", "Acesso remoto indevido? Isole",
		"Se alguém de fora teve acesso ao computador, tire-o da rede (cabo e Wi-Fi) e chame a TI. Não formate nem apague nada: as provas mostram o que foi acessado.")


# ---------------------------------------------------------------- desenho

func _desenhar_andar(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, LARGURA, CHAO), Color(0.2, 0.23, 0.27))
	ci.draw_rect(Rect2(0, 0, LARGURA, 22), Color(0.13, 0.15, 0.18))
	for x in [150, 400, 640]:
		ci.draw_rect(Rect2(x - 40, 20, 80, 4), Color(0.9, 0.97, 1.0))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 40, 24), Vector2(x + 40, 24), Vector2(x + 80, CHAO), Vector2(x - 80, CHAO)]), Color(0.85, 0.95, 1.0, 0.03))
	ci.draw_rect(Rect2(0, CHAO - 50, 760, 50), Color(0.17, 0.2, 0.23))
	for y in range(int(CHAO), 360, 10):
		for x in range(0, int(LARGURA), 40):
			var par := (x / 40 + y / 10) % 2 == 0
			ci.draw_rect(Rect2(x, y, 40, 10), Color(0.24, 0.25, 0.28) if par else Color(0.22, 0.23, 0.26))
	ci.draw_rect(Rect2(0, CHAO, LARGURA, 1), Color(0.38, 0.42, 0.45))
	# porta de entrada
	ci.draw_rect(Rect2(14, CHAO - 124, 52, 124), Color(0.12, 0.14, 0.16))
	ci.draw_rect(Rect2(18, CHAO - 120, 44, 120), Color(0.3, 0.38, 0.45))
	ci.draw_rect(Rect2(54, CHAO - 64, 4, 10), Color(0.8, 0.8, 0.75))
	# mural de cortiça com ramais
	ci.draw_rect(Rect2(196, 100, 82, 96), Color(0.5, 0.36, 0.22))
	ci.draw_rect(Rect2(196, 100, 82, 96), Color(0.3, 0.2, 0.12), false, 3.0)
	ci.draw_rect(Rect2(204, 108, 66, 44), Color(0.95, 0.95, 0.9))
	var f := ThemeDB.fallback_font
	ci.draw_string(f, Vector2(207, 118), "RAMAIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.75, 0.15, 0.2))
	ci.draw_string(f, Vector2(207, 129), "TI  2020", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.15, 0.2, 0.25))
	ci.draw_string(f, Vector2(207, 139), "DPO 2050", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.15, 0.2, 0.25))
	ci.draw_string(f, Vector2(207, 149), "REC 2101", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.15, 0.2, 0.25))
	ci.draw_rect(Rect2(208, 158, 58, 30), Color(1.0, 0.9, 0.45))
	ci.draw_string(f, Vector2(211, 170), "TI NUNCA", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.3, 0.2, 0.05))
	ci.draw_string(f, Vector2(211, 181), "PEDE CÓDIGO", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.3, 0.2, 0.05))
	# divisória de vidro e sala de TI
	ci.draw_rect(Rect2(760, 0, LARGURA - 760, CHAO), Color(0.11, 0.14, 0.17))
	ci.draw_rect(Rect2(760, 0, 6, CHAO), Color(0.35, 0.45, 0.5))
	ci.draw_rect(Rect2(766, 30, 40, CHAO - 30), Color(0.5, 0.75, 0.85, 0.08))
	# porta da encarregada de dados
	ci.draw_rect(Rect2(1092, CHAO - 124, 56, 124), Color(0.3, 0.22, 0.16))
	ci.draw_rect(Rect2(1098, CHAO - 118, 44, 50), Color(0.38, 0.28, 0.2))
	ci.draw_rect(Rect2(1096, CHAO - 140, 60, 12), Color(0.08, 0.1, 0.12))
	ci.draw_string(f, Vector2(1099, CHAO - 131), "ENCARREGADA", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1.0, 0.8, 0.5))
	ci.draw_rect(Rect2(1134, CHAO - 66, 4, 10), Color(0.8, 0.7, 0.4))


func _desenhar_janelas(ci: CanvasItem) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for jx in [300.0, 560.0]:
		var r := Rect2(jx, 60, 140, 110)
		ci.draw_rect(r.grow(4), Color(0.12, 0.14, 0.16))
		ci.draw_rect(r, Color(0.45, 0.52, 0.6))
		var rng := RandomNumberGenerator.new()
		rng.seed = int(jx)
		var x := r.position.x
		while x < r.end.x:
			var w := rng.randf_range(16, 34)
			var h := rng.randf_range(30, 90)
			ci.draw_rect(Rect2(x, r.end.y - h, minf(w, r.end.x - x), h), Color(0.34, 0.4, 0.48))
			x += w + 3
		for i in 30:
			var gx := r.position.x + fmod(i * 41.3 - t * 30.0 + 500.0, r.size.x)
			var gy := r.position.y + fmod(i * 47.9 + t * 220.0, r.size.y - 8)
			ci.draw_line(Vector2(gx, gy), Vector2(gx + 1, gy + 7), Color(0.85, 0.9, 1.0, 0.5), 1.0)
		ci.draw_rect(Rect2(r.position.x + r.size.x / 2 - 1, r.position.y, 3, r.size.y), Color(0.12, 0.14, 0.16))


func _desenhar_ti(ci: CanvasItem) -> void:
	var t := Time.get_ticks_msec() / 250
	for k in 2:
		var x := 1000.0 + k * 50.0
		ci.draw_rect(Rect2(x, CHAO - 150, 44, 150), Color(0.06, 0.07, 0.09))
		ci.draw_rect(Rect2(x, CHAO - 150, 44, 150), Color(0.25, 0.3, 0.35), false, 1.0)
		for i in 11:
			var y := CHAO - 142 + i * 13
			ci.draw_rect(Rect2(x + 4, y, 36, 10), Color(0.12, 0.13, 0.16))
			var a := 1.0 if (t + i * 3 + k * 5) % 5 != 0 else 0.2
			ci.draw_rect(Rect2(x + 30, y + 4, 2, 2), Color(0.3, 1.0, 0.5, a))
			ci.draw_rect(Rect2(x + 34, y + 4, 2, 2), Color(1.0, 0.7, 0.2, 1.2 - a))
	# telão de monitoramento
	ci.draw_rect(Rect2(870, 96, 110, 64), Color(0.03, 0.05, 0.06))
	ci.draw_rect(Rect2(870, 96, 110, 64), Color(0.3, 0.9, 0.8, 0.6), false, 1.0)
	for i in 7:
		var w := 20.0 + float((i * 37 + t) % 70)
		ci.draw_rect(Rect2(876, 102 + i * 8, w, 3), Color(0.3, 1.0, 0.6, 0.7) if i != 3 else Color(1.0, 0.35, 0.35, 0.9))


func _desenhar_mesas(ci: CanvasItem) -> void:
	# mesas do administrativo
	for x in [350.0, 520.0, 640.0]:
		ci.draw_rect(Rect2(x, CHAO - 40, 84, 6), Color(0.75, 0.72, 0.66))
		ci.draw_rect(Rect2(x + 4, CHAO - 34, 4, 34), Color(0.3, 0.3, 0.32))
		ci.draw_rect(Rect2(x + 76, CHAO - 34, 4, 34), Color(0.3, 0.3, 0.32))
		ci.draw_rect(Rect2(x + 24, CHAO - 66, 36, 24), Color(0.08, 0.08, 0.1))
		ci.draw_rect(Rect2(x + 26, CHAO - 64, 32, 19), Color(0.3, 0.5, 0.65))
		ci.draw_rect(Rect2(x + 39, CHAO - 42, 6, 2), Color(0.08, 0.08, 0.1))
		ci.draw_rect(Rect2(x + 64, CHAO - 46, 12, 6), Color(0.1, 0.1, 0.12))
	# telefone da Bia tocando
	if _tocando and int(Time.get_ticks_msec() / 150) % 2 == 0:
		ci.draw_string(ThemeDB.fallback_font, Vector2(X_BIA + 38, CHAO - 56), "TRIM!", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 0.85, 0.3))
	# bancada do PC da recepção, na sala de TI
	ci.draw_rect(Rect2(X_PC - 30, CHAO - 40, 70, 6), Color(0.4, 0.42, 0.45))
	ci.draw_rect(Rect2(X_PC - 26, CHAO - 34, 4, 34), Color(0.25, 0.25, 0.28))
	ci.draw_rect(Rect2(X_PC + 32, CHAO - 34, 4, 34), Color(0.25, 0.25, 0.28))
	ci.draw_rect(Rect2(X_PC - 16, CHAO - 68, 40, 26), Color(0.08, 0.08, 0.1))
	var pisca := int(Time.get_ticks_msec() / 400) % 2 == 0
	ci.draw_rect(Rect2(X_PC - 14, CHAO - 66, 36, 21), Color(0.55, 0.1, 0.12) if pisca else Color(0.35, 0.06, 0.08))
	ci.draw_string(ThemeDB.fallback_font, Vector2(X_PC - 12, CHAO - 52), "OFFLINE", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1, 0.85, 0.85))
	ci.draw_line(Vector2(X_PC + 26, CHAO - 44), Vector2(X_PC + 34, CHAO - 10), Color(0.15, 0.4, 0.8), 2.0)
