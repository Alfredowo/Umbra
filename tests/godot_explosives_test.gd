extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PickupScript := preload("res://scripts/weapon_pickup.gd")
const ProjectileScript := preload("res://scripts/player_projectile.gd")
const CityScript := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	for weapon_index in [4, 5]:
		var pickup = PickupScript.new()
		pickup.configure(scene, weapon_index, false, 0)
		pickup.position = scene.player.position
		scene.add_child(pickup)
		scene.pickups.append(pickup)
		pickup._process(0.01)
		assert(scene.player.owns_weapons[weapon_index])
	assert(scene.player.ammo[4] == 0)
	assert(scene.player.ammo[5] == 0)
	var ammo_pickup = PickupScript.new()
	ammo_pickup.configure(scene, 4, true, 3)
	ammo_pickup.position = scene.player.position
	scene.add_child(ammo_pickup)
	scene.pickups.append(ammo_pickup)
	ammo_pickup._process(0.01)
	assert(scene.player.ammo[4] == 3)
	var grenade_pickup = PickupScript.new()
	grenade_pickup.configure(scene, 5, true, 2)
	grenade_pickup.position = scene.player.position
	scene.add_child(grenade_pickup)
	scene.pickups.append(grenade_pickup)
	grenade_pickup._process(0.01)
	assert(scene.player.ammo[5] == 2)
	var select_key := InputEventKey.new()
	select_key.pressed = true
	select_key.keycode = KEY_5
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 4)
	assert(scene.player.current_weapon_name() == "BAZUCA · 3")
	scene.player.aim_direction = Vector2.RIGHT
	scene._attack_with_fists()
	assert(scene.player.ammo[4] == 2)
	assert(scene.projectiles.size() == 1)
	var rocket = scene.projectiles[0]
	assert(is_equal_approx(rocket.velocity.length(), 420.0))
	assert(rocket.damage == 10)
	assert(rocket.max_range == 520.0)
	assert(rocket.explosion_radius == 58.0)
	var target = scene.police[0]
	target.position = rocket.position + Vector2.RIGHT * 420.0
	target.health = 20
	var splash_target = scene.police[1]
	splash_target.position = rocket.position + Vector2.RIGHT * 449.0
	splash_target.health = 20
	rocket._physics_process(1.0)
	assert(target.health == 10)
	assert(splash_target.health == 15)
	assert(scene.projectiles.is_empty())
	assert(scene.explosions.size() == 1)
	assert(scene.pooled_player_projectiles.size() == 1)
	assert(scene.pooled_player_projectiles[0] == rocket)
	assert(is_equal_approx(scene.explosions[0].global_position.x, target.global_position.x))
	scene.player.attack_cooldown = 0.0
	select_key.keycode = KEY_6
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 5)
	assert(scene.player.current_weapon_name() == "GRANADAS · 2")
	scene.player.aim_direction = Vector2.RIGHT
	scene._attack_with_fists()
	assert(scene.player.ammo[5] == 1)
	assert(scene.projectiles.size() == 1)
	var grenade = scene.projectiles[0]
	assert(is_equal_approx(grenade.velocity.length(), 360.0))
	assert(grenade.damage == 8)
	assert(grenade.max_range == 300.0)
	assert(grenade.explosion_radius == 140.0)
	assert(grenade == rocket)
	assert(grenade.pellet == false)
	target.position = grenade.position + Vector2.RIGHT * 30.0
	target.health = 20
	splash_target.position = grenade.position + Vector2.RIGHT * 60.0
	splash_target.health = 20
	grenade._physics_process(0.1)
	assert(target.health == 12)
	assert(splash_target.health == 14)
	assert(scene.projectiles.is_empty())
	assert(scene.explosions.size() == 2)
	assert(scene.pooled_player_projectiles.size() == 1)
	var pooled_explosion = scene.explosions[0]
	pooled_explosion.life = 0.01
	pooled_explosion._process(0.02)
	assert(scene.explosions.size() == 1)
	assert(scene.pooled_explosion_effects.size() == 1)
	assert(not pooled_explosion.is_visible())
	assert(not pooled_explosion.is_processing())
	scene.spawn_explosion_effect(Vector2(321, 654), 42.0)
	assert(scene.explosions[1] == pooled_explosion)
	assert(is_equal_approx(scene.explosions[1].global_position.x, 321.0))
	assert(is_equal_approx(scene.explosions[1].global_position.y, 654.0))
	assert(scene.explosions[1].radius == 42.0)
	assert(is_equal_approx(scene.explosions[1].life, scene.explosions[1].duration))
	assert(scene.explosions[1].is_visible())
	assert(scene.explosions[1].is_processing())
	var range_grenade = ProjectileScript.new()
	range_grenade.configure(scene, Vector2.RIGHT * 360.0, 8, 300.0, false, false, 140.0, false, "grenade")
	range_grenade.position = scene.player.position + Vector2.RIGHT * 1000.0
	scene.add_child(range_grenade)
	scene.projectiles.append(range_grenade)
	range_grenade._physics_process(0.2)
	assert(scene.projectiles.has(range_grenade), "La granada no debe detonar solo porque pasó su mecha")
	assert(scene.explosions.size() == 2)
	range_grenade._physics_process(0.7)
	assert(scene.projectiles.has(range_grenade), "La granada debe seguir activa al agotar alcance sin impactar")
	assert(scene.explosions.size() == 2)
	var range_rocket = ProjectileScript.new()
	range_rocket.configure(scene, Vector2.RIGHT * 420.0, 9, 520.0, false, false, 58.0, false, "rocket")
	range_rocket.position = scene.player.position + Vector2.RIGHT * 1000.0
	scene.add_child(range_rocket)
	scene.projectiles.append(range_rocket)
	range_rocket._physics_process(2.0)
	assert(scene.projectiles.has(range_rocket), "La bazuca debe seguir activa al agotar alcance sin impactar")
	assert(scene.explosions.size() == 2, "La bazuca no debe explotar al agotar alcance sin impacto")
	var edge_rocket = ProjectileScript.new()
	edge_rocket.configure(scene, Vector2.RIGHT * 580.0, 9, -1.0, false, false, 58.0, false, "rocket")
	edge_rocket.position = Vector2(CityScript.MAP_SIZE.x - 4.0, scene.player.position.y)
	scene.add_child(edge_rocket)
	scene.projectiles.append(edge_rocket)
	edge_rocket._physics_process(0.1)
	assert(not scene.projectiles.has(edge_rocket), "La bazuca debe detonar al impactar con el borde del mapa")
	assert(scene.explosions.size() == 3, "El impacto con el borde debe crear una explosión")
	assert(is_equal_approx(scene.explosions.back().global_position.x, CityScript.MAP_SIZE.x))
	var reset_projectile = ProjectileScript.new()
	reset_projectile.configure(scene, Vector2.RIGHT * 100.0)
	scene.add_child(reset_projectile)
	scene.projectiles.append(reset_projectile)
	scene.spawn_enemy_projectile(Vector2(200, 300), Vector2.DOWN)
	var reset_enemy_projectile = scene.enemy_projectiles[0]
	scene.spawn_explosion_effect(Vector2(400, 500), 35.0)
	var reset_explosion = scene.explosions[2]
	scene._reset_run()
	assert(scene.projectiles.is_empty())
	assert(scene.enemy_projectiles.is_empty())
	assert(scene.explosions.is_empty())
	assert(scene.pooled_player_projectiles.has(reset_projectile))
	assert(scene.pooled_enemy_projectiles.has(reset_enemy_projectile))
	assert(scene.pooled_explosion_effects.has(reset_explosion))
	scene.free()
	print("Godot bazooka and grenade tests passed")
	quit()
