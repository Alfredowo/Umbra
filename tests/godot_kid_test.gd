extends SceneTree

const KidScript := preload("res://scripts/trick_or_treater.gd")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var exit_position := KidScript.building_exit({"rect": Rect2(220, 230, 136, 140)})
	assert(exit_position == Vector2(288, 399))
	assert(is_equal_approx(KidScript.building_exit({"rect": Rect2(220, 230, 136, 140), "facade": 0}).x, 312.48))
	assert(is_equal_approx(KidScript.building_exit({"rect": Rect2(220, 230, 136, 140), "facade": 2}).x, 294.8))
	assert(KidScript.can_enter_home(4.0))
	assert(not KidScript.can_enter_home(4.01))
	assert(is_equal_approx(KidScript.HOME_FADE_DURATION, 0.48))
	assert(KidScript.is_inside_view(Vector2(100, 100), Vector2.ZERO, Vector2(200, 200)))
	assert(not KidScript.is_inside_view(Vector2(101, 0), Vector2.ZERO, Vector2(200, 200)))
	var city = CityScript.new()
	root.add_child(city)
	await process_frame
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var visit: Dictionary = city.buildings[0]
	var home := KidScript.choose_home_building(city.buildings, visit, rng)
	assert(not home["shop"])
	assert(home != visit)
	assert(KidScript.building_exit(home).distance_to(KidScript.building_exit(visit)) >= 1280.0)
	var door_probe = KidScript.new()
	door_probe.city_world = city
	for building in city.buildings:
		for offset in [0.0, KidScript.GROUP_DOOR_SPACING, KidScript.GROUP_DOOR_SPACING * 2.0]:
			door_probe.group_offset_x = offset - KidScript.GROUP_DOOR_SPACING
			var approach: Vector2 = door_probe._door_position(building)
			assert(not city.is_position_blocked(approach), "Door approach is blocked at %s" % building["facade"])
	door_probe.free()
	var previous: Dictionary = city.buildings[1]
	var next := KidScript.choose_next_building(city.buildings, visit, previous, rng)
	assert(next != visit)
	assert(next != previous)
	assert(KidScript.building_exit(next).distance_to(KidScript.building_exit(visit)) <= 1280.0)
	var group_state := {"visit_building": visit, "previous_building": {}}
	var first = KidScript.new()
	var second = KidScript.new()
	first.configure(city, null, visit, home, Vector2.ZERO, 0, rng, group_state, 0, 2, true)
	second.configure(city, null, visit, home, Vector2.ZERO, 1, rng, group_state, 1, 2, false)
	assert(first.visit_position.distance_to(second.visit_position) >= 20.0)
	assert(first.visit_position.distance_to(second.visit_position) <= 100.0)
	assert(absf(first.visit_position.x - second.visit_position.x) > absf(first.visit_position.y - second.visit_position.y), "Group members should stand side by side in front of the door")
	assert(not city.is_position_blocked(first.visit_position))
	assert(not city.is_position_blocked(second.visit_position))
	assert(first.position == first.visit_position)
	assert(second.position == second.visit_position)
	assert(first.home_position == KidScript.building_exit(home))
	assert(second.home_position == KidScript.building_exit(home))
	first.free()
	second.free()
	for building in city.buildings:
		for group_size in [2, 3]:
			var positions_state := {"visit_building": building, "previous_building": {}, "members": []}
			var group_kids: Array = []
			for member_index in group_size:
				var group_kid = KidScript.new()
				group_kid.configure(city, null, building, home, Vector2.ZERO, 0, rng, positions_state, member_index, group_size, member_index == 0)
				group_kids.append(group_kid)
			for first_index in group_kids.size():
				for second_index in range(first_index + 1, group_kids.size()):
					assert(group_kids[first_index].visit_position.distance_to(group_kids[second_index].visit_position) >= KidScript.MIN_CROWD_SEPARATION, "Group sprites fully overlap at facade %s" % building["facade"])
			for group_kid in group_kids:
				group_kid.free()
	city.free()
	print("Godot trick-or-treater tests passed")
	quit()
