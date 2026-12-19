extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	# Título y botones siguen el estilo de la versión web: Arial espaciado, colores y botones de 320 × 58.
	assert(scene.title_label.text == "UMBRA")
	assert(scene.title_label.get_theme_font_size("font_size") == MainScript.MENU_TITLE_SIZE)
	assert(scene.title_label.get_theme_color("font_color") == Color("ede3d0"))
	assert(scene.title_label.get_theme_font("font") is FontVariation)
	assert((scene.title_label.get_theme_font("font") as FontVariation).spacing_glyph > 10)
	assert(scene.action_button.text == "COMENZAR")
	for button in [scene.action_button, scene.test_room_button, scene.records_button, scene.settings_button, scene.exit_button]:
		assert(button.custom_minimum_size == MainScript.MENU_BUTTON_SIZE)
		var normal: StyleBoxFlat = button.get_theme_stylebox("normal")
		assert(normal.corner_radius_top_left == 0 and normal.border_width_left == 1, "Esquinas rectas con borde fino")
		assert(is_equal_approx(normal.bg_color.a, 1.0))
	var primary: StyleBoxFlat = scene.action_button.get_theme_stylebox("normal")
	var secondary: StyleBoxFlat = scene.settings_button.get_theme_stylebox("normal")
	assert(primary.border_color == Color("c49a63") and secondary.border_color == Color("686575"))
	assert(primary.bg_color != secondary.bg_color)
	assert(scene.action_button.get_theme_color("font_color") == Color("f0e4d0"))
	assert(scene.settings_button.get_theme_color("font_color") == Color("e2ddd2"))
	var hover: StyleBoxFlat = scene.action_button.get_theme_stylebox("hover")
	assert(hover.border_color == Color("dfc08d") and hover.bg_color != primary.bg_color)
	var focus: StyleBoxFlat = scene.action_button.get_theme_stylebox("focus")
	assert(not focus.draw_center and focus.expand_margin_left == 3.0, "El foco dibuja un contorno separado como en la web")
	# El fondo del menú inicial es un degradado radial; pausa y derrota usan un velo plano.
	assert(scene.overlay.material is ShaderMaterial)
	var backdrop: ShaderMaterial = scene.overlay.material
	assert(is_equal_approx(backdrop.get_shader_parameter("radial"), 1.0))
	assert(scene.overlay.color == MainScript.MENU_OVERLAY_COLOR)
	scene._start_game()
	scene._set_paused(true)
	assert(is_equal_approx(backdrop.get_shader_parameter("radial"), 0.0))
	assert(scene.title_label.get_theme_font_size("font_size") == MainScript.MENU_SUBTITLE_SIZE)
	scene._return_to_menu()
	assert(is_equal_approx(backdrop.get_shader_parameter("radial"), 1.0) and scene.overlay.color == MainScript.MENU_OVERLAY_COLOR, "Volver al menú restaura el fondo")
	assert(scene.title_label.get_theme_font_size("font_size") == MainScript.MENU_TITLE_SIZE)
	scene.free()
	print("Godot menu style tests passed")
	quit()
