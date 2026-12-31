extends SceneTree
## godot --headless --path game --script res://prototypes/eod_build/test_cottage.gd
const Home = preload("res://prototypes/eod_build/cottage_run.gd")
const Crew = Home.Crew
const Plot = Home.Plot
const ALL := ["301-1", "301-2", "301-3", "302-1", "302-2", "302-3"]
const STAGES := ["footprint", "frame", "walls", "roof", "occupied"]
const REQUIRED := [0, 2, 4, 6, 6]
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
	var h: Dictionary = s.home
	var physical: Array = s.loose + s.cargo + h.stock + h.used
	physical.sort()
	var count := 0 if s.trees[301].standing else (3 if s.trees[302].standing else 6)
	if physical != ALL.slice(0, count) or h.used + h.stock != s.delivered: return false
	if h.on_site != h.stock.size() or h.installed != h.used.size() or not s.trees[303].standing: return false
	if h.missing != 6 - s.delivered.size() or h.on_site < 0 or h.missing < 0: return false
	if h.stage in STAGES and (STAGES[h.labor] != h.stage or REQUIRED[h.labor] != h.installed): return false
	if h.stage == "occupied":
		return h.shortfall == 0 and h.grant == {"household": 101, "site": 501, "places": 1}
	return h.grant.is_empty() and h.shelter == 0

func _build(h: Dictionary) -> Dictionary:
	return {"kind": "build", "worker": 202, "site": 501, "household": 101, "revision": h.tick, "stage": h.next}

func _reject(run: Home, changes: Dictionary, reason: String) -> void:
	var command := _build(run.view().home)
	command.merge(changes, true)
	var before := run.fingerprint()
	var result := run.step(command)
	_check(not result.ok and result.get("reason") == reason and run.fingerprint() == before,
		"reject %s atomically, got %s" % [reason, result])

func _reopen(run: Home) -> void:
	var digest := run.fingerprint()
	for i: int in 10:
		var h: Dictionary = run.view().home
		h.stock.append("303-1")
		h.used.clear()
		h.grant.places = 99
		h.receipt.clear()
		var ledger := run.history()
		ledger.events.clear()
	_check(digest == run.fingerprint(), "detached inspection and reopening")

func _continuation(run: Home) -> Home:
	var fresh := Home.new()
	var packet := run.snapshot()
	var digest := run.fingerprint()
	_check(not packet.is_empty() and fresh.restore(packet, digest) and fresh.fingerprint() == digest
		and fresh.view() == run.view() and fresh.history() == run.history(), "restore " + run.view().home.stage)
	return fresh

func _finish(run: Home) -> void:
	for i: int in 150:
		var s := run.view()
		var cmd := Crew.order(s)
		if cmd.is_empty(): return
		var result := run.step(cmd)
		_check(result.ok and _conserved(run.view()), "complete " + s.home.profile)
		if not result.ok: return
	_check(false, "adapter failed to stop")

func _survey() -> void:
	var map := Plot.parcel()
	var original := map.duplicate(true)
	var result := Plot.survey(map, 501)
	_check(result.reason == "" and map == original and result.cells.size() == 25
		and result.path.front() == Plot.ACCESS and result.path.back() == Plot.DOOR, "pure survey with route")
	for i: int in result.path.size():
		var point: Vector2i = result.path[i]
		_check(point not in result.cells and point not in map.occupied and Plot.BOUNDS.has_point(point)
			and (i == 0 or point.distance_squared_to(result.path[i - 1]) == 1), "walkable cardinal path")
	for cell: Vector2i in result.cells:
		for field: String in ["occupied", "service", "reserved"]:
			var blocked := original.duplicate(true)
			if field == "reserved": blocked.reserved[cell] = 502
			else: blocked[field].append(cell)
			var before := blocked.duplicate(true)
			_check(Plot.reserve(blocked, 501).reason != "" and before == blocked, "no partial claim on " + field)
	_check(Plot.reserve(map, 501).reason == "" and map.reserved.size() == 25, "reserve footprint")
	_check(Plot.reserve(map, 502).reason == "reserved_cell" and map.reserved.values().count(501) == 25,
		"second footprint refused")
	map.reserved.erase(Vector2i.ZERO)
	_check(Plot.survey(map, 501, true).reason == "reservation_lost", "verify all cells at work boundary")
	print("B3 footprint=25 cells, 75 overlap controls, entry route=", result.path.size(), " cells")

func _run_once() -> Home:
	seed(SEED)
	var run := Home.new()
	var first: Dictionary = run.view().home
	_check(first.proposed and first.stage == "footprint" and first.reserved_cells == 25 and first.shortfall == 1
		and first.labor == 0 and first.installed == 0 and first.on_site == 0, "shortage starts a free footprint")
	var initial := run.fingerprint()
	_check(run.propose().reason == "existing_proposal" and run.fingerprint() == initial, "one proposal per need")
	_reject(run, {}, "supplying")
	for i: int in 133:
		var state := run.view()
		var order := Crew.order(state)
		var result := run.step(order)
		_check(result.ok and not result.replay and _conserved(run.view()) and run.view().home.labor == 0, "supply %d" % i)
		if not result.ok: return run
		if order.kind == "deliver" and i < 132:
			var before := run.fingerprint()
			_check(run.step(order).replay and run.fingerprint() == before, "no duplicate intake %d" % i)
	_check(run.timber.fingerprint() == "bd44540ff55997fa323ee1a76e2a11e9c688878a588176b3999ae8150d8b0bb8",
		"unchanged B2 supplier, including decisions and retries")
	_reject(run, {}, "approach")
	for i: int in 4:
		var cmd := Crew.order(run.view())
		_check(cmd.kind == "approach" and run.step(cmd).ok and run.view().home.labor == 0, "move before labor")
	_check(run.view().home.receipt.event_type == "cottage.arrive" and run.view().workers[202].pos == Vector2i(378, 388),
		"builder arrived outside footprint")
	_reject(run, {"worker": 201}, "wrong_builder")
	_reject(run, {"site": 502}, "wrong_project")
	_reject(run, {"household": 102}, "wrong_project")
	_reject(run, {"revision": 132}, "stale_revision")
	_reject(run, {"stage": "occupied"}, "wrong_stage")
	_reject(run, {"worker": true}, "invalid_command")
	var commands := []
	for i: int in STAGES.size():
		var state := run.view()
		var h: Dictionary = state.home
		_check(h.stage == STAGES[i] and h.on_site == 6 - REQUIRED[i] and h.labor == i
			and h.stock == ALL.slice(REQUIRED[i]) and h.used == ALL.slice(0, REQUIRED[i])
			and h.shortfall == (0 if i == 4 else 1) and _conserved(state), "fixture row " + STAGES[i])
		_reopen(run)
		var copy := _continuation(run)
		_finish(copy)
		_check(copy.view().home.shelter == 1 and copy.view().home.shortfall == 0, "one place from " + STAGES[i])
		if i == 4: break
		var cmd := Crew.order(state)
		var result := run.step(cmd)
		_check(result.ok and not result.replay and result.receipt == 11 + i, "each row committed once")
		commands.append(cmd.duplicate())
		cmd.site = 502
		_reject(run, cmd, "stale_revision")
	var end := run.fingerprint()
	for attempt: int in 3:
		run = _continuation(run)
		_reopen(run)
		for i: int in commands.size():
			var result := run.step(commands[i])
			_check(result.ok and result.replay and result.receipt == i + 11, "retry earlier work after reload")
		_reject(run, {"stage": "occupied"}, "occupied")
		_check(run.propose().reason == "existing_proposal" and run.fingerprint() == end, "no duplicate shelter")
	return run

func _receipts(run: Home) -> void:
	var events: Array = run.history().events
	var expected := ["proposal", "footprint", "delivery", "delivery", "delivery", "delivery",
		"move", "move", "move", "arrive", "frame", "walls", "roof", "occupied"]
	var inbound := []
	var installed := []
	var previous := {}
	_check(events.size() == expected.size(), "complete cottage ledger")
	for i: int in events.size():
		var event: Dictionary = events[i]
		var facts: Dictionary = event.facts
		var before: Dictionary = event.state_deltas.before
		var after: Dictionary = event.state_deltas.after
		_check(event.event_id == i + 1 and event.event_type == "cottage." + expected[i]
			and event.parent_event_ids == ([i] if i else []) and (i == 0 or previous == before), "chain %d" % i)
		_check(after.labor - before.labor == facts.labor_delta and after.installed - before.installed == facts.installed_delta
			and after.shelter - before.shelter == facts.shelter_delta, "receipt amounts %d" % i)
		if expected[i] == "delivery":
			var origin: Dictionary = run.timber.history().events[facts.delivery_receipt - 1]
			_check(origin.event_type == "timber.deliver" and origin.tick == event.tick and origin.facts.logs == facts.logs
				and origin.actors == event.actors, "actual source delivery")
			inbound.append_array(facts.logs)
		if i >= 10:
			_check(facts.labor_delta == 1 and event.actors == [202] and facts.builder_cm == [378, 388]
				and facts.logs.size() == before.on_site - after.on_site
				and facts.delivery_receipts == [[10], [26, 33], [33, 39], []][i - 10], "install from receipts %d" % i)
			installed.append_array(facts.logs)
		_check(after.on_site == inbound.size() - installed.size() and after.on_site >= 0, "ledger reconciliation")
		previous = after
	_check(inbound == ALL and installed == ALL and previous.labor == 4 and previous.shelter == 1,
		"timber, labor and shelter totals")

func _controls() -> void:
	# Terminal stage, reason, site stock, installed units, work, shortfall.
	var controls := {
		"zero_need": ["idle", "no_shortfall", 0, 0, 0, 0],
		"occupied_cell": ["proposed", "occupied_cell", 0, 0, 0, 1],
		"service_route": ["proposed", "service_route", 0, 0, 0, 1],
		"reserved_cell": ["proposed", "reserved_cell", 0, 0, 0, 1],
		"closed_door": ["proposed", "entrance_blocked", 0, 0, 0, 1],
		"no_access": ["proposed", "no_access", 0, 0, 0, 1],
		"no_timber": ["footprint", "awaiting_timber", 0, 0, 0, 1],
		"five": ["walls", "awaiting_timber", 1, 4, 2, 1],
		"paused": ["frame", "labor_paused", 4, 2, 1, 1],
		"blocked": ["roof", "entrance_blocked", 0, 6, 3, 1]}
	for profile: String in controls:
		var run := Home.new(profile)
		_finish(run)
		var s := run.view()
		var h: Dictionary = s.home
		var result := [h.stage, h.reason, h.on_site, h.installed, h.labor, h.shortfall]
		_check(result == controls[profile] and h.shelter == 0 and _conserved(s), "control " + profile)
		_check(h.proposed == (profile != "zero_need"), "proposal depends on need")
		if h.stage in ["idle", "proposed", "footprint"]:
			_check(s.tick == 0 and s.trees[301].standing and s.trees[302].standing, "no speculative timber")
		if profile == "five":
			_check(h.stock == ["302-2"] and h.missing == 1 and s.loose == ["302-3"] and h.next_cost == 2,
				"fifth log retained, sixth has not arrived")
		var digest := run.fingerprint()
		for attempt: int in 20: _check(Crew.order(s).is_empty(), "stalled " + profile)
		_reject(run, {}, h.reason)
		_reopen(run)
		var duplicate := run.propose()
		_check(not duplicate.ok and run.fingerprint() == digest, "no duplicate proposal")
		run = _continuation(run)
		_reject(run, {}, h.reason)
		print("B3 ", profile, " tick=", h.tick, " ", result)
		if profile in ["paused", "blocked"]:
			_check(run.resume().ok and run.view().home.labor == h.labor and run.view().home.used == h.used,
				"resuming itself spends nothing")
			_check(not run.resume().ok, "cannot resume twice")
			_finish(run)
			_check(run.view().home.shelter == 1 and run.view().home.labor == 4
				and run.view().home.used == ALL, "complete after " + profile)

func _damage(control: Home) -> void:
	var run := Home.new("no_timber")
	var original := run.fingerprint()
	var packet := control.snapshot()
	var digest := control.fingerprint()
	var damaged := packet.duplicate()
	damaged[-1] ^= 1
	_check(not run.restore(damaged, digest) and not run.restore(packet, original)
		and not run.restore(packet.slice(0, 32), digest) and run.fingerprint() == original, "atomic packet rejection")
	for field: String in ["shortfall", "labor", "grant", "installed", "map"]:
		var data: Dictionary = bytes_to_var(Home.Storage.unpack(packet))
		match field:
			"grant": data.site.grant.places = 2
			"installed": data.site.installed[5] = "301-1"
			"map": data.site.map.reserved.clear()
			_: data.site[field] += 1
		var raw := var_to_bytes(data)
		_check(not run.restore(Home.Storage.pack(raw), Home.Storage.digest(raw).hex_encode())
			and run.fingerprint() == original, "reject invalid " + field)

func _press(scene: Node3D, code: Key) -> void:
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = code
	scene._unhandled_key_input(key)

func _playback(control: Home) -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	var art: Node3D = scene.get_node("Clearing")
	var seen := []
	for i: int in 820:
		scene._process(0.125)
		var h: Dictionary = scene._view.home
		if h.stage not in seen:
			seen.append(h.stage)
			_check(art.pegs.visible and art.cottage.visible == (h.labor > 0), "pegs and construction " + h.stage)
			if h.labor > 0:
				_check(art.cottage.frame.visible and art.cottage.walls.visible == (h.labor >= 2)
					and art.cottage.roof.visible == (h.labor >= 3)
					and art.cottage.occupied.visible == (h.labor == 4), "visible geometry " + h.stage)
			if h.stage == "walls":
				var digest := scene._home.fingerprint() as String
				_press(scene, KEY_SPACE)
				scene._process(20.0)
				_check(scene._home.fingerprint() == digest, "pause freezes labor")
				_press(scene, KEY_SPACE)
	_check(seen == STAGES and scene._home.fingerprint() == control.fingerprint(), "continuous scene")
	for i: int in 6:
		_press(scene, KEY_I)
		_check(scene._inspect == (i % 2 == 0) and scene._home.fingerprint() == control.fingerprint(),
			"reopen occupied card without granting shelter")
	for id: String in ALL:
		_check(art.logs[id].visible and art.logs[id].scale.x < 0.6, "same marked mesh installed " + id)
	_press(scene, KEY_R)
	_check(scene._view.home.shelter == 0 and scene._view.home.labor == 0 and not art.cottage.visible, "replay from empty")
	for i: int in 104: scene._process(1.0)
	_check(scene._home.fingerprint() == control.fingerprint(), "different frame schedule")
	scene._chapter = PackedStringArray(["--no-timber"])
	_press(scene, KEY_R)
	for i: int in 60: scene._process(1.0)
	_check(scene._view.home.reason == "awaiting_timber" and art.pegs.visible and not art.cottage.visible,
		"no timber stays unfinished in scene")
	scene.free()

func _test() -> void:
	_check(OS.is_debug_build() and FileAccess.get_sha256(Home.Supply.FIXTURE) ==
		"f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff", "assertions and pinned fixture")
	_survey()
	var control := _run_once()
	_receipts(control)
	seed(SEED)
	var second := Home.new()
	_finish(second)
	_check(second.fingerprint() == control.fingerprint(), "same seed, commands, receipts and state")
	_controls()
	_damage(control)
	_playback(control)
	print("B3 seed=", SEED, " end=", control.view().home.tick, " sha256=", control.fingerprint())
	print("B3 checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
