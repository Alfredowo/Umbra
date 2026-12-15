extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.fullscreen_effects_enabled = true
	scene._start_game()
	scene.player.boost_timer = 5.0
	scene._process(0.0)
	assert(scene.boost_glow.visible)
	var fill := scene.energy_bar.get_theme_stylebox("fill") as StyleBoxFlat
	assert(fill.bg_color.is_equal_approx(Color("dfbd7f") * 1.45))
	scene.player.boost_timer = 0.0
	scene._process(0.0)
	assert(not scene.boost_glow.visible)
	assert(fill.bg_color.is_equal_approx(Color("dfbd7f")))
	scene.free()
	print("Godot boost visual tests passed")
	quit()
