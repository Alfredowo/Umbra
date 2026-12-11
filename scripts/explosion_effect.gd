extends Node2D

const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")
const SpriteFit := preload("res://scripts/sprite_fit.gd")
const DURATION := 0.36

var game
var radius := 58.0
var life := DURATION

func configure(owner_game, effect_radius: float) -> void:
	game = owner_game
	radius = effect_radius
	life = DURATION

func _process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	life = maxf(0.0, life - delta)
	if life <= 0.0:
		game.remove_explosion(self)
		return
	queue_redraw()

func _draw() -> void:
	var progress := 1.0 - life / DURATION
	var extent := radius * 2.0 * (0.55 + 0.45 * progress)
	var alpha := clampf(life / DURATION, 0.0, 1.0)
	var source := SpriteFit.combat_crop(COMBAT_EFFECTS, 15)
	var fitted := SpriteFit.fitted_rect(source, Rect2(-extent / 2.0, -extent / 2.0, extent, extent))
	draw_texture_rect_region(COMBAT_EFFECTS, fitted, Rect2(source), Color(1.0, 1.0, 1.0, alpha))
