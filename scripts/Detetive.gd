class_name Detetive
extends Node2D
## O jogador. Usa as animações geradas no PixelLab (parado, andar, examinar),
## todas desenhadas olhando para a direita; para a esquerda, espelha.

const VELOCIDADE := 92.0
const ANIMACOES := {"parado": 6.0, "andar": 10.0, "examinar": 9.0}

var limite_min := 24.0
var limite_max := 1776.0
var ocupado := false
var spr: AnimatedSprite2D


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
	if ocupado:
		return
	var eixo := 0.0
	if Jogo.pode_agir():
		eixo = clampf(Input.get_axis("esquerda", "direita") + Jogo.toque_eixo, -1.0, 1.0)
	if absf(eixo) > 0.1:
		position.x = clampf(position.x + eixo * VELOCIDADE * delta, limite_min, limite_max)
		spr.flip_h = eixo < 0.0
		if spr.animation != "andar":
			spr.play("andar")
	elif spr.animation != "parado":
		spr.play("parado")


func olhar_para(x: float) -> void:
	spr.flip_h = x < position.x


## Tira a lupa do casaco e examina. Retorna quando a animação termina.
func examinar() -> void:
	ocupado = true
	spr.play("examinar")
	await spr.animation_finished
	spr.play("parado")
	ocupado = false
