extends SceneTree

const CityScript := preload("res://scripts/city_world.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var city = CityScript.new()
	root.add_child(city)
	await process_frame
	var kid = KidScript.new()
	kid.city_world = city
	var police = PoliceScript.new()
	police.city_world = city
	var samples: Array[Vector2] = [Vector2.ZERO, Vector2(2560, 1920), Vector2(5119, 3839), Vector2(5121, 1920)]
	for entry in city.buildings:
		var collision: Rect2 = CityScript.building_collision_rect(entry["rect"])
		var pedestrian_collision: Rect2 = CityScript.pedestrian_building_collision_rect(entry["rect"])
		samples.append(collision.get_center() - Vector2(0, 12))
		samples.append(collision.position - Vector2(0, 12))
		samples.append(pedestrian_collision.get_center() - Vector2(0, 12))
		samples.append(pedestrian_collision.position - Vector2(0, 12))
	for lamp in city.lamps:
		samples.append(lamp + Vector2(0, 21 - 12))
	var rng := RandomNumberGenerator.new()
	rng.seed = 912
	for _index in 300:
		samples.append(Vector2(rng.randf_range(-10, 5130), rng.randf_range(-10, 3850)))
	for point in samples:
		assert(city.is_position_blocked(point) == _reference_blocked(city, point), "Collision differs at %s" % point)
		assert(kid._blocked(point) == city.is_pedestrian_position_blocked(point), "Child collision differs from pedestrian at %s" % point)
		assert(police._is_position_blocked(point) == city.is_pedestrian_position_blocked(point), "Walking police collision differs from pedestrian at %s" % point)
	# The player-sized gap between this lamp and the house must remain traversable.
	var lamp_house_gap := Vector2(205, 270)
	assert(not city.is_pedestrian_position_blocked(lamp_house_gap))
	assert(not kid._blocked(lamp_house_gap))
	assert(not police._is_position_blocked(lamp_house_gap))
	var found_clear_lamp_path := false
	for lamp in city.lamps:
		var lamp_player_position: Vector2 = lamp + Vector2(0, CityScript.LAMP_BASE_OFFSET - CityScript.PLAYER_FOOT_OFFSET)
		if _reference_blocked(city, lamp_player_position):
			continue
		assert(not city.is_position_blocked(lamp_player_position), "Las farolas ya no deben bloquear al jugador")
		assert(not city.is_pedestrian_position_blocked(lamp_player_position), "Las farolas ya no deben bloquear a peatones")
		assert(not city.is_actor_position_blocked(lamp_player_position, 0.0, 21.0, 21.0, 0.0, 0.0), "Las farolas ya no deben bloquear vehículos")
		found_clear_lamp_path = true
		break
	assert(found_clear_lamp_path, "Debe existir una farola libre de colisión con el espacio alrededor despejado")
	assert(kid._direct_path_is_clear(Vector2(205, 220), Vector2(205, 310)), "Child navigation should fit through the lamp and house gap")
	kid.position = Vector2(215, 263)
	var crowd_neighbor := Node2D.new()
	crowd_neighbor.position = Vector2(205, 263)
	kid._handle_crowd_collision(crowd_neighbor)
	assert(kid.position == Vector2(215, 263), "Crowd separation must not push a child into a house")
	crowd_neighbor.free()
	var segments := [
		[Vector2(0, 0), CityScript.MAP_SIZE],
		[Vector2(0, 0), Vector2(200, 100)],
		[Vector2(2560, 1920), Vector2(2880, 1920)],
		[Vector2(200, 300), Vector2(500, 300)],
		[Vector2(500, 300), Vector2(200, 300)]
	]
	for _index in 250:
		segments.append([Vector2(rng.randf_range(-10, CityScript.MAP_SIZE.x + 10), rng.randf_range(-10, CityScript.MAP_SIZE.y + 10)), Vector2(rng.randf_range(-10, CityScript.MAP_SIZE.x + 10), rng.randf_range(-10, CityScript.MAP_SIZE.y + 10))])
	for segment in segments:
		assert(city.segment_intersects_building(segment[0], segment[1], 2.0) == _reference_segment_blocked(city, segment[0], segment[1], 2.0), "Segment collision differs from %s to %s" % [segment[0], segment[1]])
	kid.free()
	police.free()
	city.free()
	print("Godot city collision tests passed (%d points, %d segments)" % [samples.size(), segments.size()])
	quit()

func _reference_blocked(city, position: Vector2) -> bool:
	var foot := position + Vector2(0, 12)
	if foot.x < 5.0 or foot.y < 5.0 or foot.x > CityScript.MAP_SIZE.x - 5.0 or foot.y > CityScript.MAP_SIZE.y - 5.0:
		return true
	for entry in city.buildings:
		var bounds: Rect2 = CityScript.building_collision_rect(entry["rect"])
		if CityScript.circle_intersects_rect(foot, 5.0, bounds):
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
