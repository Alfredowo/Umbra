extends SceneTree

const MainScene := preload("res://scenes/main.tscn")
const PoliceScript := preload("res://scripts/police.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const BloodEffectScript := preload("res://scripts/blood_effect.gd")

func _initialize() -> void:
	var effect := BloodEffectScript.new()
	effect.configure(Color("#a92f3e"))
	assert(effect.splatter_color == Color("#a92f3e"))
	assert(effect.particle_count == 12)
	effect.configure(Color("#67ed70"))
	assert(effect.splatter_color == Color("#67ed70"))
	effect.free()

	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene._set_display_option("blood_effects", true)
	scene._start_game()
	var troop = PoliceScript.new()
	troop.configure_rank("alienTroop")
	troop.game = scene
	troop.position = scene.player.position + Vector2.RIGHT * 200.0
	scene.add_child(troop)
	scene.police.append(troop)
	scene._apply_attack_damage(troop, 1)
	var effects := scene.get_children().filter(func(child: Node) -> bool: return child is BloodEffectScript)
	assert(effects.size() == 0, "Spawn protection must not create blood")
	troop.spawn_protection = 0.0
	scene._apply_attack_damage(troop, 1)
	effects = scene.get_children().filter(func(child: Node) -> bool: return child is BloodEffectScript)
	assert(effects.size() == 1)
	assert(effects[0].splatter_color == Color("#67ed70"))
	assert(effects[0].z_index == troop.z_index + 1)
	var pedestrian = PoliceScript.new()
	pedestrian.game = scene
	pedestrian.position = scene.player.position + Vector2.LEFT * 200.0
	scene.add_child(pedestrian)
	scene.police.append(pedestrian)
	scene._apply_attack_damage(pedestrian, 1)
	effects = scene.get_children().filter(func(child: Node) -> bool: return child is BloodEffectScript)
	assert(effects.size() == 2)
	assert(effects[1].splatter_color == Color("#a92f3e"))
	var kid = KidScript.new()
	kid.game = scene
	kid.position = scene.player.position + Vector2.UP * 200.0
	scene.add_child(kid)
	scene.kids.append(kid)
	scene._apply_attack_damage(kid, 1)
	effects = scene.get_children().filter(func(child: Node) -> bool: return child is BloodEffectScript)
	assert(effects.size() == 3)
	assert(effects[2].splatter_color == Color("#a92f3e"))
	scene._set_display_option("blood_effects", false)
	var another_kid = KidScript.new()
	another_kid.game = scene
	another_kid.position = scene.player.position + Vector2.DOWN * 200.0
	scene.add_child(another_kid)
	scene.kids.append(another_kid)
	scene._apply_attack_damage(another_kid, 1)
	effects = scene.get_children().filter(func(child: Node) -> bool: return child is BloodEffectScript)
	assert(effects.size() == 3, "Blood can be disabled without affecting other effects")
	scene.free()
	print("Godot blood effect tests passed")
	quit()
