extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var first := PlayerScript.boost_spark_state(0, 0.0)
	var later := PlayerScript.boost_spark_state(0, 0.4)
	assert(first["position"] != later["position"], "Las chispas se mueven")
	assert(later["position"].y < first["position"].y, "Las chispas suben")
	var seen_warm := false
	var seen_cool := false
	for index in PlayerScript.BOOST_SPARK_COUNT:
		for step in 11:
			var spark := PlayerScript.boost_spark_state(index, step * 0.1)
			assert(float(spark["alpha"]) >= 0.0 and float(spark["alpha"]) <= 1.0)
			assert(spark["position"].y <= 10.5 and spark["position"].y >= -30.5)
		seen_warm = seen_warm or PlayerScript.boost_spark_state(index, 0.0)["warm"]
		seen_cool = seen_cool or not PlayerScript.boost_spark_state(index, 0.0)["warm"]
	assert(seen_warm and seen_cool)
	assert(is_equal_approx(PlayerScript.boost_spark_state(2, 0.0)["alpha"], PlayerScript.boost_spark_state(2, PlayerScript.BOOST_SPARK_PERIOD)["alpha"]), "El ciclo se repite")

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	scene._start_game()
	var player = scene.player
	assert(player.boost_aura_enabled)
	player.boost_timer = 5.0
	player.queue_redraw()
	await process_frame
	scene._set_display_option("boost_aura", false)
	assert(not player.boost_aura_enabled)
	await process_frame
	scene._set_display_option("boost_aura", true)
	assert(player.boost_aura_enabled)
	scene._set_display_option("boost_glow", true)
	assert(scene.boost_glow_enabled and player.boost_aura_enabled, "El aura del jugador es independiente del resplandor de pantalla")
	scene._set_display_option("boost_glow", false)
	assert(player.boost_aura_enabled)
	scene._set_display_option("boost_glow", true)
	scene._set_display_option("reduced_effects", true)
	assert(player._boost_aura_alpha_scale() == 0.55)
	scene._set_display_option("reduced_effects", false)
	assert(player._boost_aura_alpha_scale() == 1.0)
	scene.free()
	print("Godot boost aura tests passed")
	quit()
