extends Node2D

const PARTICLE_COUNT := 18
const LIFETIME := 0.5
const MIN_SPEED := 30.0
const MAX_SPEED := 110.0
const MIN_RADIUS := 2.2
const MAX_RADIUS := 4.6
# Mancha breve en el punto del impacto que ayuda a que el golpe se note.
const SPLAT_RADIUS := 6.5
const SPLAT_ALPHA := 0.45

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
		particle_velocities.append(Vector2.RIGHT.rotated(angle) * randf_range(MIN_SPEED, MAX_SPEED))
		particle_radii.append(randf_range(MIN_RADIUS, MAX_RADIUS))

func world_occlusion_radius() -> float:
	var extent := SPLAT_RADIUS
	for index in mini(particle_count, particle_velocities.size()):
		var particle_position: Vector2 = particle_velocities[index] * elapsed
		particle_position.y += 30.0 * elapsed * elapsed
		extent = maxf(extent, particle_position.length() + particle_radii[index])
	return extent

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= LIFETIME:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var fade := 1.0 - elapsed / LIFETIME
	draw_circle(Vector2.ZERO, SPLAT_RADIUS * (0.6 + 0.4 * fade), Color(splatter_color.darkened(0.25), SPLAT_ALPHA * fade))
	for index in particle_count:
		var position := particle_velocities[index] * elapsed
		position.y += 30.0 * elapsed * elapsed
		draw_circle(position, particle_radii[index] * fade, Color(splatter_color, fade))
