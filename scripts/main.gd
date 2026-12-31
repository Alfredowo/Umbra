extends Node2D

const PoliceScript := preload("res://scripts/police.gd")
const PlayerScript := preload("res://scripts/player.gd")
const KidScript := preload("res://scripts/trick_or_treater.gd")
const AudioManagerScript := preload("res://scripts/audio_manager.gd")
const WeaponPickupScript := preload("res://scripts/weapon_pickup.gd")
const ProjectileScript := preload("res://scripts/player_projectile.gd")
const EnemyProjectileScript := preload("res://scripts/enemy_projectile.gd")
const ExplosionEffectScript := preload("res://scripts/explosion_effect.gd")
const BloodEffectScript := preload("res://scripts/blood_effect.gd")
const PlayerLaserScript := preload("res://scripts/player_laser.gd")
const PlayerFlameScript := preload("res://scripts/player_flame.gd")
const EnemyFlameScript := preload("res://scripts/enemy_flame.gd")
const EnemyLaserScript := preload("res://scripts/enemy_laser.gd")
const UfoWaveScript := preload("res://scripts/ufo_wave.gd")
const AlienBoltScript := preload("res://scripts/alien_bolt.gd")
const PICKUP_ATLAS := preload("res://assets/sprites/pickup-atlas.webp")
const UI_ATLAS := preload("res://assets/sprites/game-ui-atlas.webp")
const LampPostScript := preload("res://scripts/lamp_post.gd")
const OffscreenIndicatorsScript := preload("res://scripts/offscreen_indicators.gd")
const AimCursorScript := preload("res://scripts/aim_cursor.gd")
const RecordsScript := preload("res://scripts/records.gd")
const VIGNETTE_SHADER := preload("res://shaders/vignette.gdshader")
const DAMAGE_EDGE_FLASH_SHADER := preload("res://shaders/damage_edge_flash.gdshader")
# `.shade` de la web: transparente hasta el 47 % y `#070912c7` en las esquinas.
const VIGNETTE_EDGE_COLOR := Color("070912c7")
const VIGNETTE_INNER_RADIUS := 0.47
const REALITY_FLASH_DURATION := 2.0
const REALITY_FLASH_PRELUDE := 0.12
const REALITY_FLASH_TRANSITION_IN := 0.12
const REALITY_FLASH_CHILD_DURATION := 1.4
const REALITY_FLASH_TRANSITION_OUT := 0.36
const TEST_ENEMY_IDS := ["kid", "officer", "soldier", "patrol", "van", "tank", "helicopter", "exosuit", "mech", "ufo", "specter"]
const TEST_ENEMY_LABELS := ["Niño disfrazado", "Policía", "Soldado", "Patrulla", "Camioneta", "Tanque", "Helicóptero", "Soldado exotraje", "Robot", "OVNI", "Espectro"]
const WEAPON_NAMES := ["PUÑOS", "NAVAJA", "PISTOLA", "ESCOPETA", "BAZUCA", "GRANADAS", "AMETRALLADORA", "RAYO LÁSER", "LANZALLAMAS"]
const WEAPON_FLASH_DURATION := 2.2
const HINT_DURATION := 6.0
const STEALTH_DURATION := 8.0
const STEALTH_ATTACK_REACTION_DURATION := 2.4
const HINT_QUEUE_LIMIT := 3
const DASH_HINT_DELAY := 8.0

const INITIAL_CITY_PATROL_COUNT := 6
# Los enemigos nuevos aparecen al menos a esta distancia fuera del rectángulo visible (más su propio radio).
const SPAWN_VIEW_MARGIN := 24.0
# Un niño nuevo sale de una casa a lo sumo a esta distancia extra más allá de la media diagonal de la vista.
const KID_SPAWN_EXTRA_DISTANCE := 480.0
# Cada arma que un policía no suelta suma esta probabilidad al siguiente; tras `WEAPON_DROP_GUARANTEE_MISSES` fallos el drop es seguro.
const WEAPON_DROP_MISS_BONUS := 0.10
const WEAPON_DROP_GUARANTEE_MISSES := 8
const MAX_STORED_HEALS := 3
const REINFORCEMENT_SCORE_STEP := 500
const MAX_ACTIVE_MECHS := 3
const FOCUS_METER_MAX := 100.0
const FOCUS_CANDY_CHARGE := 45.0
const FOCUS_DRAIN_RATE := 8.0
const FOCUS_TIME_SCALE := 0.35
const FULL_RESOURCE_FEEDBACK_DURATION := 0.9
const REFERENCE_WINDOW_SIZE := Vector2(1920.0, 1080.0)
const ACTOR_INDEX_CELL_SIZE := 128.0
const MAX_ACTOR_RADIUS := PoliceScript.UFO_ACTOR_RADIUS
const MAX_ACTOR_FOOT_OFFSET := 52.0
const DENSE_ACTOR_NEIGHBOR_THRESHOLD := 16
const DENSE_ACTOR_ALTERNATIVE_LIMIT := 1
const HIGH_POPULATION_ACTOR_THRESHOLD := 120
const HIGH_POPULATION_MOVING_TICK_INTERVAL := 2
const HIGH_POPULATION_STATIONARY_TICK_INTERVAL := 6
const ACTOR_CLOSE_PLAYER_DISTANCE := 320.0
const ACTOR_VERY_FAR_DISTANCE := 1200.0
const PLAYER_MECH_COLLISION_FOOT_OFFSET := 32.0
const DISTANT_ACTOR_TICK_INTERVAL := 12
const ACTOR_IDLE_FAR_TICK_INTERVAL := 60
const ACTOR_SIMULATION_MARGIN := 320.0
const HUD_SCALE := 1.3
const MENU_OVERLAY_COLOR := Color("0a0e18e8")
const MENU_BACKDROP_SHADER := preload("res://shaders/menu_backdrop.gdshader")
const MENU_FONT_NAMES := ["Arial", "Helvetica", "Liberation Sans", "Noto Sans"]
const MENU_TITLE_SIZE := 112
const MENU_SUBTITLE_SIZE := 70
const MENU_BUTTON_SIZE := Vector2(320, 58)
const MENU_BUTTON_FONT_SIZE := 18
const WEAPON_PANEL_MIN_WIDTH := 190.0
# Paneles del HUD con la transparencia de la web (`#1117254d`, borde superior `#d9c49a25`) y sombra de texto `0 2px 8px #000`.
const HUD_PANEL_COLOR := Color("1117254d")
const HUD_PANEL_BORDER_COLOR := Color("d9c49a25")
const HUD_TEXT_SHADOW_COLOR := Color(0.0, 0.0, 0.0, 0.85)
const HUD_TEXT_SHADOW_OFFSET := 2
const HINT_PANEL_COLOR := Color("11172580")
# Los chalecos del HUD se juntan: el sprite tiene margen transparente, así que se pueden solapar ligeramente (antes +3).
const ARMOR_ICON_SEPARATION := -7
const MIN_WINDOW_SIZE := Vector2i(1280, 720)
const LEFT_HUD_X := 22.0
# El panel de vitales (como `.vitals` de la web) envuelve corazones, chalecos, energía y recursos con este relleno.
const LEFT_HUD_PANEL_TOP := 14.0
const LEFT_HUD_PANEL_PADDING_X := 10.0
const LEFT_HUD_PANEL_WIDTH := 270.0
const LEFT_HUD_TOP := 22.0
const LEFT_HUD_ENERGY_TOP := 74.0
const LEFT_HUD_RESOURCES_TOP := 92.0
const LEFT_HUD_WEAPONS_TOP := 136.0
# `backdrop-filter: blur(4px)` de los paneles del HUD web.
const HUD_BLUR_SHADER := preload("res://shaders/hud_blur.gdshader")
# Títulos del HUD web (`.eyebrow`): 14 px, `letter-spacing: .12em`, `#f0ece2`.
const HUD_HEADING_COLOR := Color("f0ece2")
const HUD_HEADING_SIZE := 14
const HUD_HEADING_SPACING := 2
# Atajo numérico de cada arma dentro de una caja de 22 px con borde `#ffffff55` (activa: `#c79657`).
const ENERGY_TRACK_COLOR := Color("252b39")
# Indicadores centrales (`.power-indicators` de la web): paneles de 250 px con título y barra de 5 px, sin más texto.
const POWER_PANEL_WIDTH := 250.0
const POWER_PANEL_TOP := 8.0
const BOOST_TITLE_COLOR := Color("d6c7a7")
const BOOST_TRACK_COLOR := Color("302a2a")
const BOOST_FILL_COLOR := Color("c28555")
const FOCUS_TITLE_COLOR := Color("f0f2eb")
const FOCUS_TITLE_ACTIVE_COLOR := Color("e0c5ff")
const FOCUS_TRACK_COLOR := Color("303041")
const FOCUS_FILL_COLOR := Color("9478ae")
const FOCUS_FILL_ACTIVE_COLOR := Color("c5a9ce")
const FOCUS_PANEL_BORDER_COLOR := Color("c9b8da25")
# Vibración al intentar recoger un recurso ya lleno: los fotogramas de `full-resource-shake` de la web
# (desplazamiento en px y giro en grados) durante 0.48 s, ampliados para que se note en el HUD escalado.
const FULL_RESOURCE_SHAKE_DURATION := 0.48
const FULL_RESOURCE_SHAKE_AMPLITUDE := 3.0
const FULL_RESOURCE_SHAKE_KEYFRAMES := [
	[0.0, 0.0, 0.0], [0.12, -0.7, -0.5], [0.25, 0.7, 0.5], [0.38, -0.6, -0.45], [0.51, 0.6, 0.45],
	[0.64, -0.4, -0.3], [0.77, 0.4, 0.3], [0.9, -0.2, -0.15], [1.0, 0.0, 0.0]
]
# Pantallas de pausa y derrota de la web.
const MENU_EYEBROW_COLOR := Color("d5a05e")
const MENU_CENTER_COLOR := Color("111725c9")
const PAUSE_OVERLAY_COLOR := Color(12.0 / 255.0, 15.0 / 255.0, 22.0 / 255.0, 0.16)
const END_OVERLAY_COLOR := Color(0.133, 0.039, 0.071, 0.26)
const END_OVERLAY_CENTER_COLOR := Color(0.329, 0.102, 0.137, 0.18)
const FINAL_SCORE_BORDER_COLOR := Color("76614c")
const FINAL_SCORE_BACKGROUND_COLOR := Color("14182465")
# Paneles de ajustes y sala de pruebas (`#74634d` de borde).
const DIALOG_PANEL_BORDER_COLOR := Color("74634d")
const DIALOG_PANEL_COLOR := Color("161a26f5")
const TEST_PANEL_COLOR := Color("161a2859")
# Barra inferior de controles: teclas en ámbar y degradado oscuro hacia abajo.
const CONTROLS_KEY_COLOR := "f1d39d"
const CONTROLS_TEXT_COLOR := Color("dfd9ca")
const CONTROLS_BACKDROP_COLOR := Color("080b1455")
const CLOCK_COLOR := Color("f0e3c9")
const WEAPON_SHORTCUT_BOX := 22.0
const WEAPON_SHORTCUT_BORDER := Color("ffffff55")
const WEAPON_SHORTCUT_BORDER_ACTIVE := Color("c79657")
const WEAPON_SHORTCUT_TEXT := Color("f0e9d8")
const WEAPON_SHORTCUT_TEXT_ACTIVE := Color("f5d393")
const MAX_POOLED_PLAYER_PROJECTILES := 256
const MAX_POOLED_ENEMY_PROJECTILES := 512
const MAX_POOLED_EXPLOSION_EFFECTS := 128
const HIT_EDGE_FLASH_DURATION := 0.24
const HIT_HUD_FEEDBACK_DURATION := 0.42
const HIT_CAMERA_SHAKE_DURATION := 0.18
const HIT_CAMERA_SHAKE_AMPLITUDE := 3.5

@onready var city = $City
@onready var player = $Player

var started := false
var paused := false
var over := false
var test_mode := false
var alerted := false
var score := 0
var kill_count := 0
var weapon_drop_misses := 0
var next_reinforcement_score := REINFORCEMENT_SCORE_STEP
var patrol_spawn_timer := 0.0
var helicopter_spawn_count := 0
var mech_spawn_count := 0
var ufo_spawn_count := 0
var specter_spawn_count := 0
var ufo_respawn_timer := 0.0
var police: Array[Node2D] = []
var kids: Array[Node2D] = []
var actor_spatial_index: Dictionary = {}
var lamp_posts: Array[Node2D] = []
var gameplay_hud: Array[CanvasItem] = []
var world_brightness: CanvasModulate
var pickups: Array[Node2D] = []
var projectiles: Array[Node2D] = []
var enemy_projectiles: Array[Node2D] = []
var enemy_flames: Array[Node2D] = []
var enemy_lasers: Array[Node2D] = []
var enemy_waves: Array[Node2D] = []
var alien_projectiles: Array[Node2D] = []
var explosions: Array[Node2D] = []
var pooled_player_projectiles: Array[Node2D] = []
var pooled_enemy_projectiles: Array[Node2D] = []
var pooled_explosion_effects: Array[Node2D] = []
var object_pool_root: Node
var player_laser: Node2D
var player_flame: Node2D
var rng := RandomNumberGenerator.new()
var overlay: ColorRect
var title_label: Label
var help_label: Label
var final_score_label: Label
var action_button: Button
var pause_restart_button: Button
var menu_button: Button
var settings_button: Button
var exit_button: Button
var settings_screen: ColorRect
var settings_sliders: Dictionary = {}
var offscreen_indicators_enabled := true
var focus_glow_enabled := true
var boost_glow_enabled := true
var reality_flash_enabled := true
var blood_effects_enabled := true
var boost_aura_enabled := true
var explosion_particles_enabled := true
var vignette_enabled := true
var contextual_hints_enabled := true
var records: RefCounted
var run_record_rank := -1
var records_label: Label
var vignette: ColorRect
var hit_edge_flash: ColorRect
var hit_edge_flash_timer := 0.0
var hit_hud_feedback_timer := 0.0
var hit_camera_shake_timer := 0.0
var hit_feedback_was_absorbed := false
var damage_feedback_level := "normal"
var hint_panel: PanelContainer
var hint_label: Label
var hint_queue: Array[String] = []
var current_hint := ""
var hint_timer := 0.0
var rebinding_action := ""
var key_buttons: Dictionary = {}
var key_status_label: Label
var weapon_flash_timers: Array[float] = []
var resolution_scale := 1.0
var fps_limit := 0
var base_camera_zoom := Vector2.ONE
var graphics_selectors: Dictionary = {}
var test_room_button: Button
var test_panel: PanelContainer
var test_enemy_select: OptionButton
var test_count_input: SpinBox
var test_status_label: Label
var energy_bar: ProgressBar
var score_value_label: Label
var score_panel: PanelContainer
var clock_label: Label
var controls_label: RichTextLabel
var fps_label: Label
var fps_overlay_visible := false
var fps_refresh_timer := 0.0
var weapon_rows: Array[HBoxContainer] = []
var weapon_name_labels: Array[Label] = []
var weapon_shortcut_boxes: Array[PanelContainer] = []
var weapon_shortcut_labels: Array[Label] = []
var vitals_panel: Panel
var power_box: VBoxContainer
var boost_panel: PanelContainer
var boost_title: Label
var focus_holder: Control
var focus_panel: PanelContainer
var focus_title: Label
var armor_holder: Control
var eyebrow_label: Label
var final_score_panel: PanelContainer
var final_score_caption: Label
var hud_blur_material: ShaderMaterial
var weapon_ammo_labels: Array[Label] = []
var highlighted_weapon_index := -1
var actor_simulation_view := Rect2()
var actor_visible_view := Rect2()
var visible_actor_count := 0
var health_icons: Array[Control] = []
var game_elapsed := 0.0
var audio_manager: Node
var armor_icons: Array[TextureRect] = []
var armor_row: HBoxContainer
var armor_feedback_timer := 0.0
var focus_feedback_timer := 0.0
var hud_root: Control
var hud_font: SystemFont
var menu_center: CenterContainer
var settings_center: CenterContainer
var vitals_row: HBoxContainer
var resources_row: HBoxContainer
var weapon_panel: PanelContainer
var heals_label: Label
var candies_label: Label
var waves_label: Label
var stealth_label: Label
var heals_item: HBoxContainer
var candies_item: HBoxContainer
var waves_item: HBoxContainer
var stealth_item: HBoxContainer
var stealth_duration_bar: ProgressBar
var boost_bar: ProgressBar
var focus_bar: ProgressBar
var focus_glow: ColorRect
var offscreen_indicators: Node2D
var preview_kids: Array[Node2D] = []
var focus_active := false
var focus_requires_release := false
var reality_flash_spent := 0.0
var reality_flash_trigger: Variant = null
var reality_flash_timer := 0.0
var reality_flash_active := false
var reality_flash_selected_kids: Array[Node2D] = []
var reality_flash_effect: ColorRect
var boost_glow: ColorRect
var aim_cursor: Control
var auto_aim_active := false
var auto_aim_target: Node2D
var attack_held := false
var laser_trigger_held := false
var flame_trigger_held := false

static func ui_scale_for_window(window_size: Vector2i) -> float:
	var ratio := minf(float(window_size.x) / REFERENCE_WINDOW_SIZE.x, float(window_size.y) / REFERENCE_WINDOW_SIZE.y)
	if ratio < 1.0:
		# Por debajo de 1080p la interfaz y el mundo se reducen con suavidad para que la ventana siga siendo legible.
		return clampf(floorf(sqrt(ratio) * 20.0) / 20.0, 0.7, 1.0)
	return clampf(floorf(ratio * 4.0) / 4.0, 1.0, 2.0)

static func menu_scale_for_window(window_size: Vector2i, render_scale: float) -> float:
	return render_scale

static func toggled_window_mode(mode: int) -> int:
	return DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN

static func window_mode_for_fullscreen(enabled: bool) -> Window.Mode:
	return Window.MODE_FULLSCREEN if enabled else Window.MODE_WINDOWED

static func camera_limit_rect(view_world_size: Vector2) -> Rect2i:
	var margin := Vector2(minf(view_world_size.x / 4.0, CityWorld.EXTERIOR_MARGIN), minf(view_world_size.y / 4.0, CityWorld.EXTERIOR_MARGIN))
	var start := Vector2i(-margin)
	return Rect2i(start, Vector2i(CityWorld.MAP_SIZE + margin) - start)

static func initial_kid_group_count(roll: float) -> int:
	return 2 if roll < 0.5 else (3 if roll < 0.85 else 4)

static func initial_kid_group_size(roll: float) -> int:
	return 1 if roll < 0.03 else (2 if roll < 0.45 else 3)

func _apply_hud_scale() -> void:
	if hud_root == null:
		return
	var hud_scale := HUD_SCALE * resolution_scale
	hud_root.scale = Vector2.ONE * hud_scale
	hud_root.position = Vector2.ZERO
	hud_root.size = get_viewport_rect().size / hud_scale
	_apply_hud_font_oversampling(hud_scale)

# Control.scale estira el texto ya rasterizado y lo vuelve borroso. El HUD usa una fuente de sistema cuyo
# sobremuestreo coincide con los píxeles reales por unidad del HUD, así los glifos se rasterizan a ese tamaño.
func _add_hud_text_shadow(label: Control) -> void:
	label.add_theme_color_override("font_shadow_color", HUD_TEXT_SHADOW_COLOR)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", HUD_TEXT_SHADOW_OFFSET)

func _apply_hud_font_oversampling(hud_scale: float) -> void:
	if hud_font == null:
		hud_font = SystemFont.new()
		hud_font.font_names = PackedStringArray(MENU_FONT_NAMES)
		var hud_theme := Theme.new()
		hud_theme.default_font = hud_font
		hud_theme.set_color("font_shadow_color", "Label", HUD_TEXT_SHADOW_COLOR)
		hud_theme.set_constant("shadow_offset_x", "Label", 0)
		hud_theme.set_constant("shadow_offset_y", "Label", HUD_TEXT_SHADOW_OFFSET)
		hud_root.theme = hud_theme
	hud_font.oversampling = hud_font_oversampling(hud_scale, get_window())

static func hud_font_oversampling(hud_scale: float, window: Window) -> float:
	var pixels_per_unit := hud_scale
	if window.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED:
		pixels_per_unit *= window.content_scale_factor
	return maxf(1.0, pixels_per_unit)

func _apply_resolution_ui_scale() -> void:
	var menu_scale := menu_scale_for_window(get_window().size, resolution_scale)
	var viewport_size := get_viewport_rect().size
	for center in [menu_center, settings_center]:
		if center == null:
			continue
		center.scale = Vector2.ONE * menu_scale
		center.pivot_offset = center.size * 0.5
		var overflow: Vector2 = (center.size - viewport_size).max(Vector2.ZERO)
		center.position = -overflow * 0.5

func _update_display_scale() -> void:
	var window := get_window()
	window.min_size = MIN_WINDOW_SIZE
	if window.size.x < MIN_WINDOW_SIZE.x or window.size.y < MIN_WINDOW_SIZE.y:
		window.size = window.size.max(MIN_WINDOW_SIZE)
	if resolution_scale < 1.0:
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		window.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		window.content_scale_size = window.size
		window.content_scale_factor = ui_scale_for_window(window.size) / resolution_scale
	else:
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		window.content_scale_factor = ui_scale_for_window(window.size)
	var camera: Camera2D = player.get_node("Camera2D")
	camera.zoom = base_camera_zoom * resolution_scale
	if aim_cursor != null:
		aim_cursor.scale = Vector2.ONE * resolution_scale
	var limits := camera_limit_rect(get_viewport_rect().size / camera.zoom)
	camera.limit_left = limits.position.x
	camera.limit_top = limits.position.y
	camera.limit_right = limits.end.x
	camera.limit_bottom = limits.end.y
	_apply_hud_scale()
	_apply_resolution_ui_scale()

func _ready() -> void:
	object_pool_root = Node.new()
	object_pool_root.name = "ObjectPool"
	object_pool_root.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(object_pool_root)
	player.city_world = city
	base_camera_zoom = (player.get_node("Camera2D") as Camera2D).zoom
	get_window().size_changed.connect(_update_display_scale)
	_update_display_scale()
	city.z_index = -1
	world_brightness = CanvasModulate.new()
	world_brightness.color = Color(1.2, 1.2, 1.2, 1.0)
	add_child(world_brightness)
	_create_lamp_posts()
	rng.randomize()
	audio_manager = AudioManagerScript.new()
	add_child(audio_manager)
	offscreen_indicators_enabled = audio_manager.get_display_option("offscreen_indicators")
	focus_glow_enabled = audio_manager.get_display_option("focus_glow")
	boost_glow_enabled = audio_manager.get_display_option("boost_glow")
	reality_flash_enabled = audio_manager.get_display_option("reality_flash")
	blood_effects_enabled = audio_manager.get_display_option("blood_effects")
	boost_aura_enabled = audio_manager.get_display_option("boost_aura")
	explosion_particles_enabled = audio_manager.get_display_option("explosion_particles")
	vignette_enabled = audio_manager.get_display_option("vignette")
	contextual_hints_enabled = audio_manager.get_display_option("contextual_hints")
	records = RecordsScript.new()
	_apply_key_bindings()
	player.boost_aura_enabled = boost_aura_enabled
	damage_feedback_level = audio_manager.get_damage_feedback_level()
	resolution_scale = float(audio_manager.get_graphics_setting("resolution_scale"))
	fps_limit = int(audio_manager.get_graphics_setting("fps_limit"))
	Engine.max_fps = fps_limit
	city.set_lamp_glow_brightness(float(audio_manager.get_graphics_setting("lamp_glow_brightness")))
	city.set_autumn_leaves_enabled(audio_manager.get_display_option("autumn_leaves"))
	_create_interface()
	_apply_key_bindings()
	_update_display_scale()
	_spawn_menu_preview_kids()

func _create_lamp_posts() -> void:
	for lamp in city.lamps:
		var post: Node2D = LampPostScript.new()
		post.configure(lamp, lamp.y + CityWorld.LAMP_BASE_OFFSET)
		add_child(post)
		lamp_posts.append(post)

func _sync_world_depths(view_rect: Rect2) -> void:
	actor_visible_view = view_rect
	var nearby_bounds := view_rect.grow(ACTOR_SIMULATION_MARGIN)
	var nearby_actors := _collect_actors_in_bounds(nearby_bounds)
	nearby_actors.append(player)
	nearby_actors.append_array(preview_kids)
	var visible_actors: Array[Node2D] = []
	var counted_visible_actors := 0
	for actor: Node2D in nearby_actors:
		if not is_instance_valid(actor):
			continue
		var position := actor.global_position
		if (actor is PoliceScript or actor is KidScript) and view_rect.has_point(position) and actor.get("health") != null and int(actor.get("health")) > 0:
			counted_visible_actors += 1
		if not nearby_bounds.has_point(position):
			continue
		visible_actors.append(actor)
		var depth := 4096 if CityWorld.world_object_is_always_front(actor) else clampi(floori(city.world_actor_depth_y(actor)), 0, 4095)
		if actor.z_index != depth:
			actor.z_index = depth
	visible_actor_count = counted_visible_actors
	var occlusion_objects: Array[Node2D] = visible_actors.duplicate()
	var collected_objects: Dictionary = {}
	for actor in occlusion_objects:
		collected_objects[actor] = true
	_collect_world_occlusion_objects(self, nearby_bounds, occlusion_objects, collected_objects)
	city.update_roof_occlusion(occlusion_objects, view_rect)
	if is_instance_valid(player_flame):
		var flame_depth := 4096
		var player_position: Vector2 = player.global_position
		var flame_start: Vector2 = player_flame.global_position
		var flame_direction: Vector2 = player_flame.direction
		var flame_end: Vector2 = flame_start + flame_direction * player_flame.visual_range
		if player_flame.visual_range > 0.0:
			for entry in city.occluding_buildings:
				var building: Rect2 = entry["rect"]
				var player_behind_building: bool = player_position.y + CityWorld.actor_visual_foot_offset(player) <= CityWorld.building_collision_rect(building).position.y
				if player_behind_building and CityWorld._segment_intersects_rect(flame_start, flame_end, building.grow(6.0)):
					flame_depth = CityWorld.roof_occluder_depth(building) - 1
					break
		if player_flame.visual_range > 0.0:
			for lamp in city.lamps:
				var base_y: float = lamp.y + CityWorld.LAMP_BASE_OFFSET
				var lamp_rect := Rect2(lamp.x - CityWorld.LAMP_POST_SIZE.x * 0.5, base_y - CityWorld.LAMP_BASE_OFFSET - CityWorld.LAMP_POST_SIZE.y * 0.5, CityWorld.LAMP_POST_SIZE.x, CityWorld.LAMP_POST_SIZE.y).grow(24.0)
				if player_position.y + CityWorld.actor_visual_foot_offset(player) < base_y and CityWorld._segment_intersects_rect(flame_start, flame_end, lamp_rect):
					flame_depth = mini(flame_depth, clampi(floori(base_y) - 1, 0, 4095))
					break
		player_flame.z_index = flame_depth

func _collect_world_occlusion_objects(parent: Node, bounds: Rect2, output: Array[Node2D], collected: Dictionary) -> void:
	for child in parent.get_children():
		if child == city or child is CanvasLayer:
			continue
		if child is Node2D and child.is_visible_in_tree() and bounds.has_point(child.global_position) and not collected.has(child):
			collected[child] = true
			output.append(child)
			if parent == self and child.get("health") == null:
				child.z_index = 4096 if CityWorld.world_object_is_always_front(child) else clampi(floori(city.world_object_depth_y(child)), 0, 4095)
		if child.get("health") != null:
			continue
		_collect_world_occlusion_objects(child, bounds, output, collected)

func should_defer_actor_physics(position: Vector2, phase: int, actor: Node2D = null) -> bool:
	if not actor_simulation_view.has_area():
		return false
	var physics_frame := Engine.get_physics_frames()
	var moved_recently := false
	if actor != null:
		var last_movement_frame: Variant = actor.get("last_movement_frame")
		moved_recently = last_movement_frame != null and physics_frame - int(last_movement_frame) <= 2
	var distance_to_player := position.distance_to(player.global_position)
	var interval := actor_update_interval(actor_visible_view.has_point(position), distance_to_player, visible_actor_count, moved_recently)
	return interval > 1 and physics_frame % interval != phase % interval

static func actor_update_interval(is_on_camera: bool, distance_to_player: float, visible_count: int, moved_recently: bool) -> int:
	if not is_on_camera:
		return ACTOR_IDLE_FAR_TICK_INTERVAL if distance_to_player > ACTOR_VERY_FAR_DISTANCE and not moved_recently else DISTANT_ACTOR_TICK_INTERVAL
	if distance_to_player > ACTOR_CLOSE_PLAYER_DISTANCE:
		return HIGH_POPULATION_MOVING_TICK_INTERVAL
	return high_population_actor_tick_interval(visible_count, moved_recently)

static func high_population_actor_tick_interval(active_actor_count: int, moving: bool) -> int:
	if active_actor_count < HIGH_POPULATION_ACTOR_THRESHOLD:
		return 1
	return HIGH_POPULATION_MOVING_TICK_INTERVAL if moving else HIGH_POPULATION_STATIONARY_TICK_INTERVAL

func _actor_index_cell(position: Vector2) -> Vector2i:
	return Vector2i((position / ACTOR_INDEX_CELL_SIZE).floor())

func register_actor_spatial_index(actor: Node2D) -> void:
	var cell := _actor_index_cell(actor.global_position)
	actor.set_meta("actor_index_cell", cell)
	var actors: Array = actor_spatial_index.get(cell, [])
	actors.append(actor)
	actor_spatial_index[cell] = actors

func update_actor_spatial_index(actor: Node2D) -> void:
	if not actor.has_meta("actor_index_cell"):
		return
	var previous: Vector2i = actor.get_meta("actor_index_cell")
	var current := _actor_index_cell(actor.global_position)
	if current == previous:
		return
	var previous_actors: Array = actor_spatial_index.get(previous, [])
	previous_actors.erase(actor)
	if previous_actors.is_empty():
		actor_spatial_index.erase(previous)
	else:
		actor_spatial_index[previous] = previous_actors
	var current_actors: Array = actor_spatial_index.get(current, [])
	current_actors.append(actor)
	actor_spatial_index[current] = current_actors
	actor.set_meta("actor_index_cell", current)

func unregister_actor_spatial_index(actor: Node2D) -> void:
	if not actor.has_meta("actor_index_cell"):
		return
	var cell: Vector2i = actor.get_meta("actor_index_cell")
	var actors: Array = actor_spatial_index.get(cell, [])
	actors.erase(actor)
	if actors.is_empty():
		actor_spatial_index.erase(cell)
	else:
		actor_spatial_index[cell] = actors
	actor.remove_meta("actor_index_cell")

func actors_in_bounds(bounds: Rect2) -> Array[Node2D]:
	var actors := _collect_actors_in_bounds(bounds)
	_sort_actors(actors)
	return actors

func _collect_actors_in_bounds(bounds: Rect2) -> Array[Node2D]:
	var first := _actor_index_cell(bounds.position)
	var last := _actor_index_cell(bounds.end)
	var actors: Array[Node2D] = []
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			var cell := Vector2i(x, y)
			if not actor_spatial_index.has(cell):
				continue
			for actor in actor_spatial_index[cell]:
				if is_instance_valid(actor) and not actor.is_queued_for_deletion():
					actors.append(actor)
	return actors

func _sort_actors(actors: Array[Node2D]) -> void:
	actors.sort_custom(func(a: Node2D, b: Node2D) -> bool:
		var a_is_police := a is PoliceScript
		var b_is_police := b is PoliceScript
		if a_is_police != b_is_police:
			return a_is_police
		return a.get_instance_id() < b.get_instance_id()
	)

func _actors_share_collision_group(first: Node2D, second: Node2D) -> bool:
	return first.get("intangible") != true and second.get("intangible") != true and (first.get("airborne") == true) == (second.get("airborne") == true)

func _actor_collision_radius(actor: Node2D) -> float:
	if actor is KidScript:
		return (actor as KidScript).actor_radius
	if actor is PoliceScript:
		return (actor as PoliceScript).actor_radius
	var radius: Variant = actor.get("actor_radius")
	return float(radius) if radius != null else 0.0

func _actor_foot_position(actor: Node2D) -> Vector2:
	var foot_offset := KidScript.FOOT_OFFSET if actor is KidScript else PoliceScript.FOOT_OFFSET
	if actor is PoliceScript:
		var police := actor as PoliceScript
		foot_offset = police.collision_radius if not police.vehicle_type.is_empty() else PoliceScript.FOOT_OFFSET
	return actor.global_position + Vector2.DOWN * foot_offset

func _actor_footprint_half_size(actor: Node2D) -> float:
	if actor is KidScript:
		return (actor as KidScript).actor_radius
	if actor is PoliceScript:
		return (actor as PoliceScript).actor_radius
	return _actor_collision_radius(actor)

static func square_footprints_overlap(first_foot: Vector2, first_radius: float, second_foot: Vector2, second_radius: float) -> bool:
	var combined_radius := first_radius + second_radius
	return absf(first_foot.x - second_foot.x) <= combined_radius and absf(first_foot.y - second_foot.y) <= combined_radius

# El jugador comparte la colisión física con enemigos terrestres vivos; los aéreos e intangibles quedan excluidos.
func _player_position_is_blocked(candidate: Vector2, ignore_actor_collisions := false) -> bool:
	if city.is_position_blocked(candidate, PlayerScript.COLLISION_RADIUS, PlayerScript.FOOT_OFFSET):
		return true
	if ignore_actor_collisions:
		return false
	var search_bounds := Rect2(candidate, Vector2.ZERO).grow(PlayerScript.COLLISION_RADIUS + MAX_ACTOR_RADIUS + MAX_ACTOR_FOOT_OFFSET + PLAYER_MECH_COLLISION_FOOT_OFFSET)
	for actor in _collect_actors_in_bounds(search_bounds):
		if not actor is PoliceScript and not actor is KidScript:
			continue
		if actor.get("airborne") == true or actor.get("intangible") == true or actor.get("health") == null or actor.health <= 0:
			continue
		var player_foot_offset := PLAYER_MECH_COLLISION_FOOT_OFFSET if actor is PoliceScript and (actor as PoliceScript).rank_id == "mech" else CityWorld.actor_visual_foot_offset(player)
		var player_foot := candidate + Vector2.DOWN * player_foot_offset
		var enemy_foot := _actor_foot_position(actor)
		if square_footprints_overlap(player_foot, PlayerScript.COLLISION_RADIUS, enemy_foot, _actor_footprint_half_size(actor)):
			return true
	return false

func enemy_separation_vector(actor: Node2D) -> Vector2:
	var actor_radius := _actor_footprint_half_size(actor)
	var actor_foot := _actor_foot_position(actor)
	var search_bounds := Rect2(actor_foot, Vector2.ZERO).grow(actor_radius + MAX_ACTOR_RADIUS + MAX_ACTOR_FOOT_OFFSET)
	return _enemy_separation_from_candidates(actor, _collect_actors_in_bounds(search_bounds))

func _enemy_separation_from_candidates(actor: Node2D, candidates: Array[Node2D]) -> Vector2:
	var separation := Vector2.ZERO
	var actor_radius := _actor_footprint_half_size(actor)
	var position := actor.global_position
	var actor_foot := _actor_foot_position(actor)
	var overlapping: Array[Node2D] = []
	for other in candidates:
		if other == actor:
			continue
		var other_radius := _actor_footprint_half_size(other)
		var minimum_distance := actor_radius + other_radius
		var other_foot := _actor_foot_position(other)
		var footprints_overlap := square_footprints_overlap(actor_foot, actor_radius, other_foot, other_radius) if actor.get("airborne") != true and other.get("airborne") != true else position.distance_squared_to(other.global_position) < minimum_distance * minimum_distance
		if not footprints_overlap:
			continue
		if _actors_share_collision_group(actor, other) and other.get("health") != null and other.health > 0:
			overlapping.append(other)
	if overlapping.size() > 1:
		_sort_actors(overlapping)
	for other in overlapping:
		var offset := actor_foot - _actor_foot_position(other)
		var distance := offset.length()
		var minimum_distance := actor_radius + _actor_footprint_half_size(other)
		var away := offset / distance if distance >= 1.0 else (Vector2.RIGHT if actor.get_instance_id() > other.get_instance_id() else Vector2.LEFT)
		separation += away * clampf((minimum_distance - distance) / minimum_distance, 0.0, 1.0)
	return separation

func enemy_actors_are_crowded(actor: Node2D) -> bool:
	return enemy_group_position_is_crowded(actor.global_position, _actor_footprint_half_size(actor), actor.get("airborne") == true, actor)

func enemy_group_position_is_crowded(position: Vector2, radius: float, airborne: bool, excluded_actor: Node2D = null) -> bool:
	var search_bounds := Rect2(position, Vector2.ZERO).grow(radius + MAX_ACTOR_RADIUS + MAX_ACTOR_FOOT_OFFSET)
	for other in _collect_actors_in_bounds(search_bounds):
		if other == excluded_actor:
			continue
		var other_radius := _actor_footprint_half_size(other)
		var minimum_distance := radius + other_radius
		var other_foot := _actor_foot_position(other)
		var candidate_foot := position
		if excluded_actor != null:
			candidate_foot += _actor_foot_position(excluded_actor) - excluded_actor.global_position
		var footprints_overlap := square_footprints_overlap(candidate_foot, radius, other_foot, other_radius) if not airborne and other.get("airborne") != true else position.distance_squared_to(other.global_position) < minimum_distance * minimum_distance
		if not footprints_overlap:
			continue
		if other.get("intangible") != true and (other.get("airborne") == true) == airborne and other.get("health") != null and other.health > 0:
			return true
	return false

# Los actores aéreos e intangibles ignoran edificios, pero no salen del mapa.
func _clamp_to_map(actor: Node2D, position: Vector2) -> Vector2:
	var radius := _actor_collision_radius(actor)
	return Vector2(clampf(position.x, radius, CityWorld.MAP_SIZE.x - radius), clampf(position.y, radius, CityWorld.MAP_SIZE.y - radius))

func _enemy_position_is_blocked(actor: Node2D, candidate: Vector2) -> bool:
	if actor.get("airborne") == true or actor.get("intangible") == true:
		return _clamp_to_map(actor, candidate) != candidate
	if actor is PoliceScript:
		return actor._is_position_blocked(candidate)
	if actor is KidScript:
		return actor._blocked(candidate)
	return false

func move_enemy_with_collision(actor: Node2D, requested_step: Vector2) -> Vector2:
	var step_length := requested_step.length()
	if step_length <= 0.0001:
		return Vector2.ZERO
	var direction := requested_step / step_length
	var start_position := actor.global_position
	var direct_candidate := start_position + direction.normalized() * step_length
	if actor is PoliceScript and (actor as PoliceScript).intangible:
		actor.global_position = _clamp_to_map(actor, direct_candidate)
		_record_actor_movement(actor, start_position)
		return actor.global_position - start_position
	var actor_radius := _actor_footprint_half_size(actor)
	var candidate_bounds := Rect2(start_position, Vector2.ZERO).grow(actor_radius + MAX_ACTOR_RADIUS + MAX_ACTOR_FOOT_OFFSET + step_length)
	var nearby_actors := _collect_actors_in_bounds(candidate_bounds)
	var separation := _enemy_separation_from_candidates(actor, nearby_actors)
	if separation == Vector2.ZERO and _enemy_can_step(actor, actor_radius, start_position, direct_candidate, nearby_actors):
		actor.global_position = direct_candidate
		_record_actor_movement(actor, start_position)
		return direct_candidate - start_position
	var options: Array[Vector2] = [
		direction, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP,
		Vector2(0.707, 0.707), Vector2(-0.707, 0.707), Vector2(-0.707, -0.707), Vector2(0.707, -0.707)
	]
	options.sort_custom(func(first: Vector2, second: Vector2) -> bool: return first.dot(direction) > second.dot(direction))
	if separation.length_squared() > 0.0:
		options.push_front(separation)
	if nearby_actors.size() > DENSE_ACTOR_NEIGHBOR_THRESHOLD:
		options.resize(DENSE_ACTOR_ALTERNATIVE_LIMIT)
	for option in options:
		if option.length_squared() <= 0.0001:
			continue
		var candidate := start_position + option.normalized() * step_length
		if separation == Vector2.ZERO and candidate == direct_candidate:
			continue
		if _enemy_can_step(actor, actor_radius, start_position, candidate, nearby_actors):
			actor.global_position = candidate
			_record_actor_movement(actor, start_position)
			return candidate - start_position
	return Vector2.ZERO

func _record_actor_movement(actor: Node2D, start_position: Vector2) -> void:
	if actor.get("last_movement_frame") != null and actor.global_position.distance_squared_to(start_position) > 0.0001:
		actor.set("last_movement_frame", Engine.get_physics_frames())

func _enemy_can_step(actor: Node2D, radius: float, start: Vector2, candidate: Vector2, nearby_actors: Array[Node2D] = []) -> bool:
	if _enemy_position_is_blocked(actor, candidate):
		return false
	if (actor is PoliceScript or actor is KidScript) and actor.get("airborne") != true and actor.get("intangible") != true:
		var player_foot_offset := PLAYER_MECH_COLLISION_FOOT_OFFSET if actor is PoliceScript and (actor as PoliceScript).rank_id == "mech" else CityWorld.actor_visual_foot_offset(player)
		var player_foot: Vector2 = player.global_position + Vector2.DOWN * player_foot_offset
		var actor_foot_offset := _actor_foot_position(actor) - actor.global_position
		var actor_foot := candidate + actor_foot_offset
		var start_foot := start + actor_foot_offset
		if square_footprints_overlap(actor_foot, _actor_footprint_half_size(actor), player_foot, PlayerScript.COLLISION_RADIUS) and actor_foot.distance_squared_to(player_foot) <= start_foot.distance_squared_to(player_foot):
			return false
	var candidates := nearby_actors if not nearby_actors.is_empty() else _collect_actors_in_bounds(Rect2(candidate, Vector2.ZERO).grow(radius + MAX_ACTOR_RADIUS + MAX_ACTOR_FOOT_OFFSET))
	for other in candidates:
		if other == actor:
			continue
		var other_position := other.global_position
		var distance := candidate.distance_squared_to(other_position)
		var other_radius := _actor_footprint_half_size(other)
		var minimum_distance := radius + other_radius
		var actor_foot_offset := _actor_foot_position(actor) - actor.global_position
		var actor_foot := candidate + actor_foot_offset
		var other_foot := _actor_foot_position(other)
		var footprints_overlap := square_footprints_overlap(actor_foot, _actor_footprint_half_size(actor), other_foot, other_radius) if actor.get("airborne") != true and other.get("airborne") != true else distance < minimum_distance * minimum_distance
		if footprints_overlap and distance <= start.distance_squared_to(other_position):
			if _actors_share_collision_group(actor, other) and other.get("health") != null and other.health > 0:
				return false
	return true

func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo:
		return
	var key_action: String = audio_manager.action_for_key(event.keycode)
	if event.keycode in [KEY_F3, KEY_O]:
		fps_overlay_visible = not fps_overlay_visible
		fps_label.visible = fps_overlay_visible
		fps_refresh_timer = 0.0
	elif event.keycode == KEY_ESCAPE and settings_screen.visible:
		_close_settings()
	elif (event.keycode == KEY_ESCAPE or key_action == "pause") and started and not settings_screen.visible:
		_set_paused(not paused)
	elif event.keycode == KEY_ENTER and not started and not settings_screen.visible:
		_start_game()
	elif key_action == "dash" and started and not paused:
		if player.try_start_dash():
			audio_manager.play_event("dash")
			_mark_hint_learned("dash")
	elif key_action == "wave" and started and not paused:
		_activate_ufo_wave()
	elif key_action == "medkit" and started and not paused:
		_use_medkit()
	elif key_action == "candy" and started and not paused:
		_use_candy()
	elif event.keycode == KEY_F and started and not paused:
		_activate_stealth()
	elif started and not paused and event.keycode >= KEY_1 and event.keycode <= KEY_9:
		_select_weapon(event.keycode - KEY_1)

# Durante el cambio de tecla, la siguiente pulsación se asigna a la acción elegida en lugar de jugar.
func _input(event: InputEvent) -> void:
	if rebinding_action.is_empty() or event is not InputEventKey or not event.pressed or event.echo:
		return
	get_viewport().set_input_as_handled()
	if event.keycode == KEY_ESCAPE:
		_cancel_rebind()
	else:
		_apply_rebind(event.keycode)

func _begin_rebind(action: String) -> void:
	if not AudioManagerScript.DEFAULT_KEY_BINDINGS.has(action):
		return
	rebinding_action = action
	key_status_label.text = "Pulsa la tecla para «%s» · Esc cancela" % AudioManagerScript.KEY_ACTION_LABELS[action]
	_refresh_key_buttons()

func _cancel_rebind() -> void:
	rebinding_action = ""
	key_status_label.text = "Cambio cancelado."
	_refresh_key_buttons()

func _apply_rebind(keycode: int) -> void:
	var action := rebinding_action
	var previous_owner: String = audio_manager.action_for_key(keycode)
	rebinding_action = ""
	if audio_manager.set_key_binding(action, keycode):
		if previous_owner != "" and previous_owner != action:
			key_status_label.text = "%s ahora usa %s; «%s» tomó la tecla que tenía." % [AudioManagerScript.KEY_ACTION_LABELS[action], audio_manager.get_key_label(action), AudioManagerScript.KEY_ACTION_LABELS[previous_owner]]
		else:
			key_status_label.text = "%s: %s" % [AudioManagerScript.KEY_ACTION_LABELS[action], audio_manager.get_key_label(action)]
		_apply_key_bindings()
	else:
		key_status_label.text = "%s está reservada; elige otra tecla." % AudioManagerScript.key_label(keycode)
	_refresh_key_buttons()

func _reset_key_bindings() -> void:
	rebinding_action = ""
	audio_manager.reset_key_bindings()
	key_status_label.text = "Teclas restablecidas."
	_apply_key_bindings()
	_refresh_key_buttons()

func _refresh_key_buttons() -> void:
	for action in key_buttons.keys():
		var button: Button = key_buttons[action]
		button.text = "Pulsa una tecla…" if action == rebinding_action else audio_manager.get_key_label(action)

# Propaga las teclas configuradas al jugador, a la guía de controles y a las descripciones del HUD.
func _apply_key_bindings() -> void:
	player.movement_keys = {
		"move_up": audio_manager.get_key_binding("move_up"),
		"move_left": audio_manager.get_key_binding("move_left"),
		"move_down": audio_manager.get_key_binding("move_down"),
		"move_right": audio_manager.get_key_binding("move_right")
	}
	_refresh_controls_label()
	if heals_item != null:
		heals_item.tooltip_text = "Botiquines · %s para curarte" % audio_manager.get_key_label("medkit")
		candies_item.tooltip_text = "Dulces · %s para usarlos" % audio_manager.get_key_label("candy")
		waves_item.tooltip_text = "Ondas expansivas · %s para lanzarla" % audio_manager.get_key_label("wave")

func movement_keys_label() -> String:
	var label := ""
	for action in ["move_up", "move_left", "move_down", "move_right"]:
		label += audio_manager.get_key_label(action)
	return label

func _refresh_controls_label() -> void:
	if controls_label == null or audio_manager == null:
		return
	controls_label.text = controls_bbcode([
		[movement_keys_label(), "MOVER"],
		["CLIC IZQ.", "ATACAR"],
		["CLIC DER.", "AUTOAPUNTAR"],
		[audio_manager.get_key_label("dash"), "DASH"],
		[audio_manager.get_key_label("pause"), "PAUSA"]
	])

# Barra de controles de la web: cada tecla en ámbar y más grande que su descripción, centrada.
static func controls_bbcode(entries: Array) -> String:
	var parts: PackedStringArray = []
	for entry in entries:
		parts.append("[color=#%s][font_size=14]%s[/font_size][/color] %s" % [CONTROLS_KEY_COLOR, entry[0], entry[1]])
	return "[center]%s[/center]" % "      ".join(parts)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and started and not paused:
		player.aim_at(get_global_mouse_position())
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		auto_aim_active = event.pressed and started and not paused
		player.auto_aim_active = auto_aim_active
		if auto_aim_active:
			_mark_hint_learned("autoaim")
		if not auto_aim_active:
			auto_aim_target = null
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		attack_held = event.pressed and started and not paused
		if not attack_held:
			laser_trigger_held = false
			flame_trigger_held = false
			if player_laser != null:
				if player.weapon_index == 7:
					player.attack_cooldown = 0.0
				remove_player_laser(player_laser)
			if player_flame != null:
				remove_player_flame(player_flame)
		if attack_held:
			if auto_aim_active:
				_update_auto_aim()
			else:
				player.aim_at(get_global_mouse_position())
			_attack_with_fists()
		return
	if event is InputEventMouseButton and event.pressed and started and not paused:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_cycle_weapon(-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_cycle_weapon(1)

func _process(delta: float) -> void:
	var view_rect: Rect2 = city.visible_world_rect()
	actor_simulation_view = view_rect.grow(ACTOR_SIMULATION_MARGIN)
	_sync_world_depths(view_rect)
	if fps_overlay_visible:
		fps_refresh_timer -= delta
		if fps_refresh_timer <= 0.0:
			fps_label.text = "FPS %d" % Engine.get_frames_per_second()
			fps_refresh_timer = 0.25
	if started and not paused:
		_update_focus(delta, Input.is_key_pressed(audio_manager.get_key_binding("focus")))
		_sync_focus_visuals()
		var world_delta := get_world_delta(delta)
		game_elapsed += world_delta
		player.boost_timer = maxf(0.0, player.boost_timer - world_delta)
		_update_world_population(world_delta)
		player.aim_at(get_global_mouse_position())
		_update_auto_aim()
		if attack_held and player.attack_cooldown <= 0.0 and not _selected_attack_is_melee():
			_attack_with_fists()
		_update_hit_feedback(delta)
		_update_full_resource_feedback(delta)
		energy_bar.value = player.energy
		score_value_label.text = format_score(score)
		clock_label.text = format_game_clock(game_elapsed)
		_update_weapon_hud(delta)
		_update_hints(delta)
		_sync_health_icons()
		heals_label.text = "× %d" % player.heals
		heals_item.visible = player.heals > 0
		candies_label.text = "× %d" % player.candies
		candies_item.visible = player.candies > 0
		waves_label.text = "× %d" % player.ufo_waves
		waves_item.visible = player.ufo_waves > 0
		stealth_label.text = "× %d" % player.stealth_charges
		stealth_item.visible = player.stealth_charges > 0
		stealth_duration_bar.value = clampf(player.stealth_timer, 0.0, STEALTH_DURATION)
		stealth_duration_bar.visible = player.is_invisible()
		boost_bar.value = player.boost_timer
		boost_bar.visible = player.boost_timer > 0.0
		boost_panel.visible = boost_bar.visible
		focus_bar.value = player.focus_charge
		focus_bar.visible = player.focus_charge > 0.0
		focus_holder.visible = focus_bar.visible
		_sync_focus_meter_style()
		_sync_boost_visuals()
		_sync_aim_cursor()
	else:
		_sync_aim_cursor()
		_sync_boost_visuals()

# Las armas obtenidas siempre se muestran en el panel; sin munición solo dejan de poder elegirse.
func _weapon_row_visible(index: int) -> bool:
	return player.owns_weapons[index]

func _update_weapon_hud(delta: float) -> void:
	for index in weapon_rows.size():
		weapon_rows[index].visible = _weapon_row_visible(index)
		weapon_ammo_labels[index].text = "" if index < 2 else str(player.ammo[index])
		var flash_remaining: float = weapon_flash_timers[index]
		var selected: bool = index == player.weapon_index
		var empty: bool = index >= 2 and player.owns_weapons[index] and player.ammo[index] <= 0
		var color := Color("f0ca83") if selected else (Color("8d8a94") if empty else Color("e7e4dc"))
		var ammo_color := Color("d7777c") if empty else color
		if flash_remaining > 0.0:
			flash_remaining = maxf(0.0, flash_remaining - delta)
			weapon_flash_timers[index] = flash_remaining
			var pulse := 0.5 + 0.5 * sin(flash_remaining * 16.0)
			color = color.lerp(Color.WHITE, 0.45 + 0.45 * pulse)
			ammo_color = color
		_update_weapon_shortcut(index, selected)
		if weapon_name_labels[index].get_theme_color("font_color") != color:
			weapon_name_labels[index].add_theme_color_override("font_color", color)
		if weapon_ammo_labels[index].get_theme_color("font_color") != ammo_color:
			weapon_ammo_labels[index].add_theme_color_override("font_color", ammo_color)
	highlighted_weapon_index = player.weapon_index

func _update_weapon_shortcut(index: int, active: bool) -> void:
	var box := weapon_shortcut_boxes[index]
	var expected_border := WEAPON_SHORTCUT_BORDER_ACTIVE if active else WEAPON_SHORTCUT_BORDER
	var style := box.get_theme_stylebox("panel") as StyleBoxFlat
	if style.border_color != expected_border:
		box.add_theme_stylebox_override("panel", _shortcut_box_style(active))
		weapon_shortcut_labels[index].add_theme_color_override("font_color", WEAPON_SHORTCUT_TEXT_ACTIVE if active else WEAPON_SHORTCUT_TEXT)

# Marca en el selector que se recogió un arma: la fila parpadea, sin textos adicionales.
func flash_weapon_row(index: int) -> void:
	if index < 0 or index >= weapon_flash_timers.size():
		return
	weapon_flash_timers[index] = WEAPON_FLASH_DURATION

func _update_full_resource_feedback(delta: float) -> void:
	armor_feedback_timer = maxf(0.0, armor_feedback_timer - delta)
	focus_feedback_timer = maxf(0.0, focus_feedback_timer - delta)
	var armor_pulse := _get_full_resource_pulse(armor_feedback_timer)
	var hit_pulse := hit_feedback_pulse(hit_hud_feedback_timer, HIT_HUD_FEEDBACK_DURATION, damage_feedback_level == "reduced")
	for index in armor_icons.size():
		var base_color := Color.WHITE if index < player.armor else Color(0.36, 0.39, 0.46, 0.72)
		armor_icons[index].visible = index < player.armor
		armor_icons[index].modulate = base_color.lerp(Color("ffe0a1"), 0.42 * armor_pulse)
		if hit_feedback_was_absorbed:
			armor_icons[index].modulate = armor_icons[index].modulate.lerp(Color("ff665f"), 0.82 * hit_pulse)
	focus_bar.modulate = Color.WHITE.lerp(Color("d8bfff"), 0.38 * _get_full_resource_pulse(focus_feedback_timer))
	var armor_shake := full_resource_shake(armor_feedback_timer)
	armor_row.size = armor_row.get_combined_minimum_size()
	armor_row.pivot_offset = armor_row.size / 2.0
	armor_row.position = Vector2(armor_shake.x, 0.0)
	armor_row.rotation_degrees = armor_shake.y
	armor_holder.custom_minimum_size = armor_row.size
	var focus_shake := full_resource_shake(focus_feedback_timer)
	focus_panel.pivot_offset = focus_panel.size / 2.0
	focus_panel.offset_left = focus_shake.x
	focus_panel.offset_right = focus_shake.x
	focus_panel.rotation_degrees = focus_shake.y
	focus_holder.custom_minimum_size = focus_panel.get_combined_minimum_size()

func _update_hit_feedback(delta: float) -> void:
	if damage_feedback_level == "off":
		_clear_hit_feedback()
		return
	hit_edge_flash_timer = maxf(0.0, hit_edge_flash_timer - delta)
	hit_hud_feedback_timer = maxf(0.0, hit_hud_feedback_timer - delta)
	hit_camera_shake_timer = maxf(0.0, hit_camera_shake_timer - delta)
	if hit_edge_flash != null:
		hit_edge_flash.visible = hit_edge_flash_timer > 0.0
		var edge_strength := hit_edge_flash_timer / HIT_EDGE_FLASH_DURATION
		if damage_feedback_level == "reduced":
			edge_strength *= 0.45
		(hit_edge_flash.material as ShaderMaterial).set_shader_parameter("strength", edge_strength)
	var camera: Camera2D = player.get_node("Camera2D")
	var shake_elapsed := HIT_CAMERA_SHAKE_DURATION - hit_camera_shake_timer
	camera.offset = hit_camera_shake_offset(shake_elapsed, damage_feedback_level == "reduced") if hit_camera_shake_timer > 0.0 else Vector2.ZERO
	if hit_hud_feedback_timer <= 0.0:
		hit_feedback_was_absorbed = false
	_sync_health_icons()

func _clear_hit_feedback() -> void:
	hit_edge_flash_timer = 0.0
	hit_hud_feedback_timer = 0.0
	hit_camera_shake_timer = 0.0
	hit_feedback_was_absorbed = false
	if player != null:
		(player.get_node("Camera2D") as Camera2D).offset = Vector2.ZERO
	if hit_edge_flash != null:
		hit_edge_flash.visible = false
		(hit_edge_flash.material as ShaderMaterial).set_shader_parameter("strength", 0.0)
	if not health_icons.is_empty():
		_sync_health_icons()

static func hit_feedback_pulse(remaining: float, duration: float, reduced := false) -> float:
	if remaining <= 0.0 or duration <= 0.0:
		return 0.0
	var progress := clampf(1.0 - remaining / duration, 0.0, 1.0)
	var scale := 0.45 if reduced else 1.0
	return (remaining / duration) * (0.65 + 0.35 * cos(progress * TAU * 2.0)) * scale

static func hit_camera_shake_offset(elapsed: float, reduced: bool) -> Vector2:
	if reduced or elapsed < 0.0 or elapsed >= HIT_CAMERA_SHAKE_DURATION:
		return Vector2.ZERO
	var envelope := 1.0 - elapsed / HIT_CAMERA_SHAKE_DURATION
	return Vector2(sin(elapsed * TAU * 31.0), sin(elapsed * TAU * 43.0 + 1.2)) * HIT_CAMERA_SHAKE_AMPLITUDE * envelope

# Desplazamiento horizontal (x, px) y giro (y, grados) de la vibración al recoger un recurso lleno.
static func full_resource_shake(remaining: float) -> Vector2:
	var elapsed := FULL_RESOURCE_FEEDBACK_DURATION - remaining
	if remaining <= 0.0 or elapsed >= FULL_RESOURCE_SHAKE_DURATION:
		return Vector2.ZERO
	var progress := elapsed / FULL_RESOURCE_SHAKE_DURATION
	for index in range(1, FULL_RESOURCE_SHAKE_KEYFRAMES.size()):
		var next_frame: Array = FULL_RESOURCE_SHAKE_KEYFRAMES[index]
		if progress <= next_frame[0]:
			var previous_frame: Array = FULL_RESOURCE_SHAKE_KEYFRAMES[index - 1]
			var weight: float = (progress - float(previous_frame[0])) / (float(next_frame[0]) - float(previous_frame[0]))
			return Vector2(lerpf(previous_frame[1], next_frame[1], weight), lerpf(previous_frame[2], next_frame[2], weight)) * FULL_RESOURCE_SHAKE_AMPLITUDE
	return Vector2.ZERO

# El medidor de Ultra Instinto se tiñe de lila claro mientras el efecto está activo, como `.focus-meter.active`.
func _sync_focus_meter_style() -> void:
	var active: bool = player.focus_active
	focus_title.add_theme_color_override("font_color", FOCUS_TITLE_ACTIVE_COLOR if active else FOCUS_TITLE_COLOR)
	(focus_bar.get_theme_stylebox("fill") as StyleBoxFlat).bg_color = FOCUS_FILL_ACTIVE_COLOR if active else FOCUS_FILL_COLOR

static func _get_full_resource_pulse(remaining: float) -> float:
	if remaining <= 0.0:
		return 0.0
	var progress := clampf(1.0 - remaining / FULL_RESOURCE_FEEDBACK_DURATION, 0.0, 1.0)
	var envelope := 1.0 - progress
	var wave := sin(progress * TAU * 2.0 + PI * 0.5)
	return wave * wave * envelope

static func menu_font(size_px: int, spacing_em: float) -> FontVariation:
	var base := SystemFont.new()
	base.font_names = PackedStringArray(MENU_FONT_NAMES)
	var variation := FontVariation.new()
	variation.base_font = base
	variation.spacing_glyph = roundi(float(size_px) * spacing_em)
	return variation

# Botones del menú con el aspecto de `.start-button` (principal) y `.menu-button` (secundario) de la web.
static func menu_button_style(primary: bool, state: String) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(0)
	style.set_border_width_all(1)
	var hovered := state == "hover" or state == "pressed"
	if primary:
		style.bg_color = Color("7c5448") if hovered else Color("66443c")
		style.border_color = Color("dfc08d") if hovered else Color("c49a63")
	else:
		style.bg_color = Color("34303e") if hovered else Color("222331")
		style.border_color = Color("b9a986") if hovered else Color("686575")
	if state == "focus":
		style.draw_center = false
		style.bg_color = Color(0, 0, 0, 0)
		style.border_color = Color("dfc08d") if primary else Color("b9a986")
		style.set_expand_margin_all(3)
	return style

func _style_menu_button(button: Button, primary: bool) -> void:
	button.custom_minimum_size = MENU_BUTTON_SIZE
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_override("font", menu_font(MENU_BUTTON_FONT_SIZE, 0.16 if primary else 0.14))
	button.add_theme_font_size_override("font_size", MENU_BUTTON_FONT_SIZE)
	var text_color := Color("f0e4d0") if primary else Color("e2ddd2")
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color"]:
		button.add_theme_color_override(color_name, text_color)
	for state_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state_name, menu_button_style(primary, state_name))

func _set_menu_title(text: String, large: bool) -> void:
	if eyebrow_label != null:
		eyebrow_label.hide()
	title_label.text = text
	var size := MENU_TITLE_SIZE if large else MENU_SUBTITLE_SIZE
	title_label.add_theme_font_override("font", menu_font(size, 0.16))
	title_label.add_theme_font_size_override("font_size", size)

func _set_overlay_style(color: Color, radial: float, center_color: Color = MENU_CENTER_COLOR) -> void:
	overlay.color = color
	var backdrop := overlay.material as ShaderMaterial
	backdrop.set_shader_parameter("radial", radial)
	backdrop.set_shader_parameter("center_color", center_color)

func _create_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	# La viñeta va debajo de todo el HUD, como `.shade` en la web: oscurece el mundo y los paneles la desenfocan.
	vignette = ColorRect.new()
	vignette.name = "Vignette"
	vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.visible = vignette_enabled
	var vignette_material := ShaderMaterial.new()
	vignette_material.shader = VIGNETTE_SHADER
	vignette_material.set_shader_parameter("edge_color", VIGNETTE_EDGE_COLOR)
	vignette_material.set_shader_parameter("inner_radius", VIGNETTE_INNER_RADIUS)
	vignette.material = vignette_material
	layer.add_child(vignette)
	hit_edge_flash = ColorRect.new()
	hit_edge_flash.name = "DamageEdgeFlash"
	hit_edge_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hit_edge_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hit_edge_flash.visible = false
	var hit_flash_material := ShaderMaterial.new()
	hit_flash_material.shader = DAMAGE_EDGE_FLASH_SHADER
	hit_flash_material.set_shader_parameter("strength", 0.0)
	hit_edge_flash.material = hit_flash_material
	layer.add_child(hit_edge_flash)
	offscreen_indicators = OffscreenIndicatorsScript.new()
	offscreen_indicators.name = "OffscreenIndicators"
	offscreen_indicators.configure(self)
	offscreen_indicators.visible = offscreen_indicators_enabled
	layer.add_child(offscreen_indicators)
	reality_flash_effect = ColorRect.new()
	reality_flash_effect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	reality_flash_effect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reality_flash_effect.visible = false
	var reality_material := ShaderMaterial.new()
	reality_material.shader = preload("res://shaders/reality_flash.gdshader")
	reality_flash_effect.material = reality_material
	layer.add_child(reality_flash_effect)
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop_material := ShaderMaterial.new()
	backdrop_material.shader = MENU_BACKDROP_SHADER
	overlay.material = backdrop_material
	layer.add_child(overlay)
	_set_overlay_style(MENU_OVERLAY_COLOR, 1.0)
	focus_glow = ColorRect.new()
	focus_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_glow.visible = false
	var glow_material := ShaderMaterial.new()
	glow_material.shader = preload("res://shaders/ultra_glow.gdshader")
	focus_glow.material = glow_material
	layer.add_child(focus_glow)
	boost_glow = ColorRect.new()
	boost_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	boost_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boost_glow.visible = false
	var boost_material := ShaderMaterial.new()
	boost_material.shader = preload("res://shaders/sugar_glow.gdshader")
	boost_glow.material = boost_material
	layer.add_child(boost_glow)
	menu_center = CenterContainer.new()
	menu_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_center.resized.connect(_apply_resolution_ui_scale)
	overlay.add_child(menu_center)
	var layout := VBoxContainer.new()
	layout.custom_minimum_size = Vector2(760, 0)
	layout.add_theme_constant_override("separation", 14)
	menu_center.add_child(layout)
	eyebrow_label = Label.new()
	eyebrow_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	eyebrow_label.add_theme_font_override("font", menu_font(16, 0.2))
	eyebrow_label.add_theme_font_size_override("font_size", 16)
	eyebrow_label.add_theme_color_override("font_color", MENU_EYEBROW_COLOR)
	eyebrow_label.visible = false
	layout.add_child(eyebrow_label)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_color_override("font_color", Color("ede3d0"))
	title_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.03, 0.07, 0.67))
	title_label.add_theme_constant_override("shadow_offset_y", 5)
	layout.add_child(title_label)
	_set_menu_title("UMBRA", true)
	help_label = Label.new()
	help_label.text = ""
	help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help_label.add_theme_font_override("font", menu_font(19, 0.0))
	help_label.add_theme_font_size_override("font_size", 19)
	help_label.add_theme_color_override("font_color", Color("ded8cb"))
	help_label.visible = false
	layout.add_child(help_label)
	# Recuadro «PUNTAJE FINAL» de la web (`.final-score`): líneas ámbar arriba y abajo, título espaciado y cifra grande.
	final_score_panel = PanelContainer.new()
	final_score_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	final_score_panel.visible = false
	var final_score_style := StyleBoxFlat.new()
	final_score_style.bg_color = FINAL_SCORE_BACKGROUND_COLOR
	final_score_style.border_color = FINAL_SCORE_BORDER_COLOR
	final_score_style.border_width_top = 1
	final_score_style.border_width_bottom = 1
	final_score_style.content_margin_left = 34
	final_score_style.content_margin_right = 34
	final_score_style.content_margin_top = 10
	final_score_style.content_margin_bottom = 10
	final_score_panel.add_theme_stylebox_override("panel", final_score_style)
	layout.add_child(final_score_panel)
	var final_score_stack := VBoxContainer.new()
	final_score_stack.add_theme_constant_override("separation", 4)
	final_score_panel.add_child(final_score_stack)
	final_score_caption = Label.new()
	final_score_caption.text = "PUNTAJE FINAL"
	final_score_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_score_caption.add_theme_font_override("font", menu_font(14, 0.2))
	final_score_caption.add_theme_font_size_override("font_size", 14)
	final_score_caption.add_theme_color_override("font_color", Color("c1ac89"))
	final_score_stack.add_child(final_score_caption)
	final_score_label = Label.new()
	final_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final_score_label.add_theme_font_override("font", menu_font(40, 0.08))
	final_score_label.add_theme_font_size_override("font_size", 40)
	final_score_label.add_theme_color_override("font_color", Color("f1cf8c"))
	final_score_stack.add_child(final_score_label)
	records_label = Label.new()
	records_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	records_label.add_theme_font_size_override("font_size", 17)
	records_label.add_theme_color_override("font_color", Color("d9c49a"))
	records_label.visible = false
	layout.add_child(records_label)
	action_button = Button.new()
	action_button.text = "COMENZAR"
	_style_menu_button(action_button, true)
	action_button.pressed.connect(_on_action_pressed)
	layout.add_child(action_button)
	pause_restart_button = Button.new()
	pause_restart_button.text = "REINICIAR PARTIDA"
	_style_menu_button(pause_restart_button, false)
	pause_restart_button.visible = false
	pause_restart_button.pressed.connect(_restart_current_run)
	layout.add_child(pause_restart_button)
	menu_button = Button.new()
	menu_button.text = "MENÚ PRINCIPAL"
	_style_menu_button(menu_button, false)
	menu_button.visible = false
	menu_button.pressed.connect(_return_to_menu)
	layout.add_child(menu_button)
	test_room_button = Button.new()
	test_room_button.text = "SALA DE PRUEBAS"
	_style_menu_button(test_room_button, false)
	test_room_button.visible = true
	test_room_button.pressed.connect(_start_test_room)
	layout.add_child(test_room_button)
	settings_button = Button.new()
	settings_button.text = "AJUSTES"
	_style_menu_button(settings_button, false)
	settings_button.pressed.connect(_open_settings)
	layout.add_child(settings_button)
	exit_button = Button.new()
	exit_button.text = "SALIR DEL JUEGO"
	_style_menu_button(exit_button, false)
	exit_button.pressed.connect(_quit_game)
	layout.add_child(exit_button)
	hud_root = Control.new()
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud_root)
	_apply_hud_scale()
	vitals_panel = Panel.new()
	vitals_panel.position = Vector2(LEFT_HUD_X, LEFT_HUD_PANEL_TOP)
	vitals_panel.size = Vector2(LEFT_HUD_PANEL_WIDTH, LEFT_HUD_WEAPONS_TOP - 8.0 - LEFT_HUD_PANEL_TOP)
	vitals_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vitals_panel.add_theme_stylebox_override("panel", _hud_panel_style(false))
	vitals_panel.material = _hud_panel_material()
	hud_root.add_child(vitals_panel)
	gameplay_hud.append(vitals_panel)
	vitals_row = HBoxContainer.new()
	vitals_row.position = Vector2(LEFT_HUD_X + LEFT_HUD_PANEL_PADDING_X, LEFT_HUD_TOP)
	vitals_row.add_theme_constant_override("separation", 0)
	hud_root.add_child(vitals_row)
	gameplay_hud.append(vitals_row)
	for _index in 5:
		var heart := HeartIcon.new()
		# 41 px de alto: la altura que tenía el corazón de texto, para conservar el espacio con la barra de energía.
		heart.custom_minimum_size = Vector2(26, 41)
		heart.modulate = Color("a64b50")
		vitals_row.add_child(heart)
		health_icons.append(heart)
	var pickup_cell := PICKUP_ATLAS.get_size() / 4
	# El contenedor deja mover y girar `armor_row` para la vibración sin que el HBox del HUD recoloque los iconos.
	armor_holder = Control.new()
	armor_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vitals_row.add_child(armor_holder)
	armor_row = HBoxContainer.new()
	armor_row.add_theme_constant_override("separation", ARMOR_ICON_SEPARATION)
	armor_holder.add_child(armor_row)
	for _index in 3:
		var armor_icon := TextureRect.new()
		var armor_texture := AtlasTexture.new()
		armor_texture.atlas = PICKUP_ATLAS
		armor_texture.region = Rect2(Vector2(3, 0) * pickup_cell, pickup_cell)
		armor_icon.texture = armor_texture
		armor_icon.custom_minimum_size = Vector2(36, 36)
		armor_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		armor_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		armor_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		armor_icon.tooltip_text = "El chaleco absorbe un impacto"
		armor_row.add_child(armor_icon)
		armor_icons.append(armor_icon)
	resources_row = HBoxContainer.new()
	resources_row.position = Vector2(LEFT_HUD_X + LEFT_HUD_PANEL_PADDING_X, LEFT_HUD_RESOURCES_TOP)
	resources_row.add_theme_constant_override("separation", 4)
	hud_root.add_child(resources_row)
	gameplay_hud.append(resources_row)
	heals_item = _create_resource_item(resources_row, PICKUP_ATLAS, 2, 0, "Curaciones")
	heals_label = heals_item.get_child(1) as Label
	candies_item = _create_resource_item(resources_row, PICKUP_ATLAS, 0, 0, "Dulces")
	candies_label = candies_item.get_child(1) as Label
	waves_item = _create_resource_item(resources_row, null, 0, 0, "Ondas expansivas")
	waves_label = waves_item.get_child(1) as Label
	stealth_item = _create_resource_item(resources_row, null, 0, 0, "Cargas de camuflaje · F", "stealth")
	stealth_label = stealth_item.get_child(1) as Label
	stealth_duration_bar = ProgressBar.new()
	stealth_duration_bar.position = Vector2(LEFT_HUD_X + LEFT_HUD_PANEL_PADDING_X, LEFT_HUD_ENERGY_TOP + 10.0)
	stealth_duration_bar.custom_minimum_size = Vector2(LEFT_HUD_PANEL_WIDTH - LEFT_HUD_PANEL_PADDING_X * 2.0, 4.0)
	stealth_duration_bar.max_value = STEALTH_DURATION
	stealth_duration_bar.show_percentage = false
	stealth_duration_bar.tooltip_text = "Duración restante del camuflaje"
	stealth_duration_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_style_meter(stealth_duration_bar, Color("bdbdbd"))
	var stealth_track := stealth_duration_bar.get_theme_stylebox("background") as StyleBoxFlat
	stealth_track.set_border_width_all(0)
	stealth_track.set_corner_radius_all(2)
	(stealth_duration_bar.get_theme_stylebox("fill") as StyleBoxFlat).set_corner_radius_all(2)
	stealth_duration_bar.visible = false
	hud_root.add_child(stealth_duration_bar)
	gameplay_hud.append(stealth_duration_bar)
	_create_power_indicators(hud_root)
	energy_bar = ProgressBar.new()
	energy_bar.position = Vector2(LEFT_HUD_X + LEFT_HUD_PANEL_PADDING_X, LEFT_HUD_ENERGY_TOP)
	energy_bar.custom_minimum_size = Vector2(LEFT_HUD_PANEL_WIDTH - 2.0 * LEFT_HUD_PANEL_PADDING_X, 5)
	energy_bar.max_value = 100.0
	energy_bar.show_percentage = false
	energy_bar.tooltip_text = "Energía para ataques y dash"
	_style_meter(energy_bar, Color("dfbd7f"))
	# Barra de energía de la web (`.energy-track`): pista `#252b39`, 5 px de alto, extremos rectos y sin borde.
	var energy_track := energy_bar.get_theme_stylebox("background") as StyleBoxFlat
	energy_track.bg_color = ENERGY_TRACK_COLOR
	energy_track.set_border_width_all(0)
	energy_track.set_corner_radius_all(0)
	(energy_bar.get_theme_stylebox("fill") as StyleBoxFlat).set_corner_radius_all(0)
	hud_root.add_child(energy_bar)
	gameplay_hud.append(energy_bar)
	_create_aim_cursor(layer)
	_create_inventory_hud(hud_root)
	_create_test_room_panel(hud_root)
	_create_settings_screen(layer)
	_set_gameplay_hud_visible(false)
	_sync_boost_visuals()
	_sync_aim_cursor()

# Corazón del HUD con la misma construcción que `.heart` de la web: un cuadrado de 13 px girado 45° con dos
# círculos de 13 px en sus lados superior e izquierdo. Se dibuja en blanco y se tiñe con `modulate`.
class HeartIcon extends Control:
	const SIDE := 13.0
	const LOBE_CENTER := 7.0
	const HALF_DIAGONAL := 9.19238815542512

	static func lobe_centers() -> Array[Vector2]:
		return [Vector2(-LOBE_CENTER, 0.0).rotated(PI / 4.0), Vector2(0.0, -LOBE_CENTER).rotated(PI / 4.0)]

	static func diamond_points() -> PackedVector2Array:
		return PackedVector2Array([Vector2(0.0, -HALF_DIAGONAL), Vector2(HALF_DIAGONAL, 0.0), Vector2(0.0, HALF_DIAGONAL), Vector2(-HALF_DIAGONAL, 0.0)])

	# Altura total de la figura: de la cima de los lóbulos a la punta inferior.
	static func shape_top() -> float:
		return lobe_centers()[0].y - SIDE / 2.0

	func _draw() -> void:
		var shape_center_y := (shape_top() + HALF_DIAGONAL) / 2.0
		var origin := size / 2.0 - Vector2(0.0, shape_center_y)
		draw_set_transform(origin, 0.0, Vector2.ONE)
		draw_colored_polygon(diamond_points(), Color.WHITE)
		for center in lobe_centers():
			draw_circle(center, SIDE / 2.0, Color.WHITE)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

class WaveIcon extends Control:
	func _draw() -> void:
		draw_wave_icon()

	# Same arcs as the web HUD icon, mirrored like its CSS scaleX(-1).
	func draw_wave_icon() -> void:
		var center := size / 2.0
		var scale := minf(size.x, size.y) / 32.0
		draw_arc(center, 8.0 * scale, PI - PI * 0.78, PI + PI * 0.78, 24, Color("d7b9ff"), 2.0 * scale, true)
		draw_arc(center, 5.0 * scale, PI - PI * 0.68, PI + PI * 0.68, 24, Color("d7b9ff"), 2.0 * scale, true)
		draw_circle(center, 2.0 * scale, Color("fff1bd"))

class StealthIcon extends Control:
	func _draw() -> void:
		draw_stealth_icon()

	func draw_stealth_icon() -> void:
		var center := size / 2.0
		var scale := minf(size.x, size.y) / 32.0
		draw_set_transform(center, 0.0, Vector2.ONE * scale)
		draw_circle(Vector2.ZERO, 12.0, Color(0.18, 0.86, 1.0, 0.16))
		draw_colored_polygon(WeaponPickupScript.stealth_icon_points(1.0), Color("59dff2"))
		var outline := WeaponPickupScript.stealth_icon_points(1.0)
		outline.append(outline[0])
		draw_polyline(outline, Color("d5fbff"), 1.5, true)
		draw_line(Vector2(0.0, -6.0), Vector2(0.0, 6.0), Color("15344a"), 1.4, true)
		draw_line(Vector2(-4.0, 0.0), Vector2(4.0, 0.0), Color("15344a"), 1.4, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _create_resource_item(parent: HBoxContainer, atlas: Texture2D, column: int, row: int, description: String, procedural_icon := "") -> HBoxContainer:
	var item := HBoxContainer.new()
	item.add_theme_constant_override("separation", 3)
	item.tooltip_text = description
	var icon: Control
	if atlas == null:
		icon = StealthIcon.new() if procedural_icon == "stealth" else WaveIcon.new()
		icon.custom_minimum_size = Vector2(28, 28)
	else:
		var cell := atlas.get_size() / 4
		var texture := AtlasTexture.new()
		texture.atlas = atlas
		texture.region = Rect2(Vector2(column, row) * cell, cell)
		var texture_icon := TextureRect.new()
		texture_icon.texture = texture
		texture_icon.custom_minimum_size = Vector2(28, 28)
		texture_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		texture_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		texture_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		texture_icon.flip_h = true
		icon = texture_icon
	item.add_child(icon)
	var count := Label.new()
	count.text = "× 0"
	count.custom_minimum_size = Vector2(28, 22)
	count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	count.add_theme_font_size_override("font_size", 14)
	count.add_theme_color_override("font_color", Color("e8dfce"))
	item.add_child(count)
	item.visible = false
	parent.add_child(item)
	return item

func _create_aim_cursor(layer: CanvasLayer) -> void:
	aim_cursor = AimCursorScript.new()
	aim_cursor.custom_minimum_size = Vector2(30, 30)
	aim_cursor.size = Vector2(30, 30)
	aim_cursor.scale = Vector2.ONE * resolution_scale
	aim_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	aim_cursor.visible = false
	layer.add_child(aim_cursor)

func _sync_health_icons() -> void:
	var pulse := hit_feedback_pulse(hit_hud_feedback_timer, HIT_HUD_FEEDBACK_DURATION, damage_feedback_level == "reduced")
	for index in health_icons.size():
		var base_color := Color("a64b50") if index < player.health else Color("44434a")
		health_icons[index].modulate = base_color.lerp(Color("ff6a60"), pulse * (0.9 if not hit_feedback_was_absorbed else 0.32))
		health_icons[index].pivot_offset = health_icons[index].size * 0.5
		health_icons[index].scale = Vector2.ONE * (1.0 + pulse * 0.13)

func _set_gameplay_hud_visible(value: bool) -> void:
	for item in gameplay_hud:
		item.visible = value

func _sync_aim_cursor() -> void:
	if aim_cursor == null:
		return
	var active: bool = started and not paused and not over and not settings_screen.visible
	aim_cursor.visible = active
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if active else Input.MOUSE_MODE_VISIBLE
	if active:
		var cursor_offset := aim_cursor.size * resolution_scale / 2.0
		if auto_aim_active and is_instance_valid(auto_aim_target):
			var target_screen_position: Vector2 = get_viewport().get_canvas_transform() * auto_aim_target.global_position
			aim_cursor.position = target_screen_position - cursor_offset
		else:
			aim_cursor.position = get_viewport().get_mouse_position() - cursor_offset

func _sync_boost_visuals() -> void:
	if boost_glow == null or energy_bar == null:
		return
	var active: bool = started and not over and player.boost_timer > 0.0
	boost_glow.visible = boost_glow_enabled and active
	var fill := energy_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill != null:
		fill.bg_color = Color("dfbd7f") * (1.45 if active else 1.0)

func _create_power_indicators(layer: Control) -> void:
	power_box = VBoxContainer.new()
	power_box.name = "PowerIndicators"
	power_box.anchor_left = 0.5
	power_box.anchor_right = 0.5
	power_box.offset_left = -POWER_PANEL_WIDTH / 2.0
	power_box.offset_right = POWER_PANEL_WIDTH / 2.0
	power_box.offset_top = POWER_PANEL_TOP
	power_box.add_theme_constant_override("separation", 8)
	power_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(power_box)
	gameplay_hud.append(power_box)
	boost_panel = PanelContainer.new()
	boost_panel.name = "BoostPanel"
	boost_panel.add_theme_stylebox_override("panel", _power_panel_style(false, Vector2(12, 8)))
	boost_panel.material = _hud_panel_material()
	boost_panel.visible = false
	boost_panel.tooltip_text = "Duración del frenesí"
	power_box.add_child(boost_panel)
	var boost_content := VBoxContainer.new()
	boost_content.add_theme_constant_override("separation", 6)
	boost_panel.add_child(boost_content)
	boost_title = _power_title("FRENESÍ", 16, 2, BOOST_TITLE_COLOR)
	boost_content.add_child(boost_title)
	boost_bar = _create_power_bar(14.0, BOOST_TRACK_COLOR, BOOST_FILL_COLOR, true)
	boost_content.add_child(boost_bar)
	focus_holder = Control.new()
	focus_holder.name = "FocusHolder"
	focus_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_holder.visible = false
	power_box.add_child(focus_holder)
	focus_panel = PanelContainer.new()
	focus_panel.name = "FocusPanel"
	focus_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus_panel.add_theme_stylebox_override("panel", _power_panel_style(true, Vector2(10, 7)))
	focus_panel.material = _hud_panel_material()
	focus_panel.tooltip_text = "Carga de Ultra Instinto"
	focus_holder.add_child(focus_panel)
	var focus_content := VBoxContainer.new()
	focus_content.add_theme_constant_override("separation", 5)
	focus_panel.add_child(focus_content)
	focus_title = _power_title("ULTRA INSTINTO", 14, 1, FOCUS_TITLE_COLOR)
	focus_content.add_child(focus_title)
	focus_bar = _create_power_bar(100.0, FOCUS_TRACK_COLOR, FOCUS_FILL_COLOR, false)
	focus_content.add_child(focus_bar)
	focus_holder.custom_minimum_size = focus_panel.get_combined_minimum_size()

func _power_panel_style(with_top_border: bool, margins: Vector2) -> StyleBoxFlat:
	var style := _hud_panel_style(false)
	style.border_width_top = 1 if with_top_border else 0
	style.border_color = FOCUS_PANEL_BORDER_COLOR
	style.content_margin_left = margins.x
	style.content_margin_right = margins.x
	style.content_margin_top = margins.y
	style.content_margin_bottom = margins.y
	return style

func _power_title(text: String, font_size: int, spacing: int, color: Color) -> Label:
	var title := Label.new()
	title.text = text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", _hud_spaced_font(spacing))
	title.add_theme_font_size_override("font_size", font_size)
	title.add_theme_color_override("font_color", color)
	return title

func _create_power_bar(max_value: float, track_color: Color, fill_color: Color, rounded: bool) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0, 5)
	bar.max_value = max_value
	bar.show_percentage = false
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var track := StyleBoxFlat.new()
	track.bg_color = track_color
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	if rounded:
		track.set_corner_radius_all(3)
		fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", track)
	bar.add_theme_stylebox_override("fill", fill)
	return bar

func _hud_panel_style(with_margins: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = HUD_PANEL_COLOR
	style.border_color = HUD_PANEL_BORDER_COLOR
	style.border_width_top = 1
	if with_margins:
		style.content_margin_left = 10
		style.content_margin_right = 10
		style.content_margin_top = 8
		style.content_margin_bottom = 8
	return style

# Un único material de desenfoque compartido por todos los paneles del HUD.
func _hud_panel_material() -> ShaderMaterial:
	if hud_blur_material == null:
		hud_blur_material = ShaderMaterial.new()
		hud_blur_material.shader = HUD_BLUR_SHADER
	return hud_blur_material

static func _shortcut_box_style(active: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	style.border_color = WEAPON_SHORTCUT_BORDER_ACTIVE if active else WEAPON_SHORTCUT_BORDER
	style.set_border_width_all(1)
	style.set_content_margin_all(0)
	return style

func _hud_spaced_font(spacing: int) -> Font:
	var spaced_font := FontVariation.new()
	spaced_font.base_font = hud_font
	spaced_font.spacing_glyph = spacing
	return spaced_font

func _hud_heading_font() -> Font:
	return _hud_spaced_font(HUD_HEADING_SPACING)

func _create_inventory_hud(layer: Control) -> void:
	var panel_style := _hud_panel_style(true)
	weapon_panel = PanelContainer.new()
	weapon_panel.material = _hud_panel_material()
	weapon_panel.position = Vector2(LEFT_HUD_X, LEFT_HUD_WEAPONS_TOP)
	weapon_panel.custom_minimum_size = Vector2(WEAPON_PANEL_MIN_WIDTH, 0)
	weapon_panel.add_theme_stylebox_override("panel", panel_style)
	layer.add_child(weapon_panel)
	gameplay_hud.append(weapon_panel)
	var weapon_content := VBoxContainer.new()
	weapon_content.add_theme_constant_override("separation", 4)
	weapon_panel.add_child(weapon_content)
	var heading := Label.new()
	heading.text = "ARMAS"
	heading.add_theme_font_override("font", _hud_heading_font())
	heading.add_theme_font_size_override("font_size", HUD_HEADING_SIZE)
	heading.add_theme_color_override("font_color", HUD_HEADING_COLOR)
	weapon_content.add_child(heading)
	for index in WEAPON_NAMES.size():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		row.visible = index == 0
		var shortcut_box := PanelContainer.new()
		shortcut_box.custom_minimum_size = Vector2(WEAPON_SHORTCUT_BOX, WEAPON_SHORTCUT_BOX)
		shortcut_box.add_theme_stylebox_override("panel", _shortcut_box_style(false))
		var shortcut := Label.new()
		shortcut.text = str(index + 1)
		shortcut.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		shortcut.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		shortcut.add_theme_font_size_override("font_size", 13)
		shortcut.add_theme_color_override("font_color", WEAPON_SHORTCUT_TEXT)
		shortcut_box.add_child(shortcut)
		row.add_child(shortcut_box)
		weapon_shortcut_boxes.append(shortcut_box)
		weapon_shortcut_labels.append(shortcut)
		var weapon_name := Label.new()
		weapon_name.text = WEAPON_NAMES[index]
		weapon_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		weapon_name.add_theme_font_size_override("font_size", 13)
		row.add_child(weapon_name)
		var ammo := Label.new()
		ammo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		ammo.custom_minimum_size = Vector2(26, 0)
		ammo.add_theme_font_size_override("font_size", 12)
		row.add_child(ammo)
		weapon_content.add_child(row)
		weapon_rows.append(row)
		weapon_name_labels.append(weapon_name)
		weapon_ammo_labels.append(ammo)
		weapon_flash_timers.append(0.0)
	score_panel = PanelContainer.new()
	score_panel.anchor_left = 1.0
	score_panel.anchor_right = 1.0
	score_panel.offset_left = -174.0
	score_panel.offset_right = -22.0
	score_panel.offset_top = 18.0
	score_panel.offset_bottom = 96.0
	score_panel.add_theme_stylebox_override("panel", panel_style)
	score_panel.material = _hud_panel_material()
	layer.add_child(score_panel)
	gameplay_hud.append(score_panel)
	var score_stack := VBoxContainer.new()
	score_stack.add_theme_constant_override("separation", 2)
	score_panel.add_child(score_stack)
	var score_caption := Label.new()
	score_caption.text = "PUNTOS"
	score_caption.add_theme_font_override("font", _hud_heading_font())
	score_caption.add_theme_font_size_override("font_size", HUD_HEADING_SIZE)
	score_caption.add_theme_color_override("font_color", HUD_HEADING_COLOR)
	score_stack.add_child(score_caption)
	score_value_label = Label.new()
	score_value_label.text = "0"
	score_value_label.add_theme_font_size_override("font_size", 28)
	score_value_label.add_theme_color_override("font_color", Color("f1cf8c"))
	score_stack.add_child(score_value_label)
	clock_label = Label.new()
	clock_label.anchor_left = 1.0
	clock_label.anchor_right = 1.0
	clock_label.offset_left = -174.0
	clock_label.offset_right = -22.0
	clock_label.offset_top = 102.0
	clock_label.offset_bottom = 128.0
	clock_label.add_theme_font_override("font", _hud_spaced_font(1))
	clock_label.add_theme_color_override("font_color", CLOCK_COLOR)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.text = format_game_clock(0.0)
	clock_label.add_theme_font_size_override("font_size", 18)
	layer.add_child(clock_label)
	gameplay_hud.append(clock_label)
	fps_label = Label.new()
	fps_label.anchor_left = 1.0
	fps_label.anchor_right = 1.0
	fps_label.offset_left = -104.0
	fps_label.offset_right = -16.0
	fps_label.offset_top = 160.0
	fps_label.offset_bottom = 184.0
	fps_label.z_index = 10
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps_label.add_theme_font_size_override("font_size", 13)
	fps_label.add_theme_color_override("font_color", Color("ded8cb"))
	fps_label.add_theme_color_override("font_shadow_color", Color(0.03, 0.04, 0.07, 0.9))
	fps_label.add_theme_constant_override("shadow_offset_x", 1)
	fps_label.add_theme_constant_override("shadow_offset_y", 1)
	fps_label.tooltip_text = "Fotogramas por segundo · F3 / O"
	fps_label.visible = false
	layer.add_child(fps_label)
	controls_label = RichTextLabel.new()
	controls_label.anchor_left = 0.0
	controls_label.anchor_right = 1.0
	controls_label.anchor_top = 1.0
	controls_label.anchor_bottom = 1.0
	controls_label.offset_left = 20.0
	controls_label.offset_right = -20.0
	controls_label.offset_top = -54.0
	controls_label.offset_bottom = -8.0
	controls_label.bbcode_enabled = true
	controls_label.scroll_active = false
	controls_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls_label.visible = false
	controls_label.add_theme_font_size_override("normal_font_size", 12)
	controls_label.add_theme_color_override("default_color", CONTROLS_TEXT_COLOR)
	_add_hud_text_shadow(controls_label)
	# Degradado oscuro hacia abajo detrás de la barra, como `.controls` de la web.
	var backdrop_gradient := Gradient.new()
	backdrop_gradient.colors = PackedColorArray([Color(CONTROLS_BACKDROP_COLOR, 0.0), CONTROLS_BACKDROP_COLOR])
	var backdrop_texture := GradientTexture2D.new()
	backdrop_texture.gradient = backdrop_gradient
	backdrop_texture.fill_from = Vector2(0.0, 0.0)
	backdrop_texture.fill_to = Vector2(0.0, 1.0)
	backdrop_texture.width = 4
	backdrop_texture.height = 64
	var controls_backdrop := TextureRect.new()
	controls_backdrop.name = "ControlsBackdrop"
	controls_backdrop.texture = backdrop_texture
	controls_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	controls_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	controls_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	controls_backdrop.show_behind_parent = true
	controls_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	controls_backdrop.offset_left = -20.0
	controls_backdrop.offset_right = 20.0
	controls_backdrop.offset_top = -26.0
	controls_backdrop.offset_bottom = 8.0
	controls_label.add_child(controls_backdrop)
	layer.add_child(controls_label)
	gameplay_hud.append(controls_label)
	_refresh_controls_label()
	hint_panel = PanelContainer.new()
	hint_panel.name = "HintPanel"
	hint_panel.anchor_left = 0.5
	hint_panel.anchor_right = 0.5
	hint_panel.anchor_top = 1.0
	hint_panel.anchor_bottom = 1.0
	hint_panel.offset_left = -270.0
	hint_panel.offset_right = 270.0
	hint_panel.offset_top = -64.0
	hint_panel.offset_bottom = -64.0
	hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hint_style: StyleBoxFlat = panel_style.duplicate()
	hint_style.bg_color = HINT_PANEL_COLOR
	hint_panel.add_theme_stylebox_override("panel", hint_style)
	hint_panel.visible = false
	layer.add_child(hint_panel)
	hint_label = Label.new()
	hint_label.custom_minimum_size = Vector2(520, 0)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_label.add_theme_font_size_override("font_size", 15)
	hint_label.add_theme_color_override("font_color", Color("ffe0a1"))
	_add_hud_text_shadow(hint_label)
	hint_panel.add_child(hint_label)

static func format_game_clock(elapsed: float) -> String:
	var total_minutes := 47 + floori(maxf(0.0, elapsed))
	var hour := (23 + floori(float(total_minutes) / 60.0)) % 24
	var minute := total_minutes % 60
	return "%02d:%02d" % [hour, minute]

static func format_score(value: int) -> String:
	var digits := str(maxi(0, value))
	var formatted := ""
	for index in digits.length():
		formatted += digits.substr(index, 1)
		if index < digits.length() - 1 and (digits.length() - index - 1) % 3 == 0:
			formatted += ","
	return formatted

func _create_test_room_panel(layer: Control) -> void:
	test_panel = PanelContainer.new()
	test_panel.anchor_left = 1.0
	test_panel.anchor_right = 1.0
	test_panel.offset_left = -330.0
	test_panel.offset_right = -18.0
	test_panel.offset_top = 136.0
	test_panel.offset_bottom = 402.0
	test_panel.visible = false
	test_panel.add_theme_stylebox_override("panel", _dialog_panel_style(TEST_PANEL_COLOR, 18, 18))
	test_panel.material = _hud_panel_material()
	layer.add_child(test_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	test_panel.add_child(content)
	var eyebrow := Label.new()
	eyebrow.text = "HERRAMIENTA DE DESARROLLO"
	eyebrow.add_theme_font_override("font", _hud_spaced_font(2))
	eyebrow.add_theme_font_size_override("font_size", 11)
	eyebrow.add_theme_color_override("font_color", MENU_EYEBROW_COLOR)
	content.add_child(eyebrow)
	var heading := Label.new()
	heading.text = "SALA DE PRUEBAS"
	heading.add_theme_font_override("font", _hud_spaced_font(2))
	heading.add_theme_font_size_override("font_size", 24)
	content.add_child(heading)
	var description := Label.new()
	description.text = "Genera enemigos cerca del jugador. Empiezas con recursos de prueba; la progresión normal está desactivada."
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.add_theme_font_size_override("font_size", 12)
	description.add_theme_color_override("font_color", Color("bcb5aa"))
	content.add_child(description)
	test_enemy_select = OptionButton.new()
	for index in TEST_ENEMY_IDS.size():
		test_enemy_select.add_item(TEST_ENEMY_LABELS[index])
		test_enemy_select.set_item_metadata(index, TEST_ENEMY_IDS[index])
	content.add_child(test_enemy_select)
	test_count_input = SpinBox.new()
	test_count_input.min_value = 1
	test_count_input.max_value = 8
	test_count_input.step = 1
	test_count_input.value = 1
	test_count_input.prefix = "CANTIDAD "
	content.add_child(test_count_input)
	var spawn_button := Button.new()
	spawn_button.text = "GENERAR"
	spawn_button.pressed.connect(_on_test_spawn_pressed.bind(spawn_button))
	content.add_child(spawn_button)
	var reset_button := Button.new()
	reset_button.text = "REINICIAR SALA"
	reset_button.pressed.connect(_reset_test_room)
	content.add_child(reset_button)
	var exit_button := Button.new()
	exit_button.text = "VOLVER AL MENÚ"
	exit_button.pressed.connect(_exit_test_room)
	content.add_child(exit_button)
	test_status_label = Label.new()
	test_status_label.text = "Genera personajes cerca del jugador."
	test_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	test_status_label.add_theme_font_size_override("font_size", 12)
	test_status_label.add_theme_color_override("font_color", Color("e8c58b"))
	content.add_child(test_status_label)

# Panel de ajustes y sala de pruebas de la web: borde ámbar `#74634d` y fondo translúcido.
func _dialog_panel_style(color: Color, margin_x: int, margin_y: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = DIALOG_PANEL_BORDER_COLOR
	style.set_border_width_all(1)
	style.content_margin_left = margin_x
	style.content_margin_right = margin_x
	style.content_margin_top = margin_y
	style.content_margin_bottom = margin_y
	return style

func _create_settings_screen(layer: CanvasLayer) -> void:
	settings_screen = ColorRect.new()
	settings_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_screen.color = Color("0d1018ed")
	settings_screen.material = _hud_panel_material()
	settings_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	settings_screen.visible = false
	layer.add_child(settings_screen)
	settings_center = CenterContainer.new()
	settings_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_center.resized.connect(_apply_resolution_ui_scale)
	settings_screen.add_child(settings_center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(520, 0)
	panel.add_theme_stylebox_override("panel", _dialog_panel_style(DIALOG_PANEL_COLOR, 22, 18))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, 640)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	settings_center.add_child(scroll)
	scroll.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	panel.add_child(content)
	var heading := Label.new()
	heading.text = "AJUSTES"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_override("font", menu_font(28, 0.16))
	heading.add_theme_font_size_override("font_size", 28)
	heading.add_theme_color_override("font_color", Color("ede3d0"))
	content.add_child(heading)
	var audio_section := _add_settings_section(content, "AUDIO")
	_add_volume_slider(audio_section, "MÚSICA", "music")
	_add_volume_slider(audio_section, "EFECTOS", "effects")
	_add_volume_slider(audio_section, "VOLUMEN GENERAL", "master")
	var display_section := _add_settings_section(content, "PANTALLA")
	var fullscreen_toggle := CheckButton.new()
	fullscreen_toggle.text = "Pantalla completa"
	fullscreen_toggle.button_pressed = get_window().mode == Window.MODE_FULLSCREEN
	fullscreen_toggle.toggled.connect(_set_fullscreen_mode)
	display_section.add_child(fullscreen_toggle)
	_add_settings_toggle(display_section, "Indicadores fuera de cámara", "offscreen_indicators", offscreen_indicators_enabled)
	_add_graphics_selector(display_section, "ESCALA DE RESOLUCIÓN", "resolution_scale", ["100%", "75%", "50%"], [1.0, 0.75, 0.5])
	var effects_section := _add_settings_section(content, "EFECTOS VISUALES")
	_add_graphics_slider(effects_section, "Brillo de farolas", "lamp_glow_brightness")
	_add_settings_toggle(effects_section, "Resplandor de Ultra Instinto", "focus_glow", focus_glow_enabled)
	_add_settings_toggle(effects_section, "Resplandor de Frenesí", "boost_glow", boost_glow_enabled)
	_add_settings_toggle(effects_section, "Aura de Frenesí en el jugador", "boost_aura", boost_aura_enabled)
	_add_settings_toggle(effects_section, "Destello de realidad", "reality_flash", reality_flash_enabled)
	_add_settings_toggle(effects_section, "Hojas de otoño", "autumn_leaves", audio_manager.get_display_option("autumn_leaves"))
	_add_settings_toggle(effects_section, "Bordes oscuros (viñeta)", "vignette", vignette_enabled)
	_add_settings_toggle(effects_section, "Salpicaduras de sangre", "blood_effects", blood_effects_enabled)
	_add_settings_toggle(effects_section, "Explosiones con partículas", "explosion_particles", explosion_particles_enabled)
	_add_settings_choice(effects_section, "Avisos de daño al jugador", audio_manager.get_damage_feedback_level(), ["Apagados", "Reducidos", "Normales"], ["off", "reduced", "normal"], _set_damage_feedback_level)
	var performance_section := _add_settings_section(content, "RENDIMIENTO")
	_add_graphics_selector(performance_section, "LÍMITE DE FPS", "fps_limit", ["Sin límite", "30", "60", "90", "120", "144"], [0, 30, 60, 90, 120, 144])
	var controls_section := _add_settings_section(content, "CONTROLES")
	for action in AudioManagerScript.KEY_ACTION_ORDER:
		var key_row := HBoxContainer.new()
		key_row.add_theme_constant_override("separation", 12)
		var action_label := Label.new()
		action_label.text = AudioManagerScript.KEY_ACTION_LABELS[action]
		action_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		key_row.add_child(action_label)
		var key_button := Button.new()
		key_button.custom_minimum_size = Vector2(150, 0)
		key_button.text = audio_manager.get_key_label(action)
		key_button.pressed.connect(_begin_rebind.bind(action))
		key_row.add_child(key_button)
		controls_section.add_child(key_row)
		key_buttons[action] = key_button
	key_status_label = Label.new()
	key_status_label.text = "Elige una acción y pulsa la nueva tecla."
	key_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key_status_label.add_theme_color_override("font_color", Color("c9b8a2"))
	controls_section.add_child(key_status_label)
	var reset_keys_button := Button.new()
	reset_keys_button.text = "RESTABLECER TECLAS"
	reset_keys_button.pressed.connect(_reset_key_bindings)
	controls_section.add_child(reset_keys_button)
	var mouse_help := Label.new()
	mouse_help.text = "Fijos: clic izq. atacar · clic der. autoapuntar · rueda o 1–9 armas · Esc pausa y cierra menús · F3 FPS · F11 pantalla completa"
	mouse_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mouse_help.add_theme_color_override("font_color", Color("ded8cb"))
	controls_section.add_child(mouse_help)
	_add_settings_toggle(controls_section, "Indicaciones contextuales", "contextual_hints", contextual_hints_enabled)
	var reset_hints_button := Button.new()
	reset_hints_button.text = "MOSTRAR INDICACIONES DE NUEVO"
	reset_hints_button.pressed.connect(func() -> void: audio_manager.reset_hints())
	controls_section.add_child(reset_hints_button)
	var close_button := Button.new()
	close_button.text = "VOLVER"
	close_button.pressed.connect(_close_settings)
	content.add_child(close_button)

func _add_settings_section(parent: VBoxContainer, title: String) -> VBoxContainer:
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 6)
	parent.add_child(section)
	var heading := Label.new()
	heading.text = title
	heading.add_theme_font_size_override("font_size", 16)
	heading.add_theme_color_override("font_color", Color("d7b9a0"))
	section.add_child(heading)
	return section

func _add_volume_slider(parent: VBoxContainer, title: String, channel: String) -> void:
	var control := VBoxContainer.new()
	control.add_theme_constant_override("separation", 4)
	parent.add_child(control)
	var heading := Label.new()
	heading.text = "%s · %d%%" % [title, roundi(audio_manager.get_volume(channel) * 100.0)]
	control.add_child(heading)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = audio_manager.get_volume(channel) * 100.0
	slider.value_changed.connect(func(value: float) -> void:
		heading.text = "%s · %d%%" % [title, roundi(value)]
		audio_manager.set_volume(channel, value / 100.0)
	)
	control.add_child(slider)
	settings_sliders[channel] = slider

func _add_graphics_slider(parent: VBoxContainer, title: String, setting: String) -> void:
	var control := VBoxContainer.new()
	control.add_theme_constant_override("separation", 4)
	parent.add_child(control)
	var heading := Label.new()
	var current_value := float(audio_manager.get_graphics_setting(setting))
	heading.text = "%s · %d%%" % [title, roundi(current_value * 100.0)]
	control.add_child(heading)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = current_value * 100.0
	slider.value_changed.connect(func(value: float) -> void:
		heading.text = "%s · %d%%" % [title, roundi(value)]
		_set_graphics_setting(setting, value / 100.0)
	)
	control.add_child(slider)
	settings_sliders[setting] = slider

func _open_settings() -> void:
	settings_screen.show()

func _close_settings() -> void:
	settings_screen.hide()

func _quit_game() -> void:
	get_tree().quit()

func _set_fullscreen_mode(enabled: bool) -> void:
	get_window().mode = window_mode_for_fullscreen(enabled)

func _add_settings_toggle(parent: VBoxContainer, title: String, option: String, enabled: bool) -> void:
	var toggle := CheckButton.new()
	toggle.text = title
	toggle.button_pressed = enabled
	toggle.toggled.connect(func(value: bool) -> void: _set_display_option(option, value))
	parent.add_child(toggle)

func _add_settings_choice(parent: VBoxContainer, title: String, selected: String, labels: Array, values: Array, on_selected: Callable) -> void:
	var control := VBoxContainer.new()
	control.add_theme_constant_override("separation", 4)
	parent.add_child(control)
	var heading := Label.new()
	heading.text = title
	control.add_child(heading)
	var selector := OptionButton.new()
	var selected_index := 0
	for index in labels.size():
		selector.add_item(str(labels[index]))
		if values[index] == selected:
			selected_index = index
	selector.select(selected_index)
	selector.item_selected.connect(func(index: int) -> void: on_selected.call(str(values[index])))
	control.add_child(selector)

func _set_display_option(option: String, enabled: bool) -> void:
	audio_manager.set_display_option(option, enabled)
	match option:
		"offscreen_indicators":
			offscreen_indicators_enabled = enabled
			offscreen_indicators.visible = enabled
		"focus_glow":
			focus_glow_enabled = enabled
			_sync_visual_effect_visibility()
		"boost_glow":
			boost_glow_enabled = enabled
			_sync_visual_effect_visibility()
		"reality_flash":
			reality_flash_enabled = enabled
			_sync_visual_effect_visibility()
		"autumn_leaves":
			city.set_autumn_leaves_enabled(enabled)
		"blood_effects":
			blood_effects_enabled = enabled
		"boost_aura":
			boost_aura_enabled = enabled
			player.boost_aura_enabled = enabled
			player.queue_redraw()
		"explosion_particles":
			explosion_particles_enabled = enabled
		"vignette":
			vignette_enabled = enabled
			if vignette != null:
				vignette.visible = enabled
		"contextual_hints":
			contextual_hints_enabled = enabled
			if not enabled:
				_clear_hints()
func _set_damage_feedback_level(level: String) -> void:
	if level not in AudioManagerScript.DAMAGE_FEEDBACK_LEVELS:
		return
	damage_feedback_level = level
	audio_manager.set_damage_feedback_level(level)
	if level == "off":
		_clear_hit_feedback()
	elif hit_edge_flash_timer > 0.0 or hit_hud_feedback_timer > 0.0:
		_update_hit_feedback(0.0)

func _add_graphics_selector(parent: VBoxContainer, title: String, setting: String, labels: Array, values: Array) -> void:
	var control := VBoxContainer.new()
	control.add_theme_constant_override("separation", 4)
	parent.add_child(control)
	var heading := Label.new()
	heading.text = title
	control.add_child(heading)
	var selector := OptionButton.new()
	var selected_index := 0
	var current_value: Variant = audio_manager.get_graphics_setting(setting)
	for index in labels.size():
		selector.add_item(str(labels[index]))
		if is_equal_approx(float(values[index]), float(current_value)):
			selected_index = index
	selector.select(selected_index)
	selector.item_selected.connect(func(index: int) -> void: _set_graphics_setting(setting, values[index]))
	control.add_child(selector)
	graphics_selectors[setting] = selector

func _set_graphics_setting(setting: String, value: Variant) -> void:
	audio_manager.set_graphics_setting(setting, value)
	match setting:
		"resolution_scale":
			resolution_scale = float(audio_manager.get_graphics_setting(setting))
			_update_display_scale()
		"fps_limit":
			fps_limit = int(audio_manager.get_graphics_setting(setting))
			Engine.max_fps = fps_limit
		"lamp_glow_brightness":
			city.set_lamp_glow_brightness(float(audio_manager.get_graphics_setting(setting)))

func _sync_visual_effect_visibility() -> void:
	if focus_glow != null:
		focus_glow.visible = focus_glow_enabled and player.focus_active
	if boost_glow != null:
		boost_glow.visible = boost_glow_enabled and started and not paused and not over and player.boost_timer > 0.0
	if reality_flash_effect != null:
		reality_flash_effect.visible = reality_flash_enabled and reality_flash_active and started and not over
	if not reality_flash_enabled:
		_clear_reality_flash_kids()

func _style_meter(bar: ProgressBar, fill_color: Color) -> void:
	var background := StyleBoxFlat.new()
	background.bg_color = Color(0.08, 0.07, 0.11, 0.92)
	background.border_color = Color(0.34, 0.29, 0.38, 0.95)
	background.set_border_width_all(1)
	background.set_corner_radius_all(3)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", background)
	bar.add_theme_stylebox_override("fill", fill)

func _sync_focus_visuals() -> void:
	player.focus_active = started and not over and focus_active and player.focus_charge > 0.0
	focus_glow.visible = focus_glow_enabled and player.focus_active
	reality_flash_effect.visible = reality_flash_enabled and reality_flash_active and started and not over
	if not reality_flash_effect.visible:
		_clear_reality_flash_kids()
		return
	if reality_flash_selected_kids.is_empty():
		_select_reality_flash_kids()
	var progress := clampf(1.0 - reality_flash_timer / REALITY_FLASH_DURATION, 0.0, 1.0)
	var visual := reality_flash_visual_state(progress)
	var material := reality_flash_effect.material as ShaderMaterial
	material.set_shader_parameter("distortion", visual["distortion"])
	material.set_shader_parameter("monster_perception", visual["monster_perception"])
	material.set_shader_parameter("time_seconds", Time.get_ticks_msec() / 1000.0)
	for kid in reality_flash_selected_kids:
		if is_instance_valid(kid):
			kid.reality_flash_reveal = visual["child_reveal"]
			kid.queue_redraw()

func _clear_reality_flash_kids() -> void:
	for kid in reality_flash_selected_kids:
		if is_instance_valid(kid):
			kid.reality_flash_reveal = 0.0
			kid.queue_redraw()
	reality_flash_selected_kids.clear()

static func reality_flash_child_limit(visible_child_count: int, roll: float) -> int:
	var count := maxi(0, visible_child_count)
	if count <= 1:
		return count
	var minimum_reveal_count := ceili(float(count) * 0.75)
	var weights: Array[int] = []
	var total_weight := 0
	# Conserva la distribución original y cambia solo el mínimo y el máximo permitido.
	for reveal_count in range(minimum_reveal_count, count + 1):
		var distance := absf(float(reveal_count) - float(count) / 2.0)
		var weight := maxi(1, floori(float(count + 1) / 2.0) - ceili(distance))
		weights.append(weight)
		total_weight += weight
	var weighted_roll := clampf(roll, 0.0, 0.999999) * total_weight
	for index in weights.size():
		weighted_roll -= weights[index]
		if weighted_roll < 0.0:
			return minimum_reveal_count + index
	return count

static func reality_flash_has_enough_visible_actors(visible_actor_count: int, visible_kid_count: int) -> bool:
	return visible_actor_count > 0 and visible_kid_count * 4 >= visible_actor_count * 3

static func reality_flash_visual_state(progress: float) -> Dictionary:
	var t := clampf(progress, 0.0, 1.0)
	var reveal_start := REALITY_FLASH_PRELUDE / REALITY_FLASH_DURATION
	var reveal_end := (REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN) / REALITY_FLASH_DURATION
	var return_start := (REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN + REALITY_FLASH_CHILD_DURATION) / REALITY_FLASH_DURATION
	var monster_perception := 1.0 - _smooth_reality_flash(reveal_start, reveal_end, t) + _smooth_reality_flash(return_start, 1.0, t)
	var distortion := clampf(_reality_flash_pulse((reveal_start + reveal_end) * 0.5, (reveal_end - reveal_start) * 0.32, t) + 0.55 * _reality_flash_pulse((return_start + 1.0) * 0.5, (1.0 - return_start) * 0.32, t), 0.0, 1.0)
	return {"child_reveal": 1.0 - clampf(monster_perception, 0.0, 1.0), "distortion": distortion, "monster_perception": clampf(monster_perception, 0.0, 1.0)}

static func _smooth_reality_flash(start: float, finish: float, value: float) -> float:
	var t := clampf((value - start) / (finish - start), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _reality_flash_pulse(center: float, width: float, value: float) -> float:
	return exp(-pow((value - center) / width, 2.0))

func _select_reality_flash_kids() -> void:
	var visible_kids: Array[Node2D] = []
	var center: Vector2 = player.global_position
	var viewport_size := get_viewport().get_visible_rect().size
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		center = camera.get_screen_center_position()
		viewport_size /= camera.zoom
	for actor in police + kids:
		if not is_instance_valid(actor) or _is_reality_flash_actor_emerging(actor):
			continue
		var offset: Vector2 = actor.global_position - center
		if absf(offset.x) > viewport_size.x * 0.5 or absf(offset.y) > viewport_size.y * 0.5:
			continue
		if kids.has(actor):
			visible_kids.append(actor)
	for index in range(visible_kids.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var swap := visible_kids[index]
		visible_kids[index] = visible_kids[swap_index]
		visible_kids[swap_index] = swap
	var chosen_count := reality_flash_child_limit(visible_kids.size(), rng.randf())
	for index in chosen_count:
		reality_flash_selected_kids.append(visible_kids[index])

func _on_action_pressed() -> void:
	if over:
		var restart_test := test_mode
		_reset_run()
		_start_game(restart_test)
	elif not started:
		_start_game()
	else:
		_set_paused(false)

func _restart_current_run() -> void:
	if not started:
		return
	var restart_test_mode := test_mode
	_reset_run()
	_start_game(restart_test_mode)

func _start_game(start_test_mode: bool = false) -> void:
	_clear_menu_preview_kids()
	city.randomize_decorations()
	started = true
	paused = false
	over = false
	game_elapsed = 0.0
	test_mode = start_test_mode
	settings_screen.hide()
	audio_manager.start_music()
	player.active = true
	overlay.hide()
	help_label.text = ""
	help_label.hide()
	controls_label.show()
	final_score_panel.hide()
	records_label.hide()
	menu_button.hide()
	test_room_button.hide()
	settings_button.hide()
	pause_restart_button.hide()
	exit_button.hide()
	test_panel.visible = test_mode
	_set_gameplay_hud_visible(true)
	_sync_aim_cursor()
	if test_mode:
		player.focus_charge = FOCUS_METER_MAX
		player.heals = 99
		player.candies = 99
		player.ufo_waves = 99
		player.stealth_charges = 99
		player.armor = 3
		player.owns_weapons.fill(true)
		player.ammo.fill(99)
		player.ammo[0] = 0
		player.ammo[1] = 0
		test_status_label.text = "Sala lista. La progresión automática está desactivada."
	else:
		_spawn_initial_kids()
		_spawn_initial_police()

func _start_test_room() -> void:
	_reset_run()
	_start_game(true)

func _spawn_menu_preview_kids() -> void:
	if not preview_kids.is_empty():
		return
	var candidates: Array[Dictionary] = []
	for building in city.buildings:
		var exit := KidScript.building_exit(building)
		var home_position := exit - Vector2(0, 12)
		var distance := home_position.distance_to(player.global_position)
		if distance > 90.0 and distance < 420.0 and not city.is_pedestrian_position_blocked(exit):
			candidates.append(building)
	for _index in 6:
		var visit: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
		var home := KidScript.choose_home_building(city.buildings, visit, rng)
		var offset_angle := rng.randf_range(0.0, TAU)
		var offset := Vector2(cos(offset_angle), sin(offset_angle)) * 14.0
		var kid: Node2D = KidScript.new()
		kid.configure(city, self, visit, home, offset, rng.randi_range(0, 3), rng)
		add_child(kid)
		preview_kids.append(kid)

func _clear_menu_preview_kids() -> void:
	for kid in preview_kids:
		if is_instance_valid(kid):
			kid.queue_free()
	preview_kids.clear()

static func clamp_test_spawn_count(count: int) -> int:
	return clampi(count, 1, 8)

func _on_test_spawn_pressed(spawn_button: Button) -> void:
	var rank_id: String = str(test_enemy_select.get_item_metadata(test_enemy_select.selected))
	var count := clamp_test_spawn_count(roundi(test_count_input.value))
	test_count_input.value = count
	var spawned := spawn_test_enemies(rank_id, count)
	if spawned == count:
		test_status_label.text = "Generados: %d" % spawned
	else:
		test_status_label.text = "Generados: %d. No hubo espacio para más." % spawned
	spawn_button.release_focus()

func spawn_test_enemies(enemy_id: String, count: int = 1) -> int:
	if not test_mode or not started or over or not TEST_ENEMY_IDS.has(enemy_id):
		return 0
	var amount := clamp_test_spawn_count(count)
	var spawned := 0
	for _index in amount:
		if enemy_id == "kid":
			if _spawn_test_kid():
				spawned += 1
			continue
		var actor = PoliceScript.new()
		actor.city_world = city
		actor.player = player
		actor.game = self
		actor.configure_rank(enemy_id)
		var spawn_position := _test_enemy_spawn_position(actor)
		if spawn_position.x < 0.0:
			actor.free()
			break
		actor.position = spawn_position
		actor.block_origin = spawn_position.snapped(Vector2(CityWorld.BLOCK_SIZE, CityWorld.BLOCK_SIZE))
		actor.vehicle_angle = spawn_position.direction_to(player.global_position).angle()
		actor.alerted = true
		actor.pursuing = true
		actor.fire_cooldown = rng.randf_range(0.4, 1.4)
		_play_arrival_sound(enemy_id)
		add_child(actor)
		police.append(actor)
		spawned += 1
	return spawned

func _spawn_test_kid() -> bool:
	var camera: Camera2D = player.get_node("Camera2D")
	var view_size: Vector2 = get_viewport_rect().size / camera.zoom
	var max_distance := minf(320.0, minf(view_size.x * 0.4, view_size.y * 0.4))
	var candidates: Array[Dictionary] = []
	for building in city.buildings:
		var exit_position: Vector2 = KidScript.building_exit(building)
		var distance := exit_position.distance_to(player.global_position)
		if distance < 80.0 or distance > max_distance or city.is_pedestrian_position_blocked(exit_position):
			continue
		var crowded := false
		for other in police:
			if is_instance_valid(other) and exit_position.distance_to(other.global_position) < other.actor_radius + 52.0:
				crowded = true
				break
		for kid in kids:
			if is_instance_valid(kid) and exit_position.distance_to(kid.global_position) < 64.0:
				crowded = true
				break
		if not crowded:
			candidates.append(building)
	if candidates.is_empty():
		return false
	var visit: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
	var home := KidScript.choose_home_building(city.buildings, visit, rng)
	var kid = KidScript.new()
	kid.configure(city, self, visit, home, Vector2.ZERO, rng.randi_range(0, 3), rng)
	kid.emerging_timer = 0.0
	add_child(kid)
	kids.append(kid)
	return true

func _test_enemy_spawn_position(actor: Node2D) -> Vector2:
	var camera: Camera2D = player.get_node("Camera2D")
	var view_size := get_viewport_rect().size / camera.zoom
	var helicopter: bool = actor.rank_id == "helicopter"
	var max_radius := minf(320.0, maxf(230.0, view_size.x * 0.38)) if helicopter else maxf(100.0, minf(340.0, minf(view_size.x, view_size.y) * 0.42))
	var min_radius := minf(250.0, max_radius) if helicopter else minf(190.0, max_radius * 0.62)
	for _attempt in 120:
		var angle := (0.0 if rng.randf() < 0.5 else PI) + rng.randf_range(-0.225, 0.225) if helicopter else rng.randf_range(0.0, TAU)
		var candidate: Vector2 = player.global_position + Vector2.from_angle(angle) * rng.randf_range(min_radius, max_radius)
		var radius: float = actor.actor_radius
		if candidate.x < radius + 20.0 or candidate.y < radius + 20.0 or candidate.x > CityWorld.MAP_SIZE.x - radius - 20.0 or candidate.y > CityWorld.MAP_SIZE.y - radius - 20.0:
			continue
		if not actor.airborne and actor.rank_id != "specter":
			var blocked: bool = city.is_actor_position_blocked(candidate, 0.0, actor.collision_radius, actor.collision_radius, 0.0, 0.0) if actor.vehicle_type in ["patrol", "van", "tank", "exosuit", "mech"] else city.is_pedestrian_position_blocked(candidate)
			if blocked:
				continue
		var crowded := false
		for other in police:
			if is_instance_valid(other) and candidate.distance_to(other.global_position) < radius + other.actor_radius + 28.0:
				crowded = true
				break
		if crowded:
			continue
		for kid in kids:
			if is_instance_valid(kid) and candidate.distance_to(kid.global_position) < radius + 40.0:
				crowded = true
				break
		if not crowded:
			return candidate
	return Vector2(-1.0, -1.0)

func _reset_test_room() -> void:
	if not test_mode:
		return
	_reset_run()
	_start_game(true)
	test_status_label.text = "Sala reiniciada."

func _exit_test_room() -> void:
	if not test_mode:
		return
	_return_to_menu()

func _return_to_menu() -> void:
	_reset_run()
	started = false
	paused = false
	over = false
	player.active = false
	settings_screen.hide()
	test_panel.hide()
	pause_restart_button.hide()
	_set_menu_title("UMBRA", true)
	help_label.text = ""
	help_label.hide()
	controls_label.hide()
	_set_gameplay_hud_visible(false)
	final_score_panel.hide()
	records_label.hide()
	action_button.text = "COMENZAR"
	menu_button.hide()
	test_room_button.visible = true
	settings_button.show()
	exit_button.show()
	_set_overlay_style(MENU_OVERLAY_COLOR, 1.0)
	overlay.show()
	_spawn_menu_preview_kids()
	_sync_boost_visuals()
	_sync_aim_cursor()

static func get_kid_target(kills: int) -> int:
	return maxi(2, 7 - floori(float(kills) / 3.0))

static func get_kid_target_for_enemy_count(kills: int, active_enemy_count: int) -> int:
	return maxi(0, get_kid_target(kills) - floori(float(active_enemy_count) / 8.0))

static func get_patrol_quota(current_score: int) -> int:
	if current_score >= 20000:
		return 3
	if current_score >= 5000:
		return 2
	if current_score >= 2500:
		return 1
	return 0

static func get_patrol_target(current_score: int) -> int:
	var quota := get_patrol_quota(current_score)
	if quota > 0:
		return CityWorld.CITY_COLUMNS * CityWorld.CITY_ROWS * quota
	return 24 if current_score >= 1500 else INITIAL_CITY_PATROL_COUNT

# Las armas de fuego son los índices 2 a 8; el cuchillo (1) no cuenta.
func player_has_firearm() -> bool:
	for index in range(2, player.owns_weapons.size()):
		if player.owns_weapons[index]:
			return true
	return false

# El empuje por fallos solo ayuda mientras el jugador no tiene ningún arma de fuego.
func weapon_drop_pity() -> int:
	return 0 if player_has_firearm() else weapon_drop_misses

# Probabilidad de que un policía armado suelte su arma; crece con cada arma que no cayó para evitar rachas largas.
static func weapon_drop_chance(rank_tier: int, consecutive_misses: int) -> float:
	var base := minf(0.52, 0.28 + 0.035 * rank_tier)
	return minf(1.0, base + WEAPON_DROP_MISS_BONUS * maxi(0, consecutive_misses))

static func get_medkit_drop_chance(rank_tier: int, stored_heals: int = 0) -> float:
	var base_chance := minf(0.25, 0.10 + maxi(0, rank_tier) * 0.02)
	return base_chance * (1.0 - clampf(float(stored_heals) / float(MAX_STORED_HEALS), 0.0, 1.0))

static func get_vest_drop_chance(rank_tier: int, current_armor: int = 0) -> float:
	var base_chance := minf(0.30, 0.10 + maxi(0, rank_tier) * 0.025)
	return base_chance * (1.0 - clampf(float(current_armor) / 3.0, 0.0, 1.0))

static func get_candy_drop_chance(rank_tier: int) -> float:
	return minf(0.12, 0.02 + maxi(0, rank_tier) * 0.01)

static func get_vehicle_candy_drop_chance(rank_tier: int) -> float:
	return minf(0.40, 0.30 + maxi(0, rank_tier - 2) * 0.025)

static func get_focus_candy_drop_chance(rank_tier: int) -> float:
	return minf(0.30, 0.15 + maxi(0, rank_tier) * 0.025)

static func get_vehicle_focus_candy_drop_chance(rank_tier: int) -> float:
	return minf(0.12, get_vehicle_candy_drop_chance(rank_tier) * get_focus_candy_drop_chance(rank_tier))

static func get_grenade_drop_chance(rank_tier: int) -> float:
	return minf(0.25, 0.10 + maxi(0, rank_tier) * 0.015)

static func get_ammo_drop_weight(weapon_index: int) -> float:
	return 0.25 if weapon_index in [4, 5] else 1.0

static func get_ammo_drop_weapon_indexes(rank_id: String) -> Array[int]:
	var weapon_indexes: Array[int] = [2, 3, 4, 5, 6]
	if rank_id == "exosuit":
		weapon_indexes.append(8)
	return weapon_indexes

static func get_active_police_limit(current_score: int) -> int:
	return mini(60, INITIAL_CITY_PATROL_COUNT + floori(float(current_score) / REINFORCEMENT_SCORE_STEP))

static func is_in_auto_aim_view(target_position: Vector2, view_center: Vector2, view_size: Vector2) -> bool:
	return absf(target_position.x - view_center.x) <= view_size.x * 0.5 and absf(target_position.y - view_center.y) <= view_size.y * 0.5

func get_world_delta(real_delta: float) -> float:
	return real_delta * FOCUS_TIME_SCALE if focus_active else real_delta

static func enemy_difficulty_pressure(elapsed: float, current_score: int, is_test_mode := false) -> float:
	if is_test_mode:
		return 1.0
	var pressure_growth := log(1.0 + maxf(0.0, elapsed) / 120.0) * 0.06 + float(maxi(0, current_score)) / 90000.0
	return 1.0 + minf(0.25, pressure_growth)

func get_enemy_difficulty_pressure() -> float:
	return enemy_difficulty_pressure(game_elapsed, score, test_mode)

func _update_focus(real_delta: float, focus_pressed: bool) -> void:
	reality_flash_timer = maxf(0.0, reality_flash_timer - real_delta)
	if focus_requires_release and not focus_pressed:
		focus_requires_release = false
	var focus_before: float = player.focus_charge
	var can_activate: bool = focus_pressed and not focus_requires_release and player.focus_charge > 0.0
	if can_activate:
		player.focus_charge = maxf(0.0, player.focus_charge - real_delta * FOCUS_DRAIN_RATE)
	focus_active = can_activate and player.focus_charge > 0.0
	if focus_active:
		_mark_hint_learned("focus")
	var flash_focus_required := REALITY_FLASH_DURATION * FOCUS_DRAIN_RATE
	if focus_active and reality_flash_trigger == null:
		var latest_viable_trigger := FOCUS_METER_MAX - flash_focus_required
		reality_flash_trigger = rng.randf_range(0.01, latest_viable_trigger) if rng.randf() < 0.5 else -1.0
	var spent_before := reality_flash_spent
	var spent_now: float = focus_before - player.focus_charge if can_activate else 0.0
	var spent_total: float = spent_before + spent_now
	if focus_active and player.focus_charge >= flash_focus_required and float(reality_flash_trigger if reality_flash_trigger != null else -1.0) >= 0.0 and spent_before < float(reality_flash_trigger) and spent_total >= float(reality_flash_trigger) and _reality_flash_central_kid_count() > 0:
		reality_flash_timer = REALITY_FLASH_DURATION
		audio_manager.play_event("realityFlashGlitch", REALITY_FLASH_DURATION)
	reality_flash_spent = spent_total
	if reality_flash_spent >= FOCUS_METER_MAX - 0.000001:
		reality_flash_spent = maxf(0.0, reality_flash_spent - FOCUS_METER_MAX)
		reality_flash_trigger = null
	reality_flash_active = focus_active and reality_flash_timer > 0.0

# Niños de la zona central si al menos el 75 % de los actores centrales son niños; 0 si no se cumple.
func _reality_flash_central_kid_count() -> int:
	var visible_actor_count := 0
	var visible_kid_count := 0
	var center: Vector2 = player.global_position
	var viewport_size := get_viewport().get_visible_rect().size
	var camera := get_viewport().get_camera_2d()
	if camera != null:
		center = camera.get_screen_center_position()
		viewport_size /= camera.zoom
	for actor in police + kids:
		if not is_instance_valid(actor) or _is_reality_flash_actor_emerging(actor):
			continue
		var offset: Vector2 = actor.global_position - center
		if absf(offset.x) > viewport_size.x * 0.3 or absf(offset.y) > viewport_size.y * 0.3:
			continue
		visible_actor_count += 1
		if kids.has(actor):
			visible_kid_count += 1
	return visible_kid_count if reality_flash_has_enough_visible_actors(visible_actor_count, visible_kid_count) else 0

func _is_reality_flash_actor_emerging(actor: Node2D) -> bool:
	if actor is KidScript:
		return (actor as KidScript).emerging_timer > 0.0
	return (actor as PoliceScript).emerging > 0.0

func _update_auto_aim() -> void:
	player.auto_aim_active = auto_aim_active and started and not paused and not over
	if not player.auto_aim_active:
		auto_aim_target = null
		return
	var view_center: Vector2 = player.global_position
	var view_size: Vector2 = get_viewport().get_visible_rect().size
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera != null:
		view_center = camera.get_screen_center_position()
		view_size /= camera.zoom
	var nearest_distance_squared := INF
	auto_aim_target = null
	var auto_aim_bounds := Rect2(view_center - view_size * 0.5, view_size).grow(1.0)
	for candidate in _collect_actors_in_bounds(auto_aim_bounds):
		if not is_instance_valid(candidate) or not candidate.can_be_auto_aimed():
			continue
		if not is_in_auto_aim_view(candidate.global_position, view_center, view_size):
			continue
		var distance_squared: float = player.global_position.distance_squared_to(candidate.global_position)
		if distance_squared < nearest_distance_squared:
			nearest_distance_squared = distance_squared
			auto_aim_target = candidate
	if auto_aim_target != null:
		player.aim_at(auto_aim_target.global_position)

static func choose_patrol_rank(current_score: int, roll: float) -> String:
	var available := [{"id": "officer", "weight": 2.4}]
	if current_score >= 1500:
		available.append({"id": "soldier", "weight": 1.7})
	if current_score >= 4000:
		available.append({"id": "patrol", "weight": 1.4})
	if current_score >= 7000:
		available.append({"id": "van", "weight": 1.2})
	if current_score >= 11000:
		available.append({"id": "tank", "weight": 1.0})
	var weight_total := 0.0
	for rank in available:
		weight_total += rank["weight"]
	var weighted_roll := clampf(roll, 0.0, 1.0) * weight_total
	for rank in available:
		weighted_roll -= rank["weight"]
		if weighted_roll < 0.0:
			return rank["id"]
	return available.back()["id"]

static func choose_reinforcement_rank(current_score: int, roll: float, allow_mech := true, allow_specter := false) -> String:
	var available := [{"id": "officer", "min_score": 0, "weight": 2.4}]
	var ranks := [
		{"id": "soldier", "min_score": 1500, "weight": 1.7},
		{"id": "patrol", "min_score": 4000, "weight": 1.4},
		{"id": "van", "min_score": 7000, "weight": 1.2},
		{"id": "tank", "min_score": 11000, "weight": 1.0},
		{"id": "helicopter", "min_score": 16000, "weight": 0.8},
		{"id": "exosuit", "min_score": 24000, "weight": 0.6},
		{"id": "mech", "min_score": 35000, "weight": 0.4},
		{"id": "specter", "min_score": 70000, "weight": 0.4}
	]
	for rank in ranks:
		if current_score >= rank["min_score"] and (rank["id"] != "mech" or allow_mech) and (rank["id"] != "specter" or allow_specter):
			available.append(rank)
	var weight_total := 0.0
	for rank in available:
		weight_total += rank["weight"]
	var weighted_roll := clampf(roll, 0.0, 1.0) * weight_total
	for rank in available:
		weighted_roll -= rank["weight"]
		if weighted_roll < 0.0:
			return rank["id"]
	return available.back()["id"]

# Rectángulo del mundo que muestra la cámara ahora mismo.
func camera_view_rect() -> Rect2:
	var camera: Camera2D = player.get_node("Camera2D")
	var view_size: Vector2 = get_viewport_rect().size / camera.zoom
	var active_camera: Camera2D = get_viewport().get_camera_2d()
	var center: Vector2 = active_camera.get_screen_center_position() if active_camera != null else player.global_position
	return Rect2(center - view_size * 0.5, view_size)

static func position_is_inside_view(position: Vector2, view: Rect2, margin: float) -> bool:
	return view.grow(margin).has_point(position)

static func can_spawn_kid_at_building(building: Dictionary, existing_kids: Array) -> bool:
	for kid in existing_kids:
		if is_instance_valid(kid) and kid.waiting_at_house and not kid.going_home and kid.visit_building == building:
			return false
	return true

func _spawn_initial_police() -> void:
	var sectors := range(CityWorld.CITY_COLUMNS * CityWorld.CITY_ROWS)
	sectors.shuffle()
	var view := camera_view_rect()
	var spawned := 0
	for sector in sectors:
		if spawned >= INITIAL_CITY_PATROL_COUNT:
			break
		var sector_index: int = int(sector)
		var column: int = sector_index % CityWorld.CITY_COLUMNS
		var row: int = int(sector_index / CityWorld.CITY_COLUMNS)
		var block_origin := Vector2(column, row) * CityWorld.BLOCK_SIZE
		var spawn := Vector2(-1.0, -1.0)
		for attempt in 80:
			var candidate := block_origin + Vector2(rng.randf_range(40, 600), rng.randf_range(40, 600))
			if player.position.distance_to(candidate) >= 520.0 and not position_is_inside_view(candidate, view, SPAWN_VIEW_MARGIN + PoliceScript.ACTOR_RADIUS) and not city.is_pedestrian_position_blocked(candidate):
				spawn = candidate
				break
		if spawn.x < 0.0:
			continue
		spawned += 1
		var officer = PoliceScript.new()
		officer.city_world = city
		officer.player = player
		officer.game = self
		officer.configure_rank("officer")
		officer.block_origin = block_origin
		officer.fire_cooldown = rng.randf_range(0.0, 1.45)
		officer.is_patrol = true
		officer.patrol_column = column
		officer.patrol_row = row
		officer.position = spawn
		add_child(officer)
		police.append(officer)
		officer._choose_patrol_target()

func _spawn_initial_kids() -> void:
	for row in CityWorld.CITY_ROWS:
		for column in CityWorld.CITY_COLUMNS:
			var block_buildings: Array = city.buildings_by_block[Vector2i(column, row)]
			var first_building := rng.randi_range(0, block_buildings.size() - 1)
			var group_roll := rng.randf()
			var group_count := initial_kid_group_count(group_roll)
			for group_index in group_count:
				var visit_building: Dictionary = block_buildings[(first_building + group_index) % block_buildings.size()]
				var home_building: Dictionary = KidScript.choose_home_building(city.buildings, visit_building, rng)
				var size_roll := rng.randf()
				var group_size := 3 if row == 0 and column == 0 and group_index == 0 else initial_kid_group_size(size_roll)
				var variants := _random_kid_variants(group_size)
				var rotation := rng.randf_range(0.0, TAU)
				var group_state := {"visit_building": visit_building, "previous_building": {}, "members": [], "phase": "walking"}
				for index in group_size:
					var angle := rotation + float(index) * TAU / float(group_size)
					var offset := Vector2(cos(angle), sin(angle)) * 14.0
					var kid = KidScript.new()
					kid.configure(city, self, visit_building, home_building, offset, variants[index], rng, group_state, index, group_size, index == 0)
					add_child(kid)
					kids.append(kid)

func _random_kid_variants(count: int) -> Array[int]:
	var variants: Array[int] = [0, 1, 2, 3]
	for index in range(variants.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var value := variants[index]
		variants[index] = variants[swap_index]
		variants[swap_index] = value
	variants.resize(count)
	return variants

# Los niños nuevos salen de casas fuera de la vista y a una distancia razonable del jugador.
func _spawn_kid() -> void:
	var view := camera_view_rect()
	var max_distance := view.size.length() * 0.5 + KID_SPAWN_EXTRA_DISTANCE
	var candidates: Array[Dictionary] = []
	for building in city.buildings:
		var exit_position: Vector2 = KidScript.building_exit(building)
		if position_is_inside_view(exit_position, view, SPAWN_VIEW_MARGIN):
			continue
		if exit_position.distance_to(player.position) <= max_distance and not city.is_pedestrian_position_blocked(exit_position) and can_spawn_kid_at_building(building, kids):
			candidates.append(building)
	for attempt in 6:
		if candidates.is_empty():
			return
		var visit: Dictionary = candidates[rng.randi_range(0, candidates.size() - 1)]
		var home := KidScript.choose_home_building(city.buildings, visit, rng)
		var kid = KidScript.new()
		kid.configure(city, self, visit, home, Vector2.ZERO, rng.randi_range(0, 3), rng)
		# La puerta de aproximación puede desplazarse hacia la vista; en ese caso se descarta y se elige otra casa.
		if position_is_inside_view(kid.position, view, 0.0):
			kid.free()
			candidates.erase(visit)
			continue
		add_child(kid)
		kids.append(kid)
		return

func _update_world_population(delta: float) -> void:
	if test_mode:
		return
	ufo_respawn_timer = maxf(0.0, ufo_respawn_timer - delta)
	if kids.size() < get_kid_target_for_enemy_count(kill_count, police.size()) and rng.randf() < delta * 0.65:
		_spawn_kid()
	_update_city_patrols(delta)

func _try_call_reinforcement() -> bool:
	if test_mode or not alerted or score < next_reinforcement_score:
		return false
	if not _spawn_reinforcement():
		return false
	next_reinforcement_score = score + REINFORCEMENT_SCORE_STEP
	return true

func _spawn_reinforcement() -> bool:
	var active_reinforcements := police.filter(func(actor: Node2D) -> bool: return is_instance_valid(actor) and not actor.is_patrol)
	if active_reinforcements.size() >= get_active_police_limit(score):
		return false
	var first_helicopter := score >= 16000 and helicopter_spawn_count == 0
	var active_mechs := active_reinforcements.filter(func(actor: Node2D) -> bool: return actor.rank_id == "mech").size()
	var mech_ready := score >= 35000 and helicopter_spawn_count > mech_spawn_count and active_mechs < MAX_ACTIVE_MECHS
	var ufo_ready := score >= 50000 and mech_spawn_count > 0 and ufo_respawn_timer <= 0.0 and not _has_active_ufo()
	var specter_ready := score >= 70000 and ufo_spawn_count > 0
	var rank_id := ""
	if first_helicopter:
		rank_id = "helicopter"
	elif mech_ready and mech_spawn_count == 0:
		rank_id = "mech"
	elif ufo_ready and ufo_spawn_count == 0:
		rank_id = "ufo"
	elif specter_ready and specter_spawn_count == 0:
		rank_id = "specter"
	elif ufo_ready:
		rank_id = "ufo"
	else:
		rank_id = choose_reinforcement_rank(score, rng.randf(), mech_ready, specter_ready)
	return _spawn_rank(rank_id)

func _spawn_rank(rank_id: String) -> bool:
	var actor = PoliceScript.new()
	actor.city_world = city
	actor.player = player
	actor.game = self
	actor.configure_rank(rank_id)
	var spawn_position := _reinforcement_spawn_position(actor, rank_id == "specter")
	if spawn_position.x < 0.0:
		return false
	actor.position = spawn_position
	actor.block_origin = spawn_position.snapped(Vector2(CityWorld.BLOCK_SIZE, CityWorld.BLOCK_SIZE))
	actor.vehicle_angle = spawn_position.direction_to(player.global_position).angle()
	actor.alerted = true
	actor.pursuing = true
	actor.fire_cooldown = rng.randf_range(0.4, 1.4)
	_play_arrival_sound(rank_id)
	if rank_id == "ufo":
		actor.dash_timer = rng.randf_range(0.25, 0.55)
	add_child(actor)
	police.append(actor)
	match rank_id:
		"helicopter":
			helicopter_spawn_count += 1
		"mech":
			mech_spawn_count += 1
		"ufo":
			ufo_spawn_count += 1
		"specter":
			specter_spawn_count += 1
	return true

func _play_arrival_sound(rank_id: String) -> void:
	var sounds := {"helicopter": "helicopterArrive", "exosuit": "exosuitArrive", "mech": "mechArrive", "ufo": "ufoArrive", "specter": "specterArrive"}
	if sounds.has(rank_id):
		audio_manager.play_event(sounds[rank_id])

func _reinforcement_spawn_position(actor: Node2D, inside_view: bool) -> Vector2:
	var camera: Camera2D = player.get_node("Camera2D")
	var view_size: Vector2 = get_viewport_rect().size / camera.zoom
	var active_camera: Camera2D = get_viewport().get_camera_2d()
	var center: Vector2 = active_camera.get_screen_center_position() if active_camera != null else player.global_position
	if inside_view:
		var margin_x := minf(48.0, view_size.x * 0.2)
		var margin_y := minf(48.0, view_size.y * 0.2)
		var min_x := maxf(0.0, center.x - view_size.x * 0.5 + margin_x)
		var max_x := minf(CityWorld.MAP_SIZE.x, center.x + view_size.x * 0.5 - margin_x)
		var min_y := maxf(0.0, center.y - view_size.y * 0.5 + margin_y)
		var max_y := minf(CityWorld.MAP_SIZE.y, center.y + view_size.y * 0.5 - margin_y)
		var minimum_distance := minf(220.0, minf(view_size.x, view_size.y) * 0.3)
		var best_point := center
		var best_distance := -1.0
		for attempt in 48:
			var candidate := Vector2(rng.randf_range(min_x, max_x), rng.randf_range(min_y, max_y))
			var candidate_distance: float = candidate.distance_to(center)
			if candidate_distance > best_distance:
				best_point = candidate
				best_distance = candidate_distance
			if candidate_distance >= minimum_distance and not enemy_group_position_is_crowded(candidate, actor.actor_radius, actor.airborne):
				return candidate
		return best_point
	var half_size: Vector2 = view_size * 0.5 + Vector2.ONE * (actor.actor_radius + 24.0)
	var preferred_sides: Array[Vector2] = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	if player.has_moved:
		preferred_sides.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.dot(player.last_move) > b.dot(player.last_move))
	var best_point := Vector2(-1.0, -1.0)
	var best_clearance := -INF
	for attempt in 100:
		var side_index := 0
		if player.has_moved:
			var side_roll := rng.randf()
			side_index = 0 if side_roll < 0.55 else (1 if side_roll < 0.75 else (2 if side_roll < 0.95 else 3))
		else:
			side_index = rng.randi_range(0, 3)
		var side: Vector2 = preferred_sides[side_index]
		var candidate := Vector2.ZERO
		if absf(side.y) > 0.5:
			candidate = Vector2(center.x + rng.randf_range(-half_size.x + 24.0, half_size.x - 24.0), center.y + side.y * half_size.y)
		else:
			candidate = Vector2(center.x + side.x * half_size.x, center.y + rng.randf_range(-half_size.y + 24.0, half_size.y - 24.0))
		var boundary_margin: float = maxf(25.0, actor.actor_radius + 20.0)
		if candidate.x < boundary_margin or candidate.y < boundary_margin or candidate.x > CityWorld.MAP_SIZE.x - boundary_margin or candidate.y > CityWorld.MAP_SIZE.y - boundary_margin:
			continue
		var blocked := false
		if not actor.airborne:
			if actor.vehicle_type in ["patrol", "van", "tank", "exosuit", "mech"]:
				var radius: float = actor.collision_radius
				blocked = city.is_actor_position_blocked(candidate, 0.0, radius, radius, 0.0, 0.0)
			else:
				blocked = city.is_pedestrian_position_blocked(candidate)
		if blocked:
			continue
		var clearance := INF
		var search_radius: float = actor.actor_radius + 80.0
		for other in actors_in_bounds(Rect2(candidate - Vector2.ONE * search_radius, Vector2.ONE * search_radius * 2.0)):
			var other_radius: float = other.actor_radius if other is PoliceScript else 12.0
			clearance = minf(clearance, candidate.distance_to(other.global_position) - actor.actor_radius - other_radius - 28.0)
		if clearance > best_clearance:
			best_point = candidate
			best_clearance = clearance
		if clearance >= 0.0:
			return candidate
	return best_point

func _has_active_ufo() -> bool:
	for actor in police:
		if is_instance_valid(actor) and actor.rank_id == "ufo":
			return true
	return false

func _spawn_alien_troops(origin: Vector2) -> void:
	for index in 3:
		var angle := TAU * float(index) / 3.0
		var position := origin + Vector2.from_angle(angle) * 38.0
		position.x = clampf(position.x, 20.0, CityWorld.MAP_SIZE.x - 20.0)
		position.y = clampf(position.y, 20.0, CityWorld.MAP_SIZE.y - 20.0)
		var troop = PoliceScript.new()
		troop.city_world = city
		troop.player = player
		troop.game = self
		troop.configure_rank("alienTroop")
		troop.stealth_dropper = index == 0
		troop.position = position
		troop.block_origin = position.snapped(Vector2(CityWorld.BLOCK_SIZE, CityWorld.BLOCK_SIZE))
		troop.alerted = true
		troop.pursuing = true
		add_child(troop)
		police.append(troop)

func _update_city_patrols(delta: float) -> void:
	if test_mode:
		return
	var current_score: int = score
	var quota := get_patrol_quota(current_score)
	var patrols: Array[Node2D] = police.filter(func(officer: Node2D) -> bool: return is_instance_valid(officer) and officer.is_patrol)
	var target := get_patrol_target(current_score)
	if quota == 0 and patrols.size() >= target:
		patrol_spawn_timer = 0.0
		return
	var occupancy := PackedInt32Array()
	occupancy.resize(CityWorld.CITY_COLUMNS * CityWorld.CITY_ROWS)
	for officer in patrols:
		var column: int = clampi(officer.patrol_column, 0, CityWorld.CITY_COLUMNS - 1)
		var row: int = clampi(officer.patrol_row, 0, CityWorld.CITY_ROWS - 1)
		occupancy[row * CityWorld.CITY_COLUMNS + column] += 1
	var minimum := 2147483647
	for count in occupancy:
		if quota == 0 or count < quota:
			minimum = mini(minimum, count)
	if minimum == 2147483647:
		patrol_spawn_timer = 0.0
		return
	var sectors: Array[int] = []
	for index in occupancy.size():
		if occupancy[index] == minimum and (quota == 0 or occupancy[index] < quota):
			sectors.append(index)
	if sectors.is_empty():
		patrol_spawn_timer = 0.0
		return
	patrol_spawn_timer = maxf(0.0, patrol_spawn_timer - delta)
	if patrol_spawn_timer > 0.0:
		return
	var sector := sectors[rng.randi_range(0, sectors.size() - 1)]
	if _spawn_city_patrol(sector % CityWorld.CITY_COLUMNS, int(sector / CityWorld.CITY_COLUMNS)):
		patrol_spawn_timer = maxf(0.45, 1.5 / (1.0 + float(current_score) / 15000.0))
	else:
		patrol_spawn_timer = 0.5

func _spawn_city_patrol(column: int, row: int) -> bool:
	var rank_id := choose_patrol_rank(score, rng.randf())
	var is_vehicle := rank_id in ["patrol", "van", "tank"]
	var actor_radius := 32.0 if rank_id == "tank" else (28.0 if is_vehicle else 15.0)
	var collision_radius := 27.0 if rank_id == "tank" else 21.0
	var block_origin := Vector2(column, row) * CityWorld.BLOCK_SIZE
	var best_position := Vector2.ZERO
	var best_clearance := -INF
	var view := camera_view_rect()
	for attempt in 80:
		var candidate := block_origin + Vector2(rng.randf_range(40.0, 600.0), rng.randf_range(40.0, 600.0))
		if position_is_inside_view(candidate, view, SPAWN_VIEW_MARGIN + actor_radius):
			continue
		var blocked: bool = city.is_actor_position_blocked(candidate, 0.0, collision_radius, collision_radius, 0.0, 0.0) if is_vehicle else city.is_pedestrian_position_blocked(candidate)
		if blocked:
			continue
		if enemy_group_position_is_crowded(candidate, actor_radius, false):
			continue
		var clearance := candidate.distance_to(player.position) - 520.0
		var search_radius: float = actor_radius + 32.0 + 260.0
		for other in actors_in_bounds(Rect2(candidate - Vector2.ONE * search_radius, Vector2.ONE * search_radius * 2.0)):
			if other is PoliceScript and other.is_patrol:
				clearance = minf(clearance, candidate.distance_to(other.position) - actor_radius - other.actor_radius - 260.0)
		if clearance > best_clearance:
			best_position = candidate
			best_clearance = clearance
		if clearance >= 0.0:
			break
	if best_clearance == -INF:
		return false
	var officer = PoliceScript.new()
	officer.city_world = city
	officer.player = player
	officer.game = self
	officer.configure_rank(rank_id)
	officer.block_origin = block_origin
	officer.fire_cooldown = rng.randf_range(0.0, 1.45)
	officer.position = best_position
	if officer.vehicle_type != "":
		officer.vehicle_angle = best_position.direction_to(player.position).angle()
	officer.is_patrol = true
	officer.patrol_column = column
	officer.patrol_row = row
	add_child(officer)
	police.append(officer)
	officer._choose_patrol_target()
	return true

func remove_kid(kid: Node2D) -> void:
	kids.erase(kid)
	kid.queue_free()

func hint_text(hint_id: String) -> String:
	match hint_id:
		"dash":
			return "%s · DASH: esquiva y avanza al instante; gasta energía" % audio_manager.get_key_label("dash")
		"autoaim":
			return "CLIC DERECHO · Mantenlo para autoapuntar al enemigo más cercano"
		"weapons":
			return "ARMAS · Rueda del mouse o teclas 1–9 para cambiar de arma"
		"candy":
			return "DULCE · %s lo usa: energía completa y Frenesí durante 14 s" % audio_manager.get_key_label("candy")
		"medkit":
			return "BOTIQUÍN · %s lo usa y recupera hasta 2 corazones" % audio_manager.get_key_label("medkit")
		"vest":
			return "CHALECO · Absorbe los próximos 3 impactos"
		"focus":
			return "ULTRA INSTINTO · Mantén %s para ralentizar el mundo" % audio_manager.get_key_label("focus")
		"wave":
			return "ONDA EXPANSIVA · %s la lanza: daña a los enemigos y elimina espectros" % audio_manager.get_key_label("wave")
		"stealth":
			return "CAMUFLAJE · F te vuelve invisible durante 8 s; atacar revela el origen del ruido"
		"no_ammo":
			return "SIN MUNICIÓN · Sin balas, el arma ataca con los puños"
		"low_energy":
			return "SIN ENERGÍA · Espera un momento: se recupera sola"
	return ""

# Encola una indicación breve la primera vez que aparece una mecánica; no se repite entre partidas.
func show_hint(hint_id: String) -> void:
	if test_mode or not contextual_hints_enabled or audio_manager.has_seen_hint(hint_id) or hint_queue.has(hint_id) or current_hint == hint_id:
		return
	if hint_text(hint_id).is_empty() or hint_queue.size() >= HINT_QUEUE_LIMIT:
		return
	audio_manager.mark_hint_seen(hint_id)
	hint_queue.append(hint_id)
	if current_hint.is_empty():
		_show_next_hint()

# El jugador ya conoce la mecánica porque la usó: no hace falta explicarla.
func _mark_hint_learned(hint_id: String) -> void:
	audio_manager.mark_hint_seen(hint_id)
	hint_queue.erase(hint_id)

func _show_next_hint() -> void:
	if hint_queue.is_empty():
		current_hint = ""
		hint_panel.hide()
		return
	current_hint = hint_queue.pop_front()
	hint_label.text = hint_text(current_hint)
	hint_timer = HINT_DURATION
	hint_panel.show()

func _update_hints(delta: float) -> void:
	if not test_mode and game_elapsed >= DASH_HINT_DELAY:
		show_hint("dash")
	if player.energy <= 0.0 and player.weapon_index < 2:
		show_hint("low_energy")
	if current_hint.is_empty():
		return
	hint_timer -= delta
	if hint_timer <= 0.0:
		_show_next_hint()

func _clear_hints() -> void:
	hint_queue.clear()
	current_hint = ""
	hint_timer = 0.0
	if hint_panel != null:
		hint_panel.hide()

func _refresh_records_label(highlight: int = -1) -> void:
	if records_label == null:
		return
	records_label.visible = not records.entries.is_empty()
	records_label.text = "MEJORES PARTIDAS\n%s" % records.format_lines(highlight)

func _select_weapon(index: int) -> void:
	if player.is_weapon_selectable(index) and player.select_weapon(index):
		audio_manager.play_event("weaponSwitch")

func _use_medkit() -> void:
	if player.heals <= 0:
		return
	if player.health >= 5:
		return
	player.heals -= 1
	player.heal(2)
	audio_manager.play_event("heal")
	_mark_hint_learned("medkit")

func _use_candy() -> void:
	if player.boost_timer > 0.0 and player.energy > 0.0:
		return
	if player.candies <= 0:
		return
	player.candies -= 1
	player.energy = 100.0
	player.boost_timer = player.BOOST_DURATION
	audio_manager.play_event("sweet")
	_mark_hint_learned("candy")

func _cycle_weapon(direction: int) -> void:
	if direction == 0:
		return
	var owned_indices: Array[int] = []
	for index in player.owns_weapons.size():
		if player.is_weapon_selectable(index) or index == player.weapon_index:
			owned_indices.append(index)
	var current_index := owned_indices.find(player.weapon_index)
	if current_index < 0 or owned_indices.size() < 2:
		return
	var step := 1 if direction > 0 else -1
	var next_index := current_index + step
	if next_index < 0:
		next_index = owned_indices.size() - 1
	elif next_index >= owned_indices.size():
		next_index = 0
	_select_weapon(owned_indices[next_index])

func _spawn_weapon_pickup(weapon_index: int, at_position: Vector2, ammo_amount := 0) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure(self, weapon_index, false, ammo_amount)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_ammo_pickup(weapon_index: int, at_position: Vector2, ammo_amount: int) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure(self, weapon_index, true, ammo_amount)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_medkit_pickup(at_position: Vector2) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure_medkit(self)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_vest_pickup(at_position: Vector2) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure_vest(self)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_candy_pickup(at_position: Vector2) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure_candy(self)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_focus_candy_pickup(at_position: Vector2) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure_focus_candy(self)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_stealth_pickup(at_position: Vector2) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure_stealth(self)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func _spawn_wave_charge_pickup(at_position: Vector2) -> void:
	var pickup = WeaponPickupScript.new()
	pickup.configure_wave_charge(self)
	pickup.position = at_position
	add_child(pickup)
	pickups.append(pickup)

func spawn_enemy_projectile(at_position: Vector2, direction: Vector2, speed := 255.0, damage := 1, max_range := -1.0, pellet := false, machine := false, blast_radius := 0.0, building_collision := true, source_actor: Node2D = null) -> void:
	audio_manager.play_event("enemyBazooka" if blast_radius > 0.0 else ("enemyMachinegun" if machine else ("enemyShotgun" if pellet else "enemyPistol")))
	_scare_kids_near(at_position, 360.0, false)
	var projectile = _acquire_pooled_node(pooled_enemy_projectiles, EnemyProjectileScript)
	projectile.configure(self, direction.normalized() * speed, damage, max_range, pellet, machine, blast_radius, building_collision, source_actor)
	projectile.position = at_position
	add_child(projectile)
	enemy_projectiles.append(projectile)

func spawn_enemy_flame(source_actor: Node2D, initial_angle: float) -> void:
	audio_manager.play_event("enemyFlamethrower")
	_scare_kids_near(source_actor.global_position, 360.0, false)
	var flame = EnemyFlameScript.new()
	flame.configure(self, source_actor, initial_angle)
	add_child(flame)
	enemy_flames.append(flame)

func remove_enemy_flame(flame: Node2D) -> void:
	enemy_flames.erase(flame)
	flame.queue_free()

func spawn_enemy_laser(source_actor: Node2D, direction: Vector2) -> void:
	audio_manager.play_event("laserCharge")
	_scare_kids_near(source_actor.global_position, 420.0, false)
	var laser = EnemyLaserScript.new()
	laser.configure(self, source_actor, direction)
	laser.global_position = source_actor.global_position
	add_child(laser)
	enemy_lasers.append(laser)

func remove_enemy_laser(laser: Node2D) -> void:
	enemy_lasers.erase(laser)
	laser.queue_free()

func spawn_enemy_wave(owner_type: String, at_position: Vector2, damage := 2, speed := UfoWaveScript.UFO_WAVE_SPEED) -> void:
	audio_manager.play_event("ufoWave")
	if owner_type != "player":
		_scare_kids_near(at_position, 420.0, false)
	var wave = UfoWaveScript.new()
	wave.configure(self, owner_type, at_position, damage, speed)
	add_child(wave)
	enemy_waves.append(wave)

func spawn_alien_bolt(at_position: Vector2, direction: Vector2, speed := 243.0, damage := 1, turn_rate := 2.4, lifetime := 3.0) -> void:
	var bolt = AlienBoltScript.new()
	bolt.configure(self, direction, speed, damage, turn_rate, lifetime)
	bolt.position = at_position
	add_child(bolt)
	alien_projectiles.append(bolt)

func remove_alien_bolt(bolt: Node2D) -> void:
	alien_projectiles.erase(bolt)
	bolt.queue_free()

func remove_enemy_wave(wave: Node2D) -> void:
	enemy_waves.erase(wave)
	wave.queue_free()

func collect_wave_charge(pickup: Node2D) -> void:
	if not pickups.has(pickup):
		return
	player.ufo_waves += 1
	audio_manager.play_event("ufoWavePickup")
	show_hint("wave")
	remove_pickup(pickup)

func collect_stealth(pickup: Node2D) -> void:
	if not pickups.has(pickup):
		return
	player.stealth_charges += 1
	show_hint("stealth")
	remove_pickup(pickup)

func _activate_stealth() -> bool:
	if player.stealth_charges <= 0 or player.is_invisible():
		return false
	player.stealth_charges -= 1
	player.stealth_timer = STEALTH_DURATION
	return true

func _notify_player_attack(at_position: Vector2) -> void:
	if not player.is_invisible():
		return
	for actor in police:
		if is_instance_valid(actor) and actor.health > 0:
			actor.alerted = true
			actor.pursuing = false
			actor.observe_player_attack(at_position, STEALTH_ATTACK_REACTION_DURATION)

func _activate_ufo_wave() -> bool:
	if player.ufo_waves <= 0:
		return false
	player.ufo_waves -= 1
	spawn_enemy_wave("player", player.global_position, 3, 620.0)
	audio_manager.play_event("ufoWave")
	_mark_hint_learned("wave")
	return true

func collect_weapon(pickup: Node2D) -> void:
	if not pickups.has(pickup):
		return
	var was_owned: bool = player.owns_weapons[pickup.weapon_index]
	if not pickup.is_ammo:
		player.owns_weapons[pickup.weapon_index] = true
	audio_manager.play_event("ammoPickup" if pickup.is_ammo else "weaponPickup")
	player.ammo[pickup.weapon_index] += pickup.amount
	if not pickup.is_ammo and not was_owned:
		flash_weapon_row(pickup.weapon_index)
		show_hint("weapons")
	elif pickup.amount > 0:
		flash_weapon_row(pickup.weapon_index)
	remove_pickup(pickup)

func collect_medkit(pickup: Node2D) -> void:
	if not pickups.has(pickup):
		return
	if player.heals >= MAX_STORED_HEALS:
		return
	player.heals += 1
	audio_manager.play_event("medkitPickup")
	show_hint("medkit")
	remove_pickup(pickup)

func collect_vest(pickup: Node2D) -> bool:
	if not pickups.has(pickup):
		return false
	if player.armor >= 3:
		if not pickup.full_armor_feedback_sent:
			pickup.full_armor_feedback_sent = true
			armor_feedback_timer = FULL_RESOURCE_FEEDBACK_DURATION
		return false
	player.armor = 3
	audio_manager.play_event("vestPickup")
	show_hint("vest")
	remove_pickup(pickup)
	return true

func collect_candy(pickup: Node2D) -> void:
	if not pickups.has(pickup):
		return
	player.candies += 1
	audio_manager.play_event("candyPickup")
	show_hint("candy")
	remove_pickup(pickup)

func collect_focus_candy(pickup: Node2D) -> bool:
	if not pickups.has(pickup):
		return false
	var charge_added := minf(FOCUS_CANDY_CHARGE, FOCUS_METER_MAX - player.focus_charge)
	if charge_added <= 0.0:
		if not pickup.full_focus_feedback_sent:
			pickup.full_focus_feedback_sent = true
			focus_feedback_timer = FULL_RESOURCE_FEEDBACK_DURATION
		return false
	player.focus_charge += charge_added
	audio_manager.play_event("focusCandyPickup")
	show_hint("focus")
	if not focus_active:
		focus_requires_release = true
	remove_pickup(pickup)
	return true

func remove_pickup(pickup: Node2D) -> void:
	pickups.erase(pickup)
	pickup.queue_free()

func _selected_attack_is_melee() -> bool:
	var weapon: int = player.weapon_index
	if weapon in [0, 1] or not player.owns_weapons[weapon]:
		return true
	return player.ammo[weapon] <= 0

func _attack_with_fists() -> void:
	if player.weapon_index >= 2 and player.owns_weapons[player.weapon_index] and player.ammo[player.weapon_index] <= 0:
		show_hint("no_ammo")
	if player.weapon_index in [7, 8] and player.owns_weapons[player.weapon_index]:
		var is_laser: bool = player.weapon_index == 7
		if (is_laser and laser_trigger_held) or (not is_laser and flame_trigger_held):
			return
		if player.attack_cooldown > 0.0:
			return
		if player.ammo[player.weapon_index] > 0:
			var started_attack: bool = player.start_laser_attack() if is_laser else player.start_flamethrower_attack()
			if started_attack:
				_notify_player_attack(player.global_position)
				audio_manager.play_event("laserCharge" if is_laser else "flamethrowerShot")
				if is_laser:
					laser_trigger_held = true
					player_laser = PlayerLaserScript.new()
					player_laser.configure(self)
					add_child(player_laser)
				else:
					flame_trigger_held = true
					player_flame = PlayerFlameScript.new()
					player_flame.configure(self)
					add_child(player_flame)
				player.queue_redraw()
			return
		if is_laser:
			laser_trigger_held = true
		else:
			flame_trigger_held = true
	if player.weapon_index in [2, 3, 4, 5, 6] and player.owns_weapons[player.weapon_index]:
		if player.attack_cooldown > 0.0:
			return
		var selected_weapon: int = player.weapon_index
		if player.ammo[selected_weapon] > 0:
			var attack_started := false
			match selected_weapon:
				2:
					attack_started = player.start_pistol_attack()
				3:
					attack_started = player.start_shotgun_attack()
				4:
					attack_started = player.start_bazooka_attack()
				5:
					attack_started = player.start_grenade_attack()
				6:
					attack_started = player.start_machinegun_attack()
			if attack_started:
				_notify_player_attack(player.global_position)
				var weapon_sounds := {2: "pistolShot", 3: "shotgunShot", 4: "bazookaShot", 5: "grenadeThrow", 6: "machinegunShot"}
				audio_manager.play_event(weapon_sounds[selected_weapon])
				var pellet_count := 5 if selected_weapon == 3 else 1
				for pellet_index in pellet_count:
					var spread_angle := (-0.28 + 0.14 * pellet_index) if selected_weapon == 3 else 0.0
					var shot_direction: Vector2 = player.aim_direction.rotated(spread_angle)
					var projectile = _acquire_pooled_node(pooled_player_projectiles, ProjectileScript)
					var speed := 420.0 if selected_weapon == 4 else (360.0 if selected_weapon == 5 else (500.0 if selected_weapon == 3 else (610.0 if selected_weapon == 6 else 580.0)))
					var damage := 10 if selected_weapon == 4 else (8 if selected_weapon == 5 else (1 if selected_weapon == 3 else 2))
					var max_range := 520.0 if selected_weapon == 4 else (300.0 if selected_weapon == 5 else (195.0 if selected_weapon == 3 else -1.0))
					var blast_radius := 58.0 if selected_weapon == 4 else (140.0 if selected_weapon == 5 else 0.0)
					var collides_with_buildings := true
					var projectile_type := "rocket" if selected_weapon == 4 else ("grenade" if selected_weapon == 5 else "bullet")
					projectile.configure(self, shot_direction * speed, damage, max_range, selected_weapon == 3, selected_weapon == 6, blast_radius, collides_with_buildings, projectile_type)
					projectile.position = player.global_position + shot_direction * 22.0
					add_child(projectile)
					projectiles.append(projectile)
				player.queue_redraw()
			return
	var targets: Array = []
	targets.append_array(police)
	targets.append_array(kids)
	var target: Node2D = player.start_melee_attack(targets)
	if not player.last_attack_started or target == null:
		return
	_notify_player_attack(player.global_position)
	audio_manager.play_event("knifeAttack" if player.attack_weapon == 1 else "attack")
	_apply_attack_damage(target, player.last_attack_damage)
	player.queue_redraw()

func _apply_attack_damage(target: Node2D, damage: int, can_hit_intangible := false, source_is_enemy := false) -> void:
	if target.get("intangible") == true and not can_hit_intangible:
		return
	if not source_is_enemy:
		_notify_player_attack(player.global_position)
	if not alerted:
		audio_manager.play_event("alert")
	alerted = true
	for officer in police:
		officer.alerted = true
	show_hint("autoaim")
	var is_pushed_target: bool = target.has_method("apply_attack_push") and target.has_method("begin_attack_death_push")
	if target.get("kind") == "kid":
		if not source_is_enemy:
			_scare_visible_kids(target)
	else:
		_scare_kids_near(player.global_position, 260.0, false)
	audio_manager.play_event("enemyHit")
	var previous_health: int = target.health
	var target_defeated: bool = target.take_damage(damage)
	if target.get("kind") == "kid" and not source_is_enemy and not target_defeated:
		target.start_fleeing(player.global_position)
	elif target.get("kind") == "kid" and source_is_enemy and not target_defeated:
		target.start_returning_home()
	if target.health < previous_health and is_pushed_target:
		target.apply_attack_push(player.global_position)
	if target_defeated:
		_spawn_blood_effect(target)
		audio_manager.play_event("enemyDown")
		kill_count += 1
		if target.get("kind") == "kid":
			score += 50
			_try_call_reinforcement()
			if KidScript.should_drop_knife(rng.randf()):
				_spawn_weapon_pickup(1, target.global_position)
			if rng.randf() < 0.8:
				if rng.randf() < 0.15:
					_spawn_focus_candy_pickup(target.global_position)
				else:
					_spawn_candy_pickup(target.global_position)
		else:
			var rank_id: String = target.rank_id
			var weapon_index: int = target.weapon_index
			var rank_tier := 9 if rank_id == "specter" else (8 if rank_id == "ufo" else (7 if rank_id == "mech" else (6 if rank_id == "exosuit" else (5 if rank_id == "helicopter" else (4 if rank_id == "tank" else (3 if rank_id == "van" else (2 if rank_id == "patrol" else (1 if rank_id == "soldier" else 0))))))))
			if rank_id == "ufo":
				ufo_respawn_timer = 25.0
				_spawn_wave_charge_pickup(target.global_position)
				_spawn_alien_troops(target.global_position)
			score += target.score_value
			_try_call_reinforcement()
			if rank_id != "specter":
				if rank_id == "mech":
					_spawn_weapon_pickup(7, target.global_position, 25)
				elif rank_id == "exosuit":
					_spawn_weapon_pickup(8, target.global_position, 50)
				elif weapon_index >= 0:
					if rng.randf() < weapon_drop_chance(rank_tier, weapon_drop_pity()):
						weapon_drop_misses = 0
						var weapon_drop_index := rng.randi_range(2, 3) if rank_id == "patrol" else weapon_index
						var weapon_drop_amounts := [0, 0, 8, 5, 3, 2, 30, 25, 50]
						var weapon_drop_amount: int = weapon_drop_amounts[weapon_drop_index]
						_spawn_weapon_pickup(weapon_drop_index, target.global_position, weapon_drop_amount)
					else:
						weapon_drop_misses = 0 if player_has_firearm() else weapon_drop_misses + 1
				if rank_id not in ["ufo", "alienTroop"]:
					if rng.randf() < minf(0.72, 0.32 + 0.055 * rank_tier):
						var owned_ammo_weapons: Array[int] = []
						for ammo_weapon in get_ammo_drop_weapon_indexes(rank_id):
							if player.owns_weapons[ammo_weapon]:
								owned_ammo_weapons.append(ammo_weapon)
						var fallback_ammo_weapon := 2 if rank_id == "officer" else (3 if rank_id == "soldier" else rng.randi_range(2, 3))
						var ammo_drop_amounts := [0, 0, 8, 5, 3, 2, 30, 25, 50]
						if owned_ammo_weapons.is_empty():
							_spawn_weapon_pickup(fallback_ammo_weapon, target.global_position + Vector2(-12, 8), ammo_drop_amounts[fallback_ammo_weapon])
						else:
							var total_ammo_weight := 0.0
							for ammo_weapon in owned_ammo_weapons:
								total_ammo_weight += get_ammo_drop_weight(ammo_weapon)
							var ammo_roll := rng.randf() * total_ammo_weight
							var ammo_weapon_index: int = owned_ammo_weapons.back()
							for ammo_weapon in owned_ammo_weapons:
								ammo_roll -= get_ammo_drop_weight(ammo_weapon)
								if ammo_roll < 0.0:
									ammo_weapon_index = ammo_weapon
									break
							_spawn_ammo_pickup(ammo_weapon_index, target.global_position + Vector2(-12, 8), ammo_drop_amounts[ammo_weapon_index])
					if player.heals < MAX_STORED_HEALS and rng.randf() < get_medkit_drop_chance(rank_tier, player.heals):
						_spawn_medkit_pickup(target.global_position + Vector2(12, 0))
					if rng.randf() < get_vest_drop_chance(rank_tier, player.armor):
						_spawn_vest_pickup(target.global_position + Vector2(-10, -12))
				if target.vehicle_type != "":
					var vehicle_candy_chance := get_vehicle_candy_drop_chance(rank_tier)
					if rng.randf() < vehicle_candy_chance:
						var focus_chance := get_vehicle_focus_candy_drop_chance(rank_tier) / vehicle_candy_chance
						if rng.randf() < focus_chance:
							_spawn_focus_candy_pickup(target.global_position + Vector2(0, 14))
						else:
							_spawn_candy_pickup(target.global_position + Vector2(0, 14))
					if rng.randf() < get_grenade_drop_chance(rank_tier):
						_spawn_weapon_pickup(5, target.global_position + Vector2(14, -10), 2)
				elif rng.randf() < get_candy_drop_chance(rank_tier):
					_spawn_candy_pickup(target.global_position + Vector2(0, 14))
				if rank_id == "alienTroop" and target.stealth_dropper:
					_spawn_stealth_pickup(target.global_position + Vector2(0, -14))
		if target.get("kind") == "kid":
			kids.erase(target)
		else:
			police.erase(target)
		if is_pushed_target:
			target.begin_attack_death_push()
		else:
			target.queue_free()
	elif target.health < previous_health:
		_spawn_blood_effect(target)

func _spawn_blood_effect(target: Node2D) -> void:
	if not blood_effects_enabled:
		return
	var vehicle_type = target.get("vehicle_type")
	if target.get("kind") == "specter" or (vehicle_type != null and vehicle_type != "") or target.get("airborne") == true:
		return
	var effect = BloodEffectScript.new()
	effect.configure(Color("#67ed70") if target.get("rank_id") == "alienTroop" else Color("#a92f3e"))
	effect.position = target.global_position
	effect.z_index = target.z_index + 1
	add_child(effect)

func _scare_visible_kids(excluded_kid: Node2D = null) -> void:
	var camera := get_viewport().get_camera_2d()
	if camera == null:
		return
	var center := camera.get_screen_center_position()
	var view_size := get_viewport().get_visible_rect().size / camera.zoom
	for kid in kids:
		if is_instance_valid(kid) and kid != excluded_kid and KidScript.is_inside_view(kid.global_position, center, view_size):
			_scare_kid(kid, true)

func _scare_kids_near(center: Vector2, radius: float, avoid_player: bool, excluded_kid: Node2D = null) -> void:
	for kid in kids:
		if is_instance_valid(kid) and kid != excluded_kid and kid.global_position.distance_squared_to(center) <= radius * radius:
			_scare_kid(kid, avoid_player)

func _scare_kid(kid: Node2D, avoid_player: bool) -> void:
	if avoid_player:
		kid.start_fleeing(player.global_position)
	else:
		kid.start_returning_home()
	if not kid.group_state.is_empty():
		var members: Array = kid.group_state.get("members", [])
		members.erase(kid)
		kid.group_state["members"] = members
		kid.group_state = {}

func remove_projectile(projectile: Node2D) -> void:
	if not projectiles.has(projectile):
		return
	projectiles.erase(projectile)
	_return_node_to_pool(projectile, pooled_player_projectiles, MAX_POOLED_PLAYER_PROJECTILES)

func remove_enemy_projectile(projectile: Node2D) -> void:
	if not enemy_projectiles.has(projectile):
		return
	enemy_projectiles.erase(projectile)
	_return_node_to_pool(projectile, pooled_enemy_projectiles, MAX_POOLED_ENEMY_PROJECTILES)

func resolve_enemy_projectile(projectile: Node2D, start: Vector2, finish: Vector2) -> void:
	if projectile.collides_with_buildings and city.segment_intersects_building(start, finish, 2.0):
		if projectile.explosion_radius > 0.0:
			var direction: Vector2 = (finish - start).normalized()
			var impact_distance: float = city.segment_length_to_building(start, direction, start.distance_to(finish), false, 2.0)
			detonate_enemy_projectile(projectile, start + direction * impact_distance)
		else:
			remove_enemy_projectile(projectile)
		return
	if finish.x < 0.0 or finish.y < 0.0 or finish.x > CityWorld.MAP_SIZE.x or finish.y > CityWorld.MAP_SIZE.y:
		if projectile.explosion_radius <= 0.0:
			remove_enemy_projectile(projectile)
		else:
			var direction := (finish - start).normalized()
			var impact_distance := minf(start.distance_to(finish), ray_length_to_world_edge(start, direction))
			detonate_enemy_projectile(projectile, start + direction * impact_distance)
		return
	var path_min := start.min(finish)
	var path_size := start.max(finish) - path_min
	for target in actors_in_bounds(Rect2(path_min, path_size).grow(20.0)):
		if not is_instance_valid(target) or target == projectile.source_actor or target.get("kind") != "kid" or target.health <= 0 or target.get("intangible") == true:
			continue
		var target_point := Geometry2D.get_closest_point_to_segment(target.global_position, start, finish)
		if target.global_position.distance_to(target_point) < 20.0:
			_scare_kids_near(target.global_position, 220.0, false, target)
			_apply_attack_damage(target, projectile.damage, false, true)
			remove_enemy_projectile(projectile)
			return
	var closest_point := Geometry2D.get_closest_point_to_segment(player.global_position, start, finish)
	var hit_distance := 30.0 if projectile.explosion_radius > 0.0 else 22.0
	if player.global_position.distance_to(closest_point) < hit_distance:
		if projectile.explosion_radius > 0.0:
			detonate_enemy_projectile(projectile, finish)
		else:
			if player.take_hit(projectile.damage):
				on_player_hit()
			remove_enemy_projectile(projectile)
		return
	projectile.global_position = finish
	projectile.queue_redraw()

func resolve_projectile(projectile: Node2D, start: Vector2, finish: Vector2) -> void:
	if projectile.collides_with_buildings and city.segment_intersects_building(start, finish, 2.0):
		if projectile.explosion_radius > 0.0:
			var direction: Vector2 = (finish - start).normalized()
			var impact_distance: float = city.segment_length_to_building(start, direction, start.distance_to(finish), false, 2.0)
			detonate_projectile(projectile, start + direction * impact_distance)
		else:
			remove_projectile(projectile)
		return
	if finish.x < 0.0 or finish.y < 0.0 or finish.x > CityWorld.MAP_SIZE.x or finish.y > CityWorld.MAP_SIZE.y:
		if projectile.explosion_radius <= 0.0:
			remove_projectile(projectile)
		else:
			var direction := (finish - start).normalized()
			var impact_distance := minf(start.distance_to(finish), ray_length_to_world_edge(start, direction))
			detonate_projectile(projectile, start + direction * impact_distance)
		return
	var path_min := start.min(finish)
	var path_size := start.max(finish) - path_min
	for target in actors_in_bounds(Rect2(path_min, path_size).grow(20.0)):
		if not is_instance_valid(target) or target.health <= 0:
			continue
		if target.get("intangible") == true:
			continue
		var closest_point := Geometry2D.get_closest_point_to_segment(target.global_position, start, finish)
		if target.global_position.distance_to(closest_point) < 20.0:
			if projectile.explosion_radius > 0.0:
				detonate_projectile(projectile, closest_point)
			else:
				_apply_attack_damage(target, projectile.damage)
				remove_projectile(projectile)
			return
	projectile.global_position = finish
	projectile.queue_redraw()

func detonate_projectile(projectile: Node2D, at_position: Vector2) -> void:
	if not projectiles.has(projectile):
		return
	audio_manager.play_event("playerExplosion")
	for target in actors_in_bounds(Rect2(at_position - Vector2.ONE * projectile.explosion_radius, Vector2.ONE * projectile.explosion_radius * 2.0)):
		if not is_instance_valid(target) or target.health <= 0 or target.get("intangible") == true:
			continue
		var distance := target.global_position.distance_to(at_position)
		if distance <= projectile.explosion_radius:
			var scaled_damage := maxi(1, roundi(projectile.damage * (1.0 - distance / projectile.explosion_radius)))
			_apply_attack_damage(target, scaled_damage)
	spawn_explosion_effect(at_position, projectile.explosion_radius)
	remove_projectile(projectile)

func detonate_enemy_projectile(projectile: Node2D, at_position: Vector2) -> void:
	if not enemy_projectiles.has(projectile):
		return
	audio_manager.play_event("enemyExplosion")
	if player.global_position.distance_to(at_position) <= projectile.explosion_radius and player.take_hit(projectile.damage):
		on_player_hit()
	spawn_explosion_effect(at_position, projectile.explosion_radius)
	remove_enemy_projectile(projectile)

func spawn_explosion_effect(at_position: Vector2, radius: float) -> void:
	var effect = _acquire_pooled_node(pooled_explosion_effects, ExplosionEffectScript)
	effect.configure(self, radius, explosion_particles_enabled)
	effect.position = at_position
	add_child(effect)
	explosions.append(effect)

func ray_length_to_world_edge(origin: Vector2, direction: Vector2) -> float:
	var horizontal := (CityWorld.MAP_SIZE.x - origin.x) / direction.x if direction.x > 0.0 else (-origin.x / direction.x if direction.x < 0.0 else INF)
	var vertical := (CityWorld.MAP_SIZE.y - origin.y) / direction.y if direction.y > 0.0 else (-origin.y / direction.y if direction.y < 0.0 else INF)
	return maxf(0.0, minf(horizontal, vertical))

func remove_player_laser(effect: Node2D) -> void:
	if player_laser == effect:
		player_laser = null
	effect.queue_free()

func remove_player_flame(effect: Node2D) -> void:
	if player_flame == effect:
		player_flame = null
	effect.queue_free()

func remove_explosion(effect: Node2D) -> void:
	if not explosions.has(effect):
		return
	explosions.erase(effect)
	_return_node_to_pool(effect, pooled_explosion_effects, MAX_POOLED_EXPLOSION_EFFECTS)

func _acquire_pooled_node(pool: Array[Node2D], object_script: Script) -> Node2D:
	var instance: Node2D
	if pool.is_empty():
		instance = object_script.new()
	else:
		instance = pool.pop_back()
		object_pool_root.remove_child(instance)
	instance.set_process(true)
	instance.set_physics_process(true)
	instance.show()
	return instance

func _return_node_to_pool(instance: Node2D, pool: Array[Node2D], max_size: int) -> void:
	if not is_instance_valid(instance) or instance.get_parent() != self:
		return
	instance.hide()
	instance.set_process(false)
	instance.set_physics_process(false)
	if pool.size() >= max_size:
		instance.queue_free()
		return
	remove_child(instance)
	object_pool_root.add_child(instance)
	pool.append(instance)

func on_player_hit() -> void:
	if damage_feedback_level != "off":
		hit_edge_flash_timer = HIT_EDGE_FLASH_DURATION
		hit_hud_feedback_timer = HIT_HUD_FEEDBACK_DURATION
		hit_feedback_was_absorbed = player.last_hit_absorbed
		hit_camera_shake_timer = 0.0 if damage_feedback_level == "reduced" else HIT_CAMERA_SHAKE_DURATION
		_update_hit_feedback(0.0)
	else:
		_clear_hit_feedback()
	audio_manager.play_event("armorHit" if player.last_hit_absorbed else "playerHit")
	if player.health <= 0:
		hit_camera_shake_timer = 0.0
		hit_hud_feedback_timer = 0.0
		hit_feedback_was_absorbed = false
		(player.get_node("Camera2D") as Camera2D).offset = Vector2.ZERO
		over = true
		started = false
		paused = false
		player.active = false
		auto_aim_active = false
		auto_aim_target = null
		player.auto_aim_active = false
		test_panel.hide()
		pause_restart_button.hide()
		_sync_focus_visuals()
		_sync_health_icons()
		_set_menu_title("TE ALCANZARON", false)
		run_record_rank = -1 if test_mode else records.add_record(score, floori(game_elapsed), kill_count)
		help_label.text = "Resististe %d segundos." % floori(game_elapsed)
		if run_record_rank == 0:
			help_label.text += "\n¡NUEVO RÉCORD!"
		elif run_record_rank > 0:
			help_label.text += "\nRécord n.º %d" % (run_record_rank + 1)
		help_label.show()
		_clear_hints()
		if test_mode:
			records_label.hide()
		else:
			_refresh_records_label(run_record_rank)
		final_score_label.text = format_score(score)
		final_score_panel.show()
		action_button.text = "VOLVER A INTENTAR"
		menu_button.show()
		test_room_button.hide()
		settings_button.hide()
		exit_button.show()
		_set_overlay_style(END_OVERLAY_COLOR, 1.0, END_OVERLAY_CENTER_COLOR)
		overlay.show()
		_sync_boost_visuals()
		_sync_aim_cursor()
	elif player.last_hit_absorbed:
		player.last_hit_absorbed = false

func _reset_run() -> void:
	game_elapsed = 0.0
	run_record_rank = -1
	_clear_hints()
	for index in weapon_flash_timers.size():
		weapon_flash_timers[index] = 0.0
	_clear_menu_preview_kids()
	for officer in police:
		officer.set_process(false)
		officer.set_physics_process(false)
		officer.queue_free()
	police.clear()
	for kid in kids:
		kid.queue_free()
	kids.clear()
	for pickup in pickups:
		pickup.queue_free()
	pickups.clear()
	for projectile in projectiles.duplicate():
		remove_projectile(projectile)
	for projectile in enemy_projectiles.duplicate():
		remove_enemy_projectile(projectile)
	for flame in enemy_flames:
		flame.queue_free()
	enemy_flames.clear()
	for laser in enemy_lasers:
		laser.queue_free()
	enemy_lasers.clear()
	for wave in enemy_waves:
		wave.queue_free()
	enemy_waves.clear()
	for bolt in alien_projectiles:
		bolt.queue_free()
	alien_projectiles.clear()
	for effect in explosions.duplicate():
		remove_explosion(effect)
	if player_laser != null:
		player_laser.queue_free()
		player_laser = null
	if player_flame != null:
		player_flame.queue_free()
		player_flame = null
	player.position = CityWorld.MAP_SIZE / 2
	var camera: Camera2D = player.get_node("Camera2D")
	camera.reset_smoothing()
	player.has_moved = false
	player.health = 5
	player.armor = 0
	player.heals = 0
	player.candies = 0
	player.boost_timer = 0.0
	player.focus_charge = 0.0
	player.focus_active = false
	player.auto_aim_active = false
	player.afterimages.clear()
	player.afterimage_capture_timer = 0.0
	player.afterimage_next_color = 0
	focus_active = false
	focus_requires_release = false
	reality_flash_spent = 0.0
	reality_flash_trigger = null
	reality_flash_timer = 0.0
	reality_flash_active = false
	weapon_drop_misses = 0
	_clear_reality_flash_kids()
	auto_aim_active = false
	auto_aim_target = null
	player.last_hit_absorbed = false
	player.energy = 100.0
	player.energy_regen_delay = 0.0
	player.attack_cooldown = 0.0
	player.invulnerability_timer = 0.0
	player.energy_spent_this_step = false
	player.dash_timer = 0.0
	player.dash_direction = Vector2.DOWN
	player.last_move = Vector2.DOWN
	player.facing = Vector2.DOWN
	player.aim_direction = Vector2.DOWN
	player.owns_weapons.fill(false)
	player.owns_weapons[0] = true
	player.ammo.fill(0)
	player.ufo_waves = 0
	player.stealth_charges = 0
	player.stealth_timer = 0.0
	player.weapon_index = 0
	player.attack_timer = 0.0
	player.attack_animation_duration = 0.16
	player.attack_weapon = 0
	player.last_attack_damage = 1
	player.last_attack_started = false
	armor_feedback_timer = 0.0
	focus_feedback_timer = 0.0
	hit_edge_flash_timer = 0.0
	hit_hud_feedback_timer = 0.0
	hit_camera_shake_timer = 0.0
	hit_feedback_was_absorbed = false
	(player.get_node("Camera2D") as Camera2D).offset = Vector2.ZERO
	if hit_edge_flash != null:
		hit_edge_flash.visible = false
		(hit_edge_flash.material as ShaderMaterial).set_shader_parameter("strength", 0.0)
	attack_held = false
	laser_trigger_held = false
	flame_trigger_held = false
	score = 0
	kill_count = 0
	next_reinforcement_score = REINFORCEMENT_SCORE_STEP
	patrol_spawn_timer = 0.0
	helicopter_spawn_count = 0
	mech_spawn_count = 0
	ufo_spawn_count = 0
	specter_spawn_count = 0
	ufo_respawn_timer = 0.0
	alerted = false
	over = false
	test_mode = false
	test_panel.hide()

func _set_paused(value: bool) -> void:
	paused = value
	controls_label.visible = started and not over and not value
	player.active = not value
	test_panel.visible = test_mode and started and not value and not over
	settings_button.visible = value
	exit_button.visible = value and started and not over
	pause_restart_button.visible = value and started and not over
	menu_button.visible = value and started and not over
	auto_aim_active = false
	auto_aim_target = null
	player.auto_aim_active = false
	_sync_focus_visuals()
	if value:
		attack_held = false
		laser_trigger_held = false
		flame_trigger_held = false
		if player_laser != null:
			if player.weapon_index == 7:
				player.attack_cooldown = 0.0
			remove_player_laser(player_laser)
		if player_flame != null:
			remove_player_flame(player_flame)
		_set_menu_title("PAUSA", false)
		eyebrow_label.text = "NOCHE EN PAUSA"
		eyebrow_label.show()
		records_label.hide()
		help_label.text = "Pulsa ESC o %s para continuar" % audio_manager.get_key_label("pause")
		help_label.show()
		action_button.text = "REANUDAR"
		_set_overlay_style(PAUSE_OVERLAY_COLOR, 0.0)
		overlay.show()
	else:
		overlay.hide()
		help_label.hide()
	_sync_boost_visuals()
	_sync_aim_cursor()
