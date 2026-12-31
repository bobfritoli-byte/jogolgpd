extends SceneTree
## Carrega todos os scripts para achar erros: godot --headless --path . --script res://tools/checar_scripts.gd


func _initialize() -> void:
	var ruins := 0
	for arq in DirAccess.get_files_at("res://scripts"):
		if arq.ends_with(".gd"):
			var s: GDScript = load("res://scripts/" + arq)
			if s == null or not s.can_instantiate():
				print("ERRO: ", arq)
				ruins += 1
	for arq in DirAccess.get_files_at("res://casos"):
		if arq.ends_with(".gd"):
			var s: GDScript = load("res://casos/" + arq)
			if s == null:
				print("ERRO: ", arq)
				ruins += 1
				continue
			var d: Dictionary = s.dados()
			print(arq, ": ", d["titulo"], " · ", d["etapas"].size(), " etapas")
	print("scripts com erro: ", ruins)
	quit()
