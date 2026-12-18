extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var player = scene.player
	assert(is_equal_approx(MainScript.get_candy_drop_chance(0), 0.12))
	assert(is_equal_approx(MainScript.get_candy_drop_chance(1), 0.21))
	assert(is_equal_approx(MainScript.get_candy_drop_chance(9), 0.65))
	assert(is_equal_approx(MainScript.get_second_candy_drop_chance(2), 0.1))
	assert(is_equal_approx(MainScript.get_second_candy_drop_chance(8), 0.4))
	assert(player.candies == 0)
	scene._spawn_candy_pickup(player.global_position)
	var candy = scene.pickups.back()
	candy._process(0.01)
	assert(player.candies == 1)
	assert(not scene.pickups.has(candy))
	player.energy = 25.0
	var use_event := InputEventKey.new()
	use_event.pressed = true
	use_event.keycode = KEY_E
	scene._unhandled_key_input(use_event)
	assert(player.candies == 0)
	assert(is_equal_approx(player.energy, 100.0))
	assert(is_equal_approx(player.boost_timer, 14.0))
	player.candies = 1
	player.energy = 30.0
	scene._unhandled_key_input(use_event)
	assert(player.candies == 1)
	assert(is_equal_approx(player.energy, 30.0))
	player.energy = 0.0
	scene._unhandled_key_input(use_event)
	assert(player.candies == 0)
	assert(is_equal_approx(player.energy, 100.0))
	player.boost_timer = 0.0
	player.energy = 7.0
	assert(player.start_melee_attack([]) == null)
	assert(is_equal_approx(player.energy, 0.0), "Con menos energía que el coste, el golpe consume lo que queda")
	player.energy = 7.0
	player.attack_cooldown = 0.0
	player.boost_timer = 14.0
	assert(player.start_melee_attack([]) == null)
	assert(is_equal_approx(player.energy, 0.6))
	player.energy = 20.0
	player.energy_spent_this_step = false
	assert(player.try_start_dash())
	assert(is_equal_approx(player.energy, 1.6))
	player.energy = 0.0
	player.energy_regen_delay = 0.0
	player.energy_spent_this_step = false
	player.regenerate_energy(1.0)
	assert(is_equal_approx(player.energy, 40.0))
	assert(is_equal_approx(player.current_walk_speed(), 303.75))
	assert(is_equal_approx(player.current_dash_speed(), 862.5))
	var patrol = PoliceScript.new()
	patrol.city_world = scene.city
	patrol.player = player
	patrol.game = scene
	patrol.configure_rank("patrol")
	patrol.weapon_index = -1
	patrol.score_value = 0
	scene.add_child(patrol)
	scene.police.append(patrol)
	scene._apply_attack_damage(patrol, patrol.health)
	assert(scene.pickups.any(func(pickup: Node2D) -> bool: return pickup.pickup_type in ["candy", "focusCandy"]))
	scene.free()
	print("Godot candy tests passed")
	quit()
