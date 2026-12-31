extends SceneTree
## Read-only regression probe. Run outside the repo with --headless --path game
## --quit-after 180 --script /absolute/path/to/EOD-G5a-probe.gd.
## This exercises scene methods, not real OS events or a rendered display.
const Village = preload("res://prototypes/eod_visual/village.tscn")
const TARGETS = [38, 36, 39, 37]
const CYCLE = [38, 36, 39, 37, 38]
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if not OS.is_debug_build():
		printerr("STOP: use a Godot build with assertions.")
		quit(2)
		return
	var scene = Village.instantiate()
	root.add_child(scene)
	scene.frozen = true
	var names: Array = scene.people.Trace.data.ids
	for size: Vector2i in [Vector2i(640,360), Vector2i(1280,720), Vector2i(2400,1080)]:
		root.size = size
		await process_frame
		if root.get_visible_rect().size != Vector2(size):
			printerr("STOP: viewport size not applied: ", size)
			quit(2)
			return
		scene.view(Vector3.ZERO, 66.0)
		scene.sample(28)
		var p: Vector2 = scene.actor_pixel(28)
		var candidates: Array = []
		for i in scene.candidates(p):
			candidates.append(int(names[i]))
		var direct: Array = []
		var pointer: Array = []
		var recentered: Array = []
		for method in ["direct", "pointer"]:
			scene.selected = -1
			scene.prior_tap = Vector2(-100,-100)
			for n in 5:
				if method == "direct":
					scene.tap(p)
				else:
					for down in [true,false]:
						var ev = InputEventMouseButton.new()
						ev.position = p
						ev.button_index = MOUSE_BUTTON_LEFT
						ev.pressed = down
						scene._unhandled_input(ev)
				if scene.selected < 0:
					printerr("FAIL: no selection at ", size)
					quit(1)
					return
				if method == "direct":
					direct.append(int(names[scene.selected]))
					recentered.append(scene.candidates(scene.actor_pixel(scene.selected)).size())
				else:
					pointer.append(int(names[scene.selected]))
		print("CROWD ", size, " ids=", candidates, " direct=", direct,
			" pointer=", pointer, " recentered_query=", recentered)
		if candidates != TARGETS or direct != CYCLE or pointer != CYCLE:
			failures += 1
			print("FAIL: wrong selection cycle at ", size)
	print("SELECTION_ONLY failures=", failures, "; verify the actual HUD separately.")
	quit(1 if failures else 0)
