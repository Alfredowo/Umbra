extends Node2D

const CityWorld := preload("res://scripts/city_world.gd")
const DURATION := 0.9
const FILL_DURATION := 0.35
const PLAYER_HIT_RADIUS := 22.0

var game
var source_actor: Node2D
var direction := Vector2.RIGHT
var damage := 2
var beam_length := 0.0
var visible_length := 0.0
var remaining_time := DURATION

func configure(owner_game, source: Node2D, beam_direction: Vector2) -> void:
	game = owner_game
	source_actor = source
	direction = beam_direction.normalized()

func _process(delta: float) -> void:
	if game == null or not is_instance_valid(source_actor):
		if game != null:
			game.remove_enemy_laser(self)
		else:
			queue_free()
		return
	if not game.started or game.paused or game.over:
		return
	delta = game.get_world_delta(delta)
	global_position = source_actor.global_position
	beam_length = game.city.segment_length_to_building(global_position, direction, game.ray_length_to_world_edge(global_position, direction))
	visible_length = minf(beam_length, visible_length + maxf(CityWorld.MAP_SIZE.x, CityWorld.MAP_SIZE.y) / FILL_DURATION * delta)
	remaining_time = maxf(0.0, remaining_time - delta)
	var beam_end := global_position + direction * visible_length
	var closest_point := Geometry2D.get_closest_point_to_segment(game.player.global_position, global_position, beam_end)
	if game.player.global_position.distance_to(closest_point) < PLAYER_HIT_RADIUS and game.player.take_hit(damage):
		game.on_player_hit()
	if remaining_time <= 0.0:
		game.remove_enemy_laser(self)
		return
	queue_redraw()

func _draw() -> void:
	var fade := minf(1.0, remaining_time / 0.14)
	draw_set_transform(Vector2.ZERO, direction.angle(), Vector2.ONE)
	draw_line(Vector2.ZERO, Vector2(visible_length, 0.0), Color(0.55, 0.92, 1.0, fade * 0.52), 6.0, true)
	draw_line(Vector2.ZERO, Vector2(visible_length, 0.0), Color(1.0, 1.0, 1.0, fade), 2.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
