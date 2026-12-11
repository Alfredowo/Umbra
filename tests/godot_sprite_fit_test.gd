extends SceneTree

const SpriteFit := preload("res://scripts/sprite_fit.gd")
const SOLDIER := preload("res://assets/sprites/soldier-walk-sheet.webp")

func _initialize() -> void:
	var image := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	image.fill(Color(1, 1, 1, 0))
	for y in range(1, 7):
		for x in range(2, 6):
			image.set_pixel(x, y, Color.WHITE)
	var texture := ImageTexture.create_from_image(image)
	var content_bounds := SpriteFit.opaque_bounds(texture, Rect2i(0, 0, 8, 8))
	assert(content_bounds == Rect2i(2, 1, 4, 6))
	var fitted := SpriteFit.fitted_rect(content_bounds, Rect2(10, 20, 20, 20))
	assert(fitted.size.is_equal_approx(Vector2(13.333333, 20)))
	assert(fitted.position.is_equal_approx(Vector2(13.333333, 20)))
	assert(SpriteFit.opaque_bounds(texture, Rect2i(8, 8, 2, 2)).size == Vector2i.ZERO)
	var soldier_cell := SpriteFit.atlas_region(SOLDIER, 4, 1, 0)
	assert(soldier_cell.size == Vector2i(SOLDIER.get_width() / 4, SOLDIER.get_height()))
	assert(SpriteFit.atlas_region(SOLDIER, 4, 1, 3).position.x == SOLDIER.get_width() * 3 / 4)
	var small_atlas := ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	assert(SpriteFit.atlas_scaled_crop(small_atlas, 4, 4, 5, Vector2i(2, 2), Rect2i(1, 0, 1, 2)) == Rect2i(3, 2, 1, 2))
	print("Godot sprite fit tests passed")
	quit()
