extends SceneTree
## Public-boundary tests. A project must earn every stage, including inspection.
const Crew = preload("res://prototypes/eod_build/temple_workers.gd")
const Run = Crew.Run
const F = Crew.Fixtures
const Site = F.Site
const Land = Run.Land
const H = Crew.HALL
const C = Crew.HOUSE
var checks := 0
var failures := 0

func _check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)
	return ok

func _reject(run: Run, cmd: Dictionary, why: String) -> void:
	var before := run.fingerprint()
	var result := run.step(cmd)
	_check(not result.ok and result.reason == why and before == run.fingerprint(),
		"expected %s for %s, got %s" % [why, cmd, result])

func _public_record() -> void:
	var s := Crew.start("hall").view()
	var record: Dictionary = s.record
	_check(s.support.backers == [11, 14, 6, 8, 10, 15] and s.support.objections == [7]
		and s.support.petitioners == [11, 14], "public participants and dissent")
	var d := record.duplicate(true)
	d.voices.append([91200, 840, 11, "back"])
	_check(F.support(d).reason == "no_request", "returning requesters required")
	d = record.duplicate(true)
	d.voices.append([91200, 840, 15, "withdraw"])
	d.voices.reverse()
	_check(F.support(d).reason == "insufficient_support", "latest position by tick and ID")
	d.voices.append([91201, 840, 11, "ask"])
	_check(F.support(d).backers.size() == 5, "repeat speaker counts once")
	d = record.duplicate(true)
	d.voices.append_array(F.DISSENT.slice(0, 2))
	_check(F.support(d).reason == "", "six to three meets threshold")
	d.voices.append(F.DISSENT.back())
	_check(F.support(d).reason == "insufficient_support", "six to four waits")
	d = record.duplicate(true)
	d.voices.append(d.voices.front())
	_check(F.support(d).reason == "duplicate_evidence", "duplicate declaration")
	d = record.duplicate(true)
	d.occasions[1][0][1] = 707
	_check(F.support(d).reason == "visits_too_close", "179 tick gap")
	d.occasions[1][0][1] = 708
	_check(F.support(d).reason == "", "180 tick gap")
	d.as_of = 1200
	_check(F.support(d).reason == "invalid_visits", "expired founding visit before acceptance")
	d = record.duplicate(true)
	d.anchor.object = 105
	d.anchor.built = 486
	_check(F.support(d).reason == "wrong_evidence", "cannot substitute Legacy cairn")
	for field in ["revision", "timber", "labor", "places", "x_cm"]:
		d = record.duplicate(true)
		d.quote[field] += 1
		_check(F.support(d).reason == "wrong_evidence", "new backing needed for " + field)

func _access() -> void:
	var s := Crew.start("hall").view()
	var plan: Dictionary = s.plans[H]
	_check(Site.layout_safe() and plan.center == Vector2i(-3400, 160), "R4 site")
	_check(plan.entrances.size() == 2 and plan.area.paths.size() == 27 * 4, "two exits and full aisle")
	_check(plan.area.plots.size() == 20 * 8, "roof with clear middle")
	for cell in plan.area.paths + plan.area.plots:
		var land: Dictionary = s.land.duplicate(true)
		land.occupied.append(cell)
		_check(Land.reserve(land, plan, H) != "" and not land.plots and not land.paths, "atomic conflict")
		var corner: Vector2i = Site.CENTER + cell * 40
		_check(corner.y >= -80 and corner.distance_squared_to(Site.CAIRN) > 400 * 400, "outside cairn")
		_check(Site.AISLE.has_point(corner) == (cell in plan.area.paths), "no aisle overlap")
	_check(Land.reserve(s.land, plan, H) == "" and Land.reserve(s.land, s.plans[C], C) == "", "separate parcels")
	for exit_cell in Site.EXITS:
		var altered: Dictionary = s.land.duplicate(true)
		altered.occupied.append(exit_cell)
		_check(Land.survey(altered, plan, H) == "lane_blocked", "exit checked after reservation")
	for cx in range(Site.DROP.x, Site.HOME.x + 1):
		_check(Site.route_safe(Vector2i(cx, -70)), "swept haul lane")
	for px in Site.POSTS:
		for pz in [-40, 360]:
			_check(not Site.AISLE.grow(15).has_point(Vector2i(px, pz)), "post outside aisle")
	_check(not Site.route_safe(Site.CAIRN) and not Site.route_safe(Site.CENTER), "no haul through public space")
	print("ACCESS parcel conflicts=", plan.area.paths.size()+plan.area.plots.size(), " exits=2 seats=6")

func _account(s: Dictionary, initial: Array) -> void:
	var physical: Array = s.yard + s.cargo + s.stored + s.lost + s.incoming
	for p: Dictionary in s.projects.values():
		physical.append_array(p.stock)
		physical.append_array(p.used)
		_check(p.stock.size() <= 4, "staging capacity")
		if p.index >= 0: _check(Land.survey(s.land, p.plan, p.site).is_empty(), "access retained")
	physical.sort()
	_check(physical == initial and s.cargo.size() <= 2 and s.lost.is_empty(), "single custody at %d" % s.tick)
	var free: Array = s.yard.duplicate()
	for log_id in s.job.get("held", []):
		_check(log_id in free, "claim backed by free stock")
		free.erase(log_id)
	_check(s.record.anchor == F.ANCHOR and s.power == 0 and s.devotion == 0, "anchor and economy unchanged")
	_check(s.balance.gathering == (6 if s.cards.get(H, {}).get("stage") == "open" else 0),
		"capacity only on inspection")
	_check(Site.route_safe(s.pos), "actor outside protected space")

func _follow(run: Run, ids: Array) -> void:
	for i in 140:
		var s := run.view()
		var cmd := Crew.order(run)
		if cmd.is_empty():
			_check(not Crew.order(run), "stable stop")
			return
		var result := run.step(cmd)
		if not _check(result.ok and not result.replay, str(cmd, result)): return
		var end := run.view()
		var e: Dictionary = end.receipt
		_check(result.receipt == s.tick + 1 and e.event_id == result.receipt and e.tick == e.event_id
			and e.parent_event_ids == ([s.tick] if s.tick else []), "one ordered receipt")
		_check(e.state_deltas.before == s.balance and e.state_deltas.after == end.balance, "receipt balances")
		if cmd.kind in ["move", "work", "claim", "pickup", "deliver", "reserve"]:
			_check(s.shift == cmd.site and e.facts.decision == s.decision and s.decision > 0, "voluntary commitment")
		if cmd.kind in ["pickup", "work", "deliver", "move"]:
			_check(e.actors == [6] and s.job.site == cmd.site, "live holder")
		if cmd.kind == "move":
			var limit := 60 if s.cargo.is_empty() else 45
			_check(s.pos.distance_squared_to(end.pos) <= limit * limit and end.pos != s.pos, "bounded movement")
		if cmd.kind == "pickup":
			_check(s.pos == s.rack and end.cargo.size() == 2 and not s.cargo, "two at pickup")
		if cmd.kind == "deliver":
			_check(s.pos == s.plans[cmd.site].work and e.facts.logs == s.cargo and not end.cargo, "unload on arrival")
		if cmd.kind == "work":
			var p: Dictionary = s.projects[cmd.site]
			var cost := 2 if p.labor < (6 if cmd.site == H else 3) else 0
			_check(e.facts.logs == p.stock.slice(0, cost) and e.facts.logs.size() == cost
				and s.pos == p.plan.work and end.labor == s.labor + 1, "paid stage")
		if cmd.kind != "move":
			var digest := run.fingerprint()
			for retry in 2:
				var replay := run.step(cmd)
				_check(replay.ok and replay.replay and replay.receipt == result.receipt
					and run.fingerprint() == digest, "idempotent " + cmd.kind)
		_account(end, ids)
	_check(false, "unterminated example")

func _at(profile: String, tick: int) -> Run:
	var run := Crew.start(profile)
	for i in tick:
		var cmd := Crew.order(run)
		if not _check(cmd and run.step(cmd).ok, "reach tick %d" % tick): break
	return run

func _guards() -> void:
	var run := Crew.start("hall")
	_reject(run, run.request("propose"), "review_required")
	run = _at("hall", 2)
	_reject(run, run.request("reserve"), "no_volunteer")
	_reject(run, run.request("claim"), "no_volunteer")
	_reject(run, run.request("propose"), "existing_proposal")
	_reject(run, run.request("propose", C), "no_need")
	_reject(run, run.request("decline"), "wrong_choice")
	_reject(run, run.request("claim", 65), "unknown_site")
	for rev in [1, 3]:
		var stale := run.request("volunteer")
		stale.revision = rev
		_reject(run, stale, "stale_revision")
	var wrong := run.request("volunteer")
	wrong.worker = 202
	_reject(run, wrong, "wrong_worker")
	run = _at("home", 2)
	_reject(run, run.request("volunteer"), "food")
	_check(run.step(run.request("meals")).ok, "public supply restored")
	_reject(run, run.request("volunteer"), "shelter")
	run = _at("hall", 6)
	_reject(run, run.request("pickup"), "expected_move")
	_reject(run, run.request("deliver"), "expected_move")
	_reject(run, run.request("work"), "expected_move")
	_reject(run, run.request("claim"), "crew_busy")
	var digest := run.fingerprint()
	var packet := run.snapshot()
	packet[packet.size()/2] ^= 1
	_check(not run.restore(packet, digest) and run.fingerprint() == digest, "reject corrupt packet")
	var other := Crew.start("home")
	_check(not other.restore(run.snapshot(), digest) and other.view().tick == 0, "wrong fixture")
	var v := run.view()
	v.record.voices.clear()
	v.land.paths.clear()
	v.cargo.clear()
	var h := run.history()
	h.events.clear()
	_check(run.fingerprint() == digest, "inspection cannot write")
	for profile in ["skeptical", "quiet", "divided"]:
		run = _at(profile, 1)
		_reject(run, run.request("propose"), "insufficient_support" if profile == "divided" else "no_request")
	for profile in ["shortage", "blocked", "declined"]:
		run = _at(profile, 2)
		_reject(run, run.request("volunteer"), {"shortage": "timber", "blocked": "access", "declined": "wrong_choice"}[profile])
	run = _at("withdrawn", 14)
	_reject(run, run.request("move"), "insufficient_support")
	run = _at("inspection", 80)
	_reject(run, run.request("work"), "inspector_declined")

func _example(profile: String) -> void:
	var run := Crew.start(profile)
	var ids: Array = run.view().yard
	_account(run.view(), ids)
	_follow(run, ids)
	var s := run.view()
	var events: Array = run.history().events
	_check(events.size() == s.tick and events.front().facts.opening_inventory == ids, "opening count")
	var b: Dictionary = s.balance
	match profile:
		"hall":
			_check(b.gathering == 6 and b.shelter == 0 and b.labor == 8 and b.installed == 12
				and b.yard == 0 and not s.job and not s.shift, "six gathering places only")
			_check(s.receipt.facts.exits_checked == 2 and events[-2].facts.stage == "secured"
				and events[-3].facts.stage == "boards", "two labor steps after last timber")
			_reject(run, run.request("work"), "no_volunteer")
			_reject(run, run.request("volunteer"), "already_offered")
		"home":
			_check(b.shelter == 1 and b.labor == 4 and b.installed == 6 and b.yard == 6
				and s.holds == ["timber", "labor"] and not s.cards[H].reserved, "house first")
			_check(events[1].facts.holds == ["food", "shelter"] and events[2].facts.holds == ["shelter"],
				"food before shelter")
			_reject(run, run.request("reserve"), "timber")
		"skeptical", "quiet", "divided":
			_check(not s.projects and not s.land.plots and not s.job and b.yard == 12 and b.labor == 0,
				"discussion only")
			_check(s.record.rain == (0 if profile == "quiet" else 191), "Rain does not authorize")
		"declined", "shortage", "blocked":
			_check(not s.land.plots and b.labor == 0 and b.yard == ids.size() and not s.shift, "no commitment")
		"withdrawn":
			_check(b.installed == 2 and b.yard == 10 and b.held == 0 and b.labor == 1
				and s.support.backers.size() == 5 and s.hold == "insufficient_support", "Elio withdraws")
			_reject(run, run.request("work"), "insufficient_support")
		"inspection":
			_check(b.gathering == 0 and b.installed == 12 and b.labor == 7, "secured is closed")
			_reject(run, run.request("work"), "inspector_declined")
		"interrupted":
			_check(s.paused and b.cargo == 2 and b.held == 0 and b.yard == 10, "carrier retains both")
			_reject(run, run.request("move"), "route_closed")
			var twin := Crew.start(profile)
			_check(twin.restore(run.snapshot(), run.fingerprint()), "restore mid-haul")
			for path: Run in [run, twin]:
				_check(path.step(path.request("resume")).ok, "fresh shift")
				_check(path.view().balance.held == 10, "reclaim only outstanding stock")
				_follow(path, ids)
				_check(path.view().balance.gathering == 6 and path.view().balance.labor == 8, "finish once")
			_check(twin.fingerprint() == run.fingerprint(), "resumed endpoints identical")
	print("CASE ", profile, " ticks=", s.tick, " installed=", b.installed, " labor=", b.labor,
		" gathering=", b.gathering, " shelter=", b.shelter, " holds=", s.holds)


func _mesh_bounds() -> void:
	# Check the actual model, including the roof trim, at every paid stage.
	var hall := preload("res://prototypes/eod_build/temple_hall.gd").new()
	var primitives := preload("res://preview/valley.gd").new()
	hall.build(primitives)
	var parts := 0
	for i in hall.stages.size():
		hall.present(i, false)
		_check(hall.closed.visible == (i in [6, 7]), "occupied markers gated by inspection")
		for group in hall.stages.size():
			_check(hall.stages[group].visible == (group <= i and (group or not i)), "committed stage only")
	for group: Node3D in hall.stages + [hall.closed]:
		for mesh: MeshInstance3D in group.get_children():
			var box: AABB = mesh.transform * mesh.get_aabb()
			parts += 1
			_check(box.position.x >= -3.801 and box.end.x <= 3.801
				and box.position.z >= -2.401 and box.end.z <= 2.401,
				"outside hall bounds " + str(box))
			if box.position.z < 0.8 and box.end.z > -0.8:
				_check(box.position.y >= 3.0, "clear overhead in visitor aisle")
			if box.position.y < 2.0 and box.end.y > 0.18:
				for px: int in Site.SEATS:
					for z_cm in [25, 295]:
						var x := float(px - Site.CENTER.x) / 100
						var z := float(z_cm - Site.CENTER.y) / 100
						var nearest := Vector2(clampf(x, box.position.x, box.end.x), clampf(z, box.position.z, box.end.z))
						_check(nearest.distance_to(Vector2(x, z)) >= 0.45, "seat obstruction")
	print("MESH parts=", parts, " levels=9 aisle=160cm")
	hall.free()
	primitives.free()

func _visible(show: Node, ids: Array) -> void:
	var s: Dictionary = show.state
	var art: RefCounted = show.art
	_check(art.cairn.visible and art.cairn.position == Vector3(-34, 0, -6)
		and art.cairn.get_child_count() == 8, "original cairn and flowers")
	_check(art.scene.cottage.occupied.is_visible_in_tree() == (s.balance.shelter == 1),
		"cottage follows occupancy")
	_check(art.hall.stages[8].is_visible_in_tree() == (s.balance.gathering == 6),
		"places follow inspection")
	for id: String in art.bundle:
		var body: Node3D = art.bundle[id]
		var staged: bool = id in s.cards.get(H, {}).get("stock", [])
		var loose: bool = staged or id in s.cards.get(C, {}).get("stock", []) or id in s.cargo or id in s.yard
		_check(body.is_visible_in_tree() == loose, "visible loose timber " + id)
		if not loose: continue
		_check(id in ids and body.position.distance_to(art.cairn.position) > 4.6, "protected clearing")
		if staged:
			for part: MeshInstance3D in body.get_children():
				var box: AABB = part.global_transform * part.get_aabb()
				_check(box.position.x >= -29.5 and box.end.x <= -28.30
					and box.position.z >= -1.30 and box.end.z <= -0.10, "bundle inside staging bay")
	var story: Array = show.strip._story()
	var width: float = show.strip.regular.get_string_size(story[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	_check(width <= 760, "message fits next to controls " + story[1])

func _playback() -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	scene._chapter = PackedStringArray(["--b5"])
	root.add_child(scene)
	var show: Node = scene.get_node("Temple")
	show.set_process(false)
	var count := 0
	for example: String in F.EXAMPLES:
		var expected := Crew.start(example)
		var ids: Array = expected.view().yard
		show._reset(example)
		show._present()
		_visible(show, ids)
		for i in 140:
			var cmd := Crew.order(expected)
			if not cmd: break
			var result := expected.step(cmd)
			show._process(show._duration() - show.elapsed + 0.000001)
			_check(result.ok and show.state == expected.view(), "playback " + example)
			_visible(show, ids)
			count += 1
		var digest := expected.fingerprint()
		show._reset(example)
		show._process(45.0)
		_check(show.run.fingerprint() == digest, "same state after a long frame")
		show.inspect = true
		show._present()
		show._process(45.0)
		_check(show.run.fingerprint() == digest, "inspection is read only")
	_check(count == 230, "all visible events")
	print("PLAYBACK events=", count, " cases=", F.EXAMPLES.size(), " schedules=2")
	scene.free()

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	_check(OS.is_debug_build() and Engine.get_version_info().string == "4.7.2-stable (official)", "engine")
	seed(104)
	_public_record()
	_access()
	_mesh_bounds()
	_guards()
	for profile: String in F.EXAMPLES: _example(profile)
	_playback()
	print("B5 checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
