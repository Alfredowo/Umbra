extends SceneTree

const MainScript := preload("res://scripts/main.gd")
const MainScene := preload("res://scenes/main.tscn")
const PickupScript := preload("res://scripts/weapon_pickup.gd")

func _key(keycode: int) -> InputEventKey:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = keycode
	return event

func _wheel(button: int) -> InputEventMouseButton:
	var event := InputEventMouseButton.new()
	event.pressed = true
	event.button_index = button
	return event

func _pickup(scene: Node, weapon_index: int, ammo_only: bool, amount: int) -> void:
	var pickup = PickupScript.new()
	pickup.configure(scene, weapon_index, ammo_only, amount)
	pickup.position = scene.player.position
	scene.add_child(pickup)
	scene.pickups.append(pickup)
	pickup._process(0.01)

func _initialize() -> void:
	var scene := MainScene.instantiate()
	root.add_child(scene)
	await process_frame
	scene.audio_manager.settings_path = ""
	scene.records.path = ""
	scene._start_game()
	var player = scene.player
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_rows[0].visible and not scene.weapon_rows[1].visible)
	assert(player.is_weapon_selectable(0) and not player.is_weapon_selectable(2))

	_pickup(scene, 1, false, 0)
	_pickup(scene, 2, false, 8)
	_pickup(scene, 3, false, 5)
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_rows[1].visible and scene.weapon_rows[2].visible and scene.weapon_rows[3].visible)
	assert(scene.weapon_flash_labels[2].text == "¡NUEVA!" and scene.weapon_flash_timers[2] > 0.0, "Recoger un arma nueva marca su fila")
	assert(scene.weapon_flash_labels[3].text == "¡NUEVA!")
	_pickup(scene, 2, true, 8)
	assert(scene.weapon_flash_labels[2].text == "+8" and player.ammo[2] == 16)

	player.ammo[3] = 0
	scene.weapon_flash_timers[3] = 0.0
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_rows[3].visible, "El arma sin munición sigue visible en el panel")
	assert(scene.weapon_ammo_labels[3].text == "0" and scene.weapon_ammo_labels[3].get_theme_color("font_color") == Color("d7777c"))
	assert(scene.weapon_name_labels[3].get_theme_color("font_color") == Color("8d8a94"), "Arma vacía atenuada")
	assert(player.owns_weapons[3] and not player.is_weapon_selectable(3), "Sigue en el inventario pero no se puede elegir")
	scene._select_weapon(3)
	assert(player.weapon_index != 3, "Los números no eligen un arma sin munición")
	scene._select_weapon(2)
	assert(player.weapon_index == 2)
	scene._cycle_weapon(1)
	assert(player.weapon_index == 0, "La rueda salta el arma vacía: pistola -> puños")
	scene._cycle_weapon(1)
	assert(player.weapon_index == 1)
	scene._cycle_weapon(1)
	assert(player.weapon_index == 2)
	scene._cycle_weapon(-1)
	scene._cycle_weapon(-1)
	assert(player.weapon_index == 0)
	scene._cycle_weapon(-1)
	assert(player.weapon_index == 2, "Rueda hacia atrás da la vuelta sin pasar por el arma vacía")

	player.ammo[2] = 0
	scene.weapon_flash_timers[2] = 0.0
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_rows[2].visible, "El arma equipada permanece visible aunque se quede sin munición")
	assert(scene.weapon_ammo_labels[2].get_theme_color("font_color") == Color("d7777c"), "Munición agotada en rojo")
	scene._cycle_weapon(1)
	assert(player.weapon_index == 0)
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_rows[2].visible and scene.weapon_rows[3].visible, "Las armas vacías siguen en el panel al cambiar de arma")
	scene._select_weapon(2)
	assert(player.weapon_index == 0, "Un arma vacía no se puede elegir con el número")
	_pickup(scene, 3, true, 5)
	scene._update_weapon_hud(0.0)
	assert(scene.weapon_rows[3].visible and scene.weapon_flash_labels[3].text == "+5", "Al recuperar munición el arma vuelve a poder elegirse")
	assert(player.is_weapon_selectable(3) and scene.weapon_name_labels[3].get_theme_color("font_color") != Color("8d8a94"))
	scene._update_weapon_hud(MainScript.WEAPON_FLASH_DURATION)
	assert(scene.weapon_flash_labels[3].text == "" and is_zero_approx(scene.weapon_flash_timers[3]))
	scene._unhandled_input(_wheel(MOUSE_BUTTON_WHEEL_DOWN))
	assert(player.weapon_index == 1)

	scene._start_game(true)
	scene._update_weapon_hud(0.0)
	for index in 9:
		assert(scene.weapon_rows[index].visible, "La sala de pruebas muestra todas las armas: tienen munición")
	scene.free()
	print("Godot weapon selector tests passed")
	quit()

