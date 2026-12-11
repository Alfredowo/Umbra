extends Node2D

const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")

var game
var velocity := Vector2.ZERO
var damage := 2
var max_range := -1.0
var distance_travelled := 0.0
var pellet := false
var machine := false
var explosion_radius := 0.0
var fuse := 0.0
var collides_with_buildings := true
var projectile_type := "bullet"

func configure(owner_game, projectile_velocity: Vector2, projectile_damage := 2, projectile_range := -1.0, is_pellet := false, is_machine := false, blast_radius := 0.0, fuse_seconds := 0.0, building_collision := true, kind := "bullet") -> void:
	game = owner_game
	velocity = projectile_velocity
	damage = projectile_damage
	max_range = projectile_range
	distance_travelled = 0.0
	pellet = is_pellet
	machine = is_machine
	explosion_radius = blast_radius
	fuse = fuse_seconds
	collides_with_buildings = building_collision
	projectile_type = kind

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	var step_distance := velocity.length() * delta
	if max_range >= 0.0:
		step_distance = minf(step_distance, max_range - distance_travelled)
	if step_distance <= 0.0:
		game.remove_projectile(self)
		return
	var start := global_position
	var finish := start + velocity.normalized() * step_distance
	distance_travelled += step_distance
	game.resolve_projectile(self, start, finish)
	if not game.projectiles.has(self):
		return
	if max_range >= 0.0 and distance_travelled >= max_range:
		if explosion_radius > 0.0:
			game.detonate_projectile(self, finish)
		else:
			game.remove_projectile(self)
		return
	if fuse > 0.0:
		fuse -= delta
		if fuse <= 0.0:
			game.detonate_projectile(self, finish)

func _draw() -> void:
	if pellet:
		draw_circle(Vector2.ZERO, 3.0, Color("f3e4b2"))
		draw_arc(Vector2.ZERO, 3.0, 0.0, TAU, 16, Color("66543a"), 1.0, true)
		return
	var cell := COMBAT_EFFECTS.get_size() / 4
	var source_cell := Vector2(0, 0)
	if machine:
		source_cell = Vector2(0, 1)
	elif projectile_type == "rocket":
		source_cell = Vector2(2, 1)
	elif projectile_type == "grenade":
		source_cell = Vector2(0, 2)
	var source := Rect2(source_cell * cell, cell)
	draw_set_transform(Vector2.ZERO, velocity.angle(), Vector2.ONE)
	var destination := Rect2(-13.0, -6.0, 26.0, 12.0) if projectile_type == "rocket" else (Rect2(-8.5, -8.5, 17.0, 17.0) if projectile_type == "grenade" else (Rect2(-10.0, -4.0, 20.0, 8.0) if machine else Rect2(-7.5, -4.5, 15.0, 9.0)))
	draw_texture_rect_region(COMBAT_EFFECTS, destination, source)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
