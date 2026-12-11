extends Node2D

const PICKUP_ATLAS := preload("res://assets/sprites/pickup-atlas.webp")
const UI_ATLAS := preload("res://assets/sprites/game-ui-atlas.webp")
const PICKUP_RANGE := 27.0
const LIFETIME := 30.0

var game
var life := LIFETIME
var bob := 0.0

func configure(owner_game) -> void:
	game = owner_game
	bob = 0.0

func _process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	life -= delta
	bob += delta * 3.0
	if life <= 0.0:
		game.remove_pickup(self)
		return
	if global_position.distance_to(game.player.global_position) < PICKUP_RANGE:
		game.collect_knife(self)
		return
	queue_redraw()

func _draw() -> void:
	var cell := PICKUP_ATLAS.get_size() / 4
	var source := Rect2(Vector2(0, 1) * cell, cell)
	var shadow_cell := UI_ATLAS.get_size() / 4
	var shadow_source := Rect2(Vector2(2, 2) * shadow_cell, shadow_cell)
	var alpha := 1.0
	if life < 5.0:
		alpha = 1.0 if cos(2.0 * PI * (2.0 * (5.0 - life) + 0.3 * pow(5.0 - life, 2.0))) >= 0.0 else 0.2
	var offset_y := sin(bob) * 4.0
	draw_texture_rect_region(UI_ATLAS, Rect2(0, 8 + offset_y, 35, 14), shadow_source, Color(1, 1, 1, alpha))
	draw_texture_rect_region(PICKUP_ATLAS, Rect2(0, offset_y, 42, 34), source, Color(1, 1, 1, alpha))
