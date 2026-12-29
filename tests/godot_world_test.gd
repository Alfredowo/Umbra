extends SceneTree

const CityWorld = preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var world := CityWorld.new()
	root.add_child(world)
	await process_frame
	assert(world.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR)
	assert(world.drawn_sector_bounds == CityWorld.render_sector_bounds(world.visible_world_rect()))
	var first_decorations := world.decorations.duplicate(true)
	var first_leaf_clusters: Array = world.get("leaf_clusters").duplicate(true)
	world.call("randomize_decorations")
	assert(first_decorations != world.decorations, "Decoration layout should change when a new run starts")
	assert(first_leaf_clusters != world.get("leaf_clusters"), "Autumn leaf clusters should be regenerated with the decoration layout")
	assert(not (world.get("leaf_clusters") as Array).is_empty())
	var render_bounds := Rect2(900, 700, 1100, 700)
	for indexed_pair in [[world.decorations_by_block, world.decorations, "position", 0.0], [world.leaf_clusters_by_block, world.leaf_clusters, "position", 20.0]]:
		var indexed: Dictionary = indexed_pair[0]
		var all_entries: Array = indexed_pair[1]
		var position_key: String = indexed_pair[2]
		var padding: float = indexed_pair[3]
		var query_bounds := render_bounds.grow(padding)
		var candidates: Array = CityWorld.visible_block_entries(indexed, query_bounds)
		var unique_candidates: Array = []
		for candidate in candidates:
			assert(not unique_candidates.has(candidate), "Sector culling must not duplicate render entries")
			unique_candidates.append(candidate)
		for entry in all_entries:
			if query_bounds.has_point(entry[position_key]):
				assert(candidates.has(entry), "Sector culling must retain each visible render entry")
	world.free()
	var second_world := CityWorld.new()
	root.add_child(second_world)
	await process_frame
	assert(first_decorations != second_world.decorations, "Decorations should vary between world generations")
	second_world.free()

	assert(CityWorld.MAP_SIZE == Vector2(5252, 3972))
	var terminal_streets := CityWorld.terminal_street_rects()
	assert(terminal_streets.size() == 2)
	assert(terminal_streets[0] == Rect2(5120, 0, 132, 3972))
	assert(terminal_streets[1] == Rect2(0, 3840, 5120, 132))
	assert(terminal_streets.all(func(rect: Rect2) -> bool: return Rect2(Vector2.ZERO, CityWorld.MAP_SIZE).encloses(rect)))
	assert(CityWorld.block_count() == 48)
	assert(CityWorld.building_count() == 192)
	assert(CityWorld.visible_sector_bounds(Rect2(640, 640, 640, 640)) == Rect2i(1, 1, 1, 1))
	assert(CityWorld.visible_sector_bounds(Rect2(630, 100, 30, 100)) == Rect2i(0, 0, 2, 1))
	assert(CityWorld.render_sector_bounds(Rect2(2000, 1400, 700, 420)) == Rect2i(2, 1, 3, 3))
	assert(CityWorld.city_sector_bounds(Rect2(-640, -640, 200, 200)).size == Vector2i.ZERO)
	assert(CityWorld.sidewalk_band_rect(1, 2, false, 0) == Rect2(608, 1444, 32, 444))
	assert(CityWorld.sidewalk_band_rect(3, 2, true, 1) == Rect2(1444, 2052, 444, 32))
	var intersection_streets := CityWorld.sector_street_overlay_rects(Vector2i(2, 3))
	var intersection_area := 0.0
	for rect in intersection_streets:
		intersection_area += rect.get_area()
	for first_index in intersection_streets.size():
		for second_index in range(first_index + 1, intersection_streets.size()):
			assert(not intersection_streets[first_index].intersects(intersection_streets[second_index]))
	assert(is_equal_approx(intersection_area, 2.0 * CityWorld.STREET_WIDTH * CityWorld.BLOCK_SIZE - pow(CityWorld.STREET_WIDTH, 2)))
	var corners := CityWorld.sidewalk_corner_tiles(2, 3)
	assert(corners.size() == 4)
	assert(corners[0].position == Vector2(1248, 1888))
	assert(corners[3].position == Vector2(1412, 2052))
	var corner_cell := CityWorld.SIDEWALK_CORNERS.get_size() / 2
	for index in 4:
		var expected_region := Rect2(Vector2(index % 2, index / 2) * corner_cell, corner_cell)
		assert(CityWorld.sidewalk_corner_atlas_region(index) == expected_region)
	assert(CityWorld.repeating_tile_source_rect(Vector2(256, 256), Rect2(0, 0, 64, 64), Rect2(0, 0, 64, 64)) == Rect2(0, 0, 256, 256))
	assert(CityWorld.repeating_tile_source_rect(Vector2(256, 256), Rect2(0, 0, 64, 64), Rect2(32, 0, 32, 64)) == Rect2(128, 0, 128, 256))
	assert(CityWorld.repeating_tile_source_rect(Vector2(256, 256), Rect2(0, 0, 150, 150), Rect2(0, 0, 150, 150)) == Rect2(0, 0, 256, 256))
	assert(CityWorld.LAMP_POST_SIZE == Vector2(40, 52))

	var shop := CityWorld.building_rect(1, 2, 3)
	assert(shop == Rect2(1052, 1700, 136, 140))
	assert(CityWorld.building_collision_rect(shop) == Rect2(1053, 1724, 127, 108))
	assert(CityWorld.circle_intersects_rect(Vector2(1060, 1740), 5, CityWorld.building_collision_rect(shop)))
	assert(not CityWorld.circle_intersects_rect(Vector2(1200, 1800), 5, CityWorld.building_collision_rect(shop)))

	print("Godot world tests passed")
	quit()
