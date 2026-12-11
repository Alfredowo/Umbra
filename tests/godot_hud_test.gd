extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	assert(MainScript.format_game_clock(0.0) == "23:47 · 31 OCT")
	assert(MainScript.format_game_clock(13.0) == "00:00 · 31 OCT")
	assert(MainScript.format_score(1234567) == "1,234,567")
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	assert(scene.weapon_rows.size() == 9)
	assert(scene.energy_bar.max_value == 100.0)
	assert(scene.score_value_label.text == "0")
	scene._start_game(true)
	scene._process(0.0)
	assert(scene.energy_bar.value == scene.player.energy)
	assert(scene.weapon_rows[0].visible)
	assert(scene.weapon_rows[8].visible)
	assert(scene.candies_label.text == "E × 99")
	assert(scene.heals_label.text == "Q × 99")
	assert(scene.waves_label.text == "R × 99")
	scene.player.ammo[8] = 31
	scene.score = 1234
	scene._process(1.0)
	assert(scene.weapon_ammo_labels[8].text == "31")
	assert(scene.score_value_label.text == "1,234")
	assert(scene.clock_label.text == "23:48 · 31 OCT")
	scene.free()
	print("Godot HUD tests passed")
	quit()
