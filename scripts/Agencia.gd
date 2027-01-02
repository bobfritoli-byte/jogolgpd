extends Cena
## Caso 3 · escritório do detetive: o recado da encarregada de dados na
## secretária eletrônica e a saída para a clínica.

const LARGURA := 760.0
const CHAO := 300.0
const X_TELEFONE := 392.0
const X_QUADRO := 590.0
const X_PORTA := 705.0

var _ouviu := false


func _ready() -> void:
	Jogo.ambiente(-12.0)
	Interior.escritorio(self, X_TELEFONE)
	var luzes := Desenho.new(_desenhar_luzes, 0.0, true)
	luzes.z_index = 3
	luzes.material = Atmosfera.sem_sombra()
	add_child(luzes)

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

## Faixas de luz da persiana no chão e a luz vermelha da secretária eletrônica.
func _desenhar_luzes(ci: CanvasItem) -> void:
	for i in 5:
		var y := CHAO + 8.0 + i * 9.0
		var d := i * 14.0
		ci.draw_colored_polygon(PackedVector2Array([Vector2(92 + d, y), Vector2(196 + d, y), Vector2(203 + d, y + 4), Vector2(99 + d, y + 4)]), Color(0.75, 0.86, 1.0, 0.07))
	if not _ouviu and int(Time.get_ticks_msec() / 500) % 2 == 0:
		var p := Vector2(X_TELEFONE + 4, CHAO - 45)
		ci.draw_circle(p, 6, Color(1, 0.15, 0.15, 0.22))
		ci.draw_circle(p, 3, Color(1, 0.15, 0.15, 0.4))
		ci.draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(1, 0.5, 0.45))
