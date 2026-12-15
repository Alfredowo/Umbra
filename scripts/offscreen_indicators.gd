extends Node2D

const INDICATOR_MARGIN := 28.0
const GROUP_SIZE := 24.0
const INDICATOR_COLOR := Color("ff786c")

var game: Node

func configure(owner) -> void:
	game = owner

static func group_offscreen_targets(targets: Array[Dictionary], view_center: Vector2, viewport_size: Vector2, zoom: float) -> Array[Dictionary]:
	var half_width := maxf(1.0, viewport_size.x * 0.5 - INDICATOR_MARGIN)
	var half_height := maxf(1.0, viewport_size.y * 0.5 - INDICATOR_MARGIN)
	var grouped: Dictionary = {}
	for target in targets:
		var offset: Vector2 = (target["position"] - view_center) * zoom
		if absf(offset.x) <= half_width and absf(offset.y) <= half_height:
			continue
		var scale := minf(half_width / maxf(1.0, absf(offset.x)), half_height / maxf(1.0, absf(offset.y)))
		var screen_position := viewport_size * 0.5 + offset * scale
		var kind: String = target["type"]
		var key := "%s:%d:%d" % [kind, roundi(screen_position.x / GROUP_SIZE), roundi(screen_position.y / GROUP_SIZE)]
		var group: Dictionary = grouped.get(key, {
			"type": kind,
			"position_sum": Vector2.ZERO,
			"offset_sum": Vector2.ZERO,
			"distance_sum": 0.0,
			"count": 0,
		})
		group["position_sum"] += screen_position
		group["offset_sum"] += offset
		group["distance_sum"] += float(target["distance"])
		group["count"] += 1
		grouped[key] = group
	var result: Array[Dictionary] = []
	for group in grouped.values():
		var count: int = group["count"]
		var average_distance := float(group["distance_sum"]) / count
		result.append({
			"type": group["type"],
			"position": group["position_sum"] / count,
			"angle": Vector2(group["offset_sum"]).angle(),
			"distance": average_distance,
			"alpha": 1.0 - clampf((average_distance - 250.0) / 1500.0, 0.0, 1.0),
			"count": count,
		})
	return result

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	if game == null or not game.started or game.over:
		return
	var camera: Camera2D = game.get_viewport().get_camera_2d()
	if camera == null:
		return
	var viewport_size := get_viewport_rect().size
	var view_center := camera.get_screen_center_position()
	var zoom := camera.zoom.x
	var targets: Array[Dictionary] = []
	for actor in game.police + game.kids:
		if not is_instance_valid(actor) or not actor.visible:
			continue
		targets.append({
			"position": actor.global_position,
			"type": "kid" if game.kids.has(actor) else "enemy",
			"distance": actor.global_position.distance_to(game.player.global_position),
		})
	for group in group_offscreen_targets(targets, view_center, viewport_size, zoom):
		_draw_group(group)

func _draw_group(group: Dictionary) -> void:
	var alpha: float = group["alpha"]
	if alpha <= 0.0:
		return
	var position: Vector2 = group["position"]
	var angle: float = group["angle"]
	draw_set_transform(position + Vector2(1.0, 1.0), angle, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([Vector2(9, 0), Vector2(-5, -5), Vector2(-3, 0), Vector2(-5, 5)]), Color(0.035, 0.043, 0.071, alpha))
	draw_set_transform(position, angle, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([Vector2(9, 0), Vector2(-5, -5), Vector2(-3, 0), Vector2(-5, 5)]), Color(INDICATOR_COLOR, alpha))
	if group["count"] > 1:
		draw_circle(Vector2(-12, 0), 7.0, Color("111522"))
		draw_string(ThemeDB.fallback_font, Vector2(-12, 3), str(group["count"]), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 9, INDICATOR_COLOR)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
