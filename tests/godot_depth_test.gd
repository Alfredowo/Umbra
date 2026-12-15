extends SceneTree

const SpriteFit := preload("res://scripts/sprite_fit.gd")

func _initialize() -> void:
	var house := CityWorld.building_rect(0, 0, 0)
	assert(house == Rect2(220, 230, 136, 140))
	assert(CityWorld.roof_occlusion_rect(house) == Rect2(220, 230, 136, 24))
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
	var entry: Dictionary = scene.city.buildings_by_block[Vector2i(3, 2)][0]
	var occluder: Node2D = scene.city.roof_occluders[entry]
	assert(not occluder.visible)
	assert(occluder.z_index == CityWorld.ROOF_OCCLUSION_Z and not occluder.z_as_relative)
	# North of the house: the player stands behind the roof.
	scene.player.position = Vector2(occluder_rect.get_center().x, collision.position.y - 14.0 - 1.0)
	scene._sync_world_depths()
	assert(occluder.visible)
	assert(scene.player.z_index < occluder.z_index)
	# Further north, the player's sprite stays fully visible until its feet overlap the facade.
	scene.player.position.y = occluder_rect.position.y - 12.0 - 1.0
	scene._sync_world_depths()
	assert(not occluder.visible)
	scene.player.position.y = occluder_rect.position.y - 12.0 + 10.0
	scene._sync_world_depths()
	assert(occluder.visible)
	# South of the house: the player is in front and nothing covers them.
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.end.y + 30.0)
	scene._sync_world_depths()
	assert(not occluder.visible)
	# Kids and police are treated like the player.
	scene.player.position = Vector2(100, 100)
	scene.spawn_test_enemies("officer", 1)
	var officer = scene.police[0]
	officer.global_position = Vector2(occluder_rect.get_center().x, collision.position.y - 14.0 - 2.0)
	scene._sync_world_depths()
	assert(occluder.visible)
	officer.global_position = Vector2(100, 400)
	scene._sync_world_depths()
	assert(not occluder.visible)
	print("Godot depth tests passed")
	quit()
