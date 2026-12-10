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
	assert(scene.police.is_empty())
	scene._start_game()
	assert(scene.police.size() == 6)
	var target = scene.police[0]
	for index in scene.police.size():
		scene.police[index].position = Vector2(120 + index * 50, 120)
	target.position = scene.player.position + Vector2(0, 30)
	scene._attack_with_fists()
	assert(scene.alerted)
	assert(target.health == 2)
	assert(scene.score == 0)
	scene.player.attack_cooldown = 0.0
	target.health = 1
	scene._attack_with_fists()
	assert(scene.score == 250)
	assert(scene.police.size() == 5)
	scene.player.health = 1
	assert(scene.player.take_hit(1))
	scene.on_player_hit()
	assert(scene.over)
	assert(not scene.started)
	assert(scene.overlay.visible)
	print("Godot desktop scene tests passed")
	quit()
