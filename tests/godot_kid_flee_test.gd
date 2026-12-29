extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const KidScript := preload("res://scripts/trick_or_treater.gd")

func _initialize() -> void:
	assert(is_equal_approx(KidScript.FLEE_SPEED, 57.8), "Los niños asustados deben huir más rápido que antes")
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
	visible_kid.global_position = center + Vector2(40.0, 0.0)
	distant_kid.global_position = center + Vector2(view_size.x * 0.7, 0.0)
	var visible_distance_before_attack: float = visible_kid.global_position.distance_to(scene.player.global_position)
	scene.kids.append_array([visible_kid, distant_kid])
	scene._scare_visible_kids()
	assert(visible_kid.fleeing_home)
	assert(visible_kid.retreating_from_player)
	assert(visible_kid.retreat_target.distance_to(scene.player.global_position) > visible_kid.global_position.distance_to(scene.player.global_position))
	assert(not distant_kid.fleeing_home)
	assert(visible_kid.group_state.is_empty())
	assert(distant_kid.group_state == shared_group)
	var hit_position: Vector2 = visible_kid.global_position
	visible_kid.apply_attack_push(hit_position - Vector2(1.0, 0.0))
	visible_kid._physics_process(0.1)
	assert(visible_kid.global_position.x > hit_position.x, "A hit should nudge the pedestrian away from its source")
	scene.alerted = true
	var late_kid = KidScript.new()
	late_kid.configure(scene.city, scene, visit, home, Vector2.ZERO, 2, scene.rng)
	late_kid.global_position = center + Vector2(view_size.x * 0.7, 0.0)
	scene.add_child(late_kid)
	scene.kids.append(late_kid)
	await physics_frame
	visible_kid._physics_process(0.1)
	assert(visible_kid.global_position.distance_to(scene.player.global_position) > visible_distance_before_attack)
	assert(not late_kid.fleeing_home)
	var blocked_kid = KidScript.new()
	blocked_kid.configure(scene.city, scene, visit, home, Vector2.ZERO, 3, scene.rng)
	blocked_kid.global_position = blocked_kid.home_position + Vector2(0.0, 20.0)
	scene.add_child(blocked_kid)
	scene.kids.append(blocked_kid)
	scene.player.global_position = blocked_kid.home_position
	blocked_kid.start_fleeing(scene.player.global_position)
	for _index in 12:
		await physics_frame
	assert(blocked_kid.waiting_for_player_to_clear_home)
	assert(blocked_kid.global_position.distance_to(blocked_kid.home_position) > KidScript.HOME_ARRIVAL_RADIUS)
	assert(blocked_kid.moving, "A fleeing child should animate while moving away from an intercepting player")
	var blocked_frame := blocked_kid._animation_frame()
	for _index in 12:
		await physics_frame
	assert(blocked_kid._animation_frame() != blocked_frame, "A fleeing child should keep advancing its walk animation while the player blocks the door")
	var intercepted_kid = KidScript.new()
	intercepted_kid.configure(scene.city, scene, visit, home, Vector2.ZERO, 0, scene.rng)
	intercepted_kid.global_position = intercepted_kid.home_position + Vector2(180.0, 0.0)
	assert(not intercepted_kid._blocked(intercepted_kid.global_position))
	scene.add_child(intercepted_kid)
	scene.kids.append(intercepted_kid)
	scene.player.global_position = intercepted_kid.home_position + Vector2(90.0, 0.0)
	intercepted_kid.start_fleeing(scene.player.global_position)
	for _index in 12:
		await physics_frame
	assert(intercepted_kid.waiting_for_player_to_clear_home)
	assert(intercepted_kid.global_position.distance_to(intercepted_kid.home_position) > KidScript.HOME_ARRIVAL_RADIUS)
	scene.queue_free()
	await process_frame
	print("Godot kid flee tests passed")
	quit()
