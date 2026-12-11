extends Node2D
class_name CityWorld

const MAP_SIZE := Vector2(5120, 3840)
const STREET_WIDTH := 132.0
const BLOCK_SIZE := 640.0
const CITY_COLUMNS := 8
const CITY_ROWS := 6
const PLAYER_FOOT_OFFSET := 12.0
const PLAYER_COLLISION_RADIUS := 5.0
const LAMP_COLLISION_HALF_SIZE := Vector2(11, 11)
const LAMP_BASE_OFFSET := 21.0
const LAMP_POST_SIZE := Vector2(40, 52)
const SIDEWALK_TILE_SIZE := 64
const SIDEWALK_CORNER_SIZE := 32
const CURB_COLOR := Color(0.63, 0.57, 0.50, 0.44)

const ASPHALT := preload("res://assets/sprites/autumn-asphalt-tile.webp")
const SIDEWALK := preload("res://assets/sprites/autumn-sidewalk-tile.webp")
const GARDEN_GRASS := preload("res://assets/sprites/autumn-garden-grass-tile.webp")
const HOUSES := preload("res://assets/sprites/autumn-house-facade-atlas.webp")
const PROPS := preload("res://assets/sprites/city-props-atlas.webp")

var buildings: Array[Dictionary] = []
var buildings_by_block: Dictionary = {}
var gardens: Array[Rect2] = []
var lamps: Array[Vector2] = []
var lamps_by_block: Dictionary = {}
var decorations: Array[Dictionary] = []
var lamp_glow: GradientTexture2D
var sidewalk_corner_textures: Dictionary = {}

static func block_count() -> int:
	return CITY_COLUMNS * CITY_ROWS

static func building_count() -> int:
	return block_count() * 4

static func building_rect(block_x: int, block_y: int, placement_index: int) -> Rect2:
	var offsets := [Vector2(220, 230), Vector2(412, 230), Vector2(220, 420), Vector2(412, 420)]
	if placement_index < 0 or placement_index >= offsets.size():
		return Rect2()
	return Rect2(Vector2(block_x, block_y) * BLOCK_SIZE + offsets[placement_index], Vector2(136, 140))

static func building_collision_rect(building: Rect2) -> Rect2:
	return Rect2(building.position + Vector2(1, 32), building.size - Vector2(9, 40))

static func sidewalk_band_rect(road_index: int, block_index: int, horizontal: bool, side: int) -> Rect2:
	var road_start := float(road_index) * BLOCK_SIZE
	var block_start := float(block_index) * BLOCK_SIZE + STREET_WIDTH + 32.0
	var segment_length := BLOCK_SIZE - STREET_WIDTH - 64.0
	if horizontal:
		var y := road_start - 32.0 if side == 0 else road_start + STREET_WIDTH
		return Rect2(block_start, y, segment_length, 32.0)
	var x := road_start - 32.0 if side == 0 else road_start + STREET_WIDTH
	return Rect2(x, block_start, 32.0, segment_length)

static func sidewalk_corner_tiles(column: int, row: int) -> Array[Dictionary]:
	var road_x := float(column) * BLOCK_SIZE
	var road_y := float(row) * BLOCK_SIZE
	return [
		{"position": Vector2(road_x - 32.0, road_y - 32.0), "index": 0},
		{"position": Vector2(road_x + STREET_WIDTH, road_y - 32.0), "index": 1},
		{"position": Vector2(road_x - 32.0, road_y + STREET_WIDTH), "index": 2},
		{"position": Vector2(road_x + STREET_WIDTH, road_y + STREET_WIDTH), "index": 3}
	]

static func sidewalk_corner_texture_phase(position: Vector2) -> Vector2i:
	return Vector2i(int(posmod(roundi(position.x), SIDEWALK_TILE_SIZE)), int(posmod(roundi(position.y), SIDEWALK_TILE_SIZE)))

static func sidewalk_corner_is_walkable(index: int, local_position: Vector2) -> bool:
	if index < 0 or index > 3:
		return false
	var centers := [Vector2(32, 32), Vector2(0, 32), Vector2(32, 0), Vector2.ZERO]
	return local_position.distance_squared_to(centers[index]) > SIDEWALK_CORNER_SIZE * SIDEWALK_CORNER_SIZE

static func circle_intersects_rect(center: Vector2, radius: float, rect: Rect2) -> bool:
	var nearest := Vector2(clampf(center.x, rect.position.x, rect.end.x), clampf(center.y, rect.position.y, rect.end.y))
	return center.distance_squared_to(nearest) < radius * radius

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_build_sidewalk_corner_textures()
	_build_city()
	_build_lamp_glow()
	queue_redraw()

func _build_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x554D4252414C
	for row in CITY_ROWS:
		for column in CITY_COLUMNS:
			var block_key := Vector2i(column, row)
			var block_buildings: Array[Dictionary] = []
			for index in 4:
				var building := building_rect(column, row, index)
				var shop := index == 3 and (column + row) % 3 == 0
				var entry := {"rect": building, "facade": 3 if shop else (buildings.size() + column) % 3, "shop": shop}
				buildings.append(entry)
				block_buildings.append(entry)
				var garden_x := column * BLOCK_SIZE + (STREET_WIDTH + 32 if index % 2 == 0 else BLOCK_SIZE / 2 + 66)
				var garden_y := row * BLOCK_SIZE + (STREET_WIDTH + 32 if index < 2 else BLOCK_SIZE / 2 + 66)
				gardens.append(Rect2(garden_x, garden_y, (BLOCK_SIZE - STREET_WIDTH - 64) / 2, (BLOCK_SIZE - STREET_WIDTH - 64) / 2))
			buildings_by_block[block_key] = block_buildings
			var block_origin := Vector2(column, row) * BLOCK_SIZE
			var block_lamps: Array[Vector2] = []
			for offset in [Vector2(184, 175), Vector2(588, 175), Vector2(184, 570), Vector2(588, 570)]:
				var lamp: Vector2 = block_origin + offset
				lamps.append(lamp)
				block_lamps.append(lamp)
			lamps_by_block[block_key] = block_lamps
			var upper_row := rng.randf() < 0.5
			var row_start := 250.0 if upper_row else 440.0
			var left_kind := "pumpkin" if rng.randf() < 0.5 else "shrub"
			var right_kind := "shrub" if left_kind == "pumpkin" else "pumpkin"
			decorations.append({"kind": left_kind, "position": block_origin + Vector2(188 + rng.randf_range(0, 8), row_start + rng.randf_range(0, 100))})
			decorations.append({"kind": right_kind, "position": block_origin + Vector2(572 + rng.randf_range(0, 18), row_start + rng.randf_range(0, 100))})

func _build_lamp_glow() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.16, 0.42, 0.72, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.89, 0.52, 0.22, 0.32), Color(0.86, 0.48, 0.20, 0.16),
		Color(0.81, 0.43, 0.18, 0.055), Color(0.73, 0.38, 0.16, 0.015), Color(0.64, 0.32, 0.13, 0.0)
	])
	lamp_glow = GradientTexture2D.new()
	lamp_glow.gradient = gradient
	lamp_glow.width = 164
	lamp_glow.height = 164
	lamp_glow.fill = GradientTexture2D.FILL_RADIAL
	lamp_glow.fill_from = Vector2(0.5, 0.5)
	lamp_glow.fill_to = Vector2(1.0, 0.5)

func is_position_blocked(position: Vector2, radius := PLAYER_COLLISION_RADIUS, foot_offset := PLAYER_FOOT_OFFSET) -> bool:
	if position.x < 0 or position.y < 0 or position.x > MAP_SIZE.x or position.y > MAP_SIZE.y:
		return true
	var foot := position + Vector2(0, foot_offset)
	var query_radius := maxf(radius, LAMP_COLLISION_HALF_SIZE.x)
	var min_column := maxi(0, floori((foot.x - query_radius) / BLOCK_SIZE))
	var max_column := mini(CITY_COLUMNS - 1, floori((foot.x + query_radius) / BLOCK_SIZE))
	var min_row := maxi(0, floori((foot.y - query_radius) / BLOCK_SIZE))
	var max_row := mini(CITY_ROWS - 1, floori((foot.y + query_radius) / BLOCK_SIZE))
	for row in range(min_row, max_row + 1):
		for column in range(min_column, max_column + 1):
			var key := Vector2i(column, row)
			for entry in buildings_by_block.get(key, []):
				var bounds: Rect2 = building_collision_rect(entry["rect"])
				if circle_intersects_rect(foot, radius, bounds):
					return true
			for lamp in lamps_by_block.get(key, []):
				var lamp_center: Vector2 = lamp + Vector2(0, LAMP_BASE_OFFSET)
				var bounds := Rect2(lamp_center - LAMP_COLLISION_HALF_SIZE, LAMP_COLLISION_HALF_SIZE * 2)
				if bounds.has_point(foot):
					return true
	return false

func is_actor_position_blocked(position: Vector2, foot_offset: float, collision_radius: float, edge_radius: float, lamp_padding_x: float, lamp_padding_y: float) -> bool:
	if position.x < edge_radius or position.y < edge_radius or position.x > MAP_SIZE.x - edge_radius or position.y > MAP_SIZE.y - edge_radius:
		return true
	var foot := position + Vector2(0, foot_offset)
	var lamp_query_radius := maxf(LAMP_COLLISION_HALF_SIZE.x + lamp_padding_x, LAMP_COLLISION_HALF_SIZE.y + lamp_padding_y)
	var query_radius := maxf(collision_radius, lamp_query_radius)
	var min_column := maxi(0, floori((foot.x - query_radius) / BLOCK_SIZE))
	var max_column := mini(CITY_COLUMNS - 1, floori((foot.x + query_radius) / BLOCK_SIZE))
	var min_row := maxi(0, floori((foot.y - query_radius) / BLOCK_SIZE))
	var max_row := mini(CITY_ROWS - 1, floori((foot.y + query_radius) / BLOCK_SIZE))
	for row in range(min_row, max_row + 1):
		for column in range(min_column, max_column + 1):
			var key := Vector2i(column, row)
			for entry in buildings_by_block.get(key, []):
				var bounds: Rect2 = building_collision_rect(entry["rect"])
				if circle_intersects_rect(foot, collision_radius, bounds):
					return true
			for lamp in lamps_by_block.get(key, []):
				var lamp_center: Vector2 = lamp + Vector2(0, LAMP_BASE_OFFSET)
				if absf(foot.x - lamp_center.x) < LAMP_COLLISION_HALF_SIZE.x + lamp_padding_x and absf(foot.y - lamp_center.y) < LAMP_COLLISION_HALF_SIZE.y + lamp_padding_y:
					return true
	return false

func segment_intersects_building(start: Vector2, finish: Vector2, radius := 0.0) -> bool:
	var query_min := Vector2(minf(start.x, finish.x) - radius, minf(start.y, finish.y) - radius)
	var query_max := Vector2(maxf(start.x, finish.x) + radius, maxf(start.y, finish.y) + radius)
	var min_column := maxi(0, floori(query_min.x / BLOCK_SIZE))
	var max_column := mini(CITY_COLUMNS - 1, floori(query_max.x / BLOCK_SIZE))
	var min_row := maxi(0, floori(query_min.y / BLOCK_SIZE))
	var max_row := mini(CITY_ROWS - 1, floori(query_max.y / BLOCK_SIZE))
	for row in range(min_row, max_row + 1):
		for column in range(min_column, max_column + 1):
			for entry in buildings_by_block.get(Vector2i(column, row), []):
				var bounds: Rect2 = building_collision_rect(entry["rect"]).grow(radius)
				if _segment_intersects_rect(start, finish, bounds):
					return true
	return false

static func _segment_intersects_rect(start: Vector2, finish: Vector2, rect: Rect2) -> bool:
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

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color("191827"))
	for x in range(0, int(MAP_SIZE.x), 256):
		for y in range(0, int(MAP_SIZE.y), 256):
			draw_texture_rect(ASPHALT, Rect2(x, y, 256, 256), false)
	for x in range(0, int(MAP_SIZE.x), int(BLOCK_SIZE)):
		draw_rect(Rect2(x, 0, STREET_WIDTH, MAP_SIZE.y), Color("1b1a2c82"))
	for y in range(0, int(MAP_SIZE.y), int(BLOCK_SIZE)):
		draw_rect(Rect2(0, y, MAP_SIZE.x, STREET_WIDTH), Color("1b1a2c82"))
	_draw_sidewalks()
	_draw_gardens()
	_draw_lights()
	_draw_houses_and_decorations()

func _draw_sidewalks() -> void:
	var tile_size := Vector2(64, 64)
	for column in range(CITY_COLUMNS + 1):
		for row in CITY_ROWS:
			for side in 2:
				var band := sidewalk_band_rect(column, row, false, side)
				_draw_repeating_tile(SIDEWALK, band, tile_size)
				draw_rect(Rect2(band.end.x - 3.0 if side == 0 else band.position.x, band.position.y, 3.0, band.size.y), Color(0.63, 0.57, 0.50, 0.44))
	for row in range(CITY_ROWS + 1):
		for column in CITY_COLUMNS:
			for side in 2:
				var band := sidewalk_band_rect(row, column, true, side)
				_draw_repeating_tile(SIDEWALK, band, tile_size)
				draw_rect(Rect2(band.position.x, band.end.y - 3.0 if side == 0 else band.position.y, band.size.x, 3.0), Color(0.63, 0.57, 0.50, 0.44))
	for column in range(CITY_COLUMNS + 1):
		for row in range(CITY_ROWS + 1):
			for corner in sidewalk_corner_tiles(column, row):
				var position: Vector2 = corner["position"]
				var texture := _get_sidewalk_corner_texture(int(corner["index"]), position)
				if texture != null:
					draw_texture(texture, position)

func _build_sidewalk_corner_textures() -> void:
	var source := SIDEWALK.get_image()
	if source == null or source.get_width() < SIDEWALK_TILE_SIZE or source.get_height() < SIDEWALK_TILE_SIZE:
		push_error("Sidewalk texture is too small to build rounded corners.")
		return
	if source.get_format() != Image.FORMAT_RGBA8:
		source.convert(Image.FORMAT_RGBA8)
	for index in 4:
		for phase_x in [4, 32]:
			for phase_y in [4, 32]:
				var image := Image.create(SIDEWALK_CORNER_SIZE, SIDEWALK_CORNER_SIZE, false, Image.FORMAT_RGBA8)
				var center: Vector2 = [Vector2(32, 32), Vector2(0, 32), Vector2(32, 0), Vector2.ZERO][index]
				for y in SIDEWALK_CORNER_SIZE:
					for x in SIDEWALK_CORNER_SIZE:
						var coverage := 0
						var curb_coverage := 0
						for sample_y in 4:
							for sample_x in 4:
								var sample := Vector2(x + (sample_x + 0.5) / 4.0, y + (sample_y + 0.5) / 4.0)
								var distance := sample.distance_to(center)
								if distance > SIDEWALK_CORNER_SIZE:
									coverage += 1
									if absf(distance - SIDEWALK_CORNER_SIZE) <= 1.5:
										curb_coverage += 1
						var color := source.get_pixel(phase_x + x, phase_y + y)
						if coverage == 0:
							color.a = 0.0
							image.set_pixel(x, y, color)
							continue
						if curb_coverage > 0:
							color = color.lerp(CURB_COLOR, float(curb_coverage) / 16.0 * CURB_COLOR.a)
						color.a = float(coverage) / 16.0
						image.set_pixel(x, y, color)
				sidewalk_corner_textures[_sidewalk_corner_texture_key(index, phase_x, phase_y)] = ImageTexture.create_from_image(image)

func _get_sidewalk_corner_texture(index: int, position: Vector2) -> Texture2D:
	var phase := sidewalk_corner_texture_phase(position)
	return sidewalk_corner_textures.get(_sidewalk_corner_texture_key(index, phase.x, phase.y))

static func _sidewalk_corner_texture_key(index: int, phase_x: int, phase_y: int) -> String:
	return "%d:%d:%d" % [index, phase_x, phase_y]

func _draw_repeating_tile(texture: Texture2D, area: Rect2, tile_size: Vector2) -> void:
	var start_x := floori(area.position.x / tile_size.x) * int(tile_size.x)
	var start_y := floori(area.position.y / tile_size.y) * int(tile_size.y)
	for x in range(start_x, ceili(area.end.x), int(tile_size.x)):
		for y in range(start_y, ceili(area.end.y), int(tile_size.y)):
			var tile_rect := Rect2(x, y, tile_size.x, tile_size.y)
			if area.intersects(tile_rect):
				var visible_rect := tile_rect.intersection(area)
				var source_rect := Rect2(visible_rect.position - tile_rect.position, visible_rect.size)
				draw_texture_rect_region(texture, visible_rect, source_rect)

func _draw_gardens() -> void:
	for garden in gardens:
		draw_texture_rect(GARDEN_GRASS, garden, false, Color(0.72, 0.78, 0.72, 1))

func _draw_lights() -> void:
	for lamp in lamps:
		draw_texture_rect(lamp_glow, Rect2(lamp - Vector2(82, 82), Vector2(164, 164)), false)

func _draw_houses_and_decorations() -> void:
	var house_cell := HOUSES.get_size() / 2
	for entry in buildings:
		var facade: int = entry["facade"]
		var source := Rect2(Vector2(facade % 2, facade / 2) * house_cell, house_cell)
		draw_texture_rect_region(HOUSES, entry["rect"], source)
	var prop_cell := PROPS.get_size() / 2
	for decoration in decorations:
		var index := 2 if decoration["kind"] == "pumpkin" else 3
		var source := Rect2(Vector2(index % 2, index / 2) * prop_cell, prop_cell)
		var size := Vector2(42, 34) if index == 2 else Vector2(46, 36)
		draw_texture_rect_region(PROPS, Rect2(decoration["position"] - size / 2, size), source)
