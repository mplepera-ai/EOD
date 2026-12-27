extends VBoxContainer
signal speed_requested(speed: String)
var buttons: Dictionary = {}
var _status: Label
func _ready() -> void:
	add_theme_constant_override("separation", 8)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	add_child(row)
	for speed: String in ["Pause", "1x", "Fast"]:
		var button := Button.new()
		button.text = speed
		button.toggle_mode = true
		button.custom_minimum_size = Vector2(88, 48)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(func() -> void: speed_requested.emit(speed))
		row.add_child(button)
		buttons[speed] = button
	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 15)
	add_child(_status)

func apply_status(status: Dictionary, tick: int, error: String = "") -> void:
	for speed: String in buttons: buttons[speed].set_pressed_no_signal(speed == status.speed)
	_status.text = "%s  ·  Tick %s" % ["Paused" if status.speed == "Pause" else status.speed, tick]
	if status.catching_up: _status.text += "  ·  Catching up"
	var problem: String = error if not error.is_empty() else str(status.error)
	if not problem.is_empty(): _status.text = problem

func status_text() -> String:
	return _status.text
