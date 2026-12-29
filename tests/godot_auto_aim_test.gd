extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	assert(MainScript.is_in_auto_aim_view(Vector2(10.0, -20.0), Vector2.ZERO, Vector2(100.0, 80.0)))
	assert(not MainScript.is_in_auto_aim_view(Vector2(51.0, 0.0), Vector2.ZERO, Vector2(100.0, 80.0)))
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene._set_graphics_setting("resolution_scale", 1.0)
	scene._start_game()
	var player = scene.player
	player.auto_aim_active = true
	assert(is_equal_approx(player.current_walk_speed(), 243.0 * 0.85))
	assert(is_equal_approx(player.current_dash_speed(), 690.0 * 0.85))
	player.boost_timer = 14.0
	assert(is_equal_approx(player.current_walk_speed(), 243.0 * 1.25 * 0.85))
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_RIGHT
	press.pressed = true
	scene._unhandled_input(press)
	assert(scene.auto_aim_active)
	scene.police.clear()
	scene.kids.clear()
	var near = PoliceScript.new()
	near.city_world = scene.city
	near.player = player
	near.game = scene
	near.configure_rank("officer")
	near.position = player.position + Vector2(40.0, 0.0)
	scene.add_child(near)
	scene.police.append(near)
	var far = PoliceScript.new()
	far.city_world = scene.city
	far.player = player
	far.game = scene
	far.configure_rank("officer")
	far.position = player.position + Vector2(130.0, 0.0)
	scene.add_child(far)
	scene.police.append(far)
	scene._update_auto_aim()
	assert(scene.auto_aim_target == near)
	assert(player.aim_direction.dot(Vector2.RIGHT) > 0.99)
	scene._sync_aim_cursor()
	var expected_cursor_position: Vector2 = scene.get_viewport().get_canvas_transform() * near.global_position - scene.aim_cursor.size / 2.0
	assert(scene.aim_cursor.position.is_equal_approx(expected_cursor_position), "The aim cursor should follow the auto-aim target")
	var specter := PoliceScript.new()
	specter.city_world = scene.city
	specter.player = player
	specter.game = scene
	specter.configure_rank("specter")
	specter.emerging = 0.0
	specter.position = player.position + Vector2(30.0, 0.0)
	scene.add_child(specter)
	scene.police.append(specter)
	scene._update_auto_aim()
	assert(scene.auto_aim_target == specter, "Auto-aim should track the closest specter")
	assert(specter.health == 1, "Tracking a specter must not damage it")
	scene.police.erase(specter)
	specter.queue_free()
	scene._update_auto_aim()
	scene._set_graphics_setting("resolution_scale", 0.75)
	scene._sync_aim_cursor()
	var scaled_expected_cursor_position: Vector2 = scene.get_viewport().get_canvas_transform() * near.global_position - scene.aim_cursor.size * 0.75 / 2.0
	assert(scene.aim_cursor.scale.is_equal_approx(Vector2.ONE * 0.75))
	assert(scene.aim_cursor.position.is_equal_approx(scaled_expected_cursor_position))
	scene._set_graphics_setting("resolution_scale", 1.0)
	var near_health: int = near.health
	var attack := InputEventMouseButton.new()
	attack.button_index = MOUSE_BUTTON_LEFT
	attack.pressed = true
	scene._unhandled_input(attack)
	assert(near.health < near_health)
	near.health = 0
	scene._update_auto_aim()
	assert(scene.auto_aim_target == far)
	far.health = 0
	scene._update_auto_aim()
	assert(scene.auto_aim_target == null)
	press.pressed = false
	scene._unhandled_input(press)
	assert(not scene.auto_aim_active)
	press.pressed = true
	scene._unhandled_input(press)
	scene._set_paused(true)
	assert(not scene.auto_aim_active)
	assert(not player.auto_aim_active)
	scene._set_paused(false)
	scene.free()
	print("Godot auto-aim tests passed")
	quit()
