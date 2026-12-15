extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const CityWorldScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var camera: Camera2D = scene.player.get_node("Camera2D")
	scene.player.position = CityWorldScript.MAP_SIZE / 2.0 + Vector2(700.0, 500.0)
	await process_frame
	scene._restart_current_run()
	assert(scene.player.position == CityWorldScript.MAP_SIZE / 2.0)
	await process_frame
	assert(camera.get_screen_center_position().distance_to(scene.player.position) < 0.1)
	scene.free()
	print("Godot camera restart tests passed")
	quit()
