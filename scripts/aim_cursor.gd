extends Control

const CENTER := Vector2(15.0, 15.0)
const RED := Color("ff2038")

func _draw() -> void:
	var segments := [
		[Vector2(15, 0), Vector2(15, 7)], [Vector2(15, 23), Vector2(15, 30)],
		[Vector2(0, 15), Vector2(7, 15)], [Vector2(23, 15), Vector2(30, 15)]
	]
	for segment in segments:
		draw_line(segment[0], segment[1], Color(RED, 0.3), 5.0, true)
	draw_arc(CENTER, 9.0, 0.0, TAU, 32, Color(RED, 0.3), 3.0, true)
	for segment in segments:
		draw_line(segment[0], segment[1], RED, 2.0, true)
	draw_arc(CENTER, 9.0, 0.0, TAU, 32, RED, 1.0, true)
	draw_circle(CENTER, 2.0, Color.WHITE)
