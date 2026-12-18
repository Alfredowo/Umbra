extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const PickupScript := preload("res://scripts/weapon_pickup.gd")

func _key(keycode: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = keycode
	return event

func _collect(scene: Node, configure: Callable) -> void:
	var pickup = PickupScript.new()
	configure.call(pickup)
	pickup.position = scene.player.position
	scene.add_child(pickup)
	scene.pickups.append(pickup)
	pickup._process(0.01)

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	scene.audio_manager.reset_hints()
	scene.audio_manager.reset_key_bindings()
	scene._apply_key_bindings()
	assert(not scene.hint_panel.visible)
	assert(scene.hint_panel.anchor_left == 0.5 and scene.hint_panel.anchor_right == 0.5)

	scene._start_game()
	assert(scene.hint_queue.is_empty() and scene.current_hint == "")
	scene.show_hint("candy")
	assert(scene.current_hint == "candy" and scene.hint_panel.visible)
	assert("E lo usa" in scene.hint_label.text and "Subidón" in scene.hint_label.text, "La indicación nombra la tecla vigente y el efecto")
	assert(scene.audio_manager.has_seen_hint("candy"))
	scene.show_hint("candy")
	assert(scene.hint_queue.is_empty(), "La misma indicación no se repite")
	scene.show_hint("medkit")
	scene.show_hint("vest")
	scene.show_hint("focus")
	scene.show_hint("wave")
	assert(scene.hint_queue.size() == MainScript.HINT_QUEUE_LIMIT, "La cola tiene límite para no saturar la pantalla")
	assert(not scene.audio_manager.has_seen_hint("wave"), "Una indicación descartada por la cola aparecerá más adelante")
	scene._update_hints(MainScript.HINT_DURATION + 0.1)
	assert(scene.current_hint == "medkit" and "Q lo usa" in scene.hint_label.text)
	scene._update_hints(MainScript.HINT_DURATION + 0.1)
	scene._update_hints(MainScript.HINT_DURATION + 0.1)
	scene._update_hints(MainScript.HINT_DURATION + 0.1)
	assert(scene.current_hint == "" and not scene.hint_panel.visible)

	scene.audio_manager.set_key_binding("candy", KEY_F)
	assert("F lo usa" in scene.hint_text("candy"), "El texto sigue las teclas configuradas")
	scene.audio_manager.reset_key_bindings()

	scene.show_hint("wave")
	assert(scene.current_hint == "wave")
	scene._clear_hints()
	scene.audio_manager.reset_hints()
	scene._reset_run()
	scene._start_game()
	_collect(scene, func(pickup) -> void: pickup.configure_candy(scene))
	assert(scene.current_hint == "candy", "Recoger el primer dulce explica cómo usarlo")
	scene.player.candies = 1
	scene.player.boost_timer = 0.0
	scene._clear_hints()
	scene.audio_manager.reset_hints()
	scene.show_hint("candy")
	scene._use_candy()
	assert(not scene.hint_queue.has("candy") and scene.audio_manager.has_seen_hint("candy"))
	_collect(scene, func(pickup) -> void: pickup.configure_medkit(scene))
	assert(scene.current_hint == "candy" and scene.hint_queue.has("medkit"))
	scene._clear_hints()
	_collect(scene, func(pickup) -> void: pickup.configure(scene, 4, false, 3))
	assert(scene.hint_queue.has("weapons") or scene.current_hint == "weapons")
	scene._clear_hints()
	scene.audio_manager.reset_hints()
	scene.player.energy = 100.0
	scene._unhandled_key_input(_key(KEY_SPACE))
	assert(scene.audio_manager.has_seen_hint("dash"), "Usar el dash cuenta como haberlo aprendido")
	scene.game_elapsed = MainScript.DASH_HINT_DELAY + 1.0
	scene._update_hints(0.0)
	assert(scene.current_hint != "dash", "No se explica el dash si ya se usó")

	scene.audio_manager.reset_hints()
	scene._clear_hints()
	scene.player.weapon_index = 2
	scene.player.owns_weapons[2] = true
	scene.player.ammo[2] = 0
	scene._attack_with_fists()
	assert(scene.current_hint == "no_ammo")
	scene._clear_hints()
	scene.player.weapon_index = 0
	scene.player.energy = 0.0
	scene.game_elapsed = 0.0
	scene._update_hints(0.0)
	assert(scene.current_hint == "low_energy")
	scene.audio_manager.reset_hints()
	scene._clear_hints()
	scene.game_elapsed = MainScript.DASH_HINT_DELAY - 1.0
	scene.player.energy = 100.0
	scene._update_hints(0.0)
	assert(scene.current_hint == "")
	scene.game_elapsed = MainScript.DASH_HINT_DELAY
	scene._update_hints(0.0)
	assert(scene.current_hint == "dash" and "ESPACIO" in scene.hint_label.text)

	scene._clear_hints()
	scene._set_display_option("contextual_hints", false)
	scene.show_hint("autoaim")
	assert(scene.current_hint == "" and not scene.hint_panel.visible and not scene.audio_manager.has_seen_hint("autoaim"), "Con las indicaciones apagadas no aparecen")
	scene._set_display_option("contextual_hints", true)
	scene._start_game(true)
	scene.show_hint("autoaim")
	assert(scene.current_hint == "", "La sala de pruebas no muestra indicaciones")
	scene._reset_run()
	scene._start_game()
	var path := "user://codex-hints-test.cfg"
	scene.audio_manager.settings_path = path
	scene.audio_manager.reset_hints()
	scene.show_hint("vest")
	var AudioScript := preload("res://scripts/audio_manager.gd")
	var reloaded := AudioScript.new()
	reloaded.settings_path = path
	root.add_child(reloaded)
	await process_frame
	assert(reloaded.has_seen_hint("vest") and not reloaded.has_seen_hint("candy"), "Las indicaciones vistas se conservan entre sesiones")
	scene.free()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Godot hint tests passed")
	quit()
