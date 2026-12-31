extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PickupScript := preload("res://scripts/weapon_pickup.gd")
const FlameScript := preload("res://scripts/player_flame.gd")
const LaserScript := preload("res://scripts/player_laser.gd")

func _initialize() -> void:
	# Daño por segundo contra un solo enemigo: fuego 20, ametralladora ~19 y láser 10.
	var machinegun_dps := 2.0 / 0.105
	var flame_dps := float(FlameScript.DAMAGE) / FlameScript.INTERVAL
	var laser_dps := float(LaserScript.DAMAGE) / LaserScript.DAMAGE_INTERVAL
	assert(flame_dps > machinegun_dps, "El lanzallamas debe superar a la ametralladora")
	assert(flame_dps < machinegun_dps * 1.25, "El lanzallamas no debe superarla por mucho")
	assert(LaserScript.DAMAGE == 2)
	assert(is_equal_approx(LaserScript.DAMAGE_INTERVAL, 0.2))
	assert(is_equal_approx(laser_dps, 10.0), "El láser debe hacer diez de daño por segundo")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	for pickup_data in [[7, 25], [8, 50]]:
		var pickup = PickupScript.new()
		pickup.configure(scene, pickup_data[0], false, pickup_data[1])
		pickup.position = scene.player.position
		scene.add_child(pickup)
		scene.pickups.append(pickup)
		pickup._process(0.01)
		assert(scene.player.owns_weapons[pickup_data[0]])
		assert(scene.player.ammo[pickup_data[0]] == pickup_data[1])
	var select_key := InputEventKey.new()
	select_key.pressed = true
	select_key.keycode = KEY_8
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 7)
	assert(scene.player.current_weapon_name() == "RAYO LÁSER · 25")
	scene.player.aim_direction = Vector2.RIGHT
	var laser_target = scene.police[0]
	laser_target.position = scene.player.position + Vector2.RIGHT * 100.0
	laser_target.health = 10
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	scene.attack_held = true
	scene._attack_with_fists()
	assert(scene.player.ammo[7] == 24)
	assert(scene.player_laser != null)
	scene.player_laser._process(0.35)
	assert(is_equal_approx(scene.player_laser.visible_length, scene.player_laser.beam_length))
	assert(laser_target.health == 8)
	assert(scene.player.ammo[7] == 23)
	scene.player_laser._process(0.21)
	assert(laser_target.health == 6)
	assert(scene.player.ammo[7] == 22)
	var house: Rect2 = scene.city.buildings[0]["rect"]
	laser_target.global_position = Vector2(house.end.x + 40.0, house.position.y + 10.0)
	laser_target.health = 10
	scene.player.global_position = Vector2(house.position.x - 40.0, house.position.y + 10.0)
	scene.player.aim_direction = Vector2.RIGHT
	scene.player_laser.target_cooldowns.clear()
	scene.player_laser._process(0.01)
	assert(scene.player_laser.beam_length >= laser_target.global_position.x - scene.player_laser.global_position.x, "El láser del jugador debe atravesar casas")
	assert(laser_target.health == 8, "El láser debe alcanzar objetivos detrás de una casa")
	var release := InputEventMouseButton.new()
	release.button_index = MOUSE_BUTTON_LEFT
	release.pressed = false
	scene._unhandled_input(release)
	assert(scene.player_laser == null)
	assert(scene.player.ammo[7] == 22)
	assert(is_zero_approx(scene.player.attack_cooldown))
	press.pressed = true
	scene._unhandled_input(press)
	assert(scene.player.ammo[7] == 21)
	assert(scene.player_laser != null)
	scene._set_paused(true)
	assert(scene.player_laser == null)
	assert(not scene.attack_held)
	scene._set_paused(false)
	select_key.keycode = KEY_9
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 8)
	assert(scene.player.current_weapon_name() == "LANZALLAMAS · 50")
	var flame_target = scene.police[1]
	scene.player.global_position = Vector2(50.0, 50.0)
	flame_target.position = scene.player.position + Vector2.RIGHT * 60.0
	flame_target.health = 10
	scene.player.attack_cooldown = 0.0
	press.pressed = true
	scene._unhandled_input(press)
	scene.player.aim_direction = Vector2.RIGHT
	assert(scene.player.ammo[8] == 49)
	assert(scene.player_flame != null)
	scene.player_flame._process(0.0)
	assert(is_equal_approx(scene.player_flame.active_range, 130.0), "La primera llamarada debe salir con alcance completo")
	assert(flame_target.health == 8, "El primer impacto de fuego debe ser instantáneo")
	scene.player_flame._process(0.12)
	assert(is_equal_approx(scene.player_flame.active_range, 130.0))
	assert(is_equal_approx(scene.player_flame.visual_range, 112.0))
	assert(flame_target.health == 6)
	var flame_house: Rect2 = scene.city.buildings[0]["rect"]
	flame_target.global_position = Vector2(flame_house.end.x + 40.0, flame_house.position.y + 10.0)
	flame_target.health = 10
	scene.player.global_position = Vector2(flame_house.position.x - 40.0, flame_house.position.y + 10.0)
	scene.player.aim_direction = Vector2.RIGHT
	scene.player_flame._process(0.0)
	assert(flame_target.health == 10)
	assert(scene.player.ammo[8] == 48)
	scene.player_flame._process(0.11)
	assert(flame_target.health == 10)
	assert(scene.player.ammo[8] == 47)
	scene._unhandled_input(release)
	assert(scene.player_flame == null)
	assert(scene.player.ammo[8] == 47)
	scene.player.ammo[8] = 0
	scene.player.energy = 100.0
	scene.player.attack_cooldown = 0.0
	flame_target.health = 10
	flame_target.position = scene.player.position + Vector2.RIGHT * 25.0
	scene._attack_with_fists()
	assert(flame_target.health == 9)
	assert(is_equal_approx(scene.player.energy, 92.0))
	scene.free()
	print("Godot sustained-weapon tests passed")
	quit()
