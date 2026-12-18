extends SceneTree

const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.focus_glow_enabled = true
	scene._start_game()
	var player = scene.player
	scene.focus_active = true
	player.focus_charge = 100.0
	scene._sync_focus_visuals()
	assert(scene.focus_glow.visible)
	assert(scene.focus_glow.material is ShaderMaterial)
	# La pausa congela la escena pero conserva el resplandor de Ultra Instinto activo.
	scene._set_paused(true)
	scene._sync_focus_visuals()
	assert(scene.focus_glow.visible)
	scene._sync_visual_effect_visibility()
	assert(scene.focus_glow.visible)
	scene._set_paused(false)
	assert(scene.focus_glow.visible)
	player.focus_active = true
	player.moving = true
	player.position = Vector2(500.0, 500.0)
	player._update_focus_afterimages(0.01)
	assert(player.afterimages.size() == 1)
	player.position += Vector2(12.0, 0.0)
	player._update_focus_afterimages(0.07)
	assert(player.afterimages.size() == 2)
	assert(player.afterimages[0].color != player.afterimages[1].color)
	assert(player.afterimage_layer != null and player.afterimage_layer.get_parent() == player)
	assert(player.afterimage_layer.show_behind_parent)
	assert(player.afterimage_layer.material is ShaderMaterial)
	assert(player.FOCUS_AFTERIMAGE_ALPHA >= 0.5)
	for trail_color in player.FOCUS_TRAIL_COLORS:
		assert(maxf(trail_color.r, maxf(trail_color.g, trail_color.b)) >= 0.95)
	player.focus_active = false
	player._update_focus_afterimages(1.0)
	assert(player.afterimages.is_empty())
	scene.focus_active = false
	scene._sync_focus_visuals()
	assert(not scene.focus_glow.visible)
	scene.free()
	print("Godot focus visual tests passed")
	quit()
