extends SceneTree
## godot --headless --path game --script res://prototypes/eod_build/test_supply.gd
const Run = preload("res://prototypes/eod_build/supply_run.gd")
const Crew = preload("res://prototypes/eod_build/supply_workers.gd")
const Route = preload("res://prototypes/eod_build/supply_route.gd")
const Storage = preload("res://persistence/codecs/continuous_storage.gd")
const LOGS := ["301-1", "301-2", "301-3", "302-1", "302-2", "302-3"]
const PAIR := ["302-1", "302-2"]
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
	var pieces: Array = s.loose + s.cargo + s.delivered
	pieces.sort()
	var total := 0 if s.trees[301].standing else (3 if s.trees[302].standing else 6)
	if not s.trees[303].standing or pieces != LOGS.slice(0, total): return false
	if s.cargo.size() > 2 or (s.carrier == 0) != s.cargo.is_empty(): return false
	for piece: String in s.reserved:
		if piece not in s.loose or s.reserved.count(piece) != 1: return false
	if not s.reserved.is_empty() and (s.claim.is_empty() or s.claim.units != s.reserved.size()): return false
	if s.has("task") and s.carrier:
		if s.task.owner != s.carrier or s.custody.holder != s.carrier or s.custody.logs != s.cargo: return false
		if not s.reserved.is_empty() or not s.claim.is_empty(): return false
	return true

func _receipts(run: Run) -> void:
	var history := run.history()
	var parent := 0
	var prior := {}
	var deliveries := []
	var delivered := []
	var harvested := []
	var types := []
	for i: int in history.events.size():
		var e: Dictionary = history.events[i]
		var b: Dictionary = e.state_deltas.before
		var a: Dictionary = e.state_deltas.after
		types.append(e.event_type.trim_prefix("timber."))
		_check(e.event_id == i + 1 and e.parent_event_ids == ([parent] if parent else []), "causal chain %d" % i)
		_check((not i or b == prior) and a.cargo - b.cargo == e.facts.cargo_delta
			and a.cut_work - b.cut_work == e.facts.work_delta, "deltas %d" % i)
		_check(a.harvested == a.loose + a.cargo + a.delivered and a.reserved <= a.loose
			and a.cargo <= 2 and a.installed == 0 and a.losses == 0 and a.values().min() >= 0, "balance %d" % i)
		if e.event_type == "timber.denied":
			_check(b == a and e.facts.cause == "already_claimed" and e.actors == [202]
				and e.facts.owner == 201 and e.facts.claim.id == parent, "second worker refused")
		else:
			parent = e.event_id
		if e.event_type == "timber.harvest":
			_check(a.harvested - b.harvested == 3 and a.cut_work - b.cut_work == 1, "three from a completed cut")
			harvested.append_array(e.facts.logs)
		if e.event_type == "timber.deliver":
			_check(a.delivered - b.delivered == b.cargo and a.cargo == 0
				and history.events[i - 1].event_type == "timber.arrive", "unload after arrival")
			deliveries.append(e.tick)
			delivered.append_array(e.facts.logs)
		if e.event_type == "timber.claim":
			var offer: Dictionary = e.facts.offer
			_check(offer.revision == e.tick - 1 and offer.expiry > e.tick and offer.remaining >= offer.units
				and offer.site == 501 and offer.source == e.facts.source, "current task offer")
			for d: Dictionary in e.facts.decisions:
				_check(d.tick == e.tick and d.considered == [offer.task_id] and d.selected == offer.task_id
					and d.worker in offer.eligible and not d.reason.is_empty(), "ordered selection")
		prior = a
	_check(harvested == LOGS and delivered == LOGS and deliveries == [33, 80, 113, 133], "four exact transfers")
	_check(types.slice(10, 26) == ["shortage", "claim", "arrive", "work", "work", "harvest",
		"claim", "denied", "interruption", "expiry", "handoff", "claim", "arrive", "pickup",
		"arrive", "deliver"], "independent shortage, contention, handoff and transfer events")
	_check(types.slice(26) == ["claim", "arrive", "pickup", "interruption", "resume", "arrive",
		"deliver", "claim", "denied", "arrive", "pickup", "arrive", "deliver"], "blocked load and final contest")
	print("B2 deliveries=", deliveries, " pieces=", delivered, " control=303 standing")

func _play(scenario: String, reverse_bids := false) -> Run:
	seed(SEED)
	var run := Run.new()
	var completed := []
	for i: int in 200:
		var s := run.view()
		var cmd := Crew.order(s, scenario)
		if cmd.is_empty(): break
		if reverse_bids and cmd.has("bids"): cmd.bids.reverse()
		var result := run.step(cmd)
		_check(result.ok and not result.replay and run.view().tick == i + 1, "accepted tick %d" % i)
		if not result.ok: break
		_check(_conserved(run.view()), "ownership and conservation %d" % i)
		if cmd.kind in ["work", "pickup", "deliver"]:
			completed.append([cmd, result.receipt])
		var retry := run.step(cmd)
		_check(retry.ok and retry.replay and retry.receipt == result.receipt
			and run.view().tick == i + 1, "same receipt on retry %d" % i)
	var end := run.view()
	_check(end.phase == "supplied" and end.delivered == LOGS and end.work == 6 and end.task.owner == 0
		and end.offer.is_empty() and end.loose.is_empty() and end.cargo.is_empty() and end.reserved.is_empty(), "full site")
	var digest := run.fingerprint()
	for pair: Array in completed:
		for attempt: int in 2:
			var retry := run.step(pair[0])
			_check(retry.ok and retry.replay and retry.receipt == pair[1], "late completion retry")
	var repeated: Dictionary = completed.back()[0].duplicate(true)
	repeated.revision = end.tick
	repeated.ticket = 0
	_check(run.step(repeated).get("reason") == "site_full", "no further stock accepted at full site")
	_check(run.fingerprint() == digest, "late retries changed nothing")
	print("B2 case=", scenario, " reverse=", reverse_bids, " seed=", SEED, " ticks=", end.tick,
		" receipts=", run.history().events.size(), " sha256=", digest)
	return run

func _at(tick: int, scenario := "shift") -> Run:
	var run := Run.new()
	for i: int in tick:
		if not run.step(Crew.order(run.view(), scenario)).ok:
			_check(false, "setup failed at %d" % i)
			break
	return run

func _reject(run: Run, changes: Dictionary, reason: String) -> void:
	var before := run.fingerprint()
	var cmd := Crew.order(run.view())
	cmd.merge(changes, true)
	var result := run.step(cmd)
	_check(not result.ok and result.get("reason") == reason and run.fingerprint() == before,
		"atomic refusal %s with %s got %s" % [reason, changes, result])

func _act(run: Run, kind: String) -> void:
	var s := run.view()
	var cmd := Crew.order(s, "quiet")
	cmd.kind = kind
	cmd.pos = s.workers[cmd.worker].pos
	var result := run.step(cmd)
	_check(result.ok and _conserved(run.view()), "%s at tick %d" % [kind, s.tick])

func _contention() -> void:
	var shortage := _at(34)
	_check(shortage.view().receipt.facts.shortfall == 3 and shortage.view().loose == ["301-3"]
		and shortage.view().offer.source == 302 and shortage.view().offer.eligible == [201], "shortage opens second source")
	_reject(shortage, {"bids": [202]}, "not_eligible")
	_reject(shortage, {"source": 303}, "wrong_task")
	_reject(shortage, {"kind": "pickup", "bids": []}, "not_owner")
	var run := _at(44)
	var offer: Dictionary = run.view().offer
	_check(offer.task_id == 604 and offer.remaining == 1 and offer.units == 1 and offer.eligible == [201, 202]
		and offer.quotes[0].arrival == 49 and offer.quotes[1].arrival == 55, "two estimates for a single log")
	_reject(run, {"bids": [201, 201]}, "invalid_bids")
	_reject(run, {"bids": [201, 203]}, "not_eligible")
	_reject(run, {"bids": []}, "invalid_bids")
	_reject(run, {"worker": true}, "invalid_command")
	_reject(run, {"site": 502}, "wrong_plot")
	_reject(run, {"task_id": 605}, "wrong_task")
	_reject(run, {"revision": 43}, "stale_revision")
	var bids := Crew.order(run.view())
	var result := run.step(bids)
	bids.bids.reverse()
	_check(result.ok and run.step(bids).replay and run.history().events.size() == 18
		and run.view().reserved == ["301-3"] and run.view().task.owner == 201, "one winner, order-independent retry")
	_reject(run, {"kind": "claim", "bids": [202], "worker": 0, "pos": Vector2i.ZERO}, "already_claimed")
	_reject(run, {"worker": 202}, "not_owner")
	_reject(run, {"kind": "pickup"}, "not_at_source")
	_reject(run, {"kind": "move", "pos": Vector2i(860, 105)}, "wrong_waypoint")
	_reject(run, {"kind": "work"}, "stump")
	_reject(run, {"ticket": 12}, "stale_ticket")
	var missed := _at(52)
	_check(missed.view().claim.expiry == 53 and missed.view().reserved == ["301-3"], "last tick with valid claim")
	_act(missed, "wait")
	var released := missed.view()
	_check(released.phase == "reassign" and released.task.owner == 0 and released.reserved.is_empty()
		and released.loose == run.view().loose and released.receipt.event_type == "timber.expiry", "uncollected claim expires")
	_reject(missed, {"worker": 201}, "no_handoff")
	_reject(missed, {"ticket": 17}, "stale_ticket")
	_check(missed.step(Crew.order(released)).ok and missed.view().offer.eligible == [202]
		and missed.view().task.owner == 202 and missed.view().reserved.is_empty(), "handoff precedes new reservation")
	_reject(missed, {"bids": [201]}, "not_eligible")
	_check(missed.step(Crew.order(missed.view())).ok and missed.view().claim.id == 22, "replacement claim")
	_reject(missed, {"ticket": 17}, "stale_ticket")

func _boundaries() -> void:
	_check(Route.leg(Vector2i.ZERO, Vector2i(36, 48), false).ticks == 1
		and Route.leg(Vector2i.ZERO, Vector2i(37, 48), false).ticks == 2
		and Route.leg(Vector2i.ZERO, Vector2i(36, 48), true).ticks == 2, "distance ceiling and loaded pace")
	var at_limit := _at(49, "quiet")
	for i: int in 3: _act(at_limit, "wait")
	_act(at_limit, "pickup")
	_check(at_limit.view().tick == 53 and at_limit.view().phase == "reassign"
		and at_limit.view().cargo.is_empty() and at_limit.view().receipt.event_type == "timber.expiry", "pickup on expiry denied")
	var on_time := _at(49, "quiet")
	for i: int in 2: _act(on_time, "wait")
	_act(on_time, "pickup")
	_check(on_time.view().tick == 52 and on_time.view().cargo == ["301-3"], "pickup just before expiry")
	_act(on_time, "wait")
	_check(on_time.view().tick == 53 and on_time.view().cargo == ["301-3"]
		and on_time.view().custody.holder == 201, "old claim timeout after collection")
	var delayed := _at(45, "quiet")
	for i: int in 4: _act(delayed, "wait")
	for i: int in 4: delayed.step(Crew.order(delayed.view(), "quiet"))
	_check(delayed.view().phase == "reassign" and delayed.view().receipt.event_type == "timber.expiry"
		and delayed.view().loose.size() == 4, "late arrival cannot transfer")
	var cut := _at(42)
	for i: int in 5: _act(cut, "wait")
	_check(cut.view().phase == "offered" and cut.view().work == 4 and cut.view().trees[302].standing
		and cut.view().offer.quotes[0].service_ticks == 2 and cut.view().loose == ["301-3"], "expired felling preserves prior work only")
	for i: int in 4: cut.step(Crew.order(cut.view()))
	_check(cut.view().work == 6 and cut.view().loose == LOGS.slice(2) and _conserved(cut.view()), "remaining strokes once")
	var pre := _at(49, "quiet")
	_act(pre, "blocked_path")
	_check(pre.view().phase == "reassign" and pre.view().receipt.facts.released
		and pre.view().reserved.is_empty() and pre.view().loose == LOGS.slice(2), "blocked before pickup")
	var meal := _at(46, "meal")
	_check(meal.view().phase == "reassign" and meal.view().receipt.facts.cause == "meal"
		and meal.view().reserved.is_empty() and meal.view().loose.size() == 4, "meal releases uncollected load")
	print("B2 pickup tick 52 accepted, tick 53 expired. Delayed arrival, blocked approach and meal released stock.")

func _custody() -> void:
	var run := _at(95)
	var s := run.view()
	_check(s.trip.progress == 2 and s.trip.ticks == 14 and s.cargo == PAIR and s.carrier == 202
		and s.custody.claim.expiry == 96 and s.custody.permit == 29, "moving under a completed collection claim")
	_reject(run, {"worker": 201}, "not_owner")
	_reject(run, {"ticket": 27}, "stale_ticket")
	_reject(run, {"kind": "deliver", "pos": s.workers[202].pos}, "not_at_plot")
	_reject(run, {"kind": "pickup", "pos": s.workers[202].pos}, "not_at_source")
	_reject(run, {"kind": "handoff", "worker": 201}, "no_handoff")
	for reason: String in ["blocked_path", "meal"]:
		_act(run, reason)
		var paused := run.view()
		_check(paused.custody.permit == 0 and paused.custody.holder == 202
			and paused.receipt.facts.cause == reason and not paused.receipt.facts.released, "lost permission without loss of cargo")
		_reject(run, {"kind": "resume", "worker": 201}, "not_owner")
		_reject(run, {"kind": "move"}, "no_trip")
		_reject(run, {"kind": "deliver"}, "not_at_plot")
		_reject(run, {"kind": "handoff", "worker": 201}, "no_handoff")
		for i: int in 12: _act(run, "wait")
		_check(run.view().trip == s.trip and run.view().workers == s.workers and run.view().cargo == PAIR
			and run.view().delivered == s.delivered and run.view().loose == s.loose, "held through delay")
		_act(run, "resume")
		_check(run.view().custody.permit != s.custody.permit and run.view().custody.pickup == 29
			and run.view().task.owner == 202, "same holder, fresh permission")
		_reject(run, {"ticket": 29}, "stale_ticket")
	for i: int in 12: run.step(Crew.order(run.view()))
	_check(run.view().phase == "unload" and run.view().cargo == PAIR, "delayed arrival with intact load")
	_reject(run, {"site": 502}, "wrong_plot")
	_reject(run, {"worker": 201}, "not_owner")
	var cmd := Crew.order(run.view())
	_check(run.step(cmd).ok and run.view().delivered == LOGS.slice(0, 5), "valid delayed unload")
	_reject(run, {"kind": "deliver", "bids": [], "worker": 202, "pos": cmd.pos, "ticket": cmd.ticket}, "stale_ticket")
	_check(run.step(cmd).replay and run.view().delivered == LOGS.slice(0, 5), "delivery cannot recur")
	print("B2 interrupted twice with ", PAIR, " retained by 202 through 24 wait ticks. Stale permits refused.")

func _restart(control: Run) -> void:
	var run := _at(95)
	var digest := run.fingerprint()
	var packet := run.snapshot()
	var copy := run.view()
	copy.custody.logs.clear()
	copy.workers[202].pos = Vector2i.ZERO
	copy.receipt.facts.logs.clear()
	var history := run.history()
	history.events.clear()
	_check(run.fingerprint() == digest, "no live references in scene or history")
	var corrupt := packet.duplicate()
	corrupt[-1] ^= 1
	var target := _at(44)
	var original := target.fingerprint()
	_check(not target.restore(packet, original) and not target.restore(corrupt, digest)
		and not target.restore(packet.slice(0, 10), digest) and target.fingerprint() == original, "bad inputs fail atomically")
	var data: Dictionary = bytes_to_var(Storage.unpack(packet))
	data.state.cargo.append("301-1")
	var invalid := var_to_bytes(data)
	_check(not target.restore(Storage.pack(invalid), Storage.digest(invalid).hex_encode())
		and target.fingerprint() == original, "inconsistent stock rejected")
	_act(run, "meal")
	_check(target.restore(packet, digest) and target.fingerprint() == digest and target.view().phase == "to_plot",
		"packet detached from modified original")
	var pickup := Crew.order(_at(92).view())
	var retry := target.step(pickup)
	_check(retry.ok and retry.replay and retry.receipt == 29 and target.fingerprint() == digest, "pre-snapshot pickup retry")
	var reference := _at(95)
	for tick: int in range(96, 134):
		var cmd := Crew.order(reference.view())
		_check(cmd == Crew.order(target.view()) and reference.step(cmd) == target.step(cmd)
			and target.fingerprint() == reference.fingerprint(), "identical continuation %d" % tick)
	_check(target.fingerprint() == control.fingerprint(), "same final history, poses, clock and retries")
	for tick: int in [34, 42, 45, 52, 53, 54, 65, 66, 98, 102, 112, 113, 133]:
		var before := _at(tick)
		var restored := Run.new()
		_check(restored.restore(before.snapshot(), before.fingerprint())
			and restored.fingerprint() == before.fingerprint(), "detached boundary %d" % tick)
		for i: int in range(tick, 133):
			if not restored.step(Crew.order(restored.view())).ok: break
		_check(restored.fingerprint() == control.fingerprint(), "same finish from tick %d" % tick)
	print("B2 detached tick 95 sha256=", digest, " matched ticks 96..133 and 13 additional restart points.")

func _press(scene: Node3D, code: Key) -> void:
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = code
	scene._unhandled_key_input(key)

func _playback(control: Run) -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	scene.set_process(false)
	var art: Node3D = scene.get_node("Clearing")
	for n: int in 900:
		if scene._view.tick == 98: break
		scene._process(0.125)
	_check(scene._view.phase == "blocked" and scene._view.cargo == PAIR
		and not art.trees[302].crown.visible and art.trees[302].stump.visible, "second stump and stopped load")
	var pose: Vector3 = art.people[202].root.position
	for id: String in PAIR:
		_check(art.logs[id].visible and art.logs[id].position.distance_to(pose) < 1.7, "held mesh " + id)
	_press(scene, KEY_SPACE)
	scene._process(5.0)
	_check(scene._view.tick == 98 and scene._run.fingerprint() == _at(98).fingerprint(), "pause retains cargo")
	_press(scene, KEY_SPACE)
	for i: int in 150: scene._process(0.25)
	for id: String in LOGS:
		_check(art.logs[id].visible and art.logs[id].position.distance_to(art.plot) < 1.1, "delivered mesh " + id)
	_check(scene._run.fingerprint() == control.fingerprint(), "presented the headless run")
	_press(scene, KEY_R)
	_check(scene._view.tick == 0 and art.trees[302].crown.visible and not art.logs["302-1"].visible, "replay reset")
	for i: int in 95: scene._process(1.0)
	_check(scene._run.fingerprint() == control.fingerprint(), "frame schedule independent")
	scene._chapter = PackedStringArray(["--b2"])
	_press(scene, KEY_R)
	_check(scene._run.fingerprint() == _at(34).fingerprint(), "chapter start includes every B1 receipt")
	for i: int in 70: scene._process(1.0)
	_check(scene._run.fingerprint() == control.fingerprint(), "same result from chapter start")
	scene._chapter = PackedStringArray(["--b1"])
	_press(scene, KEY_R)
	for i: int in 40: scene._process(1.0)
	_check(scene._run.fingerprint() == _at(33).fingerprint(), "standalone first delivery holds")
	scene.free()

func _test() -> void:
	_check(OS.is_debug_build() and FileAccess.get_sha256(Run.FIXTURE) ==
		"f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff", "assertions and pinned fixture")
	var control := _play("shift")
	_receipts(control)
	_check(control.fingerprint() == _play("shift", true).fingerprint(), "same seed and ordered bids")
	_check(_play("meal").view().tick == 121 and _play("quiet").view().tick == 122, "control timings")
	_contention()
	_boundaries()
	_custody()
	_restart(control)
	_playback(control)
	print("B2 checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
