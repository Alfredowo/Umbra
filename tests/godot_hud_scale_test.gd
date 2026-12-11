extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const PICKUP := preload("res://assets/sprites/pickup-atlas.webp")

func _initialize() -> void:
	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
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

	# Every gameplay HUD element lives in a root scaled up from the base layout.
	assert(MainScript.HUD_SCALE >= 1.2)
	assert(scene.hud_root.scale == Vector2(MainScript.HUD_SCALE, MainScript.HUD_SCALE))
	var view: Vector2 = scene.get_viewport_rect().size
	assert(scene.hud_root.size.is_equal_approx(view / MainScript.HUD_SCALE))
	for item in scene.gameplay_hud:
		assert(item == scene.aim_cursor or scene.hud_root.is_ancestor_of(item))
	assert(not scene.hud_root.is_ancestor_of(scene.aim_cursor))
	assert(scene.hud_root.is_ancestor_of(scene.test_panel))
	assert(scene.hud_root.get_global_rect().size.is_equal_approx(view))

	# The area outside the map keeps the web's apparent tile size (256 px at zoom 1 is about 150 units at zoom 1.7).
	assert(CityWorld.EXTERIOR_FLOOR_TILE == 150.0)
	print("Godot HUD scale tests passed")
	quit()
