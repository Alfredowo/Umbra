extends SceneTree

const PlayerScript := preload("res://scripts/player.gd")
const PoliceScript := preload("res://scripts/police.gd")

func _initialize() -> void:
	var player = PlayerScript.new()
	var behind = PoliceScript.new()
	var near_cop = PoliceScript.new()
	var far_cop = PoliceScript.new()
	player.aim_at(Vector2.RIGHT)
	behind.position = Vector2(-20, 0)
	near_cop.position = Vector2(20, 0)
	far_cop.position = Vector2(34, 0)
	var target = player.start_melee_attack([behind, far_cop, near_cop])
	assert(target == near_cop)
	assert(player.last_attack_started)
	assert(is_equal_approx(player.energy, 92.0))
	assert(is_equal_approx(player.attack_cooldown, 0.34))
	assert(not near_cop.take_damage(1))
	assert(is_equal_approx(near_cop.health, 2.0))
	assert(player.start_melee_attack([near_cop]) == null)
	assert(not player.last_attack_started)
	near_cop.health = 1
	player.attack_cooldown = 0.0
	assert(player.start_melee_attack([near_cop]) == near_cop)
	assert(near_cop.take_damage(1))
	near_cop.vehicle_type = "helicopter"
	near_cop.airborne = true
	near_cop.vehicle_angle = 1.234
	near_cop.apply_attack_push(Vector2.ZERO)
	near_cop._apply_attack_push_motion(0.1)
	assert(is_equal_approx(near_cop.vehicle_angle, 1.234), "El impacto de un ataque del jugador no debe girar el vehículo")
	player.dash_timer = 0.1
	assert(not player.take_hit(1))
	assert(is_equal_approx(player.health, 5.0))
	player.dash_timer = 0.0
	assert(player.take_hit(1))
	assert(not player.take_hit(1))
	assert(is_equal_approx(player.health, 4.0))
	player.free()
	behind.free()
	near_cop.free()
	far_cop.free()
	print("Godot combat tests passed")
	quit()
