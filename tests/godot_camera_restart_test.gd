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
	var old_officer = scene.police[0]
	old_officer.alerted = true
	old_officer.pursuing = true
	old_officer.fire_cooldown = 0.0
	var old_decorations: Array = scene.city.decorations.duplicate(true)
	scene.spawn_enemy_projectile(scene.player.position + Vector2(100.0, 0.0), Vector2.LEFT)
	var active_projectile: Node2D = scene.enemy_projectiles[0]
	scene._restart_current_run()
	assert(scene.enemy_projectiles.is_empty())
	assert(old_decorations != scene.city.decorations, "Restart should generate a new decoration layout")
	assert(scene.pooled_enemy_projectiles.has(active_projectile))
	assert(not old_officer.is_physics_processing())
	assert(scene.player.position == CityWorldScript.MAP_SIZE / 2.0)
	await process_frame
	assert(scene.enemy_projectiles.is_empty())
	assert(camera.get_screen_center_position().distance_to(scene.player.position) < 0.1)
	scene.free()
	print("Godot camera restart tests passed")
	quit()
