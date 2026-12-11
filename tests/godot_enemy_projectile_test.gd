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
	scene.free()
	print("Godot enemy projectile tests passed")
	quit()
