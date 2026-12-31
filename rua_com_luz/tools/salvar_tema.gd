extends SceneTree
## Gera res://tema.tres a partir de Jogo._criar_tema().
## godot --headless --path . --script res://tools/salvar_tema.gd


func _initialize() -> void:
	var j = load("res://scripts/Jogo.gd").new()
	var tema: Theme = j._criar_tema()
	print("salvar tema: ", ResourceSaver.save(tema, "res://tema.tres"))
	j.free()
	quit()
