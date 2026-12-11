extends Node2D

const PROPS := preload("res://assets/sprites/city-props-atlas.webp")
const VISUAL_SIZE := Vector2(40, 52)

func configure(lamp_position: Vector2, base_y: float) -> void:
	position = Vector2(lamp_position.x, base_y)
	z_index = clampi(floori(base_y), 0, 4095)
	queue_redraw()

func _draw() -> void:
	var cell := PROPS.get_size() / 2
	var source := Rect2(Vector2(1, 0) * cell, cell)
	# The source cell contains transparent padding; this wider fit keeps the lamp itself at 40 × 52.
	draw_texture_rect_region(PROPS, Rect2(-50, -57, 100, 72), source)
