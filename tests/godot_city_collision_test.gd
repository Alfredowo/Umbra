extends SceneTree

const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var city = CityScript.new()
	root.add_child(city)
	await process_frame
	var samples: Array[Vector2] = [Vector2.ZERO, Vector2(2560, 1920), Vector2(5119, 3839), Vector2(5121, 1920)]
	for entry in city.buildings:
		var collision: Rect2 = CityScript.building_collision_rect(entry["rect"])
		samples.append(collision.get_center() - Vector2(0, 12))
		samples.append(collision.position - Vector2(0, 12))
	for lamp in city.lamps:
		samples.append(lamp + Vector2(0, 21 - 12))
	var rng := RandomNumberGenerator.new()
	rng.seed = 912
	for _index in 300:
		samples.append(Vector2(rng.randf_range(-10, 5130), rng.randf_range(-10, 3850)))
	for point in samples:
		assert(city.is_position_blocked(point) == _reference_blocked(city, point), "Collision differs at %s" % point)
		assert(city.is_actor_position_blocked(point, 14.0, 26.0, 12.0, 14.0, 35.0) == _reference_actor_blocked(city, point, 14.0, 26.0, 12.0, 14.0, 35.0), "Pedestrian collision differs at %s" % point)
		assert(city.is_actor_position_blocked(point, 14.0, 29.0, 15.0, 14.0, 35.0) == _reference_actor_blocked(city, point, 14.0, 29.0, 15.0, 14.0, 35.0), "Police collision differs at %s" % point)
	city.free()
	print("Godot city collision tests passed (%d samples)" % samples.size())
	quit()

func _reference_blocked(city, position: Vector2) -> bool:
	if position.x < 0 or position.y < 0 or position.x > 5120 or position.y > 3840:
		return true
	var foot := position + Vector2(0, 12)
	for entry in city.buildings:
		var bounds: Rect2 = CityScript.building_collision_rect(entry["rect"])
		if CityScript.circle_intersects_rect(foot, 5.0, bounds):
			return true
	for lamp in city.lamps:
		var center: Vector2 = lamp + Vector2(0, 21)
		var bounds := Rect2(center - Vector2(11, 11), Vector2(22, 22))
		if bounds.has_point(foot):
			return true
	return false

func _reference_actor_blocked(city, position: Vector2, foot_offset: float, collision_radius: float, edge_radius: float, lamp_padding_x: float, lamp_padding_y: float) -> bool:
	if position.x < edge_radius or position.y < edge_radius or position.x > 5120 - edge_radius or position.y > 3840 - edge_radius:
		return true
	var foot := position + Vector2(0, foot_offset)
	for entry in city.buildings:
		var bounds: Rect2 = CityScript.building_collision_rect(entry["rect"])
		if CityScript.circle_intersects_rect(foot, collision_radius, bounds):
			return true
	for lamp in city.lamps:
		var center: Vector2 = lamp + Vector2(0, 21)
		if absf(foot.x - center.x) < 11 + lamp_padding_x and absf(foot.y - center.y) < 11 + lamp_padding_y:
			return true
	return false
