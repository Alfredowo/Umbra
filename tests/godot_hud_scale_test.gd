extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const PICKUP := preload("res://assets/sprites/pickup-atlas.webp")

func _initialize() -> void:
	assert(is_equal_approx(MainScript.ui_scale_for_window(Vector2i(1280, 720)), 0.5))
	assert(is_equal_approx(MainScript.ui_scale_for_window(Vector2i(1600, 900)), 0.75))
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
	assert(is_equal_approx(MainScript.HUD_SCALE, 1.0))
	assert(scene.hud_root.scale == Vector2(MainScript.HUD_SCALE, MainScript.HUD_SCALE))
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
	assert(scene.hud_root.scale.is_equal_approx(Vector2.ONE * 0.5))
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
