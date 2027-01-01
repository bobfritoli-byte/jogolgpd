class_name Computador
extends CanvasLayer
## O computador da Zaíra: um monitor velho, de letra verde, que nunca foi desligado.
##
## PARA LIGAR O JOGO DA ZAÍRA: preencha JOGO_DA_ZAIRA com o endereço da página
## ("https://...") ou com uma cena deste projeto ("res://cenas/Zaira.tscn").
## Enquanto estiver vazio, as cartas "dormem".
const JOGO_DA_ZAIRA := ""

signal fechou

const INICIO := [
	"ZAIRA-DOS 3.1    640K LIVRES",
	"",
	"C:\\> ZAIRA.EXE",
	"",
	"*** MADAME ZAÍRA · TARÔ E ACONSELHAMENTO ***",
	"",
	"FICHAS DE CLIENTES ......... 0 (APAGADAS)",
	"MOTIVO: \"SEGREDO DOS OUTROS NÃO SE GUARDA",
	"         MAIS TEMPO QUE O PRECISO.\"",
	"",
	"RECADO PARA: VOCE SABE QUEM",
	"\"PARA DE PAGAR ESSA LUZ, VELHO TEIMOSO.\"",
	"",
]
const DORMINDO := [
	"C:\\> CONSULTAR AS CARTAS",
	"",
	"EMBARALHANDO ................ OK",
	"CORTANDO COM A MÃO ESQUERDA . OK",
	"",
	"AS CARTAS AINDA ESTÃO DORMINDO.",
	"VOLTE EM BREVE, CONSULENTE.",
	"",
	"(NÃO PEÇO CPF. NUNCA PRECISEI.)",
	"",
]

var _linhas: Array = INICIO
var _t := 0.0


## recado: outras linhas no lugar da tela de sempre.
func abrir(recado: Array = []) -> void:
	if not recado.is_empty():
		_linhas = recado
	layer = 15
	Jogo.bloquear()
	add_child(Desenho.new(_desenhar, 0.0, true))
	for b in [["Consultar as cartas", 190, consultar], ["Deixar ligado", 330, sair]]:
		var n := Button.new()
		n.text = b[0]
		n.focus_mode = Control.FOCUS_NONE
		n.add_theme_font_size_override("font_size", 12)
		n.position = Vector2(b[1], 308)
		n.size = Vector2(130, 28)
		n.pressed.connect(b[2])
		add_child(n)
	Jogo.som("blip", -4.0)


func linhas_na_tela() -> Array:
	return _linhas


func consultar() -> void:
	Jogo.som("blip")
	if JOGO_DA_ZAIRA.begins_with("res://"):
		sair()
		Jogo.ir(JOGO_DA_ZAIRA)
		return
	if JOGO_DA_ZAIRA != "":
		OS.shell_open(JOGO_DA_ZAIRA)
		return
	_linhas = DORMINDO
	_t = 0.0


func sair() -> void:
	Jogo.liberar()
	fechou.emit()
	queue_free()


func _process(dt: float) -> void:
	_t += dt


func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		sair()


func _desenhar(ci: CanvasItem) -> void:
	ci.draw_rect(Rect2(0, 0, 640, 360), Color(0.02, 0.01, 0.04, 0.9))
	ci.draw_rect(Rect2(96, 10, 448, 336), Color(0.66, 0.62, 0.5))
	ci.draw_rect(Rect2(96, 10, 448, 6), Color(0.78, 0.74, 0.62))
	ci.draw_rect(Rect2(116, 26, 408, 270), Color(0.2, 0.19, 0.17))
	var falha := fmod(_t, 4.7) < 0.12
	ci.draw_rect(Rect2(124, 33, 392, 256), Color(0.02, 0.09, 0.07) if not falha else Color(0.05, 0.2, 0.15))
	var f := ThemeDB.fallback_font
	var faltam := int(_t * 70.0)
	var y := 52.0
	for l in _linhas:
		var parte: String = l.left(faltam)
		faltam -= l.length() + 4
		var pula := (3.0 if falha else 0.0) + (sin(y * 3.0 + _t * 40.0) * 3.0 if falha else 0.0)
		ci.draw_string(f, Vector2(138 + pula, y), parte, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.45, 1.0, 0.72))
		if faltam < 0 or l == _linhas[-1] and y > 150.0:
			if fmod(_t, 0.8) < 0.45:
				var w := f.get_string_size(parte, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
				ci.draw_rect(Rect2(139 + w, y - 9, 7, 11), Color(0.45, 1.0, 0.72))
			if faltam < 0:
				break
		y += 17.5
	for i in 64:  # linhas de varredura
		ci.draw_rect(Rect2(124, 33 + i * 4, 392, 1), Color(0, 0, 0, 0.28))
	ci.draw_rect(Rect2(124, 33 + fposmod(_t * 60.0, 256.0) * 0.94, 392, 14), Color(0.5, 1.0, 0.8, 0.05))
