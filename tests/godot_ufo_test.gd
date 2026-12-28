extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const WaveScript := preload("res://scripts/ufo_wave.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.helicopter_spawn_count = 1
	scene.score = 49999
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").is_empty())
	scene.mech_spawn_count = 1
	scene.score = 50000
	scene.alerted = true
	scene.next_reinforcement_score = 50000
	assert(scene._try_call_reinforcement())
	var ufos: Array = scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo")
	assert(ufos.size() == 1)
	var ufo = ufos[0]
	assert(ufo.rank_label == "OVNI")
	assert(ufo.health == 30)
	assert(ufo.movement_speed == 250.0)
	assert(ufo.score_value == 20000)
	assert(ufo.airborne)
	assert(ufo.vehicle_type == "ufo")
	assert(ufo.fire_rate == 5.0)
	assert(ufo.shot_damage == 2)
	scene.player.position = scene.city.MAP_SIZE / 2.0
	ufo.position = scene.player.position + Vector2.LEFT * 300.0
	ufo.dashing = false
	ufo.dash_timer = 0.0
	ufo.fire_cooldown = 100.0
	ufo._physics_process(0.01)
	assert(ufo.dashing)
	assert(ufo.dash_target_position.distance_to(scene.player.position) >= 170.0)
	assert(ufo.dash_target_position.distance_to(scene.player.position) <= 410.0)
	ufo.position = scene.player.position + Vector2.LEFT * 300.0
	ufo.dashing = false
	ufo.dash_timer = 0.55
	ufo.fire_cooldown = 0.0
	ufo._physics_process(0.01)
	assert(is_equal_approx(ufo.ufo_windup, 0.62))
	assert(not ufo.dashing)
	ufo._physics_process(0.5)
	ufo._physics_process(0.12)
	assert(scene.enemy_waves.size() == 1)
	var enemy_wave = scene.enemy_waves[0]
	assert(enemy_wave.owner_type == "ufo")
	assert(enemy_wave.damage == 2)
	assert(enemy_wave.expansion_speed == 360.0)
	assert(enemy_wave.expansion_speed < 430.0 and enemy_wave.expansion_speed == scene.UfoWaveScript.UFO_WAVE_SPEED)
	var wave_origin: Vector2 = enemy_wave.global_position
	ufo.global_position += Vector2(120.0, 0.0)
	enemy_wave._process(0.3)
	assert(enemy_wave.global_position == wave_origin)
	assert(is_equal_approx(enemy_wave.radius, 108.0))
	scene.player.position = enemy_wave.global_position + Vector2.RIGHT * 100.0
	enemy_wave._process(0.3)
	assert(scene.player.health == 3)
	assert(enemy_wave.hit_player)
	assert(ufo.health == 30)
	scene.remove_enemy_wave(enemy_wave)
	var dodged_wave = WaveScript.new()
	dodged_wave.configure(scene, "ufo", scene.player.position - Vector2.RIGHT * 100.0, 2, 360.0)
	scene.add_child(dodged_wave)
	scene.enemy_waves.append(dodged_wave)
	scene.player.dash_timer = 0.1
	dodged_wave._process(0.25)
	assert(scene.player.health == 3)
	assert(dodged_wave.hit_player)
	scene.remove_enemy_wave(dodged_wave)
	scene.player.dash_timer = 0.0
	ufo.health = 1
	scene._apply_attack_damage(ufo, 1)
	assert(scene.score == 70000)
	assert(is_equal_approx(scene.ufo_respawn_timer, 25.0))
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").is_empty())
	var wave_pickups: Array = scene.pickups.filter(func(pickup: Node2D) -> bool: return pickup.is_wave_charge)
	assert(wave_pickups.size() == 1)
	var wave_pickup = wave_pickups[0]
	wave_pickup.position = scene.player.position
	wave_pickup._process(0.01)
	assert(scene.player.ufo_waves == 1)
	assert(not scene.pickups.has(wave_pickup))
	var nearby_enemy = scene.police[0]
	nearby_enemy.position = scene.player.position + Vector2.RIGHT * 100.0
	nearby_enemy.health = 3
	var wave_key := InputEventKey.new()
	wave_key.pressed = true
	wave_key.keycode = KEY_R
	scene._unhandled_key_input(wave_key)
	assert(scene.player.ufo_waves == 0)
	assert(scene.enemy_waves.size() == 1)
	var player_wave = scene.enemy_waves[0]
	assert(player_wave.owner_type == "player")
	assert(player_wave.damage == 3)
	assert(player_wave.expansion_speed == 620.0)
	player_wave._process(0.2)
	assert(nearby_enemy.health == 0)
	scene._update_world_population(24.9)
	assert(scene.ufo_respawn_timer > 0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").is_empty())
	scene._update_world_population(0.11)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").is_empty())
	scene.score = 70500
	scene.next_reinforcement_score = 70500
	assert(scene._try_call_reinforcement())
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").size() == 1)
	scene.free()
	print("Godot UFO tests passed")
	quit()
