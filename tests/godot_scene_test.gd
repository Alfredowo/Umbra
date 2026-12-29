extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const PoliceScript := preload("res://scripts/police.gd")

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
	assert(scene.lamp_posts.size() == scene.city.lamps.size())
	assert(scene.lamp_posts.size() == 192)
	assert(scene.world_brightness.color == Color(1.2, 1.2, 1.2, 1.0))
	assert(PoliceScript.actor_sprite_size("officer", "officer") == Vector2(36, 44))
	assert(PoliceScript.actor_sprite_size("alien", "alienTroop") == Vector2(42, 47))
	assert(KidScript.visual_sprite_size(false) == Vector2(43, 47))
	assert(KidScript.visual_sprite_size(true) == Vector2(36, 44))
	assert(scene.player.position == Vector2(2560, 1920))
	assert(scene.police.is_empty())
	scene._start_game()
	assert(scene.aim_cursor.visible)
	assert(scene.police.size() == 6)
	assert(scene.kids.size() >= 48)
	for officer in scene.police:
		assert(officer.is_patrol)
	for kid in scene.kids:
		assert(kid.kind == "kid")
		assert(kid.health == 1)
		assert(kid.monster_variant >= 0 and kid.monster_variant < 4)
		var building_rect: Rect2 = kid.visit_building["rect"]
		var exit_position := KidScript.building_exit(kid.visit_building)
		assert(kid.position == kid.visit_position)
		assert(kid.position.distance_to(exit_position) <= 100.0)
		assert(not scene.city.is_position_blocked(kid.position), "Kid stopped against a house wall")
		assert(kid.house_wait >= 2.0 and kid.house_wait <= 5.0)
		assert(not kid.home_building["shop"])
	var visiting_kid = scene.kids[0]
	var group_members: Array = visiting_kid.group_state["members"]
	var previous_visit: Dictionary = visiting_kid.group_state["visit_building"]
	for member in group_members:
		member.global_position = member.visit_position
	for member in group_members:
		member._advance_group_routine(0.01)
	assert(visiting_kid.group_state["phase"] == "waiting")
	visiting_kid.group_state["wait_remaining"] = 0.0
	group_members[0]._advance_group_routine(0.01)
	assert(visiting_kid.group_state["visit_building"] != previous_visit)
	for member in group_members:
		assert(member.visit_building == visiting_kid.group_state["visit_building"])
	visiting_kid.group_state = {}
	visiting_kid.waiting_at_house = false
	visiting_kid.position = Vector2(640, 100)
	visiting_kid.visit_position = Vector2(640, 180)
	visiting_kid._physics_process(0.1)
	assert(visiting_kid.position.y > 100)
	var target = scene.police[0]
	for index in scene.police.size():
		scene.police[index].position = Vector2(120 + index * 50, 120)
	target.position = scene.player.position + Vector2(0, 30)
	visiting_kid.position = scene.player.position + Vector2(60, 0)
	scene._attack_with_fists()
	assert(scene.alerted)
	assert(target.health == 2)
	assert(target.attack_push_velocity.length() > 0.0, "A foot enemy should be pushed by an attack")
	assert(scene.score == 0)
	visiting_kid._physics_process(0.01)
	assert(visiting_kid.going_home and not visiting_kid.retreating_from_player, "El combate contra otros enemigos hace que los niños regresen a casa sin huir del jugador")
	scene.player.attack_cooldown = 0.0
	target.health = 1
	scene._attack_with_fists()
	assert(scene.score == 250)
	assert(scene.police.size() == 5)
	scene._update_city_patrols(2.0)
	assert(scene.police.size() == 6)
	assert(scene.police.back().is_patrol)
	var child_target = scene.kids[0]
	var fleeing_peer = scene.kids[1]
	child_target.position = scene.player.position + Vector2(0, 25)
	fleeing_peer.position = scene.player.position + Vector2(45, 0)
	child_target.fleeing_home = false
	child_target.going_home = false
	child_target.retreating_from_player = false
	scene.player.attack_cooldown = 0.0
	scene._attack_with_fists()
	assert(not child_target.fleeing_home, "Un niño derrotado no inicia la huida")
	assert(child_target.health == 0)
	assert(fleeing_peer.fleeing_home)
	assert(scene.score == 300)
	assert(not scene.kids.has(child_target))
	assert(child_target.attack_death_push_timer > 0.0, "A defeated pedestrian should remain briefly visible while being pushed")
	var death_push_start: Vector2 = child_target.global_position
	child_target._physics_process(0.08)
	assert(child_target.global_position.distance_to(death_push_start) > 5.0, "A defeated pedestrian should visibly slide from the hit")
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
	assert(scene.kids.size() >= 48)
	print("Godot desktop scene tests passed")
	quit()
