extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const EnemyProjectileScript := preload("res://scripts/enemy_projectile.gd")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var officer = scene.police[0]
	officer.position = Vector2(600, 200)
	officer.block_origin = Vector2.ZERO
	officer.patrol_target = officer.position
	officer.alerted = true
	officer.pursuing = true
	officer.fire_cooldown = 0.0
	scene.player.position = Vector2(800, 200)
	officer._physics_process(0.01)
	assert(scene.enemy_projectiles.size() == 1)
	var shot = scene.enemy_projectiles[0]
	assert(is_equal_approx(shot.velocity.length(), 255.0))
	assert(shot.damage == 1)
	assert(officer.fire_cooldown > 1.45 and officer.fire_cooldown <= 1.70)
	officer._physics_process(0.1)
	assert(scene.enemy_projectiles.size() == 1)
	var health_before: int = scene.player.health
	shot.position = scene.player.position - Vector2(40, 0)
	shot.velocity = Vector2.RIGHT * 255.0
	shot._physics_process(0.2)
	assert(scene.player.health == health_before - 1)
	assert(scene.enemy_projectiles.is_empty())
	var kid = scene.kids[0]
	kid.global_position = Vector2(700.0, 200.0)
	officer.position = Vector2(600.0, 200.0)
	var other_officer = scene.police[1]
	other_officer.global_position = Vector2(650.0, 200.0)
	var other_health: int = other_officer.health
	var kid_shot = EnemyProjectileScript.new()
	kid_shot.configure(scene, Vector2.RIGHT * 100.0, 1, -1.0, false, false, 0.0, true, officer)
	kid_shot.global_position = Vector2(600.0, 200.0)
	scene.add_child(kid_shot)
	scene.enemy_projectiles.append(kid_shot)
	scene.resolve_enemy_projectile(kid_shot, Vector2(600.0, 200.0), Vector2(710.0, 200.0))
	assert(kid.health <= 0)
	assert(other_officer.health == other_health)
	assert(not scene.enemy_projectiles.has(kid_shot))
	assert(scene.pooled_enemy_projectiles.size() == 2)
	assert(not shot.is_visible())
	assert(not shot.is_physics_processing())
	scene.spawn_enemy_projectile(Vector2(900, 300), Vector2.DOWN, 390.0, 3, 150.0, true, true, 0.0, false)
	assert(scene.enemy_projectiles.size() == 1)
	assert(scene.pooled_enemy_projectiles.size() == 1)
	assert(scene.enemy_projectiles[0].global_position == Vector2(900, 300))
	assert(scene.enemy_projectiles[0].velocity == Vector2.DOWN * 390.0)
	assert(scene.enemy_projectiles[0].damage == 3)
	assert(scene.enemy_projectiles[0].max_range == 150.0)
	assert(scene.enemy_projectiles[0].distance_travelled == 0.0)
	assert(scene.enemy_projectiles[0].pellet)
	assert(scene.enemy_projectiles[0].machine)
	assert(not scene.enemy_projectiles[0].rocket)
	assert(scene.enemy_projectiles[0].explosion_radius == 0.0)
	assert(not scene.enemy_projectiles[0].collides_with_buildings)
	assert(scene.enemy_projectiles[0].is_visible())
	assert(scene.enemy_projectiles[0].is_physics_processing())
	scene.remove_enemy_projectile(scene.enemy_projectiles[0])
	var bounds: Rect2 = CityScript.building_collision_rect(scene.city.buildings[0]["rect"])
	var wall_start := Vector2(bounds.position.x - 12.0, bounds.get_center().y)
	var wall_finish := Vector2(bounds.end.x + 12.0, bounds.get_center().y)
	var wall_shot = EnemyProjectileScript.new()
	wall_shot.configure(scene, Vector2.RIGHT * 255.0, 1)
	wall_shot.position = wall_start
	scene.add_child(wall_shot)
	scene.enemy_projectiles.append(wall_shot)
	scene.resolve_enemy_projectile(wall_shot, wall_start, wall_finish)
	assert(scene.enemy_projectiles.is_empty())
	var enemy_rocket := EnemyProjectileScript.new()
	enemy_rocket.configure(scene, Vector2.RIGHT * 500.0, 2, 100.0, false, false, 58.0, false)
	enemy_rocket.position = Vector2(200.0, 350.0)
	scene.add_child(enemy_rocket)
	scene.enemy_projectiles.append(enemy_rocket)
	enemy_rocket._physics_process(0.25)
	assert(scene.enemy_projectiles.has(enemy_rocket), "El cohete enemigo debe seguir activo después de su alcance configurado")
	var enemy_explosions_before: int = scene.explosions.size()
	enemy_rocket.position = Vector2(CityScript.MAP_SIZE.x - 4.0, 350.0)
	enemy_rocket._physics_process(0.1)
	assert(not scene.enemy_projectiles.has(enemy_rocket), "El cohete enemigo debe detonar al impactar con el borde del mapa")
	assert(scene.explosions.size() == enemy_explosions_before + 1)
	assert(is_equal_approx(scene.explosions.back().global_position.x, CityScript.MAP_SIZE.x))
	scene.free()
	print("Godot enemy projectile tests passed")
	quit()
