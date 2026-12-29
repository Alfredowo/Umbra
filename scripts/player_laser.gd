extends Node2D

const CityWorld := preload("res://scripts/city_world.gd")
const FILL_DURATION := 0.35
const AMMO_INTERVAL := 0.3
const DAMAGE_INTERVAL := 0.3
const DAMAGE := 3

var game
var direction := Vector2.RIGHT
var beam_length := 0.0
var visible_length := 0.0
var elapsed := 0.0
var ammo_timer := AMMO_INTERVAL
var target_cooldowns: Dictionary = {}

func configure(owner_game) -> void:
	game = owner_game

func _process(delta: float) -> void:
	if game == null:
		return
	if not game.started or game.paused or game.over or not game.attack_held or game.player.weapon_index != 7:
		game.remove_player_laser(self)
		return
	direction = game.player.aim_direction.normalized()
	if direction.length_squared() <= 0.0001:
		direction = Vector2.DOWN
	global_position = game.player.global_position + direction * 22.0
	beam_length = game.city.segment_length_to_building(global_position, direction, game.ray_length_to_world_edge(global_position, direction))
	visible_length = minf(beam_length, visible_length + CityWorld.MAP_SIZE.x / FILL_DURATION * delta)
	elapsed += delta
	ammo_timer -= delta
	while ammo_timer <= 0.0:
		if game.player.ammo[7] <= 0:
			game.remove_player_laser(self)
			return
		game.player.ammo[7] -= 1
		ammo_timer += AMMO_INTERVAL
	var beam_end := global_position + direction * visible_length
	for target in game.police + game.kids:
		if not is_instance_valid(target) or target.health <= 0 or target.get("intangible") == true:
			continue
		var target_id: int = target.get_instance_id()
		if target_cooldowns.has(target_id) and elapsed < target_cooldowns[target_id]:
			continue
		var closest_point := Geometry2D.get_closest_point_to_segment(target.global_position, global_position, beam_end)
		if target.global_position.distance_to(closest_point) < 26.0:
			target_cooldowns[target_id] = elapsed + DAMAGE_INTERVAL
			game._apply_attack_damage(target, DAMAGE)
	queue_redraw()

func _draw() -> void:
	var direction: Vector2 = game.player.aim_direction.normalized() if game != null else Vector2.RIGHT
	draw_set_transform(Vector2.ZERO, direction.angle(), Vector2.ONE)
	draw_line(Vector2.ZERO, Vector2(visible_length, 0.0), Color(0.25, 0.84, 0.77, 0.52), 8.0, true)
	draw_line(Vector2.ZERO, Vector2(visible_length, 0.0), Color("72d7c4"), 4.0, true)
	draw_line(Vector2.ZERO, Vector2(visible_length, 0.0), Color("ffffff"), 1.5, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
