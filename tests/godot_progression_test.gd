extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	assert(MainScript.initial_kid_group_count(0.0) == 2)
	assert(MainScript.initial_kid_group_count(0.5) == 3)
	assert(MainScript.initial_kid_group_count(0.85) == 4)
	assert(MainScript.initial_kid_group_size(0.0) == 1)
	assert(MainScript.initial_kid_group_size(0.03) == 2)
	assert(MainScript.initial_kid_group_size(0.45) == 3)
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(0), 0.10))
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(2), 0.13))
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(9), 0.235))
	assert(not MainScript.get_ammo_drop_weapon_indexes("officer").has(8))
	assert(not MainScript.get_ammo_drop_weapon_indexes("helicopter").has(8))
	assert(MainScript.get_ammo_drop_weapon_indexes("exosuit").has(8))
	assert(MainScript.get_active_police_limit(0) == 6)
	assert(MainScript.get_active_police_limit(499) == 6)
	assert(MainScript.get_active_police_limit(500) == 7)
	assert(MainScript.get_active_police_limit(50000) == 60)
	assert(is_equal_approx(MainScript.enemy_difficulty_pressure(0.0, 0, false), 1.0))
	assert(is_equal_approx(MainScript.enemy_difficulty_pressure(120.0, 0, false), 1.0 + log(2.0) * 0.06))
	assert(is_equal_approx(MainScript.enemy_difficulty_pressure(0.0, 90000, false), 1.25))
	assert(is_equal_approx(MainScript.enemy_difficulty_pressure(120.0, 90000, true), 1.0))
	assert(MainScript.choose_reinforcement_rank(0, 0.99) == "officer")
	assert(MainScript.choose_reinforcement_rank(1500, 0.99) == "soldier")
	assert(MainScript.choose_reinforcement_rank(16000, 0.99) == "helicopter")
	assert(MainScript.choose_reinforcement_rank(70000, 0.99, true, true) == "specter")
	# El espectro pesa 0.4 (antes 0.2): con todos los rangos desbloqueados ocupa el último 4 % de la tirada en lugar del 2 %.
	assert(MainScript.choose_reinforcement_rank(70000, 0.97, true, true) == "specter")
	assert(MainScript.choose_reinforcement_rank(70000, 0.95, true, true) == "mech")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.alerted = true
	scene.score = 499
	assert(not scene._try_call_reinforcement())
	assert(scene.police.filter(func(actor: Node2D) -> bool: return not actor.is_patrol).is_empty())
	scene.score = 450
	var kid = KidScript.new()
	scene.add_child(kid)
	scene.kids.append(kid)
	scene._apply_attack_damage(kid, 1)
	assert(scene.score == 500)
	assert(scene.police.filter(func(actor: Node2D) -> bool: return not actor.is_patrol).size() == 1)
	assert(scene.next_reinforcement_score == 1000)
	assert(not scene._try_call_reinforcement())
	var camera: Camera2D = scene.player.get_node("Camera2D")
	var view_half_size: Vector2 = scene.get_viewport_rect().size / camera.zoom * 0.5
	var first_reinforcement = scene.police.filter(func(actor: Node2D) -> bool: return not actor.is_patrol)[0]
	var spawn_offset: Vector2 = (first_reinforcement.position - scene.player.position).abs()
	assert(spawn_offset.x >= view_half_size.x + 20.0 or spawn_offset.y >= view_half_size.y + 20.0)
	assert(spawn_offset.x >= view_half_size.x + first_reinforcement.actor_radius or spawn_offset.y >= view_half_size.y + first_reinforcement.actor_radius)
	scene.player.position = Vector2(80.0, 80.0)
	camera.reset_smoothing()
	await process_frame
	var boundary_spawn: Vector2 = scene._reinforcement_spawn_position(first_reinforcement, false)
	var camera_center: Vector2 = camera.get_screen_center_position()
	var boundary_half_size: Vector2 = scene.get_viewport_rect().size / camera.zoom * 0.5
	assert(boundary_spawn.x >= 0.0 and boundary_spawn.y >= 0.0)
	assert(absf(boundary_spawn.x - camera_center.x) >= boundary_half_size.x + first_reinforcement.actor_radius or absf(boundary_spawn.y - camera_center.y) >= boundary_half_size.y + first_reinforcement.actor_radius)
	for actor in scene.police.duplicate():
		if not actor.is_patrol:
			scene.police.erase(actor)
			actor.queue_free()
	scene.score = 16000
	scene.next_reinforcement_score = 16000
	assert(scene._try_call_reinforcement())
	assert(scene.police.any(func(actor: Node2D) -> bool: return actor.rank_id == "helicopter"))
	assert(scene.helicopter_spawn_count == 1)
	for actor in scene.police.duplicate():
		if actor.rank_id == "helicopter":
			scene.police.erase(actor)
			actor.queue_free()
	scene.score = 35000
	scene.next_reinforcement_score = 35000
	assert(scene._try_call_reinforcement())
	assert(scene.police.any(func(actor: Node2D) -> bool: return actor.rank_id == "mech"))
	assert(scene.mech_spawn_count == 1)
	for actor in scene.police.duplicate():
		if actor.rank_id == "mech":
			scene.police.erase(actor)
			actor.queue_free()
	scene.score = 50000
	scene.next_reinforcement_score = 50000
	assert(scene._try_call_reinforcement())
	assert(scene.police.any(func(actor: Node2D) -> bool: return actor.rank_id == "ufo"))
	assert(scene.ufo_spawn_count == 1)
	for actor in scene.police.duplicate():
		if actor.rank_id == "ufo":
			scene.police.erase(actor)
			actor.queue_free()
	scene.score = 70000
	scene.next_reinforcement_score = 70000
	assert(scene._try_call_reinforcement())
	assert(scene.police.any(func(actor: Node2D) -> bool: return actor.rank_id == "specter"))
	for actor in scene.police.duplicate():
		if not actor.is_patrol:
			scene.police.erase(actor)
			actor.queue_free()
	scene.score = 0
	for _index in 6:
		var active = PoliceScript.new()
		active.configure_rank("officer")
		scene.add_child(active)
		scene.police.append(active)
	assert(not scene._spawn_reinforcement())
	assert(scene.police.filter(func(actor: Node2D) -> bool: return not actor.is_patrol).size() == 6)
	scene.free()
	print("Godot progression tests passed")
	quit()
