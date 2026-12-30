class_name Farmacia
extends Node2D
## Interior da farmácia do Caso 7. Fica no mesmo mundo da rua, bem à direita
## dela; Investigacao.gd leva o detetive e a câmera para cá.

const LARGURA := 880.0
const X_ENTRADA := 216.0
const LUZ := Color(0.86, 0.9, 0.88)

var chao := 300.0


func _ready() -> void:
	add_child(Desenho.new(func(ci): Interior.chuva_de_dia(ci, Rect2(30, 148, 112, 128), 13), 0.0, true))
	var sala := Node2D.new()
	sala.modulate = Color(0.98, 1.06, 0.98)
	add_child(sala)
	Interior.sala(sala, "clinica")
	add_child(Desenho.new(func(ci):
		ci.draw_rect(Rect2(262, 238, 618, 5), Color(0.25, 0.68, 0.45))
		ci.draw_rect(Rect2(262, 243, 618, 1), Color(0.13, 0.4, 0.27))))
	Interior.movel(self, "clinica/planta", 1, chao + 1)
	Interior.movel(self, "farmacia/prateleira_a", 284, chao + 1)
	Interior.movel(self, "farmacia/prateleira_b", 376, chao + 1)
	Interior.movel(self, "farmacia/prateleira_b", 604, chao + 1)
	Interior.movel(self, "farmacia/prateleira_a", 696, chao + 1)
	Interior.movel(self, "clinica/bebedouro", 148, chao + 1)
	Interior.movel(self, "farmacia/gondola", 792, chao + 1)
	var moca := Sprite2D.new()
	moca.texture = Interior.imagem("farmacia/farmaceutica")
	moca.centered = false
	moca.position = Vector2(688 - 32, chao - 80)
	moca.z_index = 2
	add_child(moca)
	Interior.movel(self, "clinica/balcao", 606, chao + 2, 3)

	var neon := Neon.new("FARMÁCIA", Color(0.35, 1.0, 0.55), 16, true, false)
	neon.position = Vector2(692 - round(neon.largura() / 2.0), 128)
	neon.material = Atmosfera.sem_sombra()
	add_child(neon)
	var placa := Desenho.new(func(ci):
		var c := Color(0.35, 1.0, 0.55)
		var o := Vector2(692 - round(neon.largura() / 2.0) - 34, 122)
		ci.draw_rect(Rect2(o - Vector2(15, 15), Vector2(30, 30)), Color(c, 0.12))
		ci.draw_rect(Rect2(o - Vector2(4, 11), Vector2(8, 22)), c)
		ci.draw_rect(Rect2(o - Vector2(11, 4), Vector2(22, 8)), c)
		ci.draw_rect(Rect2(o - Vector2(2, 9), Vector2(4, 18)), Color(0.85, 1, 0.9)))
	placa.material = Atmosfera.sem_sombra()
	add_child(placa)


## Luzes da sala, criadas no clima da rua (só pode haver um por cena).
func acender(clima: Atmosfera) -> void:
	for x in [123, 333, 548, 759]:
		clima.luz(position + Vector2(x, 140), Color(0.92, 1.0, 0.96), 170.0, 0.35, 0.0, 0.0)
	clima.luz(position + Vector2(692, 124), Color(0.35, 1.0, 0.55), 115.0, 0.6, 0.0, 0.2)
