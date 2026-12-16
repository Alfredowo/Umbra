extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")
const CityWorld := preload("res://scripts/city_world.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game(true)
	var ground_origin := _find_clear_ground_position(scene)
	assert(ground_origin != Vector2.INF)

	var ground_a = _spawn_enemy(scene, "officer", ground_origin)
	var ground_b = _spawn_enemy(scene, "officer", ground_origin + Vector2(40.0, 0.0))
	var ground_position_before: Vector2 = ground_b.global_position
	ground_b._move_actor(Vector2.LEFT * 20.0)
	assert(ground_b.global_position != ground_position_before)
	assert(ground_a.global_position.distance_to(ground_b.global_position) >= ground_a.actor_radius + ground_b.actor_radius)

	var kid = KidScript.new()
	kid.city_world = scene.city
	kid.game = scene
	kid.position = ground_origin + Vector2(800.0, 0.0)
	kid.set_physics_process(false)
	scene.add_child(kid)
	scene.kids.append(kid)
	var specter = _spawn_enemy(scene, "specter", kid.global_position + Vector2(40.0, 0.0))
	assert(specter.intangible)
	assert(not scene.enemy_actors_are_crowded(specter))
	assert(not scene._enemy_position_is_blocked(specter, ground_origin))
	var specter_position_before: Vector2 = specter.global_position
	specter._move_actor(Vector2.LEFT * 80.0)
	assert(specter.global_position == specter_position_before + Vector2.LEFT * 80.0)

	var air_origin := Vector2(2200.0, 2200.0)
	var air_a = _spawn_enemy(scene, "helicopter", air_origin)
	var air_b = _spawn_enemy(scene, "ufo", air_origin + Vector2(50.0, 0.0))
	air_b.dashing = true
	air_b.dash_timer = 0.5
	air_b.dash_target_position = air_b.global_position + Vector2.RIGHT * 300.0
	air_b._process_ufo_movement(0.05)
	assert(air_a.global_position.distance_to(air_b.global_position) >= air_a.actor_radius + air_b.actor_radius)

	var cross_group_position := ground_origin + Vector2(1200.0, 0.0)
	var ground = _spawn_enemy(scene, "soldier", cross_group_position)
	var air = _spawn_enemy(scene, "helicopter", cross_group_position)
	assert(not scene.enemy_actors_are_crowded(ground))
	var cross_group_position_before: Vector2 = air.global_position
	air._move_actor(Vector2.RIGHT * 20.0)
	assert(air.global_position == cross_group_position_before + Vector2.RIGHT * 20.0)

	scene.free()
	print("Godot enemy collision tests passed")
	quit()

func _find_clear_ground_position(scene: Node) -> Vector2:
	for y in range(120, int(CityWorld.MAP_SIZE.y) - 120, 80):
		for x in range(120, int(CityWorld.MAP_SIZE.x) - 120, 80):
			var candidate := Vector2(x, y)
			if not scene.city.is_pedestrian_position_blocked(candidate, 80.0, 12.0):
				return candidate
	return Vector2.INF

func _spawn_enemy(scene: Node, rank_id: String, at_position: Vector2) -> Node2D:
	var enemy = PoliceScript.new()
	enemy.game = scene
	enemy.city_world = scene.city
	enemy.player = scene.player
	enemy.configure_rank(rank_id)
	enemy.position = at_position
	scene.add_child(enemy)
	scene.police.append(enemy)
	return enemy
