extends Cena
## Caso 3 · andar administrativo da Clínica Horizonte: o mural de ramais,
## a ligação ao vivo para a Bia, a gravação de ontem e a sala de TI da Íris.

const LARGURA := 1160.0
const CHAO := 300.0
const X_MURAL := 200.0
const X_TI := 872.0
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
	add_child(Desenho.new(func(ci):
		for x in [255, 381, 500, 626]:
			Interior.chuva_de_dia(ci, Rect2(x, 160, 84, 116), int(x)), 0.0, true))
	Interior.sala(self, "administrativo")
	Interior.movel(self, "administrativo/mural", 152, 122, 1, true)
	Interior.movel(self, "administrativo/impressora", 276, CHAO + 1)
	Interior.movel(self, "administrativo/armario", 724, CHAO + 1)
	Interior.movel(self, "clinica/bebedouro", 116, CHAO + 1)
	Interior.movel(self, "clinica/planta", 1064, CHAO + 1)
	Interior.movel(self, "administrativo/porta", X_PORTA_DPO - 24, CHAO)
	Interior.sala_ti(self, X_TI, CHAO, [73, 133], false)
	var papeis := Desenho.new(_desenhar_papeis)
	papeis.z_index = 1
	add_child(papeis)

	var clima := Atmosfera.new().montar_interior(Color(0.8, 0.82, 0.86))
	add_child(clima)
	for x in [160, 430, 690]:
		clima.luz(Vector2(x, 150), Color(0.95, 0.98, 1.0), 190.0, 0.35, 0.0, 0.0)
	for x in [297, 423, 542, 668]:
		clima.luz(Vector2(x, 225), Color(0.8, 0.9, 1.0), 95.0, 0.25, 0.0, 0.0)
	clima.luz(Vector2(X_TI + 110, 235), Color(0.45, 0.7, 1.0), 115.0, 0.6, 0.1, 0.0)
	clima.luz(Vector2(X_TI + 96, 158), Color(0.35, 0.8, 1.0), 60.0, 0.4, 0.0, 0.2)
	clima.luz(Vector2(X_PC, 248), Color(1.0, 0.25, 0.2), 60.0, 0.6, 0.3, 0.0)

	bia = Npc.new().configurar("recepcionista", "west")
	bia.position = Vector2(X_BIA, CHAO)
	bia.z_index = 4
	bia.alerta = true
	add_child(bia)
	iris = Npc.new().configurar("informante", "west")
	iris.position = Vector2(X_IRIS, CHAO + 16)
	iris.z_index = 6
	add_child(iris)
	for m in [["administrativo/mesa_a", 346], ["administrativo/mesa_b", 516], ["administrativo/mesa_a", 622], ["clinica/ti_mesa", X_PC - 28]]:
		Interior.movel(self, m[0], m[1], CHAO + 1, 3)
	var telas := Desenho.new(_desenhar_telas, 0.0, true)
	telas.z_index = 3
	telas.material = Atmosfera.sem_sombra()
	add_child(telas)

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

## Textos presos no mural e a placa da sala da encarregada.
func _desenhar_papeis(ci: CanvasItem) -> void:
	var f := ThemeDB.fallback_font
	var tinta := Color(0.15, 0.2, 0.25)
	ci.draw_rect(Rect2(159, 130, 42, 53), Color(0.95, 0.95, 0.9))
	ci.draw_string(f, Vector2(162, 141), "RAMAIS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.75, 0.15, 0.2))
	for l in [["TI  2020", 153], ["DPO 2050", 164], ["REC 2101", 175]]:
		ci.draw_string(f, Vector2(162, l[1]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, tinta)
	ci.draw_rect(Rect2(205, 134, 37, 42), Color(1.0, 0.9, 0.45))
	for l in [["TI NUNCA", 147], ["PEDE", 158], ["CÓDIGO", 169]]:
		ci.draw_string(f, Vector2(207, l[1]), l[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.3, 0.2, 0.05))
	for p in [Vector2(180, 131), Vector2(223, 135)]:
		ci.draw_circle(p, 2, Color(0.85, 0.2, 0.2))
	ci.draw_rect(Rect2(X_PORTA_DPO - 30, 190, 64, 13), Color(0.08, 0.1, 0.12))
	ci.draw_string(f, Vector2(X_PORTA_DPO - 30, 200), "ENCARREGADA", HORIZONTAL_ALIGNMENT_CENTER, 64, 7, Color(1.0, 0.8, 0.5))


## Monitores ligados, o telefone da Bia tocando e o PC isolado da recepção.
func _desenhar_telas(ci: CanvasItem) -> void:
	for x in [346, 516, 622]:
		Interior.tela_ligada(ci, Rect2(x + 27, CHAO - 62, 26, 17), int(x))
	var f := ThemeDB.fallback_font
	if _tocando and int(Time.get_ticks_msec() / 150) % 2 == 0:
		ci.draw_string(f, Vector2(X_BIA + 38, CHAO - 70), "TRIM!", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 0.85, 0.3))
	var pisca := int(Time.get_ticks_msec() / 700) % 2 == 0
	for dx in [6, 31]:
		var r := Rect2(X_PC - 28 + dx, CHAO - 43, 20, 13)
		ci.draw_rect(r, Color(0.55, 0.1, 0.12) if pisca else Color(0.38, 0.07, 0.09))
		ci.draw_line(r.position + Vector2(7, 4), r.position + Vector2(13, 10), Color(1, 0.8, 0.8), 1.0)
		ci.draw_line(r.position + Vector2(13, 4), r.position + Vector2(7, 10), Color(1, 0.8, 0.8), 1.0)
	ci.draw_rect(Rect2(X_PC - 20, CHAO - 61, 42, 12), Color(0.32, 0.05, 0.07))
	ci.draw_rect(Rect2(X_PC - 20, CHAO - 61, 42, 12), Color(1.0, 0.35, 0.35), false, 1.0)
	ci.draw_string(f, Vector2(X_PC - 20, CHAO - 52), "OFFLINE", HORIZONTAL_ALIGNMENT_CENTER, 42, 8, Color(1, 0.88, 0.88))
	# cabo de rede solto
	ci.draw_polyline(PackedVector2Array([Vector2(X_PC + 26, CHAO - 26), Vector2(X_PC + 33, CHAO - 14), Vector2(X_PC + 31, CHAO - 3), Vector2(X_PC + 38, CHAO + 2)]), Color(0.25, 0.55, 0.95), 1.5)
	ci.draw_rect(Rect2(X_PC + 37, CHAO + 1, 4, 3), Color(0.85, 0.9, 0.95))
