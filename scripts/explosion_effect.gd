extends Node2D

const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")
const SpriteFit := preload("res://scripts/sprite_fit.gd")
const DURATION := 0.36
# Igual que el prototipo web: 22 partículas con velocidad de 30 a 180 y vida de 0.3 a 0.6 s.
const PARTICLE_COUNT := 22
const PARTICLE_MIN_SPEED := 30.0
const PARTICLE_SPEED_RANGE := 150.0
const PARTICLE_MIN_LIFE := 0.3
const PARTICLE_LIFE_RANGE := 0.3
const PARTICLE_LARGE_SPRITE := 15
const PARTICLE_SMALL_SPRITE := 14
const PARTICLE_SWITCH_LIFE := 0.42

var game
var radius := 58.0
var life := DURATION
var duration := DURATION
var use_particles := true
var particles: Array[Dictionary] = []

# Sorteo de una partícula; `roll_*` en [0, 1) para poder comprobarlo sin azar.
static func make_particle(roll_angle: float, roll_speed: float, roll_life: float) -> Dictionary:
	var angle := roll_angle * TAU
	var speed := PARTICLE_MIN_SPEED + roll_speed * PARTICLE_SPEED_RANGE
	var particle_life := PARTICLE_MIN_LIFE + roll_life * PARTICLE_LIFE_RANGE
	return {
		"position": Vector2.ZERO,
		"velocity": Vector2.from_angle(angle) * speed,
		"life": particle_life
	}

static func particle_sprite_index(particle_life: float) -> int:
	return PARTICLE_SMALL_SPRITE if particle_life > PARTICLE_SWITCH_LIFE else PARTICLE_LARGE_SPRITE

static func particle_size(particle_life: float) -> float:
	return 8.0 if particle_life > PARTICLE_SWITCH_LIFE else 16.0

static func particle_alpha(particle_life: float) -> float:
	return minf(1.0, particle_life * 3.0)

func configure(owner_game, effect_radius: float, with_particles: bool = true) -> void:
	game = owner_game
	radius = effect_radius
	use_particles = with_particles
	particles.clear()
	if use_particles:
		duration = PARTICLE_MIN_LIFE + PARTICLE_LIFE_RANGE
		for _index in PARTICLE_COUNT:
			particles.append(make_particle(randf(), randf(), randf()))
	else:
		duration = DURATION
	life = duration

func world_occlusion_radius() -> float:
	var extent := radius
	for particle in particles:
		var particle_position: Vector2 = particle["position"]
		extent = maxf(extent, particle_position.length() + particle_size(float(particle["life"])) * 0.5)
	return extent

func _process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	var step: float = game.get_world_delta(delta) if use_particles else delta
	life = maxf(0.0, life - step)
	for particle in particles:
		particle["position"] += particle["velocity"] * step
		particle["life"] = float(particle["life"]) - step
	if life <= 0.0:
		game.remove_explosion(self)
		return
	queue_redraw()

func _draw() -> void:
	if use_particles:
		_draw_particles()
		return
	var progress := 1.0 - life / duration
	var extent := radius * 2.0 * (0.55 + 0.45 * progress)
	var alpha := clampf(life / duration, 0.0, 1.0)
	var source := SpriteFit.combat_crop(COMBAT_EFFECTS, 15)
	var fitted := SpriteFit.fitted_rect(source, Rect2(-extent / 2.0, -extent / 2.0, extent, extent))
	draw_texture_rect_region(COMBAT_EFFECTS, fitted, Rect2(source), Color(1.0, 1.0, 1.0, alpha))

func _draw_particles() -> void:
	for particle in particles:
		var particle_life: float = particle["life"]
		if particle_life <= 0.0:
			continue
		var size := particle_size(particle_life)
		var source := SpriteFit.combat_crop(COMBAT_EFFECTS, particle_sprite_index(particle_life))
		var center: Vector2 = particle["position"]
		var fitted := SpriteFit.fitted_rect(source, Rect2(center - Vector2.ONE * size / 2.0, Vector2.ONE * size))
		draw_texture_rect_region(COMBAT_EFFECTS, fitted, Rect2(source), Color(1.0, 1.0, 1.0, particle_alpha(particle_life)))
