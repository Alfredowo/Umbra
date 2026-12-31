extends SceneTree

const SpriteFit := preload("res://scripts/sprite_fit.gd")
const ActorVisuals := preload("res://scripts/actor_visuals.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var house := CityWorld.building_rect(0, 0, 0)
	assert(house == Rect2(220, 230, 136, 140))
	assert(CityWorld.roof_occlusion_rect(house) == house)
	var pedestrian_collision := CityWorld.pedestrian_building_collision_rect(house)
	assert(pedestrian_collision == Rect2(221, 250, 127, 112))
	assert(CityWorld.building_collision_rect(house).position.y == house.position.y + 24.0)
	# The roof begins covering sprites when their visible feet reach the roof edge.
	assert(not CityWorld.building_occludes_actor(221.0, 300.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(222.0, 300.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(240.0, 300.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(253.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(221.0, 300.0, 12.0, house, true))
	assert(CityWorld.building_occludes_actor(222.0, 300.0, 12.0, house, true))
	assert(CityWorld.building_occludes_actor(239.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(220.0, 300.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(225.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(255.0, 300.0, 12.0, house))
	assert(not CityWorld.building_occludes_actor(250.0, 207.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(250.0, 191.0, 32.0, house))
	assert(not CityWorld.building_occludes_actor(250.0, 400.0, 12.0, house))
	assert(CityWorld.building_occludes_actor(229.0, 300.0, 12.0, house, true))
	assert(CityWorld.building_occludes_actor(230.0, 300.0, 12.0, house, true))
	assert(CityWorld.building_occludes_actor(250.0, 300.0, 12.0, house, true))
	assert(not CityWorld.building_occludes_actor(251.0, 300.0, 12.0, house, true))

	var clipped := SpriteFit.clipped_fit(Rect2i(10, 20, 100, 50), Rect2(0, 0, 200, 100), Rect2(0, 0, 200, 40))
	assert(clipped["destination"] == Rect2(0, 0, 200, 40))
	assert(clipped["source"].is_equal_approx(Rect2(10, 20, 100, 20)))
	assert(SpriteFit.clipped_fit(Rect2i(0, 0, 10, 10), Rect2(0, 0, 10, 10), Rect2(50, 50, 10, 10)).is_empty())
	var depth_mech := PoliceScript.new()
	depth_mech.configure_rank("mech")
	var depth_exosuit := PoliceScript.new()
	depth_exosuit.configure_rank("exosuit")
	assert(is_equal_approx(CityWorld.actor_visual_foot_offset(depth_mech), CityWorld.actor_visual_foot_offset(depth_exosuit)), "The mech and exosuit should share the same visual depth anchor")
	depth_mech.free()
	depth_exosuit.free()

	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_test_room()
	var occluder_rect := CityWorld.building_rect(3, 2, 0)
	var collision := CityWorld.building_collision_rect(occluder_rect)
	var pedestrian_collision_rect := CityWorld.pedestrian_building_collision_rect(occluder_rect)
	var entry: Dictionary = scene.city.buildings_by_block[Vector2i(3, 2)][0]
	var occluder: Node2D = scene.city.roof_occluders[entry]
	assert(not occluder.visible)
	assert(occluder.z_index == CityWorld.roof_occluder_depth(occluder_rect) and not occluder.z_as_relative)
	# North of the house: the player stands behind the roof.
	scene.player.position = Vector2(occluder_rect.get_center().x, collision.position.y - CityWorld.actor_visual_foot_offset(scene.player) - 1.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible)
	assert(scene.player.z_index < occluder.z_index)
	# Further north, the player's sprite stays fully visible until its feet overlap the facade.
	scene.player.position.y = occluder_rect.position.y - CityWorld.actor_visual_foot_offset(scene.player) - 9.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	scene.player.position.y = occluder_rect.position.y - 12.0 + 10.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible)
	scene.player.position.y = occluder_rect.position.y + 100.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible and scene.player.z_index < occluder.z_index, "The player must stay behind the facade across the full roof depth")
	scene.player.position.y = occluder_rect.end.y + 20.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible, "The facade must stop covering the player after they leave the roof")
	# South of the house: the player is in front and nothing covers them.
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.end.y + 200.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	# Kids and police are treated like the player.
	scene.player.position = Vector2(100, 100)
	scene.spawn_test_enemies("officer", 1)
	var officer = scene.police[0]
	officer.global_position = Vector2(occluder_rect.get_center().x, pedestrian_collision_rect.position.y - CityWorld.PLAYER_FOOT_OFFSET - CityWorld.PLAYER_COLLISION_RADIUS)
	assert(not scene.city.is_pedestrian_position_blocked(officer.global_position))
	assert(scene.city.is_pedestrian_position_blocked(officer.global_position + Vector2(0, 0.1)))
	officer.global_position.y = pedestrian_collision_rect.position.y - CityWorld.actor_visual_foot_offset(officer) - 1.0
	var officer_sprite := ActorVisuals.pedestrian_sprite_rect(PoliceScript.actor_sprite_size("cop", "officer"))
	var roof_occlusion := CityWorld.roof_occlusion_rect(occluder_rect)
	assert(officer.global_position.y + officer_sprite.position.y < roof_occlusion.position.y, "Officer's head should remain visible above the house")
	assert(officer.global_position.y + officer_sprite.end.y <= roof_occlusion.end.y, "Officer's feet should remain behind the facade occlusion")
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible)
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.end.y + 12.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible and scene.player.z_index > occluder.z_index, "Actors south of a house must render in front even while another actor activates its facade")
	scene.spawn_test_enemies("mech", 1)
	var mech = scene.police.back()
	scene.player.position = Vector2(100.0, 400.0)
	for actor in scene.police:
		if actor != mech:
			actor.global_position = Vector2(100.0, 400.0)
	for kid in scene.kids:
		kid.global_position = Vector2(100.0, 400.0)
	mech.global_position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y - CityWorld.actor_visual_foot_offset(mech) + 4.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible, "Mechs behind houses must activate the same facade occlusion as pedestrians")
	assert(mech.z_index < occluder.z_index)
	mech.global_position.y = occluder_rect.position.y + 4.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible and mech.z_index < occluder.z_index, "The robot must stay behind the facade while crossing the roof")
	mech.global_position.y = occluder_rect.position.y + CityWorld.BUILDING_COLLISION_TOP_OFFSET + 1.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible and mech.z_index < occluder.z_index, "The robot must stay behind the facade throughout the roof interior")
	for enemy_id in ["soldier", "patrol", "van", "tank", "exosuit"]:
		assert(scene.spawn_test_enemies(enemy_id, 1) == 1)
		var ground_actor = scene.police.back()
		ground_actor.global_position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y - CityWorld.actor_visual_foot_offset(ground_actor) + 4.0)
		scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
		assert(occluder.visible and ground_actor.z_index < occluder.z_index, "%s must render behind the house with other ground actors" % enemy_id)
	for actor in scene.police:
		actor.global_position = Vector2(100, 400)
	scene.player.position = Vector2(100, 100)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	mech.global_position = Vector2(occluder_rect.get_center().x, 1200.0)
	scene.player.global_position = Vector2(mech.global_position.x, mech.global_position.y - 30.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(scene.player.z_index < mech.z_index, "The player must render behind a robot when their feet are farther north")
	scene.player.global_position.y = mech.global_position.y + 60.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(scene.player.z_index > mech.z_index, "The player must render in front after their feet pass the robot")
	var helicopter_actor: Node2D
	for enemy_id in ["helicopter", "ufo"]:
		assert(scene.spawn_test_enemies(enemy_id, 1) == 1)
		var air_actor: Node2D = scene.police.back()
		air_actor.global_position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y - CityWorld.actor_visual_foot_offset(air_actor) + 4.0)
		if enemy_id == "helicopter":
			helicopter_actor = air_actor
		scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
		assert(air_actor.z_index == 4096 and not occluder.visible, "%s must stay in front of houses" % enemy_id)
	var helicopter_bullet: Node2D = load("res://scripts/enemy_projectile.gd").new()
	helicopter_bullet.configure(scene, Vector2.ZERO, 1, -1.0, false, false, 0.0, true, helicopter_actor)
	assert(helicopter_bullet.always_front, "Helicopter shots must keep their aerial depth after the owner despawns")
	helicopter_bullet.source_actor = null # Bullet keeps its aerial depth after its owner despawns.
	helicopter_bullet.global_position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y + 100.0)
	var alien_bullet: Node2D = load("res://scripts/alien_bolt.gd").new()
	alien_bullet.global_position = helicopter_bullet.global_position
	var ufo_wave: Node2D = load("res://scripts/ufo_wave.gd").new()
	ufo_wave.owner_type = "ufo"
	ufo_wave.global_position = helicopter_bullet.global_position
	scene.add_child(helicopter_bullet)
	scene.add_child(alien_bullet)
	scene.add_child(ufo_wave)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(helicopter_bullet.z_index == 4096 and alien_bullet.z_index == 4096 and ufo_wave.z_index == 4096)
	assert(not occluder.visible, "Aircraft and ground-alien shots must stay in front of houses")
	helicopter_bullet.free()
	alien_bullet.free()
	ufo_wave.free()
	var flame: Node2D = load("res://scripts/player_flame.gd").new()
	scene.add_child(flame)
	scene.player_flame = flame
	flame.direction = Vector2.DOWN
	flame.visual_range = 100.0
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y - 20.0)
	flame.global_position = scene.player.global_position + Vector2.DOWN * 18.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(flame.z_index < occluder.z_index and occluder.visible, "A flame crossing the house from behind must render below its facade")
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.end.y + 200.0)
	flame.global_position = scene.player.global_position + Vector2.DOWN * 18.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(flame.z_index > 4095, "Flame in front of structures must render above world objects")
	scene.player.position.y = occluder_rect.position.y - 20.0
	flame.global_position = scene.player.global_position + Vector2.DOWN * 18.0
	flame.visual_range = 100.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(flame.z_index < occluder.z_index and occluder.visible, "A flame segment that crosses the house is hidden by its facade")
	var flame_lamp_position: Vector2 = scene.city.lamps[0]
	var flame_lamp_base_y: float = flame_lamp_position.y + CityWorld.LAMP_BASE_OFFSET
	scene.player.position = Vector2(flame_lamp_position.x, flame_lamp_base_y - 60.0)
	flame.global_position = scene.player.global_position + Vector2.DOWN * 18.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(flame.z_index < scene.lamp_posts[0].z_index and flame.z_index > scene.player.z_index, "Flame from behind a lamp must pass behind the post while staying above its source")
	flame.visual_range = 0.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(flame.z_index == 4096, "A flame with no visible range stays in front without checking lamp intersections")
	scene.player_flame = null
	flame.free()
	# A camera move alone must hide irrelevant roofs and re-evaluate them on return.
	scene.player.position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y - 20.0)
	scene._sync_world_depths(Rect2(0, 0, 640, 480))
	assert(not occluder.visible)
	scene._sync_world_depths(Rect2(occluder_rect.end.x - 1.0, occluder_rect.position.y, 640, 480))
	assert(occluder.visible)
	for actor in scene.police:
		actor.global_position = Vector2(100, 400)
	scene.player.position = Vector2(100, 100)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible)
	var old_depth: int = officer.z_index
	officer.global_position = Vector2(3000, 2400)
	scene._sync_world_depths(Rect2(0, 0, 640, 480))
	assert(officer.z_index == old_depth)
	scene._sync_world_depths(Rect2(2800, 2100, 640, 480))
	assert(officer.z_index == floori(scene.city.world_actor_depth_y(officer)))
	scene.player.position = Vector2(100, 100)
	var player_bullet: Node2D = load("res://scripts/player_projectile.gd").new()
	var enemy_bullet: Node2D = load("res://scripts/enemy_projectile.gd").new()
	var beam: Node2D = load("res://scripts/player_laser.gd").new()
	var generic_world_object := Node2D.new()
	scene.add_child(player_bullet)
	scene.add_child(enemy_bullet)
	scene.add_child(beam)
	scene.add_child(generic_world_object)
	var lamp_position: Vector2 = scene.city.lamps[0]
	var lamp_base_y: float = lamp_position.y + CityWorld.LAMP_BASE_OFFSET
	var lamp_post: Node2D = scene.lamp_posts[0]
	generic_world_object.global_position = Vector2(lamp_position.x, lamp_base_y - 30.0)
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(generic_world_object.z_index < lamp_post.z_index, "Every world object must sort behind an upper lamp post")
	generic_world_object.global_position.y = lamp_base_y + 30.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(generic_world_object.z_index > lamp_post.z_index, "Every world object must sort in front of a lower lamp post")
	scene.projectiles.append(player_bullet)
	scene.enemy_projectiles.append(enemy_bullet)
	player_bullet.global_position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y + 4.0)
	enemy_bullet.global_position = player_bullet.global_position
	beam.global_position = Vector2(occluder_rect.get_center().x, occluder_rect.position.y - 60.0)
	beam.direction = Vector2.DOWN
	beam.visible_length = 120.0
	generic_world_object.global_position = player_bullet.global_position
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible, "Every visible world object behind a house must activate facade occlusion")
	assert(generic_world_object.z_index < occluder.z_index, "Objects overlapping a roof must sort behind its facade")
	player_bullet.global_position.y = occluder_rect.position.y + 100.0
	enemy_bullet.global_position.y = occluder_rect.position.y + 100.0
	beam.global_position.y = occluder_rect.end.y + 200.0
	beam.visible_length = 0.0
	generic_world_object.global_position.y = occluder_rect.position.y + 100.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(occluder.visible, "Objects crossing the full roof depth must stay behind the house")
	player_bullet.global_position.y = occluder_rect.end.y + 200.0
	enemy_bullet.global_position.y = occluder_rect.end.y + 200.0
	generic_world_object.global_position.y = occluder_rect.end.y + 200.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(not occluder.visible, "Bullets below the house must render in front")
	var next_block_house: Rect2 = CityWorld.building_rect(4, 2, 0)
	var next_block_entry: Dictionary = scene.city.buildings_by_block[Vector2i(4, 2)][0]
	var next_block_occluder: Node2D = scene.city.roof_occluders[next_block_entry]
	beam.global_position = Vector2(occluder_rect.end.x + 40.0, next_block_house.position.y + 100.0)
	beam.direction = Vector2.RIGHT
	beam.visible_length = 600.0
	scene._sync_world_depths(Rect2(Vector2.ZERO, CityWorld.MAP_SIZE))
	assert(beam.z_index == 4096, "Player lasers must stay in front of every house roof")
	assert(not next_block_occluder.visible, "A laser above the roofs must not activate house facade occlusion")
	scene.actor_simulation_view = Rect2(0, 0, 640, 480)
	scene.actor_visible_view = Rect2(0, 0, 640, 480)
	scene.player.global_position = Vector2(100, 400)
	var phase: int = Engine.get_physics_frames() % scene.ACTOR_IDLE_FAR_TICK_INTERVAL
	var other_phase: int = (phase + 1) % scene.ACTOR_IDLE_FAR_TICK_INTERVAL
	assert(not scene.should_defer_actor_physics(Vector2(100, 400), other_phase))
	assert(scene.should_defer_actor_physics(Vector2(3000, 2400), other_phase))
	assert(not scene.should_defer_actor_physics(Vector2(3000, 2400), phase))
	assert(scene.high_population_actor_tick_interval(119, true) == 1)
	assert(scene.high_population_actor_tick_interval(120, true) == 2)
	assert(scene.high_population_actor_tick_interval(120, false) == 6)
	assert(scene.DISTANT_ACTOR_TICK_INTERVAL == 12)
	assert(scene.ACTOR_IDLE_FAR_TICK_INTERVAL == 60)
	assert(scene.actor_update_interval(false, 1300.0, 3, false) == 60)
	assert(scene.actor_update_interval(false, 1300.0, 3, true) == 12)
	assert(scene.actor_update_interval(false, 800.0, 3, false) == 12)
	assert(scene.actor_update_interval(true, 400.0, 3, false) == 2)
	assert(scene.actor_update_interval(true, 100.0, 119, true) == 1)
	assert(scene.actor_update_interval(true, 100.0, 120, true) == 2)
	assert(scene.actor_update_interval(true, 100.0, 120, false) == 6)
	officer.is_patrol = true
	officer.alerted = false
	officer.distant_physics_phase = other_phase
	officer.global_position = Vector2(3000, 2400)
	var before: float = officer.animation_time
	officer._physics_process(0.01)
	assert(officer.animation_time == before)
	officer.global_position = Vector2(100, 400)
	officer._physics_process(0.02)
	assert(is_equal_approx(officer.animation_time - before, 30.0))
	officer.is_patrol = false
	officer.alerted = true
	officer.global_position = Vector2(3000, 2400)
	officer.distant_physics_phase = other_phase
	var distant_before: float = officer.animation_time
	officer._physics_process(0.01)
	assert(officer.animation_time == distant_before, "Alerted enemies outside the simulation view should use the distant update phase")
	var before_move_position: Vector2 = officer.global_position
	officer.global_position += Vector2.RIGHT
	scene._record_actor_movement(officer, before_move_position)
	assert(officer.last_movement_frame == Engine.get_physics_frames(), "Only successful movement updates the adaptive movement timestamp")
	print("Godot depth tests passed")
	quit()
