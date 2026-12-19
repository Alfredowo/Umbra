extends SceneTree

const MainScript := preload("res://scripts/main.gd")

func _initialize() -> void:
	assert(ProjectSettings.get_setting("display/window/stretch/mode") == "disabled")
	assert(MainScript.MIN_WINDOW_SIZE == Vector2i(1280, 720))
	assert(MainScript.ui_scale_for_window(Vector2i(1280, 720)) == 0.8, "Ventana 720p: la interfaz y el mundo se reducen poco")
	assert(MainScript.ui_scale_for_window(Vector2i(1600, 900)) == 0.9)
	assert(MainScript.ui_scale_for_window(Vector2i(1280, 720)) > 0.5, "Antes se reducía a la mitad")
	assert(MainScript.ui_scale_for_window(Vector2i(800, 450)) == 0.7, "El mínimo es 0.7")
	assert(MainScript.ui_scale_for_window(Vector2i(1920, 1080)) == 1.0)
	assert(MainScript.ui_scale_for_window(Vector2i(2560, 1440)) == 1.25)
	assert(MainScript.ui_scale_for_window(Vector2i(3840, 2160)) == 2.0)
	assert(MainScript.ui_scale_for_window(Vector2i(3840, 1080)) == 1.0)
	assert(MainScript.toggled_window_mode(DisplayServer.WINDOW_MODE_WINDOWED) == DisplayServer.WINDOW_MODE_FULLSCREEN)
	assert(MainScript.toggled_window_mode(DisplayServer.WINDOW_MODE_FULLSCREEN) == DisplayServer.WINDOW_MODE_WINDOWED)
	assert(MainScript.toggled_window_mode(DisplayServer.WINDOW_MODE_MAXIMIZED) == DisplayServer.WINDOW_MODE_FULLSCREEN)

	var limits := MainScript.camera_limit_rect(Vector2(1129, 635))
	assert(limits.position == Vector2i(-282, -158))
	assert(limits.end == Vector2i(5252 + 282, 3972 + 158))
	var wide := MainScript.camera_limit_rect(Vector2(10000, 8000))
	assert(wide.position == Vector2i(-int(CityWorld.EXTERIOR_MARGIN), -int(CityWorld.EXTERIOR_MARGIN)))

	var scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	await process_frame
	var camera: Camera2D = scene.player.get_node("Camera2D")
	var view: Vector2 = scene.get_viewport_rect().size / camera.zoom
	var expected := MainScript.camera_limit_rect(view)
	assert(camera.limit_left == expected.position.x)
	assert(camera.limit_top == expected.position.y)
	assert(camera.limit_right == expected.end.x)
	assert(camera.limit_bottom == expected.end.y)
	# The visible outside strip must always be covered by drawn exterior ground.
	var outside := CityWorld.exterior_ground_rect()
	assert(outside.position.x <= expected.position.x and outside.position.y <= expected.position.y)
	assert(outside.end.x >= expected.end.x and outside.end.y >= expected.end.y)
	# El límite del mapa termina en la calle y después solo hay piso: no existe una calle exterior extra.
	var map_rect := Rect2(Vector2.ZERO, CityWorld.MAP_SIZE)
	assert(CityWorld.terminal_street_rects().all(func(rect: Rect2) -> bool: return rect.end.x <= map_rect.end.x + 0.01 and rect.end.y <= map_rect.end.y + 0.01))
	assert(is_equal_approx(CityWorld.terminal_street_rects()[0].end.x, map_rect.end.x))
	assert(is_equal_approx(CityWorld.terminal_street_rects()[1].end.y, CityWorld.CITY_GRID_SIZE.y + CityWorld.STREET_WIDTH))
	assert(outside.encloses(map_rect) and outside.end.x > map_rect.end.x and outside.end.y > map_rect.end.y)
	assert(CityWorld.EXTERIOR_FLOOR.resource_path.ends_with("night-paving-tile.webp"))
	assert(CityWorld.ASPHALT.resource_path.ends_with("autumn-asphalt-tile.webp"))
	assert(CityWorld.asphalt_rect() == Rect2(0, 0, 5252, 3972))
	assert(CityWorld.sidewalk_piece_is_inside_map(Rect2(5088, 100, 32, 200)))
	assert(CityWorld.sidewalk_piece_is_inside_map(Rect2(5220, 100, 32, 200)))
	assert(CityWorld.sidewalk_piece_is_inside_map(Rect2(100, 3940, 200, 32)))
	assert(not CityWorld.sidewalk_piece_is_inside_map(Rect2(5384, 100, 32, 200)))
	print("Godot display tests passed")
	quit()
