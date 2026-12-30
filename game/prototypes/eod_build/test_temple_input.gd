extends SceneTree
## Render with the real viewport. A direct viewport tap alone skips Godot's
## mouse emulation. Test both input paths and a second tap to resume.
const TARGETS := ["pause", "inspect", "cairn", "menu"]
var show: Node
var failures := 0
var cases := 0

func _initialize() -> void:
	if not OS.is_debug_build() or DisplayServer.get_name() == "headless":
		print("Use an assertion-enabled Godot with a display.")
		quit(2)
		return
	call_deferred("_test")

func _tap(path: String, target: String) -> void:
	var hit: Rect2 = show.strip.targets[target]
	assert(root.get_visible_rect().encloses(hit))
	for down in [true, false]:
		var event: InputEvent
		if path == "mouse":
			event = InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
		else:
			event = InputEventScreenTouch.new()
			event.index = 0
		event.position = hit.get_center()
		event.pressed = down
		if path == "viewport":
			root.push_input(event, true)
		else:
			Input.parse_input_event(event)
			Input.flush_buffered_events()
		await process_frame
		await RenderingServer.frame_post_draw

func _case(path: String, target: String) -> void:
	show._reset("hall")
	for i in 9:
		show._process(show._duration() - show.elapsed + 0.000001)
	assert(show.state.tick == 9 and show.state.cargo.size() == 2)
	await RenderingServer.frame_post_draw
	var fingerprint: String = show.run.fingerprint()
	var elapsed: float = show.elapsed
	await _tap(path, target)
	var held: bool = show.paused == (target == "pause") and show.menu == (target == "menu") \
		and show.inspect == (target in ["inspect", "cairn"])
	show._process(0.34)
	var tick: int = show.state.tick
	held = held and show.elapsed == elapsed and show.run.fingerprint() == fingerprint
	var resumed := false
	if held:
		await _tap(path, "pause" if target == "pause" else "close")
		resumed = not show.paused and not show.inspect and not show.menu \
			and show.run.fingerprint() == fingerprint
		show._process(0.34)
		resumed = resumed and show.state.tick == 11
	cases += 1
	if not held or not resumed: failures += 1
	print("TAP ", path, " ", target, " held=", held, " tick=", tick, " resumed=", resumed)

func _test() -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	scene._chapter = PackedStringArray(["--b5"])
	root.add_child(scene)
	current_scene = scene
	show = scene.get_node("Temple")
	show.set_process(false)
	var original := Input.emulate_mouse_from_touch
	print("INPUT ", root.get_visible_rect().size, " default emulation=", original)
	assert(original)
	for path in ["touch", "viewport", "mouse", "touch_no_emulation"]:
		if path == "touch_no_emulation": Input.emulate_mouse_from_touch = false
		for target in TARGETS:
			await _case(path, target)
	Input.emulate_mouse_from_touch = original
	print("B5a input cases=", cases, " failures=", failures)
	quit(0 if cases == 16 and failures == 0 else 1)
