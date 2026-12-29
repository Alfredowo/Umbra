extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")
const ACTOR_COUNT := 204
const WARMUP_FRAMES := 120
const SAMPLE_FRAMES := 600

func _run_case(scene, actors: Array, deferred: bool) -> float:
	var engine_phase: int = Engine.get_physics_frames() % scene.DISTANT_ACTOR_TICK_INTERVAL
	scene.actor_simulation_view = Rect2(scene.player.position - Vector2(960.0, 540.0), Vector2(1920.0, 1080.0)) if deferred else Rect2()
	for index in actors.size():
		var actor = actors[index]
		var column := index % 20
		var row := int(index / 20)
		actor.position = Vector2(180.0 + column * 245.0, 180.0 + row * 350.0)
		actor.patrol_target = actor.position + Vector2(100.0, 0.0)
		actor.pending_physics_delta = 0.0
	for frame_index in WARMUP_FRAMES:
		for index in actors.size():
			var actor = actors[index]
			actor.distant_physics_phase = posmod(frame_index + index, scene.DISTANT_ACTOR_TICK_INTERVAL) if deferred else engine_phase
			actor._physics_process(1.0 / 60.0)
	var started := Time.get_ticks_usec()
	for frame_index in SAMPLE_FRAMES:
		for index in actors.size():
			var actor = actors[index]
			actor.distant_physics_phase = posmod(frame_index + index, scene.DISTANT_ACTOR_TICK_INTERVAL) if deferred else engine_phase
			actor._physics_process(1.0 / 60.0)
	var elapsed := Time.get_ticks_usec() - started
	return float(elapsed) / SAMPLE_FRAMES / 1000.0

func _initialize() -> void:
	var scene = MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_test_room()
	scene.actor_simulation_view = Rect2(scene.player.position - Vector2(960, 540), Vector2(1920, 1080))
	var actors: Array = []
	for index in ACTOR_COUNT:
		var actor = PoliceScript.new()
		actor.city_world = scene.city
		actor.player = scene.player
		actor.game = scene
		actor.configure_rank("officer")
		var column := index % 20
		var row := int(index / 20)
		actor.position = Vector2(180.0 + column * 245.0, 180.0 + row * 350.0)
		actor.block_origin = actor.position.snapped(Vector2(640.0, 640.0))
		actor.is_patrol = true
		actor.patrol_target = actor.position + Vector2(100.0, 0.0)
		scene.add_child(actor)
		scene.police.append(actor)
		actor.set_physics_process(false)
		actors.append(actor)
	var full_rate_ms := _run_case(scene, actors, false)
	var phased_ms := _run_case(scene, actors, true)
	print("LOCAL_BENCH actors=%d simulated_frames=%d full_rate_actor_cpu_ms_per_frame=%.3f distant_phased_actor_cpu_ms_per_frame=%.3f" % [ACTOR_COUNT, SAMPLE_FRAMES, full_rate_ms, phased_ms])
	quit()
