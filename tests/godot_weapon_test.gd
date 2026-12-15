extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const PickupScript := preload("res://scripts/weapon_pickup.gd")

func _initialize() -> void:
	assert(KidScript.should_drop_knife(0.0))
	assert(KidScript.should_drop_knife(0.13999))
	assert(not KidScript.should_drop_knife(0.14))
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	assert(scene.player.weapon_index == 0)
	assert(not scene.player.owns_weapons[1])
	assert(not scene.player.select_weapon(1))
	var drop_seed := -1
	for seed in 1000:
		var probe_rng := RandomNumberGenerator.new()
		probe_rng.seed = seed
		if KidScript.should_drop_knife(probe_rng.randf()) and probe_rng.randf() < 0.8:
			drop_seed = seed
			break
	assert(drop_seed >= 0)
	scene.rng.seed = drop_seed
	var child = scene.kids[0]
	var fleeing_peer = scene.kids[1]
	var initial_kid_count: int = scene.kids.size()
	child.position = scene.player.position + Vector2(0, 25)
	fleeing_peer.position = scene.player.position + Vector2(45, 0)
	child.health = 1
	scene.player.attack_cooldown = 0.0
	scene._attack_with_fists()
	assert(not child.fleeing_home)
	assert(child.health == 0)
	assert(fleeing_peer.fleeing_home)
	assert(scene.score == 50)
	assert(scene.kids.size() == initial_kid_count - 1)
	assert(scene.police.all(func(officer: Node2D) -> bool: return officer.alerted))
	assert(scene.pickups.size() == 2)
	var pickup = scene.pickups[0]
	assert(pickup is PickupScript)
	assert(scene.pickups[1].pickup_type == "candy")
	pickup.position = scene.player.position
	pickup._process(0.01)
	assert(scene.player.owns_weapons[1])
	var candy_pickup = scene.pickups[0]
	candy_pickup.position = scene.player.position
	candy_pickup._process(0.01)
	assert(scene.player.candies == 1)
	assert(scene.pickups.is_empty())
	for active_kid in scene.kids:
		active_kid.position = scene.player.position + Vector2(600, 600)
	var select_key := InputEventKey.new()
	select_key.pressed = true
	select_key.keycode = KEY_2
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 1)
	var target = scene.police[0]
	target.position = scene.player.position + Vector2(0, 50)
	target.health = 3
	scene.player.attack_cooldown = 0.0
	scene._attack_with_fists()
	assert(target.health == 1)
	assert(is_equal_approx(scene.player.energy, 84.0))
	assert(is_equal_approx(scene.player.attack_cooldown, 0.38))
	var cycle_input := InputEventMouseButton.new()
	cycle_input.pressed = true
	cycle_input.button_index = MOUSE_BUTTON_WHEEL_UP
	scene._unhandled_input(cycle_input)
	assert(scene.player.weapon_index == 0)
	select_key.keycode = KEY_1
	scene._unhandled_key_input(select_key)
	assert(scene.player.weapon_index == 0)
	cycle_input.button_index = MOUSE_BUTTON_WHEEL_DOWN
	scene._unhandled_input(cycle_input)
	assert(scene.player.weapon_index == 1)
	pickup = PickupScript.new()
	pickup.configure(scene)
	pickup.position = Vector2(100, 100)
	scene.add_child(pickup)
	scene.pickups.append(pickup)
	pickup.life = 0.01
	pickup._process(0.02)
	assert(scene.pickups.is_empty())
	scene.player.owns_weapons[3] = true
	scene.player.ammo[3] = 5
	scene.player.attack_cooldown = 0.0
	assert(scene.player.select_weapon(3))
	assert(scene.player.current_weapon_name() == "ESCOPETA · 5")
	assert(scene.player.start_shotgun_attack())
	assert(scene.player.ammo[3] == 4)
	assert(is_equal_approx(scene.player.attack_cooldown, 0.9))
	scene._reset_run()
	assert(not scene.player.owns_weapons[1])
	assert(not scene.player.owns_weapons[3])
	assert(scene.player.weapon_index == 0)
	scene.free()
	print("Godot weapon tests passed")
	quit()
