extends SceneTree
## Run against the public command boundary. The same file can be run externally
## against B4 to reproduce both failures without changing the pinned game.
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
const HOME = Run.Plans.HOME
const SHED = Run.Plans.SHED
const PIECES := ["301-1", "301-2", "301-3", "302-1", "302-2", "302-3"]
const LIMIT := 300
var source: Run.Source
var checks := 0
var failures := 0

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)
	return ok

func _custody(s: Dictionary) -> void:
	# A claim is a right over stock still present in exactly one source.
	var physical: Array = s.incoming + s.yard + s.cargo + s.stored + s.lost
	for p: Dictionary in s.projects.values():
		physical.append_array(p.stock)
		physical.append_array(p.used)
		if p.cancelled:
			_check(p.used.is_empty() and not Crew.Tasks.capacity(p), "withdrawal is permanent")
			var clearing: bool = s.job.get("site") == p.site and s.job.kind == "salvage"
			_check(s.cards[p.site].reserved == clearing, "release after final salvage")
	physical.sort()
	_check(physical == PIECES and s.cargo.size() <= 2, "piece identities at tick %d" % s.tick)
	var stock: Array = s.yard.duplicate()
	if s.job.get("kind") == "salvage": stock = s.projects[s.job.site].stock.duplicate()
	if s.job.get("kind") == "withdraw": stock = s.stored.duplicate()
	for piece: String in s.job.get("held", []):
		_check(piece in stock, "unique claim backed by physical stock")
		stock.erase(piece)

func _replay(run: Run, cmd: Dictionary) -> void:
	var digest := run.fingerprint()
	var replay := run.step(cmd)
	_check(replay.ok and replay.replay and replay.receipt == cmd.revision + 1
		and run.fingerprint() == digest, "idempotent retry at revision %d" % cmd.revision)

func _reject(run: Run, cmd: Dictionary, reason: String) -> void:
	var digest := run.fingerprint()
	var result := run.step(cmd)
	_check(not result.ok and result.reason == reason and run.fingerprint() == digest,
		"expected %s for %s, got %s" % [reason, cmd, result])

func _commit(run: Run, cmd: Dictionary) -> bool:
	var result := run.step(cmd)
	if not result.ok:
		print("REFUSED ", cmd, " reason=", result.reason)
		return false
	var s := run.view()
	_check(not result.replay and result.receipt == s.tick and s.tick == cmd.revision + 1
		and s.receipt.event_id == s.tick and s.receipt.event_type == "building." + cmd.kind
		and s.receipt.facts.site == cmd.site, "one receipt per command")
	_custody(s)
	return true

func _restore(run: Run, example: String) -> Run:
	var copy := Crew.start(source, example)
	_check(copy.restore(run.snapshot(), run.fingerprint()) and copy.fingerprint() == run.fingerprint(),
		"detached restore at %d" % run.view().tick)
	return copy

func _advance(run: Run, example: String, n: int) -> void:
	for i: int in n:
		var cmd := Crew.order(run.view(), example)
		if not _check(not cmd.is_empty() and _commit(run, cmd), "reach scripted boundary"): return

func _follow(run: Run, example: String) -> bool:
	for i: int in LIMIT + 1:
		var s := run.view()
		var cmd := Crew.order(s, example)
		if cmd.is_empty():
			var settled: bool = s.job.is_empty() and s.cargo.is_empty() and s.incoming.is_empty() and Crew.Tasks.choice(s) == 0
			_check(settled or (s.paused and not s.job.is_empty()), "terminal or explicit pause")
			_check(Crew.order(run.view(), example).is_empty(), "stable empty next command")
			var events: Array = run.history().events
			_check(events.size() == s.tick, "one event per tick")
			for j: int in events.size():
				_check(events[j].event_id == j + 1 and events[j].tick == j + 1, "unique ordered receipts")
			return true
		if i == LIMIT: return _check(false, "exceeded 300 orders")
		if not _commit(run, cmd):
			# A second request diagnoses the original fixed point, never a recovery.
			_check(run.view() == s, "policy refusal changed state")
			var digest := run.fingerprint()
			var retry := Crew.order(run.view(), example)
			var repeated: bool = retry == cmd and not run.step(retry).ok and run.fingerprint() == digest
			return _check(false, "policy repeated unchanged=%s digest=%s" % [repeated, digest])
	return false

func _same(live: Run, restored: Run) -> void:
	_check(live.fingerprint() == restored.fingerprint() and live.view() == restored.view()
		and live.history() == restored.history(), "identical final state and history")

func _guards(run: Run, cmd: Dictionary) -> void:
	for offset: int in [-1, 1]:
		var bad := cmd.duplicate()
		bad.revision += offset
		_reject(run, bad, "stale_revision")
	var wrong := cmd.duplicate()
	wrong.worker = 201
	_reject(run, wrong, "wrong_worker")
	_reject(run, Run.command(run.view(), "cancel", 999), "unknown_site")

func _closed(run: Run, site: int) -> void:
	var s := run.view()
	var p: Dictionary = s.projects[site]
	_check(p.cancelled and p.labor == 0 and p.used.is_empty() and p.stock.is_empty()
		and not s.cards[site].reserved and not Crew.Tasks.capacity(p), "closed without use")
	_reject(run, Run.command(s, "reserve", site), "existing_site")
	_reject(run, Run.command(s, "propose", site), "existing_proposal")
	_reject(run, Run.command(s, "claim", site), "cancelled")

func _withdraw(example: String, site: int, reserved: bool) -> int:
	var run := Crew.start(source, example)
	_advance(run, example, (1 if site == HOME else 3) + int(reserved))
	var s := run.view()
	_check(s.projects[site].index == (0 if reserved else -1), "expected reservation boundary")
	var cmd := Run.command(s, "cancel", site)
	_guards(run, cmd)
	_check(_commit(run, cmd), "withdraw")
	var restored := _restore(run, example)
	var other := SHED if site == HOME else HOME
	var passed := 0
	for branch: Run in [run, restored]:
		_replay(branch, cmd)
		_closed(branch, site)
		var start := branch.view()
		if example == "six" and site == SHED and not reserved:
			_check(start.yard == PIECES and Crew.Tasks.choice(start) == HOME, "fully funded home")
			print("FUNDED tick=", start.tick, " choice=501 yard=", start.yard.size(),
				" next=", Crew.order(start, example))
		var stopped := _follow(branch, example)
		var end := branch.view()
		var done: bool = end.projects.has(other) and Crew.Tasks.complete(end.projects[other])
		var service: bool = end.balance.shelter == 1 if other == HOME else end.balance.storage == 3 and end.stored.size() == 3
		var ok: bool = stopped and not end.paused and done and service and Crew.order(end, example).is_empty()
		if _check(ok, "other project completes"): passed += 1
		_closed(branch, site)
		_replay(branch, cmd)
		if example == "late" and stopped:
			var unloads := 0
			for event: Dictionary in branch.history().events:
				if event.event_type != "building.unload": continue
				unloads += 1
				_check(event.facts.site == HOME and event.actors == [201] and event.facts.logs == ["302-3"]
					and event.state_deltas.after.yard == event.state_deltas.before.yard + 1,
					"delayed load enters common yard once")
			_check(unloads == 1, "one final unload")
			_reject(branch, Run.command(end, "unload", HOME), "no_delivery")
		print("MATRIX ", example, " site=", site, " reserved=", reserved,
			" path=", "live" if branch == run else "restored", " other_complete=", done,
			" used=", end.projects[site].used.size(), " tick=", end.tick, " next=", Crew.order(end, example),
			" digest=", branch.fingerprint())
	_same(run, restored)
	return passed

func _both(example: String, reserved: bool) -> void:
	var run := Crew.start(source, example)
	for site: int in [HOME, SHED]:
		_check(_commit(run, Run.command(run.view(), "propose", site)), "propose")
		if reserved: _check(_commit(run, Run.command(run.view(), "reserve", site)), "reserve")
		_check(_commit(run, Run.command(run.view(), "cancel", site)), "withdraw both")
	var restored := _restore(run, example)
	for branch: Run in [run, restored]:
		_follow(branch, example)
		var s := branch.view()
		_check(s.yard == PIECES and s.labor == 0 and s.incoming.is_empty()
			and s.land.plots.is_empty() and s.land.paths.is_empty(), "both closed, all logs free")
		for site: int in [HOME, SHED]: _closed(branch, site)
	_same(run, restored)
	print("BOTH ", example, " reserved=", reserved, " yard=", run.view().yard.size(),
		" next=", Crew.order(run.view(), example))

func _sweep() -> void:
	# Include the initial state, paused state and terminal states of all five runs.
	var attempts := 0
	var refused := 0
	var accepted := 0
	var scripted := 0
	var finished := 0
	var pauses := 0
	for example: String in Crew.SCENARIOS:
		var run := Crew.start(source, example)
		var by_site := {HOME: [], SHED: []}
		for i: int in LIMIT:
			var s := run.view()
			var normal := Crew.order(s, example)
			for site: int in [HOME, SHED]:
				attempts += 1
				var branch := _restore(run, example)
				var cmd := Run.command(s, "cancel", site)
				var result := branch.step(cmd)
				if not result.ok:
					refused += 1
					_check(branch.fingerprint() == run.fingerprint(), "refusal preserves custody")
					if s.job.get("kind") == "build" and s.job.site == site and not s.cargo.is_empty():
						_check(result.reason == "finish_carry", "cannot drop a carried load")
					continue
				by_site[site].append(i)
				_check(not result.replay and result.receipt == i + 1, "one cancellation")
				_custody(branch.view())
				_replay(branch, cmd)
				_reject(branch, Run.command(branch.view(), "reserve", site), "existing_site")
				var copy := _restore(branch, example)
				var settled := _follow(branch, example)
				_follow(copy, example)
				_same(branch, copy)
				_replay(copy, cmd)
				var end := branch.view()
				_check(end.projects[site].cancelled and not end.cards[site].reserved
					and end.projects[site].stock.is_empty(), "release after withdrawal")
				if cmd == normal:
					_check(example == "cancel" and i == 11 and site == HOME and settled, "original scripted cancellation")
					scripted += 1
				else:
					accepted += 1
					if settled:
						finished += 1
						if end.paused: pauses += 1
				print("BOUNDARY ", example, " tick=", i, " site=", site, " original=", cmd == normal,
					" end=", end.tick, " stopped=", settled, " paused=", end.paused, " digest=", branch.fingerprint())
			if normal.is_empty(): break
			if not _check(_commit(run, normal), "follow reference history"): break
		print("ACCEPTED ", example, " ", by_site)
	_check(attempts == 338 and refused == 269 and accepted == 68 and scripted == 1, "all boundaries")
	_check(finished == 68, "all injected branches stop")
	print("SWEEP attempts=", attempts, " refused=", refused, " scripted=", scripted,
		" injected=", accepted, " stopped=", finished, " paused=", pauses)

func _withdrawals() -> void:
	var passed := 0
	for example: String in ["six", "late"]:
		for reserved: bool in [false, true]:
			for site: int in [HOME, SHED]:
				passed += _withdraw(example, site, reserved)
			_both(example, reserved)
	print("B-CANCEL-01 matrix=", passed, "/16")
	_check(passed == 16, "all withdrawal controls")
	_sweep()

func _scripted_carry() -> void:
	# Divert from the script at the frame. This is not an accepted cancel branch.
	var run := Crew.start(source, "cancel")
	_advance(run, "cancel", 11)
	_check(Crew.order(run.view(), "cancel") == Run.command(run.view(), "cancel", HOME),
		"script originally calls for teardown")
	_check(_commit(run, Run.command(run.view(), "move", HOME)), "legal move at revision 11")
	_advance(run, "cancel", 5)
	var restored := _restore(run, "cancel")
	for branch: Run in [run, restored]:
		var s := branch.view()
		_check(s.tick == 17 and s.cargo == ["301-3", "302-1"], "arrival with second load")
		_reject(branch, Run.command(s, "deliver", SHED), "wrong_job")
		_reject(branch, Run.command(s, "cancel", HOME), "finish_carry")
		var next := Crew.order(s, "cancel")
		print("B-SCRIPT-01 tick=", s.tick, " cargo=", s.cargo, " explicit=finish_carry next=", next)
		var stopped := _follow(branch, "cancel")
		var end := branch.view()
		var events: Array = branch.history().events
		var delivered: bool = events.size() >= 18 and events[17].event_type == "building.deliver" and events[17].facts.logs == s.cargo
		_check(next == Run.command(s, "deliver", HOME) and delivered, "receipt 18 delivers both pieces")
		_check(stopped and end.balance.shelter == 1 and end.projects[HOME].used == PIECES
			and end.labor == 4 and not end.projects[HOME].cancelled, "diverted worker finishes the home")
		print("B-SCRIPT-01 delivered=", delivered, " stopped=", stopped, " tick=", end.tick,
			" shelter=", end.balance.shelter, " digest=", branch.fingerprint())
	_same(run, restored)

func _initialize() -> void:
	_check(OS.is_debug_build() and Engine.get_version_info().string == "4.7.2-stable (official)",
		"Godot 4.7.2 with assertions")
	seed(104)
	source = Run.Source.new()
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or "withdrawal" in args: _withdrawals()
	if args.is_empty() or "script" in args: _scripted_carry()
	_check(args.is_empty() or "withdrawal" in args or "script" in args, "known test group")
	print("B4a checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
