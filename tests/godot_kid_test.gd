extends SceneTree

const KidScript := preload("res://scripts/trick_or_treater.gd")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var exit_position := KidScript.building_exit({"rect": Rect2(220, 230, 136, 140)})
	assert(exit_position == Vector2(288, 399))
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
	assert(is_equal_approx(first.visit_position.distance_to(second.visit_position), KidScript.GROUP_DOOR_SPACING))
	assert(first.visit_position.y == second.visit_position.y)
	assert(first.position == first.visit_position)
	assert(second.position == second.visit_position)
	assert(first.home_position.y == KidScript.building_exit(home).y)
	assert(is_equal_approx(absf(first.home_position.x - KidScript.building_exit(home).x), KidScript.GROUP_DOOR_SPACING * 0.5))
	first.free()
	second.free()
	city.free()
	print("Godot trick-or-treater tests passed")
	quit()
