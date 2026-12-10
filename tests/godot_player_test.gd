extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")

func _initialize() -> void:
	var player = PlayerScript.new()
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
	print("Godot player tests passed")
	player.free()
	quit()
