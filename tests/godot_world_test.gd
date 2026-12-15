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
	assert(CityWorld.visible_sector_bounds(Rect2(640, 640, 640, 640)) == Rect2i(1, 1, 1, 1))
	assert(CityWorld.visible_sector_bounds(Rect2(630, 100, 30, 100)) == Rect2i(0, 0, 2, 1))
	assert(CityWorld.city_sector_bounds(Rect2(-640, -640, 200, 200)).size == Vector2i.ZERO)
	assert(CityWorld.sidewalk_band_rect(1, 2, false, 0) == Rect2(608, 1444, 32, 444))
	assert(CityWorld.sidewalk_band_rect(3, 2, true, 1) == Rect2(1444, 2052, 444, 32))
	var corners := CityWorld.sidewalk_corner_tiles(2, 3)
	assert(corners.size() == 4)
	assert(corners[0].position == Vector2(1248, 1888))
	assert(corners[3].position == Vector2(1412, 2052))
	var corner_cell := CityWorld.SIDEWALK_CORNERS.get_size() / 2
	for index in 4:
		var expected_region := Rect2(Vector2(index % 2, index / 2) * corner_cell, corner_cell)
		assert(CityWorld.sidewalk_corner_atlas_region(index) == expected_region)
	assert(CityWorld.LAMP_POST_SIZE == Vector2(40, 52))

	var shop := CityWorld.building_rect(1, 2, 3)
	assert(shop == Rect2(1052, 1700, 136, 140))
	assert(CityWorld.building_collision_rect(shop) == Rect2(1053, 1732, 127, 100))
	assert(CityWorld.circle_intersects_rect(Vector2(1060, 1740), 5, CityWorld.building_collision_rect(shop)))
	assert(not CityWorld.circle_intersects_rect(Vector2(1200, 1800), 5, CityWorld.building_collision_rect(shop)))

	print("Godot world tests passed")
	quit()
