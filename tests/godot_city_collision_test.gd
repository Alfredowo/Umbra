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
	var segments := [
		[Vector2(0, 0), Vector2(5120, 3840)],
		[Vector2(0, 0), Vector2(200, 100)],
		[Vector2(2560, 1920), Vector2(2880, 1920)],
		[Vector2(200, 300), Vector2(500, 300)],
		[Vector2(500, 300), Vector2(200, 300)]
	]
	for _index in 250:
		segments.append([Vector2(rng.randf_range(-10, 5130), rng.randf_range(-10, 3850)), Vector2(rng.randf_range(-10, 5130), rng.randf_range(-10, 3850))])
	for segment in segments:
		assert(city.segment_intersects_building(segment[0], segment[1], 2.0) == _reference_segment_blocked(city, segment[0], segment[1], 2.0), "Segment collision differs from %s to %s" % [segment[0], segment[1]])
	city.free()
	print("Godot city collision tests passed (%d points, %d segments)" % [samples.size(), segments.size()])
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

func _reference_segment_blocked(city, start: Vector2, finish: Vector2, radius: float) -> bool:
	for entry in city.buildings:
		var bounds: Rect2 = CityScript.building_collision_rect(entry["rect"]).grow(radius)
		if _segment_intersects_rect(start, finish, bounds):
			return true
	return false

func _segment_intersects_rect(start: Vector2, finish: Vector2, rect: Rect2) -> bool:
	var delta := finish - start
	var p := [-delta.x, delta.x, -delta.y, delta.y]
	var q := [start.x - rect.position.x, rect.end.x - start.x, start.y - rect.position.y, rect.end.y - start.y]
	var first := 0.0
	var last := 1.0
	for index in 4:
		if absf(p[index]) < 0.000000001:
			if q[index] < 0.0:
				return false
			continue
		var ratio: float = q[index] / p[index]
		if p[index] < 0.0:
			first = maxf(first, ratio)
		else:
			last = minf(last, ratio)
		if first > last:
			return false
	return true
