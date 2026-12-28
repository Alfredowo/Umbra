extends Node

const MUSIC_TRACK := preload("res://assets/audio/umbral-loop0.mp3")
const REALITY_FLASH_SOUND := preload("res://assets/audio/reality-flash-glitch.mp3")
const SETTINGS_PATH := "user://umbral-settings.cfg"
const REALITY_FLASH_ATTENUATION_DB := -30.0
const DAMAGE_FEEDBACK_LEVELS := ["off", "reduced", "normal"]
const SAMPLE_RATE := 22050
const SFX_PROFILES := {
	"attack": [145.0, 0.075, "triangle", 0.032, -65.0, 0.25],
	"knifeAttack": [940.0, 0.12, "saw", 0.018, -620.0, 0.3],
	"pistolShot": [180.0, 0.065, "square", 0.022, -105.0, 0.65],
	"shotgunShot": [105.0, 0.13, "triangle", 0.04, -60.0, 0.9],
	"machinegunShot": [260.0, 0.035, "square", 0.018, -110.0, 0.65],
	"flamethrowerShot": [92.0, 0.14, "saw", 0.025, -210.0, 0.65],
	"bazookaShot": [82.0, 0.22, "saw", 0.045, -52.0, 0.9],
	"grenadeThrow": [430.0, 0.12, "triangle", 0.018, -210.0, 0.25],
	"playerExplosion": [72.0, 0.34, "saw", 0.06, -45.0, 0.95],
	"enemyHit": [230.0, 0.045, "triangle", 0.018, -80.0, 0.3],
	"enemyDown": [320.0, 0.11, "triangle", 0.025, -180.0, 0.25],
	"laserCharge": [280.0, 0.82, "saw", 0.03, 760.0, 0.2],
	"laserShot": [1180.0, 0.16, "saw", 0.04, -970.0, 0.55],
	"ufoWave": [110.0, 0.25, "sine", 0.04, -40.0, 0.8],
	"dash": [430.0, 0.13, "saw", 0.022, -300.0, 0.35],
	"pickup": [650.0, 0.1, "sine", 0.035, 190.0, 0.0],
	"weaponSwitch": [340.0, 0.045, "square", 0.018, 95.0, 0.0],
	"armorHit": [180.0, 0.1, "triangle", 0.035, -80.0, 0.35],
	"playerHit": [95.0, 0.16, "saw", 0.05, -40.0, 0.65],
	"alert": [490.0, 0.18, "square", 0.035, -130.0, 0.0],
	"ufoWaveCharge": [180.0, 0.42, "sine", 0.04, 300.0, 0.0],
	"helicopterArrive": [82.0, 0.36, "saw", 0.025, -18.0, 0.4],
	"mechArrive": [58.0, 0.32, "sine", 0.075, -28.0, 0.2],
	"exosuitArrive": [118.0, 0.22, "saw", 0.035, -75.0, 0.65],
	"ufoArrive": [420.0, 0.42, "sine", 0.035, -260.0, 0.0],
	"specterArrive": [310.0, 0.52, "sine", 0.026, -250.0, 0.4]
}

const DEFAULT_KEY_BINDINGS := {
	"move_up": KEY_W,
	"move_left": KEY_A,
	"move_down": KEY_S,
	"move_right": KEY_D,
	"dash": KEY_SPACE,
	"candy": KEY_E,
	"medkit": KEY_Q,
	"wave": KEY_R,
	"focus": KEY_SHIFT,
	"pause": KEY_P
}
const KEY_ACTION_ORDER := ["move_up", "move_left", "move_down", "move_right", "dash", "candy", "medkit", "wave", "focus", "pause"]
const KEY_ACTION_LABELS := {
	"move_up": "Mover arriba",
	"move_left": "Mover a la izquierda",
	"move_down": "Mover abajo",
	"move_right": "Mover a la derecha",
	"dash": "Dash",
	"candy": "Usar dulce",
	"medkit": "Curarse",
	"wave": "Onda expansiva",
	"focus": "Ultra Instinto",
	"pause": "Pausa"
}
# Teclas con una función fija: pausa/cierre, confirmar, medidor de FPS, pantalla completa y selección directa de armas.
const RESERVED_KEYS := [KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_F3, KEY_F11, KEY_O, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9]

var volumes := {"music": 0.7, "effects": 0.8, "master": 0.8}
var display_options := {
	"offscreen_indicators": true,
	"focus_glow": true,
	"boost_glow": true,
	"boost_aura": true,
	"reality_flash": true,
	"autumn_leaves": true,
	"blood_effects": true,
	"explosion_particles": true,
	"vignette": true,
	"contextual_hints": true
}
var damage_feedback_level := "normal"
var key_bindings: Dictionary = DEFAULT_KEY_BINDINGS.duplicate()
var hints_seen: Dictionary = {}
var graphics_settings := {"resolution_scale": 1.0, "fps_limit": 0, "lamp_glow_brightness": 1.0}
var settings_path := default_settings_path()
var music_player: AudioStreamPlayer
var reality_flash_stream: AudioStreamMP3
var effect_players: Array[AudioStreamPlayer] = []
var effect_streams: Dictionary = {}
var last_event_time: Dictionary = {}
var next_player := 0

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.stream = MUSIC_TRACK
	(music_player.stream as AudioStreamMP3).loop = true
	add_child(music_player)
	reality_flash_stream = REALITY_FLASH_SOUND
	if _audio_output_available():
		for _index in 8:
			var player := AudioStreamPlayer.new()
			add_child(player)
			effect_players.append(player)
	_load_settings()
	_apply_volumes()

func _exit_tree() -> void:
	if music_player != null:
		music_player.stop()
		music_player.stream = null
	for player in effect_players:
		player.stop()
		player.stream = null
	effect_streams.clear()

# Sin pantalla (pruebas automatizadas) los ajustes no se leen ni se guardan en el archivo real del jugador.
static func default_settings_path() -> String:
	return "" if DisplayServer.get_name() == "headless" else SETTINGS_PATH

static func volume_to_db(value: float) -> float:
	return -80.0 if value <= 0.0 else linear_to_db(clampf(value, 0.0, 1.0))

static func _audio_output_available() -> bool:
	return DisplayServer.get_name() != "headless"

func get_volume(channel: String) -> float:
	return float(volumes.get(channel, 0.0))

func set_volume(channel: String, value: float) -> void:
	if not volumes.has(channel):
		return
	volumes[channel] = clampf(value, 0.0, 1.0)
	_apply_volumes()
	_save_settings()

func get_display_option(option: String) -> bool:
	return bool(display_options.get(option, true))

func set_display_option(option: String, enabled: bool) -> void:
	if not display_options.has(option):
		return
	display_options[option] = enabled
	_save_settings()

func get_damage_feedback_level() -> String:
	return damage_feedback_level

func set_damage_feedback_level(level: String) -> void:
	if level not in DAMAGE_FEEDBACK_LEVELS:
		return
	damage_feedback_level = level
	_save_settings()

static func is_key_allowed(keycode: int) -> bool:
	return keycode > 0 and keycode not in RESERVED_KEYS and keycode != KEY_META

static func key_label(keycode: int) -> String:
	match keycode:
		KEY_SPACE:
			return "ESPACIO"
		KEY_SHIFT:
			return "SHIFT"
		KEY_CTRL:
			return "CTRL"
		KEY_ALT:
			return "ALT"
		KEY_TAB:
			return "TAB"
		KEY_BACKSPACE:
			return "RETROCESO"
		KEY_UP:
			return "↑"
		KEY_DOWN:
			return "↓"
		KEY_LEFT:
			return "←"
		KEY_RIGHT:
			return "→"
	return OS.get_keycode_string(keycode).to_upper()

func get_key_binding(action: String) -> int:
	return int(key_bindings.get(action, DEFAULT_KEY_BINDINGS.get(action, KEY_UNKNOWN)))

func get_key_label(action: String) -> String:
	return key_label(get_key_binding(action))

func action_for_key(keycode: int) -> String:
	for action in KEY_ACTION_ORDER:
		if get_key_binding(action) == keycode:
			return action
	return ""

# Asigna una tecla a una acción. Si otra acción ya la usa, intercambian teclas para no dejar acciones sin asignar.
func set_key_binding(action: String, keycode: int) -> bool:
	if not DEFAULT_KEY_BINDINGS.has(action) or not is_key_allowed(keycode):
		return false
	var previous := get_key_binding(action)
	var other := action_for_key(keycode)
	if other != "" and other != action:
		key_bindings[other] = previous
	key_bindings[action] = keycode
	_save_settings()
	return true

func reset_key_bindings() -> void:
	key_bindings = DEFAULT_KEY_BINDINGS.duplicate()
	_save_settings()

func has_seen_hint(hint_id: String) -> bool:
	return bool(hints_seen.get(hint_id, false))

func mark_hint_seen(hint_id: String) -> void:
	if has_seen_hint(hint_id):
		return
	hints_seen[hint_id] = true
	_save_settings()

func reset_hints() -> void:
	hints_seen.clear()
	_save_settings()

func get_graphics_setting(setting: String) -> Variant:
	return graphics_settings.get(setting)

func set_graphics_setting(setting: String, value: Variant) -> void:
	if not graphics_settings.has(setting):
		return
	match setting:
		"resolution_scale":
			var scale := float(value)
			if not is_equal_approx(scale, 0.5) and not is_equal_approx(scale, 0.75) and not is_equal_approx(scale, 1.0):
				return
			graphics_settings[setting] = scale
		"fps_limit":
			var fps := int(value)
			if fps not in [0, 30, 60, 90, 120, 144]:
				return
			graphics_settings[setting] = fps
		"lamp_glow_brightness":
			graphics_settings[setting] = clampf(float(value), 0.0, 1.0)
	_save_settings()

func start_music() -> void:
	if _audio_output_available() and music_player != null and not music_player.playing:
		music_player.play()

func stop_music() -> void:
	if music_player != null:
		music_player.stop()

func play_event(event: String, target_duration: float = 0.0) -> void:
	if not _audio_output_available() or effect_players.is_empty():
		return
	var now := Time.get_ticks_msec() / 1000.0
	var minimum_gap := 0.085 if event in ["machinegunShot", "enemyMachinegun", "helicopterGun"] else (0.055 if event == "enemyHit" else 0.025)
	if now - float(last_event_time.get(event, -100.0)) < minimum_gap:
		return
	last_event_time[event] = now
	var player := _next_effect_player()
	if event == "realityFlashGlitch":
		player.stream = reality_flash_stream
		player.pitch_scale = reality_flash_stream.get_length() / target_duration if target_duration > 0.0 else 1.0
	elif event == "helicopterLock":
		if not effect_streams.has(event):
			effect_streams[event] = _build_helicopter_lock_sound()
		player.stream = effect_streams[event]
		player.pitch_scale = 1.0
	else:
		var profile: Array = _profile_for(event)
		if profile.is_empty():
			return
		if not effect_streams.has(event):
			effect_streams[event] = _build_sound(profile)
		player.stream = effect_streams[event]
		player.pitch_scale = 1.0
	player.play()

func _build_helicopter_lock_sound() -> AudioStreamWAV:
	var notes := [[0.0, 0.075, 680.0], [0.12, 0.075, 860.0], [0.24, 0.09, 1040.0]]
	var frame_count := ceili(0.33 * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(frame_count * 2)
	for index in frame_count:
		var time := float(index) / SAMPLE_RATE
		var sample := 0.0
		for note in notes:
			var start: float = note[0]
			var duration: float = note[1]
			if time >= start and time < start + duration:
				sample = sin(TAU * float(note[2]) * (time - start)) * 0.025
				break
		var signed_sample := roundi(sample * 32767.0)
		data[index * 2] = signed_sample & 0xff
		data[index * 2 + 1] = (signed_sample >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream

func _next_effect_player() -> AudioStreamPlayer:
	var player := effect_players[next_player]
	next_player = (next_player + 1) % effect_players.size()
	player.volume_db = volume_to_db(get_volume("effects")) + (REALITY_FLASH_ATTENUATION_DB if player.stream == reality_flash_stream else 0.0)
	return player

func _profile_for(event: String) -> Array:
	if SFX_PROFILES.has(event):
		return SFX_PROFILES[event]
	if event in ["fistAttack", "enemyPistol", "enemyShotgun", "enemyBazooka"]:
		return SFX_PROFILES["attack" if event == "fistAttack" else ("pistolShot" if event == "enemyPistol" else ("shotgunShot" if event == "enemyShotgun" else "bazookaShot"))]
	if event in ["enemyMachinegun", "helicopterGun"]:
		return SFX_PROFILES["machinegunShot"]
	if event == "enemyFlamethrower":
		return SFX_PROFILES["flamethrowerShot"]
	if event in ["playerExplosion", "enemyExplosion"]:
		return SFX_PROFILES["playerExplosion"]
	if event in ["candyPickup", "focusCandyPickup", "ufoWavePickup", "sweet", "weaponPickup", "vestPickup", "ammoPickup", "medkitPickup", "heal", "pickup"]:
		return SFX_PROFILES["pickup"]
	if event in ["playerHit", "hit"]:
		return SFX_PROFILES["playerHit"]
	if event == "warning":
		return SFX_PROFILES["alert"]
	if event == "ufoWaveCharge":
		return SFX_PROFILES["ufoWaveCharge"]
	if event in ["knifeAttack", "pistolShot", "shotgunShot", "machinegunShot", "flamethrowerShot", "bazookaShot", "grenadeThrow", "laserCharge", "laserShot", "ufoWave", "dash", "weaponSwitch", "armorHit", "enemyHit", "enemyDown", "alert", "helicopterArrive", "mechArrive", "exosuitArrive", "ufoArrive", "specterArrive"]:
		return SFX_PROFILES[event]
	return []

func _build_sound(profile: Array) -> AudioStreamWAV:
	var frequency: float = profile[0]
	var duration: float = profile[1]
	var wave: String = profile[2]
	var amplitude: float = profile[3]
	var slide: float = profile[4]
	var noise_amount: float = profile[5]
	var frame_count := ceili(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(frame_count * 2)
	var noise_rng := RandomNumberGenerator.new()
	noise_rng.randomize()
	for index in frame_count:
		var time := float(index) / SAMPLE_RATE
		var phase := TAU * (frequency * time + 0.5 * slide * time * time / duration)
		var oscillator := sin(phase)
		match wave:
			"triangle": oscillator = 2.0 / PI * asin(sin(phase))
			"square": oscillator = 1.0 if sin(phase) >= 0.0 else -1.0
			"saw": oscillator = 2.0 * (phase / TAU - floorf(phase / TAU + 0.5))
		var envelope := exp(-5.0 * time / duration) * clampf(1.0 - time / duration, 0.0, 1.0)
		var sample := clampf((oscillator * (1.0 - noise_amount) + noise_rng.randf_range(-1.0, 1.0) * noise_amount) * envelope * amplitude, -1.0, 1.0)
		var signed_sample := roundi(sample * 32767.0)
		data[index * 2] = signed_sample & 0xff
		data[index * 2 + 1] = (signed_sample >> 8) & 0xff
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) != OK:
		return
	var legacy_effects_enabled := bool(config.get_value("display", "fullscreen_effects", true))
	if config.has_section_key("display", "damage_feedback_level"):
		var stored_damage_level := str(config.get_value("display", "damage_feedback_level", "normal"))
		damage_feedback_level = stored_damage_level if stored_damage_level in DAMAGE_FEEDBACK_LEVELS else "normal"
	else:
		damage_feedback_level = "normal" if bool(config.get_value("display", "damage_feedback", true)) else "off"
	for channel in volumes.keys():
		volumes[channel] = clampf(float(config.get_value("audio", channel, volumes[channel])), 0.0, 1.0)
	for option in display_options.keys():
		var default_value: bool = display_options[option]
		if option in ["focus_glow", "boost_glow", "reality_flash", "autumn_leaves", "blood_effects"]:
			default_value = legacy_effects_enabled
		display_options[option] = bool(config.get_value("display", option, default_value))
	_load_key_bindings(config)
	if config.has_section("hints"):
		for hint_id in config.get_section_keys("hints"):
			if bool(config.get_value("hints", hint_id, false)):
				hints_seen[hint_id] = true
	for setting in graphics_settings.keys():
		var value: Variant = config.get_value("display", setting, graphics_settings[setting])
		if setting == "resolution_scale":
			var scale := float(value)
			if is_equal_approx(scale, 0.5) or is_equal_approx(scale, 0.75) or is_equal_approx(scale, 1.0):
				graphics_settings[setting] = scale
		elif setting == "lamp_glow_brightness":
			graphics_settings[setting] = clampf(float(value), 0.0, 1.0)
		elif int(value) in [0, 30, 60, 90, 120, 144]:
			graphics_settings[setting] = int(value)

func _load_key_bindings(config: ConfigFile) -> void:
	var loaded: Dictionary = DEFAULT_KEY_BINDINGS.duplicate()
	var used: Dictionary = {}
	var valid := true
	for action in KEY_ACTION_ORDER:
		var keycode := int(config.get_value("controls", action, DEFAULT_KEY_BINDINGS[action]))
		if not is_key_allowed(keycode) or used.has(keycode):
			valid = false
			break
		used[keycode] = action
		loaded[action] = keycode
	key_bindings = loaded if valid else DEFAULT_KEY_BINDINGS.duplicate()

func _save_settings() -> void:
	if settings_path.is_empty():
		return
	var config := ConfigFile.new()
	for channel in volumes.keys():
		config.set_value("audio", channel, volumes[channel])
	for option in display_options.keys():
		config.set_value("display", option, display_options[option])
	config.set_value("display", "damage_feedback_level", damage_feedback_level)
	for setting in graphics_settings.keys():
		config.set_value("display", setting, graphics_settings[setting])
	for action in KEY_ACTION_ORDER:
		config.set_value("controls", action, get_key_binding(action))
	for hint_id in hints_seen.keys():
		config.set_value("hints", hint_id, true)
	var error := config.save(settings_path)
	if error != OK:
		push_warning("No se pudieron guardar los ajustes de audio: %s" % error_string(error))

func _apply_volumes() -> void:
	var master := get_volume("master")
	if AudioServer.bus_count > 0:
		AudioServer.set_bus_volume_linear(0, master)
	if music_player != null:
		music_player.volume_db = volume_to_db(0.48 * get_volume("music"))
	for player in effect_players:
		player.volume_db = volume_to_db(get_volume("effects"))
