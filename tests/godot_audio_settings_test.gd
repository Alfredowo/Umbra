extends SceneTree

const AudioManagerScript := preload("res://scripts/audio_manager.gd")
const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	assert(ProjectSettings.get_setting("display/window/size/mode") == DisplayServer.WINDOW_MODE_FULLSCREEN)
	assert(AudioManagerScript.volume_to_db(0.0) == -80.0)
	assert(is_equal_approx(AudioManagerScript.volume_to_db(1.0), 0.0))
	var audio_manager := AudioManagerScript.new()
	audio_manager.settings_path = ""
	root.add_child(audio_manager)
	await process_frame
	assert(is_equal_approx(audio_manager.get_volume("music"), 0.7))
	assert(is_equal_approx(audio_manager.get_volume("effects"), 0.8))
	assert(is_equal_approx(audio_manager.get_volume("master"), 0.8))
	assert(is_equal_approx(audio_manager.get_graphics_setting("resolution_scale"), 1.0))
	assert(int(audio_manager.get_graphics_setting("fps_limit")) == 0)
	assert(audio_manager.music_player.stream is AudioStreamMP3)
	assert(audio_manager.reality_flash_stream is AudioStreamMP3)
	assert(audio_manager._build_sound([420.0, 0.1, "sine", 0.04, -100.0, 0.2]).data.size() > 0)
	var test_settings_path := "user://codex-audio-settings-test.cfg"
	audio_manager.settings_path = test_settings_path
	audio_manager.set_volume("music", 1.5)
	assert(is_equal_approx(audio_manager.get_volume("music"), 1.0))
	audio_manager.set_volume("effects", -0.2)
	assert(is_zero_approx(audio_manager.get_volume("effects")))
	audio_manager.set_display_option("offscreen_indicators", false)
	audio_manager.set_display_option("fullscreen_effects", false)
	audio_manager.set_display_option("reduced_effects", true)
	audio_manager.set_graphics_setting("resolution_scale", 0.75)
	audio_manager.set_graphics_setting("fps_limit", 60)
	var reloaded_audio := AudioManagerScript.new()
	reloaded_audio.settings_path = test_settings_path
	root.add_child(reloaded_audio)
	await process_frame
	assert(is_equal_approx(reloaded_audio.get_volume("music"), 1.0))
	assert(is_zero_approx(reloaded_audio.get_volume("effects")))
	assert(not reloaded_audio.get_display_option("offscreen_indicators"))
	assert(not reloaded_audio.get_display_option("fullscreen_effects"))
	assert(reloaded_audio.get_display_option("reduced_effects"))
	assert(is_equal_approx(reloaded_audio.get_graphics_setting("resolution_scale"), 0.75))
	assert(int(reloaded_audio.get_graphics_setting("fps_limit")) == 60)
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	assert(not scene.settings_screen.visible)
	assert(is_equal_approx(scene.settings_sliders["music"].value, scene.audio_manager.get_volume("music") * 100.0))
	assert(is_equal_approx(scene.settings_sliders["effects"].value, scene.audio_manager.get_volume("effects") * 100.0))
	assert(is_equal_approx(scene.settings_sliders["master"].value, scene.audio_manager.get_volume("master") * 100.0))
	var display_labels: Array[String] = []
	for toggle in scene.settings_screen.find_children("", "CheckButton", true, false):
		display_labels.append(toggle.text)
	assert("Efectos visuales" in display_labels)
	assert("Pantalla completa" in display_labels)
	assert("Reducir brillos y transparencias" in display_labels)
	var fullscreen_toggle: CheckButton = scene.settings_screen.find_children("", "CheckButton", true, false).filter(func(toggle: CheckButton) -> bool: return toggle.text == "Pantalla completa")[0]
	assert(fullscreen_toggle.button_pressed == (scene.get_window().mode == Window.MODE_FULLSCREEN))
	fullscreen_toggle.button_pressed = false
	fullscreen_toggle.toggled.emit(false)
	assert(MainScript.window_mode_for_fullscreen(false) == Window.MODE_WINDOWED)
	fullscreen_toggle.button_pressed = true
	fullscreen_toggle.toggled.emit(true)
	assert(MainScript.window_mode_for_fullscreen(true) == Window.MODE_FULLSCREEN)
	assert(scene.graphics_selectors["resolution_scale"].item_count == 3)
	assert(scene.graphics_selectors["fps_limit"].item_count == 6)
	scene.audio_manager.settings_path = test_settings_path
	scene._set_display_option("reduced_effects", true)
	assert(scene.city.reduced_glow_transparency)
	scene._set_graphics_setting("fps_limit", 60)
	assert(Engine.max_fps == 60)
	scene._set_graphics_setting("fps_limit", 0)
	assert(Engine.max_fps == 0)
	scene._set_graphics_setting("fps_limit", 75)
	assert(Engine.max_fps == 0)
	scene._set_graphics_setting("resolution_scale", 1.0)
	var base_viewport_size: Vector2 = scene.get_viewport_rect().size
	var camera: Camera2D = scene.player.get_node("Camera2D")
	var base_camera_zoom: Vector2 = scene.base_camera_zoom
	var base_world_view_size: Vector2 = base_viewport_size / base_camera_zoom
	scene._set_graphics_setting("resolution_scale", 0.75)
	assert(is_equal_approx(scene.resolution_scale, 0.75))
	assert(scene.get_window().content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT)
	assert(is_equal_approx(scene.get_window().content_scale_factor, MainScript.ui_scale_for_window(scene.get_window().size) / 0.75))
	var scaled_viewport_size: Vector2 = scene.get_viewport_rect().size
	assert(scaled_viewport_size.x < base_viewport_size.x and scaled_viewport_size.y < base_viewport_size.y)
	assert(camera.zoom.is_equal_approx(base_camera_zoom * 0.75))
	assert((scaled_viewport_size / camera.zoom).is_equal_approx(base_world_view_size))
	scene._set_graphics_setting("resolution_scale", 0.6)
	assert(is_equal_approx(scene.resolution_scale, 0.75))
	scene._set_graphics_setting("resolution_scale", 1.0)
	assert(scene.get_window().content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED)
	assert(scene.get_viewport_rect().size == base_viewport_size)
	assert(camera.zoom.is_equal_approx(base_camera_zoom))
	scene._set_display_option("offscreen_indicators", false)
	assert(not scene.offscreen_indicators.visible)
	scene._set_display_option("fullscreen_effects", false)
	assert(not scene.focus_glow.visible)
	assert(not scene.city.autumn_leaves_enabled)
	scene._set_display_option("offscreen_indicators", true)
	scene._set_display_option("fullscreen_effects", true)
	assert(scene.city.autumn_leaves_enabled)
	scene._set_display_option("reduced_effects", false)
	scene._open_settings()
	assert(scene.settings_screen.visible)
	scene._close_settings()
	assert(not scene.settings_screen.visible)
	scene.free()
	audio_manager.queue_free()
	reloaded_audio.queue_free()
	await process_frame
	var absolute_settings_path := ProjectSettings.globalize_path(test_settings_path)
	if FileAccess.file_exists(test_settings_path):
		assert(DirAccess.remove_absolute(absolute_settings_path) == OK)
	print("Godot audio settings tests passed")
	quit()
