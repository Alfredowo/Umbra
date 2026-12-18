extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game(true)
	scene.score = 1234
	scene.game_elapsed = 65.0
	scene.player.health = 0
	scene.on_player_hit()
	assert(scene.over and not scene.started)
	assert(scene.title_label.text == "TE ALCANZARON")
	assert(scene.help_label.text == "Resististe 65 segundos.")
	assert(scene.final_score_label.text == "PUNTAJE FINAL\n1,234")
	assert(scene.overlay.color.r > scene.overlay.color.g)
	assert(is_equal_approx(scene.overlay.color.a, 0.26))
	assert(is_equal_approx((scene.action_button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.a, 1.0))
	assert(scene.menu_button.visible)
	assert(scene.exit_button.visible)
	assert(not scene.test_room_button.visible)
	scene._return_to_menu()
	assert(not scene.over and not scene.started and not scene.test_mode)
	assert(scene.overlay.visible)
	assert(not scene.menu_button.visible)
	assert(scene.test_room_button.visible)
	assert(scene.settings_button.visible)
	scene._start_game()
	scene._set_paused(true)
	assert(is_equal_approx(scene.overlay.color.a, 0.26))
	assert(is_equal_approx(scene.overlay.color.r, 0.035))
	assert(is_equal_approx(scene.overlay.color.g, 0.04))
	assert(is_equal_approx(scene.overlay.color.b, 0.075))
	assert(is_equal_approx((scene.pause_restart_button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.a, 1.0))
	assert(is_equal_approx((scene.menu_button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.a, 1.0))
	assert(scene.settings_button.visible)
	scene._set_paused(false)
	assert(not scene.settings_button.visible)
	scene.free()
	print("Godot end screen tests passed")
	quit()
