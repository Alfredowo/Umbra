extends Node2D

const ACTORS := preload("res://assets/sprites/npc-walk-atlas.webp")
const UI := preload("res://assets/sprites/game-ui-atlas.webp")
const SOLDIER := preload("res://assets/sprites/soldier-walk-sheet.webp")
const VEHICLES := preload("res://assets/sprites/vehicles-atlas.webp")
const HELICOPTER_BODY := preload("res://assets/sprites/helicopter-body-sheet.webp")
const EXOSUIT := preload("res://assets/sprites/exosuit-walk-sheet.webp")
const ROBOT := preload("res://assets/sprites/robot-walk-sheet.webp")
const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")

const ACTOR_RADIUS := 15.0
const COLLISION_RADIUS := ACTOR_RADIUS + 14.0
const MAP_EDGE_RADIUS := 15.0
const FOOT_OFFSET := 14.0
const ALERT_DISTANCE := 1280.0
const RETURN_DISTANCE := 1920.0
const CONTACT_DISTANCE := 52.0
const CONTACT_COOLDOWN := 0.85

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

static func actor_sprite_size(actor_kind: String, selected_rank: String) -> Vector2:
	if selected_rank == "soldier":
		return Vector2(26, 32)
	return Vector2(42, 47) if actor_kind == "alien" else Vector2(36, 44)

func configure_rank(selected_rank: String) -> void:
	rank_id = selected_rank
	if rank_id == "soldier":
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
		actor_radius = 38.0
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
		fire_rate = 0.24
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
	return health == 0

func can_be_auto_aimed() -> bool:
	return health > 0 and not intangible and emerging <= 0.0

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	delta = game.get_world_delta(delta)
	animation_time += delta * 1000.0
	contact_timer = maxf(0.0, contact_timer - delta)
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	spawn_protection = maxf(0.0, spawn_protection - delta)
	var to_player: Vector2 = player.global_position - global_position
	var distance_to_player := to_player.length()
	if rank_id == "specter":
		emerging = maxf(0.0, emerging - delta)
		moving = emerging <= 0.0 and distance_to_player > 24.0
		if moving:
			global_position += to_player.normalized() * movement_speed * delta
		if emerging <= 0.0 and distance_to_player < 35.0 and contact_timer <= 0.0:
			if player.take_hit(contact_damage):
				game.on_player_hit()
			contact_timer = 1.1
		queue_redraw()
		return
	if alerted:
		if pursuing and distance_to_player > RETURN_DISTANCE:
			pursuing = false
		elif not pursuing and distance_to_player <= ALERT_DISTANCE:
			pursuing = true
	if pursuing:
		var direction := to_player.normalized()
		if vehicle_type == "ufo":
			_process_ufo_movement(delta)
		elif airborne:
			moving = distance_to_player > 210.0
			if moving:
				global_position += direction * movement_speed * delta
			vehicle_angle = rotate_toward(vehicle_angle, direction.angle(), 2.4 * delta)
		elif vehicle_type == "mech":
			moving = distance_to_player > 38.0
			if moving:
				_move_actor(direction * movement_speed * delta)
		elif rank_id == "alienTroop":
			moving = distance_to_player > 145.0
			if moving:
				_move_actor(direction * movement_speed * delta)
		else:
			moving = distance_to_player > CONTACT_DISTANCE
			if moving:
				_move_actor(direction * movement_speed * delta)
	else:
		moving = patrol_target.distance_to(global_position) > 18.0
		if moving:
			_move_actor(global_position.direction_to(patrol_target) * movement_speed * delta)
		else:
			_choose_patrol_target()
	var contact_distance := 35.0 if airborne else CONTACT_DISTANCE
	if vehicle_type not in ["mech", "ufo"] and distance_to_player < contact_distance and contact_timer <= 0.0:
		if player.take_hit(contact_damage):
			game.on_player_hit()
		contact_timer = 1.1 if airborne else CONTACT_COOLDOWN
	if vehicle_type == "ufo":
		_process_ufo_attack(delta, distance_to_player)
	elif airborne:
		_process_helicopter_attack(delta, to_player, distance_to_player)
	elif vehicle_type == "mech":
		_process_mech_attack(delta, distance_to_player)
	elif rank_id == "alienTroop":
		_process_alien_troop_attack(to_player, distance_to_player)
	elif distance_to_player >= CONTACT_DISTANCE and distance_to_player < weapon_range and fire_cooldown <= 0.0:
		var direction := to_player.normalized()
		if weapon_index == 3:
			for pellet_index in 5:
				var spread_angle := -0.14 + 0.07 * pellet_index
				game.spawn_enemy_projectile(global_position, direction.rotated(spread_angle), shot_speed, shot_damage, 195.0, true)
		elif weapon_index == 6:
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage, -1.0, false, true)
		elif weapon_index == 4:
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage, 520.0, false, false, 58.0, false)
		elif weapon_index == 8:
			game.spawn_enemy_flame(self, vehicle_angle)
		else:
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage)
		fire_cooldown = fire_rate + game.rng.randf_range(0.0, 0.1) if weapon_index == 8 else fire_rate + game.rng.randf_range(0.0, 0.25)
	queue_redraw()

func _process_mech_attack(delta: float, distance_to_player: float) -> void:
	if distance_to_player < 52.0 and fire_cooldown <= 0.0:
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
			fire_cooldown = fire_rate
	elif distance_to_player >= 70.0 and distance_to_player < weapon_range and fire_cooldown <= 0.0:
		laser_target_position = player.global_position
		laser_windup = 0.9

func _process_ufo_movement(delta: float) -> void:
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
		return
	var to_target := dash_target_position - global_position
	if to_target.length() < 18.0:
		dashing = false
		dash_timer = game.rng.randf_range(0.28, 0.70)
		return
	global_position += to_target.normalized() * movement_speed * 1.7 * delta

func _process_ufo_attack(delta: float, distance_to_player: float) -> void:
	if ufo_windup > 0.0:
		ufo_windup = maxf(0.0, ufo_windup - delta)
		if ufo_windup <= 0.0:
			game.spawn_enemy_wave("ufo", global_position, self, 2, 430.0)
	elif distance_to_player < weapon_range and fire_cooldown <= 0.0:
		dashing = false
		dash_timer = 0.55
		ufo_windup = 0.62
		fire_cooldown = fire_rate

func _process_alien_troop_attack(to_player: Vector2, distance_to_player: float) -> void:
	if distance_to_player < weapon_range and fire_cooldown <= 0.0:
		game.spawn_alien_bolt(global_position, to_player.normalized(), shot_speed, shot_damage, 2.4, 3.0)
		fire_cooldown = fire_rate

func _process_helicopter_attack(delta: float, to_player: Vector2, distance_to_player: float) -> void:
	if rocket_windup > 0.0:
		rocket_windup = maxf(0.0, rocket_windup - delta)
		if rocket_windup <= 0.0:
			var rocket_direction := (rocket_target_position - global_position).normalized()
			var rocket_distance := global_position.distance_to(rocket_target_position)
			game.spawn_enemy_projectile(global_position, rocket_direction, 330.0, 2, rocket_distance, false, false, 58.0, false)
			fire_cooldown = fire_rate + game.rng.randf_range(0.0, 0.25) + 0.72
	if distance_to_player < weapon_range and fire_cooldown <= 0.0 and rocket_windup <= 0.0:
		helicopter_shot_count += 1
		if helicopter_shot_count % 3 == 0:
			rocket_target_position = player.global_position
			rocket_windup = 1.2
		else:
			var direction := to_player.normalized()
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage, -1.0, false, true, 0.0, false)
			fire_cooldown = fire_rate + game.rng.randf_range(0.0, 0.25) + 0.72

func _move_actor(step: Vector2) -> void:
	if vehicle_type != "":
		var angle_delta := wrapf(step.angle() - vehicle_angle, -PI, PI)
		var max_turn := 5.2 * step.length() / movement_speed
		vehicle_angle += clampf(angle_delta, -max_turn, max_turn)
	var next_x := global_position + Vector2(step.x, 0)
	if not _is_position_blocked(next_x):
		global_position = next_x
	var next_y := global_position + Vector2(0, step.y)
	if not _is_position_blocked(next_y):
		global_position = next_y

func _is_position_blocked(candidate: Vector2) -> bool:
	if airborne or intangible:
		return false
	if vehicle_type != "":
		return city_world.is_actor_position_blocked(candidate, 0.0, collision_radius, collision_radius, 0.0, 0.0)
	return city_world.is_actor_position_blocked(candidate, FOOT_OFFSET, COLLISION_RADIUS, MAP_EDGE_RADIUS, 14.0, 35.0)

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

func _draw() -> void:
	var frame := int(animation_time / 125.0) % 4 if moving else 0
	var shadow_cell := UI.get_size() / 4
	var shadow_source := Rect2(Vector2(2, 2) * shadow_cell, shadow_cell)
	if rank_id == "specter":
		var emergence_progress := 1.0 - emerging / 0.9
		var ghost_alpha := 0.12 + 0.48 * emergence_progress
		draw_texture_rect_region(UI, Rect2(-15, 4, 30, 13), shadow_source, Color(1, 1, 1, ghost_alpha))
		if emerging > 0.0:
			var effect_cell := COMBAT_EFFECTS.get_size() / 4
			var effect_scale := effect_cell / 320.0
			var effect_source := Rect2(Vector2(3, 2) * effect_cell + Vector2(42, 40) * effect_scale, Vector2(215, 213) * effect_scale)
			var effect_size := Vector2(28.0 + emergence_progress * 40.0, 17.0 + emergence_progress * 11.0)
			draw_texture_rect_region(COMBAT_EFFECTS, Rect2(-effect_size.x / 2.0, 8.0 - effect_size.y / 2.0, effect_size.x, effect_size.y), effect_source, Color(1, 1, 1, 0.45 * (1.0 - emergence_progress)))
		var actor_cell := ACTORS.get_size() / 4
		var actor_source := Rect2(Vector2(frame, 3) * actor_cell, actor_cell)
		draw_texture_rect_region(ACTORS, Rect2(-21, -24, 42, 48), actor_source, Color(1, 1, 1, ghost_alpha))
		return
	if vehicle_type != "":
		var shadow_width := 121.0 if vehicle_type == "helicopter" else (94.0 if vehicle_type == "ufo" else (109.0 if vehicle_type == "mech" else (73.0 if vehicle_type == "exosuit" else 88.0)))
		var shadow_height := 33.0 if vehicle_type == "helicopter" else (22.0 if vehicle_type == "ufo" else (29.0 if vehicle_type == "mech" else (21.0 if vehicle_type == "exosuit" else 24.0)))
		draw_texture_rect_region(UI, Rect2(-shadow_width / 2.0, 5, shadow_width, shadow_height), shadow_source)
		if vehicle_type == "helicopter":
			var helicopter_cell := HELICOPTER_BODY.get_size() / 2
			var helicopter_size := Vector2(112.0, 98.0)
			var rotation := vehicle_angle + PI / 2.0
			var rotor_scale := 1.57
			draw_set_transform(Vector2.ZERO, rotation, Vector2.ONE)
			draw_texture_rect_region(HELICOPTER_BODY, Rect2(-helicopter_size.x / 2.0, -helicopter_size.y / 2.0, helicopter_size.x, helicopter_size.y), Rect2(Vector2.ZERO, helicopter_cell))
			draw_set_transform(Vector2(0, -11.0 * rotor_scale), rotation, Vector2(rotor_scale, rotor_scale * 0.18))
			draw_circle(Vector2.ZERO, 22.0, Color(0.47, 0.46, 0.52, 0.2))
			draw_set_transform(Vector2(0, -11.0 * rotor_scale), rotation + animation_time * 0.055, Vector2.ONE * rotor_scale)
			draw_rect(Rect2(-22.0, -1.5, 44.0, 3.0), Color(0.16, 0.16, 0.21, 0.5))
			draw_rect(Rect2(-20.0, -0.5, 40.0, 1.0), Color(0.71, 0.66, 0.63, 0.28))
			draw_circle(Vector2.ZERO, 2.6, Color("262431"))
			draw_arc(Vector2.ZERO, 1.4, 0.0, TAU, 16, Color("928b8e"), 0.8, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif vehicle_type == "exosuit":
			var exosuit_cell := EXOSUIT.get_size() / Vector2(4.0, 1.0)
			var exosuit_frame := int(animation_time / 135.0) % 4 if moving else 0
			draw_texture_rect_region(EXOSUIT, Rect2(-29.5, -44.0, 59.0, 88.0), Rect2(Vector2(exosuit_frame, 0) * exosuit_cell, exosuit_cell))
		elif vehicle_type == "mech":
			var robot_cell := ROBOT.get_size() / Vector2(2.0, 2.0)
			var robot_frame := int(animation_time / 135.0) % 4 if moving else 0
			var bob := sin(animation_time / 190.0)
			var robot_source := Rect2(Vector2(robot_frame % 2, int(robot_frame / 2)) * robot_cell, robot_cell)
			draw_texture_rect_region(ROBOT, Rect2(-45.0, -52.0 + bob, 90.0, 104.0), robot_source)
		elif vehicle_type == "ufo":
			var vehicle_cell := VEHICLES.get_size() / Vector2(2.0, 3.0)
			var ufo_bob := sin(animation_time / 145.0) * 2.0
			draw_texture_rect_region(VEHICLES, Rect2(-53.0, -36.0 + ufo_bob, 106.0, 72.0), Rect2(Vector2(1, 2) * vehicle_cell, vehicle_cell))
		else:
			var vehicle_cell := VEHICLES.get_size() / Vector2(2.0, 3.0)
			var vehicle_index := Vector2(1, 0) if vehicle_type == "van" else (Vector2(0, 1) if vehicle_type == "tank" else Vector2.ZERO)
			var vehicle_size := Vector2(100.0, 66.0) if vehicle_type == "van" else (Vector2(78.0, 93.0) if vehicle_type == "tank" else Vector2(85.0, 58.0))
			draw_set_transform(Vector2.ZERO, vehicle_angle + PI / 2.0, Vector2.ONE)
			draw_texture_rect_region(VEHICLES, Rect2(-vehicle_size.x / 2.0, -vehicle_size.y / 2.0, vehicle_size.x, vehicle_size.y), Rect2(vehicle_index * vehicle_cell, vehicle_cell))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect_region(UI, Rect2(-16, 1, 32, 16), shadow_source)
		if rank_id == "soldier":
			var soldier_cell := SOLDIER.get_size() / 4
			draw_texture_rect_region(SOLDIER, Rect2(-13, -18, 26, 32), Rect2(Vector2(frame, 0) * soldier_cell, soldier_cell))
		else:
			var actor_cell := ACTORS.get_size() / 4
			var actor_row := 2 if kind == "alien" else 0
			var actor_source := Rect2(Vector2(frame, actor_row) * actor_cell, actor_cell)
			var actor_size := actor_sprite_size(kind, rank_id)
			draw_texture_rect_region(ACTORS, Rect2(-actor_size.x / 2.0, -actor_size.y / 2.0, actor_size.x, actor_size.y), actor_source)
	if health < max_health:
		var bar_width := 100.0 if vehicle_type == "mech" else (106.0 if vehicle_type == "helicopter" else (79.0 if vehicle_type == "ufo" else (75.0 if vehicle_type in ["tank", "exosuit"] else (67.0 if vehicle_type != "" else (31.0 if rank_id == "alienTroop" else 26.0)))))
		var bar_y := -60.0 if vehicle_type == "mech" else (-54.0 if vehicle_type == "helicopter" else (-45.0 if vehicle_type == "ufo" else (-50.0 if vehicle_type == "exosuit" else (-42.0 if vehicle_type == "tank" else (-37.0 if vehicle_type == "van" else (-33.0 if vehicle_type == "patrol" else -24.0))))))
		draw_rect(Rect2(-bar_width / 2.0, bar_y, bar_width, 3), Color("382d35"))
		draw_rect(Rect2(-bar_width / 2.0, bar_y, bar_width * float(health) / max_health, 3), Color("d87968"))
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
