extends SceneTree
## Confere qual trilha o Jogo carregou: godot --headless --path . --script res://tools/checar_musica.gd


func _initialize() -> void:
	var j = load("res://scripts/Jogo.gd").new()
	j._criar_sons()
	var s: AudioStream = j._musica.stream
	print("trilha: ", s.get_class(), " loop=", s.get("loop"))
	j.free()
	quit()
