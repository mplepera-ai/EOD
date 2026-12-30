extends SceneTree
## Exercise the production-shaped ledger and the same public boundary the demo uses.
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
const Land = Run.Land
const HOME = Run.Plans.HOME
const SHED = Run.Plans.SHED
var source: Run.Source
var checks := 0
var failures := 0

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_test")

func _deny(run: Run, cmd: Dictionary, reason: String) -> void:
	var before := run.fingerprint()
	var result := run.step(cmd)
	_check(not result.ok and result.reason == reason and before == run.fingerprint(),
		"reject %s, expected %s, got %s" % [cmd, reason, result])

func _act(run: Run, kind: String, site: int) -> void:
	var result := run.step(Run.command(run.view(), kind, site))
	_check(result.ok and not result.replay, "%s at %s failed %s" % [kind, site, result])

func _physical(s: Dictionary) -> bool:
	var ids: Array = s.incoming + s.cargo + s.yard + s.stored + s.lost
	var work := 0
	for p: Dictionary in s.projects.values():
		work += p.labor
		ids.append_array(p.stock)
		ids.append_array(p.used)
	ids.sort()
	if ids != source.after.delivered or s.cargo.size() > 2 or s.labor != work: return false
	if s.job.is_empty(): return s.cargo.is_empty()
	var origin: Array = s.yard
	if s.job.kind == "salvage": origin = s.projects[s.job.site].stock
	if s.job.kind == "withdraw": origin = s.stored
	var seen := {}
	for id: String in s.job.held:
		if id not in origin or seen.has(id): return false
		seen[id] = true
	return true

func _play(run: Run, profile: String) -> void:
	for i: int in 90:
		var s := run.view()
		var cmd := Crew.order(s, profile)
		if cmd.is_empty(): return
		var result := run.step(cmd)
		_check(result.ok, "commit %s %s" % [cmd, result])
		if not result.ok: return
		var after := run.view()
		var event: Dictionary = after.receipt
		var f: Dictionary = event.facts
		var delta: Dictionary = event.state_deltas
		_check(_physical(after), "physical partition at %d" % after.tick)
		_check(event.event_id == s.tick + 1 and event.tick == after.tick and result.receipt == event.event_id
			and event.parent_event_ids == ([s.tick] if s.tick else []), "linked receipt")
		_check(delta.before == s.balance and delta.after == after.balance and f.site == cmd.site,
			"balances report committed values")
		_check(delta.after.labor - delta.before.labor == f.labor_delta
			and (f.labor_delta == 0 or (cmd.kind in ["work", "cancel"] and f.labor_delta == 1
			and event.actors == [202] and s.pos == s.plans[cmd.site].work)), "labor authorization")
		if cmd.kind == "work":
			_check(f.logs == s.projects[cmd.site].stock and after.projects[cmd.site].stock.is_empty()
				and f.logs.size() == s.cards[cmd.site].next_cost, "site stock debited once")
		if cmd.kind == "move":
			var limit := 60 if s.cargo.is_empty() else 45
			_check(after.pos.distance_squared_to(s.pos) <= limit * limit and after.pos != s.pos
				and after.cargo == s.cargo, "bounded step and cargo")
		for id: String in f.logs:
			_check(source.origins[id] in f.delivery_receipts, "trace delivery " + id)
		var replay := run.step(cmd)
		_check(replay.ok and replay.replay and replay.receipt == result.receipt and run.view() == after,
			"retry cannot spend anything")
		cmd.worker += 1
		_deny(run, cmd, "stale_revision")
	_check(false, "non-terminating dispatcher")

func _ground() -> void:
	var plans: Dictionary = Run.new(source).view().plans
	var land := Land.parcel()
	for site: int in [HOME, SHED]:
		var shape := Land.shape(plans[site])
		for cell: Vector2i in shape.plots + shape.paths:
			for field: String in ["service", "occupied", "plots", "paths"]:
				var blocked := land.duplicate(true)
				if field in ["plots", "paths"]: blocked[field][cell] = 900
				else: blocked[field].append(cell)
				var before := blocked.duplicate(true)
				_check(not Land.reserve(blocked, plans[site], site).is_empty() and blocked == before,
					"atomic refusal of %s at %s" % [field, cell])
		_check(Land.reserve(land, plans[site], site).is_empty(), "free site")
	_check(land.plots.size() == 74 and land.paths.size() == 3, "both parcels and doors")
	var twice := land.duplicate(true)
	_check(Land.reserve(land, plans[HOME], 900) == "site_overlap" and twice == land, "overlapping site")
	Land.release(land, HOME)
	_check(Land.survey(land, plans[SHED], SHED) == "" and land.plots.size() == 25, "release one footprint")
	var off: Dictionary = plans[SHED].duplicate(true)
	off.center.x += 1
	_check(Land.survey(land, off) == "inaccessible", "off grid")
	off.center.x = -500
	_check(not Land.survey(land, off).is_empty(), "out of bounds")
	print("B4 74 footprint cells + 3 entrance cells, 308 conflict checks")

func _adversarial() -> void:
	var unused := Run.new(source)
	for site: int in [HOME, SHED]:
		_act(unused, "propose", site)
		if site == SHED: _act(unused, "reserve", site)
		_act(unused, "cancel", site)
		_deny(unused, Run.command(unused.view(), "cancel", site), "wrong_job")
		_check(unused.view().land.plots.is_empty() and unused.view().balance.yard == 6
			and unused.view().labor == 0 and unused.view().lost.is_empty(), "cancel unused parcel")
	var run := Run.new(source)
	_deny(run, Run.command(run.view(), "reserve", HOME), "no_proposal")
	_deny(run, Run.command(run.view(), "propose", 503), "unknown_site")
	for id: int in [SHED, HOME]:
		_act(run, "propose", id)
		_deny(run, Run.command(run.view(), "propose", id), "existing_proposal")
		_act(run, "reserve", id)
		_deny(run, Run.command(run.view(), "reserve", id), "existing_site")
	_deny(run, Run.command(run.view(), "claim", SHED), "higher_priority")
	_deny(run, Run.command(run.view(), "store", SHED), "storage_closed")
	var cmd := Run.command(run.view(), "claim", HOME)
	cmd.worker = 201
	_deny(run, cmd, "wrong_worker")
	cmd.worker = true
	_deny(run, cmd, "invalid_command")
	_act(run, "claim", HOME)
	_deny(run, Run.command(run.view(), "claim", SHED), "crew_busy")
	_deny(run, Run.command(run.view(), "work", HOME), "expected_pickup")
	_act(run, "pickup", HOME)
	_deny(run, Run.command(run.view(), "pickup", HOME), "expected_move")
	_deny(run, Run.command(run.view(), "deliver", SHED), "wrong_job")
	_deny(run, Run.command(run.view(), "deliver", HOME), "expected_move")
	_deny(run, Run.command(run.view(), "cancel", HOME), "finish_carry")
	_act(run, "pause", HOME)
	_deny(run, Run.command(run.view(), "move", HOME), "paused")
	_act(run, "resume", HOME)
	for i: int in 3: _act(run, "move", HOME)
	_deny(run, Run.command(run.view(), "move", HOME), "expected_deliver")
	_act(run, "deliver", HOME)
	_act(run, "cancel", HOME)
	_check(run.view().receipt.facts.salvaged == ["301-1", "301-2"] and run.view().lost.is_empty(),
		"uncut deliveries survive cancellation")
	_play(run, "six")
	_check(run.view().stored.size() == 3 and run.view().land.plots.size() == 25, "clean and reuse all timber")

func _scenario(profile: String) -> void:
	var run := Crew.start(source, profile)
	_play(run, profile)
	var s := run.view()
	var b: Dictionary = s.balance
	var award: Dictionary = run.history().events[4].facts
	_check(award.site == (SHED if profile in ["late", "repair"] else HOME), "first project")
	_check(award.available == (5 if award.site == SHED else 6), "available at award")
	var digest := run.fingerprint()
	var second := Crew.start(source, profile)
	_play(second, profile)
	_check(digest == second.fingerprint() and run.history() == second.history(), "repeat " + profile)
	var copy := Crew.start(source, profile)
	_check(copy.restore(run.snapshot(), digest) and copy.view() == s, "detached restore")
	var damaged := run.snapshot()
	damaged[-1] ^= 1
	_check(not copy.restore(damaged, digest) and copy.fingerprint() == digest, "damaged packet")
	var stale: Dictionary = bytes_to_var(Run.Storage.unpack(run.snapshot()))
	stale.state.labor += 1
	var raw := var_to_bytes(stale)
	_check(not copy.restore(Run.Storage.pack(raw), Run.Storage.digest(raw).hex_encode())
		and copy.fingerprint() == digest, "inconsistent labor")
	var last: Dictionary = run.history().events.back()
	var retry := {"revision": last.tick - 1, "site": last.facts.site, "worker": 202,
		"kind": last.event_type.trim_prefix("building.")}
	_check(copy.step(retry).replay and copy.fingerprint() == digest, "retry after reload")
	for i: int in 10:
		var detached := run.view()
		detached.cards[HOME].used.clear()
		detached.plans[SHED].units = 99
		detached.stored.append("303-1")
		detached.land.plots.clear()
		run.history().events.clear()
	_check(digest == run.fingerprint(), "inspection has no authority")
	match profile:
		"six":
			_check(s.projects[HOME].used == source.after.delivered and b.labor == 4 and b.shelter == 1
				and b.storage == 0 and b.shortfall == 0 and s.cards[SHED].missing == 3, "cottage first")
			_deny(run, Run.command(s, "claim", HOME), "in_service")
			_deny(run, Run.command(s, "cancel", HOME), "wrong_job")
			_act(run, "damage", HOME)
			_deny(run, Run.command(run.view(), "claim", HOME), "shortage")
			_check(run.view().balance.shortfall == 1 and run.view().lost == ["302-3"], "no free repair")
		"late":
			_check(award.cause == "shortage" and award.missing == 1 and award.deferred == HOME,
				"decision before last delivery")
			_check(s.stored == ["302-1", "302-2", "302-3"] and b.storage == 3 and b.labor == 3
				and b.shortfall == 1 and s.cards[HOME].missing == 3, "full rack holds real logs")
			_deny(run, Run.command(s, "store", SHED), "no_transfer")
			_deny(run, Run.command(s, "cancel", SHED), "wrong_job")
			_act(run, "damage", SHED)
			_deny(run, Run.command(run.view(), "store", SHED), "storage_closed")
			_check(run.view().balance.storage == 0 and run.view().stored == s.stored, "contents survive damage")
			_play(run, "late")
			_check(run.view().balance.storage == 3 and run.view().stored.size() == 2
				and run.view().projects[SHED].repairs == 1, "retrieve from damaged store for repair")
		"partial":
			_check(s.paused and b.installed == 2 and b.held == 4 and b.yard == 4 and b.labor == 1
				and b.shelter == 0, "claimed stock stays in yard")
			_act(copy, "resume", HOME)
			_play(copy, profile)
			_check(copy.view().balance.shelter == 1 and copy.view().labor == 4, "resume partial work")
		"cancel":
			_check(s.lost == ["301-2"] and "301-1" in s.projects[SHED].used and b.stored == 2
				and b.labor == 5 and b.installed == 3 and s.land.plots.size() == 25
				and not s.cards[HOME].reserved and b.shelter == 0, "salvage, loss, clear site and reuse")
		"repair":
			_check(run.history().events[23].facts.cause == "maintenance", "repair has its own cause")
			_check(s.lost == ["301-3"] and s.projects[SHED].used == ["301-1", "301-2", "302-1"]
				and b.stored == 2 and b.labor == 4 and b.storage == 3 and b.shelter == 0, "repair once")
	print(profile, " tick=", s.tick, " installed=", b.installed, " stored=", b.stored,
		" yard=", b.yard, " lost=", b.lost, " labor=", b.labor, " shelter=", b.shelter,
		" storage=", b.storage, " sha256=", digest)

func _pad() -> void:
	var stone := Run.new(source, true, "present")
	var missing := Run.new(source, true, "missing")
	for run: Run in [stone, missing]:
		for site: int in [HOME, SHED]:
			_act(run, "propose", site)
			_act(run, "reserve", site)
	_deny(missing, Run.command(missing.view(), "claim", SHED), "missing_stone")
	_check(missing.view().balance.installed == 0 and missing.view().balance.labor == 0
		and missing.view().balance.stone == "missing", "no timber substitutes for a stone pad")
	_play(stone, "late")
	_check(stone.view().balance.stone == "installed" and stone.view().balance.installed == 3
		and stone.view().balance.storage == 3, "stone is separate from all six timber")
	var uses := 0
	for event: Dictionary in stone.history().events:
		if event.facts.has("fitting"):
			uses += 1
			_check(event.facts.fitting == "stone-1" and event.facts.stage == "posts"
				and event.state_deltas.before.stone == "on_site" and event.state_deltas.after.stone == "installed",
				"one stone installation")
	var copy := Run.new(source, true, "present")
	_check(uses == 1 and copy.restore(stone.snapshot(), stone.fingerprint()), "pad checkpoint")
	_check(not missing.restore(stone.snapshot(), stone.fingerprint()), "reject cross-fixture restore")
	var stopped := Run.new(source, true, "present")
	for i: int in 12:
		var result := stopped.step(Crew.order(stopped.view(), "late"))
		_check(result.ok, "reach the stone-supported posts")
	_act(stopped, "cancel", SHED)
	var after := stopped.view()
	_check(after.receipt.facts.recovered_fitting == "stone-1" and after.balance.stone == "on_site"
		and after.balance.lost == 1 and after.balance.staged == 1, "recover the stone separately")
	_play(stopped, "late")
	_check(stopped.view().balance.stone == "on_site" and not stopped.view().cards[SHED].reserved,
		"the recovered pad stays on the cleared parcel")
	print("Stone fixture only, installed once on shed posts, missing pad blocks the claim, teardown recovers it")

func _within(node: Node3D, center: Vector3, extent: Vector3) -> bool:
	if not node.is_visible_in_tree(): return true
	if node is MeshInstance3D:
		var box: AABB = node.global_transform * node.get_aabb()
		if box.position.x < center.x - extent.x or box.end.x > center.x + extent.x: return false
		if box.position.z < center.z - extent.z or box.end.z > center.z + extent.z: return false
	for child: Node in node.get_children():
		if child is Node3D and not _within(child, center, extent): return false
	return true

func _parcels(yard: Node) -> void:
	var art: RefCounted = yard.art
	for id: int in [HOME, SHED]:
		var pad: Node3D = art.sites[id]
		var building: Node3D = art.shed if id == SHED else art.clearing.cottage
		var plan: Dictionary = yard.state.plans[id]
		var size := Vector3(plan.radius.x + 0.5, 0, plan.radius.y + 0.5) * Land.CELL / 100.0
		_check(_within(pad, pad.position, size) and _within(building, pad.position, size),
			"visible geometry including roof fits the reserved parcel " + str(id))
		var card: Dictionary = yard.state.cards.get(id, {})
		_check(pad.visible == card.get("reserved", false), "pegs follow the parcel")
		var timber: Array = card.get("stock", []) + card.get("used", [])
		if id == SHED: timber.append_array(yard.state.stored)
		for log_id: String in timber:
			var body: Node3D = art.clearing.logs[log_id]
			_check(pad.visible and body.is_visible_in_tree() and _within(body, pad.position, size),
				"%s within plot %d at receipt %d" % [log_id, id, yard.state.tick])

func _playback() -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	scene._chapter = PackedStringArray(["--b4"])
	root.add_child(scene)
	var yard: Node = scene.get_node("Yard")
	yard.set_process(false)
	var art: RefCounted = yard.art
	var count := 0
	for profile: String in Crew.SCENARIOS:
		yard._reset(profile)
		yard._present()
		var expected := Crew.start(source, profile)
		for i: int in 90:
			var cmd := Crew.order(expected.view(), profile)
			if cmd.is_empty(): break
			var result := expected.step(cmd)
			yard._process(yard._duration() - yard.elapsed)
			_check(result.ok and yard.state == expected.view(), "playback agrees with simulation " + profile)
			var b: Dictionary = yard.state.balance
			var visible := 0
			for log: Node3D in art.clearing.logs.values(): visible += int(log.is_visible_in_tree())
			_check(visible == 6 - b.lost, "every remaining log has a mesh")
			_parcels(yard)
			count += 1
		yard._process(2.0)
		_parcels(yard)
		var before: String = yard.run.fingerprint()
		_check(art.shed.signboard.is_visible_in_tree() == (yard.state.balance.storage > 0), "shed in service")
		_check(art.clearing.cottage.occupied.is_visible_in_tree() == (yard.state.balance.shelter == 1), "home in service")
		yard._reset(profile)
		for i: int in 36: yard._process(1.0)
		_check(yard.run.fingerprint() == before, "same receipts with a different frame schedule")
	print("B4 playback commits=", count, " parcel pairs checked=", count + Crew.SCENARIOS.size(), " schedules=2")
	scene.free()

func _test() -> void:
	seed(104)
	source = Run.Source.new()
	_check(OS.is_debug_build() and source.after.trees[303].standing, "engine and control tree")
	_ground()
	_adversarial()
	for profile: String in Crew.SCENARIOS: _scenario(profile)
	_pad()
	_playback()
	print("B4 checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
