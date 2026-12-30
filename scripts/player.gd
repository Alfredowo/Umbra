extends Node2D

const CityWorld = preload("res://scripts/city_world.gd")
class AfterimageLayer extends Node2D:
	var player

	func _draw() -> void:
		if player != null:
			player.draw_afterimages(self)

const SpriteFit := preload("res://scripts/sprite_fit.gd")
const HERO := preload("res://assets/sprites/hero-walk-sheet.webp")
const COMBAT_EFFECTS := preload("res://assets/sprites/combat-effects-atlas.webp")

const WALK_SPEED := 243.0
const DASH_SPEED := 690.0
const DASH_DURATION := 0.19
const DASH_ENERGY_COST := 23.0
const NORMAL_DASH_AFTERIMAGE_DISTANCES := [54.0, 36.0, 18.0]
const NORMAL_DASH_AFTERIMAGE_OPACITIES := [0.24, 0.37, 0.50]
const ENERGY_REGEN_RATE := 15.0
const FIST_ENERGY_COST := 8.0
const BOOST_DURATION := 14.0
const BOOST_MULTIPLIER := 1.25
const BOOST_ENERGY_COST_MULTIPLIER := 0.8
const AUTO_AIM_SPEED_MULTIPLIER := 0.85
const FOCUS_AFTERIMAGE_LIFETIME := 1.0
const FOCUS_AFTERIMAGE_INTERVAL := 0.07
# Misma opacidad inicial que la versión web (`.28` en advanceUltraInstinctAfterimages).
const FOCUS_AFTERIMAGE_ALPHA := 0.28
# Brillo de la silueta de la estela El shader ahora parte del tinte puro y no del sprite oscuro del héroe,
# que dejaba las estelas apagadas; la silueta ronda el color pleno y la luminancia solo añade relieve.
const FOCUS_AFTERIMAGE_BASE_BRIGHTNESS := 0.45
const FOCUS_AFTERIMAGE_LUMINANCE_GAIN := 1.6
const FOCUS_AFTERIMAGE_GLOW := 0.0
const AFTERIMAGE_SHADER := preload("res://shaders/afterimage_tint.gdshader")
const UI_ATLAS := preload("res://assets/sprites/game-ui-atlas.webp")
const FOCUS_TRAIL_COLORS := [Color(0.34, 0.92, 1.0), Color(0.34, 0.52, 1.0), Color(0.66, 0.4, 1.0), Color(1.0, 0.34, 0.76)]
const FIST_RANGE := 43.0
const FIST_COOLDOWN := 0.34
const FIST_ANIMATION_DURATION := 0.16
const KNIFE_RANGE := 65.0
const KNIFE_DAMAGE := 2
const KNIFE_COOLDOWN := 0.38
const KNIFE_ANIMATION_DURATION := 0.28
const KNIFE_SLASH_SCALE := 1.8
const KNIFE_SLASH_OFFSET := 26.0
const HIT_INVULNERABILITY := 1.1
const HIT_FLASH_STEP_MSEC := 50
const HIT_FLASH_PERIOD_STEPS := 6
const HIT_FLASH_HIDE_FROM_STEP := 4
const MAX_HEALTH := 5
const VEST_DURABILITY := 3
const FOOT_OFFSET := 12.0
const COLLISION_RADIUS := 5.0
const FRAME_DURATION := 0.11
const STEALTH_BUBBLE_RADIUS := 27.0
const STEALTH_BUBBLE_COLOR := Color("bdbdbd")

var city_world
var active := false
var has_moved := false
var facing := Vector2.DOWN
var last_move := Vector2.DOWN
var animation_time := 0.0
var moving := false
var energy := 100.0
var energy_regen_delay := 0.0
var energy_spent_this_step := false
var candies := 0
var boost_timer := 0.0
var focus_charge := 0.0
var focus_active := false
var auto_aim_active := false
var afterimage_capture_timer := 0.0
var afterimage_next_color := 0
var afterimages: Array[Dictionary] = []
var afterimage_layer: Node2D
var dash_timer := 0.0
var dash_direction := Vector2.DOWN
var health := MAX_HEALTH
var armor := 0
var heals := 0
var last_hit_absorbed := false
var invulnerability_timer := 0.0
var attack_cooldown := 0.0
var attack_timer := 0.0
var attack_animation_duration := FIST_ANIMATION_DURATION
var attack_weapon := 0
var attack_facing := Vector2.DOWN
var last_attack_damage := 1
var last_attack_started := false
var weapon_index := 0
var owns_weapons: Array[bool] = [true, false, false, false, false, false, false, false, false]
var ammo: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
var ufo_waves := 0
var stealth_charges := 0
var stealth_timer := 0.0
var aim_direction := Vector2.DOWN
var movement_keys := {"move_up": KEY_W, "move_left": KEY_A, "move_down": KEY_S, "move_right": KEY_D}
var boost_aura_enabled := true

# Dirección pedida con las teclas de movimiento configuradas; `is_pressed` permite simular teclas en pruebas.
func read_input_direction(is_pressed: Callable = Callable()) -> Vector2:
	var pressed := func(action: String) -> bool:
		var keycode: int = int(movement_keys[action])
		return bool(is_pressed.call(keycode)) if is_pressed.is_valid() else Input.is_key_pressed(keycode)
	return Vector2(
		int(pressed.call("move_right")) - int(pressed.call("move_left")),
		int(pressed.call("move_down")) - int(pressed.call("move_up"))
	).normalized()

func aim_at(world_position: Vector2) -> void:
	var direction := world_position - global_position
	if direction.length_squared() <= 0.0001:
		return
	aim_direction = direction.normalized()
	facing = aim_direction

# Un arma se puede elegir con la rueda o los números si es cuerpo a cuerpo o conserva munición.
func is_weapon_selectable(index: int) -> bool:
	if index < 0 or index >= owns_weapons.size() or not owns_weapons[index]:
		return false
	return index < 2 or ammo[index] > 0

func select_weapon(index: int) -> bool:
	if index >= 0 and index < owns_weapons.size() and owns_weapons[index]:
		weapon_index = index
		return true
	return false

func current_weapon_name() -> String:
	match weapon_index:
		1:
			if owns_weapons[1]:
				return "NAVAJA"
		2:
			if owns_weapons[2]:
				return "PISTOLA · %d" % ammo[2]
		3:
			if owns_weapons[3]:
				return "ESCOPETA · %d" % ammo[3]
		4:
			if owns_weapons[4]:
				return "BAZUCA · %d" % ammo[4]
		5:
			if owns_weapons[5]:
				return "GRANADAS · %d" % ammo[5]
		6:
			if owns_weapons[6]:
				return "AMETRALLADORA · %d" % ammo[6]
		7:
			if owns_weapons[7]:
				return "RAYO LÁSER · %d" % ammo[7]
		8:
			if owns_weapons[8]:
				return "LANZALLAMAS · %d" % ammo[8]
	return "PUÑOS"

func start_pistol_attack() -> bool:
	if not owns_weapons[2] or ammo[2] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[2] -= 1
	attack_cooldown = 0.52
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 2
	last_attack_damage = 2
	last_attack_started = true
	return true

func start_shotgun_attack() -> bool:
	if not owns_weapons[3] or ammo[3] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[3] -= 1
	attack_cooldown = 0.9
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 3
	last_attack_damage = 1
	last_attack_started = true
	return true

func start_machinegun_attack() -> bool:
	if not owns_weapons[6] or ammo[6] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[6] -= 1
	attack_cooldown = 0.105
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 6
	last_attack_damage = 2
	last_attack_started = true
	return true

func start_bazooka_attack() -> bool:
	if not owns_weapons[4] or ammo[4] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[4] -= 1
	attack_cooldown = 1.05
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 4
	last_attack_damage = 10
	last_attack_started = true
	return true

func start_grenade_attack() -> bool:
	if not owns_weapons[5] or ammo[5] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[5] -= 1
	attack_cooldown = 0.75
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 5
	last_attack_damage = 8
	last_attack_started = true
	return true

func start_laser_attack() -> bool:
	if not owns_weapons[7] or ammo[7] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[7] -= 1
	attack_cooldown = 0.3
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 7
	last_attack_damage = 2
	last_attack_started = true
	return true

func start_flamethrower_attack() -> bool:
	if not owns_weapons[8] or ammo[8] <= 0 or attack_cooldown > 0.0:
		return false
	ammo[8] -= 1
	attack_cooldown = 0.1
	attack_timer = FIST_ANIMATION_DURATION
	attack_animation_duration = FIST_ANIMATION_DURATION
	attack_weapon = 8
	last_attack_damage = 1
	last_attack_started = true
	return true

func start_melee_attack(targets: Array) -> Node2D:
	last_attack_started = false
	var use_knife := weapon_index == 1 and owns_weapons[1]
	var range := KNIFE_RANGE if use_knife else FIST_RANGE
	var cooldown := KNIFE_COOLDOWN if use_knife else FIST_COOLDOWN
	var damage := KNIFE_DAMAGE if use_knife else 1
	var animation_duration := KNIFE_ANIMATION_DURATION if use_knife else FIST_ANIMATION_DURATION
	var energy_cost := current_melee_energy_cost()
	if attack_cooldown > 0.0 or energy <= 0.0:
		return null
	energy = maxf(0.0, energy - energy_cost)
	energy_spent_this_step = true
	energy_regen_delay = 0.8 if energy <= 0.0 else 0.2
	attack_cooldown = cooldown
	attack_timer = animation_duration
	attack_animation_duration = animation_duration
	attack_weapon = 1 if use_knife else 0
	attack_facing = facing
	last_attack_damage = damage
	last_attack_started = true
	var target: Node2D
	var best_distance := range
	for candidate in targets:
		if not is_instance_valid(candidate) or candidate.get("health") == null or candidate.health <= 0 or candidate.get("intangible") == true:
			continue
		var offset: Vector2 = candidate.global_position - global_position
		var distance := offset.length()
		if distance >= best_distance or distance <= 0.0:
			continue
		if offset.normalized().dot(aim_direction) <= -0.05:
			continue
		target = candidate
		best_distance = distance
	return target

func take_hit(damage: int) -> bool:
	last_hit_absorbed = false
	if damage <= 0 or invulnerability_timer > 0.0 or dash_timer > 0.0 or health <= 0:
		return false
	invulnerability_timer = HIT_INVULNERABILITY
	if armor > 0:
		armor -= 1
		last_hit_absorbed = true
		return true
	health = maxi(0, health - damage)
	if health <= 0:
		armor = 0
	return true

static func is_hit_sprite_hidden(ticks_msec: int) -> bool:
	return wrapi(floori(float(ticks_msec) / HIT_FLASH_STEP_MSEC), 0, HIT_FLASH_PERIOD_STEPS) >= HIT_FLASH_HIDE_FROM_STEP

func heal(amount: int) -> int:
	if amount <= 0 or health <= 0:
		return 0
	var restored := mini(amount, MAX_HEALTH - health)
	health += restored
	return restored

func try_start_dash() -> bool:
	if energy <= 0.0 or dash_timer > 0.0:
		return false
	energy = maxf(0.0, energy - current_dash_energy_cost())
	energy_spent_this_step = true
	energy_regen_delay = 0.8 if energy <= 0.0 else 0.2
	dash_direction = last_move.normalized() if last_move.length_squared() > 0.0 else Vector2.DOWN
	dash_timer = DASH_DURATION
	return true

func update_dash_direction(direction: Vector2) -> void:
	if dash_timer > 0.0 and direction.length_squared() > 0.0:
		dash_direction = direction.normalized()

func regenerate_energy(delta: float) -> void:
	if energy_spent_this_step:
		energy_spent_this_step = false
		return
	if energy_regen_delay > 0.0:
		energy_regen_delay = maxf(0.0, energy_regen_delay - delta)
		return
	energy = minf(100.0, energy + current_energy_regen_rate() * delta)

func current_walk_speed() -> float:
	var boost_multiplier := BOOST_MULTIPLIER if boost_timer > 0.0 else 1.0
	var aim_multiplier := AUTO_AIM_SPEED_MULTIPLIER if auto_aim_active else 1.0
	return WALK_SPEED * boost_multiplier * aim_multiplier

func current_dash_speed() -> float:
	var boost_multiplier := BOOST_MULTIPLIER if boost_timer > 0.0 else 1.0
	var aim_multiplier := AUTO_AIM_SPEED_MULTIPLIER if auto_aim_active else 1.0
	return DASH_SPEED * boost_multiplier * aim_multiplier

func current_energy_regen_rate() -> float:
	return 40.0 if boost_timer > 0.0 else ENERGY_REGEN_RATE

func current_melee_energy_cost() -> float:
	return FIST_ENERGY_COST * BOOST_ENERGY_COST_MULTIPLIER if boost_timer > 0.0 else FIST_ENERGY_COST

func current_dash_energy_cost() -> float:
	return DASH_ENERGY_COST * BOOST_ENERGY_COST_MULTIPLIER if boost_timer > 0.0 else DASH_ENERGY_COST

static func movement_facing_row(direction: Vector2) -> int:
	var row := 0 if direction.y >= 0.0 else 3
	if absf(direction.x) >= 0.1:
		row = 1 if direction.x < 0.0 else 2
	return row

func visual_facing_row() -> int:
	var direction: Vector2 = dash_direction if dash_timer > 0.0 else last_move
	return movement_facing_row(direction)

func _update_focus_afterimages(delta: float) -> void:
	for index in range(afterimages.size() - 1, -1, -1):
		var image: Dictionary = afterimages[index]
		image["remaining"] = float(image["remaining"]) - delta
		if image["remaining"] <= 0.0:
			afterimages.remove_at(index)
		else:
			afterimages[index] = image
	if not focus_active or not moving:
		return
	afterimage_capture_timer -= delta
	if afterimage_capture_timer > 0.0:
		return
	var direction: Vector2 = dash_direction if dash_timer > 0.0 else last_move
	var row := 0 if direction.y >= 0.0 else 3
	if absf(direction.x) >= 0.1:
		row = 1 if direction.x < 0.0 else 2
	afterimages.append({
		"position": global_position,
		"row": row,
		"frame": int(animation_time / FRAME_DURATION) % 4,
		"color": FOCUS_TRAIL_COLORS[afterimage_next_color % FOCUS_TRAIL_COLORS.size()],
		"remaining": FOCUS_AFTERIMAGE_LIFETIME
	})
	afterimage_next_color += 1
	afterimage_capture_timer = FOCUS_AFTERIMAGE_INTERVAL

func _ready() -> void:
	if city_world == null:
		city_world = get_node("../City")
	afterimage_layer = AfterimageLayer.new()
	afterimage_layer.player = self
	afterimage_layer.show_behind_parent = true
	afterimage_layer.material = ShaderMaterial.new()
	afterimage_layer.material.shader = AFTERIMAGE_SHADER
	afterimage_layer.material.set_shader_parameter("base_brightness", FOCUS_AFTERIMAGE_BASE_BRIGHTNESS)
	afterimage_layer.material.set_shader_parameter("luminance_gain", FOCUS_AFTERIMAGE_LUMINANCE_GAIN)
	afterimage_layer.material.set_shader_parameter("glow", FOCUS_AFTERIMAGE_GLOW)
	add_child(afterimage_layer)

static func knife_slash_rect() -> Rect2:
	var size := Vector2(74.0, 88.0) / 1.7 * KNIFE_SLASH_SCALE
	return Rect2(-size / 2.0, size)

static func punch_arc_point(t: float) -> Vector2:
	var p0 := Vector2(11, -12)
	var p1 := Vector2(23, -8)
	var p2 := Vector2(23, 8)
	var p3 := Vector2(11, 12)
	var u := 1.0 - t
	return u * u * u * p0 + 3.0 * u * u * t * p1 + 3.0 * u * t * t * p2 + t * t * t * p3

# Arco del golpe de puños, igual que drawPunchArc de la versión web.
const PUNCH_ARC_ORIGIN_OFFSET := 7.0
const PUNCH_ARC_SWEEP := 0.34
const PUNCH_ARC_PEAK_ALPHA := 0.78
const PUNCH_ARC_LAYERS := [
	{"color": Color("9d6246"), "width": 9.0},
	{"color": Color("d49a5b"), "width": 6.0},
	{"color": Color("ead1a1"), "width": 2.0},
]

static func punch_arc_points(segments: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in segments + 1:
		points.append(punch_arc_point(float(index) / float(segments)))
	return points

# Prolonga los extremos media anchura para imitar los remates redondeados sin duplicar la transparencia.
static func punch_arc_capped_points(points: PackedVector2Array, width: float) -> PackedVector2Array:
	var count := points.size()
	if count < 2:
		return points
	var capped := points.duplicate()
	capped[0] = points[0] - (points[1] - points[0]).normalized() * width * 0.5
	capped[count - 1] = points[count - 1] + (points[count - 1] - points[count - 2]).normalized() * width * 0.5
	return capped

static func punch_arc_rotation(facing_angle: float, progress: float) -> float:
	return facing_angle + PUNCH_ARC_SWEEP - progress * PUNCH_ARC_SWEEP * 2.0

static func punch_arc_alpha(progress: float) -> float:
	return PUNCH_ARC_PEAK_ALPHA * maxf(0.0, sin(PI * progress))

const BOOST_SPARK_COUNT := 7
const BOOST_SPARK_PERIOD := 1.1

# Chispa de azúcar `index` en el instante `time`: sube desde los pies hasta la cabeza y se desvanece.
static func boost_spark_state(index: int, time: float) -> Dictionary:
	var phase := fposmod(time / BOOST_SPARK_PERIOD + float(index) / BOOST_SPARK_COUNT, 1.0)
	var side := float(index) * 2.399963
	var sway := sin(phase * TAU + side)
	return {
		"position": Vector2(cos(side) * 13.0 + sway * 3.0, 10.0 - phase * 40.0),
		"alpha": sin(phase * PI),
		"size": 1.6 + 1.6 * float((index % 3) == 0),
		"warm": index % 2 == 0
	}

func _boost_aura_alpha_scale() -> float:
	return 1.0

func _draw_boost_aura() -> void:
	var time := Time.get_ticks_msec() / 1000.0
	var alpha_scale := _boost_aura_alpha_scale()
	var pulse := 0.8 + 0.2 * sin(time * 7.0)
	draw_set_transform(Vector2(0, 12), 0.0, Vector2(1.0, 0.42))
	for layer in 4:
		var radius := 30.0 - layer * 6.0
		draw_circle(Vector2.ZERO, radius, Color(1.0, 0.66, 0.24, (0.07 + 0.05 * layer) * pulse * alpha_scale))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for index in BOOST_SPARK_COUNT:
		var spark := boost_spark_state(index, time)
		var center: Vector2 = spark["position"]
		var arm: float = 2.2 + float(spark["size"])
		var color := Color(1.0, 0.86, 0.42, float(spark["alpha"]) * 0.9 * alpha_scale) if spark["warm"] else Color(1.0, 0.62, 0.82, float(spark["alpha"]) * 0.85 * alpha_scale)
		draw_line(center + Vector2(-arm, 0), center + Vector2(arm, 0), color, 1.4)
		draw_line(center + Vector2(0, -arm), center + Vector2(0, arm), color, 1.4)

func draw_afterimages(canvas: CanvasItem) -> void:
	var cell := HERO.get_size() / 4
	for image in afterimages:
		var image_source := Rect2(Vector2(int(image["frame"]), int(image["row"])) * cell, cell)
		var image_offset: Vector2 = image["position"] - global_position
		var image_color: Color = image["color"]
		image_color.a = FOCUS_AFTERIMAGE_ALPHA * float(image["remaining"]) / FOCUS_AFTERIMAGE_LIFETIME
		canvas.draw_texture_rect_region(HERO, Rect2(image_offset.x - 24.0, image_offset.y - 26.0, 48.0, 48.0), image_source, image_color)

func _physics_process(delta: float) -> void:
	if not active:
		return
	stealth_timer = maxf(0.0, stealth_timer - delta)
	dash_timer = maxf(0.0, dash_timer - delta)
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	attack_timer = maxf(0.0, attack_timer - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	var direction := read_input_direction()
	var has_input := direction.length_squared() > 0.0
	update_dash_direction(direction)
	moving = has_input or dash_timer > 0.0
	if has_input:
		has_moved = true
		last_move = direction
		animation_time += delta
	if moving:
		var dashing := dash_timer > 0.0
		var step := (dash_direction * current_dash_speed() if dashing else direction * current_walk_speed()) * delta
		var candidate := position + Vector2(step.x, 0)
		if not get_parent()._player_position_is_blocked(candidate, dashing):
			position = candidate
		candidate = position + Vector2(0, step.y)
		if not get_parent()._player_position_is_blocked(candidate, dashing):
			position = candidate
	else:
		animation_time = 0.0
	_update_focus_afterimages(delta)
	regenerate_energy(delta)
	queue_redraw()
	afterimage_layer.queue_redraw()

func _draw() -> void:
	var row := visual_facing_row()
	var frame := int(animation_time / FRAME_DURATION) % 4 if moving else 0
	var cell := HERO.get_size() / 4
	var source := Rect2(Vector2(frame, row) * cell, cell)
	var flashing := invulnerability_timer > 0.0 and is_hit_sprite_hidden(Time.get_ticks_msec())
	var shadow_cell := UI_ATLAS.get_size() / 4
	draw_texture_rect_region(UI_ATLAS, Rect2(-15, 1.5, 30, 13), Rect2(Vector2(2, 2) * shadow_cell, shadow_cell))
	var boosted := boost_aura_enabled and boost_timer > 0.0
	if boosted:
		_draw_boost_aura()
	if is_invisible():
		_draw_stealth_bubble()
	if dash_timer > 0.0 and not focus_active:
		for index in NORMAL_DASH_AFTERIMAGE_DISTANCES.size():
			var trail_offset: Vector2 = -dash_direction * NORMAL_DASH_AFTERIMAGE_DISTANCES[index]
			var trail_alpha: float = NORMAL_DASH_AFTERIMAGE_OPACITIES[index]
			draw_texture_rect_region(HERO, Rect2(-24 + trail_offset.x, -26 + trail_offset.y, 48, 48), source, Color(1, 1, 1, trail_alpha))
	if not flashing:
		var player_color := Color(1, 0.72, 0.72, 1) if invulnerability_timer > 0.0 else (Color(1.0, 0.95, 0.82) if boosted else Color.WHITE)
		if is_invisible():
			player_color.a = 0.25
		draw_texture_rect_region(HERO, Rect2(-24, -26, 48, 48), source, player_color)
	if attack_timer > 0.0:
		var progress := 1.0 - attack_timer / attack_animation_duration
		if attack_weapon == 1:
			var sweep := 1.0 - (1.0 - progress) * (1.0 - progress)
			var blade_angle := attack_facing.angle() - 0.22 + sweep * 0.44
			var knife_cell := COMBAT_EFFECTS.get_size() / 4
			var knife_source := Rect2(Vector2(0, 3) * knife_cell, knife_cell)
			draw_set_transform(Vector2(cos(blade_angle), sin(blade_angle)) * KNIFE_SLASH_OFFSET, blade_angle, Vector2.ONE)
			draw_texture_rect_region(COMBAT_EFFECTS, knife_slash_rect(), knife_source, Color(1, 1, 1, sin(PI * progress) * 0.9))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif attack_weapon == 0:
			var arc_alpha := punch_arc_alpha(progress)
			if arc_alpha > 0.0:
				draw_set_transform(attack_facing * PUNCH_ARC_ORIGIN_OFFSET, punch_arc_rotation(attack_facing.angle(), progress), Vector2.ONE)
				var arc_points := punch_arc_points(14)
				for layer in PUNCH_ARC_LAYERS:
					var layer_color: Color = layer.color
					layer_color.a = arc_alpha
					var layer_width: float = layer.width
					draw_polyline(punch_arc_capped_points(arc_points, layer_width), layer_color, layer_width, true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func is_invisible() -> bool:
	return stealth_timer > 0.0

func stealth_bubble_radius() -> float:
	return STEALTH_BUBBLE_RADIUS

func stealth_bubble_color() -> Color:
	return STEALTH_BUBBLE_COLOR

func _draw_stealth_bubble() -> void:
	draw_circle(Vector2.ZERO, STEALTH_BUBBLE_RADIUS, Color(STEALTH_BUBBLE_COLOR, 0.025))
	draw_arc(Vector2.ZERO, STEALTH_BUBBLE_RADIUS, 0.0, TAU, 48, Color(STEALTH_BUBBLE_COLOR, 0.4), 1.2, true)
	draw_arc(Vector2.ZERO, STEALTH_BUBBLE_RADIUS - 4.0, 0.0, TAU, 48, Color(STEALTH_BUBBLE_COLOR, 0.12), 1.0, true)
