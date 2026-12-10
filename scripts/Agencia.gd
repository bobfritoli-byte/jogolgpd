extends Cena
## Caso 3 · escritório do detetive: o recado da encarregada de dados na
## secretária eletrônica e a saída para a clínica.

const LARGURA := 760.0
const CHAO := 300.0
const X_TELEFONE := 392.0
const X_QUADRO := 590.0
const X_PORTA := 716.0

var _ouviu := false


func _ready() -> void:
	Jogo.ambiente(-12.0)
	add_child(Desenho.new(_desenhar_sala))
	add_child(Desenho.new(_desenhar_janela, 0.0, true))
	add_child(Desenho.new(_desenhar_luzes, 0.0, true))
	var mesa := Desenho.new(_desenhar_mesa)
	mesa.z_index = 3
	add_child(mesa)

	preparar(LARGURA, 250.0, CHAO)
	adicionar(X_TELEFONE, 45.0, "Ouvir o recado", _ouvir_recado, func(): return not _ouviu)
	adicionar(X_QUADRO, 45.0, "Ver o quadro de casos", _ver_quadro)
	adicionar(X_PORTA, 36.0, "Ir para a clínica", _sair, func(): return _ouviu)
	hud.objetivo("Ouça o recado na secretária eletrônica")

	await get_tree().create_timer(0.6).timeout
	await Jogo.dialogo.falar([
		["Narrador", "Nova Aurora, 8h50. A chuva não deu trégua."],
		["Detetive", "A luz vermelha da secretária eletrônica está piscando. Alguém ligou cedo."],
		["Narrador", "Ande com A/D ou as setas. Aperte E (ou clique no balão) para interagir. Tab abre o caderno."],
	])


func _ouvir_recado() -> void:
	await examinar_em(X_TELEFONE)
	Jogo.som("blip")
	await Jogo.dialogo.falar([
		["Juliana", "Detetive, bom dia. Aqui é a Juliana, encarregada de dados da Clínica Horizonte."],
		["Juliana", "Ontem à noite alguém \"do suporte de TI\" ligou para a recepção. O colega do plantão seguiu as instruções da pessoa."],
		["Juliana", "Hoje cedo a Íris achou um programa estranho no computador da recepção. E a Bia, do administrativo, também recebeu ligações."],
		["Juliana", "Preciso de você aqui antes que piore. A nossa central grava as ligações, isso pode ajudar."],
		["Detetive", "Encarregada de dados: a DPO. É quem orienta a equipe sobre proteção de dados e fala com os pacientes e com a ANPD."],
	])
	_ouviu = true
	Jogo.registrar("recado", 5)
	Jogo.anotar("encarregada", "Quem é a encarregada (DPO)",
		"O encarregado de dados (DPO) é a pessoa indicada pela organização para ser o canal com os titulares e com a ANPD e para orientar a equipe sobre proteção de dados (LGPD, art. 5º, VIII e art. 41). Na Clínica Horizonte, é a Juliana.")
	hud.objetivo("Vá para a clínica (porta à direita) »")


func _ver_quadro() -> void:
	detetive.olhar_para(X_QUADRO)
	await Jogo.dialogo.falar([
		["Narrador", "Recortes presos com fio vermelho: \"VAZAMENTO NA HORIZONTE SAÚDE\", \"SMS FALSO: PLANO CANCELADO\", \"GOLPE DO FALSO SUPORTE CRESCE\"."],
		["Detetive", "Depois de um vazamento, os golpistas sabem nomes, cargos e telefones. Com isso, uma ligação falsa fica muito convincente."],
	])


func _sair() -> void:
	Jogo.som("porta")
	Jogo.ir("res://cenas/Administrativo.tscn")


# ---------------------------------------------------------------- desenho

func _desenhar_sala(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, LARGURA, CHAO), Color(0.17, 0.13, 0.12))
	for x in range(0, int(LARGURA), 16):
		ci.draw_rect(Rect2(x, 0, 1, CHAO - 60), Color(0.2, 0.15, 0.14))
	ci.draw_rect(Rect2(0, CHAO - 60, LARGURA, 60), Color(0.22, 0.15, 0.11))
	ci.draw_rect(Rect2(0, CHAO - 62, LARGURA, 3), Color(0.32, 0.22, 0.16))
	for y in range(int(CHAO), 360, 8):
		ci.draw_rect(Rect2(0, y, LARGURA, 7), Color(0.2, 0.13, 0.09) if (y / 8) % 2 == 0 else Color(0.18, 0.12, 0.08))
	ci.draw_rect(Rect2(0, CHAO, LARGURA, 1), Color(0.35, 0.25, 0.18))
	# tapete
	ci.draw_rect(Rect2(260, CHAO + 8, 260, 30), Color(0.35, 0.12, 0.14))
	ci.draw_rect(Rect2(266, CHAO + 12, 248, 22), Color(0.45, 0.18, 0.18), false, 1.0)
	# cabideiro com chapéu
	ci.draw_rect(Rect2(222, CHAO - 120, 4, 120), Color(0.12, 0.08, 0.06))
	ci.draw_rect(Rect2(212, CHAO - 4, 24, 4), Color(0.12, 0.08, 0.06))
	ci.draw_rect(Rect2(208, CHAO - 126, 32, 6), Color(0.15, 0.13, 0.12))
	ci.draw_rect(Rect2(214, CHAO - 134, 20, 8), Color(0.15, 0.13, 0.12))
	# arquivo de aço
	ci.draw_rect(Rect2(470, CHAO - 96, 50, 96), Color(0.3, 0.33, 0.32))
	for i in 3:
		ci.draw_rect(Rect2(474, CHAO - 92 + i * 31, 42, 27), Color(0.36, 0.39, 0.38))
		ci.draw_rect(Rect2(488, CHAO - 82 + i * 31, 14, 3), Color(0.7, 0.7, 0.65))
	# quadro de cortiça com recortes
	ci.draw_rect(Rect2(540, 70, 104, 120), Color(0.45, 0.32, 0.2))
	ci.draw_rect(Rect2(540, 70, 104, 120), Color(0.25, 0.17, 0.1), false, 3.0)
	var papeis := [Vector2(550, 82), Vector2(596, 78), Vector2(560, 130), Vector2(606, 128), Vector2(582, 160)]
	for p in papeis:
		ci.draw_rect(Rect2(p, Vector2(30, 24)), Color(0.88, 0.85, 0.75))
		for k in 3:
			ci.draw_rect(Rect2(p + Vector2(4, 5 + k * 6), Vector2(22 - k * 4, 2)), Color(0.4, 0.4, 0.4))
		ci.draw_circle(p + Vector2(15, 2), 2, Color(0.9, 0.2, 0.2))
	for i in papeis.size() - 1:
		ci.draw_line(papeis[i] + Vector2(15, 2), papeis[i + 1] + Vector2(15, 2), Color(0.85, 0.15, 0.15), 1.0)
	# porta de vidro fosco
	ci.draw_rect(Rect2(690, CHAO - 130, 56, 130), Color(0.12, 0.08, 0.06))
	ci.draw_rect(Rect2(696, CHAO - 124, 44, 60), Color(0.75, 0.78, 0.7, 0.6))
	var f := ThemeDB.fallback_font
	ci.draw_string(f, Vector2(699, CHAO - 100), "OVITETED", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.2, 0.15, 0.1))
	ci.draw_rect(Rect2(734, CHAO - 66, 4, 8), Color(0.8, 0.65, 0.3))


func _desenhar_janela(ci: CanvasItem) -> void:
	var r := Rect2(40, 60, 140, 150)
	ci.draw_rect(r.grow(5), Color(0.1, 0.07, 0.05))
	ci.draw_rect(r, Color(0.12, 0.14, 0.2))
	var t := Time.get_ticks_msec() / 1000.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var x := r.position.x
	while x < r.end.x:
		var w := rng.randf_range(16, 32)
		var h := rng.randf_range(40, 120)
		ci.draw_rect(Rect2(x, r.end.y - h, minf(w, r.end.x - x), h), Color(0.2, 0.22, 0.3))
		x += w + 3
	for i in 36:
		var gx := r.position.x + fmod(i * 37.3 - t * 30.0 + 500.0, r.size.x)
		var gy := r.position.y + fmod(i * 53.7 + t * 240.0, r.size.y - 8)
		ci.draw_line(Vector2(gx, gy), Vector2(gx + 1, gy + 7), Color(0.75, 0.82, 0.95, 0.45), 1.0)
	# persiana
	for y in range(int(r.position.y), int(r.position.y + 70), 6):
		ci.draw_rect(Rect2(r.position.x, y, r.size.x, 3), Color(0.55, 0.5, 0.42, 0.85))
	ci.draw_rect(Rect2(r.position.x + r.size.x / 2 - 1, r.position.y, 3, r.size.y), Color(0.1, 0.07, 0.05))
	# luz da janela no chão
	ci.draw_colored_polygon(PackedVector2Array([Vector2(40, 210), Vector2(180, 210), Vector2(300, CHAO + 40), Vector2(120, CHAO + 40)]), Color(0.7, 0.8, 1.0, 0.04))


func _desenhar_luzes(ci: CanvasItem) -> void:
	# luz vermelha da secretária eletrônica piscando
	if not _ouviu and int(Time.get_ticks_msec() / 500) % 2 == 0:
		ci.draw_circle(Vector2(X_TELEFONE + 12, CHAO - 66), 2.5, Color(1, 0.15, 0.15))
		ci.draw_circle(Vector2(X_TELEFONE + 12, CHAO - 66), 7, Color(1, 0.15, 0.15, 0.2))


func _desenhar_mesa(ci: CanvasItem) -> void:
	# mesa de madeira na frente do detetive
	ci.draw_rect(Rect2(300, CHAO - 56, 170, 8), Color(0.35, 0.22, 0.13))
	ci.draw_rect(Rect2(306, CHAO - 48, 12, 48), Color(0.28, 0.17, 0.1))
	ci.draw_rect(Rect2(452, CHAO - 48, 12, 48), Color(0.28, 0.17, 0.1))
	ci.draw_rect(Rect2(318, CHAO - 48, 60, 30), Color(0.3, 0.19, 0.11))
	# luminária verde
	ci.draw_rect(Rect2(326, CHAO - 66, 4, 10), Color(0.7, 0.6, 0.3))
	ci.draw_rect(Rect2(314, CHAO - 74, 28, 9), Color(0.1, 0.4, 0.25))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(316, CHAO - 65), Vector2(340, CHAO - 65), Vector2(356, CHAO - 56), Vector2(300, CHAO - 56)]), Color(1, 0.9, 0.5, 0.18))
	# telefone e secretária eletrônica
	ci.draw_rect(Rect2(X_TELEFONE - 14, CHAO - 64, 34, 8), Color(0.08, 0.08, 0.09))
	ci.draw_rect(Rect2(X_TELEFONE - 12, CHAO - 70, 20, 6), Color(0.12, 0.12, 0.13))
	ci.draw_rect(Rect2(X_TELEFONE + 6, CHAO - 69, 12, 5), Color(0.2, 0.2, 0.22))
	# caneca e papéis
	ci.draw_rect(Rect2(430, CHAO - 66, 9, 10), Color(0.8, 0.8, 0.75))
	ci.draw_rect(Rect2(354, CHAO - 59, 24, 3), Color(0.9, 0.88, 0.8))
