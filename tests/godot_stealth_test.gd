extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")
const WeaponPickup := preload("res://scripts/weapon_pickup.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.player.position = scene.city.MAP_SIZE / 2.0
	var dropper = PoliceScript.new()
	dropper.city_world = scene.city
	dropper.player = scene.player
	dropper.game = scene
	dropper.configure_rank("alienTroop")
	dropper.position = scene.player.position + Vector2.RIGHT * 80.0
	dropper.stealth_dropper = true
	dropper.spawn_protection = 0.0
	scene.add_child(dropper)
	scene.police.append(dropper)
	scene._apply_attack_damage(dropper, dropper.health)
	var stealth_pickups: Array = scene.pickups.filter(func(pickup: Node2D) -> bool: return pickup.pickup_type == "stealth")
	assert(stealth_pickups.size() == 1, "La tropa designada debe dejar el único objeto de invisibilidad")
	var stealth_pickup = stealth_pickups[0]
	assert(WeaponPickup.pickup_icon_index("stealth", 0, false) == -1, "El camuflaje debe usar un icono propio, no el de la jeringa")
	assert(WeaponPickup.stealth_icon_points(1.0).size() >= 6)
	stealth_pickup.position = scene.player.position
	stealth_pickup._process(0.01)
	assert(scene.player.stealth_charges == 1)
	scene._process(0.01)
	assert(scene.stealth_label.text == "× 1" and scene.stealth_item.visible, "El HUD muestra las cargas de camuflaje")
	assert(not scene.pickups.has(stealth_pickup))
	var stealth_key := InputEventKey.new()
	stealth_key.pressed = true
	stealth_key.keycode = KEY_F
	scene._unhandled_key_input(stealth_key)
	assert(scene.player.is_invisible())
	assert(scene.player.stealth_charges == 0)
	scene._process(0.01)
	assert(scene.stealth_duration_bar.visible and is_equal_approx(scene.stealth_duration_bar.value, scene.STEALTH_DURATION), "La barra indica la duración completa al activar el camuflaje")
	scene.player.stealth_timer = 3.5
	scene._process(0.01)
	assert(is_equal_approx(scene.stealth_duration_bar.value, 3.5), "La barra muestra el tiempo restante")
	assert(is_equal_approx(scene.player.stealth_bubble_radius(), 27.0), "La burbuja conserva el radio del escudo alienígena")
	var bubble_color: Color = scene.player.stealth_bubble_color()
	assert(is_equal_approx(bubble_color.r, bubble_color.g) and is_equal_approx(bubble_color.g, bubble_color.b), "El aro debe ser gris, sin tinte azul")
	scene._process(0.01)
	assert(not scene.stealth_item.visible, "El contador se oculta cuando no hay cargas disponibles")
	var specter = PoliceScript.new()
	specter.city_world = scene.city
	specter.player = scene.player
	specter.game = scene
	specter.configure_rank("specter")
	specter.emerging = 0.0
	specter.position = scene.player.position + Vector2.LEFT * 100.0
	scene.add_child(specter)
	specter._physics_process(0.01)
	assert(specter.moving and specter.blind_patrolling, "Los espectros siguen moviéndose, sin perseguir al jugador oculto")
	assert(specter.patrol_target != scene.player.global_position, "El espectro no debe usar al jugador como destino mientras está oculto")
	var guard = PoliceScript.new()
	guard.city_world = scene.city
	guard.player = scene.player
	guard.game = scene
	guard.configure_rank("alienTroop")
	guard.position = scene.player.position + Vector2.LEFT * 120.0
	guard.block_origin = guard.position.snapped(Vector2(640.0, 640.0))
	guard.patrol_target = Vector2.ZERO
	guard.alerted = true
	guard.pursuing = true
	guard.fire_cooldown = 0.0
	scene.add_child(guard)
	scene.police.append(guard)
	guard._physics_process(0.01)
	assert(scene.alien_projectiles.is_empty(), "Un enemigo no debe disparar al jugador mientras no lo detecta")
	assert(guard.moving and guard.blind_patrolling, "Sin verme, una tropa debe seguir moviéndose sin perseguirme")
	assert(guard.patrol_target.distance_to(guard.global_position) > 18.0, "La tropa debe tener un destino local de patrulla")
	assert(guard.patrol_target != scene.player.global_position, "La patrulla a ciegas no debe usar mi posición como destino")
	var noise_position: Vector2 = scene.player.position + Vector2(170.0, 90.0)
	scene._notify_player_attack(noise_position)
	assert(guard.last_attack_position == noise_position)
	guard.fire_cooldown = 0.0
	guard._physics_process(0.01)
	assert(scene.alien_projectiles.is_empty())
	assert(scene.enemy_projectiles.size() == 1, "La reacción debe ser un disparo hacia el ruido, sin seguimiento al jugador")
	var projectile = scene.enemy_projectiles[0]
	assert(projectile.velocity.normalized().is_equal_approx(guard.global_position.direction_to(noise_position)))
	scene.player.stealth_timer = 0.1
	scene.player._physics_process(0.2)
	assert(not scene.player.is_invisible())
	scene._process(0.01)
	assert(not scene.stealth_duration_bar.visible)
	scene.free()
	print("Godot stealth tests passed")
	quit()
