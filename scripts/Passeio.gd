extends Node
## O passeio de moto aberto direto do menu. Descer num lugar da história leva à
## fase dele.

func _ready() -> void:
	Jogo.ambiente(-40.0)
	Jogo.trilha("ultima_ficha")
	var p := Pilotagem.new()
	p.missao = {"tipo": "livre", "titulo": "PASSEIO LIVRE", "texto": "A cidade inteira, no fim da tarde. Cada círculo de luz é um lugar da história: pare dentro dele e desça da moto para jogar aquela fase.\n\nTem rampa nas praças. O detetive nega que saiba disso.", "inicio": Cidade3D.saida_de(1)}
	add_child(p)
	var como: String = await p.acabou
	if como.begins_with("fase:"):
		Historia.qual = int(como.trim_prefix("fase:"))
		Jogo.ir("res://cenas/Historia.tscn")
	else:
		Jogo.ir("res://cenas/Titulo.tscn")


func _exit_tree() -> void:
	Jogo.trilha("fundo")
