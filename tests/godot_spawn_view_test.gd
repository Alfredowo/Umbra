extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const CityWorld := preload("res://scripts/city_world.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	assert(MainScript.position_is_inside_view(Vector2(100, 100), Rect2(Vector2.ZERO, Vector2(200, 200)), 0.0))
	assert(not MainScript.position_is_inside_view(Vector2(201, 100), Rect2(Vector2.ZERO, Vector2(200, 200)), 0.0))
	assert(MainScript.position_is_inside_view(Vector2(210, 100), Rect2(Vector2.ZERO, Vector2(200, 200)), 24.0), "El margen amplía la zona protegida")
	assert(not MainScript.position_is_inside_view(Vector2(230, 100), Rect2(Vector2.ZERO, Vector2(200, 200)), 24.0))
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.rng.seed = 7
	var camera: Camera2D = scene.player.get_node("Camera2D")
	# Con una vista muy amplia, todo el bloque donde está el jugador queda a la vista: ninguna patrulla puede aparecer ahí.
	camera.zoom = Vector2(0.5, 0.5)
	camera.reset_smoothing()
	await process_frame
	var view: Rect2 = scene.camera_view_rect()
	assert(view.has_point(scene.player.global_position))
	var player_column := floori(scene.player.position.x / CityWorld.BLOCK_SIZE)
	var player_row := floori(scene.player.position.y / CityWorld.BLOCK_SIZE)
	var police_before: int = scene.police.size()
	for _attempt in 10:
		assert(not scene._spawn_city_patrol(player_column, player_row), "No debe aparecer una patrulla dentro de la vista")
	assert(scene.police.size() == police_before)
	# Las patrullas que sí aparecen en bloques lejanos quedan fuera de la vista.
	var far_spawns := 0
	for column in [0, 1, 7]:
		for row in [0, 5]:
			if scene._spawn_city_patrol(column, row):
				far_spawns += 1
				var patrol = scene.police.back()
				assert(not view.has_point(patrol.global_position), "Patrulla dentro de la vista en %s" % patrol.global_position)
	assert(far_spawns > 0)
	# En los bordes del mapa el rectángulo de cámara se sale del mundo; cualquier refuerzo que encuentre sitio
	# debe seguir fuera del rectángulo visible, y si no hay sitio debe omitirse.
	camera.zoom = Vector2.ONE
	var map_size: Vector2 = CityWorld.MAP_SIZE
	for edge_position in [Vector2(30.0, 30.0), Vector2(map_size.x - 30.0, 30.0), Vector2(30.0, map_size.y - 30.0), map_size - Vector2(30.0, 30.0)]:
		scene.player.position = edge_position
		camera.reset_smoothing()
		await process_frame
		view = scene.camera_view_rect()
		var probe = PoliceScript.new()
		probe.configure_rank("officer")
		var edge_spawn: Vector2 = scene._reinforcement_spawn_position(probe, false)
		if edge_spawn.x >= 0.0:
			assert(not MainScript.position_is_inside_view(edge_spawn, view, 0.0), "Refuerzo dentro de la vista junto al borde: %s en %s" % [edge_spawn, edge_position])
		probe.free()
	# Las patrullas iniciales tampoco aparecen dentro de la vista y se conserva su cantidad.
	for actor in scene.police.duplicate():
		scene.police.erase(actor)
		actor.queue_free()
	for seed in 12:
		scene.rng.seed = seed + 100
		for actor in scene.police.duplicate():
			scene.police.erase(actor)
			actor.queue_free()
		scene._spawn_initial_police()
		assert(scene.police.size() == MainScript.INITIAL_CITY_PATROL_COUNT, "Debe haber %d patrullas iniciales" % MainScript.INITIAL_CITY_PATROL_COUNT)
		for actor in scene.police:
			assert(not view.has_point(actor.global_position), "Patrulla inicial dentro de la vista en %s" % actor.global_position)
	# Los niños que llegan durante la partida salen de casas fuera de la vista.
	for kid in scene.kids.duplicate():
		scene.kids.erase(kid)
		kid.queue_free()
	var spawned_kids := 0
	for seed in 40:
		scene.rng.seed = seed + 500
		var before: int = scene.kids.size()
		scene._spawn_kid()
		if scene.kids.size() > before:
			spawned_kids += 1
			var kid = scene.kids.back()
			assert(not view.has_point(kid.global_position), "Niño nuevo dentro de la vista en %s" % kid.global_position)
	assert(spawned_kids > 0, "Deben seguir apareciendo niños fuera de la vista")
	scene.free()
	print("Godot spawn view tests passed")
	quit()
