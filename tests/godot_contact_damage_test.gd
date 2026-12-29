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
	assert(is_zero_approx(officer.contact_timer), "A police officer with no contact damage should not start a contact cooldown")
	assert(officer.fire_cooldown >= 1.45 and officer.fire_cooldown <= 1.70)
	officer.position = scene.player.position + Vector2(100.0, 0.0)
	officer._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)

	var soldier = PoliceScript.new()
	soldier.configure_rank("soldier")
	assert(soldier.contact_damage == 0)
	soldier.player = scene.player
	soldier.game = scene
	soldier.city_world = scene.city
	soldier.position = scene.player.position + Vector2(25.0, 0.0)
	soldier.alerted = true
	soldier.pursuing = true
	soldier.fire_cooldown = 10.0
	soldier.contact_timer = 0.0
	scene.add_child(soldier)
	scene.player.health = 5
	scene.player.invulnerability_timer = 0.0
	soldier._physics_process(0.01)
	assert(scene.player.health == 5, "A soldier should not damage beyond its sprite contact radius")
	soldier.position = scene.player.position + Vector2(17.0, 0.0)
	soldier.contact_timer = 0.0
	soldier._physics_process(0.01)
	assert(scene.player.health == 5, "A soldier should not damage the player by contact, even when sprites overlap")
	assert(is_zero_approx(soldier.contact_timer), "A soldier should not start a contact cooldown")

	var tank = PoliceScript.new()
	tank.configure_rank("tank")
	tank.player = scene.player
	tank.game = scene
	tank.city_world = scene.city
	tank.position = scene.player.position + Vector2(44.0, 0.0)
	tank.alerted = true
	tank.pursuing = true
	tank.fire_cooldown = 10.0
	tank.contact_timer = 0.0
	scene.add_child(tank)
	scene.player.health = 5
	scene.player.invulnerability_timer = 0.0
	tank._physics_process(0.01)
	assert(scene.player.health == 5, "A tank should not damage beyond its sprite contact radius")
	tank.position = scene.player.position + Vector2(43.0, 0.0)
	tank.contact_timer = 0.0
	tank._physics_process(0.01)
	assert(scene.player.health == 3, "A tank should deal its contact damage when its sprite overlaps the player")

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
	assert(scene.player.health == 3)

	scene.free()
	print("Godot contact damage tests passed")
	quit()
