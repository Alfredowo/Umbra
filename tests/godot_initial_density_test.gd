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
	var saw_group_of_three := false
	var base_view := Vector2(1280, 720) / 1.7
	var wide_view := Vector2(1920, 1080) / 1.7
	for run in RUNS:
		var scene = load("res://scenes/main.tscn").instantiate()
		root.add_child(scene)
		await process_frame
		scene.rng.seed = run + 1
		scene._start_game()
		var groups_per_block := {}
		for kid in scene.kids:
			var building_rect: Rect2 = kid.visit_building["rect"]
			var block := Vector2i(floori(building_rect.position.x / scene.city.BLOCK_SIZE), floori(building_rect.position.y / scene.city.BLOCK_SIZE))
			groups_per_block[block] = groups_per_block.get(block, 0) + (1 if kid.group_leader else 0)
			if kid.group_leader and kid.group_state.get("members", []).size() == 3:
				saw_group_of_three = true
		for block in scene.city.buildings_by_block:
			assert(groups_per_block.get(block, 0) >= 2, "Cada cuadra debe iniciar con al menos dos grupos: %s" % block)
		base_total += _count_visible(scene, base_view)
		wide_total += _count_visible(scene, wide_view)
		scene.queue_free()
		await process_frame
	var base_average := float(base_total) / RUNS
	var wide_average := float(wide_total) / RUNS
	assert(base_average >= 4.8 and base_average <= 8.4)
	assert(wide_average >= base_average * 1.8)
	assert(saw_group_of_three, "La población inicial debe incluir un grupo de tres niños")
	print("Godot initial density tests passed")
	quit()
