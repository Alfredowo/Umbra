extends SceneTree

const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(0), 0.18))
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(2), 0.26))
	assert(is_equal_approx(MainScript.get_grenade_drop_chance(9), 0.50))
	assert(MainScript.get_active_police_limit(0) == 6)
	assert(MainScript.get_active_police_limit(499) == 6)
	assert(MainScript.get_active_police_limit(500) == 7)
	assert(MainScript.get_active_police_limit(50000) == 60)
	assert(MainScript.choose_reinforcement_rank(0, 0.99) == "officer")
	assert(MainScript.choose_reinforcement_rank(1500, 0.99) == "soldier")
	assert(MainScript.choose_reinforcement_rank(16000, 0.99) == "helicopter")
	print("Godot progression tests passed")
	quit()
