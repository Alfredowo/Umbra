extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const KidScript := preload("res://scripts/trick_or_treater.gd")

func _initialize() -> void:
	var scene = MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	for old_kid in scene.kids:
		old_kid.free()
	scene.kids.clear()
	var camera: Camera2D = scene.player.get_node("Camera2D")
	var center := camera.get_screen_center_position()
	var view_size := scene.get_viewport().get_visible_rect().size / camera.zoom
	var buildings: Array[Dictionary] = scene.city.buildings
	var visit: Dictionary = buildings[0]
	var home: Dictionary = buildings[1]
	var shared_group := {"visit_building": visit, "previous_building": {}, "members": [], "phase": "walking"}
	var visible_kid = KidScript.new()
	var distant_kid = KidScript.new()
	visible_kid.configure(scene.city, scene, visit, home, Vector2.ZERO, 0, scene.rng, shared_group, 0, 2, true)
	distant_kid.configure(scene.city, scene, visit, home, Vector2.ZERO, 1, scene.rng, shared_group, 1, 2, false)
	scene.add_child(visible_kid)
	scene.add_child(distant_kid)
	visible_kid.global_position = center
	distant_kid.global_position = center + Vector2(view_size.x * 0.7, 0.0)
	scene.kids.append_array([visible_kid, distant_kid])
	scene._scare_visible_kids()
	assert(visible_kid.fleeing_home)
	assert(not distant_kid.fleeing_home)
	assert(visible_kid.group_state.is_empty())
	assert(distant_kid.group_state == shared_group)
	scene.alerted = true
	var late_kid = KidScript.new()
	late_kid.configure(scene.city, scene, visit, home, Vector2.ZERO, 2, scene.rng)
	late_kid.global_position = center + Vector2(view_size.x * 0.7, 0.0)
	scene.add_child(late_kid)
	scene.kids.append(late_kid)
	await physics_frame
	assert(not late_kid.fleeing_home)
	scene.queue_free()
	await process_frame
	print("Godot kid flee tests passed")
	quit()
