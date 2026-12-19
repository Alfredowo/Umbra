extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	# Indicadores centrales: panel con título y una barra de 5 px, sin porcentaje ni texto de estado.
	assert(scene.boost_title.text == "FRENESÍ" and scene.focus_title.text == "ULTRA INSTINTO")
	assert(scene.boost_panel.material is ShaderMaterial and scene.focus_panel.material is ShaderMaterial, "Los paneles desenfocan el fondo")
	assert(scene.boost_bar.custom_minimum_size.y == 5.0 and scene.focus_bar.custom_minimum_size.y == 5.0)
	for panel in [scene.boost_panel, scene.focus_panel]:
		var texts := 0
		for label in panel.find_children("*", "Label", true, false):
			texts += 1
		assert(texts == 1, "Cada panel solo tiene el texto de su título")
	scene._start_game()
	scene.player.boost_timer = 5.0
	scene.player.focus_charge = 40.0
	await process_frame
	assert(scene.boost_panel.visible and scene.focus_holder.visible)
	scene.player.boost_timer = 0.0
	scene.player.focus_charge = 0.0
	await process_frame
	assert(not scene.boost_panel.visible and not scene.focus_holder.visible)
	# Con Ultra Instinto activo el título y la barra cambian al lila claro de `.focus-meter.active`.
	scene.player.focus_charge = 60.0
	scene.player.focus_active = true
	scene._sync_focus_meter_style()
	assert(scene.focus_title.get_theme_color("font_color") == MainScript.FOCUS_TITLE_ACTIVE_COLOR)
	assert((scene.focus_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color == MainScript.FOCUS_FILL_ACTIVE_COLOR)
	scene.player.focus_active = false
	scene._sync_focus_meter_style()
	assert(scene.focus_title.get_theme_color("font_color") == MainScript.FOCUS_TITLE_COLOR)
	# Vibración de recurso lleno: sigue los fotogramas de la web durante 0.48 s y luego se detiene.
	assert(MainScript.full_resource_shake(0.0) == Vector2.ZERO)
	assert(MainScript.full_resource_shake(MainScript.FULL_RESOURCE_FEEDBACK_DURATION) == Vector2.ZERO, "El primer fotograma está en reposo")
	var sample := MainScript.full_resource_shake(MainScript.FULL_RESOURCE_FEEDBACK_DURATION - 0.12 * MainScript.FULL_RESOURCE_SHAKE_DURATION - 0.0001)
	assert(sample.x < -1.0 and sample.y < 0.0, "A los 12 % se desplaza a la izquierda y gira")
	assert(MainScript.full_resource_shake(MainScript.FULL_RESOURCE_FEEDBACK_DURATION - MainScript.FULL_RESOURCE_SHAKE_DURATION - 0.01) == Vector2.ZERO)
	var armor_before: Vector2 = scene.armor_row.position
	scene.armor_feedback_timer = MainScript.FULL_RESOURCE_FEEDBACK_DURATION - 0.05
	scene._update_full_resource_feedback(0.0)
	assert(scene.armor_row.position != armor_before or scene.armor_row.rotation_degrees != 0.0, "Los chalecos vibran")
	scene.focus_feedback_timer = MainScript.FULL_RESOURCE_FEEDBACK_DURATION - 0.05
	scene._update_full_resource_feedback(0.0)
	assert(scene.focus_panel.offset_left != 0.0 or scene.focus_panel.rotation_degrees != 0.0, "La barra de Ultra Instinto vibra")
	scene.armor_feedback_timer = 0.0
	scene.focus_feedback_timer = 0.0
	scene._update_full_resource_feedback(0.0)
	assert(scene.armor_row.position == armor_before and is_zero_approx(scene.armor_row.rotation_degrees))
	assert(is_zero_approx(scene.focus_panel.offset_left) and is_zero_approx(scene.focus_panel.rotation_degrees))
	# Pausa: «NOCHE EN PAUSA», el texto de la web y un velo plano casi transparente.
	scene._set_paused(true)
	assert(scene.eyebrow_label.visible and scene.eyebrow_label.text == "NOCHE EN PAUSA")
	assert(scene.help_label.text == "Pulsa ESC o P para continuar")
	assert(scene.overlay.color == MainScript.PAUSE_OVERLAY_COLOR)
	scene._set_paused(false)
	scene._return_to_menu()
	assert(not scene.eyebrow_label.visible and not scene.final_score_panel.visible)
	assert((scene.overlay.material as ShaderMaterial).get_shader_parameter("center_color") == MainScript.MENU_CENTER_COLOR, "El menú recupera su degradado")
	# Barra de controles: teclas ámbar y degradado oscuro detrás.
	assert(scene.controls_label.text.contains("[color=#f1d39d]"))
	assert(scene.controls_label.get_node("ControlsBackdrop").show_behind_parent)
	assert(MainScript.controls_bbcode([["A", "UNO"], ["B", "DOS"]]).begins_with("[center]"))
	# Reloj de 18 px y paneles de ajustes y sala de pruebas con borde ámbar.
	assert(scene.clock_label.get_theme_font_size("font_size") == 18 and scene.clock_label.get_theme_color("font_color") == MainScript.CLOCK_COLOR)
	assert((scene.test_panel.get_theme_stylebox("panel") as StyleBoxFlat).border_color == MainScript.DIALOG_PANEL_BORDER_COLOR)
	assert(scene.settings_screen.color == Color("0d1018ed") and scene.settings_screen.material is ShaderMaterial)
	print("godot_power_indicators_test: ok")
	quit()
