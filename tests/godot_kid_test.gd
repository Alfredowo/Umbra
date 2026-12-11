extends SceneTree

const KidScript := preload("res://scripts/trick_or_treater.gd")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var exit_position := KidScript.building_exit({"rect": Rect2(220, 230, 136, 140)})
	assert(exit_position == Vector2(288, 399))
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
	city.free()
	print("Godot trick-or-treater tests passed")
	quit()
