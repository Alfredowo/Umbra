extends SceneTree

const CityScript := preload("res://scripts/city_world.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")

func _initialize() -> void:
	var city = CityScript.new()
	root.add_child(city)
	await process_frame
	var kid = KidScript.new()
	kid.city_world = city
	var tested_routes := 0
	for building in city.buildings:
		var targets: Array[Vector2] = []
		for group_offset in [0.0, KidScript.GROUP_DOOR_SPACING, KidScript.GROUP_DOOR_SPACING * 2.0]:
			kid.group_offset_x = group_offset - KidScript.GROUP_DOOR_SPACING
			targets.append(kid._door_position(building))
		targets.append(KidScript.building_exit(building))
		for target in targets:
			var starts := [target + Vector2(-104, 24), target + Vector2(104, 24), target + Vector2(0, 112), target + Vector2(-96, -80), target + Vector2(96, -80), target + Vector2(0, -112), target + Vector2(-180, -120), target + Vector2(180, -120), target + Vector2(0, -200)]
			var start: Vector2 = starts[0]
			for candidate in starts:
				if not city.is_position_blocked(candidate):
					start = candidate
					break
			assert(not city.is_position_blocked(start), "No open route start for facade %s at %s" % [building["facade"], target])
			kid.global_position = start
			kid.route_target = Vector2.INF
			kid.route.clear()
			for _step in 1200:
				if kid.global_position.distance_to(target) <= KidScript.HOME_ARRIVAL_RADIUS:
					break
				kid._move_toward(target, 5.0)
			var final_distance: float = kid.global_position.distance_to(target)
			assert(final_distance <= KidScript.HOME_ARRIVAL_RADIUS, "Kid stalled on facade %s: start=%s target=%s final=%s start_cell_solid=%s target_cell_solid=%s route=%d blocked=%s" % [building["facade"], start, target, kid.global_position, kid.navigation.is_point_solid(Vector2i(start / KidScript.NAV_CELL_SIZE)), kid.navigation.is_point_solid(Vector2i(target / KidScript.NAV_CELL_SIZE)), kid.route.size(), kid._blocked(kid.global_position)])
			tested_routes += 1
	kid.free()
	city.free()
	print("Godot kid navigation tests passed (%d door routes)" % tested_routes)
	quit()
