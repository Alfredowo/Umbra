extends SceneTree

const AudioManagerScript := preload("res://scripts/audio_manager.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	assert(AudioManagerScript.volume_to_db(0.0) == -80.0)
	assert(is_equal_approx(AudioManagerScript.volume_to_db(1.0), 0.0))
	var audio_manager := AudioManagerScript.new()
	audio_manager.settings_path = ""
	root.add_child(audio_manager)
	await process_frame
	assert(is_equal_approx(audio_manager.get_volume("music"), 0.7))
	assert(is_equal_approx(audio_manager.get_volume("effects"), 0.8))
	assert(is_equal_approx(audio_manager.get_volume("master"), 0.8))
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
	var reloaded_audio := AudioManagerScript.new()
	reloaded_audio.settings_path = test_settings_path
	root.add_child(reloaded_audio)
	await process_frame
	assert(is_equal_approx(reloaded_audio.get_volume("music"), 1.0))
	assert(is_zero_approx(reloaded_audio.get_volume("effects")))
	assert(not reloaded_audio.get_display_option("offscreen_indicators"))
	assert(not reloaded_audio.get_display_option("fullscreen_effects"))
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
	scene.audio_manager.settings_path = test_settings_path
	scene._set_display_option("offscreen_indicators", false)
	assert(not scene.offscreen_indicators.visible)
	scene._set_display_option("fullscreen_effects", false)
	assert(not scene.focus_glow.visible)
	scene._set_display_option("offscreen_indicators", true)
	scene._set_display_option("fullscreen_effects", true)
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
