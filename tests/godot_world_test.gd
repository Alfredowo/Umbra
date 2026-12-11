extends SceneTree

const CityWorld = preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var world := CityWorld.new()
	root.add_child(world)
	await process_frame
	assert(world.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR)
	world.free()

	assert(CityWorld.MAP_SIZE == Vector2(5120, 3840))
	assert(CityWorld.block_count() == 48)
	assert(CityWorld.building_count() == 192)
	assert(CityWorld.sidewalk_band_rect(1, 2, false, 0) == Rect2(608, 1444, 32, 444))
	assert(CityWorld.sidewalk_band_rect(3, 2, true, 1) == Rect2(1444, 2052, 444, 32))
	var corners := CityWorld.sidewalk_corner_tiles(2, 3)
	assert(corners.size() == 4)
	assert(corners[0].position == Vector2(1248, 1888))
	assert(corners[3].position == Vector2(1412, 2052))
	assert(CityWorld.sidewalk_corner_texture_phase(corners[0].position) == Vector2i(32, 32))
	assert(CityWorld.sidewalk_corner_texture_phase(corners[1].position) == Vector2i(4, 32))
	assert(CityWorld.sidewalk_corner_is_walkable(0, Vector2(1, 1)))
	assert(not CityWorld.sidewalk_corner_is_walkable(0, Vector2(31, 31)))
	assert(not CityWorld.sidewalk_corner_is_walkable(3, Vector2(1, 1)))
	assert(CityWorld.sidewalk_corner_is_walkable(3, Vector2(31, 31)))
	assert(CityWorld.LAMP_POST_SIZE == Vector2(40, 52))

	var shop := CityWorld.building_rect(1, 2, 3)
	assert(shop == Rect2(1052, 1700, 136, 140))
	assert(CityWorld.building_collision_rect(shop) == Rect2(1053, 1732, 127, 100))
	assert(CityWorld.circle_intersects_rect(Vector2(1060, 1740), 5, CityWorld.building_collision_rect(shop)))
	assert(not CityWorld.circle_intersects_rect(Vector2(1200, 1800), 5, CityWorld.building_collision_rect(shop)))

	print("Godot world tests passed")
	quit()
