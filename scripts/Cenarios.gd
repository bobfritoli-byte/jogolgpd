class_name Cenarios
extends RefCounted
## Funções de desenho do cenário em pixel art (céu, prédios, calçada, poste).
## Os personagens vêm do PixelLab; aqui só se desenha arquitetura e luz.

const CEU_TOPO := Color(0.03, 0.035, 0.09)
const CEU_BAIXO := Color(0.17, 0.09, 0.2)


static func ceu(ci: CanvasItem, largura: float, altura := 300.0) -> void:
	var faixas := 24
	for i in faixas:
		var k := float(i) / (faixas - 1)
		var c := CEU_TOPO.lerp(CEU_BAIXO, pow(k, 1.6))
		ci.draw_rect(Rect2(0, altura * i / faixas, largura, altura / faixas + 1), c)
	# névoa de luz da cidade
	for i in 6:
		ci.draw_rect(Rect2(0, altura - 40 - i * 14, largura, 14), Color(0.9, 0.3, 0.6, 0.025))


## Silhuetas de prédios com janelas acesas, para as camadas do fundo.
static func silhuetas(ci: CanvasItem, semente: int, x0: float, x1: float, base: float, hmin: float, hmax: float, cor: Color, janela: Color, chance: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semente
	var x := x0
	while x < x1:
		var w := rng.randf_range(34, 80)
		var h := rng.randf_range(hmin, hmax)
		var topo := base - h
		ci.draw_rect(Rect2(x, topo, w, h), cor)
		if rng.randf() < 0.3:
			ci.draw_rect(Rect2(x + w * 0.4, topo - 14, 3, 14), cor)
			ci.draw_rect(Rect2(x + w * 0.4, topo - 15, 1, 1), Color(1, 0.2, 0.2, 0.9))
		if rng.randf() < 0.25:
			ci.draw_rect(Rect2(x + 4, topo - 6, w * 0.5, 6), cor)
		var jy := topo + 6
		while jy < base - 8:
			var jx := x + 4
			while jx < x + w - 5:
				if rng.randf() < chance:
					var c := janela
					if rng.randf() < 0.2:
						c = Color(0.4, 0.85, 1.0, janela.a)
					ci.draw_rect(Rect2(jx, jy, 2, 3), c)
				jx += 5
			jy += 7
		x += w + rng.randf_range(0, 6)


## Prédio da rua (camada da frente), com janelas, marquise e vitrine.
static func predio(ci: CanvasItem, rng: RandomNumberGenerator, x: float, w: float, h: float, cor: Color, chao: float, vitrine := Color(0.95, 0.75, 0.45), toldo := Color(0.5, 0.1, 0.2)) -> void:
	var topo := chao - h
	ci.draw_rect(Rect2(x, topo, w, h), cor)
	ci.draw_rect(Rect2(x, topo, w, 2), cor.lightened(0.18))
	ci.draw_rect(Rect2(x, topo, 1, h), cor.lightened(0.08))
	ci.draw_rect(Rect2(x + w - 1, topo, 1, h), cor.darkened(0.3))
	# janelas
	var jy := topo + 12
	while jy < chao - 70:
		var jx := x + 10
		while jx < x + w - 22:
			var acesa := rng.randf() < 0.45
			var c := Color(0.06, 0.07, 0.1)
			if acesa:
				c = [Color(0.95, 0.7, 0.4), Color(0.45, 0.85, 0.95), Color(0.9, 0.45, 0.75)][rng.randi() % 3]
				c.a = 0.75
			ci.draw_rect(Rect2(jx - 1, jy - 1, 16, 14), cor.darkened(0.35))
			ci.draw_rect(Rect2(jx, jy, 14, 12), c)
			ci.draw_rect(Rect2(jx + 7, jy, 1, 12), cor.darkened(0.35))
			if acesa and rng.randf() < 0.3:
				ci.draw_rect(Rect2(jx + 2, jy + 5, 4, 7), Color(0.05, 0.05, 0.08, 0.8))
			jx += 24
		jy += 26
	# loja no térreo
	ci.draw_rect(Rect2(x + 6, chao - 46, w - 12, 46), cor.darkened(0.45))
	ci.draw_rect(Rect2(x + 10, chao - 40, w - 20, 38), Color(vitrine, 0.55))
	for i in 5:
		ci.draw_rect(Rect2(x + 10, chao - 40 + i * 8, w - 20, 4), Color(vitrine.lightened(0.3), 0.08))
	ci.draw_rect(Rect2(x + 4, chao - 54, w - 8, 8), toldo)
	var lx := x + 4
	while lx < x + w - 8:
		ci.draw_rect(Rect2(lx, chao - 47, 6, 2), toldo.darkened(0.3))
		lx += 12
	# luz da vitrine na calçada
	ci.draw_rect(Rect2(x + 10, chao, w - 20, 8), Color(vitrine, 0.12))


static func calcada_e_rua(ci: CanvasItem, largura: float, chao: float) -> void:
	ci.draw_rect(Rect2(0, chao - 10, largura, 16), Color(0.16, 0.17, 0.22))
	var x := 0.0
	while x < largura:
		ci.draw_rect(Rect2(x, chao - 10, 1, 16), Color(0.11, 0.12, 0.16))
		x += 22
	ci.draw_rect(Rect2(0, chao - 10, largura, 1), Color(0.25, 0.27, 0.33))
	ci.draw_rect(Rect2(0, chao + 6, largura, 3), Color(0.3, 0.31, 0.37))
	ci.draw_rect(Rect2(0, chao + 9, largura, 360 - chao), Color(0.06, 0.065, 0.09))
	x = 10.0
	while x < largura:
		ci.draw_rect(Rect2(x, 338, 26, 2), Color(0.7, 0.6, 0.25, 0.35))
		x += 60


static func poca(ci: CanvasItem, centro: Vector2, raio: float, cor: Color) -> void:
	ci.draw_set_transform(centro, 0.0, Vector2(1.0, 0.22))
	ci.draw_circle(Vector2.ZERO, raio, Color(0.1, 0.12, 0.18, 0.9))
	ci.draw_circle(Vector2.ZERO, raio * 0.8, Color(cor, 0.16))
	ci.draw_set_transform(Vector2.ZERO)


static func reflexo(ci: CanvasItem, x: float, w: float, cor: Color, chao: float) -> void:
	var y := chao + 10
	var i := 0
	while y < 360:
		ci.draw_rect(Rect2(x + (i % 2) * 2, y, w - (i % 3), 2), Color(cor, 0.12 - i * 0.006))
		y += 4
		i += 1


static func poste(ci: CanvasItem, x: float, chao: float) -> void:
	var luz := Color(1.0, 0.85, 0.55)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(x + 14, 154), Vector2(x - 26, chao), Vector2(x + 58, chao)]), Color(luz, 0.07))
	ci.draw_rect(Rect2(x - 2, 150, 4, chao - 150), Color(0.1, 0.11, 0.14))
	ci.draw_rect(Rect2(x - 1, 150, 1, chao - 150), Color(0.22, 0.24, 0.3))
	ci.draw_rect(Rect2(x - 2, 148, 18, 3), Color(0.1, 0.11, 0.14))
	ci.draw_rect(Rect2(x + 8, 150, 12, 4), Color(0.14, 0.15, 0.18))
	ci.draw_rect(Rect2(x + 9, 154, 10, 2), luz)
	ci.draw_circle(Vector2(x + 14, 156), 10, Color(luz, 0.12))
	ci.draw_rect(Rect2(x - 4, chao - 4, 8, 4), Color(0.1, 0.11, 0.14))
