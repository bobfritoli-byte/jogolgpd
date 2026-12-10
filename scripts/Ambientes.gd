class_name Ambientes
## Cenários dos casos por roteiro, desenhados por código: casa à noite,
## corredor de hospital, diretoria e rua. Opções vêm do roteiro (cenario_opcoes).


static func _chuva_janela(ci: CanvasItem, r: Rect2, semente: int, noite := true) -> void:
	ci.draw_rect(r.grow(4), Color(0.12, 0.1, 0.1))
	ci.draw_rect(r, Color(0.06, 0.07, 0.14) if noite else Color(0.45, 0.52, 0.6))
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var x := r.position.x
	while x < r.end.x:
		var w := rng.randf_range(14, 30)
		var h := rng.randf_range(r.size.y * 0.3, r.size.y * 0.85)
		ci.draw_rect(Rect2(x, r.end.y - h, minf(w, r.end.x - x), h), Color(0.1, 0.1, 0.18) if noite else Color(0.34, 0.4, 0.48))
		if noite:
			for j in 5:
				var jx := x + rng.randf_range(2, maxf(3, w - 4))
				var jy := r.end.y - rng.randf_range(6, h - 4)
				if jx < r.end.x - 2:
					ci.draw_rect(Rect2(jx, jy, 2, 2), Color(1, 0.75, 0.45, 0.7))
		x += w + 2
	var t := Time.get_ticks_msec() / 1000.0
	for i in int(r.size.x / 4):
		var gx := r.position.x + fmod(i * 37.3 - t * 30.0 + 500.0, r.size.x)
		var gy := r.position.y + fmod(i * 53.7 + t * 240.0, r.size.y - 8)
		ci.draw_line(Vector2(gx, gy), Vector2(gx + 1, gy + 7), Color(0.7, 0.8, 0.95, 0.4), 1.0)
	ci.draw_rect(Rect2(r.position.x + r.size.x / 2 - 1, r.position.y, 3, r.size.y), Color(0.12, 0.1, 0.1))


static func _piso(ci: CanvasItem, largura: float, chao: float, a: Color, b: Color, w := 24, h := 10) -> void:
	for y in range(int(chao), 360, h):
		for x in range(0, int(largura), w):
			ci.draw_rect(Rect2(x, y, w, h), a if (x / w + y / h) % 2 == 0 else b)
	ci.draw_rect(Rect2(0, chao, largura, 1), a.lightened(0.25))


## Sala de estar à noite: sofá, TV, luminária, estante e janela com chuva.
static func casa(ci: CanvasItem, largura: float, chao: float, o: Dictionary) -> void:
	ci.draw_rect(Rect2(0, 0, largura, chao), Color(0.2, 0.17, 0.22))
	for x in range(0, int(largura), 20):
		ci.draw_rect(Rect2(x, 0, 10, chao - 50), Color(0.22, 0.19, 0.24))
	ci.draw_rect(Rect2(0, chao - 50, largura, 50), Color(0.17, 0.14, 0.18))
	ci.draw_rect(Rect2(0, chao - 52, largura, 3), Color(0.3, 0.25, 0.3))
	_piso(ci, largura, chao, Color(0.28, 0.2, 0.15), Color(0.25, 0.18, 0.13), 40, 8)
	_chuva_janela(ci, Rect2(60, 70, 130, 120), 3)
	# porta
	ci.draw_rect(Rect2(largura - 70, chao - 128, 54, 128), Color(0.3, 0.2, 0.14))
	ci.draw_rect(Rect2(largura - 64, chao - 122, 42, 54), Color(0.36, 0.25, 0.17))
	ci.draw_rect(Rect2(largura - 28, chao - 66, 4, 8), Color(0.8, 0.7, 0.4))
	# estante
	ci.draw_rect(Rect2(230, chao - 150, 90, 150), Color(0.32, 0.22, 0.15))
	var cores := [Color(0.7, 0.3, 0.3), Color(0.3, 0.5, 0.7), Color(0.8, 0.7, 0.3), Color(0.35, 0.6, 0.4)]
	for p in 4:
		var y := chao - 144 + p * 36
		ci.draw_rect(Rect2(234, y + 30, 82, 3), Color(0.22, 0.15, 0.1))
		for i in 6:
			ci.draw_rect(Rect2(238 + i * 12, y + 6 + (i % 3) * 2, 9, 24 - (i % 3) * 2), cores[(i + p) % 4])
	# porta-retrato
	ci.draw_rect(Rect2(250, chao - 168, 22, 16), Color(0.85, 0.75, 0.5))
	ci.draw_rect(Rect2(253, chao - 165, 16, 10), Color(0.5, 0.65, 0.8))
	# TV com brilho
	var tx := float(o.get("tv_x", 400))
	ci.draw_rect(Rect2(tx - 50, chao - 128, 100, 60), Color(0.05, 0.05, 0.07))
	var t := Time.get_ticks_msec() / 1000.0
	ci.draw_rect(Rect2(tx - 46, chao - 124, 92, 52), Color(0.2, 0.35 + 0.05 * sin(t * 3.0), 0.55))
	ci.draw_rect(Rect2(tx - 8, chao - 68, 16, 4), Color(0.1, 0.1, 0.12))
	ci.draw_rect(Rect2(tx - 60, chao - 64, 120, 30), Color(0.3, 0.2, 0.15))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(tx - 46, chao - 72), Vector2(tx + 46, chao - 72), Vector2(tx + 90, chao), Vector2(tx - 90, chao)]), Color(0.4, 0.6, 1.0, 0.04))
	# luminária de chão
	var lx := float(o.get("luminaria_x", 560))
	ci.draw_rect(Rect2(lx, chao - 110, 3, 110), Color(0.15, 0.13, 0.12))
	ci.draw_colored_polygon(PackedVector2Array([Vector2(lx - 12, chao - 112), Vector2(lx + 15, chao - 112), Vector2(lx + 9, chao - 128), Vector2(lx - 6, chao - 128)]), Color(0.95, 0.85, 0.6))
	ci.draw_circle(Vector2(lx + 1, chao - 100), 40, Color(1, 0.85, 0.5, 0.06))
	# sofá
	var sx := float(o.get("sofa_x", 600))
	ci.draw_rect(Rect2(sx, chao - 40, 110, 26), Color(0.35, 0.42, 0.5))
	ci.draw_rect(Rect2(sx, chao - 60, 110, 22), Color(0.3, 0.37, 0.45))
	ci.draw_rect(Rect2(sx - 6, chao - 48, 10, 34), Color(0.28, 0.34, 0.42))
	ci.draw_rect(Rect2(sx + 106, chao - 48, 10, 34), Color(0.28, 0.34, 0.42))
	ci.draw_rect(Rect2(sx + 6, chao - 14, 4, 14), Color(0.15, 0.1, 0.08))
	ci.draw_rect(Rect2(sx + 100, chao - 14, 4, 14), Color(0.15, 0.1, 0.08))
	# tapete
	ci.draw_rect(Rect2(380, chao + 10, 260, 26), Color(0.4, 0.22, 0.25))


## Corredor de hospital à noite: portas de quartos, balcão de enfermagem,
## cadeiras de espera e placa da UTI.
static func hospital(ci: CanvasItem, largura: float, chao: float, o: Dictionary) -> void:
	ci.draw_rect(Rect2(0, 0, largura, chao), Color(0.75, 0.82, 0.8))
	ci.draw_rect(Rect2(0, 0, largura, chao), Color(0.05, 0.1, 0.12, 0.55))
	ci.draw_rect(Rect2(0, 0, largura, 20), Color(0.2, 0.25, 0.27))
	for x in range(80, int(largura), 200):
		ci.draw_rect(Rect2(x - 36, 18, 72, 4), Color(0.9, 1, 0.98))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(x - 36, 22), Vector2(x + 36, 22), Vector2(x + 70, chao), Vector2(x - 70, chao)]), Color(0.9, 1, 1, 0.03))
	ci.draw_rect(Rect2(0, chao - 70, largura, 70), Color(0.28, 0.45, 0.45))
	ci.draw_rect(Rect2(0, chao - 74, largura, 5), Color(0.6, 0.65, 0.65))
	_piso(ci, largura, chao, Color(0.5, 0.55, 0.55), Color(0.46, 0.51, 0.51), 32, 10)
	var f := ThemeDB.fallback_font
	# placa da UTI
	ci.draw_rect(Rect2(30, 60, 120, 26), Color(0.1, 0.35, 0.45))
	ci.draw_string(f, Vector2(40, 78), "UTI ADULTO  >", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1))
	# portas numeradas
	var quartos: Array = o.get("quartos", [[200, "10"], [330, "11"], [460, "12"]])
	for q in quartos:
		var qx := float(q[0])
		ci.draw_rect(Rect2(qx, chao - 130, 64, 130), Color(0.22, 0.32, 0.36))
		ci.draw_rect(Rect2(qx + 6, chao - 124, 52, 124), Color(0.55, 0.68, 0.7))
		ci.draw_rect(Rect2(qx + 20, chao - 110, 24, 30), Color(0.2, 0.3, 0.38))
		ci.draw_rect(Rect2(qx + 46, chao - 66, 4, 10), Color(0.85, 0.85, 0.8))
		ci.draw_rect(Rect2(qx + 14, chao - 148, 36, 14), Color(0.95, 0.95, 0.92))
		ci.draw_string(f, Vector2(qx + 18, chao - 137), "UTI " + str(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.1, 0.3, 0.4))
	# cadeiras de espera
	var cx := float(o.get("cadeiras_x", 90))
	for i in 3:
		var x := cx + i * 28
		ci.draw_rect(Rect2(x, chao - 32, 24, 6), Color(0.2, 0.4, 0.55))
		ci.draw_rect(Rect2(x + 2, chao - 52, 20, 20), Color(0.18, 0.36, 0.5))
		ci.draw_rect(Rect2(x + 3, chao - 26, 2, 26), Color(0.1, 0.1, 0.12))
		ci.draw_rect(Rect2(x + 19, chao - 26, 2, 26), Color(0.1, 0.1, 0.12))
	# balcão de enfermagem
	var bx := float(o.get("balcao_x", largura - 200))
	ci.draw_rect(Rect2(bx, chao - 120, 150, 26), Color(0.1, 0.35, 0.45))
	ci.draw_string(f, Vector2(bx + 12, chao - 102), "POSTO DE ENFERMAGEM", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1))
	ci.draw_rect(Rect2(bx, chao - 46, 150, 46), Color(0.85, 0.88, 0.86))
	ci.draw_rect(Rect2(bx - 4, chao - 50, 158, 6), Color(0.95, 0.97, 0.96))
	ci.draw_rect(Rect2(bx + 20, chao - 74, 34, 22), Color(0.1, 0.1, 0.12))
	var t := Time.get_ticks_msec() / 1000.0
	ci.draw_rect(Rect2(bx + 22, chao - 72, 30, 18), Color(0.05, 0.15, 0.1))
	var pts := PackedVector2Array()
	for i in 15:
		var px := bx + 22 + i * 2
		var fase := fmod(t * 1.2 + i * 0.07, 1.0)
		pts.append(Vector2(px, chao - 63 - (8.0 if fase < 0.06 else 0.0)))
	ci.draw_polyline(pts, Color(0.3, 1, 0.5), 1.0)


## Sala da diretoria: parede de vidro com a cidade, mesa grande e monitor.
static func diretoria(ci: CanvasItem, largura: float, chao: float, o: Dictionary) -> void:
	ci.draw_rect(Rect2(0, 0, largura, chao), Color(0.16, 0.17, 0.2))
	_chuva_janela(ci, Rect2(40, 40, largura * 0.45, 170), 11, false)
	ci.draw_rect(Rect2(0, chao - 46, largura, 46), Color(0.2, 0.2, 0.24))
	_piso(ci, largura, chao, Color(0.22, 0.22, 0.26), Color(0.2, 0.2, 0.24), 48, 10)
	var f := ThemeDB.fallback_font
	var lx := largura * 0.45 + 70
	ci.draw_rect(Rect2(lx, 70, 150, 30), Color(0.08, 0.1, 0.12))
	ci.draw_string(f, Vector2(lx + 10, 90), "HORIZONTE SAÚDE", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.4, 1.0, 0.9))
	# quadro de avisos e planta
	ci.draw_rect(Rect2(lx + 10, 120, 60, 70), Color(0.9, 0.9, 0.88))
	for i in 5:
		ci.draw_rect(Rect2(lx + 16, 128 + i * 12, 46 - i * 5, 3), Color(0.5, 0.5, 0.55))
	ci.draw_rect(Rect2(largura - 50, chao - 26, 20, 26), Color(0.55, 0.3, 0.22))
	for i in 6:
		ci.draw_rect(Rect2(largura - 58 + i * 6, chao - 60 + (i % 2) * 8, 4, 36), Color(0.2, 0.5 + i * 0.03, 0.3))
	# mesa e monitor de videochamada
	var mx := float(o.get("mesa_x", largura - 210))
	ci.draw_rect(Rect2(mx, chao - 44, 150, 8), Color(0.3, 0.24, 0.2))
	ci.draw_rect(Rect2(mx + 6, chao - 36, 8, 36), Color(0.2, 0.16, 0.13))
	ci.draw_rect(Rect2(mx + 136, chao - 36, 8, 36), Color(0.2, 0.16, 0.13))
	ci.draw_rect(Rect2(mx + 40, chao - 92, 70, 46), Color(0.05, 0.05, 0.07))
	var t := Time.get_ticks_msec() / 1000.0
	var tremor := 1.0 if fmod(t, 2.3) < 0.12 else 0.0
	ci.draw_rect(Rect2(mx + 43, chao - 89, 64, 40), Color(0.18, 0.24, 0.32))
	ci.draw_circle(Vector2(mx + 75 + tremor * 3, chao - 74), 9, Color(0.85, 0.7, 0.6))
	ci.draw_rect(Rect2(mx + 62 + tremor * 3, chao - 64, 26, 15), Color(0.15, 0.15, 0.2))
	ci.draw_rect(Rect2(mx + 71, chao - 46, 8, 4), Color(0.05, 0.05, 0.07))


## Rua com lojas (ponto de ônibus, café), calçada molhada e postes.
static func rua(ci: CanvasItem, largura: float, chao: float, o: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(o.get("semente", 5))
	var x := -10.0
	var cores := [Color(0.14, 0.12, 0.2), Color(0.12, 0.15, 0.2), Color(0.17, 0.12, 0.16)]
	var i := 0
	while x < largura:
		var w := rng.randf_range(150, 230)
		Cenarios.predio(ci, rng, x, w, rng.randf_range(170, 240), cores[i % 3], chao)
		x += w + 6
		i += 1
	Cenarios.calcada_e_rua(ci, largura, chao)
	var px := 120.0
	while px < largura:
		Cenarios.poste(ci, px, chao - 4)
		px += 380.0
	# ponto de ônibus
	var bx := float(o.get("ponto_x", 300))
	ci.draw_rect(Rect2(bx, chao - 96, 4, 96), Color(0.3, 0.32, 0.35))
	ci.draw_rect(Rect2(bx + 90, chao - 96, 4, 96), Color(0.3, 0.32, 0.35))
	ci.draw_rect(Rect2(bx - 6, chao - 100, 106, 6), Color(0.35, 0.37, 0.4))
	ci.draw_rect(Rect2(bx + 8, chao - 90, 78, 52), Color(0.5, 0.8, 0.9, 0.18))
	var f := ThemeDB.fallback_font
	ci.draw_rect(Rect2(bx + 14, chao - 84, 66, 40), Color(0.95, 0.85, 0.3))
	ci.draw_string(f, Vector2(bx + 18, chao - 70), "EXAMES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.5, 0.1, 0.1))
	ci.draw_string(f, Vector2(bx + 18, chao - 58), "GRÁTIS!!", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.8, 0.1, 0.1))
	ci.draw_string(f, Vector2(bx + 18, chao - 48), "QR AQUI", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.2, 0.2, 0.2))
	ci.draw_rect(Rect2(bx + 10, chao - 30, 74, 5), Color(0.3, 0.3, 0.32))
	Cenarios.poca(ci, Vector2(largura * 0.5, chao + 30), 60, Color(0.4, 1, 0.9))
