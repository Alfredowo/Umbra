extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	assert(is_equal_approx(MainScript.REALITY_FLASH_DURATION, 0.75))
	assert(MainScript.reality_flash_child_limit(0, 0.5) == 0)
	assert(MainScript.reality_flash_child_limit(1, 0.99) == 1)
	assert(MainScript.reality_flash_child_limit(6, 0.01) == 3)
	assert(MainScript.reality_flash_child_limit(6, 0.99) == 5)
	assert(MainScript.reality_flash_has_enough_visible_actors(0, 0) == false)
	assert(MainScript.reality_flash_has_enough_visible_actors(10, 4) == false)
	assert(MainScript.reality_flash_has_enough_visible_actors(10, 5))
	var opening := MainScript.reality_flash_visual_state(0.0)
	var reveal := MainScript.reality_flash_visual_state(0.25)
	var distortion_peak := MainScript.reality_flash_visual_state(0.2)
	var returned := MainScript.reality_flash_visual_state(1.0)
	assert(is_zero_approx(opening["child_reveal"]))
	assert(is_equal_approx(reveal["child_reveal"], 1.0))
	assert(is_zero_approx(returned["child_reveal"]))
	assert(distortion_peak["distortion"] > 0.9)
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.fullscreen_effects_enabled = true
	scene._start_game()
	var index := 0
	for kid in scene.kids:
		kid.position = scene.player.position + Vector2(index * 8.0, 0.0)
		kid.emerging_timer = 0.0
		index += 1
	scene.player.focus_charge = 20.0
	scene.reality_flash_trigger = 0.01
	scene._update_focus(0.01, true)
	scene._sync_focus_visuals()
	assert(scene.reality_flash_active)
	assert(is_equal_approx(scene.reality_flash_timer, MainScript.REALITY_FLASH_DURATION))
	assert(scene.reality_flash_selected_kids.size() >= 3)
	assert(scene.reality_flash_selected_kids.size() < scene.kids.size())
	scene.reality_flash_timer = MainScript.REALITY_FLASH_DURATION * 0.5
	scene._sync_focus_visuals()
	assert(scene.reality_flash_effect.visible)
	assert(scene.reality_flash_effect.material is ShaderMaterial)
	for kid in scene.reality_flash_selected_kids:
		assert(is_equal_approx(kid.reality_flash_reveal, 1.0))
	scene._set_paused(true)
	assert(scene.reality_flash_effect.visible)
	scene.reality_flash_timer = 0.0
	scene._update_focus(0.0, false)
	scene._sync_focus_visuals()
	assert(not scene.reality_flash_effect.visible)
	assert(scene.reality_flash_selected_kids.is_empty())
	for kid in scene.kids:
		assert(is_zero_approx(kid.reality_flash_reveal))
	scene.free()
	print("Godot reality flash tests passed")
	quit()
