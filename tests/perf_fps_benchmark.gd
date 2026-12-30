extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")
const CityWorld := preload("res://scripts/city_world.gd")
const PATROL_COUNT := 144
const REINFORCEMENT_COUNT := 60
const WARMUP_SECONDS := 3.0
const SAMPLE_SECONDS := 15.0

func _add_actor(scene, position: Vector2, is_patrol: bool, index: int) -> void:
	var actor = PoliceScript.new()
	actor.city_world = scene.city
	actor.player = scene.player
	actor.game = scene
	actor.configure_rank("officer")
	actor.position = position
	actor.block_origin = position.snapped(Vector2(CityWorld.BLOCK_SIZE, CityWorld.BLOCK_SIZE))
	actor.is_patrol = is_patrol
	actor.patrol_column = index % CityWorld.CITY_COLUMNS
	actor.patrol_row = int(index / CityWorld.CITY_COLUMNS)
	actor.patrol_target = position + Vector2(120.0, 0.0)
	actor.alerted = not is_patrol
	actor.pursuing = not is_patrol
	scene.add_child(actor)
	scene.police.append(actor)

func _initialize() -> void:
	var scene = MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_test_room()
	scene.test_mode = false
	scene.score = 1_000_000
	scene.next_reinforcement_score = 1_000_500
	scene.player.global_position = CityWorld.MAP_SIZE * 0.5
	scene.player.health = 100_000
	scene.player.armor = 100_000
	for index in PATROL_COUNT:
		var column := index % CityWorld.CITY_COLUMNS
		var row := int(index / CityWorld.CITY_COLUMNS)
		var position := Vector2(column * CityWorld.BLOCK_SIZE + 80.0, row * CityWorld.BLOCK_SIZE + 80.0)
		_add_actor(scene, position, true, index)
	for index in REINFORCEMENT_COUNT:
		var angle := TAU * float(index) / REINFORCEMENT_COUNT
		var ring := 520.0 + float(index % 3) * 240.0
		_add_actor(scene, scene.player.global_position + Vector2.from_angle(angle) * ring, false, index)
	for _frame in 180:
		await process_frame
	var warmup_started := Time.get_ticks_usec()
	while float(Time.get_ticks_usec() - warmup_started) / 1_000_000.0 < WARMUP_SECONDS:
		await process_frame
	print("FPS_BENCH_START actors=%d score=%d" % [scene.police.size(), scene.score])
	var sample_started := Time.get_ticks_usec()
	var interval_started := sample_started
	var interval_frames := 0
	var total_frames := 0
	var lowest_fps := 1000000.0
	while float(Time.get_ticks_usec() - sample_started) / 1_000_000.0 < SAMPLE_SECONDS:
		await process_frame
		interval_frames += 1
		total_frames += 1
		var now := Time.get_ticks_usec()
		var interval_seconds := float(now - interval_started) / 1_000_000.0
		if interval_seconds >= 1.0:
			var interval_fps := float(interval_frames) / interval_seconds
			lowest_fps = minf(lowest_fps, interval_fps)
			print("FPS_BENCH_SECOND fps=%.1f" % interval_fps)
			interval_started = now
			interval_frames = 0
	var elapsed_seconds := float(Time.get_ticks_usec() - sample_started) / 1_000_000.0
	print("FPS_BENCH_RESULT actors=%d seconds=%.2f average_fps=%.1f worst_full_second_fps=%.1f frames=%d" % [scene.police.size(), elapsed_seconds, float(total_frames) / elapsed_seconds, lowest_fps, total_frames])
	quit()
