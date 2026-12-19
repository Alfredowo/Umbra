extends SceneTree

const AudioManagerScript := preload("res://scripts/audio_manager.gd")
const MainScene := preload("res://scenes/main.tscn")

func _key(keycode: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = keycode
	return event

func _initialize() -> void:
	var audio := AudioManagerScript.new()
	audio.settings_path = ""
	root.add_child(audio)
	await process_frame
	for action in AudioManagerScript.KEY_ACTION_ORDER:
		assert(audio.get_key_binding(action) == AudioManagerScript.DEFAULT_KEY_BINDINGS[action])
	assert(audio.get_key_label("dash") == "ESPACIO" and audio.get_key_label("focus") == "SHIFT" and audio.get_key_label("move_up") == "W")
	assert(AudioManagerScript.key_label(KEY_LEFT) == "←")
	assert(not audio.set_key_binding("dash", KEY_ESCAPE), "Escape está reservada")
	assert(not audio.set_key_binding("dash", KEY_F3) and not audio.set_key_binding("dash", KEY_O) and not audio.set_key_binding("dash", KEY_5))
	assert(not audio.set_key_binding("inventada", KEY_X))
	assert(audio.get_key_binding("dash") == KEY_SPACE)
	assert(audio.set_key_binding("dash", KEY_X) and audio.get_key_binding("dash") == KEY_X)
	assert(audio.action_for_key(KEY_X) == "dash" and audio.action_for_key(KEY_SPACE) == "")
	assert(audio.set_key_binding("candy", KEY_X), "Una tecla en uso se intercambia")
	assert(audio.get_key_binding("candy") == KEY_X and audio.get_key_binding("dash") == KEY_E)
	assert(audio.set_key_binding("focus", KEY_CTRL) and audio.set_key_binding("move_up", KEY_UP))
	audio.reset_key_bindings()
	assert(audio.get_key_binding("candy") == KEY_E and audio.get_key_binding("dash") == KEY_SPACE)

	var path := "user://codex-key-bindings-test.cfg"
	audio.settings_path = path
	assert(audio.set_key_binding("wave", KEY_F) and audio.set_key_binding("move_left", KEY_LEFT))
	var reloaded := AudioManagerScript.new()
	reloaded.settings_path = path
	root.add_child(reloaded)
	await process_frame
	assert(reloaded.get_key_binding("wave") == KEY_F and reloaded.get_key_binding("move_left") == KEY_LEFT)
	assert(reloaded.get_key_binding("medkit") == KEY_Q)
	var conflicting := ConfigFile.new()
	conflicting.set_value("controls", "dash", KEY_Q)
	conflicting.set_value("controls", "medkit", KEY_Q)
	conflicting.save(path)
	var recovered := AudioManagerScript.new()
	recovered.settings_path = path
	root.add_child(recovered)
	await process_frame
	assert(recovered.get_key_binding("dash") == KEY_SPACE and recovered.get_key_binding("medkit") == KEY_Q, "Un archivo con teclas repetidas vuelve a las predeterminadas")
	var legacy := ConfigFile.new()
	legacy.set_value("audio", "music", 0.5)
	legacy.save(path)
	var from_legacy := AudioManagerScript.new()
	from_legacy.settings_path = path
	root.add_child(from_legacy)
	await process_frame
	assert(from_legacy.get_key_binding("dash") == KEY_SPACE and is_equal_approx(from_legacy.get_volume("music"), 0.5), "Los ajustes antiguos siguen cargando")

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.audio_manager.reset_key_bindings()
	scene._apply_key_bindings()
	assert(scene.controls_label.get_parsed_text().begins_with("WASD MOVER") and "ESPACIO DASH" in scene.controls_label.get_parsed_text() and "P PAUSA" in scene.controls_label.get_parsed_text())
	assert(not ("SHIFT" in scene.controls_label.get_parsed_text()) and not ("RUEDA" in scene.controls_label.get_parsed_text()), "La guía fija solo muestra lo esencial")
	assert(scene.key_buttons.size() == AudioManagerScript.KEY_ACTION_ORDER.size())
	assert(scene.key_buttons["dash"].text == "ESPACIO")
	scene._start_game()
	scene._begin_rebind("dash")
	assert(scene.rebinding_action == "dash" and scene.key_buttons["dash"].text == "Pulsa una tecla…")
	scene._input(_key(KEY_ESCAPE))
	assert(scene.rebinding_action.is_empty() and scene.audio_manager.get_key_binding("dash") == KEY_SPACE and scene.key_buttons["dash"].text == "ESPACIO")
	scene._begin_rebind("dash")
	scene._input(_key(KEY_ESCAPE))
	scene._begin_rebind("dash")
	scene._input(_key(KEY_F3))
	assert(scene.rebinding_action.is_empty() and scene.audio_manager.get_key_binding("dash") == KEY_SPACE and "reservada" in scene.key_status_label.text)
	scene._begin_rebind("dash")
	scene._input(_key(KEY_X))
	assert(scene.audio_manager.get_key_binding("dash") == KEY_X and scene.key_buttons["dash"].text == "X")
	assert("X DASH" in scene.controls_label.get_parsed_text())
	scene.player.energy = 100.0
	scene._unhandled_key_input(_key(KEY_SPACE))
	assert(scene.player.dash_timer == 0.0, "La tecla anterior ya no hace dash")
	scene._unhandled_key_input(_key(KEY_X))
	assert(scene.player.dash_timer > 0.0, "La tecla nueva hace dash")
	scene._begin_rebind("candy")
	scene._input(_key(KEY_X))
	assert(scene.audio_manager.get_key_binding("candy") == KEY_X and scene.audio_manager.get_key_binding("dash") == KEY_E and "tomó" in scene.key_status_label.text)
	scene.audio_manager.set_key_binding("pause", KEY_T)
	scene._apply_key_bindings()
	scene._unhandled_key_input(_key(KEY_T))
	assert(scene.paused)
	scene._unhandled_key_input(_key(KEY_ESCAPE))
	assert(not scene.paused, "Escape sigue pausando aunque se cambie la tecla de pausa")
	scene.audio_manager.set_key_binding("move_up", KEY_UP)
	scene.audio_manager.set_key_binding("move_right", KEY_RIGHT)
	scene._apply_key_bindings()
	var pressed := {KEY_UP: true, KEY_RIGHT: true}
	var direction: Vector2 = scene.player.read_input_direction(func(keycode: int) -> bool: return pressed.has(keycode))
	assert(direction.is_equal_approx(Vector2(1, -1).normalized()))
	pressed = {KEY_W: true}
	direction = scene.player.read_input_direction(func(keycode: int) -> bool: return pressed.has(keycode))
	assert(direction == Vector2.ZERO, "W deja de mover cuando se reasigna")
	assert(scene.heals_item.tooltip_text.contains(scene.audio_manager.get_key_label("medkit")))
	scene._reset_key_bindings()
	assert(scene.audio_manager.get_key_binding("move_up") == KEY_W and scene.player.movement_keys["move_up"] == KEY_W and scene.key_buttons["move_up"].text == "W")
	scene.free()
	for file in [path]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
	print("Godot key binding tests passed")
	quit()
