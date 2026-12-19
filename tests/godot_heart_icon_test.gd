extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	# Geometría de `.heart` en la web: cuadrado de 13 px girado 45° y dos círculos de 13 px.
	var lobes: Array[Vector2] = MainScript.HeartIcon.lobe_centers()
	assert(lobes.size() == 2)
	assert(lobes[0].is_equal_approx(Vector2(-4.9497, -4.9497)) or lobes[0].distance_to(Vector2(-4.9497, -4.9497)) < 0.01)
	assert(lobes[1].distance_to(Vector2(4.9497, -4.9497)) < 0.01, "Dos lóbulos arriba, simétricos")
	var diamond: PackedVector2Array = MainScript.HeartIcon.diamond_points()
	assert(diamond.size() == 4)
	assert(is_equal_approx(diamond[2].y, 9.19238815542512) and is_equal_approx(diamond[2].x, 0.0), "Punta inferior")
	assert(is_equal_approx(MainScript.HeartIcon.SIDE, 13.0))
	assert(MainScript.HeartIcon.shape_top() < -11.0)
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene._start_game()
	assert(scene.health_icons.size() == 5)
	for heart in scene.health_icons:
		assert(heart is MainScript.HeartIcon)
		assert(heart.custom_minimum_size.x >= 23.0, "El corazón cabe en su casilla")
	scene.free()
	print("Godot heart icon tests passed")
	quit()
