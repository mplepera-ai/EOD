extends SceneTree
## Two independent processes, one trusted external test tape. Only accepted commands
## and clock inputs rebuild the fixture. Recorded snapshots are comparison oracles.
const Grove = preload("res://prototypes/eod_miracles/grove/grove_fixture.gd")
const ROUTES := {
	"dry": {},
	"spring_only": {0:["spring"]},
	"accelerated": {0:["spring"], 3:["growth"], 10:["harvest"]},
	"repeated": {0:["aim", "cancel", "spring"], 3:["growth", "denied"], 6:["growth"], 8:["harvest"]},
	"last_release": {24:["spring"]},
	"late_open": {35:["spring"]},
}
var checks := 0
var failures := 0
var boundaries := 0
var continuations := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 5: print("FAIL ", label)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["write", "read"] or not args[1].is_absolute_path():
		print("Usage: -- write|read <absolute temporary directory outside the project>")
		quit(1)
		return
	var directory := args[1].replace("\\", "/").simplify_path()
	var repo := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	if (directory + "/").to_lower().begins_with((repo + "/").to_lower()):
		print("Supply a separate temporary directory.")
		quit(1)
		return
	print("M2_REPLAY detached water, reserve and B harvest fixtures | trusted test tape only")
	var path := directory.path_join("grove.tape")
	if args[0] == "write":
		check(DirAccess.make_dir_recursive_absolute(directory) == OK, "external directory")
		if not failures: write_tape(path)
	else:
		read_tape(path)
	if not failures:
		print("M2_TAPE routes=", ROUTES.size(), " boundaries=", boundaries,
			" continued_steps=", continuations, " sha256=", FileAccess.get_sha256(path))
	print("M2_REPLAY ", args[0], " checks=", checks, " failures=", failures)
	quit(int(failures > 0))

func steps(route: String) -> Array:
	var inputs := []
	for tick in Grove.END + 1:
		if tick: inputs.append("tick")
		inputs.append_array(ROUTES[route].get(tick, []))
	return inputs

func act(g: RefCounted, action: String) -> Dictionary:
	match action:
		"tick": g.advance()
		"aim": return g.quote("spring", Grove.SPRING)
		"cancel": g.cancel()
		"denied": check(not g.quote("growth", Grove.WILLOW).ok, "boost cannot stack")
		_:
			var request: Dictionary = g.quote(action, Grove.SPRING if action == "spring" else Grove.WILLOW)
			var reply: Dictionary = g.commit(request)
			check(reply.ok and not reply.replay, "%s first publication at %d" % [action, g.tick])
	return {}

func write_tape(path: String) -> void:
	var rows := {}
	for route: String in ROUTES:
		var g := Grove.new()
		rows[route] = [{"tape":g.tape(), "state":g.snapshot(), "aim":{}}]
		for action: String in steps(route):
			var aim := act(g, action)
			check(g.balanced() and (action != "aim" or aim.ok), "record " + route)
			rows[route].append({"tape":g.tape(), "state":g.snapshot(), "aim":aim})
		boundaries += rows[route].size()
		check(g.tick == Grove.END, route + " complete")
		print("M2_ROUTE ", route, " commands=", g.commands.size(), " stage=", g.stage(),
			" logs=", g.loose.size(), " left=", g.spring_left, " in_flight=", g.transit)
		if route == "last_release":
			check(g.released == 3 and g.spring_left == 0, "partial final release")
		if route == "late_open":
			check(g.spring_left == 43 and g.transit[0] > 0, "late opening leaves water in flight")
	if failures: return
	var file := FileAccess.open(path, FileAccess.WRITE)
	check(file != null, "open test tape for writing")
	if not file: return
	file.store_var(rows, false)
	file.flush()
	check(file.get_error() == OK, "write frames")
	file.close()

func read_tape(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	check(file != null, "open trusted test tape")
	if not file: return
	var rows: Variant = file.get_var(false)
	check(rows is Dictionary and rows.keys() == ROUTES.keys() and file.get_position() == file.get_length(),
		"read complete route set")
	file.close()
	if failures: return
	for route: String in ROUTES:
		var inputs := steps(route)
		var frames: Array = rows[route]
		check(frames.size() == inputs.size() + 1, route + " all boundaries")
		if failures: return
		# Rebuild each prefix independently. Run the entire remaining input sequence,
		# including the first request after any interrupted or cancelled preview.
		for i in frames.size():
			var label := "%s boundary %d" % [route, i]
			var frame: Dictionary = frames[i]
			var g := Grove.new().replay(frame.tape)
			check(g != null, label + " restored")
			if not g: return
			if not frame.aim.is_empty():
				check(not g.commit(frame.aim).ok, label + " pending aim discarded")
			for command: Dictionary in frame.state.commands:
				var reply: Dictionary = g.commit(command)
				check(reply.ok and reply.replay and Grove.Same.same_data(reply.receipt,
					frame.state.receipts[command.id].receipt), label + " duplicate returns original receipt")
			check(matches(g, frame), label + " exact state after retries")
			boundaries += 1
			for j in range(i, inputs.size()):
				act(g, inputs[j])
				check(matches(g, frames[j + 1]), label + " continued to %d" % (j + 1))
				continuations += 1
				if failures: return
	probe_rejections(rows.repeated[-1].tape)

func matches(g: RefCounted, frame: Dictionary) -> bool:
	return g.balanced() and Grove.Same.same_data(g.snapshot(), frame.state) and Grove.Same.same_data(g.tape(), frame.tape)

func probe_rejections(tape: Dictionary) -> void:
	var g := Grove.new()
	var stale := g.quote("spring", Grove.SPRING)
	g.advance()
	var before := g.snapshot()
	check(not g.commit(stale).ok and g.snapshot() == before, "previous tick quote denied")
	for field in ["fixture", "issued", "tick", "digest", "commands", "order", "id", "target", "cost", "revision"]:
		var changed := tape.duplicate(true)
		match field:
			"fixture": changed.fixture = "other"
			"issued": changed.issued += 1
			"tick": changed.tick = float(changed.tick)
			"digest": changed.digest = "changed"
			"commands": changed.commands.pop_back()
			"order": changed.commands.reverse()
			"id": changed.commands[1].id = changed.commands[0].id
			"target": changed.commands[1].target = Grove.HOUSE
			"cost": changed.commands[0].cost = 0
			"revision": changed.commands[1].revision += 1
		check(g.replay(changed) == null and g.snapshot() == before, "refuse modified " + field)
	var clean := g.replay(tape)
	check(clean != null and Grove.Same.same_data(clean.tape(), tape) and g.snapshot() == before,
		"pristine replay after rejected tapes")
