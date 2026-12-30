extends SceneTree
## godot --headless --path game --script res://prototypes/eod_build/test_timber.gd
const Run = preload("res://prototypes/eod_build/timber_run.gd")
const Workers = preload("res://prototypes/eod_build/scripted_workers.gd")
const ALL := ["301-1", "301-2", "301-3"]
const LOAD := ["301-1", "301-2"]
const SEED := 104
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("_test")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", label)

func _conserved(s: Dictionary) -> bool:
	var physical: Array = s.loose + s.cargo + s.delivered
	physical.sort()
	return physical == ([] if s.trees[301].standing else ALL) and s.cargo.size() <= 2 \
		and s.reserved in [[], LOAD] and (s.reserved.is_empty() or s.loose == ALL) \
		and s.trees[302].standing and s.trees[303].standing

func _advance(run: Run, phase: String) -> bool:
	for i: int in 60:
		var s := run.view()
		if s.phase == phase: return true
		var result := run.step(Workers.order(s))
		if not result.ok or not _conserved(run.view()):
			_check(false, "advance to %s from %s at %d: %s" % [phase, s.phase, s.tick, result])
			return false
	_check(false, "never reached " + phase)
	return false

func _deny(run: Run, changes: Dictionary, reason: String) -> void:
	var s := run.view()
	var history := run.history()
	var cmd := Workers.order(s)
	cmd.merge(changes, true)
	var result := run.step(cmd)
	_check(result == {"ok": false, "reason": reason}, "%s rejected: %s" % [reason, result])
	_check(run.view() == s and run.history() == history, reason + " changed nothing")

func _replay(run: Run, cmd: Dictionary, id: int) -> void:
	var before := run.view()
	var history := run.history()
	for attempt: int in 2:
		_check(run.step(cmd) == {"ok": true, "replay": true, "receipt": id}, "retry original receipt")
		_check(run.view() == before and run.history() == history, "retry created no state, time or receipts")

func _route() -> Dictionary:
	seed(SEED)
	var run := Run.new()
	var s := run.view()
	_check(s.tick == 0 and s.offer.kind == "fell" and s.offer.source == 301 and s.site == 501, "first offer")
	_check(s.workers[201].pos == Vector2i.ZERO and s.workers[202].pos == Vector2i(100, 0)
		and s.trees[301].pos == Vector2i(900, 0) and s.plot == Vector2i(200, 400), "fixture positions")
	_check(s.trees[302].pos == Vector2i(1000, 300) and s.trees[303].pos == Vector2i(3300, 0)
		and s.trees[301].standing and _conserved(s), "unharvested controls")
	var control: Dictionary = s.trees.duplicate(true)
	var steps := []
	var harvest := {}
	for i: int in 60:
		s = run.view()
		if s.phase == "done": break
		var cmd := Workers.order(s)
		var result := run.step(cmd)
		if not result.ok:
			_check(false, "tick %d: %s" % [s.tick, result])
			return {}
		var after := run.view()
		steps.append([cmd, after.tick, after.phase, result.receipt])
		if after.phase == "ready": harvest = cmd
		_check(after.tick == s.tick + 1 and _conserved(after), "inventory tick %d" % after.tick)
		_check(after.trees[302] == control[302] and after.trees[303] == control[303], "controls unchanged")
		if cmd.kind in ["work", "pickup", "deliver"]:
			_replay(run, cmd, result.receipt)
		match after.phase:
			"to_tree":
				_check(after.claim.worker == 201 and after.trees[301].standing and after.work == 0, "tree held")
			"cut":
				_check(after.work < 3 and after.workers[201].pos == Vector2i(785, 0) and after.loose.is_empty(), "cut at access only")
			"ready":
				_check(not after.trees[301].standing and after.work == 3 and after.loose == ALL
					and after.claim.is_empty() and after.offer.remaining == 3, "three logs from completed work")
			"to_logs", "load":
				_check(after.loose == ALL and after.reserved == LOAD and after.cargo.is_empty()
					and after.claim.worker == 202, "reservation is not cargo")
			"to_plot", "unload":
				_check(after.loose == ["301-3"] and after.reserved.is_empty() and after.cargo == LOAD
					and after.carrier == 202 and after.delivered.is_empty(), "actual load aboard")
	s = run.view()
	_check(s.phase == "done" and s.delivered == LOAD and s.loose == ["301-3"] and s.cargo.is_empty()
		and s.claim.is_empty() and s.reserved.is_empty() and s.carrier == 0 and Workers.order(s).is_empty(), "one load only")
	var history := run.history()
	var expected := ["reserve", "arrive", "work", "work", "harvest", "reserve", "arrive", "pickup", "arrive", "deliver"]
	_check(history.events.size() == expected.size() and history.edges.size() == 9, "receipt count")
	var last := {}
	for e: Dictionary in history.events:
		var id: int = e.event_id
		_check(e.event_type == "timber." + expected[id - 1] and e.targets == [301, 501], "receipt order and endpoints")
		_check(e.actors == ([201] if id <= 5 else [202]) and e.facts.claim.id == (1 if id <= 5 else 6), "actor and claim")
		_check(e.parent_event_ids == ([] if id == 1 else [id - 1]) and e.facts.cause != "", "causal parent")
		_check(last.is_empty() or last == e.state_deltas.before, "entry balances")
		last = e.state_deltas.after
	_check(s.receipt.facts.logs == LOAD and s.receipt.facts.cause == "cargo_at_plot"
		and s.receipt.facts.cargo_delta == -2 and last.delivered == 2 and last.loose == 1, "delivery evidence")
	_replay(run, steps[-1][0], 10)
	_replay(run, harvest, 5)
	return {"history": history, "steps": steps, "end": run.view()}

func _refusals() -> void:
	var run := Run.new()
	_deny(run, {"source": 302}, "wrong_source")
	_deny(run, {"worker": 201.0}, "invalid_command")
	_deny(run, {"worker": 202, "pos": Vector2i(100, 0)}, "ineligible_worker")
	if not _advance(run, "to_tree"): return
	_deny(run, {"kind": "work", "pos": Vector2i.ZERO}, "not_at_tree")
	_deny(run, {"pos": Vector2i(785, 0)}, "step_too_far")
	_deny(run, {"kind": "work", "pos": Vector2i(785, 0)}, "wrong_position")
	_deny(run, {"claim_id": 99}, "wrong_claim")
	if not _advance(run, "ready"): return
	_deny(run, {"kind": "fell", "worker": 201, "pos": Vector2i(785, 0)}, "stump")
	if not _advance(run, "to_logs"): return
	_deny(run, {"kind": "pickup", "pos": Vector2i(100, 0)}, "not_at_source")
	var delayed := Workers.order(run.view())
	delayed.pos = Vector2i(100, 0)
	_check(run.step(delayed).ok and run.view().cargo.is_empty() and run.view().loose == ALL, "delayed step is not arrival")
	_deny(run, {"revision": delayed.revision}, "stale_revision")
	if not _advance(run, "load"): return
	_deny(run, {"worker": 201, "pos": Vector2i(785, 0)}, "not_owner")
	if not _advance(run, "to_plot"): return
	_deny(run, {"kind": "deliver", "pos": run.view().workers[202].pos}, "not_at_plot")
	if not _advance(run, "unload"): return
	_deny(run, {"site": 502}, "wrong_plot")
	var detached := run.view()
	detached.cargo.clear()
	detached.workers[202].pos = Vector2i.ZERO
	detached.receipt.facts.cause = "forged"
	var copy := run.history()
	copy.events.clear()
	_check(run.view().cargo == LOAD and run.view().receipt.facts.cause == "to_plot"
		and run.history().events.size() == 9, "no authority leaks")
	_check(_advance(run, "done") and run.view().delivered == LOAD, "legitimate delayed delivery")

func _interruptions() -> void:
	for phase: String in ["to_tree", "cut", "to_logs", "load", "to_plot", "unload"]:
		var run := Run.new()
		if not _advance(run, phase): return
		if phase in ["cut", "to_plot"]: run.step(Workers.order(run.view()))
		var before := run.view()
		var cmd := Workers.order(before)
		cmd.kind = "cancel"
		cmd.pos = before.workers[cmd.worker].pos
		var result := run.step(cmd)
		var s := run.view()
		_check(result.ok and s.phase == "interrupted" and s.claim.is_empty() and s.reserved.is_empty(), "release " + phase)
		_check(_conserved(s) and s.loose == before.loose and s.work == before.work and s.trees == before.trees
			and s.delivered == before.delivered and s.cargo == before.cargo and s.carrier == before.carrier, "preserve " + phase)
		_deny_cancelled_order(run, before)
		_replay(run, cmd, result.receipt)

func _deny_cancelled_order(run: Run, before: Dictionary) -> void:
	var old := Workers.order(before)
	old.revision = run.view().tick
	_check(not run.step(old).ok and _conserved(run.view()), "cancelled claim is dead")

func _press(scene: Node3D, code: Key) -> void:
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = code
	scene._unhandled_key_input(key)

func _playback(reference: Dictionary) -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	var art: Node3D = scene.get_node("Clearing")
	_check(art.crown.visible and not art.stump.visible and not art.logs["301-3"].visible, "standing view")
	# An accelerated driver, an intentional pause mid-haul, then a fine-grained
	# replay. Scene transforms cannot complete a command or mint a receipt.
	for i: int in 27: scene._process(0.5)
	var carrying: Dictionary = scene._run.view()
	_check(carrying.cargo == LOAD and not art.crown.visible and art.stump.visible, "mid-haul view")
	var actor: Node3D = art.people[202].root
	_check(art.logs["301-1"].visible and art.logs["301-2"].visible and art.logs["301-3"].visible
		and art.logs["301-1"].position.distance_to(actor.position) < 1.5
		and art.logs["301-2"].position.distance_to(actor.position) < 1.7
		and art.logs["301-3"].position.distance_to(art.source) < 1.5, "two aboard and one loose")
	_press(scene, KEY_SPACE)
	scene._process(5.0)
	_check(scene._run.view() == carrying, "pause froze the route")
	actor.position = art.plot
	art.logs["301-3"].hide()
	_press(scene, KEY_SPACE)
	_check(scene._run.view() == carrying and art.logs["301-3"].visible, "pose edits do not change stock")
	scene._process(4.0)
	_check(scene._run.view() == reference.end and scene._run.history() == reference.history, "same accelerated result")
	_check(art.logs["301-1"].position.distance_to(art.plot) < 0.5
		and art.logs["301-2"].position.distance_to(art.plot) < 0.5, "two meshes at plot")
	_press(scene, KEY_R)
	_check(scene._run.view().tick == 0 and art.crown.visible and not art.logs["301-1"].visible, "fresh replay")
	for i: int in 144: scene._process(0.125)
	_check(scene._run.view() == reference.end and scene._run.history() == reference.history, "same replay result")
	scene.free()

func _test() -> void:
	_check(OS.is_debug_build(), "assertions enabled")
	_check(FileAccess.get_sha256(Run.FIXTURE) == "f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff", "pinned input")
	var first := _route()
	var second := _route()
	_check(not first.is_empty() and first == second, "same seed, commands, positions and receipts")
	_refusals()
	_interruptions()
	if not first.is_empty():
		_playback(first)
		print("B1 seed=", SEED, " ticks=", first.end.tick, " receipts=", first.history.events.size())
		print("B1 loose=", first.end.loose, " delivered=", first.end.delivered, " controls=302,303")
		for e: Dictionary in first.history.events: print("RECEIPT ", JSON.stringify(e))
	print("B1 checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
