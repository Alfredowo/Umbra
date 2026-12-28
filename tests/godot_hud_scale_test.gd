extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const PICKUP := preload("res://assets/sprites/pickup-atlas.webp")

func _initialize() -> void:
	assert(is_equal_approx(MainScript.ui_scale_for_window(Vector2i(1280, 720)), 0.8))
	assert(is_equal_approx(MainScript.ui_scale_for_window(Vector2i(1600, 900)), 0.9))
	assert(is_equal_approx(MainScript.ui_scale_for_window(Vector2i(1920, 1080)), 1.0))
	assert(is_equal_approx(MainScript.menu_scale_for_window(Vector2i(1280, 720), 1.0), 1.0))
	assert(is_equal_approx(MainScript.menu_scale_for_window(Vector2i(1600, 900), 1.0), 1.0))
	assert(is_equal_approx(MainScript.menu_scale_for_window(Vector2i(1920, 1080), 1.0), 1.0))
	assert(is_equal_approx(MainScript.menu_scale_for_window(Vector2i(1280, 720), 0.75), 0.75))
	assert(is_equal_approx(MainScript.menu_scale_for_window(Vector2i(1920, 1080), 0.5), 0.5))
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene._set_graphics_setting("resolution_scale", 1.0)
	scene._start_game()
	var player = scene.player

	# Only the vests the player owns are shown.
	player.armor = 0
	scene._process(0.0)
	for icon in scene.armor_icons:
		assert(not icon.visible)
	player.armor = 2
	scene._process(0.0)
	assert(scene.armor_icons[0].visible and scene.armor_icons[1].visible and not scene.armor_icons[2].visible)
	player.armor = 3
	scene._process(0.0)
	for icon in scene.armor_icons:
		assert(icon.visible)
	await process_frame
	var armor_step: float = scene.armor_icons[1].position.x - scene.armor_icons[0].position.x
	assert(armor_step < 36.0 and armor_step >= 24.0, "Los chalecos están más juntos que antes (paso de 39)")
	player.armor = 1
	scene._process(0.0)
	assert(scene.armor_icons[0].visible and not scene.armor_icons[1].visible and not scene.armor_icons[2].visible)

	# The medkit icon comes from the pickup atlas, like the web HUD, and the wave icon is drawn.
	var heal_icon: TextureRect = scene.heals_item.get_child(0)
	var heal_texture: AtlasTexture = heal_icon.texture
	assert(heal_texture.atlas == PICKUP)
	assert(heal_texture.region.position == Vector2(2, 0) * (PICKUP.get_size() / 4))
	var candy_texture: AtlasTexture = scene.candies_item.get_child(0).texture
	assert(candy_texture.atlas == PICKUP)
	assert(scene.waves_item.get_child(0) is Control)
	assert(scene.waves_item.get_child(0).has_method("draw_wave_icon"))

	# Gameplay HUD elements use native control scale to keep text sharp.
	assert(is_equal_approx(MainScript.HUD_SCALE, 1.3), "El HUD es un 30 % más grande")
	assert(MainScript.WEAPON_PANEL_MIN_WIDTH < 226.0, "El panel de armas es más compacto: nombre y munición quedan más cerca")
	scene._start_game(true)
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_panel.get_combined_minimum_size().x < 248.0, "Con todas las armas el panel es más angosto que antes (248)")
	scene._reset_run()
	scene._start_game()
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_panel.get_combined_minimum_size().x <= 200.0, "Con solo los puños el panel se ajusta al contenido")
	scene._reset_run()
	scene._start_game()
	assert(scene.hud_root.scale == Vector2(MainScript.HUD_SCALE, MainScript.HUD_SCALE))
	# Los paneles del HUD conservan la transparencia que tenían antes.
	for panel in [scene.weapon_panel, scene.score_value_label.get_parent().get_parent()]:
		var panel_style: StyleBoxFlat = panel.get_theme_stylebox("panel")
		assert(panel_style.bg_color == MainScript.HUD_PANEL_COLOR and is_equal_approx(panel_style.bg_color.a, 77.0 / 255.0))
		assert(panel_style.border_color == MainScript.HUD_PANEL_BORDER_COLOR)
	# Como `backdrop-filter: blur(4px)` de la web: todos los paneles comparten el sombreador de desenfoque.
	for panel in [scene.vitals_panel, scene.weapon_panel, scene.score_value_label.get_parent().get_parent()]:
		assert(panel.material is ShaderMaterial and panel.material.shader == MainScript.HUD_BLUR_SHADER, "Panel sin desenfoque de fondo")
	assert(scene.weapon_panel.material == scene.vitals_panel.material, "Los paneles comparten un único material")
	# El panel de vitales envuelve corazones, energía y recursos, y queda encima del de armas con 8 px de hueco.
	var vitals_style: StyleBoxFlat = scene.vitals_panel.get_theme_stylebox("panel")
	assert(vitals_style.bg_color == MainScript.HUD_PANEL_COLOR and vitals_style.border_color == MainScript.HUD_PANEL_BORDER_COLOR)
	var vitals_rect := Rect2(scene.vitals_panel.position, scene.vitals_panel.size)
	for content in [scene.vitals_row, scene.energy_bar, scene.resources_row]:
		assert(vitals_rect.encloses(Rect2(content.position, content.get_combined_minimum_size())), "El panel de vitales envuelve su contenido")
	assert(is_equal_approx(scene.weapon_panel.position.y - (vitals_rect.position.y + vitals_rect.size.y), 8.0))
	# Barra de energía de la web: 5 px, pista `#252b39` y extremos rectos.
	assert(scene.energy_bar.custom_minimum_size.y == 5.0)
	var energy_track: StyleBoxFlat = scene.energy_bar.get_theme_stylebox("background")
	assert(energy_track.bg_color == MainScript.ENERGY_TRACK_COLOR and energy_track.corner_radius_top_left == 0)
	# Títulos "ARMAS" y "PUNTOS" con el estilo `.eyebrow` (14 px, letras espaciadas, `#f0ece2`).
	var heading: Label = scene.weapon_panel.get_child(0).get_child(0)
	assert(heading.text == "ARMAS" and heading.get_theme_font_size("font_size") == MainScript.HUD_HEADING_SIZE)
	assert(heading.get_theme_color("font_color") == MainScript.HUD_HEADING_COLOR)
	assert((heading.get_theme_font("font") as FontVariation).spacing_glyph == MainScript.HUD_HEADING_SPACING)
	assert(scene.score_value_label.get_parent().get_child(0).get_theme_font_size("font_size") == MainScript.HUD_HEADING_SIZE)
	# Atajos de arma dentro de una caja de 22 px con borde; la caja de la arma elegida se resalta.
	scene.player.weapon_index = 0
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_shortcut_boxes.size() == scene.weapon_rows.size())
	assert(scene.weapon_shortcut_boxes[0].custom_minimum_size == Vector2(22, 22))
	assert((scene.weapon_shortcut_boxes[0].get_theme_stylebox("panel") as StyleBoxFlat).border_color == MainScript.WEAPON_SHORTCUT_BORDER_ACTIVE)
	assert((scene.weapon_shortcut_boxes[1].get_theme_stylebox("panel") as StyleBoxFlat).border_color == MainScript.WEAPON_SHORTCUT_BORDER)
	assert(scene.weapon_shortcut_labels[0].get_theme_color("font_color") == MainScript.WEAPON_SHORTCUT_TEXT_ACTIVE)
	assert(MainScript.HUD_PANEL_COLOR.a < 0.35, "Los paneles conservan su fondo translúcido")
	assert(scene.hint_panel.get_theme_stylebox("panel").bg_color.a > MainScript.HUD_PANEL_COLOR.a, "Las indicaciones conservan más fondo para leerse")
	assert(is_equal_approx(MainScript.CONTROLS_BACKDROP_COLOR.a, 85.0 / 255.0))
	assert(scene.hud_root.theme.get_color("font_shadow_color", "Label") == MainScript.HUD_TEXT_SHADOW_COLOR)
	assert(scene.hud_root.theme.get_constant("shadow_offset_y", "Label") == MainScript.HUD_TEXT_SHADOW_OFFSET)
	assert(scene.controls_label.get_theme_color("font_shadow_color") == MainScript.HUD_TEXT_SHADOW_COLOR)
	assert(scene.hint_label.get_theme_color("font_shadow_color") == MainScript.HUD_TEXT_SHADOW_COLOR)
	# El texto del HUD se rasteriza a su tamaño final (sobremuestreo = píxeles por unidad) en vez de estirarse y verse borroso.
	assert(scene.hud_root.theme != null and scene.hud_root.theme.default_font == scene.hud_font)
	var window: Window = scene.get_window()
	assert(is_equal_approx(scene.hud_font.oversampling, MainScript.hud_font_oversampling(MainScript.HUD_SCALE, window)))
	assert(scene.hud_font.oversampling >= 1.0)
	assert(is_equal_approx(MainScript.hud_font_oversampling(1.3, window), maxf(1.0, 1.3 * window.content_scale_factor) if window.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED else 1.3))
	var expected_menu_scale := MainScript.menu_scale_for_window(scene.get_window().size, 1.0)
	assert(scene.menu_center.scale.is_equal_approx(Vector2.ONE * expected_menu_scale))
	assert(scene.settings_center.scale.is_equal_approx(Vector2.ONE * expected_menu_scale))
	var view: Vector2 = scene.get_viewport_rect().size
	assert(scene.hud_root.size.is_equal_approx(view / MainScript.HUD_SCALE))
	for item in scene.gameplay_hud:
		assert(item == scene.aim_cursor or scene.hud_root.is_ancestor_of(item))
	assert(not scene.hud_root.is_ancestor_of(scene.aim_cursor))
	assert(scene.hud_root.is_ancestor_of(scene.test_panel))
	assert(scene.hud_root.get_global_rect().size.is_equal_approx(view))

	# Lower internal resolution must not shrink the HUD or cursor on the window.
	scene._set_graphics_setting("resolution_scale", 0.75)
	await process_frame
	assert(is_equal_approx(scene.hud_font.oversampling, maxf(1.0, MainScript.HUD_SCALE * 0.75)), "El sobremuestreo sigue la escala de resolución")
	var scaled_view: Vector2 = scene.get_viewport_rect().size
	var scaled_hud_factor := MainScript.HUD_SCALE * 0.75
	expected_menu_scale = MainScript.menu_scale_for_window(scene.get_window().size, 0.75)
	assert(scene.menu_center.scale.is_equal_approx(Vector2.ONE * expected_menu_scale))
	assert(scene.settings_center.scale.is_equal_approx(Vector2.ONE * expected_menu_scale))
	assert(scene.hud_root.scale.is_equal_approx(Vector2.ONE * scaled_hud_factor))
	assert(scene.hud_root.size.is_equal_approx(scaled_view / scaled_hud_factor))
	assert(scene.hud_root.get_global_rect().size.is_equal_approx(scaled_view))
	assert(scene.aim_cursor.scale.is_equal_approx(Vector2.ONE * 0.75))
	scene._set_graphics_setting("resolution_scale", 0.5)
	await process_frame
	assert(scene.menu_center.scale.is_equal_approx(Vector2.ONE * 0.5))
	assert(scene.settings_center.scale.is_equal_approx(Vector2.ONE * 0.5))
	assert(scene.hud_root.scale.is_equal_approx(Vector2.ONE * MainScript.HUD_SCALE * 0.5))
	assert(scene.hud_root.get_global_rect().size.is_equal_approx(scene.get_viewport_rect().size))
	scene._open_settings()
	await process_frame
	await process_frame
	var settings_scroll: ScrollContainer = scene.settings_center.get_child(0)
	var settings_viewport: Rect2 = scene.get_viewport_rect()
	var settings_rect: Rect2 = settings_scroll.get_global_rect()
	assert(is_equal_approx(scene.settings_center.get_global_rect().get_center().y, settings_viewport.size.y * 0.5))
	assert(settings_rect.position.y >= 0.0)
	assert(settings_rect.end.y <= settings_viewport.size.y)
	scene._set_graphics_setting("resolution_scale", 1.0)

	# The area outside the map keeps the web's apparent tile size (256 px at zoom 1 is about 150 units at zoom 1.7).
	assert(CityWorld.EXTERIOR_FLOOR_TILE == 150.0)
	print("Godot HUD scale tests passed")
	quit()
