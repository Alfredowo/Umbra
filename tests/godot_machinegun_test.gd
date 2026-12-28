extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	assert(MainScript.choose_patrol_rank(6999, 0.99) == "patrol")
	assert(MainScript.choose_patrol_rank(7000, 0.99) == "van")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 7000
	var van_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if MainScript.choose_patrol_rank(7000, probe.randf()) == "van":
			van_seed = seed
			break
	assert(van_seed >= 0)
	scene.rng.seed = van_seed
	assert(scene._spawn_city_patrol(0, 0))
	var van = scene.police.back()
	assert(van.rank_id == "van")
	assert(van.health == 11)
	assert(van.movement_speed == 108.0)
	assert(van.score_value == 2200)
	assert(van.weapon_index == 6)
	assert(van.vehicle_type == "van")
	van.position = Vector2(600, 200)
	van.pursuing = true
	van.alerted = true
	van.fire_cooldown = 0.0
	scene.player.position = Vector2(800, 200)
	var pressure: float = scene.get_enemy_difficulty_pressure()
	van._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)
	assert(is_equal_approx(scene.enemy_projectiles[0].velocity.length(), 370.0 * sqrt(pressure)))
	assert(scene.enemy_projectiles[0].damage == 1)
	assert(van.fire_cooldown >= 0.32 / pressure and van.fire_cooldown <= 0.57 / pressure)
	scene.enemy_projectiles.clear()
	scene.player.owns_weapons[6] = true
	scene.player.ammo[6] = 30
	assert(scene.player.select_weapon(6))
	assert(scene.player.current_weapon_name() == "AMETRALLADORA · 30")
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	scene._unhandled_input(press)
	assert(scene.player.ammo[6] == 29)
	assert(scene.projectiles.size() == 1)
	assert(is_equal_approx(scene.projectiles[0].velocity.length(), 610.0))
	assert(scene.projectiles[0].damage == 2)
	assert(scene.projectiles[0].max_range == -1.0)
	scene.player.attack_cooldown = 0.0
	scene._process(0.01)
	assert(scene.player.ammo[6] == 28)
	assert(scene.projectiles.size() == 2)
	var drop_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if probe.randf() < 0.385 and probe.randf() < 0.485:
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	scene.next_reinforcement_score = 100000
	van.health = 1
	scene._apply_attack_damage(van, 1)
	assert(scene.score == 9200)
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.weapon_index == 6 and pickup.amount == 30))
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.weapon_index == 6 and pickup.is_ammo and pickup.amount == 30))
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	scene._unhandled_input(release)
	scene.player.attack_cooldown = 0.0
	scene._process(0.01)
	assert(scene.player.ammo[6] == 28)
	assert(scene.projectiles.size() == 2)
	scene.free()
	print("Godot machine-gun and van tests passed")
	quit()
