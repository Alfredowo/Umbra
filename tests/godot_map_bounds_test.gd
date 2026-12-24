extends SceneTree

const CityScript := preload("res://scripts/city_world.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const PoliceScript := preload("res://scripts/police.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var map := CityScript.MAP_SIZE
	var foot := CityScript.PLAYER_FOOT_OFFSET
	var radius := CityScript.PLAYER_COLLISION_RADIUS
	var mid_x := map.x * 0.5 + 66.0
	# El borde se mide con los pies (círculo de 5 unidades, 12 por debajo del centro), no con el centro del sprite.
	assert(CityScript.pedestrian_inside_map(Vector2(mid_x, map.y - foot - radius)))
	assert(not CityScript.pedestrian_inside_map(Vector2(mid_x, map.y - foot - radius + 0.5)), "Los pies no pueden pasar del borde inferior")
	assert(not CityScript.pedestrian_inside_map(Vector2(mid_x, map.y)), "El centro en el borde inferior deja los pies fuera del mapa")
	assert(CityScript.pedestrian_inside_map(Vector2(mid_x, radius - foot)))
	assert(not CityScript.pedestrian_inside_map(Vector2(mid_x, radius - foot - 0.5)))
	assert(CityScript.pedestrian_inside_map(Vector2(radius, 1000.0)))
	assert(not CityScript.pedestrian_inside_map(Vector2(radius - 0.5, 1000.0)))
	assert(CityScript.pedestrian_inside_map(Vector2(map.x - radius, 1000.0)))
	assert(not CityScript.pedestrian_inside_map(Vector2(map.x - radius + 0.5, 1000.0)))
	var city = CityScript.new()
	root.add_child(city)
	await process_frame
	var bottom_edge := Vector2(mid_x, map.y - 10.0)
	assert(city.is_position_blocked(bottom_edge), "El jugador no debe poder pisar la franja inferior")
	assert(city.is_pedestrian_position_blocked(bottom_edge), "Los peatones no deben poder pisar la franja inferior")
	assert(not city.is_position_blocked(Vector2(mid_x, map.y - foot - radius - 1.0)))
	assert(city.is_position_blocked(Vector2(mid_x, radius - foot - 1.0)))
	assert(city.is_position_blocked(Vector2(radius - 1.0, 1000.0)))
	assert(city.is_position_blocked(Vector2(map.x - radius + 1.0, 1000.0)))
	var kid = KidScript.new()
	kid.city_world = city
	assert(kid._blocked(bottom_edge))
	assert(not kid._direct_path_is_clear(Vector2(mid_x, map.y - 40.0), bottom_edge))
	var navigation: AStarGrid2D = kid._build_navigation()
	for x in navigation.region.size.x:
		for y in [0, 1, navigation.region.size.y - 2, navigation.region.size.y - 1]:
			var cell := Vector2i(x, y)
			assert(navigation.is_point_solid(cell) == kid._blocked(navigation.get_point_position(cell)), "La cuadrícula de niños no coincide en %s" % cell)
	for y in navigation.region.size.y:
		for x in [0, 1, navigation.region.size.x - 2, navigation.region.size.x - 1]:
			var cell := Vector2i(x, y)
			assert(navigation.is_point_solid(cell) == kid._blocked(navigation.get_point_position(cell)), "La cuadrícula de niños no coincide en %s" % cell)
	kid.free()
	var walking_police = PoliceScript.new()
	walking_police.city_world = city
	assert(walking_police._is_position_blocked(bottom_edge))
	walking_police.free()
	city.free()
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	# Un dash hacia cada borde se detiene antes de sacar los pies del mapa.
	for edge in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
		var start := Vector2(mid_x, map.y * 0.5)
		if edge == Vector2.DOWN:
			start = Vector2(mid_x, map.y - 60.0)
		elif edge == Vector2.UP:
			start = Vector2(mid_x, 60.0)
		elif edge == Vector2.LEFT:
			start = Vector2(60.0, map.y * 0.5)
		else:
			start = Vector2(map.x - 60.0, map.y * 0.5)
		scene.player.position = start
		for _step in 40:
			scene.player.dash_direction = edge
			scene.player.dash_timer = 1.0
			scene.player._physics_process(0.05)
		var player_foot: Vector2 = scene.player.position + Vector2(0.0, foot)
		assert(player_foot.x >= radius - 0.01 and player_foot.x <= map.x - radius + 0.01, "El jugador salió por un lado: %s" % player_foot)
		assert(player_foot.y >= radius - 0.01 and player_foot.y <= map.y - radius + 0.01, "El jugador salió por arriba o abajo: %s" % player_foot)
	# Los actores aéreos e intangibles también se quedan dentro del mapa.
	for rank_id in ["helicopter", "ufo", "specter"]:
		var actor = PoliceScript.new()
		actor.city_world = scene.city
		actor.player = scene.player
		actor.game = scene
		actor.configure_rank(rank_id)
		scene.add_child(actor)
		scene.police.append(actor)
		for direction in [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT]:
			actor.global_position = Vector2(mid_x, map.y * 0.5) + direction * Vector2(map.x * 0.4, map.y * 0.4)
			for _step in 60:
				scene.move_enemy_with_collision(actor, direction * 60.0)
			var limit: float = actor.actor_radius
			assert(actor.global_position.x >= limit - 0.01 and actor.global_position.x <= map.x - limit + 0.01, "%s salió por un lado: %s" % [rank_id, actor.global_position])
			assert(actor.global_position.y >= limit - 0.01 and actor.global_position.y <= map.y - limit + 0.01, "%s salió por arriba o abajo: %s" % [rank_id, actor.global_position])
	scene.free()
	print("Godot map bounds tests passed")
	quit()
