extends SceneTree

const KidScript := preload("res://scripts/trick_or_treater.gd")
const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	for existing in scene.kids.duplicate():
		scene.kids.erase(existing)
		existing.queue_free()
	for officer in scene.police.duplicate():
		scene.police.erase(officer)
		officer.queue_free()
	await process_frame
	scene.actor_simulation_view = Rect2()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var buildings: Array[Dictionary] = scene.city.buildings
	var occupied_house: Dictionary = buildings[10]
	var home: Dictionary = KidScript.choose_home_building(buildings, occupied_house, rng)
	# La elección de la siguiente casa respeta la lista de casas excluidas.
	var all_neighbors: Array = []
	for building in buildings:
		if building != occupied_house and KidScript.building_exit(building).distance_to(KidScript.building_exit(occupied_house)) <= 1280.0:
			all_neighbors.append(building)
	for seed in 40:
		rng.seed = seed
		var excluded: Array = all_neighbors.slice(0, 20)
		var chosen := KidScript.choose_next_building(buildings, occupied_house, {}, rng, excluded)
		assert(not excluded.has(chosen), "No se debe elegir una casa excluida")
	# Si todas las casas cercanas están ocupadas, la selección puede buscar más lejos.
	assert(KidScript.choose_next_building(buildings, occupied_house, {}, rng, all_neighbors) == occupied_house)
	# Escenario 1: un niño ya espera en la casa; un grupo que llega sigue caminando hacia otra libre.
	var occupant = _make_kid(scene, occupied_house, home, rng, 0)
	occupant.position = occupant.visit_position
	occupant.waiting_at_house = true
	occupant.house_wait = 100.0
	var group_state := {"visit_building": occupied_house, "previous_building": {}, "members": [], "phase": "walking"}
	var leader = _make_kid(scene, occupied_house, home, rng, 1, group_state, 0, 2, true)
	var follower = _make_kid(scene, occupied_house, home, rng, 2, group_state, 1, 2, false)
	var door: Vector2 = occupant.visit_position
	leader.position = door + Vector2(0.0, 110.0)
	follower.position = door + Vector2(30.0, 110.0)
	leader.waiting_at_house = false
	follower.waiting_at_house = false
	for _tick in 4:
		leader._physics_process(0.05)
		follower._physics_process(0.05)
	var new_house: Dictionary = group_state["visit_building"]
	assert(new_house != occupied_house, "El grupo debe buscar otra casa si la suya está ocupada")
	assert(leader.visit_building == new_house and follower.visit_building == new_house, "Todo el grupo cambia de destino")
	assert(leader.previous_building == occupied_house)
	assert(not leader.waiting_at_house and not follower.waiting_at_house, "Siguen caminando, no esperan")
	assert(leader.visit_position.distance_to(KidScript.building_exit(new_house)) < 120.0)
	assert(occupant.waiting_at_house and occupant.visit_building == occupied_house, "El ocupante no se mueve de su casa")
	# Un niño solo también lo hace.
	var solo = _make_kid(scene, occupied_house, home, rng, 3)
	solo.position = door + Vector2(-60.0, 100.0)
	solo.waiting_at_house = false
	for _tick in 4:
		solo._physics_process(0.05)
	assert(solo.visit_building != occupied_house, "Un niño solo evita la casa ocupada")
	# Escenario 2: si no hay casa libre cerca, sigue hacia una casa libre más lejana.
	var stubborn = _make_kid(scene, occupied_house, home, rng, 0)
	stubborn.position = door + Vector2(-70.0, 100.0)
	stubborn.waiting_at_house = false
	var all_occupied: Array = all_neighbors.duplicate()
	var blockers: Array = []
	for house in all_occupied:
		var blocker = _make_kid(scene, house, home, rng, 1)
		blocker.position = KidScript.building_exit(house)
		blocker.waiting_at_house = true
		blocker.house_wait = 100.0
		blockers.append(blocker)
	for _tick in 10:
		stubborn._physics_process(0.05)
	assert(stubborn.visit_building != occupied_house and not all_occupied.has(stubborn.visit_building), "Si las cercanas están ocupadas debe seguir a una casa libre más lejana")
	assert(not stubborn.waiting_at_house, "No debe quedarse esperando en una casa ocupada")
	for blocker in blockers:
		scene.kids.erase(blocker)
		blocker.queue_free()
	scene.kids.erase(stubborn)
	stubborn.queue_free()
	# Un spawn nuevo no puede reutilizar una puerta donde ya espera otro niño.
	assert(not MainScript.can_spawn_kid_at_building(occupied_house, [occupant]), "La puerta ocupada debe excluirse del spawn")
	var empty_kid_door: Dictionary = buildings[20]
	assert(MainScript.can_spawn_kid_at_building(empty_kid_door, [occupant]), "Una puerta sin niños debe seguir disponible")
	# Si la puerta de su casa está ocupada por niños pidiendo dulces, estos despejan la entrada.
	var home_resident = _make_kid(scene, home, occupied_house, rng, 0)
	home_resident.position = home_resident.visit_position
	home_resident.waiting_at_house = true
	var returning_home = _make_kid(scene, empty_kid_door, home, rng, 1)
	returning_home.position = returning_home.home_position + Vector2(120.0, 0.0)
	var returning_home_id: int = returning_home.get_instance_id()
	returning_home.start_returning_home()
	var returning_home_present := true
	for _frame in 180:
		await physics_frame
		returning_home_present = scene.kids.any(func(kid: Node2D) -> bool: return is_instance_valid(kid) and kid.get_instance_id() == returning_home_id)
		if not returning_home_present:
			break
	assert(not home_resident.waiting_at_house and home_resident.visit_building != home, "Los niños que esperan en la puerta deben continuar a otra casa")
	assert(not returning_home_present, "El niño que regresa debe poder llegar y retirarse aunque la puerta esté ocupada")
	for kid in [occupant, leader, follower, solo]:
		scene.kids.erase(kid)
		kid.queue_free()
	await process_frame
	scene.free()
	print("Godot kid occupied house tests passed")
	quit()

func _make_kid(scene, visit: Dictionary, home: Dictionary, rng: RandomNumberGenerator, variant: int, group_state: Dictionary = {}, member_index := 0, member_count := 1, leader := false) -> Node2D:
	var kid = KidScript.new()
	kid.configure(scene.city, scene, visit, home, Vector2.ZERO, variant, rng, group_state, member_index, member_count, leader)
	kid.emerging_timer = 0.0
	scene.add_child(kid)
	scene.kids.append(kid)
	return kid
