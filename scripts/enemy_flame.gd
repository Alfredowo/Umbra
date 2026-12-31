extends Node2D

const FIRE_ATLAS := preload("res://assets/sprites/flamethrower-fire-atlas.webp")
const MAX_LIFE := 0.78
const GROWTH_DURATION := 0.15
const DAMAGE_RANGE := 130.0
const VISUAL_RANGE := 112.0
const SPREAD := 0.58
const TURN_RATE := 1.6

var game
var source_actor: Node2D
var angle := 0.0
var age := 0.0
var life := MAX_LIFE
var active_range := 0.0
var visual_range := VISUAL_RANGE
var hit_player := false

func configure(owner_game, source: Node2D, initial_angle: float) -> void:
	game = owner_game
	source_actor = source
	angle = initial_angle

func _process(delta: float) -> void:
	if game == null or not is_instance_valid(source_actor):
		if game != null:
			game.remove_enemy_flame(self)
		else:
			queue_free()
		return
	if not game.started or game.paused or game.over:
		return
	delta = game.get_world_delta(delta)
	var origin: Vector2 = source_actor.global_position
	var target_direction: Vector2 = game.player.global_position - origin
	angle = rotate_toward(angle, target_direction.angle(), TURN_RATE * delta)
	global_position = origin + Vector2.from_angle(angle) * 18.0
	age += delta
	life = maxf(0.0, life - delta)
	var growth := minf(1.0, age / GROWTH_DURATION)
	active_range = DAMAGE_RANGE * growth
	visual_range = minf(VISUAL_RANGE * growth, game.city.segment_length_to_building(origin, Vector2.from_angle(angle), VISUAL_RANGE * growth))
	active_range = minf(active_range, game.city.segment_length_to_building(origin, Vector2.from_angle(angle), active_range))
	if not hit_player:
		var distance_to_player := target_direction.length()
		if distance_to_player <= active_range and not game.city.segment_intersects_building(origin, game.player.global_position, 0.0, true) and (distance_to_player < 16.0 or target_direction.normalized().dot(Vector2.from_angle(angle)) >= cos(SPREAD)):
			hit_player = true
			if game.player.take_hit(1):
				game.on_player_hit()
	if life <= 0.0:
		game.remove_enemy_flame(self)
		return
	queue_redraw()

func _draw() -> void:
	if active_range <= 0.0:
		return
	var frame := int(Time.get_ticks_msec() / 58) % 16
	var cell := FIRE_ATLAS.get_size() / 4
	var source := Rect2(Vector2(frame % 4, floori(float(frame) / 4.0)) * cell, cell)
	var width := maxf(16.0, visual_range * 0.96)
	var fade := minf(1.0, life / 0.08)
	draw_set_transform(Vector2.ZERO, angle, Vector2.ONE)
	draw_texture_rect_region(FIRE_ATLAS, Rect2(0.0, -width / 2.0, visual_range, width), source, Color(1.0, 1.0, 1.0, fade * 0.68))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
