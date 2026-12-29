extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")

func _initialize() -> void:
	assert(MainScript.get_kid_target_for_enemy_count(0, 0) == 7)
	assert(MainScript.get_kid_target_for_enemy_count(0, 8) < MainScript.get_kid_target_for_enemy_count(0, 0))
	assert(MainScript.get_kid_target_for_enemy_count(0, 56) == 0)
	assert(MainScript.get_kid_target_for_enemy_count(15, 56) == 0)
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._start_game()
	var nearby = scene.kids[0]
	var far = scene.kids[1]
	nearby.position = scene.player.position + Vector2(80, 0)
	far.position = scene.player.position + Vector2(500, 0)
	scene._scare_kids_near(scene.player.position, 150.0, false)
	assert(nearby.fleeing_home and not nearby.retreating_from_player)
	assert(not far.fleeing_home)
	var attacked_child = scene.kids[2]
	attacked_child.position = scene.player.position + Vector2(90, 0)
	var player_fear_child = scene.kids[3]
	player_fear_child.position = scene.player.position + Vector2(100, 0)
	scene._scare_kids_near(scene.player.position, 150.0, true, attacked_child)
	assert(not attacked_child.fleeing_home)
	assert(player_fear_child.fleeing_home and player_fear_child.retreating_from_player)
	attacked_child.health = 2
	scene._apply_attack_damage(attacked_child, 1)
	assert(attacked_child.fleeing_home and attacked_child.retreating_from_player, "El niño atacado también huye del jugador si sobrevive")
	far.position = scene.player.position + Vector2(110, 0)
	far.health = 2
	scene._apply_attack_damage(far, 1, false, true)
	assert(far.fleeing_home and not far.retreating_from_player, "Un niño atacado por un enemigo regresa a casa sin huir del jugador")
	scene.free()
	print("Godot kid fear tests passed")
	quit()
