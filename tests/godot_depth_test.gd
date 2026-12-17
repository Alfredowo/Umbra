extends SceneTree

const SpriteFit := preload("res://scripts/sprite_fit.gd")
const ActorVisuals := preload("res://scripts/actor_visuals.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var house := CityWorld.building_rect(0, 0, 0)
	assert(house == Rect2(220, 230, 136, 140))
	assert(CityWorld.roof_occlusion_rect(house) == Rect2(220, 230, 136, 32))
	var pedestrian_collision := CityWorld.pedestrian_building_collision_rect(house)
	assert(pedestrian_collision == Rect2(221, 250, 127, 112))
	# The roof hides actors only after their feet overlap the facade, matching the web threshold.
	assert(CityWorld.building_occludes_actor(240.0, 300.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(262.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(239.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(220.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(225.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(263.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(250.0, 207.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(250.0, 191.0, 32.0, house))
	assert(not CityWorld.building_occludes_actor(250.0, 400.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(229.0, 300.0, 12.0, house, true))
	assert(CityWorld.building_occludes_actor(230.0, 300.0, 12.0, house, true))
	assert(CityWorld.building_occludes_actor(250.0, 300.0, 12.0, house, true))
	assert(not CityWorld.building_occludes_actor(251.0, 300.0, 12.0, house, true))

	var clipped := SpriteFit.clipped_fit(Rect2i(10, 20, 100, 50), Rect2(0, 0, 200, 100), Rect2(0, 0, 200, 40))
	assert(clipped["destination"] == Rect2(0, 0, 200, 40))
	assert(clipped["source"].is_equal_approx(Rect2(10, 20, 100, 20)))
	assert(SpriteFit.clipped_fit(Rect2i(0, 0, 10, 10), Rect2(0, 0, 10, 10), Rect2(50, 50, 10, 10)).is_empty())

	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_test_room()
	var occluder_rect := CityWorld.building_rect(3, 2, 0)
	var collision := CityWorld.building_collision_rect(occluder_rect)
	var pedestrian_collision_rect := CityWorld.pedestrian_building_collision_rect(occluder_rect)
	var entry: Dictionary = scene.city.buildings_by_block[Vector2i(3, 2)][0]
	var occluder: Node2D = scene.city.roof_occluders[entry]
	assert(not occluder.visible)
	assert(occluder.z_index == CityWorld.ROOF_OCCLUSION_Z and not occluder.z_as_relative)
	# North of the house: the player stands behind the roof.
	scene.player.position = Vector2(occluder_rect.get_center().x, collision.position.y - 14.0 - 1.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible)
	assert(scene.player.z_index < occluder.z_index)
	# Further north, the player's sprite stays fully visible until its feet overlap the facade.
	scene.player.position.y = occluder_rect.position.y - 12.0 - 1.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	scene.player.position.y = occluder_rect.position.y - 12.0 + 10.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible)
	# South of the house: the player is in front and nothing covers them.
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.end.y + 30.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	# Kids and police are treated like the player.
	scene.player.position = Vector2(100, 100)
	scene.spawn_test_enemies("officer", 1)
	var officer = scene.police[0]
	officer.global_position = Vector2(occluder_rect.get_center().x, pedestrian_collision_rect.position.y - CityWorld.PLAYER_FOOT_OFFSET - CityWorld.PLAYER_COLLISION_RADIUS)
	assert(not scene.city.is_pedestrian_position_blocked(officer.global_position))
	assert(scene.city.is_pedestrian_position_blocked(officer.global_position + Vector2(0, 0.1)))
	var officer_sprite := ActorVisuals.pedestrian_sprite_rect(PoliceScript.actor_sprite_size("cop", "officer"))
	var roof_occlusion := CityWorld.roof_occlusion_rect(occluder_rect)
	assert(officer.global_position.y + officer_sprite.position.y < roof_occlusion.position.y, "Officer's head should remain visible above the house")
	assert(officer.global_position.y + officer_sprite.end.y <= roof_occlusion.end.y, "Officer's feet should remain behind the facade occlusion")
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible)
	# A camera move alone must hide irrelevant roofs and re-evaluate them on return.
	scene._sync_world_depths(Rect2(0, 0, 640, 480))
	assert(not occluder.visible)
	scene._sync_world_depths(Rect2(occluder_rect.end.x - 1.0, occluder_rect.position.y, 640, 480))
	assert(occluder.visible)
	officer.global_position = Vector2(100, 400)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	var old_depth: int = officer.z_index
	officer.global_position = Vector2(3000, 2400)
	scene._sync_world_depths(Rect2(0, 0, 640, 480))
	assert(officer.z_index == old_depth)
	scene._sync_world_depths(Rect2(2800, 2100, 640, 480))
	assert(officer.z_index == 2412)
	scene.actor_simulation_view = Rect2(0, 0, 640, 480)
	var phase: int = Engine.get_physics_frames() % scene.DISTANT_ACTOR_TICK_INTERVAL
	var other_phase: int = (phase + 1) % scene.DISTANT_ACTOR_TICK_INTERVAL
	assert(not scene.should_defer_actor_physics(Vector2(100, 400), other_phase))
	assert(scene.should_defer_actor_physics(Vector2(3000, 2400), other_phase))
	assert(not scene.should_defer_actor_physics(Vector2(3000, 2400), phase))
	officer.is_patrol = true
	officer.alerted = false
	officer.distant_physics_phase = other_phase
	officer.global_position = Vector2(3000, 2400)
	var before: float = officer.animation_time
	officer._physics_process(0.01)
	assert(officer.animation_time == before)
	officer.global_position = Vector2(100, 400)
	officer._physics_process(0.02)
	assert(is_equal_approx(officer.animation_time - before, 30.0))
	print("Godot depth tests passed")
	quit()
