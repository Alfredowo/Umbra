extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const PoliceScript := preload("res://scripts/police.gd")
const PlayerScript := preload("res://scripts/player.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var player = scene.player
	assert(is_equal_approx(MainScript.HIT_EDGE_FLASH_DURATION, 0.24))
	assert(is_equal_approx(MainScript.HIT_HUD_FEEDBACK_DURATION, 0.42))
	assert(is_equal_approx(MainScript.HIT_CAMERA_SHAKE_DURATION, 0.18))
	assert(MainScript.hit_feedback_pulse(0.2, MainScript.HIT_HUD_FEEDBACK_DURATION) > 0.0)
	assert(is_equal_approx(MainScript.hit_feedback_pulse(0.2, MainScript.HIT_HUD_FEEDBACK_DURATION, true), MainScript.hit_feedback_pulse(0.2, MainScript.HIT_HUD_FEEDBACK_DURATION, false) * 0.45))
	assert(is_zero_approx(MainScript.hit_feedback_pulse(0.0, MainScript.HIT_HUD_FEEDBACK_DURATION)))
	assert(MainScript.hit_camera_shake_offset(0.0, false) != Vector2.ZERO)
	assert(MainScript.hit_camera_shake_offset(0.0, true) == Vector2.ZERO)
	scene.on_player_hit()
	assert(scene.hit_edge_flash.visible)
	assert(scene.hit_hud_feedback_timer > 0.0)
	scene._update_hit_feedback(0.03)
	assert((scene.hit_edge_flash.material as ShaderMaterial).get_shader_parameter("strength") > 0.0)
	assert(player.get_node("Camera2D").offset != Vector2.ZERO)
	assert(scene.health_icons[0].modulate != Color("a64b50"))
	scene._update_hit_feedback(MainScript.HIT_CAMERA_SHAKE_DURATION)
	assert(player.get_node("Camera2D").offset == Vector2.ZERO)
	scene._update_hit_feedback(MainScript.HIT_EDGE_FLASH_DURATION)
	assert(not scene.hit_edge_flash.visible)
	scene._set_damage_feedback_level("off")
	assert(scene.damage_feedback_level == "off")
	player.health = 3
	player.invulnerability_timer = 0.0
	assert(player.take_hit(1))
	assert(is_equal_approx(player.invulnerability_timer, 1.1))
	assert(PlayerScript.is_hit_sprite_hidden(200))
	scene.on_player_hit()
	assert(not scene.hit_edge_flash.visible)
	assert(is_zero_approx(scene.hit_hud_feedback_timer))
	assert(player.get_node("Camera2D").offset == Vector2.ZERO)
	scene._set_damage_feedback_level("normal")
	assert(scene.damage_feedback_level == "normal")
	scene._set_damage_feedback_level("reduced")
	player.last_hit_absorbed = false
	scene.on_player_hit()
	scene._update_hit_feedback(0.0)
	assert(is_equal_approx((scene.hit_edge_flash.material as ShaderMaterial).get_shader_parameter("strength"), 0.45))
	assert(player.get_node("Camera2D").offset == Vector2.ZERO)
	scene._set_damage_feedback_level("normal")
	player.invulnerability_timer = 0.0
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(0), 0.10))
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(9), 0.25))
	assert(is_equal_approx(MainScript.get_vest_drop_chance(0), 0.1))
	assert(is_equal_approx(MainScript.get_vest_drop_chance(9), 0.3))
	assert(is_equal_approx(MainScript.get_vest_drop_chance(9, 1), 0.2))
	assert(is_equal_approx(MainScript.get_vest_drop_chance(9, 2), 0.1))
	assert(is_zero_approx(MainScript.get_vest_drop_chance(9, 3)), "Con el chaleco lleno no deben generarse más drops de chaleco")
	player.health = 3
	player.armor = 1
	player.invulnerability_timer = 0.0
	assert(player.take_hit(2))
	assert(player.health == 3)
	assert(player.armor == 0)
	assert(player.last_hit_absorbed)
	assert(is_equal_approx(player.invulnerability_timer, 1.1))
	player.invulnerability_timer = 0.0
	assert(player.take_hit(2))
	assert(player.health == 1)
	player.invulnerability_timer = 0.0
	assert(player.take_hit(1))
	assert(player.health == 0)
	assert(player.armor == 0)
	scene.on_player_hit()
	assert(scene.over)
	player.armor = 1
	player.heals = 1
	scene._reset_run()
	assert(player.armor == 0)
	assert(player.heals == 0)
	scene._start_game()
	player = scene.player
	player.health = 3
	scene._spawn_medkit_pickup(player.global_position)
	var medkit = scene.pickups.back()
	medkit._process(0.01)
	assert(player.heals == 1)
	assert(not scene.pickups.has(medkit))
	scene._spawn_vest_pickup(player.global_position)
	var vest = scene.pickups.back()
	vest._process(0.01)
	assert(player.armor == 3)
	assert(not scene.pickups.has(vest))
	player.health = 3
	player.invulnerability_timer = 0.0
	assert(player.take_hit(1))
	assert(player.last_hit_absorbed)
	scene.on_player_hit()
	scene._update_full_resource_feedback(0.0)
	assert(scene.armor_icons[0].visible)
	assert(scene.armor_icons[0].modulate != Color.WHITE)
	player.invulnerability_timer = 0.0
	player.armor = 0
	scene._update_hit_feedback(MainScript.HIT_HUD_FEEDBACK_DURATION)
	player.armor = 3
	scene._spawn_vest_pickup(player.global_position)
	var full_vest = scene.pickups.back()
	var armor_icon_position: Vector2 = scene.armor_icons[0].position
	var armor_icon_size: Vector2 = scene.armor_icons[0].size
	full_vest._process(0.01)
	assert(scene.pickups.has(full_vest))
	assert(full_vest.full_armor_feedback_sent)
	assert(scene.armor_feedback_timer > 0.0)
	scene._update_full_resource_feedback(0.2)
	assert(scene.armor_icons[0].modulate != Color.WHITE)
	assert(scene.armor_icons[0].position == armor_icon_position)
	assert(scene.armor_icons[0].size == armor_icon_size)
	scene._update_full_resource_feedback(1.0)
	assert(is_zero_approx(scene.armor_feedback_timer))
	assert(scene.armor_icons[0].modulate == Color.WHITE)
	full_vest.position += Vector2.RIGHT * 100.0
	full_vest._process(0.01)
	assert(not full_vest.full_armor_feedback_sent)
	full_vest.position = player.global_position
	full_vest._process(0.01)
	assert(full_vest.full_armor_feedback_sent)
	player.health = 3
	var heal_event := InputEventKey.new()
	heal_event.pressed = true
	heal_event.keycode = KEY_Q
	scene._unhandled_key_input(heal_event)
	assert(player.health == 5)
	assert(player.heals == 0)
	player.heals = 1
	scene._unhandled_key_input(heal_event)
	assert(player.health == 5)
	assert(player.heals == 1)
	assert(scene.armor_icons.size() == 3)
	player.armor = 0
	var drop_seed := _seed_for_medkit_and_vest()
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	var officer = PoliceScript.new()
	officer.city_world = scene.city
	officer.player = player
	officer.game = scene
	officer.configure_rank("officer")
	officer.weapon_index = -1
	officer.score_value = 0
	scene.add_child(officer)
	scene.police.append(officer)
	scene._apply_attack_damage(officer, officer.health)
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "medkit"))
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "vest"))
	scene.free()
	print("Godot vitals tests passed")
	quit()

func _seed_for_medkit_and_vest() -> int:
	for seed_value in 10000:
		var sample_rng := RandomNumberGenerator.new()
		sample_rng.seed = seed_value
		if sample_rng.randf() < 0.32 and sample_rng.randf() < 0.18 and sample_rng.randf() < 0.1:
			return seed_value
	return -1
