extends SceneTree

const CityWorld = preload("res://scripts/city_world.gd")

func _initialize() -> void:
	assert(CityWorld.MAP_SIZE == Vector2(5120, 3840))
	assert(CityWorld.block_count() == 48)
	assert(CityWorld.building_count() == 192)

	var shop := CityWorld.building_rect(1, 2, 3)
	assert(shop == Rect2(1052, 1700, 136, 140))
	assert(CityWorld.building_collision_rect(shop) == Rect2(1053, 1732, 127, 100))
	assert(CityWorld.circle_intersects_rect(Vector2(1060, 1740), 5, CityWorld.building_collision_rect(shop)))
	assert(not CityWorld.circle_intersects_rect(Vector2(1200, 1800), 5, CityWorld.building_collision_rect(shop)))

	print("Godot world tests passed")
	quit()
