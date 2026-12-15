extends SceneTree

const IndicatorScript := preload("res://scripts/offscreen_indicators.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")

func _initialize() -> void:
	var viewport := Vector2(1280, 720)
	var center := Vector2(2560, 1920)
	var targets: Array[Dictionary] = [
		{"position": center + Vector2(0, 900), "distance": 900.0},
		{"position": center + Vector2(0, 910), "distance": 910.0},
		{"position": center + Vector2(0, 900), "distance": 900.0},
		{"position": center + Vector2(0, 0), "distance": 0.0},
	]
	var groups := IndicatorScript.group_offscreen_targets(targets, center, viewport, 1.7)
	assert(groups.size() == 1)
	assert(not groups[0].has("type"))
	assert(not groups[0].has("count"))
	assert(groups[0]["position"].is_equal_approx(Vector2(640, 692)))
	assert(is_equal_approx(groups[0]["angle"], PI / 2.0))
	var low_resolution_groups := IndicatorScript.group_offscreen_targets(targets, center, viewport * 0.75, 1.7 * 0.75, 0.75)
	assert(low_resolution_groups.size() == groups.size())
	assert(low_resolution_groups[0]["position"].is_equal_approx(groups[0]["position"] * 0.75))
	assert(is_equal_approx(low_resolution_groups[0]["angle"], groups[0]["angle"]))
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene._set_graphics_setting("resolution_scale", 1.0)
	assert(scene.preview_kids.size() == 6)
	for kid in scene.preview_kids:
		var exit: Vector2 = KidScript.building_exit(kid.visit_building)
		var home_position := exit - Vector2(0, 12)
		assert(home_position.distance_to(scene.player.global_position) > 90.0)
		assert(home_position.distance_to(scene.player.global_position) < 420.0)
		assert(not scene.city.is_position_blocked(kid.global_position, 10.0, 0.0))
	scene.rng.seed = 1
	scene._start_game()
	assert(scene.preview_kids.is_empty())
	var visible_groups: Array[Dictionary] = []
	for actor in scene.kids:
		visible_groups.append({
			"position": actor.global_position,
			"distance": actor.global_position.distance_to(scene.player.global_position),
		})
	var camera: Camera2D = scene.player.get_node("Camera2D")
	groups = IndicatorScript.group_offscreen_targets(visible_groups, camera.get_screen_center_position(), scene.get_viewport_rect().size, camera.zoom.x)
	assert(not groups.is_empty())
	await process_frame
	scene.queue_free()
	await process_frame
	print("Godot offscreen indicator tests passed")
	quit()
