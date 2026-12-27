extends SceneTree
## Pass A6.1: latest-cause overlay values are event IDs and must be exact integers.
## Every rejection also proves that the authoritative world, ledger and prefix
## latest-cause map are untouched and that the next real commit still succeeds.
const Starting = preload("res://app/gameplay/starting_island.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
var checks: int = 0
var failures: int = 0
var rejected_cases: int = 0

func _initialize() -> void: call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1; print("FAIL: ", label)

func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()

func typed_fingerprint(value: Variant) -> String:
	# var_to_bytes keeps Variant types, so 12 and 12.0 fingerprint differently.
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(var_to_bytes(value))
	return context.finish().hex_encode()

func advance_ticks(session: RefCounted, ticks: int) -> void:
	# Production cadence path: one tick per call, as SimulationRunner drives it.
	for i: int in range(ticks): assert(session.advance_time(1))

func session_at(tick: int) -> RefCounted:
	var session: RefCounted = Starting.create()
	advance_ticks(session, tick)
	return session

func candidate(session: RefCounted) -> Dictionary:
	# Identical construction to WorldSession.advance_time() from a cadence tick.
	assert(session._world.clock.tick() % 12 == 0)
	var ids: Array = session._world.humans.ordered_villager_ids()
	var world: RefCounted = session._world.fork_maintenance(null, ids)
	var ledger: RefCounted = session._ledger.fork_tick()
	var maintenance := Maintenance.new()
	maintenance._latest = ledger.latest_causes()
	assert(world.clock.advance(12))
	assert(maintenance.step(world, ledger, ids, session._context_provider))
	return {"world": world, "ledger": ledger}

func first_event(transaction: Dictionary) -> Dictionary:
	return transaction.ledger._tail[0]

func all_latest_ids_are_int(latest: Dictionary) -> bool:
	for actor: Variant in latest:
		if not actor is int or not latest[actor] is Dictionary: return false
		for key: Variant in latest[actor]:
			if not key is String or not latest[actor][key] is int: return false
	return true

func expect_rejected(holder: Dictionary, mutate: Callable, label: String) -> void:
	var session: RefCounted = holder.session
	var world_ref: RefCounted = session._world
	var ledger_ref: RefCounted = session._ledger
	var latest_ref: Dictionary = session._ledger._latest
	var index_ref: Dictionary = session._ledger._index
	var snapshot_before: String = digest(session.snapshot())
	var latest_before: String = typed_fingerprint(session._ledger._latest)
	var next_before: int = session._ledger.next_id()
	var transaction: Dictionary = candidate(session)
	mutate.call(transaction)
	check(TickValidation.is_threshold_only_maintenance(session._world, transaction.world, session._ledger, transaction.ledger), label + " routes to threshold-only validation")
	check(not TickValidation.valid_threshold_only_maintenance(session._world, transaction.world, session._ledger, transaction.ledger), label + " rejected by validation")
	var published: bool = session._commit_tick(session._world, transaction.world, transaction.ledger)
	check(not published, label + " rejected by commit")
	if published:
		# A wrongly published candidate already replaced authority; record the
		# atomicity failures, then continue from a clean session at the same tick.
		check(false, label + " authoritative world and ledger not replaced")
		holder.session = session_at(holder.tick)
		rejected_cases += 1
		return
	check(is_same(session._world, world_ref) and is_same(session._ledger, ledger_ref), label + " authoritative world and ledger not replaced")
	check(digest(session.snapshot()) == snapshot_before, label + " authoritative snapshot unchanged")
	check(is_same(session._ledger._latest, latest_ref) and session._ledger._latest.is_read_only(), label + " prefix latest map identity and read-only state unchanged")
	check(typed_fingerprint(session._ledger._latest) == latest_before, label + " prefix latest map content and types unchanged")
	check(is_same(session._ledger._index, index_ref) and session._ledger.next_id() == next_before, label + " prefix index and allocator unchanged")
	check(transaction.world._maintenance_source != null, label + " rejected candidate never cleared for publication")
	rejected_cases += 1

func expect_accepted(holder: Dictionary, label: String) -> void:
	var session: RefCounted = holder.session
	var prefix_latest: Dictionary = session._ledger._latest
	var prefix_fingerprint: String = typed_fingerprint(prefix_latest)
	var transaction: Dictionary = candidate(session)
	check(TickValidation.valid_threshold_only_maintenance(session._world, transaction.world, session._ledger, transaction.ledger), label + " unmodified candidate validates")
	check(session._commit_tick(session._world, transaction.world, transaction.ledger), label + " unmodified candidate commits")
	check(is_same(session._world, transaction.world) and is_same(session._ledger, transaction.ledger), label + " candidate published")
	check(session._world._maintenance_source == null, label + " published world holds no predecessor")
	check(session._ledger._latest.is_read_only() and all_latest_ids_are_int(session._ledger._latest), label + " published latest map is frozen with integer IDs")
	check(prefix_latest.is_read_only() and typed_fingerprint(prefix_latest) == prefix_fingerprint, label + " previous published latest map untouched")
	check(Validation.valid_snapshot(session.snapshot()), label + " published state passes full validation")
	holder.tick = session._world.clock.tick()

func set_latest(transaction: Dictionary, actor: int, key: String, value: Variant) -> void:
	transaction.ledger._latest[actor][key] = value

func substitution_matrix(session: Dictionary, actor: int, key: String, valid_id: int, wrong_ids: Array, label: String) -> void:
	expect_rejected(session, func(t: Dictionary) -> void: set_latest(t, actor, key, float(valid_id)), label + " integer-equivalent float")
	expect_rejected(session, func(t: Dictionary) -> void: set_latest(t, actor, key, true), label + " boolean true")
	expect_rejected(session, func(t: Dictionary) -> void: set_latest(t, actor, key, false), label + " boolean false")
	expect_rejected(session, func(t: Dictionary) -> void: set_latest(t, actor, key, str(valid_id)), label + " numeric string")
	expect_rejected(session, func(t: Dictionary) -> void: set_latest(t, actor, key, null), label + " null")
	for wrong: int in wrong_ids:
		expect_rejected(session, func(t: Dictionary) -> void: set_latest(t, actor, key, wrong), label + " incorrect integer " + str(wrong))

func run() -> void:
	# ---- Reproduction from the independent audit finding (steps 1-11). ----
	var session: RefCounted = session_at(132)
	var t144: Dictionary = candidate(session)
	var e144: Dictionary = first_event(t144)
	set_latest(t144, e144.actors[0], e144.facts.need_key, float(e144.event_id))
	var repro144_valid: bool = TickValidation.valid_threshold_only_maintenance(session._world, t144.world, session._ledger, t144.ledger)
	print("REPRO tick144 actor=", e144.actors[0], " key=", e144.facts.need_key, " id=", e144.event_id, " float_validation=", repro144_valid)
	check(not repro144_valid, "repro tick 144 float substitution rejected")
	advance_ticks(session, 48)
	check(session._world.clock.tick() == 180, "repro authoritative session reached tick 180")
	var t192: Dictionary = candidate(session)
	var e192: Dictionary = first_event(t192)
	var actor192: int = e192.actors[0]
	var key192: String = e192.facts.need_key
	check(e192.event_type == "human.need_threshold_crossed" and session._ledger._latest.has(actor192), "repro tick 192 first threshold actor already has prefix latest causes")
	var record_before: String = typed_fingerprint(e192)
	set_latest(t192, actor192, key192, float(e192.event_id))
	check(typed_fingerprint(t192.ledger._tail[0]) == record_before, "repro event record itself unchanged")
	var repro192_valid: bool = TickValidation.valid_threshold_only_maintenance(session._world, t192.world, session._ledger, t192.ledger)
	var repro192_commit: bool = session._commit_tick(session._world, t192.world, t192.ledger)
	var published_type: int = typeof(session._ledger._latest.get(actor192, {}).get(key192))
	print("REPRO tick192 actor=", actor192, " key=", key192, " id=", e192.event_id, " float_validation=", repro192_valid, " commit=", repro192_commit, " published_type=", type_string(published_type))
	check(not repro192_valid, "repro tick 192 float substitution rejected by validation")
	check(not repro192_commit, "repro tick 192 float substitution not published")
	check(session._world.clock.tick() == 180, "repro authoritative clock still at tick 180")

	# ---- Tick 144: first threshold transaction, every actor new to the map. ----
	var h: Dictionary = {"session": session_at(132), "tick": 132}
	var base144: Dictionary = candidate(h.session)
	var ev144: Dictionary = first_event(base144)
	var a144: int = ev144.actors[0]
	var k144: String = ev144.facts.need_key
	check(h.session._ledger._latest.is_empty() and not h.session._ledger._latest.has(a144), "tick 144 actor is new to the latest map")
	substitution_matrix(h, a144, k144, ev144.event_id, [ev144.event_id + 1, ev144.event_id - 1, 0], "tick 144 new actor")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[a144]["energy_bps"] = ev144.event_id, "tick 144 new actor unauthorized key addition")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[a144].erase(k144), "tick 144 new actor key deletion")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest.erase(a144), "tick 144 new actor entry deletion")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[16] = {k144: ev144.event_id}, "tick 144 unauthorized actor addition")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[float(a144)] = {k144: ev144.event_id}, "tick 144 float actor key addition")
	expect_accepted(h, "tick 144")

	# ---- Tick 192: existing actor; energy key newly introduced, hunger key carried. ----
	advance_ticks(h.session, 36); h.tick = 180
	check(h.session._world.clock.tick() == 180, "tick 192 setup reached tick 180")
	var base192: Dictionary = candidate(h.session)
	var ev192: Dictionary = first_event(base192)
	var a192: int = ev192.actors[0]
	var k192: String = ev192.facts.need_key
	var carried_key: String = "hunger_bps"
	check(h.session._ledger._latest.has(a192) and not h.session._ledger._latest[a192].has(k192), "tick 192 existing actor receives a newly introduced need key")
	check(k192 != carried_key and h.session._ledger._latest[a192].has(carried_key), "tick 192 touched actor carries an existing key")
	var carried_id: int = h.session._ledger._latest[a192][carried_key]
	substitution_matrix(h, a192, k192, ev192.event_id, [ev192.event_id + 1, carried_id], "tick 192 existing actor new key")
	substitution_matrix(h, a192, carried_key, carried_id, [carried_id + 1, ev192.event_id], "tick 192 existing actor carried key")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[a192]["safety_bps"] = ev192.event_id, "tick 192 unauthorized key addition")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[a192].erase(carried_key), "tick 192 carried key deletion")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[a192].erase(k192), "tick 192 new key deletion")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest.erase(a192), "tick 192 actor entry deletion")
	expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest[16] = {k192: ev192.event_id}, "tick 192 unauthorized actor addition")
	expect_accepted(h, "tick 192")

	# ---- Tick 276: existing actor with an existing key updated to a new event. ----
	advance_ticks(h.session, 72); h.tick = 264
	check(h.session._world.clock.tick() == 264, "tick 276 setup reached tick 264")
	var base276: Dictionary = candidate(h.session)
	var ev276: Dictionary = first_event(base276)
	var a276: int = ev276.actors[0]
	var k276: String = ev276.facts.need_key
	check(h.session._ledger._latest.has(a276) and h.session._ledger._latest[a276].has(k276), "tick 276 existing actor updates an existing need key")
	var stale_id: int = h.session._ledger._latest[a276][k276]
	substitution_matrix(h, a276, k276, ev276.event_id, [stale_id, ev276.event_id + 1], "tick 276 existing actor existing key")
	expect_accepted(h, "tick 276")

	# ---- Determinism: the session that absorbed every rejection matches a clean control. ----
	var control: RefCounted = session_at(276)
	check(digest(h.session.snapshot()) == digest(control.snapshot()), "post-rejection session matches control snapshot at tick 276")
	check(typed_fingerprint(h.session._ledger._latest) == typed_fingerprint(control._ledger._latest), "post-rejection latest map matches control at tick 276")

	print("PASS_A6_1_TARGETED checks=", checks, " failures=", failures, " rejected_cases=", rejected_cases)
	quit(0 if failures == 0 else 1)
