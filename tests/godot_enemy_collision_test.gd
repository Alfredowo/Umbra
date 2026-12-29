extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")
const CityWorld := preload("res://scripts/city_world.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")

class CollisionProbe extends "res://scripts/main.gd":
	var ordered_queries := 0

	func actors_in_bounds(bounds: Rect2) -> Array[Node2D]:
		ordered_queries += 1
		return super.actors_in_bounds(bounds)

func _initialize() -> void:
	var scene := MainScene.instantiate()
	scene.set_script(CollisionProbe)
	root.add_child(scene)
	await process_frame
	scene._start_game(true)
	var ground_origin := _find_clear_ground_position(scene)
	assert(ground_origin != Vector2.INF)

	var ground_a = _spawn_enemy(scene, "officer", ground_origin)
	var ground_b = _spawn_enemy(scene, "officer", ground_origin + Vector2(40.0, 0.0))
	var player_position := ground_origin + Vector2(100.0, 0.0)
	assert(not scene._player_position_is_blocked(player_position), "A player position outside ground enemy collision radii should stay free")
	ground_a.global_position = player_position + Vector2(18.0, 0.0)
	assert(scene._player_position_is_blocked(player_position), "The player should collide with a nearby ground enemy")
	assert(not scene._player_position_is_blocked(player_position, true), "A dash should pass through a ground enemy")
	ground_a.global_position = player_position + Vector2(19.0, 25.0)
	assert(scene._player_position_is_blocked(player_position), "Ground enemy collision should use square foot hitboxes")
	ground_a.global_position = player_position + Vector2(20.0, 0.0)
	assert(scene._player_position_is_blocked(player_position), "Touching square ground enemy footprints should count as a collision")
	ground_a.global_position = player_position + Vector2(18.0, 0.0)
	var mech = PoliceScript.new()
	mech.game = scene
	mech.city_world = scene.city
	mech.player = scene.player
	mech.configure_rank("mech")
	mech.position = player_position + Vector2(0.0, -62.0)
	mech.set_physics_process(false)
	scene.add_child(mech)
	scene.police.append(mech)
	ground_a.global_position = ground_origin
	assert(not scene._player_position_is_blocked(player_position), "Overlapping sprites must not collide while the player's feet remain outside the mech footprint")
	mech.global_position = player_position + Vector2(0.0, -43.0)
	assert(scene._player_position_is_blocked(player_position), "The player should collide when its feet touch the lower edge of the mech footprint")
	mech.global_position = player_position
	assert(not scene._player_position_is_blocked(mech.global_position + Vector2(0.0, 50.0)), "The player should move upward from the lower red position")
	assert(scene._player_position_is_blocked(mech.global_position + Vector2(0.0, 40.0)), "The player should stop in the higher green position")
	mech.queue_free()
	scene.police.erase(mech)
	ground_a.global_position = player_position + Vector2(18.0, 0.0)
	ground_a.health = 0
	assert(not scene._player_position_is_blocked(player_position), "Defeated enemies should not block the player")
	ground_a.health = ground_a.max_health
	ground_a.global_position = player_position + Vector2(18.0, 0.0)
	var original_player_position: Vector2 = scene.player.global_position
	scene.player.global_position = player_position
	assert(not scene._enemy_can_step(ground_b, ground_b.actor_radius, ground_b.global_position, player_position), "Ground enemies should not move into the player")
	ground_a.global_position = ground_origin
	var child := KidScript.new()
	child.city_world = scene.city
	child.game = scene
	child.position = player_position + Vector2(16.0, 0.0)
	child.set_physics_process(false)
	scene.add_child(child)
	child.set_physics_process(false)
	scene.kids.append(child)
	assert(scene._player_position_is_blocked(player_position), "The player should collide with a nearby child")
	assert(not scene._player_position_is_blocked(player_position, true), "A dash should pass through a child")
	child.global_position = player_position + Vector2(17.0, 0.0)
	assert(scene._player_position_is_blocked(player_position), "Touching a child's square footprint should count as a collision")
	child.global_position = player_position + Vector2(16.0, 0.0)
	assert(not scene._enemy_can_step(child, child.actor_radius, child.global_position + Vector2.RIGHT * 30.0, player_position), "Children should not move into the player")
	child.health = 0
	assert(not scene._player_position_is_blocked(player_position), "Defeated children should not block the player")
	child.queue_free()
	scene.kids.erase(child)
	scene.player.global_position = original_player_position
	var ordered_queries: int = scene.ordered_queries
	assert(scene.move_enemy_with_collision(ground_b, Vector2.RIGHT * 5.0).is_equal_approx(Vector2.RIGHT * 5.0))
	assert(scene.ordered_queries == ordered_queries, "An unobstructed movement should avoid sorted actor queries")
	var ground_position_before: Vector2 = ground_b.global_position
	ground_b._move_actor(Vector2.LEFT * 25.0)
	assert(ground_b.global_position != ground_position_before)
	assert(ground_a.global_position.distance_to(ground_b.global_position) >= ground_a.actor_radius + ground_b.actor_radius)
	ground_b.global_position = ground_a.global_position + Vector2.RIGHT * 20.0
	assert(scene.enemy_actors_are_crowded(ground_b))
	assert(scene.move_enemy_with_collision(ground_b, Vector2.LEFT * 5.0).is_equal_approx(Vector2.RIGHT * 5.0))

	var kid = KidScript.new()
	kid.city_world = scene.city
	kid.game = scene
	kid.position = ground_origin + Vector2(800.0, 0.0)
	kid.set_physics_process(false)
	scene.add_child(kid)
	scene.kids.append(kid)
	var specter = _spawn_enemy(scene, "specter", kid.global_position + Vector2(40.0, 0.0))
	assert(specter.intangible)
	assert(not scene.enemy_actors_are_crowded(specter))
	assert(not scene._enemy_position_is_blocked(specter, ground_origin))
	var specter_position_before: Vector2 = specter.global_position
	specter._move_actor(Vector2.LEFT * 80.0)
	assert(specter.global_position == specter_position_before + Vector2.LEFT * 80.0)

	var air_origin := Vector2(2200.0, 2200.0)
	var air_a = _spawn_enemy(scene, "helicopter", air_origin)
	var air_b = _spawn_enemy(scene, "ufo", air_origin + Vector2(50.0, 0.0))
	air_b.dashing = true
	air_b.dash_timer = 0.5
	air_b.dash_target_position = air_b.global_position + Vector2.RIGHT * 300.0
	air_b._process_ufo_movement(0.05, air_b.movement_speed * scene.get_enemy_difficulty_pressure())
	assert(air_a.global_position.distance_to(air_b.global_position) >= air_a.actor_radius + air_b.actor_radius)

	var cross_group_position := ground_origin + Vector2(1200.0, 0.0)
	var ground = _spawn_enemy(scene, "soldier", cross_group_position)
	var air = _spawn_enemy(scene, "helicopter", cross_group_position)
	assert(not scene.enemy_actors_are_crowded(ground))
	# Large movements still test the destination cell, including other air units.
	air.global_position = Vector2(2300, 2000)
	var distant_air = _spawn_enemy(scene, "helicopter", Vector2(2600, 2000))
	scene.move_enemy_with_collision(air, Vector2.RIGHT * 300.0)
	assert(air.global_position.distance_to(distant_air.global_position) >= air.actor_radius + distant_air.actor_radius)
	air.global_position = cross_group_position
	var cross_group_position_before: Vector2 = air.global_position
	air._move_actor(Vector2.RIGHT * 20.0)
	assert(air.global_position == cross_group_position_before + Vector2.RIGHT * 20.0)

	scene.free()
	print("Godot enemy collision tests passed")
	quit()

func _find_clear_ground_position(scene: Node) -> Vector2:
	for y in range(120, int(CityWorld.MAP_SIZE.y) - 120, 80):
		for x in range(120, int(CityWorld.MAP_SIZE.x) - 120, 80):
			var candidate := Vector2(x, y)
			if not scene.city.is_pedestrian_position_blocked(candidate, 80.0, 12.0):
				return candidate
	return Vector2.INF

func _spawn_enemy(scene: Node, rank_id: String, at_position: Vector2) -> Node2D:
	var enemy = PoliceScript.new()
	enemy.game = scene
	enemy.city_world = scene.city
	enemy.player = scene.player
	enemy.configure_rank(rank_id)
	enemy.position = at_position
	scene.add_child(enemy)
	scene.police.append(enemy)
	return enemy
