extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")

func _initialize() -> void:
	assert(MainScript.get_kid_target(0) == 7)
	assert(MainScript.get_kid_target(3) == 6)
	assert(MainScript.get_kid_target(15) == 2)
	assert(MainScript.get_patrol_quota(2499) == 0)
	assert(MainScript.get_patrol_quota(2500) == 1)
	assert(MainScript.get_patrol_quota(5000) == 2)
	assert(MainScript.get_patrol_quota(20000) == 3)
	assert(MainScript.get_patrol_target(1499) == 6)
	assert(MainScript.get_patrol_target(1500) == 24)
	assert(MainScript.get_patrol_target(2500) == 48)
	assert(MainScript.get_patrol_target(20000) == 144)
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.started == false)
	assert(scene.player.active == false)
	assert(scene.city.buildings.size() == 192)
	assert(scene.player.position == Vector2(2560, 1920))
	assert(scene.police.is_empty())
	scene._start_game()
	assert(scene.police.size() == 6)
	assert(scene.kids.size() == 6)
	for officer in scene.police:
		assert(officer.is_patrol)
	for kid in scene.kids:
		assert(kid.kind == "kid")
		assert(kid.health == 1)
		assert(kid.monster_variant >= 0 and kid.monster_variant < 4)
		var building_rect: Rect2 = kid.visit_building["rect"]
		var exit_position := KidScript.building_exit(kid.visit_building)
		assert(exit_position.distance_to(scene.player.position) > 90.0)
		assert(exit_position.distance_to(scene.player.position) < 420.0)
		assert(kid.house_wait >= 2.0 and kid.house_wait <= 5.0)
		assert(not kid.home_building["shop"])
		kid.position = Vector2(100, 100)
	var visiting_kid = scene.kids[0]
	var previous_visit = visiting_kid.visit_building
	visiting_kid.house_wait = 0.001
	visiting_kid._physics_process(0.01)
	assert(not visiting_kid.waiting_at_house)
	assert(visiting_kid.visit_building != previous_visit)
	visiting_kid.position = Vector2(640, 100)
	visiting_kid.visit_position = Vector2(640, 180)
	visiting_kid._physics_process(0.1)
	assert(visiting_kid.position.y > 100)
	var target = scene.police[0]
	for index in scene.police.size():
		scene.police[index].position = Vector2(120 + index * 50, 120)
	target.position = scene.player.position + Vector2(0, 30)
	scene._attack_with_fists()
	assert(scene.alerted)
	assert(target.health == 2)
	assert(scene.score == 0)
	visiting_kid._physics_process(0.01)
	assert(visiting_kid.going_home)
	scene.player.attack_cooldown = 0.0
	target.health = 1
	scene._attack_with_fists()
	assert(scene.score == 250)
	assert(scene.police.size() == 5)
	scene._update_city_patrols(2.0)
	assert(scene.police.size() == 6)
	assert(scene.police.back().is_patrol)
	var child_target = scene.kids[0]
	child_target.position = scene.player.position + Vector2(0, 25)
	scene.player.attack_cooldown = 0.0
	scene._attack_with_fists()
	assert(scene.score == 300)
	assert(not scene.kids.has(child_target))
	var kids_before_replenishment: int = scene.kids.size()
	scene._spawn_kid()
	assert(scene.kids.size() == kids_before_replenishment + 1)
	scene.player.health = 1
	assert(scene.player.take_hit(1))
	scene.on_player_hit()
	assert(scene.over)
	assert(not scene.started)
	assert(scene.overlay.visible)
	scene._on_action_pressed()
	assert(scene.started and not scene.over)
	assert(scene.player.health == 5)
	assert(scene.score == 0)
	assert(scene.police.size() == 6)
	assert(scene.kids.size() == 6)
	print("Godot desktop scene tests passed")
	quit()
