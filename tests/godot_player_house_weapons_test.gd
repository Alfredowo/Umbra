extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var house: Rect2 = scene.city.buildings[0]["rect"]
	var bounds := CityScript.building_collision_rect(house)
	var wall_start := Vector2(bounds.position.x - 12.0, bounds.get_center().y)
	var wall_finish := Vector2(bounds.end.x + 12.0, bounds.get_center().y)
	for weapon_index in [2, 3, 4, 5, 6]:
		scene.player.owns_weapons[weapon_index] = true
		scene.player.ammo[weapon_index] = 10
		scene.player.weapon_index = weapon_index
		scene.player.attack_cooldown = 0.0
		scene.player.global_position = wall_start - Vector2.RIGHT * 22.0
		scene.player.aim_direction = Vector2.RIGHT
		scene._attack_with_fists()
		assert(not scene.projectiles.is_empty(), "Weapon %s should fire" % weapon_index)
		assert(scene.projectiles.all(func(shot: Node2D) -> bool: return shot.collides_with_buildings), "Weapon %s should collide with houses" % weapon_index)
		var explosions_before: int = scene.explosions.size()
		for shot in scene.projectiles.duplicate():
			scene.resolve_projectile(shot, wall_start, wall_finish)
		assert(scene.projectiles.is_empty(), "Weapon %s should stop at the house" % weapon_index)
		assert(scene.explosions.size() == explosions_before + (1 if weapon_index in [4, 5] else 0), "Explosive weapon %s should detonate at the house" % weapon_index)
	scene.free()
	print("Godot player house weapon tests passed")
	quit()
