extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	assert(MainScript.choose_patrol_rank(10999, 0.99) == "van")
	assert(MainScript.choose_patrol_rank(11000, 0.99) == "tank")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 11000
	var tank_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if MainScript.choose_patrol_rank(11000, probe.randf()) == "tank":
			tank_seed = seed
			break
	assert(tank_seed >= 0)
	scene.rng.seed = tank_seed
	assert(scene._spawn_city_patrol(0, 0))
	var tank = scene.police.back()
	assert(tank.rank_id == "tank")
	assert(tank.rank_label == "Tanque")
	assert(tank.health == 18)
	assert(tank.movement_speed == 82.0)
	assert(tank.score_value == 4200)
	assert(tank.weapon_index == 4)
	assert(tank.vehicle_type == "tank")
	assert(tank.actor_radius == 32.0)
	assert(tank.collision_radius == 27.0)
	assert(tank.contact_damage == 2)
	tank.position = Vector2(600, 200)
	tank.alerted = true
	tank.pursuing = true
	tank.fire_cooldown = 0.0
	scene.player.position = Vector2(800, 200)
	var pressure: float = scene.get_enemy_difficulty_pressure()
	tank._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)
	var rocket = scene.enemy_projectiles[0]
	assert(rocket.rocket)
	assert(rocket.collides_with_buildings)
	assert(is_equal_approx(rocket.velocity.length(), 370.0 * sqrt(pressure)))
	assert(rocket.damage == 2)
	assert(rocket.explosion_radius == 58.0)
	assert(rocket.max_range == 520.0)
	assert(tank.fire_cooldown >= 1.65 / pressure and tank.fire_cooldown <= 1.90 / pressure)
	var house: Rect2 = scene.city.buildings[0]["rect"]
	rocket.position = Vector2(house.position.x - 20.0, house.position.y + 80.0)
	rocket.velocity = Vector2.RIGHT * 370.0
	rocket.distance_travelled = 0.0
	rocket._physics_process(0.5)
	assert(scene.enemy_projectiles.is_empty())
	assert(scene.player.health == 5)
	assert(scene.explosions.size() == 1)
	scene.player.owns_weapons[4] = true
	var drop_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		var weapon_roll := probe.randf()
		var ammo_roll := probe.randf()
		probe.randf() # Seleccionar el arma cuya munición cae
		probe.randf() # Botiquín
		probe.randf() # Chaleco
		var candy_roll := probe.randf()
		if weapon_roll < MainScript.weapon_drop_chance(4, 0) and ammo_roll < 0.54 and candy_roll < MainScript.get_vehicle_candy_drop_chance(4):
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	scene.next_reinforcement_score = 100000
	tank.health = 1
	scene._apply_attack_damage(tank, 1)
	assert(scene.score == 15200)
	assert(scene.pickups[0].weapon_index == 4 and scene.pickups[0].amount == 3)
	assert(scene.pickups[1].weapon_index == 4 and scene.pickups[1].is_ammo and scene.pickups[1].amount == 3)
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "candy"))
	scene.free()
	print("Godot tank tests passed")
	quit()
