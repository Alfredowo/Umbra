extends Node2D
class_name CityWorld

const STREET_WIDTH := 132.0
const BLOCK_SIZE := 640.0
const RENDER_MARGIN := 128.0
const CITY_COLUMNS := 8
const CITY_ROWS := 6
const CITY_GRID_SIZE := Vector2(BLOCK_SIZE * CITY_COLUMNS, BLOCK_SIZE * CITY_ROWS)
const MAP_SIZE := CITY_GRID_SIZE + Vector2(STREET_WIDTH, STREET_WIDTH)
const PLAYER_FOOT_OFFSET := 12.0
const PLAYER_COLLISION_RADIUS := 5.0
const LAMP_COLLISION_HALF_SIZE := Vector2(11, 11)
const LAMP_BASE_OFFSET := 21.0
const LAMP_POST_SIZE := Vector2(40, 52)
const SIDEWALK_CORNER_SIZE := 32
const EXTERIOR_MARGIN := 640.0
const EXTERIOR_FLOOR_TILE := 150.0
const EXTERIOR_COLOR := Color("151622")
const STREET_OVERLAY_COLOR := Color("1b1a2c82")
const ACTOR_FOOT_OVERLAP_START := -8.0
const BUILDING_COLLISION_TOP_OFFSET := 24.0
const PEDESTRIAN_HOUSE_COLLISION_TOP_OFFSET := 20.0
const ROOF_OCCLUSION_DEPTH_OFFSET := 1
const PEDESTRIAN_OCCLUSION_HALF_WIDTH := 12.0
const VEHICLE_OCCLUSION_HALF_WIDTH := 32.0
const BUILDING_SIZE := Vector2(136, 140)
const ActorVisuals := preload("res://scripts/actor_visuals.gd")

const EXTERIOR_FLOOR := preload("res://assets/sprites/night-paving-tile.webp")
const ASPHALT := preload("res://assets/sprites/autumn-asphalt-tile.webp")
const SIDEWALK := preload("res://assets/sprites/autumn-sidewalk-tile.webp")
const SIDEWALK_CORNERS := preload("res://assets/sprites/autumn-sidewalk-corner-atlas.webp")
const GARDEN_GRASS := preload("res://assets/sprites/autumn-garden-grass-tile.webp")
const HOUSES := preload("res://assets/sprites/autumn-house-facade-atlas.webp")
const PROPS := preload("res://assets/sprites/city-props-atlas.webp")
const SpriteFit := preload("res://scripts/sprite_fit.gd")

class RoofOccluder extends Node2D:
	var building_rect := Rect2()
	var facade := 0

	func _draw() -> void:
		var region := SpriteFit.atlas_region(HOUSES, 2, 2, facade)
		var bounds := SpriteFit.opaque_bounds(HOUSES, region)
		var clipped := SpriteFit.clipped_fit(bounds, building_rect, CityWorld.roof_occlusion_rect(building_rect))
		if clipped.is_empty():
			return
		draw_texture_rect_region(HOUSES, clipped["destination"], clipped["source"])

var roof_occluders: Dictionary = {}
var occluding_buildings: Array = []
var buildings: Array[Dictionary] = []
var buildings_by_block: Dictionary = {}
var pedestrian_bounds_by_block: Dictionary[Vector2i, Array] = {}
var building_bounds_by_block: Dictionary[Vector2i, Array] = {}
var lamp_bounds_by_block: Dictionary[Vector2i, Array] = {}
var gardens: Array[Rect2] = []
var gardens_by_block: Dictionary = {}
var lamps: Array[Vector2] = []
var lamps_by_block: Dictionary = {}
var decorations: Array[Dictionary] = []
var decorations_by_block: Dictionary = {}
var leaf_clusters: Array[Dictionary] = []
var leaf_clusters_by_block: Dictionary = {}
var lamp_glow: GradientTexture2D
var lamp_glow_brightness := 1.0
var autumn_leaves_enabled := true
var drawn_sector_bounds := Rect2i()

static func visible_sector_bounds(view_rect: Rect2) -> Rect2i:
	if view_rect.size.x <= 0.0 or view_rect.size.y <= 0.0:
		return Rect2i()
	var first := Vector2i(floori(view_rect.position.x / BLOCK_SIZE), floori(view_rect.position.y / BLOCK_SIZE))
	var last := Vector2i(ceili(view_rect.end.x / BLOCK_SIZE) - 1, ceili(view_rect.end.y / BLOCK_SIZE) - 1)
	return Rect2i(first, last - first + Vector2i.ONE)

static func city_sector_bounds(view_rect: Rect2) -> Rect2i:
	var bounds := visible_sector_bounds(view_rect)
	var first := bounds.position.max(Vector2i.ZERO)
	var last := bounds.end.min(Vector2i(CITY_COLUMNS, CITY_ROWS))
	return Rect2i(first, (last - first).max(Vector2i.ZERO))

static func render_sector_bounds(view_rect: Rect2) -> Rect2i:
	return visible_sector_bounds(view_rect.grow(RENDER_MARGIN))

static func block_count() -> int:
	return CITY_COLUMNS * CITY_ROWS

static func visible_block_entries(index: Dictionary, bounds: Rect2) -> Array:
	var entries: Array = []
	if not bounds.has_area():
		return entries
	var first_column := maxi(0, floori(bounds.position.x / BLOCK_SIZE))
	var first_row := maxi(0, floori(bounds.position.y / BLOCK_SIZE))
	var last_column := mini(CITY_COLUMNS - 1, floori(bounds.end.x / BLOCK_SIZE))
	var last_row := mini(CITY_ROWS - 1, floori(bounds.end.y / BLOCK_SIZE))
	if first_column > last_column or first_row > last_row:
		return entries
	for row in range(first_row, last_row + 1):
		for column in range(first_column, last_column + 1):
			entries.append_array(index.get(Vector2i(column, row), []))
	return entries

static func building_count() -> int:
	return block_count() * 4

static func building_rect(block_x: int, block_y: int, placement_index: int) -> Rect2:
	var offsets := [Vector2(220, 230), Vector2(412, 230), Vector2(220, 420), Vector2(412, 420)]
	if placement_index < 0 or placement_index >= offsets.size():
		return Rect2()
	return Rect2(Vector2(block_x, block_y) * BLOCK_SIZE + offsets[placement_index], BUILDING_SIZE)

static func building_collision_rect(building: Rect2) -> Rect2:
	return Rect2(building.position + Vector2(1, BUILDING_COLLISION_TOP_OFFSET), building.size - Vector2(9, 32))

static func pedestrian_building_collision_rect(building: Rect2) -> Rect2:
	var bounds := building_collision_rect(building)
	var bottom_y := bounds.end.y
	bounds.position.y = building.position.y + PEDESTRIAN_HOUSE_COLLISION_TOP_OFFSET
	bounds.size.y = bottom_y - bounds.position.y
	return bounds

static func exterior_ground_rect() -> Rect2:
	return Rect2(Vector2(-EXTERIOR_MARGIN, -EXTERIOR_MARGIN), MAP_SIZE + Vector2(EXTERIOR_MARGIN, EXTERIOR_MARGIN) * 2.0)

static func asphalt_rect() -> Rect2:
	return Rect2(Vector2.ZERO, MAP_SIZE)

static func terminal_street_rects() -> Array[Rect2]:
	return [
		Rect2(CITY_GRID_SIZE.x, 0.0, STREET_WIDTH, MAP_SIZE.y),
		Rect2(0.0, CITY_GRID_SIZE.y, CITY_GRID_SIZE.x, STREET_WIDTH)
	]

static func sidewalk_piece_is_inside_map(piece: Rect2) -> bool:
	return piece.intersects(Rect2(Vector2.ZERO, MAP_SIZE))

static func sector_street_overlay_rects(sector: Vector2i) -> Array[Rect2]:
	var sector_rect := Rect2(Vector2(sector) * BLOCK_SIZE, Vector2.ONE * BLOCK_SIZE)
	var vertical := Rect2(float(sector.x) * BLOCK_SIZE, 0.0, STREET_WIDTH, MAP_SIZE.y).intersection(sector_rect)
	var horizontal := Rect2(0.0, float(sector.y) * BLOCK_SIZE, MAP_SIZE.x, STREET_WIDTH).intersection(sector_rect)
	var rects: Array[Rect2] = []
	if vertical.has_area():
		rects.append(vertical)
	if horizontal.has_area():
		if vertical.has_area():
			var horizontal_end_x := horizontal.end.x
			horizontal.position.x = maxf(horizontal.position.x, vertical.end.x)
			horizontal.size.x = maxf(0.0, horizontal_end_x - horizontal.position.x)
		if horizontal.has_area():
			rects.append(horizontal)
	return rects

static func roof_occlusion_rect(building: Rect2) -> Rect2:
	return building

static func roof_occluder_depth(building: Rect2) -> int:
	return floori(building_collision_rect(building).position.y) + ROOF_OCCLUSION_DEPTH_OFFSET

static func building_occludes_actor(foot_y: float, actor_x: float, half_width: float, building: Rect2, pedestrian := false, world_object := false, depth_y := -1.0) -> bool:
	var collision := pedestrian_building_collision_rect(building) if pedestrian else building_collision_rect(building)
	var overlap_start := ACTOR_FOOT_OVERLAP_START
	var overlap_end: float = building.end.y if world_object else collision.position.y
	var sorting_y := foot_y if depth_y < 0.0 else depth_y
	return foot_y >= building.position.y + overlap_start and sorting_y <= overlap_end and actor_x + half_width > building.position.x and actor_x - half_width < building.end.x

static func actor_visual_foot_offset(actor: Node2D) -> float:
	var vehicle_type: Variant = actor.get("vehicle_type")
	if vehicle_type is String and not vehicle_type.is_empty():
		if vehicle_type == "mech":
			return ActorVisuals.vehicle_sprite_size("exosuit").y * 0.5
		return ActorVisuals.vehicle_sprite_size(vehicle_type).y * 0.5
	return 20.0

static func actor_depth_y(actor: Node2D) -> float:
	return actor.global_position.y + actor_visual_foot_offset(actor)

func world_actor_depth_y(actor: Node2D) -> float:
	var depth_y := actor_depth_y(actor)
	var vehicle_type: Variant = actor.get("vehicle_type")
	var half_width := VEHICLE_OCCLUSION_HALF_WIDTH if vehicle_type != null and vehicle_type != "" and vehicle_type != "specter" else PEDESTRIAN_OCCLUSION_HALF_WIDTH
	var actor_kind: Variant = actor.get("kind")
	var rank_id: Variant = actor.get("rank_id")
	var is_pedestrian: bool = actor_kind == "kid" or (rank_id != null and (vehicle_type == "" or vehicle_type == "specter"))
	var position := actor.global_position
	var first_column := clampi(floori((position.x - half_width) / BLOCK_SIZE), 0, CITY_COLUMNS - 1)
	var last_column := clampi(floori((position.x + half_width) / BLOCK_SIZE), 0, CITY_COLUMNS - 1)
	var first_row := clampi(floori((position.y - 64.0) / BLOCK_SIZE), 0, CITY_ROWS - 1)
	var last_row := clampi(floori((position.y + 64.0) / BLOCK_SIZE), 0, CITY_ROWS - 1)
	for row in range(first_row, last_row + 1):
		for column in range(first_column, last_column + 1):
			for entry in buildings_by_block.get(Vector2i(column, row), []):
				var building: Rect2 = entry["rect"]
				if building_occludes_actor(depth_y, position.x, half_width, building, is_pedestrian, true, depth_y):
					depth_y = minf(depth_y, float(roof_occluder_depth(building) - 1))
	return depth_y

static func world_object_is_always_front(object: Node2D) -> bool:
	if object.get("airborne") == true or object.get("owner_type") == "ufo" or object.get("always_front") == true:
		return true
	var source_actor: Variant = object.get("source_actor")
	if source_actor != null and is_instance_valid(source_actor) and source_actor is Node2D and source_actor.get("airborne") == true:
		return true
	var object_script: Variant = object.get_script()
	return object_script is Script and object_script.resource_path.ends_with("/alien_bolt.gd")

func world_object_depth_y(object: Node2D) -> float:
	var depth_y := object.global_position.y
	if world_object_is_always_front(object):
		return depth_y
	var bounds := world_object_bounds(object)
	var first_column := clampi(floori(bounds.position.x / BLOCK_SIZE), 0, CITY_COLUMNS - 1)
	var last_column := clampi(floori(bounds.end.x / BLOCK_SIZE), 0, CITY_COLUMNS - 1)
	var first_row := clampi(floori(bounds.position.y / BLOCK_SIZE), 0, CITY_ROWS - 1)
	var last_row := clampi(floori(bounds.end.y / BLOCK_SIZE), 0, CITY_ROWS - 1)
	for row in range(first_row, last_row + 1):
		for column in range(first_column, last_column + 1):
			for entry in buildings_by_block.get(Vector2i(column, row), []):
				var building: Rect2 = entry["rect"]
				if world_object_intersects_building(object, building) and depth_y <= building.end.y:
					depth_y = minf(depth_y, float(roof_occluder_depth(building) - 1))
	return depth_y

static func world_object_intersects_building(object: Node2D, building: Rect2) -> bool:
	var radius_value: Variant = object.get("radius")
	if radius_value is float or radius_value is int:
		var effect_radius := float(radius_value)
		var owner_type: Variant = object.get("owner_type")
		if effect_radius > 0.0:
			if owner_type != null:
				if _circle_ring_intersects_rect(object.global_position, effect_radius, 5.0, building):
					return true
			elif circle_intersects_rect(object.global_position, effect_radius + 5.0, building):
				return true
	var object_radius := 14.0
	if object.has_method("world_occlusion_radius"):
		object_radius = float(object.call("world_occlusion_radius"))
	if object_radius > 0.0 and circle_intersects_rect(object.global_position, object_radius, building):
		return true
	var length_value: Variant = object.get("visible_length")
	var padding := 6.0
	if length_value == null:
		length_value = object.get("visual_range")
		padding = 48.0
	if length_value == null or float(length_value) <= 0.0:
		return false
	var direction_value: Variant = object.get("direction")
	var direction: Vector2
	if direction_value is Vector2:
		direction = direction_value.normalized()
	else:
		var angle_value: Variant = object.get("angle")
		if angle_value == null:
			return false
		direction = Vector2.from_angle(float(angle_value))
	return _segment_intersects_rect(object.global_position, object.global_position + direction * float(length_value), building.grow(padding))

static func world_object_bounds(object: Node2D) -> Rect2:
	var radius := 24.0
	var radius_value: Variant = object.get("radius")
	if radius_value is float or radius_value is int:
		radius = maxf(radius, float(radius_value) + 5.0)
	if object.has_method("world_occlusion_radius"):
		radius = maxf(radius, float(object.call("world_occlusion_radius")))
	var bounds := Rect2(object.global_position - Vector2.ONE * radius, Vector2.ONE * radius * 2.0)
	var length_value: Variant = object.get("visible_length")
	var padding := 6.0
	if length_value == null:
		length_value = object.get("visual_range")
		padding = 48.0
	if length_value == null or float(length_value) <= 0.0:
		return bounds
	var direction_value: Variant = object.get("direction")
	var direction: Vector2
	if direction_value is Vector2:
		direction = direction_value.normalized()
	else:
		var angle_value: Variant = object.get("angle")
		if angle_value == null:
			return bounds
		direction = Vector2.from_angle(float(angle_value))
	var finish := object.global_position + direction * float(length_value)
	var segment_bounds := Rect2(object.global_position, Vector2.ZERO).expand(finish).grow(padding)
	return bounds.merge(segment_bounds)

static func _circle_ring_intersects_rect(center: Vector2, radius: float, thickness: float, rect: Rect2) -> bool:
	var closest := Vector2(clampf(center.x, rect.position.x, rect.end.x), clampf(center.y, rect.position.y, rect.end.y))
	var minimum_distance := center.distance_to(closest)
	var maximum_distance := 0.0
	for corner in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
		maximum_distance = maxf(maximum_distance, center.distance_to(corner))
	return radius + thickness >= minimum_distance and radius - thickness <= maximum_distance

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

static func sidewalk_corner_atlas_region(index: int) -> Rect2:
	if index < 0 or index >= 4:
		return Rect2()
	var cell_size: Vector2i = SIDEWALK_CORNERS.get_size() / 2
	return Rect2(Vector2(index % 2, index / 2) * Vector2(cell_size), Vector2(cell_size))

static func repeating_tile_source_rect(texture_size: Vector2, tile_rect: Rect2, visible_rect: Rect2) -> Rect2:
	var clipped := tile_rect.intersection(visible_rect)
	if not clipped.has_area() or tile_rect.size.x <= 0.0 or tile_rect.size.y <= 0.0:
		return Rect2()
	var source_position := (clipped.position - tile_rect.position) / tile_rect.size * texture_size
	var source_size := clipped.size / tile_rect.size * texture_size
	return Rect2(source_position, source_size)

static func circle_intersects_rect(center: Vector2, radius: float, rect: Rect2) -> bool:
	var nearest := Vector2(clampf(center.x, rect.position.x, rect.end.x), clampf(center.y, rect.position.y, rect.end.y))
	return center.distance_squared_to(nearest) < radius * radius

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_build_city()
	_build_lamp_glow()
	drawn_sector_bounds = render_sector_bounds(visible_world_rect())
	queue_redraw()

func _process(_delta: float) -> void:
	var next_bounds := render_sector_bounds(visible_world_rect())
	if next_bounds != drawn_sector_bounds:
		drawn_sector_bounds = next_bounds
		queue_redraw()

func set_lamp_glow_brightness(value: float) -> void:
	var next_brightness := clampf(value, 0.0, 1.0)
	if is_equal_approx(lamp_glow_brightness, next_brightness):
		return
	lamp_glow_brightness = next_brightness
	queue_redraw()

func set_autumn_leaves_enabled(enabled: bool) -> void:
	if autumn_leaves_enabled == enabled:
		return
	autumn_leaves_enabled = enabled
	queue_redraw()

func visible_world_rect() -> Rect2:
	var viewport_rect := get_viewport_rect()
	var to_local := global_transform.affine_inverse() * get_viewport().get_canvas_transform().affine_inverse()
	var corners: Array[Vector2] = [
		to_local * viewport_rect.position,
		to_local * Vector2(viewport_rect.end.x, viewport_rect.position.y),
		to_local * viewport_rect.end,
		to_local * Vector2(viewport_rect.position.x, viewport_rect.end.y),
	]
	var minimum := corners[0]
	var maximum := corners[0]
	for corner in corners:
		minimum = minimum.min(corner)
		maximum = maximum.max(corner)
	return Rect2(minimum, maximum - minimum)

func _build_city() -> void:
	for row in CITY_ROWS:
		for column in CITY_COLUMNS:
			var block_key := Vector2i(column, row)
			var block_buildings: Array[Dictionary] = []
			var block_gardens: Array[Rect2] = []
			var block_bounds: Array[Rect2] = []
			var block_pedestrian_bounds: Array[Rect2] = []
			for index in 4:
				var building := building_rect(column, row, index)
				var shop := index == 3 and (column + row) % 3 == 0
				var entry := {"rect": building, "facade": 3 if shop else (buildings.size() + column) % 3, "shop": shop}
				var occluder := RoofOccluder.new()
				occluder.building_rect = building
				occluder.facade = entry["facade"]
				occluder.z_as_relative = false
				occluder.z_index = roof_occluder_depth(building)
				occluder.visible = false
				add_child(occluder)
				roof_occluders[entry] = occluder
				buildings.append(entry)
				block_buildings.append(entry)
				block_bounds.append(building_collision_rect(building))
				block_pedestrian_bounds.append(pedestrian_building_collision_rect(building))
				var garden_x := column * BLOCK_SIZE + (STREET_WIDTH + 32 if index % 2 == 0 else BLOCK_SIZE / 2 + 66)
				var garden_y := row * BLOCK_SIZE + (STREET_WIDTH + 32 if index < 2 else BLOCK_SIZE / 2 + 66)
				var garden := Rect2(garden_x, garden_y, (BLOCK_SIZE - STREET_WIDTH - 64) / 2, (BLOCK_SIZE - STREET_WIDTH - 64) / 2)
				gardens.append(garden)
				block_gardens.append(garden)
			buildings_by_block[block_key] = block_buildings
			gardens_by_block[block_key] = block_gardens
			building_bounds_by_block[block_key] = block_bounds
			pedestrian_bounds_by_block[block_key] = block_pedestrian_bounds
			var block_origin := Vector2(column, row) * BLOCK_SIZE
			var block_lamps: Array[Vector2] = []
			var block_lamp_bounds: Array[Rect2] = []
			for offset in [Vector2(184, 175), Vector2(588, 175), Vector2(184, 570), Vector2(588, 570)]:
				var lamp: Vector2 = block_origin + offset
				lamps.append(lamp)
				block_lamps.append(lamp)
				block_lamp_bounds.append(lamp_collision_rect(lamp))
			lamps_by_block[block_key] = block_lamps
			lamp_bounds_by_block[block_key] = block_lamp_bounds
	randomize_decorations()

func randomize_decorations() -> void:
	decorations.clear()
	decorations_by_block.clear()
	leaf_clusters.clear()
	leaf_clusters_by_block.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for row in CITY_ROWS:
		for column in CITY_COLUMNS:
			var block_origin := Vector2(column, row) * BLOCK_SIZE
			var row_start := 250.0 if rng.randf() < 0.5 else 440.0
			var left_kind := "pumpkin" if rng.randf() < 0.5 else "shrub"
			var right_kind := "shrub" if left_kind == "pumpkin" else "pumpkin"
			var block_key := Vector2i(column, row)
			var left := {"kind": left_kind, "position": block_origin + Vector2(188 + rng.randf_range(0, 8), row_start + rng.randf_range(0, 100))}
			var right := {"kind": right_kind, "position": block_origin + Vector2(572 + rng.randf_range(0, 18), row_start + rng.randf_range(0, 100))}
			decorations.append(left)
			decorations.append(right)
			decorations_by_block.get_or_add(block_key, []).append(left)
			decorations_by_block.get_or_add(block_key, []).append(right)
	var cell_size := 112.0
	for column in ceili(MAP_SIZE.x / cell_size):
		for row in ceili(MAP_SIZE.y / cell_size):
			if rng.randf() >= 0.22:
				continue
			var center := Vector2(column, row) * cell_size + Vector2(rng.randf_range(0, cell_size), rng.randf_range(0, cell_size))
			var leaves: Array[Dictionary] = []
			for _leaf_index in rng.randi_range(2, 4):
				leaves.append({
					"offset": Vector2(rng.randf_range(-11, 11), rng.randf_range(-8, 8)),
					"rotation": rng.randf_range(0, TAU),
					"scale": rng.randf_range(0.62, 1.26),
					"color": [Color("9a4d39"), Color("ad6540"), Color("87423a"), Color("a15d36"), Color("b27b43")][rng.randi_range(0, 4)]
				})
			var cluster := {"position": center, "leaves": leaves}
			leaf_clusters.append(cluster)
			var block_key := Vector2i(clampi(floori(center.x / BLOCK_SIZE), 0, CITY_COLUMNS - 1), clampi(floori(center.y / BLOCK_SIZE), 0, CITY_ROWS - 1))
			leaf_clusters_by_block.get_or_add(block_key, []).append(cluster)
	queue_redraw()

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

func update_roof_occlusion(actors: Array[Node2D], view_rect: Rect2) -> void:
	var occluding: Array = []
	for actor in actors:
		if not is_instance_valid(actor):
			continue
		if world_object_is_always_front(actor):
			continue
		var position := actor.global_position
		var world_bounds := world_object_bounds(actor)
		var first_column := clampi(floori(world_bounds.position.x / BLOCK_SIZE), 0, CITY_COLUMNS - 1)
		var last_column := clampi(floori(world_bounds.end.x / BLOCK_SIZE), 0, CITY_COLUMNS - 1)
		var first_row := clampi(floori(world_bounds.position.y / BLOCK_SIZE), 0, CITY_ROWS - 1)
		var last_row := clampi(floori(world_bounds.end.y / BLOCK_SIZE), 0, CITY_ROWS - 1)
		var vehicle_type: Variant = actor.get("vehicle_type")
		var half_width := VEHICLE_OCCLUSION_HALF_WIDTH if vehicle_type != null and vehicle_type != "" and vehicle_type != "specter" else PEDESTRIAN_OCCLUSION_HALF_WIDTH
		var actor_kind: Variant = actor.get("kind")
		var rank_id: Variant = actor.get("rank_id")
		var is_pedestrian: bool = actor_kind == "kid" or (rank_id != null and (vehicle_type == "" or vehicle_type == "specter"))
		var is_actor := actor.get("health") != null
		var foot_y: float = position.y + actor_visual_foot_offset(actor) if is_actor else position.y
		var occlusion_y := foot_y
		for row in range(first_row, last_row + 1):
			for column in range(first_column, last_column + 1):
				for entry in buildings_by_block.get(Vector2i(column, row), []):
					var building: Rect2 = entry["rect"]
					var behind_building := building_occludes_actor(foot_y, position.x, half_width, building, is_pedestrian, true, occlusion_y)
					if not is_actor and not behind_building:
						behind_building = world_object_intersects_building(actor, building)
					if view_rect.intersects(roof_occlusion_rect(building)) and behind_building and not occluding.has(entry):
						occluding.append(entry)
	for entry in occluding_buildings:
		if not occluding.has(entry):
			roof_occluders[entry].visible = false
	for entry in occluding:
		if not occluding_buildings.has(entry):
			roof_occluders[entry].visible = true
	occluding_buildings = occluding

func is_position_blocked(position: Vector2, radius := PLAYER_COLLISION_RADIUS, foot_offset := PLAYER_FOOT_OFFSET) -> bool:
	return _is_position_blocked(position, radius, foot_offset, false)

func is_pedestrian_position_blocked(position: Vector2, radius := PLAYER_COLLISION_RADIUS, foot_offset := PLAYER_FOOT_OFFSET) -> bool:
	return _is_position_blocked(position, radius, foot_offset, true)

static func lamp_collision_rect(lamp: Vector2) -> Rect2:
	return Rect2(lamp + Vector2(0, LAMP_BASE_OFFSET) - LAMP_COLLISION_HALF_SIZE, LAMP_COLLISION_HALF_SIZE * 2.0)

# El borde del mapa se mide con los pies del peatón (círculo de colisión a `foot_offset` bajo el centro del sprite),
# igual que los edificios; medirlo con el centro dejaba salir a los personajes por abajo.
static func footprint_inside_map(position: Vector2, radius: float, foot_offset: float) -> bool:
	var foot := position + Vector2(0, foot_offset)
	return foot.x >= radius and foot.y >= radius and foot.x <= MAP_SIZE.x - radius and foot.y <= MAP_SIZE.y - radius

static func pedestrian_inside_map(position: Vector2) -> bool:
	return footprint_inside_map(position, PLAYER_COLLISION_RADIUS, PLAYER_FOOT_OFFSET)

func _is_position_blocked(position: Vector2, radius: float, foot_offset: float, pedestrian: bool) -> bool:
	if not footprint_inside_map(position, radius, foot_offset):
		return true
	var foot := position + Vector2(0, foot_offset)
	var query_radius := maxf(radius, LAMP_COLLISION_HALF_SIZE.x)
	var min_column := maxi(0, floori((foot.x - query_radius) / BLOCK_SIZE))
	var max_column := mini(CITY_COLUMNS - 1, floori((foot.x + query_radius) / BLOCK_SIZE))
	var min_row := maxi(0, floori((foot.y - query_radius) / BLOCK_SIZE))
	var max_row := mini(CITY_ROWS - 1, floori((foot.y + query_radius) / BLOCK_SIZE))
	var collision_bounds := pedestrian_bounds_by_block if pedestrian else building_bounds_by_block
	for row in range(min_row, max_row + 1):
		for column in range(min_column, max_column + 1):
			var key := Vector2i(column, row)
			for bounds: Rect2 in collision_bounds[key]:
				if circle_intersects_rect(foot, radius, bounds):
					return true
			for bounds: Rect2 in lamp_bounds_by_block[key]:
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
			for bounds: Rect2 in building_bounds_by_block[key]:
				if circle_intersects_rect(foot, collision_radius, bounds):
					return true
			for lamp in lamps_by_block.get(key, []):
				var lamp_center: Vector2 = lamp + Vector2(0, LAMP_BASE_OFFSET)
				if absf(foot.x - lamp_center.x) < LAMP_COLLISION_HALF_SIZE.x + lamp_padding_x and absf(foot.y - lamp_center.y) < LAMP_COLLISION_HALF_SIZE.y + lamp_padding_y:
					return true
	return false

func segment_intersects_building(start: Vector2, finish: Vector2, radius := 0.0, include_roof := false) -> bool:
	var query_min := Vector2(minf(start.x, finish.x) - radius, minf(start.y, finish.y) - radius)
	var query_max := Vector2(maxf(start.x, finish.x) + radius, maxf(start.y, finish.y) + radius)
	var min_column := maxi(0, floori(query_min.x / BLOCK_SIZE))
	var max_column := mini(CITY_COLUMNS - 1, floori(query_max.x / BLOCK_SIZE))
	var min_row := maxi(0, floori(query_min.y / BLOCK_SIZE))
	var max_row := mini(CITY_ROWS - 1, floori(query_max.y / BLOCK_SIZE))
	for row in range(min_row, max_row + 1):
		for column in range(min_column, max_column + 1):
			for entry in buildings_by_block.get(Vector2i(column, row), []):
				var bounds: Rect2 = (entry["rect"] if include_roof else building_collision_rect(entry["rect"])).grow(radius)
				if _segment_intersects_rect(start, finish, bounds):
					return true
	return false

func segment_length_to_building(start: Vector2, direction: Vector2, max_length: float, include_roof := true, radius := 0.0) -> float:
	if max_length <= 0.0:
		return 0.0
	var finish := start + direction * max_length
	if not segment_intersects_building(start, finish, radius, include_roof):
		return max_length
	var clear_length := 0.0
	var blocked_length := max_length
	for _iteration in 16:
		var middle := (clear_length + blocked_length) * 0.5
		if segment_intersects_building(start, start + direction * middle, radius, include_roof):
			blocked_length = middle
		else:
			clear_length = middle
	return clear_length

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
	var covered_bounds := Rect2(drawn_sector_bounds.position * int(BLOCK_SIZE), drawn_sector_bounds.size * int(BLOCK_SIZE))
	var exterior := covered_bounds.intersection(exterior_ground_rect())
	if not exterior.has_area():
		return
	draw_rect(exterior, EXTERIOR_COLOR)
	_draw_repeating_tile(EXTERIOR_FLOOR, exterior, Vector2(EXTERIOR_FLOOR_TILE, EXTERIOR_FLOOR_TILE))
	var city_view := covered_bounds.intersection(Rect2(Vector2.ZERO, MAP_SIZE))
	if city_view.has_area():
		var sectors := city_sector_bounds(city_view)
		for x in range(sectors.position.x, sectors.end.x):
			for y in range(sectors.position.y, sectors.end.y):
				_draw_sector_surface(Vector2i(x, y))
		for x in range(sectors.position.x, sectors.end.x):
			for y in range(sectors.position.y, sectors.end.y):
				_draw_sector_streets(Vector2i(x, y))
		_draw_sidewalks(covered_bounds)
		_draw_gardens(covered_bounds)
		_draw_autumn_leaves(covered_bounds)
		_draw_block_tint(sectors)
		_draw_lights(covered_bounds)
		_draw_houses_and_decorations(covered_bounds)
		_draw_terminal_streets(covered_bounds)
	_draw_map_boundary(covered_bounds)

func _draw_sector_surface(sector: Vector2i) -> void:
	var rect := Rect2(Vector2(sector) * BLOCK_SIZE, Vector2.ONE * BLOCK_SIZE)
	draw_rect(rect, Color("191827"))
	var asphalt := rect.intersection(asphalt_rect())
	if asphalt.has_area():
		_draw_repeating_tile(ASPHALT, asphalt, Vector2(256, 256))

func _draw_sector_streets(sector: Vector2i) -> void:
	for street_rect in sector_street_overlay_rects(sector):
		draw_rect(street_rect, STREET_OVERLAY_COLOR)

func _draw_terminal_streets(visible_rect: Rect2) -> void:
	for street in terminal_street_rects():
		var clipped := street.intersection(visible_rect)
		if not clipped.has_area():
			continue
		_draw_repeating_tile(ASPHALT, clipped, Vector2(256, 256))
		draw_rect(clipped, STREET_OVERLAY_COLOR)

func _draw_block_tint(sectors: Rect2i) -> void:
	for column in range(sectors.position.x, sectors.end.x):
		for row in range(sectors.position.y, sectors.end.y):
			var origin := Vector2(column, row) * BLOCK_SIZE
			var inset := Vector2(STREET_WIDTH + 9.0, STREET_WIDTH + 10.0)
			draw_rect(Rect2(origin + inset, Vector2.ONE * (BLOCK_SIZE - STREET_WIDTH - 20.0)), Color("62604a20"))

func _draw_map_boundary(visible_rect: Rect2) -> void:
	var top := Rect2(Vector2.ZERO, Vector2(MAP_SIZE.x, 5.0))
	var bottom := Rect2(Vector2(0.0, MAP_SIZE.y - 5.0), Vector2(MAP_SIZE.x, 5.0))
	var left := Rect2(Vector2.ZERO, Vector2(5.0, MAP_SIZE.y))
	var right := Rect2(Vector2(MAP_SIZE.x - 5.0, 0.0), Vector2(5.0, MAP_SIZE.y))
	for edge in [top, right, bottom, left]:
		if edge.intersects(visible_rect):
			var clipped: Rect2 = edge.intersection(visible_rect)
			if clipped.has_area():
				draw_rect(clipped, Color("77726d"))
	var amber := Color("d4a44c")
	_draw_dashed_edge(Vector2(3.0, 3.0), Vector2(MAP_SIZE.x - 3.0, 3.0), amber, visible_rect)
	_draw_dashed_edge(Vector2(MAP_SIZE.x - 3.0, 3.0), Vector2(MAP_SIZE.x - 3.0, MAP_SIZE.y - 3.0), amber, visible_rect)
	_draw_dashed_edge(Vector2(MAP_SIZE.x - 3.0, MAP_SIZE.y - 3.0), Vector2(3.0, MAP_SIZE.y - 3.0), amber, visible_rect)
	_draw_dashed_edge(Vector2(3.0, MAP_SIZE.y - 3.0), Vector2(3.0, 3.0), amber, visible_rect)

func _draw_dashed_edge(from: Vector2, to: Vector2, color: Color, visible_rect: Rect2) -> void:
	if is_equal_approx(from.y, to.y):
		if from.y < visible_rect.position.y or from.y > visible_rect.end.y:
			return
		var start_x := maxf(minf(from.x, to.x), visible_rect.position.x)
		var end_x := minf(maxf(from.x, to.x), visible_rect.end.x)
		if start_x >= end_x:
			return
		from.x = start_x
		to.x = end_x
	else:
		if from.x < visible_rect.position.x or from.x > visible_rect.end.x:
			return
		var start_y := maxf(minf(from.y, to.y), visible_rect.position.y)
		var end_y := minf(maxf(from.y, to.y), visible_rect.end.y)
		if start_y >= end_y:
			return
		from.y = start_y
		to.y = end_y
	var length := from.distance_to(to)
	var direction := from.direction_to(to)
	var travelled := 0.0
	while travelled < length:
		draw_line(from + direction * travelled, from + direction * minf(travelled + 20.0, length), color, 2.0)
		travelled += 54.0

func _draw_sidewalks(visible_rect: Rect2) -> void:
	var tile_size := Vector2(64, 64)
	for column in range(CITY_COLUMNS + 1):
		for row in CITY_ROWS:
			for side in 2:
				var band := sidewalk_band_rect(column, row, false, side)
				if not sidewalk_piece_is_inside_map(band) or not band.intersects(visible_rect):
					continue
				_draw_repeating_tile(SIDEWALK, band.intersection(visible_rect), tile_size)
				var edge := Rect2(band.end.x - 3.0 if side == 0 else band.position.x, band.position.y, 3.0, band.size.y)
				if edge.intersects(visible_rect):
					draw_rect(edge.intersection(visible_rect), Color(0.63, 0.57, 0.50, 0.44))
	for row in range(CITY_ROWS + 1):
		for column in CITY_COLUMNS:
			for side in 2:
				var band := sidewalk_band_rect(row, column, true, side)
				if not sidewalk_piece_is_inside_map(band) or not band.intersects(visible_rect):
					continue
				_draw_repeating_tile(SIDEWALK, band.intersection(visible_rect), tile_size)
				var edge := Rect2(band.position.x, band.end.y - 3.0 if side == 0 else band.position.y, band.size.x, 3.0)
				if edge.intersects(visible_rect):
					draw_rect(edge.intersection(visible_rect), Color(0.63, 0.57, 0.50, 0.44))
	for column in range(CITY_COLUMNS + 1):
		for row in range(CITY_ROWS + 1):
			for corner in sidewalk_corner_tiles(column, row):
				var position: Vector2 = corner["position"]
				var index: int = int(corner["index"])
				var corner_rect := Rect2(position, Vector2(SIDEWALK_CORNER_SIZE, SIDEWALK_CORNER_SIZE))
				if not sidewalk_piece_is_inside_map(corner_rect) or not corner_rect.intersects(visible_rect):
					continue
				draw_texture_rect_region(SIDEWALK_CORNERS, corner_rect, sidewalk_corner_atlas_region(index))

func _draw_repeating_tile(texture: Texture2D, area: Rect2, tile_size: Vector2) -> void:
	var start_x := floori(area.position.x / tile_size.x) * int(tile_size.x)
	var start_y := floori(area.position.y / tile_size.y) * int(tile_size.y)
	for x in range(start_x, ceili(area.end.x), int(tile_size.x)):
		for y in range(start_y, ceili(area.end.y), int(tile_size.y)):
			var tile_rect := Rect2(x, y, tile_size.x, tile_size.y)
			if area.intersects(tile_rect):
				var visible_rect := tile_rect.intersection(area)
				var source_rect := repeating_tile_source_rect(Vector2(texture.get_size()), tile_rect, visible_rect)
				draw_texture_rect_region(texture, visible_rect, source_rect)

func _draw_gardens(visible_rect: Rect2) -> void:
	for garden: Rect2 in visible_block_entries(gardens_by_block, visible_rect):
		if garden.intersects(visible_rect):
			draw_texture_rect(GARDEN_GRASS, garden, false, Color(0.72, 0.78, 0.72, 1))

func _draw_autumn_leaves(visible_rect: Rect2) -> void:
	if not autumn_leaves_enabled:
		return
	var leaf_shape := PackedVector2Array([Vector2(0, -4.5), Vector2(3.5, -1.5), Vector2(4, 0), Vector2(2.5, 3.5), Vector2(0, 5), Vector2(-3.5, 2), Vector2(-1.5, -2.5)])
	for cluster: Dictionary in visible_block_entries(leaf_clusters_by_block, visible_rect.grow(20.0)):
		var cluster_position: Vector2 = cluster["position"]
		if not visible_rect.grow(20.0).has_point(cluster_position):
			continue
		for leaf in cluster["leaves"]:
			var leaf_position: Vector2 = cluster_position + leaf["offset"]
			var leaf_scale: float = leaf["scale"]
			draw_set_transform(leaf_position, leaf["rotation"], Vector2.ONE * leaf_scale)
			draw_colored_polygon(leaf_shape, leaf["color"])
			draw_line(Vector2(0, -3.5), Vector2(0, 4), Color(0.286, 0.176, 0.204, 0.33), 0.75, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_lights(visible_rect: Rect2) -> void:
	for lamp: Vector2 in visible_block_entries(lamps_by_block, visible_rect.grow(82.0)):
		var glow_size := Vector2(164, 164)
		var glow_rect := Rect2(lamp - glow_size / 2.0, glow_size)
		if glow_rect.intersects(visible_rect):
			var glow_color := Color(1, 1, 1, lamp_glow_brightness)
			draw_texture_rect(lamp_glow, glow_rect, false, glow_color)

func _draw_houses_and_decorations(visible_rect: Rect2) -> void:
	for entry: Dictionary in visible_block_entries(buildings_by_block, visible_rect):
		if not entry["rect"].intersects(visible_rect):
			continue
		var facade: int = entry["facade"]
		var source := SpriteFit.atlas_region(HOUSES, 2, 2, facade)
		_draw_atlas_fit(HOUSES, source, entry["rect"])
	for decoration: Dictionary in visible_block_entries(decorations_by_block, visible_rect):
		var decoration_position: Vector2 = decoration["position"]
		if not visible_rect.has_point(decoration_position):
			continue
		var index := 2 if decoration["kind"] == "pumpkin" else 3
		var source := SpriteFit.atlas_region(PROPS, 2, 2, index)
		var size := Vector2(42, 34) if index == 2 else Vector2(46, 36)
		_draw_atlas_fit(PROPS, source, Rect2(decoration_position - size / 2, size))

func _draw_atlas_fit(texture: Texture2D, atlas_region: Rect2i, destination: Rect2) -> void:
	var bounds := SpriteFit.opaque_bounds(texture, atlas_region)
	if bounds.size.x <= 0 or bounds.size.y <= 0:
		return
	draw_texture_rect_region(texture, SpriteFit.fitted_rect(bounds, destination), Rect2(bounds))
