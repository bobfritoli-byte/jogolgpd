class_name Diretoria
extends Node2D
## Sala de reunião do Caso 11. Na TV, o "diretor" é um vídeo falso: a boca não
## acompanha a fala, ele não pisca e o rosto falha de tempos em tempos.

const TELA := Rect2(502, 176, 98, 56)

var chao := 300.0
var encerrada := false
var _t := 0.0
var _boca := 0.0
var _aberta := false
var _quadros := {}


func _ready() -> void:
	add_child(Desenho.new(_vista, 0.0, true))
	Interior.sala(self, "diretoria")
	Interior.movel(self, "diretoria/planta", 20, chao + 1)
	Interior.movel(self, "diretoria/aparador", 318, chao + 1)
	Interior.movel(self, "diretoria/quadro", 330, 158, 1, true)
	Interior.movel(self, "diretoria/estante", 404, chao + 1)
	Interior.movel(self, "diretoria/tv", TELA.position.x - 4, TELA.position.y - 11, 1, true)
	for n in ["calado", "falando", "falha"]:
		_quadros[n] = Interior.imagem("diretoria/diretor_" + n)
	var tv := Desenho.new(_tela, 0.0, true)
	tv.z_index = 1
	tv.material = Atmosfera.sem_sombra()
	add_child(tv)
	for x in [496, 596]:
		Interior.movel(self, "diretoria/cadeira", x, chao - 1, 2)
	Interior.movel(self, "diretoria/mesa", 478, chao + 2, 3)
	var note := Desenho.new(func(ci): Interior.tela_ligada(ci, Rect2(520, chao - 46, 17, 10), 4))
	note.z_index = 3
	note.material = Atmosfera.sem_sombra()
	add_child(note)
	# uma cadeira do lado de cá da mesa, na frente de quem passa
	Interior.movel(self, "diretoria/cadeira_costas", 566, chao + 24, 6)

	var marca := Neon.new("HORIZONTE SAÚDE", Color(0.4, 1.0, 0.9), 11, false, false)
	marca.position = Vector2(382 - round(marca.largura() / 2.0), 122)
	marca.material = Atmosfera.sem_sombra()
	add_child(marca)

	var clima := Atmosfera.new().montar_interior(Color(0.78, 0.74, 0.78))
	add_child(clima)
	clima.luz(Vector2(160, 215), Color(1.0, 0.72, 0.6), 200.0, 0.5, 0.0, 0.0)
	clima.luz(Vector2(210, 325), Color(1.0, 0.72, 0.62), 130.0, 0.35, 0.0, 0.0)
	for x in [382, 551, 700]:
		clima.luz(Vector2(x, 130), Color(1.0, 0.92, 0.78), 150.0, 0.45, 0.0, 0.0)
	clima.luz(TELA.get_center(), Color(0.7, 0.85, 1.0), 110.0, 0.6, 0.12, 0.12)
	clima.luz(Vector2(382, 118), Color(0.4, 1.0, 0.9), 75.0, 0.45, 0.0, 0.12)


## Fim de tarde chuvoso, com o trânsito parado lá embaixo.
func _vista(ci: CanvasItem) -> void:
	var r := Rect2(54, 145, 216, 140)
	for i in 14:
		ci.draw_rect(Rect2(r.position.x, r.position.y + i * 10, r.size.x, 11), Color(0.36, 0.34, 0.5).lerp(Color(0.93, 0.6, 0.45), pow(i / 13.0, 1.3)))
	var rng := RandomNumberGenerator.new()
	for plano in 2:
		rng.seed = 21 + plano
		var x := r.position.x
		while x < r.end.x:
			var w := minf(rng.randf_range(14, 32), r.end.x - x)
			var h := rng.randf_range(0.35, 0.8 - plano * 0.25) * r.size.y
			ci.draw_rect(Rect2(x, r.end.y - h, w, h), Color(0.42, 0.33, 0.46) if plano == 0 else Color(0.22, 0.19, 0.32))
			for j in int(h / 8.0):
				for k in int(w / 6.0):
					if rng.randf() < 0.28:
						ci.draw_rect(Rect2(x + 2 + k * 6, r.end.y - h + 4 + j * 8, 2, 3), Color(1.0, 0.82, 0.5, 0.85))
			x += w + rng.randf_range(0, 4)
	ci.draw_rect(Rect2(r.position.x, r.end.y - 13, r.size.x, 13), Color(0.1, 0.1, 0.16))
	var t := Time.get_ticks_msec() / 1000.0
	for i in 20:  # lanternas numa pista, faróis na outra, quase sem andar
		var vx := r.position.x + fposmod(i * 11.3 + t * 1.5, r.size.x)
		ci.draw_rect(Rect2(vx, r.end.y - 9, 2, 1), Color(1.0, 0.25, 0.2))
		var fx := r.position.x + fposmod(i * 11.7 - t * 4.0, r.size.x)
		ci.draw_rect(Rect2(fx, r.end.y - 5, 2, 1), Color(1.0, 0.95, 0.75))
	for i in 80:
		var gx := r.position.x + fposmod(i * 0.618034 * r.size.x - t * 34.0, r.size.x)
		var gy := r.position.y + fmod(i * 53.7 + t * 240.0, r.size.y - 7)
		ci.draw_line(Vector2(gx, gy), Vector2(gx - 1, gy + 6), Color(0.95, 0.92, 1.0, 0.4), 1.0)


func _process(delta: float) -> void:
	_t += delta
	_boca -= delta
	if _boca <= 0.0:  # ritmo próprio, sem relação com a fala: é a pista dos lábios
		_aberta = not _aberta
		_boca = randf_range(0.09, 0.32)


func _tela(ci: CanvasItem) -> void:
	var f := ThemeDB.fallback_font
	if encerrada:
		ci.draw_rect(TELA, Color(0.03, 0.04, 0.07))
		var c := TELA.get_center()
		ci.draw_circle(c - Vector2(0, 9), 9, Color(0.75, 0.16, 0.18))
		ci.draw_line(c - Vector2(4, 13), c - Vector2(-4, 5), Color.WHITE, 2.0)
		ci.draw_line(c - Vector2(-4, 13), c - Vector2(4, 5), Color.WHITE, 2.0)
		ci.draw_string(f, Vector2(TELA.position.x, c.y + 14), "CHAMADA ENCERRADA", HORIZONTAL_ALIGNMENT_CENTER, TELA.size.x, 8, Color(0.9, 0.92, 0.95))
		return
	# a cada 5 segundos o rosto "derrete" por meio segundo
	var ciclo := fmod(_t, 5.0)
	var falha := ciclo > 4.45
	var tex: Texture2D = _quadros["falha"] if falha else (_quadros["falando"] if _aberta else _quadros["calado"])
	ci.draw_texture(tex, TELA.position)
	if falha or fmod(_t, 2.3) < 0.08:
		for i in 5:
			var y := float((i * 13 + int(_t * 14.0) * 7) % 50)
			var dx := float((i * 5 + int(_t * 14.0) * 3) % 9) - 4.0
			var w := TELA.size.x - absf(dx)
			ci.draw_texture_rect_region(tex, Rect2(TELA.position + Vector2(maxf(dx, 0), y), Vector2(w, 4)), Rect2(Vector2(maxf(-dx, 0), y), Vector2(w, 4)), Color(0.85, 1.0, 1.1))
	# tarja fina, para não tapar a boca: alterna o nome e o aviso do aplicativo
	var aviso := fmod(_t, 6.0) > 3.0
	ci.draw_rect(Rect2(TELA.position.x, TELA.end.y - 9, TELA.size.x, 9), Color(0.02, 0.03, 0.06, 0.82))
	ci.draw_string(f, Vector2(TELA.position.x, TELA.end.y - 2), "conta criada hoje" if aviso else "Dr. Augusto Prado", HORIZONTAL_ALIGNMENT_CENTER, TELA.size.x, 7, Color(1.0, 0.78, 0.4) if aviso else Color.WHITE)
	if int(_t * 1.5) % 2 == 0:
		ci.draw_circle(TELA.position + Vector2(TELA.size.x - 6, 6), 2, Color(1, 0.2, 0.2))
