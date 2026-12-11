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
	assert(scene.menu_button.visible)
	assert(not scene.test_room_button.visible)
	scene._return_to_menu()
	assert(not scene.over and not scene.started and not scene.test_mode)
	assert(scene.overlay.visible)
	assert(not scene.menu_button.visible)
	assert(scene.test_room_button.visible)
	assert(scene.settings_button.visible)
	scene._start_game()
	scene._set_paused(true)
	assert(scene.settings_button.visible)
	scene._set_paused(false)
	assert(not scene.settings_button.visible)
	scene.free()
	print("Godot end screen tests passed")
	quit()
