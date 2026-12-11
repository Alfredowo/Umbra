extends Node2D

const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")

var game
var velocity := Vector2.ZERO
var damage := 1

func configure(owner_game, projectile_velocity: Vector2, projectile_damage := 1) -> void:
	game = owner_game
	velocity = projectile_velocity
	damage = projectile_damage

func _physics_process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	var start := global_position
	var finish := start + velocity * delta
	game.resolve_enemy_projectile(self, start, finish)

func _draw() -> void:
	var cell := COMBAT_EFFECTS.get_size() / 4
	var source := Rect2(Vector2.ZERO, cell)
	draw_set_transform(Vector2.ZERO, velocity.angle(), Vector2.ONE)
	draw_texture_rect_region(COMBAT_EFFECTS, Rect2(-7.5, -4.5, 15, 9), source, Color("f18a72"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
