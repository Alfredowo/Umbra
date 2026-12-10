extends Node2D

const CityWorld = preload("res://scripts/city_world.gd")
const HERO := preload("res://assets/sprites/hero-walk-sheet.webp")

const WALK_SPEED := 243.0
const DASH_SPEED := 690.0
const DASH_DURATION := 0.19
const DASH_ENERGY_COST := 23.0
const ENERGY_REGEN_RATE := 15.0
const FIST_ENERGY_COST := 8.0
const FIST_RANGE := 43.0
const FIST_COOLDOWN := 0.34
const FIST_ANIMATION_DURATION := 0.16
const HIT_INVULNERABILITY := 1.1
const FOOT_OFFSET := 12.0
const COLLISION_RADIUS := 5.0
const FRAME_DURATION := 0.11

var city_world
var active := false
var facing := Vector2.DOWN
var last_move := Vector2.DOWN
var animation_time := 0.0
var moving := false
var energy := 100.0
var energy_regen_delay := 0.0
var energy_spent_this_step := false
var dash_timer := 0.0
var dash_direction := Vector2.DOWN
var health := 5
var invulnerability_timer := 0.0
var attack_cooldown := 0.0
var attack_timer := 0.0
var last_attack_started := false

func start_melee_attack(targets: Array) -> Node2D:
	last_attack_started = false
	if attack_cooldown > 0.0 or energy < FIST_ENERGY_COST:
		return null
	energy -= FIST_ENERGY_COST
	energy_spent_this_step = true
	energy_regen_delay = 0.2
	attack_cooldown = FIST_COOLDOWN
	attack_timer = FIST_ANIMATION_DURATION
	last_attack_started = true
	var target: Node2D
	var best_distance := FIST_RANGE
	for candidate in targets:
		if not is_instance_valid(candidate) or candidate.get("health") == null or candidate.health <= 0:
			continue
		var offset: Vector2 = candidate.global_position - global_position
		var distance := offset.length()
		if distance >= best_distance or distance <= 0.0:
			continue
		if offset.normalized().dot(facing.normalized()) <= -0.05:
			continue
		target = candidate
		best_distance = distance
	return target

func take_hit(damage: int) -> bool:
	if damage <= 0 or invulnerability_timer > 0.0 or dash_timer > 0.0 or health <= 0:
		return false
	health = maxi(0, health - damage)
	invulnerability_timer = HIT_INVULNERABILITY
	return true

func try_start_dash() -> bool:
	if energy <= 0.0 or dash_timer > 0.0:
		return false
	energy = maxf(0.0, energy - DASH_ENERGY_COST)
	energy_spent_this_step = true
	energy_regen_delay = 0.8 if energy <= 0.0 else 0.2
	dash_direction = last_move.normalized() if last_move.length_squared() > 0.0 else Vector2.DOWN
	dash_timer = DASH_DURATION
	return true

func regenerate_energy(delta: float) -> void:
	if energy_spent_this_step:
		energy_spent_this_step = false
		return
	if energy_regen_delay > 0.0:
		energy_regen_delay = maxf(0.0, energy_regen_delay - delta)
		return
	energy = minf(100.0, energy + ENERGY_REGEN_RATE * delta)

func _ready() -> void:
	if city_world == null:
		city_world = get_node("../City")

func _physics_process(delta: float) -> void:
	if not active:
		return
	dash_timer = maxf(0.0, dash_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_timer = maxf(0.0, attack_timer - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	var direction := Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	).normalized()
	var has_input := direction.length_squared() > 0.0
	moving = has_input or dash_timer > 0.0
	if has_input:
		last_move = direction
		facing = dash_direction if dash_timer > 0.0 else direction
		animation_time += delta
	if moving:
		var step := (dash_direction * DASH_SPEED if dash_timer > 0.0 else direction * WALK_SPEED) * delta
		var candidate := position + Vector2(step.x, 0)
		if not city_world.is_position_blocked(candidate, COLLISION_RADIUS, FOOT_OFFSET):
			position = candidate
		candidate = position + Vector2(0, step.y)
		if not city_world.is_position_blocked(candidate, COLLISION_RADIUS, FOOT_OFFSET):
			position = candidate
	else:
		animation_time = 0.0
	regenerate_energy(delta)
	queue_redraw()

func _draw() -> void:
	var row := 0 if facing.y >= 0 else 3
	if absf(facing.x) >= 0.1:
		row = 1 if facing.x < 0 else 2
	var frame := int(animation_time / FRAME_DURATION) % 4 if moving else 0
	var cell := HERO.get_size() / 4
	var source := Rect2(Vector2(frame, row) * cell, cell)
	var flashing := invulnerability_timer > 0.0 and wrapi(int(Time.get_ticks_msec() / 100), 0, 8) >= 5
	if dash_timer > 0.0:
		draw_texture_rect_region(HERO, Rect2(-24 - dash_direction.x * 23, -26 - dash_direction.y * 23, 48, 48), source, Color(1, 1, 1, 0.24))
	if not flashing:
		draw_texture_rect_region(HERO, Rect2(-24, -26, 48, 48), source, Color(1, 0.72, 0.72, 1) if invulnerability_timer > 0.0 else Color.WHITE)
	if attack_timer > 0.0:
		var progress := 1.0 - attack_timer / FIST_ANIMATION_DURATION
		var alpha := sin(progress * PI) * 0.85
		var center := facing * 8.0
		draw_arc(center, 28.0, facing.angle() - 0.62 + progress * 0.18, facing.angle() + 0.62 + progress * 0.18, 18, Color(1.0, 0.78, 0.48, alpha), 3.0, true)
