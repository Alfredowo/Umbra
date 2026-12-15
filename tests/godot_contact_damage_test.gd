extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()

	var officer = scene.police[0]
	officer.configure_rank("officer")
	officer.position = scene.player.position + Vector2(30.0, 0.0)
	officer.alerted = false
	officer.pursuing = false
	officer.fire_cooldown = 0.0
	scene.player.health = 5
	officer._physics_process(0.01)
	assert(scene.enemy_projectiles.is_empty())
	officer.position = scene.player.position + Vector2(30.0, 0.0)
	officer.alerted = true
	officer.pursuing = true
	officer.fire_cooldown = 0.0
	officer.contact_timer = 0.0
	scene.player.health = 5
	scene.player.invulnerability_timer = 0.0
	officer._physics_process(0.01)
	assert(scene.player.health == 5)
	assert(scene.enemy_projectiles.size() == 1)
	assert(is_equal_approx(officer.contact_timer, 0.85))
	assert(officer.fire_cooldown >= 1.45 and officer.fire_cooldown <= 1.70)
	officer.position = scene.player.position + Vector2(100.0, 0.0)
	officer._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)

	var helicopter = PoliceScript.new()
	helicopter.configure_rank("helicopter")
	helicopter.player = scene.player
	helicopter.game = scene
	helicopter.position = scene.player.position + Vector2(10.0, 0.0)
	helicopter.alerted = true
	helicopter.pursuing = true
	helicopter.fire_cooldown = 10.0
	scene.add_child(helicopter)
	helicopter._physics_process(0.01)
	assert(scene.player.health == 5)

	scene.free()
	print("Godot contact damage tests passed")
	quit()
