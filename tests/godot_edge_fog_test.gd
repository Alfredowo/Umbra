extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const CityWorld := preload("res://scripts/city_world.gd")

func _initialize() -> void:
	assert(is_equal_approx(MainScript.edge_fog_alpha(0.0, 100.0), 0.38), "En el borde: base .04 + fuerza .34")
	assert(is_equal_approx(MainScript.edge_fog_alpha(100.0, 100.0), 0.04))
	assert(is_equal_approx(MainScript.edge_fog_alpha(500.0, 100.0), 0.04), "Lejos del borde queda la base")
	assert(is_equal_approx(MainScript.edge_fog_alpha(50.0, 100.0, 0.5, 0.06), 0.31))
	var center := MainScript.edge_fog_levels(CityWorld.MAP_SIZE / 2.0)
	assert(is_equal_approx(center.x, 0.06) and is_equal_approx(center.y, 0.06) and is_equal_approx(center.z, 0.04) and is_equal_approx(center.w, 0.04))
	var corner := MainScript.edge_fog_levels(Vector2(0, 0))
	assert(is_equal_approx(corner.x, 0.56) and is_equal_approx(corner.z, 0.38) and corner.y < 0.1 and corner.w < 0.1)
	var far_corner := MainScript.edge_fog_levels(CityWorld.MAP_SIZE)
	assert(is_equal_approx(far_corner.y, 0.56) and is_equal_approx(far_corner.w, 0.38) and far_corner.x < 0.1)

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	assert(scene.edge_fog != null and scene.edge_fog.material is ShaderMaterial and scene.edge_fog.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(not scene.edge_fog.visible, "No hay niebla en el menú")
	scene._set_display_option("edge_fog", true)
	scene._set_display_option("reduced_effects", false)
	scene._start_game()
	scene.player.position = Vector2(100, 1500)
	scene._process(0.0)
	assert(scene.edge_fog.visible)
	var material := scene.edge_fog.material as ShaderMaterial
	var edges: Vector4 = material.get_shader_parameter("edges")
	assert(edges.x > edges.y + 0.2, "La niebla se espesa del lado del borde cercano")
	assert(is_equal_approx(float(material.get_shader_parameter("strength")), 1.0))
	scene._set_display_option("reduced_effects", true)
	assert(is_equal_approx(float(material.get_shader_parameter("strength")), 0.55), "Reducir efectos aligera la niebla")
	scene._set_display_option("reduced_effects", false)
	scene._set_display_option("edge_fog", false)
	assert(not scene.edge_fog.visible)
	scene._process(0.0)
	assert(not scene.edge_fog.visible)
	assert(scene.focus_glow_enabled == scene.audio_manager.get_display_option("focus_glow"), "Apagar la niebla no toca otros efectos")
	scene._set_display_option("edge_fog", true)
	assert(scene.edge_fog.visible)
	scene.player.health = 1
	scene.player.take_hit(5)
	scene.on_player_hit()
	scene._process(0.0)
	assert(not scene.edge_fog.visible, "La niebla se oculta al terminar la partida")
	scene.free()
	print("Godot edge fog tests passed")
	quit()
