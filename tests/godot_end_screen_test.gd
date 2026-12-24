extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game(true)
	scene.score = 1234
	scene.game_elapsed = 65.0
	scene.player.health = 0
	var visible_before_death: Array[CanvasItem] = []
	for item in scene.gameplay_hud:
		if item != scene.aim_cursor and item.visible:
			visible_before_death.append(item)
	assert(visible_before_death.size() >= 5)
	scene.on_player_hit()
	assert(scene.over and not scene.started)
	# El HUD sigue en pantalla bajo el velo de derrota (con la vida a cero); solo se oculta la mira.
	for item in visible_before_death:
		assert(item.visible, "El HUD no debe desaparecer en la pantalla de derrota: %s" % item.name)
	assert(not scene.aim_cursor.visible)
	for icon in scene.health_icons:
		assert(icon.modulate == Color("44434a"), "Los corazones muestran la vida final (cero)")
	assert(scene.title_label.text == "TE ALCANZARON")
	assert(scene.help_label.text == "Resististe 65 segundos.")
	assert(scene.final_score_panel.visible and scene.final_score_caption.text == "PUNTAJE FINAL")
	assert(scene.final_score_label.text == "1,234")
	var end_backdrop: ShaderMaterial = scene.overlay.material
	assert(is_equal_approx(end_backdrop.get_shader_parameter("radial"), 1.0), "La derrota usa el degradado radial rojizo de la web")
	assert(end_backdrop.get_shader_parameter("center_color") == MainScript.END_OVERLAY_CENTER_COLOR)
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
	# La pausa usa el velo `rgba(12, 15, 22, .16)` de la web.
	assert(is_equal_approx(scene.overlay.color.a, 0.16))
	assert(is_equal_approx(scene.overlay.color.r, 12.0 / 255.0))
	assert(is_equal_approx(scene.overlay.color.g, 15.0 / 255.0))
	assert(is_equal_approx(scene.overlay.color.b, 22.0 / 255.0))
	assert(is_equal_approx((scene.pause_restart_button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.a, 1.0))
	assert(is_equal_approx((scene.menu_button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color.a, 1.0))
	assert(scene.settings_button.visible)
	scene._set_paused(false)
	assert(not scene.settings_button.visible)
	scene.free()
	print("Godot end screen tests passed")
	quit()
