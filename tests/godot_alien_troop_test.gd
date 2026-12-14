extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.player.position = scene.city.MAP_SIZE / 2.0
	var ufo = PoliceScript.new()
	ufo.city_world = scene.city
	ufo.player = scene.player
	ufo.game = scene
	ufo.configure_rank("ufo")
	ufo.position = scene.player.position + Vector2.LEFT * 300.0
	scene.add_child(ufo)
	scene.police.append(ufo)
	ufo.health = 1
	scene.next_reinforcement_score = 100000
	scene._apply_attack_damage(ufo, 1)
	var troops: Array = scene.police.filter(func(actor: Node2D) -> bool: return actor.rank_id == "alienTroop")
	assert(troops.size() == 3)
	for troop in troops:
		assert(troop.kind == "alien")
		assert(troop.rank_label == "Tropa alienígena")
		assert(troop.health == 6)
		assert(troop.movement_speed == 70.0)
		assert(troop.score_value == 500)
		assert(troop.weapon_index == -1)
		assert(troop.shot_speed == 243.0)
		assert(is_equal_approx(troop.spawn_protection, 1.0))
		assert(is_equal_approx(troop.fire_cooldown, 1.0))
		assert(is_equal_approx(troop.position.distance_to(ufo.position), 38.0))
	var troop = troops[0]
	troop.position = scene.player.position + Vector2.RIGHT * 220.0
	troop.alerted = true
	troop.pursuing = true
	troop.fire_cooldown = 0.01
	troop._physics_process(0.02)
	assert(troop.position.distance_to(scene.player.position) < 220.0)
	assert(scene.alien_projectiles.size() == 1)
	troop.position = scene.player.position + Vector2.RIGHT * 40.0
	troop.fire_cooldown = 0.01
	troop._physics_process(0.02)
	assert(scene.alien_projectiles.size() == 2)
	assert(scene.player.health == 5)
	troop.position = scene.player.position + Vector2.RIGHT * 220.0
	var bolt = scene.alien_projectiles[0]
	assert(bolt.damage == 1)
	assert(bolt.turn_rate == 2.4)
	assert(bolt.speed == 243.0)
	assert(is_equal_approx(bolt.remaining_time, 3.0))
	var original_angle: float = bolt.velocity.angle()
	scene.player.position += Vector2(0, -100.0)
	bolt._physics_process(0.1)
	var turn_delta := absf(angle_difference(original_angle, bolt.velocity.angle()))
	assert(turn_delta > 0.01 and turn_delta <= bolt.turn_rate * 0.1 + 0.001)
	assert(absf(bolt.velocity.length() - bolt.speed) < 0.001)
	bolt.remaining_time = 0.01
	bolt._physics_process(0.02)
	for remaining_bolt in scene.alien_projectiles.duplicate():
		remaining_bolt.remaining_time = 0.01
		remaining_bolt._physics_process(0.02)
	assert(scene.alien_projectiles.is_empty())
	assert(not troop.take_damage(6))
	assert(troop.health == 6)
	troop._physics_process(1.0)
	assert(is_zero_approx(troop.spawn_protection))
	scene.next_reinforcement_score = 100000
	scene._apply_attack_damage(troop, 6)
	assert(not scene.police.has(troop))
	assert(scene.score == 20500)
	scene.free()
	print("Godot alien troop tests passed")
	quit()
