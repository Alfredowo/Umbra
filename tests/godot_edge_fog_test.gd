extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.find_child("EdgeFog", true, false) == null, "La niebla de los bordes del mapa se retiró")
	var display_labels: Array[String] = []
	for toggle in scene.settings_screen.find_children("", "CheckButton", true, false):
		display_labels.append(toggle.text)
	assert("Niebla de los bordes" not in display_labels, "No queda un ajuste para un efecto retirado")
	scene._start_game()
	scene._process(0.0)
	assert(scene.vignette.visible, "La niebla retirada no altera la viñeta")
	scene.free()
	print("Godot edge fog removal tests passed")
	quit()
