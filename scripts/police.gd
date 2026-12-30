extends Node2D

const ACTORS := preload("res://assets/sprites/npc-walk-atlas.webp")
const UI := preload("res://assets/sprites/game-ui-atlas.webp")
const SOLDIER := preload("res://assets/sprites/soldier-walk-sheet.webp")
const VEHICLES := preload("res://assets/sprites/vehicles-atlas.webp")
const HELICOPTER_BODY := preload("res://assets/sprites/helicopter-body-sheet.webp")
const HELICOPTER_STOP_DISTANCE := 120.0
const HELICOPTER_BODY_FRAME := Vector2i(1, 0)
const EXOSUIT := preload("res://assets/sprites/exosuit-walk-sheet.webp")
const ROBOT := preload("res://assets/sprites/robot-walk-sheet.webp")
const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")
const SpriteFit := preload("res://scripts/sprite_fit.gd")
const UfoWave := preload("res://scripts/ufo_wave.gd")
const ActorVisuals := preload("res://scripts/actor_visuals.gd")

const ACTOR_RADIUS := 15.0
const UFO_ACTOR_RADIUS := 38.0
const COLLISION_RADIUS := ACTOR_RADIUS + 14.0
const MAP_EDGE_RADIUS := 15.0
const FOOT_OFFSET := 14.0
const ALERT_DISTANCE := 1280.0
const RETURN_DISTANCE := 1920.0
const CONTACT_COOLDOWN := 0.85
const ATTACK_PUSH_SPEED := 150.0
const ATTACK_PUSH_DECELERATION := 850.0
const ATTACK_PUSH_MAX_SPEED := 175.0
const ATTACK_DEATH_PUSH_DURATION := 0.16

var city_world: CityWorld
var player: Node2D
var game
var block_origin := Vector2.ZERO
var is_patrol := false
var patrol_column := 0
var patrol_row := 0
var patrol_target := Vector2.ZERO
var fire_cooldown := 0.0
var rank_id := "officer"
var rank_label := "Policía"
var kind := "cop"
var movement_speed := 58.0
var max_health := 3
var health := 3
var score_value := 250
var weapon_index := 2
var fire_rate := 1.45
var shot_speed := 255.0
var shot_damage := 1
var contact_damage := 1
var weapon_range := 340.0
var vehicle_type := ""
var airborne := false
var intangible := false
var helicopter_shot_count := 0
var rocket_windup := 0.0
var rocket_target_position := Vector2.ZERO
var laser_windup := 0.0
var laser_target_position := Vector2.ZERO
var ufo_windup := 0.0
var dashing := false
var dash_timer := 0.0
var dash_target_position := Vector2.ZERO
var spawn_protection := 0.0
var emerging := 0.0
var actor_radius := 15.0
var collision_radius := COLLISION_RADIUS
var vehicle_angle := PI / 2.0
var alerted := false
var pursuing := false
var contact_timer := 0.0
var animation_time := 0.0
var moving := false
var pending_physics_delta := 0.0
var last_movement_frame := -1000000
var attack_push_velocity := Vector2.ZERO
var attack_death_push_timer := 0.0
var distant_physics_phase := 0
var stealth_dropper := false
var last_attack_position := Vector2.ZERO
var attack_reaction_timer := 0.0
var blind_patrolling := false

func _ready() -> void:
	set_notify_local_transform(true)
	if game != null:
		game.register_actor_spatial_index(self)
		distant_physics_phase = get_instance_id() % game.DISTANT_ACTOR_TICK_INTERVAL

func _notification(what: int) -> void:
	if what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and game != null and is_inside_tree():
		game.update_actor_spatial_index(self)

func _exit_tree() -> void:
	if game != null:
		game.unregister_actor_spatial_index(self)

static func actor_sprite_size(actor_kind: String, selected_rank: String) -> Vector2:
	if selected_rank == "soldier":
		return Vector2(26, 32)
	if actor_kind == "specter":
		return Vector2(42, 48)
	return Vector2(42, 47) if actor_kind == "alien" else Vector2(36, 44)

func configure_rank(selected_rank: String) -> void:
	rank_id = selected_rank
	if rank_id == "officer":
		contact_damage = 0
	elif rank_id == "soldier":
		contact_damage = 0
		rank_label = "Soldado"
		movement_speed = 74.0
		max_health = 6
		health = max_health
		score_value = 600
		weapon_index = 3
		fire_rate = 1.05
		shot_speed = 300.0
		shot_damage = 1
		weapon_range = 195.0
	elif rank_id == "patrol":
		rank_label = "Patrulla"
		movement_speed = 92.0
		max_health = 8
		health = max_health
		score_value = 1300
		weapon_index = 2
		fire_rate = 1.2
		shot_speed = 300.0
		shot_damage = 1
		weapon_range = 340.0
		vehicle_type = "patrol"
		actor_radius = 28.0
		collision_radius = 21.0
	elif rank_id == "mech":
		rank_label = "Robot"
		movement_speed = 62.0
		max_health = 34
		health = max_health
		score_value = 14000
		weapon_index = -1
		fire_rate = 2.1
		shot_speed = 780.0
		shot_damage = 2
		contact_damage = 2
		weapon_range = 900.0
		vehicle_type = "mech"
		actor_radius = UFO_ACTOR_RADIUS
		collision_radius = 38.0
	elif rank_id == "ufo":
		kind = "alien"
		rank_label = "OVNI"
		movement_speed = 250.0
		max_health = 30
		health = max_health
		score_value = 20000
		weapon_index = -1
		fire_rate = 5.0
		shot_damage = 2
		contact_damage = 1
		weapon_range = 720.0
		vehicle_type = "ufo"
		airborne = true
		actor_radius = 30.0
		collision_radius = 0.0
	elif rank_id == "specter":
		kind = "specter"
		rank_label = "Espectro"
		movement_speed = 34.0
		actor_radius = 0.0
		max_health = 1
		health = max_health
		score_value = 0
		weapon_index = -1
		contact_damage = 1
		vehicle_type = ""
		intangible = true
		actor_radius = 15.0
		collision_radius = COLLISION_RADIUS
		emerging = 0.9
		fire_cooldown = 0.0
	elif rank_id == "alienTroop":
		kind = "alien"
		rank_label = "Tropa alienígena"
		movement_speed = 70.0
		max_health = 6
		health = max_health
		score_value = 500
		weapon_index = -1
		fire_rate = 1.1
		shot_speed = 243.0
		shot_damage = 1
		contact_damage = 0
		weapon_range = 480.0
		actor_radius = 15.0
		collision_radius = COLLISION_RADIUS
		spawn_protection = 1.0
		fire_cooldown = 1.0
	elif rank_id == "van":
		rank_label = "Camioneta"
		movement_speed = 108.0
		max_health = 11
		health = max_health
		score_value = 2200
		weapon_index = 6
		fire_rate = 0.32
		shot_speed = 370.0
		shot_damage = 1
		weapon_range = 420.0
		vehicle_type = "van"
		actor_radius = 28.0
		collision_radius = 21.0
	elif rank_id == "tank":
		rank_label = "Tanque"
		movement_speed = 82.0
		max_health = 18
		health = max_health
		score_value = 4200
		weapon_index = 4
		fire_rate = 1.65
		shot_speed = 370.0
		shot_damage = 2
		contact_damage = 2
		weapon_range = 430.0
		vehicle_type = "tank"
		actor_radius = 32.0
		collision_radius = 27.0
	elif rank_id == "helicopter":
		rank_label = "Helicóptero"
		movement_speed = 96.0
		max_health = 16
		health = max_health
		score_value = 7000
		weapon_index = 6
		fire_rate = 0.18
		shot_speed = 410.0
		shot_damage = 1
		contact_damage = 1
		weapon_range = 620.0
		vehicle_type = "helicopter"
		airborne = true
		actor_radius = 30.0
		collision_radius = 0.0
	elif rank_id == "exosuit":
		rank_label = "Soldado exotraje"
		movement_speed = 74.0
		max_health = 22
		health = max_health
		score_value = 9000
		weapon_index = 8
		fire_rate = 1.25
		shot_speed = 270.0
		shot_damage = 1
		contact_damage = 2
		weapon_range = 155.0
		vehicle_type = "exosuit"
		actor_radius = 28.0
		collision_radius = 21.0

func take_damage(amount: int) -> bool:
	if spawn_protection > 0.0:
		return false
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
	return health > 0 and emerging <= 0.0

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	pending_physics_delta += game.get_world_delta(delta)
	if health > 0 and game.should_defer_actor_physics(global_position, distant_physics_phase, self):
		return
	delta = pending_physics_delta
	pending_physics_delta = 0.0
	if health <= 0:
		attack_death_push_timer -= delta
		_apply_attack_push_motion(delta)
		if attack_death_push_timer <= 0.0:
			queue_free()
		return
	_apply_attack_push_motion(delta)
	var previous_frame := _redraw_frame()
	var previous_angle := vehicle_angle
	var difficulty_pressure: float = game.get_enemy_difficulty_pressure()
	var movement_pressure: float = difficulty_pressure if kind in ["cop", "alien"] else 1.0
	var current_movement_speed := movement_speed * movement_pressure
	animation_time += delta * 1000.0
	contact_timer = maxf(0.0, contact_timer - delta)
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	spawn_protection = maxf(0.0, spawn_protection - delta)
	attack_reaction_timer = maxf(0.0, attack_reaction_timer - delta)
	var player_invisible: bool = player.has_method("is_invisible") and player.call("is_invisible")
	var reacting_to_noise: bool = attack_reaction_timer > 0.0 and player_invisible
	var can_see_player: bool = not player_invisible
	var target_position: Vector2 = last_attack_position if reacting_to_noise else player.global_position
	var to_player: Vector2 = target_position - global_position
	var distance_to_player := to_player.length() if can_see_player or reacting_to_noise else INF
	if rank_id == "specter":
		emerging = maxf(0.0, emerging - delta)
		if can_see_player:
			blind_patrolling = false
			moving = emerging <= 0.0
			if moving:
				_move_actor(to_player.normalized() * movement_speed * delta)
		elif reacting_to_noise:
			blind_patrolling = false
			moving = emerging <= 0.0
			if moving:
				_move_actor(to_player.normalized() * movement_speed * delta)
		else:
			if not blind_patrolling or patrol_target.distance_to(global_position) <= 18.0:
				_choose_blind_patrol_target()
			blind_patrolling = true
			moving = emerging <= 0.0 and patrol_target.distance_to(global_position) > 18.0
			if moving:
				_move_actor(global_position.direction_to(patrol_target) * movement_speed * delta)
		if can_see_player and emerging <= 0.0 and distance_to_player < _contact_distance() and contact_timer <= 0.0:
			if player.take_hit(contact_damage):
				game.on_player_hit()
			contact_timer = 1.1
		if emerging > 0.0 or _redraw_frame() != previous_frame:
			queue_redraw()
		return
	if not can_see_player and not reacting_to_noise:
		pursuing = false
		if not is_patrol:
			if not blind_patrolling or patrol_target.distance_to(global_position) <= 18.0:
				_choose_blind_patrol_target()
			blind_patrolling = true
	else:
		blind_patrolling = false
	if alerted:
		if pursuing and distance_to_player > RETURN_DISTANCE:
			pursuing = false
		elif not pursuing and (can_see_player or reacting_to_noise) and distance_to_player <= ALERT_DISTANCE:
			pursuing = true
	if reacting_to_noise:
		pursuing = true
	if pursuing:
		var direction := to_player.normalized()
		if vehicle_type == "ufo":
			_process_ufo_movement(delta, current_movement_speed)
		elif airborne:
			moving = rocket_windup <= 0.0 and (distance_to_player > HELICOPTER_STOP_DISTANCE or game.enemy_actors_are_crowded(self))
			if moving:
				var air_direction := direction
				if air_direction == Vector2.ZERO and game.enemy_actors_are_crowded(self):
					air_direction = game.enemy_separation_vector(self).normalized()
				game.move_enemy_with_collision(self, air_direction * current_movement_speed * delta)
			if rocket_windup <= 0.0:
				vehicle_angle = rotate_toward(vehicle_angle, direction.angle(), 2.4 * delta)
		elif vehicle_type == "mech":
			moving = distance_to_player > _contact_distance() or game.enemy_actors_are_crowded(self)
			if moving:
				_move_actor(direction * current_movement_speed * delta)
		elif rank_id == "alienTroop":
			moving = distance_to_player > 145.0 or game.enemy_actors_are_crowded(self)
			if moving:
				_move_actor(direction * current_movement_speed * delta)
		else:
			moving = distance_to_player > _contact_distance() or game.enemy_actors_are_crowded(self)
			if moving:
				_move_actor(direction * current_movement_speed * delta)
	else:
		if not is_patrol and not blind_patrolling:
			patrol_target = global_position
			moving = false
		else:
			moving = patrol_target.distance_to(global_position) > 18.0 or game.enemy_actors_are_crowded(self)
			if moving:
				var patrol_direction := global_position.direction_to(patrol_target)
				if patrol_direction == Vector2.ZERO and game.enemy_actors_are_crowded(self):
					patrol_direction = game.enemy_separation_vector(self).normalized()
				_move_actor(patrol_direction * current_movement_speed * delta)
			else:
				if blind_patrolling:
					_choose_blind_patrol_target()
				else:
					_choose_patrol_target()
	if rank_id != "alienTroop" and vehicle_type not in ["mech", "ufo"] and not airborne and contact_damage > 0 and distance_to_player < _contact_distance() and contact_timer <= 0.0:
		if player.take_hit(contact_damage):
			game.on_player_hit()
		contact_timer = CONTACT_COOLDOWN
	if alerted:
		if reacting_to_noise and fire_cooldown <= 0.0 and distance_to_player < weapon_range:
			var direction := to_player.normalized()
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage, distance_to_player, false, false, 0.0, true, self)
			fire_cooldown = fire_rate / game.get_enemy_difficulty_pressure()
		elif reacting_to_noise:
			pass
		elif not can_see_player:
			pass
		elif vehicle_type == "ufo":
			_process_ufo_attack(delta, distance_to_player)
		elif airborne:
			_process_helicopter_attack(delta, to_player, distance_to_player)
		elif vehicle_type == "mech":
			_process_mech_attack(delta, distance_to_player)
		elif rank_id == "alienTroop":
			_process_alien_troop_attack(to_player, distance_to_player)
		elif distance_to_player < weapon_range and fire_cooldown <= 0.0:
			var direction := to_player.normalized()
			if weapon_index == 3:
				for pellet_index in 5:
					var spread_angle := -0.14 + 0.07 * pellet_index
					game.spawn_enemy_projectile(global_position, direction.rotated(spread_angle), shot_speed * sqrt(difficulty_pressure), shot_damage, 195.0, true, false, 0.0, true, self)
			elif weapon_index == 6:
				game.spawn_enemy_projectile(global_position, direction, shot_speed * sqrt(difficulty_pressure), shot_damage, -1.0, false, true, 0.0, true, self)
			elif weapon_index == 4:
				game.spawn_enemy_projectile(global_position, direction, shot_speed * sqrt(difficulty_pressure), shot_damage, 520.0, false, false, 58.0, true, self)
			elif weapon_index == 8:
				game.spawn_enemy_flame(self, vehicle_angle)
			else:
				game.spawn_enemy_projectile(global_position, direction, shot_speed * sqrt(difficulty_pressure), shot_damage, -1.0, false, false, 0.0, true, self)
			fire_cooldown = (fire_rate + game.rng.randf_range(0.0, 0.1)) / difficulty_pressure if weapon_index == 8 else (fire_rate + game.rng.randf_range(0.0, 0.25)) / difficulty_pressure
	var angle_changed := absf(wrapf(vehicle_angle - previous_angle, -PI, PI)) > 0.001
	if _redraw_frame() != previous_frame or angle_changed or rocket_windup > 0.0 or laser_windup > 0.0 or spawn_protection > 0.0:
		queue_redraw()

func _process_mech_attack(delta: float, distance_to_player: float) -> void:
	if distance_to_player < _contact_distance() and fire_cooldown <= 0.0:
		if player.take_hit(contact_damage):
			game.on_player_hit()
		fire_cooldown = 0.85
	if laser_windup > 0.0:
		if laser_windup > 0.2:
			var offset: Vector2 = player.global_position - laser_target_position
			var target_distance := offset.length()
			var tracking_step := minf(target_distance, 260.0 * delta)
			if target_distance > 0.0:
				laser_target_position += offset / target_distance * tracking_step
		laser_windup = maxf(0.0, laser_windup - delta)
		if laser_windup <= 0.0:
			var direction := (laser_target_position - global_position).normalized()
			game.spawn_enemy_laser(self, direction)
			fire_cooldown = fire_rate / game.get_enemy_difficulty_pressure()
	elif distance_to_player >= 70.0 and distance_to_player < weapon_range and fire_cooldown <= 0.0:
		laser_target_position = player.global_position
		laser_windup = 0.9

func _process_ufo_movement(delta: float, current_movement_speed: float) -> void:
	dash_timer -= delta
	if dash_timer <= 0.0:
		dashing = not dashing
		if dashing:
			var direction := Vector2.from_angle(game.rng.randf_range(0.0, TAU))
			var target_range: float = game.rng.randf_range(170.0, 410.0)
			dash_target_position = player.global_position + direction * target_range
			dash_target_position.x = clampf(dash_target_position.x, 40.0, CityWorld.MAP_SIZE.x - 40.0)
			dash_target_position.y = clampf(dash_target_position.y, 40.0, CityWorld.MAP_SIZE.y - 40.0)
			dash_timer = game.rng.randf_range(0.36, 0.62)
		else:
			dash_timer = game.rng.randf_range(0.28, 0.70)
	if not dashing:
		_move_away_from_enemy_peers(delta, current_movement_speed)
		return
	var to_target := dash_target_position - global_position
	if to_target.length() < 18.0:
		dashing = false
		dash_timer = game.rng.randf_range(0.28, 0.70)
		_move_away_from_enemy_peers(delta, current_movement_speed)
		return
	game.move_enemy_with_collision(self, to_target.normalized() * current_movement_speed * 1.7 * delta)

func _move_away_from_enemy_peers(delta: float, current_movement_speed: float) -> void:
	if game.enemy_actors_are_crowded(self):
		var escape_direction: Vector2 = game.enemy_separation_vector(self).normalized()
		game.move_enemy_with_collision(self, escape_direction * current_movement_speed * 1.7 * delta)

func _process_ufo_attack(delta: float, distance_to_player: float) -> void:
	if ufo_windup > 0.0:
		ufo_windup = maxf(0.0, ufo_windup - delta)
		if ufo_windup <= 0.0:
			game.spawn_enemy_wave("ufo", global_position, 2, UfoWave.UFO_WAVE_SPEED)
	elif distance_to_player < weapon_range and fire_cooldown <= 0.0:
		dashing = false
		dash_timer = 0.55
		ufo_windup = 0.62
		fire_cooldown = fire_rate / game.get_enemy_difficulty_pressure()

func _contact_distance() -> float:
	var sprite_radius := ActorVisuals.vehicle_sprite_size(vehicle_type).x * 0.5 if vehicle_type != "" else actor_sprite_size(kind, rank_id).x * 0.5
	return sprite_radius + CityWorld.PLAYER_COLLISION_RADIUS

func _process_alien_troop_attack(to_player: Vector2, distance_to_player: float) -> void:
	if distance_to_player < weapon_range and fire_cooldown <= 0.0:
		game.spawn_alien_bolt(global_position, to_player.normalized(), shot_speed, shot_damage, 2.4, 3.0)
		fire_cooldown = fire_rate / game.get_enemy_difficulty_pressure()

func observe_player_attack(at_position: Vector2, duration: float) -> void:
	last_attack_position = at_position
	attack_reaction_timer = duration
	blind_patrolling = false

func _process_helicopter_attack(delta: float, to_player: Vector2, distance_to_player: float) -> void:
	if rocket_windup > 0.0:
		rocket_windup = maxf(0.0, rocket_windup - delta)
		if rocket_windup <= 0.0:
			var rocket_direction := (rocket_target_position - global_position).normalized()
			var rocket_distance := global_position.distance_to(rocket_target_position)
			game.spawn_enemy_projectile(global_position, rocket_direction, 330.0, 2, rocket_distance, false, false, 58.0, false, self)
			fire_cooldown = (fire_rate + game.rng.randf_range(0.0, 0.25)) / game.get_enemy_difficulty_pressure() + 0.62
	if distance_to_player < weapon_range and fire_cooldown <= 0.0 and rocket_windup <= 0.0:
		helicopter_shot_count += 1
		if helicopter_shot_count % 4 == 0:
			rocket_target_position = player.global_position
			rocket_windup = 1.2
			game.audio_manager.play_event("helicopterLock")
		else:
			var direction := to_player.normalized()
			game.spawn_enemy_projectile(global_position, direction, shot_speed * sqrt(game.get_enemy_difficulty_pressure()), shot_damage, -1.0, false, true, 0.0, false, self)
			fire_cooldown = (fire_rate + game.rng.randf_range(0.0, 0.25)) / game.get_enemy_difficulty_pressure() + 0.62

func _move_actor(step: Vector2, face_movement := true) -> void:
	var start_position: Vector2 = global_position
	var applied_step: Vector2 = game.move_enemy_with_collision(self, step) if game != null else step
	if game == null:
		var next_x := global_position + Vector2(step.x, 0)
		if not _is_position_blocked(next_x):
			global_position = next_x
		var next_y := global_position + Vector2(0, step.y)
		if not _is_position_blocked(next_y):
			global_position = next_y
		applied_step = global_position - start_position
	if face_movement and vehicle_type != "" and applied_step.length_squared() > 0.0001:
		var angle_delta := wrapf(applied_step.angle() - vehicle_angle, -PI, PI)
		var max_turn := 5.2 * applied_step.length() / movement_speed
		vehicle_angle += clampf(angle_delta, -max_turn, max_turn)

func _apply_attack_push_motion(delta: float) -> void:
	if attack_push_velocity.is_zero_approx():
		return
	_move_actor(attack_push_velocity * delta, false)
	attack_push_velocity = attack_push_velocity.move_toward(Vector2.ZERO, ATTACK_PUSH_DECELERATION * delta)

func _is_position_blocked(candidate: Vector2) -> bool:
	if airborne or intangible:
		return false
	if vehicle_type != "":
		return city_world.is_actor_position_blocked(candidate, 0.0, collision_radius, collision_radius, 0.0, 0.0)
	return city_world.is_pedestrian_position_blocked(candidate, CityWorld.PLAYER_COLLISION_RADIUS, CityWorld.PLAYER_FOOT_OFFSET)

func _choose_patrol_target() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for attempt in 32:
		var margin := maxf(40.0, actor_radius)
		var candidate := block_origin + Vector2(rng.randf_range(margin, CityWorld.BLOCK_SIZE - margin), rng.randf_range(margin, CityWorld.BLOCK_SIZE - margin))
		if not _is_position_blocked(candidate):
			patrol_target = candidate
			return
	patrol_target = block_origin + Vector2(66, 66)

func _choose_blind_patrol_target() -> void:
	var rng: RandomNumberGenerator = game.rng if game != null else RandomNumberGenerator.new()
	for attempt in 24:
		var candidate := global_position + Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(90.0, 180.0)
		candidate.x = clampf(candidate.x, actor_radius + 20.0, CityWorld.MAP_SIZE.x - actor_radius - 20.0)
		candidate.y = clampf(candidate.y, actor_radius + 20.0, CityWorld.MAP_SIZE.y - actor_radius - 20.0)
		if not _is_position_blocked(candidate):
			patrol_target = candidate
			return
	patrol_target = global_position

# Los espectros se dibujan opacos; solo la onda de emergencia da el efecto de aparición.
static func specter_alpha(_emergence_progress: float) -> float:
	return 1.0

static func rocket_warning_size(time: float) -> float:
	return 42.0 + sin(time / 50.0) * 8.0

func _redraw_frame() -> int:
	return int(animation_time / 125.0) % 4 if moving or vehicle_type in ["helicopter", "ufo"] else 0

func _draw() -> void:
	var frame := _redraw_frame()
	var shadow_cell := UI.get_size() / 4
	var shadow_source := Rect2(Vector2(2, 2) * shadow_cell, shadow_cell)
	if rank_id == "specter":
		var emergence_progress := 1.0 - emerging / 0.9
		var ghost_alpha := specter_alpha(emergence_progress)
		draw_texture_rect_region(UI, ActorVisuals.shadow_rect(ActorVisuals.shadow_size("")), shadow_source, Color(1, 1, 1, ghost_alpha))
		if emerging > 0.0:
			var effect_cell := COMBAT_EFFECTS.get_size() / 4
			var effect_scale := effect_cell / 320.0
			var effect_source := Rect2(Vector2(3, 2) * effect_cell + Vector2(42, 40) * effect_scale, Vector2(215, 213) * effect_scale)
			var effect_size := Vector2(28.0 + emergence_progress * 40.0, 17.0 + emergence_progress * 11.0)
			draw_texture_rect_region(COMBAT_EFFECTS, Rect2(-effect_size.x / 2.0, 8.0 - effect_size.y / 2.0, effect_size.x, effect_size.y), effect_source, Color(1, 1, 1, 0.45 * (1.0 - emergence_progress)))
		var actor_cell := ACTORS.get_size() / 4
		var actor_source := Rect2(Vector2(frame, 3) * actor_cell, actor_cell)
		draw_texture_rect_region(ACTORS, ActorVisuals.pedestrian_sprite_rect(actor_sprite_size(kind, rank_id)), actor_source, Color(1, 1, 1, ghost_alpha))
		return
	if vehicle_type != "":
		draw_texture_rect_region(UI, ActorVisuals.shadow_rect(ActorVisuals.shadow_size(vehicle_type)), shadow_source)
		if vehicle_type == "helicopter":
			var helicopter_cell := HELICOPTER_BODY.get_size() / 2
			var helicopter_size := ActorVisuals.vehicle_sprite_size("helicopter")
			var rotation := vehicle_angle + PI / 2.0
			draw_set_transform(Vector2.ZERO, rotation, Vector2.ONE)
			var rotor_frame := Vector2(HELICOPTER_BODY_FRAME.x * helicopter_cell.x, HELICOPTER_BODY_FRAME.y * helicopter_cell.y)
			draw_texture_rect_region(HELICOPTER_BODY, Rect2(-helicopter_size.x / 2.0, -helicopter_size.y / 2.0, helicopter_size.x, helicopter_size.y), Rect2(rotor_frame, helicopter_cell))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif vehicle_type == "exosuit":
			var exosuit_frame := int(animation_time / 135.0) % 4 if moving else 0
			var exosuit_size := ActorVisuals.vehicle_sprite_size("exosuit")
			_draw_atlas_fit(EXOSUIT, SpriteFit.atlas_region(EXOSUIT, 4, 1, exosuit_frame), Rect2(-exosuit_size / 2.0, exosuit_size))
		elif vehicle_type == "mech":
			var robot_frame := int(animation_time / 135.0) % 4 if moving else 0
			var robot_size := ActorVisuals.vehicle_sprite_size("mech")
			_draw_atlas_fit(ROBOT, SpriteFit.atlas_region(ROBOT, 2, 2, robot_frame), Rect2(-robot_size / 2.0, robot_size))
		elif vehicle_type == "ufo":
			var ufo_bob := sin(animation_time / 145.0) * 2.0
			var ufo_size := ActorVisuals.vehicle_sprite_size("ufo")
			_draw_atlas_fit(VEHICLES, SpriteFit.atlas_region(VEHICLES, 2, 3, 5), Rect2(Vector2(-ufo_size.x / 2.0, -ufo_size.y / 2.0 + ufo_bob), ufo_size))
		else:
			var vehicle_index := 1 if vehicle_type == "van" else (2 if vehicle_type == "tank" else 0)
			var vehicle_size := ActorVisuals.vehicle_sprite_size(vehicle_type)
			draw_set_transform(Vector2.ZERO, vehicle_angle + PI / 2.0, Vector2.ONE)
			_draw_atlas_fit(VEHICLES, SpriteFit.atlas_region(VEHICLES, 2, 3, vehicle_index), Rect2(-vehicle_size.x / 2.0, -vehicle_size.y / 2.0, vehicle_size.x, vehicle_size.y))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect_region(UI, ActorVisuals.shadow_rect(ActorVisuals.shadow_size("")), shadow_source)
		if rank_id == "soldier":
			var soldier_source := SpriteFit.atlas_region(SOLDIER, 4, 1, frame)
			_draw_atlas_fit(SOLDIER, soldier_source, ActorVisuals.pedestrian_sprite_rect(actor_sprite_size(kind, rank_id)))
		else:
			var actor_cell := ACTORS.get_size() / 4
			var actor_row := 2 if kind == "alien" else 0
			var actor_source := Rect2(Vector2(frame, actor_row) * actor_cell, actor_cell)
			draw_texture_rect_region(ACTORS, ActorVisuals.pedestrian_sprite_rect(actor_sprite_size(kind, rank_id)), actor_source)

	ActorVisuals.draw_health_bar(self, vehicle_type, health, max_health)
	if vehicle_type == "helicopter" and rocket_windup > 0.0:
		var warning_cell := UI.get_size() / 4
		var warning_size := rocket_warning_size(animation_time)
		var warning_offset := rocket_target_position - global_position
		var warning_pulse := 0.35 + 0.35 * (0.5 + 0.5 * sin(animation_time / 45.0))
		var warning_source := Rect2(Vector2(3, 0) * warning_cell, warning_cell)
		draw_texture_rect_region(UI, Rect2(warning_offset - Vector2.ONE * warning_size / 2.0, Vector2.ONE * warning_size), warning_source, Color(1.0, 1.0, 1.0, warning_pulse))
	if laser_windup > 0.0:
		var direction := (laser_target_position - global_position).normalized()
		var beam_length: float = game.ray_length_to_world_edge(global_position, direction)
		var pulse := 0.35 + 0.35 * (0.5 + 0.5 * sin(animation_time / 45.0))
		draw_set_transform(Vector2.ZERO, direction.angle(), Vector2.ONE)
		draw_dashed_line(Vector2.ZERO, Vector2(beam_length, 0), Color(1.0, 0.34, 0.43, pulse), 4.0, 20.0, true)
		draw_dashed_line(Vector2.ZERO, Vector2(beam_length, 0), Color(1.0, 0.94, 0.87, pulse), 1.5, 11.0, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if rank_id == "alienTroop" and spawn_protection > 0.0:
		var shield_fade := minf(1.0, spawn_protection / 0.2)
		var shield_pulse := 0.7 + 0.16 * (0.5 + 0.5 * sin(animation_time / 55.0))
		var shield_radius := 27.0 + 2.0 * sin(animation_time / 55.0)
		draw_circle(Vector2.ZERO, shield_radius, Color(0.62, 0.99, 0.53, 0.06 * shield_fade * shield_pulse))
		draw_arc(Vector2.ZERO, shield_radius, 0.0, TAU, 48, Color(0.85, 1.0, 0.82, 0.78 * shield_fade * shield_pulse), 1.6, true)
		draw_arc(Vector2.ZERO, shield_radius - 4.0, 0.0, TAU, 48, Color(0.64, 1.0, 0.53, 0.25 * shield_fade), 1.0, true)

func _draw_atlas_fit(texture: Texture2D, atlas_region: Rect2i, destination: Rect2) -> void:
	var bounds := SpriteFit.opaque_bounds(texture, atlas_region)
	if bounds.size.x <= 0 or bounds.size.y <= 0:
		return
	draw_texture_rect_region(texture, SpriteFit.fitted_rect(bounds, destination), Rect2(bounds))
