extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const WaveScript := preload("res://scripts/ufo_wave.gd")
const ProjectileScript := preload("res://scripts/player_projectile.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	# El espectro se dibuja opaco, también mientras emerge.
	assert(is_equal_approx(PoliceScript.specter_alpha(0.0), 1.0))
	assert(is_equal_approx(PoliceScript.specter_alpha(0.5), 1.0))
	assert(is_equal_approx(PoliceScript.specter_alpha(1.0), 1.0))
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.helicopter_spawn_count = 1
	scene.mech_spawn_count = 1
	scene.score = 49999
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "specter").is_empty())
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").is_empty())
	scene.score = 50000
	scene.alerted = true
	scene.next_reinforcement_score = 50000
	assert(scene._try_call_reinforcement())
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "ufo").size() == 1)
	scene.score = 69999
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "specter").is_empty())
	scene.score = 70000
	scene.next_reinforcement_score = 70000
	assert(scene._try_call_reinforcement())
	var specters: Array = scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "specter")
	assert(specters.size() == 1)
	var specter = specters[0]
	assert(specter.kind == "specter")
	assert(specter.rank_label == "Espectro")
	assert(specter.health == 1)
	assert(specter.movement_speed == 34.0)
	assert(specter.score_value == 0)
	assert(specter.intangible)
	assert(is_equal_approx(specter.emerging, 0.9))
	assert(specter.vehicle_type == "")
	await process_frame
	var camera: Camera2D = scene.player.get_node("Camera2D")
	var world_view_size: Vector2 = scene.get_viewport_rect().size / camera.zoom
	assert(absf(specter.position.x - scene.player.position.x) <= world_view_size.x / 2.0)
	assert(absf(specter.position.y - scene.player.position.y) <= world_view_size.y / 2.0)
	var minimum_spawn_distance := minf(220.0, minf(world_view_size.x, world_view_size.y) * 0.3)
	assert(specter.position.distance_to(scene.player.position) >= minimum_spawn_distance)
	scene._update_world_population(0.0)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "specter").size() == 1)
	specter.position = scene.player.position + Vector2.RIGHT * 300.0
	specter._physics_process(0.91)
	assert(is_zero_approx(specter.emerging))
	assert(specter.position.distance_to(scene.player.position) < 300.0)
	specter.position = scene.player.position + Vector2.RIGHT * 30.0
	specter.contact_timer = 0.0
	scene.player.health = 5
	scene.player.invulnerability_timer = 0.0
	specter._physics_process(0.01)
	assert(scene.player.health == 5, "A specter should not damage beyond its sprite contact radius")
	specter.position = scene.player.position + Vector2.RIGHT * 19.0
	specter.contact_timer = 0.0
	specter._physics_process(0.01)
	assert(scene.player.health == 4)
	assert(is_equal_approx(specter.contact_timer, 1.1))
	specter._physics_process(0.2)
	assert(scene.player.health == 4)
	specter.position = scene.player.position + Vector2.RIGHT * 40.0
	var projectile = ProjectileScript.new()
	projectile.configure(scene, Vector2.RIGHT * 580.0, 2, -1.0, false, false, 0.0, 0.0, false)
	scene.add_child(projectile)
	scene.projectiles.append(projectile)
	scene.resolve_projectile(projectile, scene.player.position + Vector2.LEFT * 60.0, scene.player.position + Vector2.RIGHT * 60.0)
	assert(specter.health == 1)
	assert(scene.projectiles.has(projectile))
	scene.player.aim_direction = Vector2.RIGHT
	scene.player.attack_cooldown = 0.0
	assert(scene.player.start_melee_attack([specter]) == null)
	scene._apply_attack_damage(specter, 1)
	assert(specter.health == 1)
	for actor in scene.police.duplicate():
		if actor != specter:
			scene.police.erase(actor)
	scene.kids.clear()
	var wave = WaveScript.new()
	wave.configure(scene, "player", scene.player.position + Vector2.LEFT * 100.0, 3, 620.0)
	scene.add_child(wave)
	scene.enemy_waves.append(wave)
	wave._process(0.4)
	assert(specter.health == 0)
	assert(not scene.police.has(specter))
	assert(scene.score == 70000)
	assert(scene.kill_count == 1)
	scene.free()
	print("Godot specter tests passed")
	quit()
