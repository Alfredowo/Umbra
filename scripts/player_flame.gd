extends Node2D

const FIRE_ATLAS := preload("res://assets/sprites/flamethrower-fire-atlas.webp")
const GROWTH_DURATION := 0.12
const DAMAGE_RANGE := 130.0
const VISUAL_RANGE := 112.0
const SPREAD := 0.58
const INTERVAL := 0.1
const DAMAGE := 2

var game
var direction := Vector2.DOWN
var age := 0.0
var active_range := 0.0
var visual_range := 0.0
var fuel_timer := INTERVAL
var target_cooldowns: Dictionary = {}

func configure(owner_game) -> void:
	game = owner_game

func _process(delta: float) -> void:
	if game == null:
		return
	if not game.started or game.paused or game.over or not game.attack_held or game.player.weapon_index != 8:
		game.remove_player_flame(self)
		return
	direction = game.player.aim_direction.normalized()
	if direction.length_squared() <= 0.0001:
		direction = Vector2.DOWN
	var origin: Vector2 = game.player.global_position
	global_position = origin + direction * 18.0
	age += delta
	active_range = DAMAGE_RANGE * minf(1.0, age / GROWTH_DURATION)
	visual_range = minf(VISUAL_RANGE * minf(1.0, age / GROWTH_DURATION), game.city.segment_length_to_building(origin, direction, VISUAL_RANGE))
	fuel_timer -= delta
	while fuel_timer <= 0.0:
		if game.player.ammo[8] <= 0:
			game.remove_player_flame(self)
			return
		game.player.ammo[8] -= 1
		fuel_timer += INTERVAL
	var minimum_dot := cos(SPREAD)
	for target in game.police + game.kids:
		if not is_instance_valid(target) or target.health <= 0 or target.get("intangible") == true:
			continue
		var target_id: int = target.get_instance_id()
		if target_cooldowns.has(target_id) and age < target_cooldowns[target_id]:
			continue
		var offset: Vector2 = target.global_position - origin
		var distance := offset.length()
		if distance > active_range:
			continue
		if distance >= 16.0 and offset.normalized().dot(direction) < minimum_dot:
			continue
		if game.city.segment_intersects_building(origin, target.global_position, 0.0, true):
			continue
		target_cooldowns[target_id] = age + INTERVAL
		game._apply_attack_damage(target, DAMAGE)
	queue_redraw()

func _draw() -> void:
	if active_range <= 0.0:
		return
	var frame := int(Time.get_ticks_msec() / 58) % 16
	var cell := FIRE_ATLAS.get_size() / 4
	var source := Rect2(Vector2(frame % 4, floori(float(frame) / 4.0)) * cell, cell)
	var width := maxf(16.0, visual_range * 0.96)
	draw_set_transform(Vector2.ZERO, game.player.aim_direction.angle(), Vector2.ONE)
	draw_texture_rect_region(FIRE_ATLAS, Rect2(0.0, -width / 2.0, visual_range, width), source, Color(1.0, 1.0, 1.0, 0.68))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
