extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")

func _initialize() -> void:
	var player = PlayerScript.new()
	assert(PlayerScript.NORMAL_DASH_AFTERIMAGE_DISTANCES.size() == 3)
	assert(PlayerScript.NORMAL_DASH_AFTERIMAGE_DISTANCES[0] > PlayerScript.NORMAL_DASH_AFTERIMAGE_DISTANCES[1])
	assert(PlayerScript.NORMAL_DASH_AFTERIMAGE_DISTANCES[1] > PlayerScript.NORMAL_DASH_AFTERIMAGE_DISTANCES[2])
	assert(PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[0] < PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[1])
	assert(PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[1] < PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[2])
	assert(is_equal_approx(PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[0], 0.24))
	assert(is_equal_approx(PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[1], 0.37))
	assert(is_equal_approx(PlayerScript.NORMAL_DASH_AFTERIMAGE_OPACITIES[2], 0.50))
	assert(not PlayerScript.is_hit_sprite_hidden(0))
	assert(PlayerScript.is_hit_sprite_hidden(200))
	assert(not PlayerScript.is_hit_sprite_hidden(300))
	assert(PlayerScript.movement_facing_row(Vector2.DOWN) == 0)
	assert(PlayerScript.movement_facing_row(Vector2.LEFT) == 1)
	assert(PlayerScript.movement_facing_row(Vector2.RIGHT) == 2)
	assert(PlayerScript.movement_facing_row(Vector2.UP) == 3)
	player.last_move = Vector2.LEFT
	player.aim_direction = Vector2.RIGHT
	assert(player.visual_facing_row() == 1)
	player.dash_timer = 0.1
	player.dash_direction = Vector2.UP
	player.update_dash_direction(Vector2.LEFT)
	assert(player.dash_direction == Vector2.LEFT)
	player.update_dash_direction(Vector2.ZERO)
	assert(player.dash_direction == Vector2.LEFT)
	assert(player.visual_facing_row() == 1)
	player.dash_timer = 0.0
	assert(is_equal_approx(player.energy, 100.0))
	assert(player.try_start_dash())
	assert(is_equal_approx(player.energy, 77.0))
	assert(is_equal_approx(player.dash_timer, 0.19))
	assert(is_equal_approx(player.dash_direction.length(), 1.0))
	assert(not player.try_start_dash())
	player.dash_timer = 0.0
	player.energy = 4.0
	assert(player.try_start_dash())
	assert(is_equal_approx(player.energy, 0.0))
	assert(is_equal_approx(player.energy_regen_delay, 0.8))
	player.energy = 0.0
	assert(not player.try_start_dash())
	player.energy = 50.0
	player.energy_spent_this_step = false
	player.energy_regen_delay = 0.2
	player.regenerate_energy(0.1)
	assert(is_equal_approx(player.energy_regen_delay, 0.1))
	player.regenerate_energy(0.1)
	assert(is_equal_approx(player.energy, 50.0))
	player.regenerate_energy(0.1)
	assert(is_equal_approx(player.energy, 51.5))
	player.energy = 100.0
	player.attack_cooldown = 0.0
	player.aim_direction = Vector2.RIGHT
	player.facing = Vector2.RIGHT
	player.facing = Vector2.RIGHT
	player.start_melee_attack([])
	player.aim_at(Vector2.LEFT)
	assert(player.attack_facing.is_equal_approx(Vector2.RIGHT))
	print("Godot player tests passed")
	player.free()
	quit()
