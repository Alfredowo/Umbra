extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	# La viñeta replica `.shade` de la web: transparente hasta el 47 % y #070912c7 en las esquinas.
	var material := scene.vignette.material as ShaderMaterial
	assert(material.shader == MainScript.VIGNETTE_SHADER)
	var edge_color: Color = material.get_shader_parameter("edge_color")
	assert(edge_color == MainScript.VIGNETTE_EDGE_COLOR)
	assert(is_equal_approx(edge_color.a, 199.0 / 255.0) and is_equal_approx(edge_color.r, 7.0 / 255.0))
	assert(is_equal_approx(float(material.get_shader_parameter("inner_radius")), 0.47))
	assert(scene.vignette.mouse_filter == Control.MOUSE_FILTER_IGNORE)
	assert(scene.vignette.get_parent() == scene.edge_fog.get_parent(), "Comparte capa con el resto del HUD")
	assert(scene.vignette.get_index() < scene.edge_fog.get_index() and scene.vignette.get_index() < scene.hud_root.get_index(), "Queda debajo de la niebla y del HUD")
	assert(scene.vignette_enabled and scene.vignette.visible)
	scene._set_display_option("vignette", false)
	assert(not scene.vignette.visible)
	scene._set_display_option("vignette", true)
	assert(scene.vignette.visible)
	print("godot_vignette_test: ok")
	quit()
