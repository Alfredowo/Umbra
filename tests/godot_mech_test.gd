extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const CityWorld := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.score = 34999
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "mech").is_empty())
	scene.helicopter_spawn_count = 1
	scene.score = 35000
	scene.alerted = true
	scene.next_reinforcement_score = 35000
	assert(scene._try_call_reinforcement())
	var mechs: Array = scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "mech")
	assert(mechs.size() == 1)
	var mech = mechs[0]
	assert(mech.rank_label == "Robot")
	assert(mech.health == 34)
	assert(mech.movement_speed == 62.0)
	assert(mech.score_value == 14000)
	assert(mech.contact_damage == 2)
	assert(mech.vehicle_type == "mech")
	assert(mech.weapon_range == 900.0)
	assert(mech.fire_rate == 2.1)
	assert(mech.shot_speed == 780.0)
	mech.position = Vector2(600, 200)
	mech.alerted = true
	mech.pursuing = true
	mech.fire_cooldown = 0.0
	scene.player.position = Vector2(800, 200)
	var pressure: float = scene.get_enemy_difficulty_pressure()
	mech._physics_process(0.01)
	assert(is_equal_approx(mech.laser_windup, 0.9))
	assert(mech.laser_target_position.distance_to(scene.player.position) == 0.0)
	scene.player.position = Vector2(800, 500)
	mech._physics_process(0.4)
	assert(is_equal_approx(mech.laser_windup, 0.5))
	assert(is_equal_approx(mech.laser_target_position.distance_to(Vector2(800, 200)), 104.0))
	scene.player.position = Vector2(800, 300)
	mech._physics_process(0.3)
	assert(is_equal_approx(mech.laser_windup, 0.2))
	var locked_target: Vector2 = mech.laser_target_position
	scene.player.position = Vector2(700, 300)
	mech._physics_process(0.2)
	assert(mech.laser_windup <= 0.0)
	assert(scene.enemy_lasers.size() == 1)
	var laser = scene.enemy_lasers[0]
	var expected_direction: Vector2 = (locked_target - mech.global_position).normalized()
	assert(laser.source_actor == mech)
	assert(laser.damage == 2)
	assert(laser.always_front, "El rayo del robot debe dibujarse por encima de las casas")
	assert(laser.direction.is_equal_approx(expected_direction))
	assert(is_equal_approx(laser.remaining_time, 0.9))
	scene.player.position = mech.global_position + expected_direction * 100.0
	laser._process(0.01)
	assert(laser.visible_length >= 100.0)
	assert(scene.player.health == 3)
	var house: Rect2 = scene.city.buildings[0]["rect"]
	mech.global_position = Vector2(house.position.x - 40.0, house.position.y + 10.0)
	scene.player.global_position = Vector2(house.end.x + 50.0, house.position.y + 10.0)
	scene.player.health = 5
	scene.player.energy = 0.0
	scene.player.armor = 0
	scene.player.invulnerability_timer = 0.0
	laser.direction = Vector2.RIGHT
	laser.visible_length = 0.0
	laser._process(0.35)
	assert(laser.beam_length >= scene.player.global_position.x - laser.global_position.x, "El rayo del robot debe atravesar casas")
	assert(scene.player.health == 3, "El rayo del robot debe alcanzar al jugador detrás de una casa")
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(laser.z_index == 4096, "El rayo del robot debe permanecer por encima de los tejados")
	laser._process(0.89)
	assert(scene.enemy_lasers.is_empty())
	assert(is_equal_approx(mech.fire_cooldown, 2.1 / pressure))
	mech.health = 1
	scene.next_reinforcement_score = 100000
	scene._apply_attack_damage(mech, 1)
	assert(scene.score == 49000)
	assert(scene.pickups[0].weapon_index == 7 and scene.pickups[0].amount == 25)
	scene.free()
	print("Godot mech tests passed")
	quit()
