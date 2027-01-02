class_name Quarteirao
extends Node2D
## Trecho de rua montado com as fachadas em pixel art, no fim da tarde: é o
## cenário do Caso 7. Tem ponto de ônibus, carros parados e carros passando.

const PASTA := "res://assets/cenario/rua/"
const LARGURA := 1335.0
const X_PORTA_FARMACIA := 965.0
const ENTARDECER := Color(0.76, 0.62, 0.72)
## [imagem, x da parede, sobra do toldo para a esquerda]
const PREDIOS := [["cambio", 0, 10], ["bar", 316, 4], ["mercearia", 563, 7], ["farmacia", 804, 10], ["ramen", 1074, 3]]
const LETREIROS := [
	["CÂMBIO", Color(0.95, 0.9, 0.35), 11, 129, 216], ["BAR NOIR", Color(1.0, 0.65, 0.25), 14, 446, 217],
	["MERCEARIA", Color(1.0, 0.85, 0.4), 12, 683, 196], ["FARMÁCIA", Color(0.35, 1.0, 0.55), 14, 942, 217],
	["RAMEN 24H", Color(1.0, 0.35, 0.6), 14, 1204, 211],
]

var chao := 300.0
var ponto_x := 300.0
var clima: Atmosfera
var chuva: CanvasLayer
var _prox := 5.0
var _nomes := ["carro_furgao", "carro_seda"]


func montar(chao_y: float, x_ponto: float) -> Quarteirao:
	chao = chao_y
	ponto_x = x_ponto
	return self


func _ready() -> void:
	var dy := chao - 306.0  # as fachadas foram medidas na rua do Caso 2
	add_child(Desenho.new(func(ci):
		for i in 24:
			ci.draw_rect(Rect2(0, i * 13, LARGURA, 14), Color(0.16, 0.12, 0.27).lerp(Color(0.85, 0.42, 0.36), pow(i / 23.0, 1.4)))))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 31, -20, LARGURA * 0.6 + 400, 200, 60, 150, Color(0.2, 0.13, 0.24), Color(1.0, 0.75, 0.45, 0.5), 0.12), 0.5))
	for p in PREDIOS:
		for camada in ["", "_luz"]:
			var spr := Sprite2D.new()
			spr.texture = load(PASTA + p[0] + camada + ".png")
			spr.centered = false
			spr.position = Vector2(p[1] - p[2], chao - 10 - spr.texture.get_height())
			if camada == "_luz":
				spr.material = Atmosfera.sem_sombra()
			add_child(spr)
	add_child(Desenho.new(_chao))
	clima = Atmosfera.new().montar(LARGURA, chao + 9)
	clima.definir_base(ENTARDECER)
	add_child(clima)
	for l in LETREIROS:
		var n := Neon.new(l[0], l[1], l[2], true, l[0] != "FARMÁCIA")
		n.position = Vector2(l[3] - round(n.largura() / 2.0), l[4] + dy)
		n.z_index = 1
		n.material = Atmosfera.sem_sombra()
		add_child(n)
		clima.luz(Vector2(l[3], l[4] + dy - 4), l[1], 105.0, 0.9, 0.0, 0.28, n)
	for x in [250, 770, 1100]:
		clima.luz(Vector2(x + 14, 215), Color(1.0, 0.8, 0.5), 150.0, 1.0, 0.08, 0.0)
	clima.luz(Vector2(X_PORTA_FARMACIA, chao - 44), Color(0.6, 1.0, 0.75), 110.0, 0.7, 0.0, 0.1)

	var abrigo := Sprite2D.new()
	abrigo.texture = load(PASTA + "ponto.png")
	abrigo.centered = false
	abrigo.position = Vector2(ponto_x, chao - 99)
	abrigo.z_index = 2
	add_child(abrigo)
	var cartaz := Desenho.new(_cartaz)
	cartaz.z_index = 2
	add_child(cartaz)

	for c in [["carro_seda", 772], ["carro_furgao", 1215]]:
		Veiculos.novo(self, c[0]).position = Vector2(c[1], chao + 19)
	chuva = CanvasLayer.new()
	chuva.layer = 2
	add_child(chuva)
	var gotas := Chuva.new()
	gotas.quantidade = 130
	chuva.add_child(gotas)


func _chao(ci: CanvasItem) -> void:
	Cenarios.calcada_e_rua(ci, LARGURA, chao)
	for p in [[460, 334, 50, Color(1, 0.65, 0.25)], [960, 340, 60, Color(0.4, 1, 0.6)]]:
		Cenarios.poca(ci, Vector2(p[0], p[1]), p[2], p[3])
	for x in [250, 770, 1100]:
		Cenarios.poste(ci, x, chao - 4)


func _cartaz(ci: CanvasItem) -> void:
	var o := Vector2(ponto_x + 12, chao - 83)
	ci.draw_rect(Rect2(o, Vector2(40, 54)), Color(0.98, 0.84, 0.25))
	ci.draw_rect(Rect2(o, Vector2(40, 54)), Color(0.75, 0.2, 0.15), false, 1.0)
	var f := ThemeDB.fallback_font
	ci.draw_string(f, o + Vector2(0, 11), "EXAMES", HORIZONTAL_ALIGNMENT_CENTER, 40, 8, Color(0.5, 0.08, 0.08))
	ci.draw_string(f, o + Vector2(0, 21), "GRÁTIS!", HORIZONTAL_ALIGNMENT_CENTER, 40, 9, Color(0.8, 0.08, 0.08))
	# QR code de enfeite: não leva a lugar nenhum
	var q := o + Vector2(10, 26)
	ci.draw_rect(Rect2(q - Vector2(1, 1), Vector2(22, 22)), Color.WHITE)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for y in 10:
		for x in 10:
			if rng.randf() < 0.5:
				ci.draw_rect(Rect2(q + Vector2(x, y) * 2.0, Vector2(2, 2)), Color(0.08, 0.08, 0.1))
	for c in [Vector2(0, 0), Vector2(14, 0), Vector2(0, 14)]:
		ci.draw_rect(Rect2(q + c, Vector2(6, 6)), Color(0.08, 0.08, 0.1))
		ci.draw_rect(Rect2(q + c + Vector2(1, 1), Vector2(4, 4)), Color.WHITE)
		ci.draw_rect(Rect2(q + c + Vector2(2, 2), Vector2(2, 2)), Color(0.08, 0.08, 0.1))


## De tempos em tempos passa um carro na pista de cá.
func _process(delta: float) -> void:
	_prox -= delta
	if _prox > 0.0:
		return
	_prox = randf_range(9.0, 16.0)
	var v := Veiculos.novo(self, _nomes[randi() % _nomes.size()], 8)
	Veiculos.farois(v, 72, -22)
	v.position = Vector2(-200, chao + 40)
	var tw := v.create_tween()
	tw.tween_property(v, "position:x", LARGURA + 300.0, 7.5)
	tw.tween_callback(v.queue_free)


## Fecha a rua (chuva e trânsito) enquanto a cena está dentro da farmácia.
func pausar() -> void:
	chuva.visible = false
	set_process(false)


## O táxi chega, o personagem caminha até ele, entra e vai embora.
func taxi(npc: Npc, x: float) -> void:
	set_process(false)
	var t := Veiculos.novo(self, "taxi", 8)
	Veiculos.farois(t, 72, -22)
	t.position = Vector2(npc.position.x - 520.0, chao + 27)
	Jogo.som("motor", -13.0)
	var vem := create_tween()
	vem.tween_property(t, "position:x", x, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.1).timeout
	await npc.caminhar(x - 14.0, 62.0)
	if vem.is_running():
		await vem.finished
	# entra pela porta de trás: some atrás do carro enquanto se abaixa
	var entra := create_tween()
	entra.tween_property(npc, "position:y", chao + 20.0, 0.45)
	entra.parallel().tween_property(npc, "modulate:a", 0.0, 0.3).set_delay(0.18)
	await entra.finished
	npc.visible = false
	Jogo.som("porta", -4.0)
	await get_tree().create_timer(0.7).timeout
	Jogo.som("motor", -13.0)
	var vai := create_tween()
	vai.tween_property(t, "position:x", x + 760.0, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	vai.tween_callback(t.queue_free)
	await get_tree().create_timer(1.9).timeout
	set_process(true)
