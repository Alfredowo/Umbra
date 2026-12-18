extends Node2D

const PARTICLE_COUNT := 12
const LIFETIME := 0.38

var splatter_color := Color("#a92f3e")
var elapsed := 0.0
var particle_count := PARTICLE_COUNT
var particle_velocities: Array[Vector2] = []
var particle_radii: Array[float] = []

func configure(color: Color) -> void:
	splatter_color = color
	particle_velocities.clear()
	particle_radii.clear()
	for index in PARTICLE_COUNT:
		var angle := TAU * float(index) / PARTICLE_COUNT + randf_range(-0.2, 0.2)
		particle_velocities.append(Vector2.RIGHT.rotated(angle) * randf_range(24.0, 92.0))
		particle_radii.append(randf_range(1.5, 3.5))

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= LIFETIME:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var fade := 1.0 - elapsed / LIFETIME
	for index in particle_count:
		var position := particle_velocities[index] * elapsed
		position.y += 30.0 * elapsed * elapsed
		draw_circle(position, particle_radii[index] * fade, Color(splatter_color, fade))
