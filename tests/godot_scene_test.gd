extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.started == false)
	assert(scene.player.active == false)
	assert(scene.city.buildings.size() == 192)
	assert(scene.player.position == Vector2(2560, 1920))
	print("Godot desktop scene tests passed")
	quit()
