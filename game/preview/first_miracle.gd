extends "res://presentation/gameplay/gameplay_host.gd"
const Fields = preload("res://preview/fields.gd")
const Valley = preload("res://preview/valley.gd")
var fields := Fields.new()
var valley := Valley.new()
var selected := -1
var card := PanelContainer.new()
var field_name := Label.new()
var condition := Label.new()
var cast := Button.new()
var restart := Button.new()
var clock := ProgressBar.new()
const PREVIOUS := &"eod_last_harvest"
var ended := false

func _ready() -> void:
	automatic = false
	super._ready()
	add_child(valley)
	valley.build(fields)
	camera_controller.rotate_by(-0.39)
	camera_controller.zoom_by(0.43)
	_title.text = "THE FIRST MIRACLE"
	_title.add_theme_color_override("font_color", Color("fff4d4"))
	_title.add_theme_color_override("font_outline_color", Color("273d31"))
	_title.add_theme_constant_override("outline_size", 7)
	_hint.add_theme_color_override("font_outline_color", Color("273d31"))
	_hint.add_theme_constant_override("outline_size", 5)
	_hud.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	card.add_child(col)
	field_name.add_theme_font_size_override("font_size", 19)
	field_name.add_theme_color_override("font_color", Color("f4d796"))
	col.add_child(field_name)
	condition.add_theme_font_size_override("font_size", 15)
	col.add_child(condition)
	var actions := HBoxContainer.new()
	col.add_child(actions)
	for b in [cast, restart]:
		b.custom_minimum_size.y = 44
		b.add_theme_font_size_override("font_size", 15)
		actions.add_child(b)
	cast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cast.pressed.connect(call_rain)
	restart.text = "Replay"
	restart.pressed.connect(_replay)
	_hud.add_child(clock)
	clock.max_value = Fields.DURATION
	clock.show_percentage = false
	clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout()
	set_speed("1x")
	_update_fields()

func _replay() -> void:
	if ended:
		var s := fields.summary()
		get_tree().root.set_meta(PREVIOUS,s.total-s.damaged)
	get_tree().reload_current_scene()

func _layout() -> void:
	super._layout()
	if not card.is_inside_tree(): return
	var size := get_viewport().get_visible_rect().size
	card.size = Vector2(minf(352, size.x-32), 120)
	card.position = Vector2(16, size.y-card.size.y-(115 if size.x < 760 else 18))
	clock.position = Vector2(20,78)
	clock.size = Vector2(236,8)
	_hint.text = "Dry spell   ·   %ds left   ·   %d showers" % [Fields.DURATION-fields.tick, fields.reserve]
	if ended:
		_hint.text = "Dry spell ended   ·   %d of %d showers used" % [Fields.CHARGES-fields.reserve, Fields.CHARGES]

func blocks_world(point: Vector2) -> bool:
	return card.get_global_rect().has_point(point) or (panel.visible and panel.get_global_rect().has_point(point)) or (time_controls.visible and time_controls.get_global_rect().has_point(point))

func handle_world_input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
		if blocks_world(event.position):
			camera_controller.cancel_gesture()
			return
	var tap: Variant = camera_controller.handle(event)
	if tap == null: return
	var hit = Plane(Vector3.UP,0.2).intersects_ray(camera.project_ray_origin(tap),camera.project_ray_normal(tap))
	selected = fields.plot_at(hit) if hit != null and not ended else -1
	valley.focus(selected)
	if selected >= 0:
		clear_selection()
	else:
		selection.select_at(tap,world.pool(),camera)
		refresh_ui()
	_update_fields()

func call_rain() -> void:
	if fields.rain(selected):
		valley.shower(selected)
		_update_fields()

func set_speed(speed: String) -> void:
	super.set_speed("Pause" if ended else speed)

func _process(delta: float) -> void:
	if ended or coordinator.runner.status().speed == "Pause": return
	# Limit elapsed time here so fast playback also ends at the last field tick.
	var state: Dictionary = coordinator.runner.status()
	var budget: float = Fields.DURATION - fields.tick - state.pending_ticks + 0.0000001
	var rate: float = coordinator.runner.SPEEDS[state.speed]
	if coordinator.step(minf(delta,maxf(0.0,budget)/rate)) <= 0: return
	fields.advance_to(coordinator.tick())
	if fields.tick >= Fields.DURATION:
		ended = true
		selected = -1
		valley.focus(-1)
		set_speed("Pause")
		time_controls.hide()
	refresh_ui()
	_update_fields()

func _update_fields() -> void:
	valley.refresh(fields)
	clock.value = fields.tick
	var s := fields.summary(selected)
	if ended:
		field_name.text = "%d of %d beds survived" % [s.total-s.damaged,s.total]
		if get_tree().root.has_meta(PREVIOUS):
			field_name.text += "   ·   Last time %d" % get_tree().root.get_meta(PREVIOUS)
		condition.text = "%d healthy   ·   %d recovering   ·   %d stressed" % [s.healthy,s.recovering,s.stressed]
		cast.hide()
	elif selected < 0:
		field_name.text = "Three fields   ·   %d showers left" % fields.reserve
		condition.text = "Tap a field to inspect it, or let the sky stay clear." if s.damaged == 0 else "%d beds lost to drought. Tap a field for details." % s.damaged
		cast.show()
	else:
		field_name.text = "%s   ·   %d%% moisture" % [Fields.NAMES[selected],s.water]
		condition.text = "%d healthy   ·   %d recovering   ·   %d stressed   ·   %d lost" % [s.healthy,s.recovering,s.stressed,s.damaged]
		if s.damaged == s.total: condition.text = "The soil can drink again. These crops are lost."
		cast.show()
	var reason := fields.blocked(selected)
	cast.disabled = reason != ""
	cast.text = reason if reason != "" else "Call rain   ·   1 shower"
	_layout()
