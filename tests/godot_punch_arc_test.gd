extends SceneTree

const Player := preload("res://scripts/player.gd")

func _initialize() -> void:
	# El golpe de puños replica el arco de la web: curva de Bézier de tres capas que barre ±0.34 rad.
	var layers := Player.PUNCH_ARC_LAYERS
	assert(layers.size() == 3)
	assert(layers[0].color == Color("9d6246") and is_equal_approx(layers[0].width, 9.0))
	assert(layers[1].color == Color("d49a5b") and is_equal_approx(layers[1].width, 6.0))
	assert(layers[2].color == Color("ead1a1") and is_equal_approx(layers[2].width, 2.0))
	var points := Player.punch_arc_points(12)
	assert(points.size() == 13)
	assert(points[0] == Vector2(11, -12) and points[12].is_equal_approx(Vector2(11, 12)))
	assert(points[6].x > 18.0, "El arco se abomba hacia delante")
	var capped := Player.punch_arc_capped_points(points, 9.0)
	assert(capped.size() == points.size() and capped[0].distance_to(points[0]) > 4.4 and capped[6] == points[6])
	assert(is_equal_approx(Player.punch_arc_rotation(1.0, 0.0), 1.0 + 0.34))
	assert(is_equal_approx(Player.punch_arc_rotation(1.0, 0.5), 1.0))
	assert(is_equal_approx(Player.punch_arc_rotation(1.0, 1.0), 1.0 - 0.34))
	assert(is_equal_approx(Player.punch_arc_alpha(0.0), 0.0))
	assert(is_equal_approx(Player.punch_arc_alpha(0.5), 0.78))
	assert(is_equal_approx(Player.punch_arc_alpha(1.0), 0.0))
	assert(is_equal_approx(Player.PUNCH_ARC_ORIGIN_OFFSET, 7.0))
	print("Godot punch arc tests passed")
	quit()
