extends RefCounted

static var _opaque_bounds_cache: Dictionary = {}

# [left, top, right, bottom] inclusive, in a 320 x 320 cell; same table as COMBAT_CROPS in js/renderer.js.
const COMBAT_EDGES := [[131, 162, 190, 192], [127, 162, 185, 192], [124, 128, 181, 224], [125, 120, 174, 229], [109, 156, 228, 178], [101, 156, 217, 178], [53, 123, 232, 206], [52, 123, 216, 205], [109, 80, 224, 209], [37, 108, 287, 181], [61, 135, 246, 155], [42, 40, 256, 252], [126, 79, 224, 205], [52, 103, 256, 189], [142, 132, 164, 154], [55, 56, 236, 215]]

static func combat_crop(texture: Texture2D, index: int) -> Rect2i:
	if index < 0 or index >= COMBAT_EDGES.size():
		return Rect2i()
	var edges: Array = COMBAT_EDGES[index]
	var reference := Rect2i(edges[0], edges[1], edges[2] - edges[0] + 1, edges[3] - edges[1] + 1)
	return atlas_scaled_crop(texture, 4, 4, index, Vector2i(320, 320), reference)

static func atlas_region(texture: Texture2D, columns: int, rows: int, index: int) -> Rect2i:
	if columns <= 0 or rows <= 0 or index < 0 or index >= columns * rows:
		return Rect2i()
	var cell_size := Vector2i(floori(float(texture.get_width()) / columns), floori(float(texture.get_height()) / rows))
	if cell_size.x <= 0 or cell_size.y <= 0:
		return Rect2i()
	return Rect2i(Vector2i(index % columns, floori(float(index) / columns)) * cell_size, cell_size)

static func atlas_scaled_crop(texture: Texture2D, columns: int, rows: int, index: int, reference_cell_size: Vector2i, crop: Rect2i) -> Rect2i:
	var cell := atlas_region(texture, columns, rows, index)
	if cell.size.x <= 0 or cell.size.y <= 0 or reference_cell_size.x <= 0 or reference_cell_size.y <= 0:
		return Rect2i()
	var crop_start := Vector2i(floori(float(crop.position.x) * cell.size.x / reference_cell_size.x), floori(float(crop.position.y) * cell.size.y / reference_cell_size.y))
	var crop_end := Vector2i(ceili(float(crop.end.x) * cell.size.x / reference_cell_size.x), ceili(float(crop.end.y) * cell.size.y / reference_cell_size.y))
	var local_crop := Rect2i(crop_start, crop_end - crop_start).intersection(Rect2i(Vector2i.ZERO, cell.size))
	return Rect2i(cell.position + local_crop.position, local_crop.size)

static func opaque_bounds(texture: Texture2D, source_rect: Rect2i) -> Rect2i:
	var cache_key := "%d:%d:%d:%d:%d" % [texture.get_instance_id(), source_rect.position.x, source_rect.position.y, source_rect.size.x, source_rect.size.y]
	if _opaque_bounds_cache.has(cache_key):
		return _opaque_bounds_cache[cache_key]
	var image := texture.get_image()
	if image == null:
		push_error("Cannot read sprite pixels for alpha-bound fitting: %s" % texture.resource_path)
		return Rect2i()
	var region := source_rect.intersection(Rect2i(Vector2i.ZERO, image.get_size()))
	if region.size.x <= 0 or region.size.y <= 0:
		_opaque_bounds_cache[cache_key] = Rect2i()
		return Rect2i()
	var left := region.end.x
	var top := region.end.y
	var right := region.position.x - 1
	var bottom := region.position.y - 1
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			if image.get_pixel(x, y).a * 255.0 <= 16.0:
				continue
			left = mini(left, x)
			top = mini(top, y)
			right = maxi(right, x)
			bottom = maxi(bottom, y)
	var bounds := Rect2i(Vector2i(left, top), Vector2i(right - left + 1, bottom - top + 1)) if right >= left and bottom >= top else Rect2i()
	_opaque_bounds_cache[cache_key] = bounds
	return bounds

static func fitted_rect(source_bounds: Rect2i, destination: Rect2) -> Rect2:
	if source_bounds.size.x <= 0 or source_bounds.size.y <= 0 or destination.size.x <= 0.0 or destination.size.y <= 0.0:
		return Rect2()
	var scale := minf(destination.size.x / float(source_bounds.size.x), destination.size.y / float(source_bounds.size.y))
	var fitted_size := Vector2(source_bounds.size) * scale
	return Rect2(destination.get_center() - fitted_size / 2.0, fitted_size)

static func clipped_fit(source_bounds: Rect2i, destination: Rect2, clip: Rect2) -> Dictionary:
	var fitted := fitted_rect(source_bounds, destination)
	if fitted.size.x <= 0.0 or fitted.size.y <= 0.0:
		return {}
	var visible := fitted.intersection(clip)
	if visible.size.x <= 0.0 or visible.size.y <= 0.0:
		return {}
	var ratio := Vector2(source_bounds.size) / fitted.size
	var source := Rect2(Vector2(source_bounds.position) + (visible.position - fitted.position) * ratio, visible.size * ratio)
	return {"destination": visible, "source": source}
