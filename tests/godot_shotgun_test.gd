extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	assert(MainScript.choose_patrol_rank(1499, 0.99) == "officer")
	assert(MainScript.choose_patrol_rank(1500, 0.0) == "officer")
	assert(MainScript.choose_patrol_rank(1500, 0.99) == "soldier")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 1500
	var soldier_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if MainScript.choose_patrol_rank(1500, probe.randf()) == "soldier":
			soldier_seed = seed
			break
	assert(soldier_seed >= 0)
	scene.rng.seed = soldier_seed
	assert(scene._spawn_city_patrol(0, 0))
	var soldier = scene.police.back()
	assert(soldier.rank_id == "soldier")
	assert(soldier.health == 6)
	assert(soldier.movement_speed == 74.0)
	assert(soldier.weapon_index == 3)
	assert(soldier.score_value == 600)
	soldier.position = Vector2(600, 200)
	soldier.patrol_target = soldier.position
	soldier.alerted = true
	soldier.pursuing = true
	soldier.fire_cooldown = 0.0
	scene.player.position = Vector2(780, 200)
	var pressure: float = scene.get_enemy_difficulty_pressure()
	soldier._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 5)
	for projectile in scene.enemy_projectiles:
		assert(is_equal_approx(projectile.velocity.length(), 300.0 * sqrt(pressure)))
		assert(projectile.damage == 1)
		assert(projectile.max_range == 195.0)
	assert(soldier.fire_cooldown >= 1.05 / pressure and soldier.fire_cooldown <= 1.30 / pressure)
	scene.enemy_projectiles.clear()
	scene.player.owns_weapons[3] = true
	scene.player.ammo[3] = 5
	scene.player.select_weapon(3)
	scene.player.aim_direction = Vector2.RIGHT
	scene._attack_with_fists()
	assert(scene.player.ammo[3] == 4)
	assert(scene.projectiles.size() == 5)
	for index in scene.projectiles.size():
		var projectile = scene.projectiles[index]
		assert(is_equal_approx(projectile.velocity.length(), 500.0))
		assert(projectile.damage == 1)
		assert(projectile.max_range == 195.0)
		assert(is_equal_approx(projectile.velocity.angle(), -0.28 + 0.14 * index))
	var range_test_projectile = scene.projectiles.back()
	range_test_projectile.position = Vector2(4800, 100)
	range_test_projectile.velocity = Vector2.RIGHT * 500.0
	range_test_projectile._physics_process(0.5)
	assert(not scene.projectiles.has(range_test_projectile))
	scene.player.owns_weapons[2] = false
	scene.player.owns_weapons[3] = false
	var drop_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if probe.randf() < 0.315 and probe.randf() < 0.375:
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	scene.next_reinforcement_score = 100000
	soldier.health = 1
	scene._apply_attack_damage(soldier, 1)
	assert(scene.score == 2100)
	assert(scene.kill_count == 1)
	assert(scene.pickups.size() == 2)
	assert(scene.pickups[0].weapon_index == 3 and not scene.pickups[0].is_ammo and scene.pickups[0].amount == 5)
	assert(scene.pickups[1].weapon_index == 3 and not scene.pickups[1].is_ammo and scene.pickups[1].amount == 5, "Sin armas elegibles, Soldado entrega otra escopeta en vez de munición")
	scene.free()
	print("Godot shotgun and soldier tests passed")
	quit()
