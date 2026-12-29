extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	# La reserva de curaciones y los explosivos deben perder prioridad al acumular recursos.
	assert(MainScript.MAX_STORED_HEALS == 3)
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(0, 0), 0.10))
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(9, 0), 0.25))
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(0, 1), 0.06666667))
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(0, 2), 0.033333335))
	assert(is_equal_approx(MainScript.get_medkit_drop_chance(0, 3), 0.0))
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(0), 0.10))
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(9), 0.235))
	assert(is_equal_approx(MainScript.get_ammo_drop_weight(2), 1.0))
	assert(is_equal_approx(MainScript.get_ammo_drop_weight(4), 0.25))
	assert(is_equal_approx(MainScript.get_ammo_drop_weight(5), 0.25))
	# La probabilidad base no cambia; cada arma que no cae suma una bonificación hasta garantizar el drop.
	assert(is_equal_approx(MainScript.weapon_drop_chance(0, 0), 0.28))
	assert(is_equal_approx(MainScript.weapon_drop_chance(2, 0), 0.35))
	assert(is_equal_approx(MainScript.weapon_drop_chance(9, 0), 0.52))
	assert(MainScript.weapon_drop_chance(0, 1) > MainScript.weapon_drop_chance(0, 0))
	assert(MainScript.weapon_drop_chance(0, 3) > MainScript.weapon_drop_chance(0, 2))
	assert(is_equal_approx(MainScript.weapon_drop_chance(0, MainScript.WEAPON_DROP_GUARANTEE_MISSES), 1.0))
	assert(MainScript.weapon_drop_chance(9, 100) == 1.0)
	assert(MainScript.WEAPON_DROP_GUARANTEE_MISSES <= 8, "Una racha sin armas no debe pasar de ocho policías")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	scene.player.heals = MainScript.MAX_STORED_HEALS
	scene._spawn_medkit_pickup(scene.player.position)
	var capped_medkit: Node2D = scene.pickups.back()
	scene.collect_medkit(capped_medkit)
	assert(scene.player.heals == MainScript.MAX_STORED_HEALS, "La reserva de curaciones no debe superar el límite")
	assert(scene.pickups.has(capped_medkit), "El botiquín excedente debe quedarse disponible en el suelo")
	scene.player.heals -= 1
	scene.collect_medkit(capped_medkit)
	assert(scene.player.heals == MainScript.MAX_STORED_HEALS)
	assert(not scene.pickups.has(capped_medkit), "El botiquín debe poder recogerse cuando haya espacio")
	scene.next_reinforcement_score = 100000
	assert(scene.weapon_drop_misses == 0)
	# Un policía que no suelta arma suma una falla.
	var miss_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if probe.randf() >= 0.28 and probe.randf() >= 0.32:
			miss_seed = seed
			break
	assert(miss_seed >= 0)
	scene.rng.seed = miss_seed
	var officer := _spawn_officer(scene)
	scene._apply_attack_damage(officer, 1)
	assert(scene.weapon_drop_misses == 1)
	assert(not scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "weapon"))
	# Tras una racha larga, el siguiente policía siempre suelta su arma y la cuenta se reinicia.
	for seed in 20:
		for pickup in scene.pickups:
			pickup.queue_free()
		scene.pickups.clear()
		scene.rng.seed = seed
		scene.weapon_drop_misses = MainScript.WEAPON_DROP_GUARANTEE_MISSES
		scene._apply_attack_damage(_spawn_officer(scene), 1)
		assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "weapon" and pickup.weapon_index == 2), "El policía debe soltar la pistola tras una racha sin armas (semilla %d)" % seed)
		assert(scene.weapon_drop_misses == 0)
	# La bonificación solo rige mientras el jugador no tiene ningún arma de fuego.
	for pickup in scene.pickups:
		pickup.queue_free()
	scene.pickups.clear()
	assert(not scene.player_has_firearm())
	scene.weapon_drop_misses = 3
	assert(scene.weapon_drop_pity() == 3)
	for index in range(2, 9):
		scene.player.owns_weapons.fill(false)
		scene.player.owns_weapons[0] = true
		scene.player.owns_weapons[index] = true
		assert(scene.player_has_firearm(), "Cualquier arma de fuego (índice %d) desactiva la bonificación" % index)
		assert(scene.weapon_drop_pity() == 0)
	scene.player.owns_weapons.fill(false)
	scene.player.owns_weapons[0] = true
	scene.player.owns_weapons[1] = true
	assert(not scene.player_has_firearm(), "La navaja no cuenta como arma de fuego")
	scene.player.owns_weapons[2] = true
	scene.weapon_drop_misses = MainScript.WEAPON_DROP_GUARANTEE_MISSES
	scene.rng.seed = miss_seed
	scene._apply_attack_damage(_spawn_officer(scene), 1)
	assert(not scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "weapon"), "Con un arma de fuego no hay drop garantizado")
	assert(scene.weapon_drop_misses == 0, "Con un arma de fuego la racha no se acumula")
	scene.player.owns_weapons[2] = false
	# Los enemigos sin arma propia no cuentan para la racha.
	scene.weapon_drop_misses = 2
	var troop = PoliceScript.new()
	troop.city_world = scene.city
	troop.player = scene.player
	troop.game = scene
	troop.configure_rank("alienTroop")
	assert(troop.weapon_index == -1)
	troop.health = 1
	scene.add_child(troop)
	scene.police.append(troop)
	scene._apply_attack_damage(troop, 1)
	assert(scene.weapon_drop_misses == 2)
	# Sin armas elegibles, un drop de munición pasa a ser un arma con su carga inicial.
	for pickup in scene.pickups:
		pickup.queue_free()
	scene.pickups.clear()
	scene.player.owns_weapons.fill(false)
	scene.player.owns_weapons[0] = true
	scene.player.owns_weapons[7] = true
	var ammo_drop_seed := -1
	for seed in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = seed
		if probe.randf() >= MainScript.weapon_drop_chance(0, 0) and probe.randf() < 0.32:
			ammo_drop_seed = seed
			break
	assert(ammo_drop_seed >= 0)
	scene.rng.seed = ammo_drop_seed
	scene._apply_attack_damage(_spawn_officer(scene), 1)
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "weapon" and pickup.weapon_index == 2 and pickup.amount == 8), "Sin armas de munición elegibles, el Policía debe dejar una pistola con sus balas iniciales")
	assert(not scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type == "ammo"), "No debe dejar munición para un arma que aún no se posee")
	# Una partida nueva reinicia la racha.
	scene._reset_run()
	assert(scene.weapon_drop_misses == 0)
	scene.free()
	print("Godot weapon drop tests passed")
	quit()

func _spawn_officer(scene) -> Node2D:
	var officer = PoliceScript.new()
	officer.city_world = scene.city
	officer.player = scene.player
	officer.game = scene
	officer.configure_rank("officer")
	officer.health = 1
	scene.add_child(officer)
	scene.police.append(officer)
	return officer
