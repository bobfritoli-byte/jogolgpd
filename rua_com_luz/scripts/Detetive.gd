class_name Detetive
extends Node2D
## O jogador. Usa as animações geradas no PixelLab (parado, andar, examinar),
## todas desenhadas olhando para a direita; para a esquerda, espelha.

const VELOCIDADE := 92.0
const ACELERACAO := 420.0
const FREIO := 620.0
## Pixels andados por quadro da animação. O quadro avança pela distância, não
## pelo tempo, então o pé não desliza quando ele acelera ou freia.
const PASSO := 8.0
const QUADROS_DE_PISADA := [0, 4]
const ANIMACOES := {"parado": 6.0, "andar": 10.0, "examinar": 9.0}

var limite_min := 24.0
var limite_max := 1776.0
var ocupado := false
var spr: AnimatedSprite2D
var velocidade := 0.0
## Ligue em cenas com chão molhado: cada pisada levanta respingos.
var molhado := false
var _distancia := 0.0
var _quadro_antes := -1
var _respingos: Array = []


func _ready() -> void:
	var quadros := SpriteFrames.new()
	for nome in ANIMACOES:
		quadros.add_animation(nome)
		quadros.set_animation_speed(nome, ANIMACOES[nome])
		quadros.set_animation_loop(nome, nome != "examinar")
		for i in 32:
			var caminho := "res://assets/personagens/detetive/anim/%s/%d.png" % [nome, i]
			if not ResourceLoader.exists(caminho):
				break
			quadros.add_frame(nome, load(caminho))
	spr = AnimatedSprite2D.new()
	spr.sprite_frames = quadros
	spr.centered = false
	spr.offset = Vector2(-44, -76)
	add_child(spr)
	spr.play("parado")


func _process(delta: float) -> void:
	_animar_respingos(delta)
	if ocupado:
		velocidade = 0.0
		return
	var eixo := 0.0
	if Jogo.pode_agir():
		eixo = clampf(Input.get_axis("esquerda", "direita") + Jogo.toque_eixo, -1.0, 1.0)
	var querendo := absf(eixo) > 0.1
	if querendo:
		# virar de lado usa o freio, para a meia-volta não ficar escorregadia
		var taxa := ACELERACAO if velocidade * eixo >= 0.0 else FREIO + ACELERACAO
		velocidade = move_toward(velocidade, eixo * VELOCIDADE, taxa * delta)
		spr.flip_h = eixo < 0.0
	else:
		velocidade = move_toward(velocidade, 0.0, FREIO * delta)
	var antes := position.x
	position.x = clampf(position.x + velocidade * delta, limite_min, limite_max)
	var andou := absf(position.x - antes)
	if andou == 0.0:
		velocidade = 0.0
	if querendo and andou > 0.0 or absf(velocidade) > 30.0:
		_andar(andou)
	elif spr.animation != "parado":
		spr.play("parado")


func _andar(andou: float) -> void:
	if spr.animation != "andar":
		spr.animation = "andar"
		spr.pause()
		_distancia = PASSO  # começa tirando o pé do chão
		_quadro_antes = 1
	_distancia += andou
	var quadro := int(_distancia / PASSO) % spr.sprite_frames.get_frame_count("andar")
	spr.frame = quadro
	if quadro != _quadro_antes and quadro in QUADROS_DE_PISADA:
		Jogo.som("passo_molhado" if molhado else "passo", -17.0)
		if molhado:
			var frente := -1.0 if spr.flip_h else 1.0
			for i in 5:
				_respingos.append([position.x + frente * randf_range(4.0, 16.0), 0.0, randf_range(-26.0, 26.0) + velocidade * 0.25, randf_range(-58.0, -26.0), 0.0])
	_quadro_antes = quadro


func _animar_respingos(delta: float) -> void:
	if _respingos.is_empty():
		return
	for r in _respingos:
		r[0] += r[2] * delta
		r[1] += r[3] * delta
		r[3] += 260.0 * delta
		r[4] += delta
	_respingos = _respingos.filter(func(r): return r[1] <= 1.0 and r[4] < 0.5)
	queue_redraw()


## Sombra no chão (o sprite é filho, então fica por cima) e respingos.
func _draw() -> void:
	draw_set_transform(Vector2(0, -1), 0.0, Vector2(1.0, 0.2))
	draw_circle(Vector2.ZERO, 17.0, Color(0, 0, 0.03, 0.28))
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0.03, 0.3))
	draw_set_transform(Vector2.ZERO)
	for r in _respingos:
		draw_rect(Rect2(round(r[0] - position.x), round(r[1]), 1, 1), Color(0.8, 0.9, 1.0, 0.85))


func olhar_para(x: float) -> void:
	spr.flip_h = x < position.x


## Tira a lupa do casaco e examina. Retorna quando a animação termina.
func examinar() -> void:
	ocupado = true
	spr.play("examinar")
	await spr.animation_finished
	spr.play("parado")
	ocupado = false
