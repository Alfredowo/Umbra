extends SceneTree

# The web prototype shows about 3.1 children on average around the start point at 1280 x 720;
# this checks that Godot keeps the same density and that wider windows reveal proportionally more.
const RUNS := 60

func _count_visible(scene, view: Vector2) -> int:
	var half := view / 2.0
	var count := 0
	for kid in scene.kids:
		var offset: Vector2 = (kid.global_position - scene.player.global_position).abs()
		if offset.x < half.x and offset.y < half.y:
			count += 1
	return count

func _initialize() -> void:
	var base_total := 0
	var wide_total := 0
	var base_view := Vector2(1280, 720) / 1.7
	var wide_view := Vector2(1920, 1080) / 1.7
	for run in RUNS:
		var scene = load("res://scenes/main.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		scene.rng.seed = run + 1
		scene._start_game()
		base_total += _count_visible(scene, base_view)
		wide_total += _count_visible(scene, wide_view)
		scene.queue_free()
		await process_frame
	var base_average := float(base_total) / RUNS
	var wide_average := float(wide_total) / RUNS
	assert(base_average >= 2.4 and base_average <= 4.2)
	assert(wide_average >= base_average * 1.8)
	print("Godot initial density tests passed")
	quit()
