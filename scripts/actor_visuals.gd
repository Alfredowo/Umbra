extends RefCounted

# Sprite metrics shared by every actor, taken from js/renderer.js so both
# versions draw the same silhouettes at the same anchor.

const LARGE_VEHICLE_SCALE := 1.3
const HELICOPTER_SCALE := 1.37
const VEHICLE_BASE_SIZES := {
	"patrol": Vector2(53, 36),
	"van": Vector2(62, 41),
	"tank": Vector2(48, 58),
	"ufo": Vector2(73, 50)
}
const SPRITE_CENTER_Y := -2.0
const SHADOW_CENTER_Y := 8.0
const PICKUP_WIDE_SIZE := Vector2(42, 34)
const PICKUP_NARROW_SIZE := Vector2(34, 34)
const PICKUP_SHADOW_SIZE := Vector2(35, 14)

static func vehicle_sprite_size(vehicle_type: String) -> Vector2:
	if vehicle_type == "exosuit":
		return Vector2(roundf(45.0 * LARGE_VEHICLE_SCALE), roundf(68.0 * LARGE_VEHICLE_SCALE))
	if vehicle_type == "mech":
		return Vector2(roundf(69.0 * LARGE_VEHICLE_SCALE), roundf(80.0 * LARGE_VEHICLE_SCALE))
	if vehicle_type == "helicopter":
		return Vector2(roundf(76.0 * HELICOPTER_SCALE * 1.08), roundf(66.0 * HELICOPTER_SCALE * 1.08))
	var base: Vector2 = VEHICLE_BASE_SIZES.get(vehicle_type, Vector2(52, 42))
	var scale := 1.4 * 1.15 * (0.9 if vehicle_type == "ufo" else 1.0)
	return Vector2(roundf(base.x * scale), roundf(base.y * scale))

static func vehicle_scale(vehicle_type: String) -> float:
	if vehicle_type in ["exosuit", "mech"]:
		return LARGE_VEHICLE_SCALE
	return HELICOPTER_SCALE if vehicle_type == "helicopter" else 1.15

static func shadow_size(vehicle_type: String) -> Vector2:
	if vehicle_type == "":
		return Vector2(30, 13)
	var scale := vehicle_scale(vehicle_type)
	var width := 73.0
	if vehicle_type == "exosuit":
		width = 56.0
	elif vehicle_type == "mech":
		width = 84.0
	elif vehicle_type == "helicopter":
		width = 82.0 * 1.08
	elif vehicle_type == "ufo":
		width = 82.0
	var height := 19.0
	if vehicle_type == "helicopter":
		height = 24.0
	elif vehicle_type == "exosuit":
		height = 16.0
	elif vehicle_type == "mech":
		height = 22.0
	return Vector2(roundf(width * scale), roundf(height * scale))

static func shadow_rect(size: Vector2) -> Rect2:
	return Rect2(Vector2(-size.x / 2.0, SHADOW_CENTER_Y - size.y / 2.0), size)

static func pedestrian_sprite_rect(size: Vector2) -> Rect2:
	return Rect2(Vector2(-size.x / 2.0, SPRITE_CENTER_Y - size.y / 2.0), size)

static func health_bar_width(vehicle_type: String) -> float:
	if vehicle_type == "":
		return 31.0
	var width := 58.0
	if vehicle_type == "mech":
		width = 77.0
	elif vehicle_type == "helicopter":
		width = 71.0 * 1.08
	elif vehicle_type == "ufo":
		width = 69.0
	elif vehicle_type == "tank":
		width = 65.0
	return roundf(width * vehicle_scale(vehicle_type))

static func health_bar_y(vehicle_type: String) -> float:
	match vehicle_type:
		"mech":
			return -60.0
		"helicopter":
			return -54.0
		"ufo":
			return -45.0
		"tank":
			return -42.0
		"exosuit":
			return -50.0
		"van":
			return -37.0
		"patrol":
			return -33.0
		"":
			return -24.0
	return -41.0

static func draw_health_bar(canvas: CanvasItem, vehicle_type: String, health: int, max_health: int) -> void:
	var width := health_bar_width(vehicle_type)
	var top := health_bar_y(vehicle_type)
	var ratio := clampf(float(health) / float(maxi(1, max_health)), 0.0, 1.0)
	canvas.draw_rect(Rect2(-width / 2.0, top, width, 5.0), Color("111416e8"))
	canvas.draw_rect(Rect2(-width / 2.0 + 1.0, top + 1.0, (width - 2.0) * ratio, 3.0), Color("b86b67"))
	canvas.draw_rect(Rect2(-width / 2.0, top, width, 5.0), Color("e9e1cd77"), false, 0.6)

static func pickup_icon_rect(wide: bool) -> Rect2:
	var size := PICKUP_WIDE_SIZE if wide else PICKUP_NARROW_SIZE
	return Rect2(-size / 2.0, size)

static func pickup_shadow_rect() -> Rect2:
	return Rect2(Vector2(-PICKUP_SHADOW_SIZE.x / 2.0, 1.0), PICKUP_SHADOW_SIZE)
