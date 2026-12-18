extends Node2D

const PICKUP_ATLAS := preload("res://assets/sprites/pickup-atlas.webp")
const UI_ATLAS := preload("res://assets/sprites/game-ui-atlas.webp")
const ActorVisuals := preload("res://scripts/actor_visuals.gd")
const WEAPON_ICONS := {1: 4, 2: 5, 3: 6, 4: 8, 5: 9, 6: 10, 7: 12, 8: 11}
const AMMO_ICONS := {0: 15, 1: 15, 2: 15, 3: 7, 4: 13, 5: 9, 6: 14, 7: 12, 8: 11}
const SPECIAL_ICONS := {"candy": 0, "focusCandy": 1, "medkit": 2, "vest": 3}
const GRENADE_WEAPON := 5
const PICKUP_RANGE := 27.0
const LIFETIME := 30.0
const WAVE_ICON_CENTER := Vector2.ZERO
const WAVE_OUTER_RADIUS := 10.0
const WAVE_INNER_RADIUS := 6.0
const WAVE_CORE_RADIUS := 2.5
const WAVE_ARC_COLOR := Color(0.84, 0.73, 1.0)
const WAVE_GLOW_COLOR := Color(0.725, 0.58, 0.91)
const WAVE_GLOW_LAYERS := [{"width": 9.0, "alpha": 0.1}, {"width": 5.5, "alpha": 0.18}]

var game
var weapon_index := 1
var is_ammo := false
var amount := 0
var life := LIFETIME
var bob := 0.0
var is_wave_charge := false
var pickup_type := "weapon"
var full_armor_feedback_sent := false
var full_focus_feedback_sent := false

static func is_wide_pickup(type: String, weapon: int, ammo: bool) -> bool:
	if ammo or type == "ammo":
		return true
	return type == "weapon" and weapon != GRENADE_WEAPON

static func wave_charge_center(offset_y: float) -> Vector2:
	return WAVE_ICON_CENTER + Vector2(0.0, offset_y)

static func wave_charge_alpha(_time: float) -> float:
	return 1.0

static func wave_glow_layers(reduced_effects: bool) -> Array:
	return [] if reduced_effects else WAVE_GLOW_LAYERS

static func pickup_icon_index(type: String, weapon: int, ammo: bool) -> int:
	if SPECIAL_ICONS.has(type):
		return SPECIAL_ICONS[type]
	if ammo or type == "ammo":
		return AMMO_ICONS.get(weapon, 15)
	return WEAPON_ICONS.get(weapon, 5)

func configure(owner_game, selected_weapon_index := 1, ammo_only := false, ammo_count := 0) -> void:
	game = owner_game
	weapon_index = selected_weapon_index
	is_ammo = ammo_only
	amount = ammo_count
	life = LIFETIME
	bob = 0.0
	is_wave_charge = false
	pickup_type = "ammo" if ammo_only else "weapon"
	full_armor_feedback_sent = false
	full_focus_feedback_sent = false

func configure_wave_charge(owner_game) -> void:
	configure(owner_game)
	is_wave_charge = true
	pickup_type = "waveCharge"

func configure_medkit(owner_game) -> void:
	configure(owner_game)
	pickup_type = "medkit"

func configure_vest(owner_game) -> void:
	configure(owner_game)
	pickup_type = "vest"

func configure_candy(owner_game) -> void:
	configure(owner_game)
	pickup_type = "candy"

func configure_focus_candy(owner_game) -> void:
	configure(owner_game)
	pickup_type = "focusCandy"

func _process(delta: float) -> void:
	if game == null or not game.started or game.paused or game.over:
		return
	delta = game.get_world_delta(delta)
	life -= delta
	bob += delta * 3.0
	if life <= 0.0:
		game.remove_pickup(self)
		return
	var distance_to_player := global_position.distance_to(game.player.global_position)
	if pickup_type == "vest" and distance_to_player >= PICKUP_RANGE:
		full_armor_feedback_sent = false
	if pickup_type == "focusCandy" and distance_to_player >= PICKUP_RANGE:
		full_focus_feedback_sent = false
	if distance_to_player < PICKUP_RANGE:
		if pickup_type == "medkit":
			game.collect_medkit(self)
		elif pickup_type == "vest":
			if game.collect_vest(self):
				return
		elif pickup_type == "candy":
			game.collect_candy(self)
		elif pickup_type == "focusCandy":
			if game.collect_focus_candy(self):
				return
		elif is_wave_charge:
			game.collect_wave_charge(self)
		else:
			game.collect_weapon(self)
		if not game.pickups.has(self):
			return
	queue_redraw()

func _draw() -> void:
	var cell := PICKUP_ATLAS.get_size() / 4
	var icon_index := pickup_icon_index(pickup_type, weapon_index, is_ammo)
	var icon_row := floori(float(icon_index) / 4.0)
	var source := Rect2(Vector2(icon_index % 4, icon_row) * cell, cell)
	var shadow_cell := UI_ATLAS.get_size() / 4
	var shadow_source := Rect2(Vector2(2, 2) * shadow_cell, shadow_cell)
	var alpha := 1.0
	if life < 5.0:
		alpha = 1.0 if cos(2.0 * PI * (2.0 * (5.0 - life) + 0.3 * pow(5.0 - life, 2.0))) >= 0.0 else 0.2
	var offset_y := sin(bob) * 4.0
	var shadow_rect := ActorVisuals.pickup_shadow_rect()
	shadow_rect.position.y += offset_y
	draw_texture_rect_region(UI_ATLAS, shadow_rect, shadow_source, Color(1, 1, 1, alpha))
	if is_wave_charge:
		var center := wave_charge_center(offset_y)
		var arc_alpha := alpha * wave_charge_alpha(bob)
		var arc_color := Color(WAVE_ARC_COLOR, arc_alpha)
		var reduced: bool = game != null and game.reduced_effects_enabled
		for layer in wave_glow_layers(reduced):
			var glow_color := Color(WAVE_GLOW_COLOR, alpha * layer.alpha)
			draw_arc(center, WAVE_OUTER_RADIUS, -PI * 0.78, PI * 0.78, 24, glow_color, layer.width, true)
			draw_arc(center, WAVE_INNER_RADIUS, -PI * 0.68, PI * 0.68, 24, glow_color, layer.width, true)
		draw_arc(center, WAVE_OUTER_RADIUS, -PI * 0.78, PI * 0.78, 24, arc_color, 2.5, true)
		draw_arc(center, WAVE_INNER_RADIUS, -PI * 0.68, PI * 0.68, 24, arc_color, 2.5, true)
		draw_circle(center, WAVE_CORE_RADIUS, Color("fff1bd", alpha))
		return
	var icon_rect := ActorVisuals.pickup_icon_rect(is_wide_pickup(pickup_type, weapon_index, is_ammo))
	icon_rect.position.y += offset_y
	draw_texture_rect_region(PICKUP_ATLAS, icon_rect, source, Color(1, 1, 1, alpha))
