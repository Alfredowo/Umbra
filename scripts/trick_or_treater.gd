extends Node2D

const MONSTER_ATLAS := preload("res://assets/sprites/monster-walk-atlas.webp")
const NPC_ATLAS := preload("res://assets/sprites/npc-walk-atlas.webp")
const UI_ATLAS := preload("res://assets/sprites/game-ui-atlas.webp")
const ActorVisuals := preload("res://scripts/actor_visuals.gd")

const WALK_SPEED := 34.0
const COLLISION_RADIUS := 26.0
const FOOT_OFFSET := 14.0
const BLOCK_SIZE := 640.0

const SPACING := 30.0
var navigation: AStarGrid2D
var route := PackedVector2Array()
var route_target := Vector2.INF

func _ready() -> void:
	add_to_group("walking_kids")

var kind := "kid"
var city_world: CityWorld
var game
var home_building: Dictionary
var visit_building: Dictionary
var previous_building: Dictionary
var visit_position := Vector2.ZERO
var home_position := Vector2.ZERO
var house_wait := 0.0
var waiting_at_house := true
var going_home := false
var emerging_timer := 0.55
var monster_variant := 0
var health := 1
var max_health := 1
var actor_radius := 12.0
var animation_time := 0.0
var moving := false
var reality_flash_reveal := 0.0

static func building_exit(building: Dictionary) -> Vector2:
	var rect: Rect2 = building["rect"]
	return rect.position + Vector2(rect.size.x / 2.0, rect.size.y + 29.0)

static func should_drop_knife(roll: float) -> bool:
	return roll < 0.14

static func visual_sprite_size(revealed_child: bool) -> Vector2:
	return Vector2(36, 44) if revealed_child else Vector2(43, 47)

static func choose_home_building(buildings: Array[Dictionary], visit: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var measured: Array[Dictionary] = []
	var visit_exit := building_exit(visit)
	for building in buildings:
		if building == visit or building["shop"]:
			continue
		var distance := building_exit(building).distance_to(visit_exit)
		measured.append({"building": building, "distance": distance})
	var distant := measured.filter(func(entry: Dictionary) -> bool: return entry["distance"] >= BLOCK_SIZE * 2.0)
	var nearby_distant := distant.filter(func(entry: Dictionary) -> bool: return entry["distance"] <= BLOCK_SIZE * 4.0)
	var choices: Array = nearby_distant if not nearby_distant.is_empty() else distant
	if not choices.is_empty():
		return choices[rng.randi_range(0, choices.size() - 1)]["building"]
	measured.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["distance"] > b["distance"])
	return measured[0]["building"] if not measured.is_empty() else visit

static func choose_next_building(buildings: Array[Dictionary], current: Dictionary, previous: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var measured: Array[Dictionary] = []
	var current_exit := building_exit(current)
	for building in buildings:
		if building == current or building == previous:
			continue
		var distance := building_exit(building).distance_to(current_exit)
		if distance <= BLOCK_SIZE * 2.0:
			measured.append({"building": building, "distance": distance})
	measured.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["distance"] < b["distance"])
	if measured.size() > 6:
		measured.resize(6)
	return measured[rng.randi_range(0, measured.size() - 1)]["building"] if not measured.is_empty() else current

func configure(world: CityWorld, owner, visit: Dictionary, home: Dictionary, offset: Vector2, variant: int, rng: RandomNumberGenerator) -> void:
	city_world = world
	game = owner
	visit_building = visit
	home_building = home
	position = building_exit(visit) + offset
	visit_position = building_exit(visit)
	home_position = building_exit(home) - Vector2(0, 12)
	house_wait = rng.randf_range(2.0, 5.0)
	monster_variant = variant

func take_damage(amount: int) -> bool:
	health = maxi(0, health - amount)
	return health == 0

func can_be_auto_aimed() -> bool:
	return health > 0 and emerging_timer <= 0.0

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	delta = game.get_world_delta(delta)
	animation_time += delta * 1000.0
	emerging_timer = maxf(0.0, emerging_timer - delta)
	if game.alerted:
		going_home = true
	if going_home:
		if global_position.distance_to(home_position) < 16.0:
			game.remove_kid(self)
			return
		moving = true
		_move_toward(home_position, WALK_SPEED * 1.35 * delta)
	elif waiting_at_house:
		house_wait -= delta
		moving = false
		if house_wait <= 0.0:
			previous_building = visit_building
			visit_building = choose_next_building(city_world.buildings, visit_building, previous_building, game.rng)
			visit_position = building_exit(visit_building)
			waiting_at_house = false
	else:
		if global_position.distance_to(visit_position) < 16.0:
			waiting_at_house = true
			house_wait = game.rng.randf_range(2.0, 5.0)
			moving = false
		else:
			moving = true
			_move_toward(visit_position, WALK_SPEED * delta)
	_separate_neighbors(WALK_SPEED * delta)
	queue_redraw()

func _blocked(point: Vector2) -> bool:
	return city_world.is_actor_position_blocked(point, FOOT_OFFSET, COLLISION_RADIUS, 12.0, 14.0, 35.0)

func _separate_neighbors(step: float) -> void:
	for other in get_tree().get_nodes_in_group("walking_kids"):
		if other == self or other.health <= 0:
			continue
		var away: Vector2 = global_position - other.global_position
		var distance := away.length()
		if distance >= SPACING:
			continue
		if distance < 0.001:
			away = Vector2.RIGHT if get_instance_id() < other.get_instance_id() else Vector2.LEFT
		var candidate := global_position + away.normalized() * minf(step, (SPACING - distance) * 0.5)
		if not _blocked(candidate):
			global_position = candidate

func _move_toward(target: Vector2, max_step: float) -> void:
	if navigation == null:
		# Share the static collision grid between children in the same city.
		if city_world.has_meta("kid_navigation"):
			navigation = city_world.get_meta("kid_navigation")
		else:
			navigation = AStarGrid2D.new()
			navigation.region = Rect2i(0, 0, 320, 240)
			navigation.cell_size = Vector2(16, 16)
			navigation.offset = Vector2(8, 8)
			navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
			navigation.update()
			for x in range(320):
				for y in range(240):
					navigation.set_point_solid(Vector2i(x, y), _blocked(Vector2(x * 16 + 8, y * 16 + 8)))
			city_world.set_meta("kid_navigation", navigation)
	if route_target != target:
		route_target = target
		route = navigation.get_point_path(Vector2i(global_position / 16.0), Vector2i(target / 16.0))
	while not route.is_empty() and global_position.distance_to(route[0]) < 3.0:
		route.remove_at(0)
	var waypoint := target if route.is_empty() else route[0]
	var direct_clear := true
	var direct_distance := global_position.distance_to(target)
	for sample in range(1, ceili(direct_distance / 8.0) + 1):
		if _blocked(global_position.lerp(target, minf(1.0, sample * 8.0 / maxf(1.0, direct_distance)))):
			direct_clear = false
			break
	if direct_clear:
		waypoint = target
	var offset := waypoint - global_position
	var direction := offset.normalized()
	# All walkers pass on their right; opposing traffic chooses opposite world sides.
	for other in get_tree().get_nodes_in_group("walking_kids"):
		if other == self or other.health <= 0:
			continue
		var relative: Vector2 = other.global_position - global_position
		if relative.length() < SPACING + 16.0 and relative.dot(direction) > 0.0:
			direction = (direction + direction.rotated(PI / 2.0) * 1.5).normalized()
			break
	var candidate := global_position + direction * minf(max_step, offset.length())
	var allowed := not _blocked(candidate)
	for other in get_tree().get_nodes_in_group("walking_kids"):
		if other != self and other.health > 0 and candidate.distance_to(other.global_position) < SPACING and candidate.distance_to(other.global_position) < global_position.distance_to(other.global_position):
			allowed = false
	if allowed:
		global_position = candidate
	_separate_neighbors(max_step)

func _draw() -> void:
	var frame := int(animation_time / 125.0) % 4 if moving else 0
	var alpha := 0.62 + 0.38 * (1.0 - emerging_timer / 0.55) if emerging_timer > 0.0 else 1.0
	var monster_cell := MONSTER_ATLAS.get_size() / 4
	var monster_source := Rect2(Vector2(frame, monster_variant) * monster_cell, monster_cell)
	var shadow_cell := UI_ATLAS.get_size() / 4
	var shadow_source := Rect2(Vector2(2, 2) * shadow_cell, shadow_cell)
	draw_texture_rect_region(UI_ATLAS, ActorVisuals.shadow_rect(ActorVisuals.shadow_size("")), shadow_source, Color(1, 1, 1, alpha))
	var reveal := clampf(reality_flash_reveal, 0.0, 1.0)
	if reveal < 1.0:
		var monster_size := visual_sprite_size(false)
		draw_texture_rect_region(MONSTER_ATLAS, ActorVisuals.pedestrian_sprite_rect(monster_size), monster_source, Color(1, 1, 1, alpha * (1.0 - reveal)))
	if reveal > 0.0:
		var child_cell := NPC_ATLAS.get_size() / 4
		var child_source := Rect2(Vector2(frame, 1) * child_cell, child_cell)
		var child_size := visual_sprite_size(true)
		draw_texture_rect_region(NPC_ATLAS, ActorVisuals.pedestrian_sprite_rect(child_size), child_source, Color(1, 1, 1, alpha * reveal))
	ActorVisuals.draw_health_bar(self, "", health, max_health)
