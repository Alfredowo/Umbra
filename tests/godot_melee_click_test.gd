extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")

func _hold_left_button(scene, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	scene._unhandled_input(event)

func _initialize() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var player = scene.player

	# Fists: one click is one punch; holding the button does not repeat it.
	_hold_left_button(scene, true)
	assert(is_equal_approx(player.energy, 92.0))
	player.attack_cooldown = 0.0
	scene._process(0.016)
	assert(is_equal_approx(player.energy, 92.0))
	_hold_left_button(scene, false)
	_hold_left_button(scene, true)
	assert(is_equal_approx(player.energy, 84.0))
	_hold_left_button(scene, false)

	# Knife: same rule.
	player.owns_weapons[1] = true
	scene._select_weapon(1)
	player.energy = 100.0
	player.attack_cooldown = 0.0
	_hold_left_button(scene, true)
	assert(is_equal_approx(player.energy, 92.0))
	player.attack_cooldown = 0.0
	scene._process(0.016)
	assert(is_equal_approx(player.energy, 92.0))
	_hold_left_button(scene, false)

	# Firearms keep repeating while the button is held; an empty one falls back to a single punch per click.
	player.owns_weapons[2] = true
	player.ammo[2] = 5
	scene._select_weapon(2)
	player.attack_cooldown = 0.0
	_hold_left_button(scene, true)
	assert(player.ammo[2] == 4)
	player.attack_cooldown = 0.0
	scene._process(0.016)
	assert(player.ammo[2] == 3)
	_hold_left_button(scene, false)
	player.ammo[2] = 0
	player.energy = 100.0
	player.attack_cooldown = 0.0
	_hold_left_button(scene, true)
	assert(is_equal_approx(player.energy, 92.0))
	player.attack_cooldown = 0.0
	scene._process(0.016)
	assert(is_equal_approx(player.energy, 92.0))
	_hold_left_button(scene, false)

	# The knife slash is drawn larger than the web sprite and ahead of the player, not glued to them.
	assert(PlayerScript.KNIFE_SLASH_SCALE >= 1.5)
	assert(PlayerScript.KNIFE_SLASH_OFFSET >= 20.0)
	var slash := PlayerScript.knife_slash_rect()
	assert(is_equal_approx(slash.size.x, 74.0 / 1.7 * PlayerScript.KNIFE_SLASH_SCALE))
	assert(is_equal_approx(slash.size.y, 88.0 / 1.7 * PlayerScript.KNIFE_SLASH_SCALE))
	assert(slash.get_center() == Vector2.ZERO)
	assert(PlayerScript.KNIFE_SLASH_OFFSET + slash.size.x / 2.0 <= PlayerScript.KNIFE_RANGE + 1.0)
	print("Godot melee click tests passed")
	quit()
