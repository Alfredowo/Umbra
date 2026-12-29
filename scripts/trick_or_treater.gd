extends Node2D

const MONSTER_ATLAS := preload("res://assets/sprites/monster-walk-atlas.webp")
const NPC_ATLAS := preload("res://assets/sprites/npc-walk-atlas.webp")
const UI_ATLAS := preload("res://assets/sprites/game-ui-atlas.webp")
const ActorVisuals := preload("res://scripts/actor_visuals.gd")

const WALK_SPEED := 34.0
const FLEE_SPEED := WALK_SPEED * 1.7
const ATTACK_PUSH_SPEED := 150.0
const ATTACK_PUSH_DECELERATION := 850.0
const ATTACK_PUSH_MAX_SPEED := 175.0
const ATTACK_DEATH_PUSH_DURATION := 0.16
const COLLISION_RADIUS := CityWorld.PLAYER_COLLISION_RADIUS
const FOOT_OFFSET := CityWorld.PLAYER_FOOT_OFFSET
const BLOCK_SIZE := 640.0

const SPACING := 30.0
const MIN_CROWD_SEPARATION := 18.0
const CROWD_COLLISION_LAYER := 8
const CROWD_SIDESTEP_DISTANCE := SPACING * 0.7
const CROWD_SIDESTEP_SPEED := WALK_SPEED * 1.5
const NAV_CELL_SIZE := 16.0
const PATH_SAMPLE_STEP := 8.0
const HOME_ARRIVAL_RADIUS := 4.0
# Al acercarse a su casa a esta distancia, un niño o grupo comprueba si ya hay otro esperando en ella.
const OCCUPIED_CHECK_DISTANCE := 140.0
const OCCUPIED_DOOR_RADIUS := 80.0
const HOME_FADE_DURATION := 0.48
const PLAYER_AVOID_RADIUS := 54.0
const PLAYER_HOME_BLOCK_RADIUS := 58.0
const FLEE_RETREAT_DISTANCE := 76.0
const GROUP_DOOR_SPACING := 34.0
const FOOT := Vector2(0, FOOT_OFFSET)
var navigation: AStarGrid2D
var route := PackedVector2Array()
var route_target := Vector2.INF
var route_goal := Vector2.INF
var path_blocked_sample := 0
var crowd_area: Area2D
var crowd_sidestep_direction := Vector2.ZERO
var crowd_sidestep_remaining := 0.0
var group_state: Dictionary = {}
var group_offset_x := 0.0
var group_leader := false
var fleeing_home := false
var home_fade_timer := 0.0
var retreating_from_player := false
var retreat_target := Vector2.ZERO
var waiting_for_player_to_clear_home := false
var blocked_home_target := Vector2.ZERO
var pending_physics_delta := 0.0
var last_movement_frame := -1000000
var attack_push_velocity := Vector2.ZERO
var attack_death_push_timer := 0.0
var distant_physics_phase := 0

func _ready() -> void:
	add_to_group("walking_kids")
	set_notify_local_transform(true)
	if game != null:
		game.register_actor_spatial_index(self)
		distant_physics_phase = get_instance_id() % game.DISTANT_ACTOR_TICK_INTERVAL
	crowd_area = Area2D.new()
	crowd_area.name = "CrowdCollision"
	crowd_area.collision_layer = CROWD_COLLISION_LAYER
	crowd_area.collision_mask = CROWD_COLLISION_LAYER
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = SPACING * 0.5
	shape.shape = circle
	crowd_area.add_child(shape)
	add_child(crowd_area)
	crowd_area.area_entered.connect(_on_crowd_area_entered)

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and game != null and is_inside_tree():
		game.update_actor_spatial_index(self)

func _exit_tree() -> void:
	if game != null:
		game.unregister_actor_spatial_index(self)

func _on_crowd_area_entered(area: Area2D) -> void:
	var other := area.get_parent() as Node2D
	if other != null and other != self and other.is_in_group("walking_kids"):
		_handle_crowd_collision(other)

func _handle_crowd_collision(other: Node2D) -> void:
	if other == null or crowd_sidestep_remaining > 0.0:
		return
	var distance := global_position.distance_to(other.global_position)
	var either_waiting: bool = (waiting_at_house and not going_home) or (other.get("waiting_at_house") == true and other.get("going_home") != true)
	if either_waiting and distance >= MIN_CROWD_SEPARATION:
		return
	var self_goes_first := get_instance_id() < other.get_instance_id()
	var first_position := global_position if self_goes_first else other.global_position
	var second_position := other.global_position if self_goes_first else global_position
	var axis := second_position - first_position
	if axis.length_squared() < 0.001:
		axis = Vector2.RIGHT
	else:
		axis = axis.normalized()
	var side := axis.orthogonal()
	if not self_goes_first:
		side = -side
	if city_world != null and _blocked(global_position + side * CROWD_SIDESTEP_DISTANCE):
		side = -side
		if _blocked(global_position + side * CROWD_SIDESTEP_DISTANCE):
			return
	crowd_sidestep_direction = side
	crowd_sidestep_remaining = CROWD_SIDESTEP_DISTANCE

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
	var facade := int(building.get("facade", -1))
	var door_ratios := [0.68, 0.68, 0.55, 0.70]
	var door_ratio: float = door_ratios[facade] if facade >= 0 and facade < door_ratios.size() else 0.5
	return rect.position + Vector2(rect.size.x * door_ratio, rect.size.y + 29.0)

static func should_drop_knife(roll: float) -> bool:
	return roll < 0.14

static func visual_sprite_size(revealed_child: bool) -> Vector2:
	return Vector2(36, 44) if revealed_child else Vector2(43, 47)

static func is_inside_view(position: Vector2, center: Vector2, view_size: Vector2) -> bool:
	var offset := position - center
	return absf(offset.x) <= view_size.x * 0.5 and absf(offset.y) <= view_size.y * 0.5

static func can_enter_home(distance_to_door: float) -> bool:
	return distance_to_door <= HOME_ARRIVAL_RADIUS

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

static func choose_next_building(buildings: Array[Dictionary], current: Dictionary, previous: Dictionary, rng: RandomNumberGenerator, excluded: Array = []) -> Dictionary:
	var measured: Array[Dictionary] = []
	var current_exit := building_exit(current)
	for building in buildings:
		if building == current or building == previous or excluded.has(building):
			continue
		var distance := building_exit(building).distance_to(current_exit)
		if distance <= BLOCK_SIZE * 2.0:
			measured.append({"building": building, "distance": distance})
	measured.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["distance"] < b["distance"])
	if measured.size() > 6:
		measured.resize(6)
	return measured[rng.randi_range(0, measured.size() - 1)]["building"] if not measured.is_empty() else current

func configure(world: CityWorld, owner, visit: Dictionary, home: Dictionary, offset: Vector2, variant: int, rng: RandomNumberGenerator, shared_group: Dictionary = {}, member_index := 0, member_count := 1, is_group_leader := false) -> void:
	city_world = world
	game = owner
	visit_building = visit
	home_building = home
	position = building_exit(visit) + offset
	group_state = shared_group
	group_leader = is_group_leader
	if not group_state.is_empty():
		var members: Array = group_state.get("members", [])
		members.append(self)
		group_state["members"] = members
	group_offset_x = (float(member_index) - float(member_count - 1) * 0.5) * GROUP_DOOR_SPACING
	visit_position = _door_position(visit)
	home_position = building_exit(home)
	position = visit_position
	house_wait = rng.randf_range(2.0, 5.0)
	monster_variant = variant

func start_fleeing(player_position: Vector2) -> void:
	if fleeing_home:
		return
	_start_returning_home()
	retreat_target = _choose_retreat_target(player_position, FLEE_RETREAT_DISTANCE)
	retreating_from_player = true

func start_returning_home() -> void:
	if fleeing_home:
		return
	_start_returning_home()
	retreating_from_player = false
	retreat_target = Vector2.ZERO

func _start_returning_home() -> void:
	fleeing_home = true
	going_home = true
	waiting_at_house = false
	crowd_sidestep_remaining = 0.0
	crowd_sidestep_direction = Vector2.ZERO

func take_damage(amount: int) -> bool:
	health = maxi(0, health - amount)
	queue_redraw()
	return health == 0

func apply_attack_push(source_position: Vector2) -> void:
	var push_direction := global_position - source_position
	if push_direction.is_zero_approx():
		return
	attack_push_velocity = (attack_push_velocity + push_direction.normalized() * ATTACK_PUSH_SPEED).limit_length(ATTACK_PUSH_MAX_SPEED)

func begin_attack_death_push() -> void:
	attack_death_push_timer = ATTACK_DEATH_PUSH_DURATION

func can_be_auto_aimed() -> bool:
	return health > 0 and emerging_timer <= 0.0

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	pending_physics_delta += game.get_world_delta(delta)
	if health > 0 and not fleeing_home and game.should_defer_actor_physics(global_position, distant_physics_phase, self):
		return
	delta = pending_physics_delta
	pending_physics_delta = 0.0
	if health <= 0:
		attack_death_push_timer -= delta
		_apply_attack_push_motion(delta)
		if attack_death_push_timer <= 0.0:
			queue_free()
		return
	if not attack_push_velocity.is_zero_approx():
		_apply_attack_push_motion(delta)
	var previous_frame := _animation_frame()
	var was_emerging := emerging_timer > 0.0
	animation_time += delta * 1000.0
	emerging_timer = maxf(0.0, emerging_timer - delta)
	if fleeing_home:
		going_home = true
	if going_home and global_position.distance_to(home_position) <= OCCUPIED_CHECK_DISTANCE:
		_ask_visitors_to_clear_home()
	if _advance_crowd_sidestep(delta):
		moving = true
	elif going_home:
		var player_position: Vector2 = game.player.global_position
		if retreating_from_player and _player_blocks_home_route(player_position):
			if not waiting_for_player_to_clear_home:
				waiting_for_player_to_clear_home = true
				blocked_home_target = _choose_retreat_target(player_position, FLEE_RETREAT_DISTANCE)
			if global_position.distance_to(blocked_home_target) > HOME_ARRIVAL_RADIUS:
				moving = true
				_move_toward(blocked_home_target, FLEE_SPEED * delta)
			else:
				moving = false
			_queue_animation_redraw(previous_frame, was_emerging)
			return
		waiting_for_player_to_clear_home = false
		blocked_home_target = Vector2.ZERO
		if retreating_from_player:
			if global_position.distance_to(retreat_target) <= HOME_ARRIVAL_RADIUS:
				retreating_from_player = false
			else:
				moving = true
				_move_toward(retreat_target, FLEE_SPEED * delta)
				_queue_animation_redraw(previous_frame, was_emerging)
				return
		if can_enter_home(global_position.distance_to(home_position)):
			home_fade_timer += delta
			moving = false
			queue_redraw()
			if home_fade_timer >= HOME_FADE_DURATION:
				game.remove_kid(self)
			return
		home_fade_timer = 0.0
		moving = true
		_move_toward_while_avoiding_player(home_position, delta)
	elif not group_state.is_empty():
		_advance_group_routine(delta)
	elif waiting_at_house:
		moving = false
		house_wait -= delta
		if house_wait <= 0.0:
			if group_state.is_empty() or group_leader:
				var from_building: Dictionary = group_state.get("visit_building", visit_building)
				var old_building: Dictionary = group_state.get("previous_building", previous_building)
				var next_building := _choose_next_visit(from_building, old_building)
				if not group_state.is_empty():
					group_state["previous_building"] = from_building
					group_state["visit_building"] = next_building
				previous_building = from_building
				visit_building = next_building
			else:
				visit_building = group_state.get("visit_building", visit_building)
				previous_building = group_state.get("previous_building", previous_building)
			visit_position = _door_position(visit_building)
			waiting_at_house = false
	else:
		_try_leave_occupied_house()
		if global_position.distance_to(visit_position) <= HOME_ARRIVAL_RADIUS:
			global_position = visit_position
			crowd_sidestep_remaining = 0.0
			crowd_sidestep_direction = Vector2.ZERO
			waiting_at_house = true
			house_wait = game.rng.randf_range(2.0, 5.0)
			moving = false
		else:
			moving = true
			_move_toward(visit_position, WALK_SPEED * delta)
	_queue_animation_redraw(previous_frame, was_emerging)

func _advance_crowd_sidestep(delta: float) -> bool:
	if crowd_sidestep_remaining <= 0.0:
		return false
	var step_distance := minf(crowd_sidestep_remaining, CROWD_SIDESTEP_SPEED * delta)
	var candidate := global_position + crowd_sidestep_direction * step_distance
	if city_world != null and _blocked(candidate):
		crowd_sidestep_remaining = 0.0
		crowd_sidestep_direction = Vector2.ZERO
		return false
	var applied_step := candidate - global_position
	if game != null:
		applied_step = game.move_enemy_with_collision(self, applied_step)
	else:
		global_position = candidate
	if applied_step.length_squared() <= 0.0001:
		crowd_sidestep_remaining = 0.0
		crowd_sidestep_direction = Vector2.ZERO
		return false
	crowd_sidestep_remaining = maxf(0.0, crowd_sidestep_remaining - applied_step.length())
	if crowd_sidestep_remaining == 0.0:
		crowd_sidestep_direction = Vector2.ZERO
	return true

func _blocked(point: Vector2) -> bool:
	return city_world.is_pedestrian_position_blocked(point, COLLISION_RADIUS, FOOT_OFFSET)

func _direct_path_is_clear(start: Vector2, target: Vector2) -> bool:
	var distance := start.distance_to(target)
	if distance == 0.0:
		return true
	var sample_count := ceili(distance / PATH_SAMPLE_STEP)
	# Recheck the previous obstruction at its current sample position.
	if path_blocked_sample > 0 and path_blocked_sample <= sample_count:
		if _blocked(_path_sample(start, target, distance, path_blocked_sample)):
			return false
	path_blocked_sample = 0
	var first := _path_sample(start, target, distance, 1)
	if not CityWorld.pedestrian_inside_map(first) or not CityWorld.pedestrian_inside_map(target):
		return false
	var foot_start := start + FOOT
	var foot_target := target + FOOT
	var path_bounds := Rect2(foot_start.min(foot_target), (foot_target - foot_start).abs()).grow(0.01)
	var low := path_bounds.position / BLOCK_SIZE
	var high := path_bounds.end / BLOCK_SIZE
	# All expanded obstacles stay within their respective city blocks.
	for y in range(maxi(0, floori(low.y)), mini(CityWorld.CITY_ROWS - 1, floori(high.y)) + 1):
		for x in range(maxi(0, floori(low.x)), mini(CityWorld.CITY_COLUMNS - 1, floori(high.x)) + 1):
			var key := Vector2i(x, y)
			for bounds: Rect2 in city_world.pedestrian_bounds_by_block[key]:
				path_blocked_sample = _find_blocked_sample(start, target, distance, path_bounds, bounds, COLLISION_RADIUS)
				if path_blocked_sample > 0:
					return false
			for bounds: Rect2 in city_world.lamp_bounds_by_block[key]:
				path_blocked_sample = _find_blocked_sample(start, target, distance, path_bounds, bounds, 0.0)
				if path_blocked_sample > 0:
					return false
	return true

static func _path_sample(start: Vector2, target: Vector2, distance: float, index: int) -> Vector2:
	return start.lerp(target, minf(1.0, index * PATH_SAMPLE_STEP / maxf(1.0, distance)))

static func _find_blocked_sample(start: Vector2, target: Vector2, distance: float, path_bounds: Rect2, bounds: Rect2, radius: float) -> int:
	var broad_bounds := bounds.grow(radius)
	if not path_bounds.intersects(broad_bounds):
		return 0
	broad_bounds = broad_bounds.grow(0.01)
	var foot_start := start + FOOT
	# Restrict the original sample sequence to the obstacle's projected interval.
	var axis := 0 if absf(target.x - start.x) > absf(target.y - start.y) else 1
	var stride := (target[axis] - start[axis]) * PATH_SAMPLE_STEP / maxf(1.0, distance)
	var a := (broad_bounds.position[axis] - foot_start[axis]) / stride
	var b := (broad_bounds.end[axis] - foot_start[axis]) / stride
	var first := maxi(1, floori(minf(a, b)))
	var last := mini(ceili(distance / PATH_SAMPLE_STEP), ceili(maxf(a, b)))
	for sample in range(first, last + 1):
		var foot := _path_sample(start, target, distance, sample) + FOOT
		if _obstacle_contains_foot(bounds, radius, foot):
			return sample
	return 0

static func _obstacle_contains_foot(bounds: Rect2, radius: float, foot: Vector2) -> bool:
	if radius > 0.0:
		return CityWorld.circle_intersects_rect(foot, radius, bounds)
	return bounds.has_point(foot)

func _build_navigation() -> AStarGrid2D:
	var grid := AStarGrid2D.new()
	grid.region = Rect2i(Vector2i.ZERO, Vector2i(CityWorld.MAP_SIZE / NAV_CELL_SIZE))
	grid.cell_size = Vector2.ONE * NAV_CELL_SIZE
	grid.offset = grid.cell_size * 0.5
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	var width := grid.region.size.x
	var height := grid.region.size.y
	# Son sólidas las celdas cuyos pies quedarían fuera del mapa; solo pueden ser las filas y columnas de los bordes.
	for x in width:
		for y in [0, 1, 2, height - 3, height - 2, height - 1]:
			if not CityWorld.pedestrian_inside_map(grid.get_point_position(Vector2i(x, y))):
				grid.set_point_solid(Vector2i(x, y), true)
	for y in height:
		for x in [0, 1, 2, width - 3, width - 2, width - 1]:
			if not CityWorld.pedestrian_inside_map(grid.get_point_position(Vector2i(x, y))):
				grid.set_point_solid(Vector2i(x, y), true)
	for entry in city_world.buildings:
		_mark_navigation_cells(grid, CityWorld.pedestrian_building_collision_rect(entry["rect"]), COLLISION_RADIUS)
	for lamp in city_world.lamps:
		_mark_navigation_cells(grid, CityWorld.lamp_collision_rect(lamp), 0.0)
	return grid

static func _mark_navigation_cells(grid: AStarGrid2D, bounds: Rect2, radius: float) -> void:
	var foot_bounds := bounds.grow(radius)
	var low := Vector2i(((foot_bounds.position - FOOT) / NAV_CELL_SIZE).floor()).max(Vector2i.ZERO)
	var high := Vector2i(((foot_bounds.end - FOOT) / NAV_CELL_SIZE).floor()).min(grid.region.end - Vector2i.ONE)
	for y in range(low.y, high.y + 1):
		for x in range(low.x, high.x + 1):
			var cell := Vector2i(x, y)
			if _obstacle_contains_foot(bounds, radius, grid.get_point_position(cell) + FOOT):
				grid.set_point_solid(cell, true)

func _apply_attack_push_motion(delta: float) -> void:
	if attack_push_velocity.is_zero_approx():
		return
	var push_step := attack_push_velocity * delta
	if not _blocked(global_position + push_step):
		global_position += push_step
	else:
		attack_push_velocity = Vector2.ZERO
	attack_push_velocity = attack_push_velocity.move_toward(Vector2.ZERO, ATTACK_PUSH_DECELERATION * delta)

func _move_toward(target: Vector2, max_step: float) -> void:
	if navigation == null:
		navigation = _get_navigation()
	if route_target != target:
		route_target = target
		path_blocked_sample = 0
		var start_cell := Vector2i(global_position / NAV_CELL_SIZE)
		var start_point := global_position
		if navigation.is_point_solid(start_cell):
			start_point = _nearest_navigation_point(global_position)
		var target_cell := Vector2i(target / NAV_CELL_SIZE)
		route_goal = target if not navigation.is_point_solid(target_cell) and not _blocked(target) else _nearest_navigation_point(target, target)
		if start_point.is_finite() and route_goal.is_finite():
			route = navigation.get_point_path(Vector2i(start_point / NAV_CELL_SIZE), Vector2i(route_goal / NAV_CELL_SIZE))
			if start_point.distance_to(global_position) > 1.0:
				route.insert(0, start_point)
		else:
			route = PackedVector2Array()
	while not route.is_empty() and global_position.distance_to(route[0]) < 3.0:
		route.remove_at(0)
	var waypoint := route_goal if route.is_empty() else route[0]
	if not waypoint.is_finite():
		moving = false
		return
	if waypoint != target and _direct_path_is_clear(global_position, target):
		waypoint = target
	var offset := waypoint - global_position
	var direction := offset.normalized()
	var candidate := global_position + direction * minf(max_step, offset.length())
	var previous_position := global_position
	var movement_target := previous_position
	if not _blocked(candidate):
		movement_target = candidate
	else:
		# Grid paths can graze an obstacle between cell centers. Step around the
		# obstruction and rebuild the route from the new cell on the next frame.
		var best_candidate := global_position
		var best_distance := global_position.distance_squared_to(waypoint)
		for angle in [30.0, -30.0, 60.0, -60.0, 90.0, -90.0, 135.0, -135.0]:
			var alternate := global_position + direction.rotated(deg_to_rad(angle)) * minf(max_step, offset.length())
			if _blocked(alternate):
				continue
			var distance_to_waypoint := alternate.distance_squared_to(waypoint)
			if distance_to_waypoint < best_distance:
				best_candidate = alternate
				best_distance = distance_to_waypoint
		if best_candidate != global_position:
			movement_target = best_candidate
			route_target = Vector2.INF
			route.clear()
	if movement_target != previous_position:
		if game != null:
			game.move_enemy_with_collision(self, movement_target - previous_position)
		else:
			global_position = movement_target
	moving = global_position.distance_squared_to(previous_position) > 0.0001
	if moving and _animation_frame() == 0:
		queue_redraw()

func _nearest_navigation_point(origin: Vector2, connected_target := Vector2.INF) -> Vector2:
	var origin_cell := Vector2i(origin / NAV_CELL_SIZE)
	for radius in range(1, 9):
		var best_point := Vector2.INF
		var best_distance := INF
		for y in range(origin_cell.y - radius, origin_cell.y + radius + 1):
			for x in range(origin_cell.x - radius, origin_cell.x + radius + 1):
				if maxi(abs(x - origin_cell.x), abs(y - origin_cell.y)) != radius:
					continue
				var cell := Vector2i(x, y)
				if not navigation.is_in_boundsv(cell) or navigation.is_point_solid(cell):
					continue
				var candidate := navigation.get_point_position(cell)
				if _blocked(candidate):
					continue
				if connected_target.is_finite() and not _direct_path_is_clear(candidate, connected_target):
					continue
				var distance := candidate.distance_squared_to(origin)
				if distance < best_distance:
					best_point = candidate
					best_distance = distance
		if best_point.is_finite():
			return best_point
	return Vector2.INF

func _get_navigation() -> AStarGrid2D:
	if city_world.has_meta("kid_navigation"):
		return city_world.get_meta("kid_navigation")
	var grid := _build_navigation()
	city_world.set_meta("kid_navigation", grid)
	return grid

func _queue_animation_redraw(previous_frame: int, was_emerging: bool) -> void:
	if was_emerging or _animation_frame() != previous_frame:
		queue_redraw()

func _door_position(building: Dictionary) -> Vector2:
	var door := building_exit(building)
	var preferred := door + Vector2(group_offset_x, 0.0)
	if city_world == null:
		return preferred
	var grid := _get_navigation()
	if not _blocked(preferred) and not grid.is_point_solid(Vector2i(preferred / NAV_CELL_SIZE)) and not _overlaps_group_door_slot(preferred, building):
		return preferred
	# Lamps and neighboring facades can occupy the straight line in front of a
	# doorway. Search nearby sidewalk for a walkable point that still leads to it.
	var offsets: Array[Vector2] = []
	for street_offset in [0.0, 16.0, 32.0, 48.0, 64.0]:
		for side_offset in [group_offset_x, group_offset_x + 16.0, group_offset_x - 16.0, group_offset_x + 32.0, group_offset_x - 32.0, group_offset_x + 48.0, group_offset_x - 48.0, group_offset_x + 64.0, group_offset_x - 64.0]:
			offsets.append(Vector2(side_offset, street_offset))
	var best_candidate := preferred
	var best_distance := INF
	for offset in offsets:
		var candidate: Vector2 = door + offset
		var distance_to_preferred := candidate.distance_squared_to(preferred)
		if distance_to_preferred > 100.0 * 100.0 or distance_to_preferred >= best_distance:
			continue
		if _blocked(candidate) or grid.is_point_solid(Vector2i(candidate / NAV_CELL_SIZE)) or not _direct_path_is_clear(candidate, door) or _overlaps_group_door_slot(candidate, building):
			continue
		best_candidate = candidate
		best_distance = distance_to_preferred
	return best_candidate

func _overlaps_group_door_slot(candidate: Vector2, building: Dictionary) -> bool:
	for member in group_state.get("members", []):
		if member == self or not is_instance_valid(member) or member.visit_building != building:
			continue
		if member.visit_position != Vector2.ZERO and candidate.distance_to(member.visit_position) < MIN_CROWD_SEPARATION:
			return true
	return false

func _player_blocks_home_route(player_position: Vector2) -> bool:
	if player_position.distance_to(home_position) <= PLAYER_HOME_BLOCK_RADIUS:
		return true
	var route_to_home := home_position - global_position
	var route_length_squared := route_to_home.length_squared()
	if route_length_squared <= 0.001:
		return false
	var projection := (player_position - global_position).dot(route_to_home)
	if projection <= 0.0 or projection >= route_length_squared:
		return false
	var closest_point := global_position + route_to_home * (projection / route_length_squared)
	return closest_point.distance_to(player_position) < PLAYER_AVOID_RADIUS

func _choose_retreat_target(player_position: Vector2, distance: float) -> Vector2:
	var away := global_position - player_position
	if away.length_squared() < 0.001:
		away = Vector2.UP
	else:
		away = away.normalized()
	var best_target := global_position + away * distance
	var best_score := -INF
	for index in 24:
		var direction := away.rotated(TAU * float(index) / 24.0)
		var candidate := global_position + direction * distance
		if _blocked(candidate) or not _direct_path_is_clear(global_position, candidate):
			continue
		var score := direction.dot(away)
		if score > best_score:
			best_score = score
			best_target = candidate
	return best_target

# Próxima casa libre; si las cercanas están ocupadas, busca en el resto de la ciudad.
func _choose_next_visit(from_building: Dictionary, previous: Dictionary) -> Dictionary:
	var occupied := _occupied_buildings()
	var next_building := choose_next_building(city_world.buildings, from_building, previous, game.rng, occupied)
	if next_building != from_building:
		return next_building
	var measured: Array[Dictionary] = []
	var origin := building_exit(from_building)
	for building in city_world.buildings:
		if building == from_building or building == previous or occupied.has(building):
			continue
		measured.append({"building": building, "distance": building_exit(building).distance_to(origin)})
	if measured.is_empty():
		# Si todas están ocupadas, sigue caminando a otra y vuelve a comprobar; no espera en una ocupada.
		for building in city_world.buildings:
			if building != from_building and building != previous:
				measured.append({"building": building, "distance": building_exit(building).distance_to(origin)})
	measured.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["distance"] < b["distance"])
	if measured.is_empty():
		return from_building
	if measured.size() > 6:
		measured.resize(6)
	return measured[game.rng.randi_range(0, measured.size() - 1)]["building"]

# Casas donde ya espera algún niño ajeno a mi grupo.
func _occupied_buildings() -> Array:
	var occupied: Array = []
	var members: Array = group_state.get("members", [])
	for other in game.kids:
		if other == self or not is_instance_valid(other) or members.has(other):
			continue
		if other.waiting_at_house and not other.going_home and not occupied.has(other.visit_building):
			occupied.append(other.visit_building)
	return occupied

func _visit_is_occupied() -> bool:
	var members: Array = group_state.get("members", [])
	var bounds := Rect2(visit_position, Vector2.ZERO).grow(OCCUPIED_DOOR_RADIUS)
	for other in game._collect_actors_in_bounds(bounds):
		if other == self or members.has(other) or other.get("kind") != "kid":
			continue
		if other.waiting_at_house and not other.going_home and other.visit_building == visit_building:
			return true
	return false

func _ask_visitors_to_clear_home() -> void:
	var bounds := Rect2(home_position, Vector2.ZERO).grow(OCCUPIED_DOOR_RADIUS)
	for other in game._collect_actors_in_bounds(bounds):
		if other == self or other.get("kind") != "kid" or not other.waiting_at_house or other.going_home or other.visit_building != home_building:
			continue
		if other.group_state.is_empty():
			other.house_wait = 0.0
		elif other.group_leader:
			other.group_state["wait_remaining"] = 0.0

# Si la casa a la que se acerca ya tiene a otro niño esperando, sigue caminando hacia otra casa.
func _try_leave_occupied_house() -> bool:
	if game == null or city_world == null:
		return false
	if global_position.distance_to(visit_position) > OCCUPIED_CHECK_DISTANCE or not _visit_is_occupied():
		return false
	var old_building := visit_building
	var next_building := _choose_next_visit(old_building, previous_building)
	if next_building == old_building:
		return false
	var members: Array = group_state.get("members", [])
	if members.is_empty():
		members = [self]
	else:
		group_state["previous_building"] = old_building
		group_state["visit_building"] = next_building
	for member in members:
		member.previous_building = old_building
		member.visit_building = next_building
		member.visit_position = member._door_position(next_building)
		member.waiting_at_house = false
	return true

func _advance_group_routine(delta: float) -> void:
	var members: Array = group_state.get("members", [])
	members = members.filter(func(member: Variant) -> bool: return is_instance_valid(member) and not member.fleeing_home)
	group_state["members"] = members
	if members.is_empty():
		group_state = {}
		return
	group_leader = members[0] == self
	var phase: String = group_state.get("phase", "walking")
	if phase == "walking":
		if group_leader:
			_try_leave_occupied_house()
		if global_position.distance_to(visit_position) <= HOME_ARRIVAL_RADIUS:
			global_position = visit_position
			crowd_sidestep_remaining = 0.0
			crowd_sidestep_direction = Vector2.ZERO
			moving = false
			waiting_at_house = true
			for member in members:
				if not member.waiting_at_house:
					return
			if group_leader:
				group_state["phase"] = "waiting"
				group_state["wait_remaining"] = game.rng.randf_range(2.0, 5.0)
			return
		moving = true
		waiting_at_house = false
		_move_toward(visit_position, WALK_SPEED * delta)
		return
	moving = false
	waiting_at_house = true
	if not group_leader:
		return
	var wait_remaining: float = group_state.get("wait_remaining", 0.0) - delta
	group_state["wait_remaining"] = wait_remaining
	if wait_remaining > 0.0:
		return
	var current_building: Dictionary = group_state["visit_building"]
	var previous: Dictionary = group_state.get("previous_building", {})
	var next_building := _choose_next_visit(current_building, previous)
	group_state["previous_building"] = current_building
	group_state["visit_building"] = next_building
	group_state["phase"] = "walking"
	for member in members:
		member.previous_building = current_building
		member.visit_building = next_building
		member.visit_position = member._door_position(next_building)
		member.waiting_at_house = false

func _move_toward_while_avoiding_player(target: Vector2, delta: float) -> void:
	var player_node: Node2D = game.player if game != null else null
	if player_node != null:
		var player_position := player_node.global_position
		# If the player occupies the route near the child, use a temporary point beside them.
		var to_target := target - global_position
		var to_player := player_position - global_position
		if to_target.length() > 0.0 and to_player.length() < PLAYER_AVOID_RADIUS and absf(to_target.normalized().cross(to_player.normalized())) < 0.48 and to_target.normalized().dot(to_player.normalized()) > 0.0:
			var side := to_target.normalized().orthogonal()
			var candidate_a := player_position + side * PLAYER_AVOID_RADIUS
			var candidate_b := player_position - side * PLAYER_AVOID_RADIUS
			var detour := candidate_a if global_position.distance_to(candidate_a) + candidate_a.distance_to(target) <= global_position.distance_to(candidate_b) + candidate_b.distance_to(target) else candidate_b
			if not _blocked(detour):
				_move_toward(detour, FLEE_SPEED * delta)
				return
	_move_toward(target, FLEE_SPEED * delta)

func _animation_frame() -> int:
	return int(animation_time / 125.0) % 4 if moving else 0

func _draw() -> void:
	var frame := _animation_frame()
	var alpha := 0.62 + 0.38 * (1.0 - emerging_timer / 0.55) if emerging_timer > 0.0 else 1.0
	if home_fade_timer > 0.0:
		alpha *= 1.0 - clampf(home_fade_timer / HOME_FADE_DURATION, 0.0, 1.0)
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
