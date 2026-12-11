extends Node2D

const ACTORS := preload("res://assets/sprites/npc-walk-atlas.webp")
const UI := preload("res://assets/sprites/game-ui-atlas.webp")
const SOLDIER := preload("res://assets/sprites/soldier-walk-sheet.webp")
const VEHICLES := preload("res://assets/sprites/vehicles-atlas.webp")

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
var actor_radius := 15.0
var collision_radius := COLLISION_RADIUS
var vehicle_angle := PI / 2.0
var alerted := false
var pursuing := false
var contact_timer := 0.0
var animation_time := 0.0
var moving := false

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

func take_damage(amount: int) -> bool:
	health = maxi(0, health - amount)
	return health == 0

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	animation_time += delta * 1000.0
	contact_timer = maxf(0.0, contact_timer - delta)
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	var to_player: Vector2 = player.global_position - global_position
	var distance_to_player := to_player.length()
	if alerted:
		if pursuing and distance_to_player > RETURN_DISTANCE:
			pursuing = false
		elif not pursuing and distance_to_player <= ALERT_DISTANCE:
			pursuing = true
	if pursuing:
		var direction := to_player.normalized()
		moving = distance_to_player > CONTACT_DISTANCE
		if moving:
			_move_actor(direction * movement_speed * delta)
	else:
		moving = patrol_target.distance_to(global_position) > 18.0
		if moving:
			_move_actor(global_position.direction_to(patrol_target) * movement_speed * delta)
		else:
			_choose_patrol_target()
	if distance_to_player < CONTACT_DISTANCE and contact_timer <= 0.0:
		if player.take_hit(contact_damage):
			game.on_player_hit()
		contact_timer = CONTACT_COOLDOWN
	if distance_to_player >= CONTACT_DISTANCE and distance_to_player < weapon_range and fire_cooldown <= 0.0:
		var direction := to_player.normalized()
		if weapon_index == 3:
			for pellet_index in 5:
				var spread_angle := -0.14 + 0.07 * pellet_index
				game.spawn_enemy_projectile(global_position, direction.rotated(spread_angle), shot_speed, shot_damage, 195.0, true)
		elif weapon_index == 6:
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage, -1.0, false, true)
		elif weapon_index == 4:
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage, 520.0, false, false, 58.0, false)
		else:
			game.spawn_enemy_projectile(global_position, direction, shot_speed, shot_damage)
		fire_cooldown = fire_rate + game.rng.randf_range(0.0, 0.25)
	queue_redraw()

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
	if vehicle_type != "":
		draw_texture_rect_region(UI, Rect2(-44, 5, 88, 24), shadow_source)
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
			var actor_source := Rect2(Vector2(frame, 0) * actor_cell, actor_cell)
			draw_texture_rect_region(ACTORS, Rect2(-13, -18, 26, 32), actor_source)
	if health < max_health:
		var bar_width := 75.0 if vehicle_type == "tank" else (67.0 if vehicle_type != "" else 26.0)
		var bar_y := -42.0 if vehicle_type == "tank" else (-37.0 if vehicle_type == "van" else (-33.0 if vehicle_type == "patrol" else -24.0))
		draw_rect(Rect2(-bar_width / 2.0, bar_y, bar_width, 3), Color("382d35"))
		draw_rect(Rect2(-bar_width / 2.0, bar_y, bar_width * float(health) / max_health, 3), Color("d87968"))
