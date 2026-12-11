extends Node2D

const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")
const SpriteFit := preload("res://scripts/sprite_fit.gd")
const COMBAT_CROPS := [Rect2i(131, 162, 190, 192), Rect2i(127, 162, 185, 192), Rect2i(124, 128, 181, 224), Rect2i(125, 120, 174, 229), Rect2i(109, 156, 228, 178), Rect2i(101, 156, 217, 178), Rect2i(53, 123, 232, 206), Rect2i(52, 123, 216, 205), Rect2i(109, 80, 224, 209), Rect2i(37, 108, 287, 181), Rect2i(61, 135, 246, 155), Rect2i(42, 40, 256, 252), Rect2i(126, 79, 224, 205), Rect2i(52, 103, 256, 189), Rect2i(142, 132, 164, 154), Rect2i(55, 56, 236, 215)]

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
	var sprite_index := 0
	if machine:
		sprite_index = 4
	elif projectile_type == "rocket":
		sprite_index = 6
	elif projectile_type == "grenade":
		sprite_index = 8
	draw_set_transform(Vector2.ZERO, velocity.angle(), Vector2.ONE)
	var destination := Rect2(-13.0, -6.0, 26.0, 12.0) if projectile_type == "rocket" else (Rect2(-8.5, -8.5, 17.0, 17.0) if projectile_type == "grenade" else (Rect2(-10.0, -4.0, 20.0, 8.0) if machine else Rect2(-7.5, -4.5, 15.0, 9.0)))
	var source := _combat_crop(sprite_index)
	if source.size.x > 0 and source.size.y > 0:
		draw_texture_rect_region(COMBAT_EFFECTS, destination, Rect2(source))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _combat_crop(index: int) -> Rect2i:
	return SpriteFit.atlas_scaled_crop(COMBAT_EFFECTS, 4, 4, index, Vector2i(320, 320), COMBAT_CROPS[index])
