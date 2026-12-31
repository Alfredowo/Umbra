extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 23999
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "exosuit").is_empty())
	scene.score = 24000
	scene.alerted = true
	scene.helicopter_spawn_count = 1
	scene.next_reinforcement_score = 24000
	var exosuit_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if MainScript.choose_reinforcement_rank(24000, probe.randf()) == "exosuit":
			exosuit_seed = seed
			break
	assert(exosuit_seed >= 0)
	scene.rng.seed = exosuit_seed
	assert(scene._try_call_reinforcement())
	var exosuits: Array = scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "exosuit")
	assert(exosuits.size() == 1)
	var exosuit = exosuits[0]
	assert(not scene.city.is_actor_position_blocked(exosuit.position, 0.0, 21.0, 21.0, 0.0, 0.0))
	assert(exosuit.rank_label == "Soldado exotraje")
	assert(exosuit.health == 22)
	assert(exosuit.movement_speed == 74.0)
	assert(exosuit.score_value == 9000)
	assert(exosuit.weapon_index == 8)
	assert(exosuit.vehicle_type == "exosuit")
	assert(exosuit.fire_rate == 1.25)
	assert(exosuit.shot_speed == 270.0)
	exosuit.position = Vector2(600, 200)
	exosuit.vehicle_angle = 0.0
	exosuit.alerted = true
	exosuit.pursuing = true
	exosuit.fire_cooldown = 0.0
	scene.player.position = Vector2(750, 200)
	var pressure: float = scene.get_enemy_difficulty_pressure()
	exosuit._physics_process(0.01)
	assert(scene.enemy_flames.size() == 1)
	var flame = scene.enemy_flames[0]
	assert(flame.source_actor == exosuit)
	assert(is_equal_approx(flame.life, 0.78))
	assert(exosuit.fire_cooldown >= 1.25 / pressure and exosuit.fire_cooldown <= 1.35 / pressure)
	var initial_angle: float = flame.angle
	scene.player.position = Vector2(600.0 + 100.0 * cos(0.4), 200.0 + 100.0 * sin(0.4))
	flame._process(0.1)
	assert(is_equal_approx(flame.angle, initial_angle + 0.16))
	assert(is_equal_approx(flame.active_range, 130.0 * 0.1 / 0.15))
	assert(is_equal_approx(flame.visual_range, 112.0 * 0.1 / 0.15), "El fuego del exotraje debe crecer gradualmente")
	assert(scene.player.health == 5)
	flame._process(0.05)
	assert(is_equal_approx(flame.active_range, 130.0))
	assert(is_equal_approx(flame.visual_range, 112.0))
	assert(scene.player.health == 4)
	flame._process(0.1)
	assert(scene.player.health == 4)
	assert(scene.enemy_flames.size() == 1)
	flame._process(0.53)
	assert(scene.enemy_flames.is_empty())
	scene.player.invulnerability_timer = 0.0
	exosuit.position = scene.player.position + Vector2.RIGHT * 30.0
	exosuit.fire_cooldown = 0.0
	exosuit._physics_process(0.01)
	assert(scene.player.health == 2)
	exosuit.health = 1
	scene.next_reinforcement_score = 100000
	scene._apply_attack_damage(exosuit, 1)
	assert(scene.score == 33000)
	assert(scene.pickups.size() >= 1)
	assert(scene.pickups[0].weapon_index == 8 and scene.pickups[0].amount == 50)
	scene.free()
	print("Godot exosuit tests passed")
	quit()
