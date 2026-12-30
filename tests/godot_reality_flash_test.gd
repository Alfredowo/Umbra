extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const AudioManagerScript := preload("res://scripts/audio_manager.gd")

func _initialize() -> void:
	assert(is_equal_approx(MainScript.REALITY_FLASH_DURATION, 2.0))
	assert(MainScript.reality_flash_child_limit(0, 0.5) == 0)
	assert(MainScript.reality_flash_child_limit(1, 0.99) == 1)
	assert(MainScript.reality_flash_child_limit(6, 0.01) == 5)
	assert(MainScript.reality_flash_child_limit(6, 0.99) == 6, "Puede revelar a todos los niños visibles")
	assert(MainScript.reality_flash_child_limit(2, 0.01) == 2, "Con dos niños, el mínimo del 75 % redondea a ambos")
	assert(is_equal_approx(AudioManagerScript.REALITY_FLASH_ATTENUATION_DB, -50.0))
	assert(MainScript.reality_flash_has_enough_visible_actors(0, 0) == false)
	assert(not MainScript.reality_flash_has_enough_visible_actors(10, 7))
	assert(MainScript.reality_flash_has_enough_visible_actors(10, 8))
	var opening := MainScript.reality_flash_visual_state(0.0)
	var reveal := MainScript.reality_flash_visual_state(0.5)
	var distortion_peak := MainScript.reality_flash_visual_state(0.09)
	var returned := MainScript.reality_flash_visual_state(1.0)
	assert(is_zero_approx(opening["child_reveal"]))
	assert(is_equal_approx(reveal["child_reveal"], 1.0))
	assert(MainScript.reality_flash_visual_state(0.65)["child_reveal"] > 0.99, "Los disfraces deben permanecer visibles más tiempo")
	assert(is_zero_approx(returned["child_reveal"]))
	assert(distortion_peak["distortion"] > 0.9)
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.reality_flash_enabled = true
	scene._start_game()
	var index := 0
	for kid in scene.kids:
		kid.position = scene.player.position + Vector2(float(index % 10) * 8.0, float(index / 10) * 8.0)
		kid.emerging_timer = 0.0
		index += 1
	var success_seed := -1
	for candidate in 1000:
		var probe := RandomNumberGenerator.new()
		probe.seed = candidate
		if probe.randf() < 0.5:
			success_seed = candidate
			break
	assert(success_seed >= 0)
	scene.rng.seed = success_seed
	scene.player.focus_charge = 20.0
	scene.reality_flash_trigger = 0.01
	scene._update_focus(0.01, true)
	scene._sync_focus_visuals()
	assert(scene.reality_flash_active)
	assert(is_equal_approx(scene.reality_flash_timer, MainScript.REALITY_FLASH_DURATION))
	assert(scene.reality_flash_selected_kids.size() >= ceili(float(scene.kids.size()) * 0.75))
	assert(scene.reality_flash_selected_kids.size() <= scene.kids.size())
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
	# Una sola tirada del 50% por ciclo decide si se agenda el destello.
	for actor in scene.police + scene.kids:
		actor.position = scene.player.position + Vector2(1500.0, 0.0)
	scene.kids[0].position = scene.player.position
	for expect_flash in [false, true]:
		var roll_seed := -1
		for candidate in 1000:
			var probe := RandomNumberGenerator.new()
			probe.seed = candidate
			var scheduled := probe.randf() < 0.5
			var threshold_roll := probe.randf()
			var legacy_activation_roll := probe.randf() < 0.5
			if (not scheduled and not expect_flash) or (scheduled and expect_flash and threshold_roll < 0.84 and not legacy_activation_roll):
				roll_seed = candidate
				break
		assert(roll_seed >= 0)
		scene.reality_flash_timer = 0.0
		scene.reality_flash_active = false
		scene.reality_flash_spent = 0.0
		scene.reality_flash_trigger = null
		scene.player.focus_charge = 100.0
		scene.rng.seed = roll_seed
		scene._update_focus(10.5, true)
		assert((scene.reality_flash_timer > 0.0) == expect_flash, "La tirada con un niño debe decidir el destello (esperado: %s)" % expect_flash)
	scene.free()
	print("Godot reality flash tests passed")
	quit()
