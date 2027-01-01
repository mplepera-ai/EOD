extends Node
## Playback is read-only. Scenario selection starts an independent test run.
const Crew = preload("res://prototypes/eod_build/temple_workers.gd")
const Art = preload("res://prototypes/eod_build/temple_art.gd")
const Strip = preload("res://prototypes/eod_build/temple_strip.gd")
var art := Art.new()
var strip := Strip.new()
var camera: Camera3D
var profile := "hall"
var run: Crew.Run
var state: Dictionary
var order: Dictionary
var elapsed := 0.0
var paused := false
var inspect := false
var menu := false

func _ready() -> void:
	var root := get_parent()
	root.get_node("HUD/Strip").hide()
	root.get_node("HUD").add_child(strip)
	strip.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camera = root.get_node("Camera3D")
	get_viewport().msaa_3d = Viewport.MSAA_2X
	art.build(root.get_node("Clearing"))
	_reset(profile)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	if size.x <= 0: return
	var target := Vector3(-30.8, 0.45, 0.55)
	camera.position = target + Vector3(-17, 19.2, 25)
	camera.look_at(target)
	camera.size = maxf(16.0, 27.4 * size.y / size.x)
	_present()

func _reset(example: String) -> void:
	profile = example
	run = Crew.start(example)
	elapsed = 0
	paused = false
	inspect = false
	menu = false
	_refresh()

func _refresh() -> void:
	state = run.view()
	order = Crew.order(run)

func _duration() -> float:
	if order.is_empty(): return 1.0
	match order.kind:
		"move": return 0.15
		"pickup", "deliver": return 0.48
		"work", "meals", "pause": return 1.3
	return 0.94

func _process(delta: float) -> void:
	if paused or menu or inspect or order.is_empty(): return
	elapsed += delta
	while not order.is_empty() and elapsed >= _duration():
		elapsed -= _duration()
		var result := run.step(order)
		if not result.ok:
			push_error("B5 stopped at %d, %s" % [state.tick, result.reason])
			paused = true
			break
		_refresh()
	_present()

func _present() -> void:
	art.present(state, order, minf(elapsed / _duration(), 1.0), inspect)
	strip.update_view(state, paused, order.get("kind", ""), inspect, menu,
		camera.unproject_position(art.cairn.position + Vector3.UP * 2.7))

func _unhandled_input(event: InputEvent) -> void:
	# A touch can also generate a mouse press before the strip redraws.
	# Handle the native event once and leave project-wide emulation alone.
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION: return
	var key := ""
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode >= KEY_1 and event.keycode <= KEY_9:
			key = Crew.Fixtures.EXAMPLES[event.keycode - KEY_1]
		else:
			key = {KEY_I: "inspect", KEY_R: "reset", KEY_SPACE: "pause", KEY_ESCAPE: "close", KEY_M: "menu"}.get(event.keycode, "")
	elif ((event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch) and event.pressed:
		for id: String in strip.targets:
			if strip.targets[id].has_point(event.position):
				key = id
				break
	match key:
		"inspect", "cairn":
			inspect = not inspect
			menu = false
		"pause": paused = not paused
		"reset": _reset(profile)
		"close":
			menu = false
			inspect = false
		"menu":
			menu = not menu
			inspect = false
		_:
			if key not in Crew.Fixtures.EXAMPLES: return
			_reset(key)
	get_viewport().set_input_as_handled()
	_present()
