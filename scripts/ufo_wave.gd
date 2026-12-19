extends Node2D

const CityWorld := preload("res://scripts/city_world.gd")

# Velocidad de expansión de la onda que lanza el OVNI (antes 430).
const UFO_WAVE_SPEED := 360.0

var game
var owner_type := "player"
var source_actor: Node2D
var damage := 3
var expansion_speed := 620.0
var radius := 0.0
var max_radius := 0.0
var hit_player := false
var hit_targets: Dictionary = {}

func configure(owner_game, selected_owner: String, at_position: Vector2, source: Node2D = null, wave_damage := 3, speed := 620.0) -> void:
	game = owner_game
	owner_type = selected_owner
	source_actor = source
	damage = wave_damage
	expansion_speed = speed
	global_position = at_position
	max_radius = _get_max_radius(at_position)

func _get_max_radius(origin: Vector2) -> float:
	return maxf(maxf(origin.distance_to(Vector2.ZERO), origin.distance_to(Vector2(CityWorld.MAP_SIZE.x, 0.0))), maxf(origin.distance_to(Vector2(0.0, CityWorld.MAP_SIZE.y)), origin.distance_to(CityWorld.MAP_SIZE)))

func _process(delta: float) -> void:
	if game == null:
		return
	if not game.started or game.paused or game.over:
		return
	if owner_type == "ufo":
		delta = game.get_world_delta(delta)
	if owner_type == "ufo" and is_instance_valid(source_actor):
		global_position = source_actor.global_position
		max_radius = _get_max_radius(global_position)
	var previous_radius := radius
	radius = minf(max_radius, radius + expansion_speed * delta)
	if owner_type == "ufo":
		var player_distance: float = game.player.global_position.distance_to(global_position)
		if not hit_player and player_distance + 13.0 >= previous_radius and player_distance - 13.0 <= radius:
			hit_player = true
			if game.player.dash_timer <= 0.0 and game.player.take_hit(damage):
				game.on_player_hit()
	if owner_type == "player":
		for target in game.police + game.kids:
			if not is_instance_valid(target) or target.health <= 0:
				continue
			var target_id: int = target.get_instance_id()
			if hit_targets.has(target_id):
				continue
			var target_distance: float = target.global_position.distance_to(global_position)
			var target_radius: float = 12.0 if target.get("kind") == "kid" else float(target.get("actor_radius"))
			if target_distance + target_radius < previous_radius or target_distance - target_radius > radius:
				continue
			hit_targets[target_id] = true
			game._apply_attack_damage(target, damage, true)
	if radius >= max_radius:
		game.remove_enemy_wave(self)
		return
	queue_redraw()

func _draw() -> void:
	if radius <= 0.0:
		return
	var color := Color("b994e8") if owner_type == "ufo" else Color("c18fe8")
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, color, 3.5, true)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 64, Color(1.0, 1.0, 1.0, 0.94), 1.25, true)
