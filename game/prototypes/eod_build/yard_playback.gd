extends Node
## Review controls select independent fixtures. Only the adapter issues orders.
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
const Strip = preload("res://prototypes/eod_build/yard_strip.gd")
const Art = preload("res://prototypes/eod_build/yard_art.gd")
var source := Run.Source.new()
var art := Art.new()
var strip := Strip.new()
var run: Run
var state: Dictionary
var order: Dictionary
var profile := "six"
var paused := false
var inspect := false
var elapsed := 0.0

func _ready() -> void:
	var scene := get_parent()
	scene.get_node("HUD/Strip").hide()
	scene.get_node("HUD").add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var camera: Camera3D = scene.get_node("Camera3D")
	var target := Vector3(5, 1.18, 4)
	camera.position = target + Vector3(3.8, 15, 23)
	camera.look_at(target)
	get_viewport().size_changed.connect(_fit)
	_fit()
	_reset(profile)
	art.build(scene.get_node("Clearing"), state, source.after.delivered)
	_present()

func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.x > 0: get_parent().get_node("Camera3D").size = maxf(8.1, 14.4 * size.y / size.x)

func _reset(example: String) -> void:
	profile = example
	run = Crew.start(source, profile)
	elapsed = 0
	paused = false
	inspect = false
	_refresh()

func _refresh() -> void:
	state = run.view()
	order = Crew.order(state, profile)

func _duration() -> float:
	if state.receipt.is_empty(): return 1.25
	match state.receipt.event_type:
		"building.move": return 0.25
		"building.claim", "building.damage", "building.cancel": return 2.0
		"building.work", "building.unload", "building.store": return 1.5
		"building.reserve", "building.propose": return 0.75
	return 0.625

func _process(delta: float) -> void:
	if paused or (order.is_empty() and elapsed >= _duration()): return
	elapsed += delta
	for i: int in 12:
		if elapsed < _duration() or order.is_empty(): break
		elapsed -= _duration()
		var result := run.step(order)
		if not result.ok:
			push_error("B4 stopped at %d, %s" % [state.tick, result.reason])
			paused = true
			break
		_refresh()
	_present()

func _present() -> void:
	art.present(state, order, minf(elapsed / _duration(), 1), minf(elapsed / 0.46, 1))
	strip.update_yard(state, profile, paused, order.is_empty(), inspect)

func _unhandled_input(event: InputEvent) -> void:
	var key := ""
	if event is InputEventKey and event.pressed and not event.echo:
		key = {KEY_I:"inspect", KEY_R:"reset", KEY_SPACE:"pause", KEY_1:"six", KEY_2:"late",
			KEY_3:"partial", KEY_4:"cancel", KEY_5:"repair"}.get(event.keycode, "")
	elif ((event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch) and event.pressed:
		for target: String in strip.targets:
			if strip.targets[target].has_point(event.position): key = target
	match key:
		"inspect": inspect = not inspect
		"pause": paused = not paused
		"reset": _reset(profile)
		_:
			if key not in Crew.SCENARIOS: return
			_reset(key)
	get_viewport().set_input_as_handled()
	_present()
