extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const AudioManagerScript := preload("res://scripts/audio_manager.gd")
const PoliceScript := preload("res://scripts/police.gd")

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
	assert(helicopter.fire_rate == 0.18)
	assert(helicopter.shot_speed == 410.0)
	assert(PoliceScript.HELICOPTER_STOP_DISTANCE == 120.0)
	assert(PoliceScript.HELICOPTER_BODY_FRAME == Vector2i(1, 0))
	helicopter.position = Vector2(600, 200)
	scene.player.position = Vector2(750, 200)
	helicopter.fire_cooldown = 10.0
	helicopter._physics_process(0.01)
	assert(helicopter.position.x > 600.0, "El helicóptero debe acercarse cuando está a 150 unidades")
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
	assert(scene.enemy_projectiles.size() == 1, "El helicóptero debe hacer tres disparos normales antes del cohete")
	scene.enemy_projectiles.clear()
	helicopter.fire_cooldown = 0.0
	helicopter._physics_process(0.01)
	assert(scene.enemy_projectiles.is_empty())
	assert(is_equal_approx(helicopter.rocket_windup, 1.2))
	assert(helicopter.rocket_target_position == scene.player.position)
	var windup_position: Vector2 = helicopter.global_position
	var windup_angle: float = helicopter.vehicle_angle
	scene.player.position = Vector2(600, 500)
	helicopter._physics_process(0.1)
	assert(helicopter.global_position.is_equal_approx(windup_position), "El helicóptero debe quedarse quieto mientras apunta el cohete")
	assert(is_equal_approx(helicopter.vehicle_angle, windup_angle), "El helicóptero no debe girar mientras apunta el cohete")
	assert(helicopter.rocket_warning_size(PI * 25.0) > helicopter.rocket_warning_size(PI * 75.0))
	assert(helicopter.rocket_warning_size(PI * 25.0) == 50.0)
	var audio_manager = AudioManagerScript.new()
	var lock_sound := audio_manager._build_helicopter_lock_sound()
	assert(lock_sound.get_length() > 0.32 and lock_sound.get_length() < 0.34)
	audio_manager.free()
	scene.player.position = Vector2(1000, 500)
	helicopter._physics_process(1.2)
	assert(scene.enemy_projectiles.size() == 1)
	assert(is_zero_approx(helicopter.rocket_windup))
	var launch_position: Vector2 = helicopter.global_position
	var rocket_spawn_position := launch_position
	var launch_fire_cooldown: float = helicopter.fire_cooldown
	helicopter._physics_process(0.01)
	assert(helicopter.global_position.distance_to(launch_position) > 0.0, "El helicóptero debe volver a moverse después del lanzamiento")
	var rocket = scene.enemy_projectiles[0]
	assert(rocket.rocket)
	assert(rocket.damage == 2)
	assert(rocket.explosion_radius == 58.0)
	assert(not rocket.collides_with_buildings)
	assert(is_equal_approx(rocket.velocity.length(), 330.0))
	assert(is_equal_approx(rocket.max_range, rocket_spawn_position.distance_to(Vector2(1000, 200))))
	assert(launch_fire_cooldown >= 0.62 + helicopter.fire_rate / pressure)
	assert(launch_fire_cooldown <= 0.62 + (helicopter.fire_rate + 0.25) / pressure)
	assert(is_equal_approx(helicopter.fire_cooldown, launch_fire_cooldown - 0.01), "La espera de disparo debe avanzar durante el siguiente paso de física")
	scene.player.owns_weapons[6] = true
	scene.next_reinforcement_score = 100000
	helicopter.health = 1
	scene._apply_attack_damage(helicopter, 1)
	assert(scene.score == 23000)
	scene.free()
	print("Godot helicopter tests passed")
	quit()
