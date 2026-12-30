extends Node2D

const CityWorld := preload("res://scripts/city_world.gd")

var game
var velocity := Vector2.ZERO
var speed := 243.0
var turn_rate := 2.4
var damage := 1
var remaining_time := 3.0

func configure(owner_game, initial_direction: Vector2, projectile_speed := 243.0, projectile_damage := 1, homing_turn_rate := 2.4, lifetime := 3.0) -> void:
	game = owner_game
	speed = projectile_speed
	turn_rate = homing_turn_rate
	damage = projectile_damage
	remaining_time = lifetime
	velocity = initial_direction.normalized() * speed

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	delta = game.get_world_delta(delta)
	remaining_time -= delta
	if remaining_time <= 0.0:
		game.remove_alien_bolt(self)
		return
	var to_player: Vector2 = game.player.global_position - global_position
	if not game.player.is_invisible() and to_player.length_squared() > 0.0001:
		velocity = Vector2.from_angle(rotate_toward(velocity.angle(), to_player.angle(), turn_rate * delta)) * speed
	var start := global_position
	var finish := start + velocity * delta
	if finish.x < 0.0 or finish.y < 0.0 or finish.x > CityWorld.MAP_SIZE.x or finish.y > CityWorld.MAP_SIZE.y:
		game.remove_alien_bolt(self)
		return
	var closest_point := Geometry2D.get_closest_point_to_segment(game.player.global_position, start, finish)
	if game.player.global_position.distance_to(closest_point) < 22.0:
		if game.player.take_hit(damage):
			game.on_player_hit()
		game.remove_alien_bolt(self)
		return
	global_position = finish
	queue_redraw()

func _draw() -> void:
	var fade := minf(1.0, remaining_time / 0.35)
	draw_circle(Vector2.ZERO, 4.0, Color(0.64, 1.0, 0.53, fade * 0.32))
	draw_circle(Vector2.ZERO, 3.0, Color(0.64, 1.0, 0.53, fade))
	draw_circle(Vector2.ZERO, 1.5, Color(0.96, 1.0, 0.85, fade))
