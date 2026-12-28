extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const AudioManagerScript := preload("res://scripts/audio_manager.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 15999
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "helicopter").is_empty())
	scene.score = 16000
	scene.alerted = true
	scene.next_reinforcement_score = 16000
	assert(scene._try_call_reinforcement())
	var helicopters: Array = scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "helicopter")
	assert(helicopters.size() == 1)
	assert(scene.helicopter_spawn_count == 1)
	var helicopter = helicopters[0]
	assert(helicopter.rank_label == "Helicóptero")
	assert(helicopter.health == 16)
	assert(helicopter.movement_speed == 96.0)
	assert(helicopter.score_value == 7000)
	assert(helicopter.weapon_index == 6)
	assert(helicopter.airborne)
	assert(helicopter.vehicle_type == "helicopter")
	assert(helicopter.fire_rate == 0.24)
	assert(helicopter.shot_speed == 410.0)
	helicopter.position = Vector2(600, 200)
	var pressure: float = MainScript.enemy_difficulty_pressure(scene.game_elapsed, scene.score, scene.test_mode)
	helicopter.alerted = true
	helicopter.pursuing = true
	scene.player.position = Vector2(1000, 200)
	helicopter.fire_cooldown = 0.0
	helicopter._physics_process(0.01)
	assert(is_equal_approx(helicopter.position.x, 600.0 + 0.96 * pressure))
	assert(scene.enemy_projectiles.size() == 1)
	var first_burst = scene.enemy_projectiles[0]
	assert(first_burst.machine)
	assert(is_equal_approx(first_burst.velocity.length(), 410.0 * sqrt(pressure)))
	assert(first_burst.damage == 1)
	assert(first_burst.max_range == -1.0)
	assert(not first_burst.collides_with_buildings)
	scene.enemy_projectiles.clear()
	helicopter.fire_cooldown = 0.0
	helicopter._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)
	scene.enemy_projectiles.clear()
	helicopter.fire_cooldown = 0.0
	helicopter._physics_process(0.01)
	assert(scene.enemy_projectiles.is_empty())
	assert(is_equal_approx(helicopter.rocket_windup, 1.2))
	assert(helicopter.rocket_target_position == scene.player.position)
	assert(helicopter.rocket_warning_size(PI * 25.0) > helicopter.rocket_warning_size(PI * 75.0))
	assert(helicopter.rocket_warning_size(PI * 25.0) == 50.0)
	var audio_manager = AudioManagerScript.new()
	var lock_sound := audio_manager._build_helicopter_lock_sound()
	assert(lock_sound.get_length() > 0.32 and lock_sound.get_length() < 0.34)
	audio_manager.free()
	scene.player.position = Vector2(1000, 500)
	helicopter._physics_process(1.2)
	assert(scene.enemy_projectiles.size() == 1)
	var rocket = scene.enemy_projectiles[0]
	assert(rocket.rocket)
	assert(rocket.damage == 2)
	assert(rocket.explosion_radius == 58.0)
	assert(not rocket.collides_with_buildings)
	assert(is_equal_approx(rocket.velocity.length(), 330.0))
	assert(is_equal_approx(rocket.max_range, helicopter.global_position.distance_to(Vector2(1000, 200))))
	assert(helicopter.fire_cooldown >= 0.72 + helicopter.fire_rate / pressure)
	assert(helicopter.fire_cooldown <= 0.72 + (helicopter.fire_rate + 0.25) / pressure)
	scene.player.owns_weapons[6] = true
	var drop_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if probe.randf() < 0.455 and probe.randf() < 0.595:
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	scene.next_reinforcement_score = 100000
	helicopter.health = 1
	scene._apply_attack_damage(helicopter, 1)
	assert(scene.score == 23000)
	assert(scene.pickups.size() >= 3 and scene.pickups.size() <= 4)
	assert(scene.pickups[0].weapon_index == 6 and scene.pickups[0].amount == 30)
	assert(scene.pickups[1].weapon_index == 6 and scene.pickups[1].is_ammo and scene.pickups[1].amount == 30)
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "candy"))
	scene.free()
	print("Godot helicopter tests passed")
	quit()
