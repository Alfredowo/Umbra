extends Node2D

@onready var city = $City
@onready var player = $Player

var started := false
var paused := false
var overlay: ColorRect
var title_label: Label
var help_label: Label
var action_button: Button
var hud_label: Label

func _ready() -> void:
	player.city_world = city
	_create_interface()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_ESCAPE and started:
		_set_paused(not paused)
	elif event.keycode == KEY_ENTER and not started:
		_start_game()
	elif event.keycode == KEY_SPACE and started and not paused:
		player.try_start_dash()

func _process(_delta: float) -> void:
	if started and not paused:
		hud_label.text = "♥ ×5     ENERGÍA %d/100     ESPACIO DASH     ESC PAUSA" % roundi(player.energy)

func _create_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	overlay = ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.035, 0.04, 0.075, 0.9)
	layer.add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var layout := VBoxContainer.new()
	layout.custom_minimum_size = Vector2(620, 0)
	layout.add_theme_constant_override("separation", 18)
	center.add_child(layout)
	title_label = Label.new()
	title_label.text = "UMBRAL"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 56)
	title_label.add_theme_color_override("font_color", Color("d7b9a0"))
	layout.add_child(title_label)
	help_label = Label.new()
	help_label.text = "Supervivencia en Halloween\nWASD para moverte · ESPACIO para esquivar · ESC para pausar"
	help_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	help_label.add_theme_font_size_override("font_size", 19)
	help_label.add_theme_color_override("font_color", Color("ded8cb"))
	layout.add_child(help_label)
	action_button = Button.new()
	action_button.text = "INICIAR"
	action_button.custom_minimum_size = Vector2(220, 50)
	action_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	action_button.pressed.connect(_on_action_pressed)
	layout.add_child(action_button)
	hud_label = Label.new()
	hud_label.position = Vector2(22, 18)
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_color", Color("e8dfce"))
	layer.add_child(hud_label)

func _on_action_pressed() -> void:
	if not started:
		_start_game()
	else:
		_set_paused(false)

func _start_game() -> void:
	started = true
	paused = false
	player.active = true
	overlay.hide()
	hud_label.text = "♥ ♥ ♥ ♥ ♥    ENERGÍA 100/100    ESPACIO DASH · WASD · ESC"

func _set_paused(value: bool) -> void:
	paused = value
	player.active = not value
	if value:
		title_label.text = "PAUSA"
		help_label.text = "La partida está en pausa."
		action_button.text = "REANUDAR"
		overlay.show()
	else:
		overlay.hide()
