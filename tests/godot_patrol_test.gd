extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const CityWorld := preload("res://scripts/city_world.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	assert(MainScript.choose_patrol_rank(3999, 0.99) == "soldier")
	assert(MainScript.choose_patrol_rank(4000, 0.0) == "officer")
	assert(MainScript.choose_patrol_rank(4000, 0.99) == "patrol")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 4000
	var patrol_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if MainScript.choose_patrol_rank(4000, probe.randf()) == "patrol":
			patrol_seed = seed
			break
	assert(patrol_seed >= 0)
	scene.rng.seed = patrol_seed
	assert(scene._spawn_city_patrol(0, 0))
	var patrol = scene.police.back()
	assert(patrol.rank_id == "patrol")
	assert(patrol.health == 8)
	assert(patrol.movement_speed == 92.0)
	assert(patrol.score_value == 1300)
	assert(patrol.vehicle_type == "patrol")
	var building: Rect2 = scene.city.buildings[0]["rect"]
	var collision := CityWorld.building_collision_rect(building)
	assert(scene.city.is_actor_position_blocked(collision.get_center(), 0.0, patrol.collision_radius, patrol.collision_radius, 0.0, 0.0))
	patrol.position = Vector2(600, 200)
	patrol.alerted = true
	patrol.pursuing = true
	patrol.fire_cooldown = 0.0
	scene.player.position = Vector2(780, 200)
	var pressure: float = scene.get_enemy_difficulty_pressure()
	patrol._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)
	assert(is_equal_approx(scene.enemy_projectiles[0].velocity.length(), 300.0 * sqrt(pressure)))
	assert(scene.enemy_projectiles[0].max_range == -1.0)
	scene.enemy_projectiles.clear()
	var drop_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		var drops_weapon := probe.randf() < 0.35
		probe.randi_range(2, 3)
		if drops_weapon and probe.randf() < 0.43:
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	scene.next_reinforcement_score = 100000
	patrol.health = 1
	scene._apply_attack_damage(patrol, 1)
	assert(is_equal_approx(patrol.attack_push_velocity.length(), PoliceScript.ATTACK_PUSH_SPEED), "Vehicles should receive the same push strength as enemies on foot")
	assert(patrol.attack_death_push_timer > 0.0, "A defeated vehicle should remain briefly visible while being pushed")
	assert(scene.score == 5300)
	assert(scene.pickups.size() >= 2)
	assert(not scene.pickups[0].is_ammo and scene.pickups[0].weapon_index in [2, 3])
	assert(scene.pickups[0].amount == (5 if scene.pickups[0].weapon_index == 3 else 8))
	assert(not scene.pickups[1].is_ammo and scene.pickups[1].weapon_index in [2, 3], "Sin armas elegibles, el segundo drop también debe ser un arma")
	assert(scene.pickups[1].amount == (5 if scene.pickups[1].weapon_index == 3 else 8))
	var grenade_drop_found := false
	for seed in 1000:
		for pickup in scene.pickups:
			pickup.queue_free()
		scene.pickups.clear()
		scene.rng.seed = seed
		scene.next_reinforcement_score = 100000
		var vehicle = PoliceScript.new()
		vehicle.city_world = scene.city
		vehicle.player = scene.player
		vehicle.game = scene
		vehicle.configure_rank("patrol")
		vehicle.weapon_index = -1
		vehicle.score_value = 0
		vehicle.health = 1
		scene.add_child(vehicle)
		scene.police.append(vehicle)
		scene._apply_attack_damage(vehicle, 1)
		if scene.pickups.any(func(pickup: Node2D) -> bool: return not pickup.is_ammo and pickup.weapon_index == 5 and pickup.amount == 2):
			grenade_drop_found = true
			break
	assert(grenade_drop_found)
	scene.free()
	print("Godot patrol vehicle tests passed")
	quit()
