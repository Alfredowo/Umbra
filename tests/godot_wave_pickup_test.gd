extends SceneTree

const WeaponPickup := preload("res://scripts/weapon_pickup.gd")

func _initialize() -> void:
	# El icono de onda se centra en el punto de recogida, como el resto de pickups.
	assert(WeaponPickup.WAVE_ICON_CENTER == Vector2.ZERO)
	assert(WeaponPickup.wave_charge_center(0.0) == Vector2.ZERO)
	assert(WeaponPickup.wave_charge_center(3.5) == Vector2(0.0, 3.5))
	assert(WeaponPickup.wave_charge_center(-4.0) == Vector2(0.0, -4.0))
	assert(is_equal_approx(WeaponPickup.WAVE_OUTER_RADIUS, 10.0))
	assert(is_equal_approx(WeaponPickup.WAVE_INNER_RADIUS, 6.0))
	assert(is_equal_approx(WeaponPickup.WAVE_CORE_RADIUS, 2.5))
	# La opacidad es constante, como en el prototipo web.
	assert(is_equal_approx(WeaponPickup.wave_charge_alpha(0.0), WeaponPickup.wave_charge_alpha(1.7)))
	# El resplandor lila del prototipo se dibuja con arcos translúcidos más anchos y se omite al reducir efectos.
	var glow := WeaponPickup.wave_glow_layers(false)
	assert(glow.size() >= 2)
	for layer in glow:
		assert(layer.width > 2.5 and layer.alpha > 0.0 and layer.alpha < 0.5)
	assert(WeaponPickup.wave_glow_layers(true).is_empty())
	# El pickup configurado como carga de onda usa el tipo y la bandera esperados.
	var pickup := WeaponPickup.new()
	pickup.configure_wave_charge(null)
	assert(pickup.is_wave_charge and pickup.pickup_type == "waveCharge")
	pickup.free()
	print("Godot wave pickup tests passed")
	quit()
