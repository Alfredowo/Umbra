extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PickupScript := preload("res://scripts/weapon_pickup.gd")
const ProjectileScript := preload("res://scripts/player_projectile.gd")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var indexed_kid: Node2D = scene.kids[0]
	var initial_bounds := Rect2(indexed_kid.position - Vector2.ONE * 4.0, Vector2.ONE * 8.0)
	assert(scene.actors_in_bounds(initial_bounds).has(indexed_kid))
	indexed_kid.position += Vector2(256.0, 0.0)
	assert(not scene.actors_in_bounds(initial_bounds).has(indexed_kid))
	var moved_bounds := Rect2(indexed_kid.position - Vector2.ONE * 4.0, Vector2.ONE * 8.0)
	assert(scene.actors_in_bounds(moved_bounds).has(indexed_kid))
	assert(not scene.player.select_weapon(2))
	var pickup = PickupScript.new()
	pickup.configure(scene, 2, false, 8)
	pickup.position = scene.player.position
	scene.add_child(pickup)
	scene.pickups.append(pickup)
	pickup._process(0.01)
	assert(scene.player.owns_weapons[2])
	assert(scene.player.ammo[2] == 8)
	var select_key := InputEventKey.new()
	select_key.pressed = true
	select_key.keycode = KEY_3
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 2)
	assert(scene.player.current_weapon_name() == "PISTOLA · 8")
	scene.player.aim_at(scene.player.position + Vector2.RIGHT * 500)
	var target = scene.police[0]
	target.position = scene.player.position + Vector2.RIGHT * 80
	target.health = 3
	scene._attack_with_fists()
	assert(scene.player.ammo[2] == 7)
	assert(is_equal_approx(scene.player.attack_cooldown, 0.52))
	assert(is_equal_approx(scene.player.energy, 100.0))
	assert(scene.projectiles.size() == 1)
	var projectile = scene.projectiles[0]
	projectile._physics_process(0.1)
	assert(target.health == 1)
	assert(scene.alerted)
	assert(scene.projectiles.is_empty())
	var cycle_input := InputEventMouseButton.new()
	cycle_input.pressed = true
	cycle_input.button_index = MOUSE_BUTTON_WHEEL_UP
	scene._unhandled_input(cycle_input)
	assert(scene.player.weapon_index == 0)
	cycle_input.button_index = MOUSE_BUTTON_WHEEL_DOWN
	scene._unhandled_input(cycle_input)
	assert(scene.player.weapon_index == 2)
	var wall_bounds: Rect2 = CityScript.building_collision_rect(scene.city.buildings[0]["rect"])
	var wall_start := Vector2(wall_bounds.position.x - 20.0, wall_bounds.get_center().y)
	var wall_finish := Vector2(wall_bounds.end.x + 20.0, wall_bounds.get_center().y)
	var wall_projectile = ProjectileScript.new()
	wall_projectile.configure(scene, Vector2.RIGHT * 580.0, 2)
	wall_projectile.position = wall_start
	scene.add_child(wall_projectile)
	scene.projectiles.append(wall_projectile)
	scene.resolve_projectile(wall_projectile, wall_start, wall_finish)
	assert(scene.projectiles.is_empty())
	var drop_seed := -1
	for seed in 1000:
		var probe_rng := RandomNumberGenerator.new()
		probe_rng.seed = seed
		if probe_rng.randf() < 0.28 and probe_rng.randf() < 0.32:
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	scene.player.ammo[2] = 0
	target.position = scene.player.position + Vector2(0, 30)
	target.health = 1
	scene.player.attack_cooldown = 0.0
	scene._attack_with_fists()
	assert(scene.pickups.size() == 2)
	assert(scene.pickups[0].weapon_index == 2 and not scene.pickups[0].is_ammo)
	assert(scene.pickups[1].weapon_index == 2 and scene.pickups[1].is_ammo)
	for weapon_pickup in scene.pickups.duplicate():
		weapon_pickup.position = scene.player.position
		weapon_pickup._process(0.01)
	assert(scene.pickups.is_empty())
	assert(scene.player.ammo[2] == 16)
	scene.player.ammo[2] = 0
	scene.player.energy = 100.0
	target = scene.police[0]
	target.position = scene.player.position + Vector2(0, 30)
	target.health = 3
	scene.player.attack_cooldown = 0.0
	scene._attack_with_fists()
	assert(target.health == 2)
	assert(scene.player.ammo[2] == 0)
	assert(is_equal_approx(scene.player.energy, 92.0))
	assert(scene.player.weapon_index == 2)
	scene._reset_run()
	assert(scene.projectiles.is_empty())
	assert(not scene.player.owns_weapons[2])
	assert(scene.player.ammo[2] == 0)
	scene.free()
	print("Godot pistol and projectile tests passed")
	quit()
