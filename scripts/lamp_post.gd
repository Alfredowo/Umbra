extends Node2D

const PROPS := preload("res://assets/sprites/city-props-atlas.webp")
const SpriteFit := preload("res://scripts/sprite_fit.gd")
const VISUAL_SIZE := Vector2(40, 52)

func configure(lamp_position: Vector2, base_y: float) -> void:
	position = Vector2(lamp_position.x, base_y)
	z_index = clampi(floori(base_y), 0, 4095)
	queue_redraw()

func _draw() -> void:
	var source := SpriteFit.atlas_region(PROPS, 2, 2, 1)
	var destination := Rect2(Vector2(-VISUAL_SIZE.x / 2.0, -21.0 - VISUAL_SIZE.y / 2.0), VISUAL_SIZE)
	var bounds := SpriteFit.opaque_bounds(PROPS, source)
	if bounds.size.x > 0 and bounds.size.y > 0:
		draw_texture_rect_region(PROPS, SpriteFit.fitted_rect(bounds, destination), Rect2(bounds))
