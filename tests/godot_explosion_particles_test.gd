extends SceneTree

const ExplosionScript := preload("res://scripts/explosion_effect.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	assert(ExplosionScript.PARTICLE_COUNT == 22, "El prototipo web usa 22 partículas")
	var slow := ExplosionScript.make_particle(0.0, 0.0, 0.0)
	assert(is_equal_approx(slow["velocity"].length(), 30.0) and is_equal_approx(slow["life"], 0.3))
	var fast := ExplosionScript.make_particle(0.25, 0.999999, 0.999999)
	assert(fast["velocity"].length() > 179.0 and fast["life"] > 0.599)
	assert(fast["velocity"].is_equal_approx(Vector2.from_angle(PI / 2.0) * fast["velocity"].length()))
	assert(ExplosionScript.particle_sprite_index(0.5) == 14 and ExplosionScript.particle_size(0.5) == 8.0)
	assert(ExplosionScript.particle_sprite_index(0.3) == 15 and ExplosionScript.particle_size(0.3) == 16.0)
	assert(is_equal_approx(ExplosionScript.particle_alpha(0.1), 0.3) and ExplosionScript.particle_alpha(0.6) == 1.0)

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	scene._start_game()
	scene._set_display_option("explosion_particles", true)
	scene.spawn_explosion_effect(Vector2(300, 300), 58.0)
	var effect = scene.explosions[0]
	assert(effect.use_particles and effect.particles.size() == 22)
	assert(is_equal_approx(effect.duration, 0.6) and is_equal_approx(effect.life, 0.6))
	var first_position: Vector2 = effect.particles[0]["position"]
	effect._process(0.1)
	assert(not effect.particles[0]["position"].is_equal_approx(first_position), "Las partículas se desplazan")
	scene.focus_active = true
	var before: Vector2 = effect.particles[1]["position"]
	effect._process(0.1)
	var slowed: float = (effect.particles[1]["position"] - before).length()
	assert(slowed < effect.particles[1]["velocity"].length() * 0.1 * 0.5, "Ultra Instinto ralentiza las partículas como el resto del mundo")
	scene.focus_active = false
	effect._process(1.0)
	assert(scene.explosions.is_empty() and scene.pooled_explosion_effects.has(effect))

	scene._set_display_option("explosion_particles", false)
	scene.spawn_explosion_effect(Vector2(300, 300), 58.0)
	var sprite_effect = scene.explosions[0]
	assert(sprite_effect == effect, "El nodo reciclado cambia de estilo al reconfigurarse")
	assert(not sprite_effect.use_particles and sprite_effect.particles.is_empty())
	assert(is_equal_approx(sprite_effect.life, ExplosionScript.DURATION))
	sprite_effect._process(0.1)
	assert(is_equal_approx(sprite_effect.life, ExplosionScript.DURATION - 0.1), "Sin partículas se conserva el sprite expandido")
	scene._set_display_option("explosion_particles", true)
	scene.free()
	print("Godot explosion particle tests passed")
	quit()
