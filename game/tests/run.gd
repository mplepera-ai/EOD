extends SceneTree
const Session = preload("res://tests/fixtures/ordered_session.gd")
const IdAllocator = preload("res://core/ids/id_allocator.gd")
const Clock = preload("res://core/time/simulation_clock.gd")
const NamedRng = preload("res://core/rng/named_rng.gd")
const SaveService = preload("res://persistence/save_service.gd")
const FaultSave = preload("res://tests/fixtures/fault_save_service.gd")
const MigrationSave = preload("res://tests/fixtures/migration_save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Boundary = preload("res://tests/boundary_scan.gd")
var failures: int = 0
var checks: int = 0
var groups: int = 0
var renderable_nodes: int = 0
var initial_nodes: int = 0
var saves: RefCounted = SaveService.new("test")
var codec: RefCounted = Codec.new()

func _initialize() -> void:
	node_added.connect(_observe_node)
	call_deferred("_run")

func _observe_node(node: Node) -> void:
	if node is Node3D or node is CanvasItem:
		renderable_nodes += 1

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL: ", label)

func group(label: String, test: Callable) -> void:
	var before: int = failures
	var before_checks: int = checks
	test.call()
	groups += 1
	print("PASS " if failures == before else "FAIL ", label, " (", checks - before_checks, " checks)")

func _run() -> void:
	initial_nodes = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("ENGINE=", Engine.get_version_info().string)
	print("DISPLAY=", DisplayServer.get_name())
	check(Engine.get_version_info().string == "4.7.2-stable (official)", "Pinned engine version")
	group("A EntityId", test_entity)
	group("B EventId independence", test_events_ids)
	group("C Named RNG", test_rng)
	group("D Integer clock", test_clock)
	group("E Append-only events and causality", test_ledger)
	group("F Save round trip", test_round_trip)
	group("G Nonzero-tick deterministic continuation", test_continuation)
	group("H Persisted allocator counters", test_counters)
	group("I Atomic save failure and backup recovery", test_atomic)
	group("Additional three-slot autosave recovery", test_autosaves)
	group("J Explicit stable ordering after load", test_order)
	group("K Structural boundary scan", test_boundary)
	group("M Strict serialization validation", test_validation)
	group("Correction migration pipeline", test_migration_pipeline)
	group("Correction build compatibility", test_build_compatibility)
	group("Additional endurance and measurements", test_endurance)
	var human_tests := preload("res://tests/phase0b1.gd").new(self)
	group("B1 Fixed point", human_tests.test_fixed)
	group("B1 Atomic human registration", human_tests.test_registration)
	group("B1 Exact human validation", human_tests.test_validation)
	group("B1 Optional intent storage shape", human_tests.test_optional_intent_shape)
	group("B1 Memory record storage", human_tests.test_memories)
	group("B1 Sorted human persistence", human_tests.test_order_and_roundtrip)
	group("B1 Golden schema1 migration", human_tests.test_golden)
	group("B1 Integrity dependencies", human_tests.test_dependencies)
	var b2 := preload("res://tests/phase0b2.gd").new(self)
	group("B2 Cadence maintenance and ordering", b2.test_cadence)
	group("B2 Life stage and rollback", b2.test_life_and_rollback)
	group("B2 Context and action semantics", b2.test_context_and_semantics)
	group("B2 ADR033 formula and production WHY", b2.test_formula_and_why)
	group("B2 Ties hysteresis and continuation", b2.test_ties_and_hysteresis)
	group("B2 Standard determinism and growth", b2.test_standard_and_growth)
	var b3 := preload("res://tests/phase0b3.gd").new(self)
	group("B3 Perception and non-observer ignorance", b3.test_perception)
	group("B3 Generic interpretation math and diversity", b3.test_interpretation)
	group("B3 Independent beliefs memory and WHY", b3.test_beliefs_and_why)
	group("B3 Interpretation ties and atomic rollback", b3.test_ties_and_atomicity)
	group("B3 Persisted meaning validation", b3.test_persisted_validation)
	group("B3 Integrated determinism and budgets", b3.test_integration)
	group("L Headless isolation", test_isolation)
	print("BASELINE_FLOOR groups=", groups, " checks=", checks, " failures=", failures)
	var spatial := preload("res://tests/phase1a1.gd").new(self)
	group("P1A1 Spatial registration and isolation", spatial.test_registration)
	group("P1A1 Deterministic spatial queries", spatial.test_queries)
	group("P1A1 Adversarial spatial validation", spatial.test_validation)
	group("P1A1 Real schema2 migration", spatial.test_migration)
	group("P1A1 Spatial save and continuation", spatial.test_continuation)
	group("P1A1 Spatial dependency boundaries", spatial.test_dependencies)
	print("PHASE1A1_FLOOR groups=", groups, " checks=", checks, " failures=", failures)
	var presentation := preload("res://tests/phase1a2.gd").new(self)
	group("P1A2 Detached projection and fidelity", presentation.test_projection)
	group("P1A2 Production refresh and pool", presentation.test_refresh_and_pool)
	group("P1A2 Boundaries and production scene smoke", presentation.test_boundaries_and_smoke)
	print("PHASE1A2_FLOOR groups=", groups, " checks=", checks, " failures=", failures)
	var controls := preload("res://tests/phase1a3.gd").new(self)
	group("P1A3 Camera and gesture conflicts", controls.test_camera)
	group("P1A3 Screen selection and identity", controls.test_selection)
	group("P1A3 Bounded detached inspection", controls.test_inspection)
	group("P1A3 Fixed tick scheduler", controls.test_runner)
	group("P1A3 Gameplay shell and boundaries", controls.test_shell_and_boundaries)
	print("PHASE1A3_FLOOR groups=", groups, " checks=", checks, " failures=", failures)
	var renderer := preload("res://tests/phase1a4.gd").new(self)
	group("P1A4 Bounded benchmark metrics", renderer.test_buffers)
	group("P1A4 Representative load isolation and caps", renderer.test_spike)
	print("PHASE1A4_FLOOR groups=", groups, " checks=", checks, " failures=", failures)
	var correction := preload("res://tests/phase1a41.gd").new(self)
	group("P1A41 Atomic failures and full-validation oracle", correction.test_atomicity)
	group("P1A41 Immutable ledger forks", correction.test_immutability)
	group("P1A41 Golden semantic equivalence", correction.test_equivalence)
	print("SUMMARY groups=", groups, " checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)

func draft(session: RefCounted, parents: Array = []) -> Dictionary:
	return {"event_type": "infrastructure_checkpoint", "tick": session.snapshot().world.tick,
		"location": {}, "actors": [], "targets": [], "source_system": "phase0a_fixture",
		"initiating_command": "checkpoint", "parent_event_ids": parents, "facts": {},
		"state_deltas": {}, "importance": "foundational", "retention_policy": "full", "tags": ["test"]}

func exercise(session: RefCounted, count: int) -> void:
	for _i: int in range(count):
		check(session.advance_time(1), "advance command")
		var entity: int = session.allocate_entity()
		var data: Dictionary = session.snapshot()
		var parents: Array = []
		if not data.ledger.events.is_empty():
			parents.append(data.ledger.events[-1].event_id)
		var record: Dictionary = draft(session, parents)
		record.actors = [entity]
		record.facts = {"draw": session.draw_random("test.infrastructure"), "ids": session.ordered_ids()}
		check(session.record_event(record) > 0, "event command")

func test_entity() -> void:
	var allocator := IdAllocator.new()
	for expected: int in range(1, 1001):
		check(allocator.allocate() == expected, "positive monotonic entity id")
	var high := IdAllocator.new(9007199254740993)
	check(high.allocate() == 9007199254740993, "id above JSON safe precision")
	var exhausted := IdAllocator.new(IdAllocator.LIMIT - 1)
	check(exhausted.allocate() == IdAllocator.LIMIT - 1, "last usable id")
	check(exhausted.allocate() == 0 and exhausted.allocate() == 0, "no overflow/reset at exhaustion")

func test_events_ids() -> void:
	var session := Session.new()
	for _i: int in range(10):
		session.allocate_entity()
	check(session.record_event(draft(session)) == 1, "event starts independently at 1")
	check(session.allocate_entity() == 12, "event does not consume entity counter")
	check(session.record_event(draft(session)) == 2, "event monotonic")

func test_rng() -> void:
	var a := NamedRng.new(42)
	var b := NamedRng.new(42)
	for _i: int in range(100):
		a.draw("unrelated")
		check(a.draw("primary") == b.draw("primary"), "unrelated RNG cannot perturb stream")
	var restored := NamedRng.new(42)
	restored.restore(a.snapshot())
	check(restored.draw("primary") == a.draw("primary"), "restored next draw")
	check(NamedRng.new(43).draw("primary") != NamedRng.new(42).draw("primary"), "seed affects stream")
	check(NamedRng.new(42).draw("other") != NamedRng.new(42).draw("primary"), "stream name affects seed")

func test_clock() -> void:
	var a := Clock.new()
	var b := Clock.new()
	for _frame: int in range(30):
		check(a.advance(2), "30-frame schedule")
	for _frame: int in range(60):
		check(b.advance(1), "60-frame schedule")
	check(a.tick() == b.tick() and a.tick() == 60, "render scheduling independent integer ticks")
	check(not a.advance(-1) and a.tick() == 60, "reject negative time")
	var overflow := Clock.new(IdAllocator.LIMIT)
	check(not overflow.advance(1) and overflow.tick() == IdAllocator.LIMIT, "reject time overflow")
	check(a.advance(0) and a.tick() == 60, "pause")
	check(Clock.MINUTES_PER_TICK == 5 and Clock.TICKS_PER_DAY == 288, "calendar contract")

func test_ledger() -> void:
	var session := Session.new()
	var first: Dictionary = draft(session)
	first.facts = {"nested": [1, 2]}
	check(session.record_event(first) == 1, "append root")
	first.facts.nested[0] = 99
	check(session.event(1).facts.nested == [1, 2], "copy input prevents mutation")
	var queried: Dictionary = session.event(1)
	queried.facts.nested[0] = 88
	check(session.event(1).facts.nested == [1, 2], "copy output prevents mutation")
	check(session.record_event(draft(session, [1])) == 2, "append derived event")
	check(session.record_event(draft(session, [2])) == 3, "append second derived event")
	check(session.query_causes(3).size() == 2, "transitive causes resolve")
	check(session.query_causes(3, 1).size() == 1, "bounded causal query")
	check(session.record_event(draft(session, [999])) == 0, "reject dangling parent")
	check(session.record_event(draft(session, [3, 3])) == 0, "reject duplicate causes")
	check(session.snapshot().ledger.event_next == 4, "invalid append consumes no id")
	var edges: Array = session.query_causes(3)
	edges[0].weight = 9
	check(session.query_causes(3)[0].weight == 1, "causal query cannot mutate storage")

func test_round_trip() -> void:
	var session := Session.new(-55)
	exercise(session, 7)
	session.draw_random("second")
	check(saves.save_snapshot("round_trip", session.snapshot()).ok, "save roundtrip")
	var loaded: Dictionary = saves.load_slot("round_trip")
	check(loaded.ok, "load roundtrip")
	if loaded.ok:
		var restored := Session.new()
		check(restored.restore_candidate(loaded.snapshot), "restore validated candidate")
		check(restored.snapshot() == session.snapshot(), "all material state roundtrips")
		check(restored.draw_random("second") == session.draw_random("second"), "RNG next value preserved")

func test_continuation() -> void:
	var control := Session.new(771)
	var comparison := Session.new(771)
	exercise(control, 23)
	exercise(comparison, 9)
	check(saves.save_snapshot("mid_sequence", comparison.snapshot()).ok, "save at tick N=9")
	var loaded: Dictionary = saves.load_slot("mid_sequence")
	check(loaded.ok, "load continuation")
	if loaded.ok:
		var restored := Session.new()
		check(restored.restore_candidate(loaded.snapshot), "restore tick N")
		exercise(restored, 14)
		check(restored.snapshot() == control.snapshot(), "N+K=23 full state/events/RNG/IDs match")

func test_counters() -> void:
	var session := Session.new()
	var data: Dictionary = session.snapshot()
	data.world.entity_next = 9007199254740993
	data.ledger.event_next = 9007199254741003
	check(session.restore_candidate(data), "high allocator candidate")
	exercise(session, 2)
	check(saves.save_snapshot("counters", session.snapshot()).ok, "save high counters")
	var loaded: Dictionary = saves.load_slot("counters")
	check(loaded.ok, "load high counters")
	if loaded.ok:
		var restored := Session.new()
		check(restored.restore_candidate(loaded.snapshot), "restore high counters")
		check(restored.allocate_entity() == session.snapshot().world.entity_next, "entity counter exact beyond 2^53")
		check(restored.record_event(draft(restored)) == session.snapshot().ledger.event_next, "event counter exact beyond 2^53")

func test_atomic() -> void:
	var session := Session.new(19)
	exercise(session, 2)
	check(saves.save_snapshot("atomic", session.snapshot()).ok, "initial primary")
	var old: Dictionary = session.snapshot()
	exercise(session, 1)
	var path: String = saves.slot_path("atomic")
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	var fault := FaultSave.new("test")
	for mode: String in ["interrupted", "invalid", "replace", "backup"]:
		fault.fault = mode
		check(not fault.save_snapshot("atomic", session.snapshot()).ok, "injected failure: " + mode)
		check(FileAccess.get_file_as_bytes(path) == bytes, "primary unchanged after " + mode)
		check(saves.load_slot("atomic", false).snapshot == old, "old primary usable after " + mode)
	check(saves.save_snapshot("atomic", session.snapshot()).ok, "successful overwrite")
	check(saves.load_slot("atomic", false).snapshot == session.snapshot(), "replacement is new save")
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string("corrupt primary")
	file.close()
	var recovered: Dictionary = saves.load_slot("atomic")
	check(recovered.ok and recovered.recovered and recovered.source.ends_with(".bak"), "backup recovery reports source")
	check(recovered.snapshot == old, "previous generation retained")
	check(not saves.load_slot("atomic", false).ok, "strict load rejects corrupt primary")
	check(saves.slot_path("../escape").is_empty(), "slot traversal rejected")
	check(SaveService.new("development").slot_path("atomic") != saves.slot_path("atomic"), "dev/test namespaces differ")
	check(SaveService.new("player").slot_path("atomic") != SaveService.new("development").slot_path("atomic"), "player/dev namespaces differ")

func test_autosaves() -> void:
	var session := Session.new(49)
	var states: Array = []
	for generation: int in range(4):
		exercise(session, 1)
		states.append(session.snapshot())
		check(saves.save_autosave(generation, session.snapshot()).ok, "rotating autosave write")
	check(saves.load_autosave(3).snapshot == states[3], "newest autosave")
	var file := FileAccess.open(saves.slot_path("autosave_0"), FileAccess.WRITE)
	file.store_string("truncated")
	file.close()
	var recovered: Dictionary = saves.load_autosave(3)
	check(recovered.ok and recovered.recovered, "autosave previous-slot recovery")
	check(recovered.snapshot == states[2] and recovered.source.ends_with("autosave_2.json"), "correct autosave recovery source")

func test_order() -> void:
	var control := Session.new(82)
	exercise(control, 8)
	check(saves.save_snapshot("ordering", control.snapshot()).ok, "save ordering fixture")
	var loaded: Dictionary = saves.load_slot("ordering")
	check(loaded.ok, "load ordering fixture")
	if loaded.ok:
		loaded.snapshot.world.identities.reverse()
		check(loaded.snapshot.world.identities != control.ordered_ids(), "construction insertion order intentionally differs")
		var restored := Session.new()
		check(not restored.restore_candidate(loaded.snapshot), "schema 2 rejects unsorted persisted identities")
		loaded.snapshot.world.identities.reverse()
		check(restored.restore_candidate(loaded.snapshot), "restore valid sorted snapshot")
		restored.scramble_runtime()
		check(restored.ordered_ids() == control.ordered_ids(), "public iteration explicitly sorted")
		exercise(control, 3)
		exercise(restored, 3)
		check(restored.snapshot() == control.snapshot(), "order-sensitive recorded ID sequence remains equal")

func test_boundary() -> void:
	for path: String in ["domain", "simulation", "events", "ai", "core", "app", "persistence"]:
		var result: Dictionary = Boundary.scan("res://" + path)
		print("SCAN ", path, " files=", result.files, " violations=", result.violations)
		check(result.violations.is_empty(), "structural scan " + path)
	check(Boundary.forbidden("extends RefCounted\nfunc _process(delta: float) -> void:\n\tpass"), "scanner catches process")
	check(Boundary.forbidden("extends RefCounted\nfunc _physics_process(delta: float) -> void:\n\tpass"), "scanner catches physics process")
	check(Boundary.forbidden("extends Node\n"), "scanner catches scene inheritance")

func rejected_snapshot(session: RefCounted, data: Dictionary, label: String) -> void:
	var before: Dictionary = session.snapshot()
	check(not session.restore_candidate(data), "reject " + label)
	check(session.snapshot() == before, "no partial mutation: " + label)

func test_validation() -> void:
	var session := Session.new(41)
	exercise(session, 3)
	var clean: Dictionary = session.snapshot()
	for key: String in ["world", "ledger"]:
		var missing: Dictionary = clean.duplicate(true)
		missing.erase(key)
		rejected_snapshot(session, missing, "missing " + key)
	var bad: Dictionary = clean.duplicate(true)
	bad.world.entity_next = 1
	rejected_snapshot(session, bad, "colliding entity allocator")
	bad = clean.duplicate(true)
	bad.ledger.event_next = 1
	rejected_snapshot(session, bad, "colliding event allocator")
	bad = clean.duplicate(true)
	bad.world.identities.append(bad.world.identities[0])
	rejected_snapshot(session, bad, "duplicate IDs")
	bad = clean.duplicate(true)
	bad.world.tick = -1
	rejected_snapshot(session, bad, "negative tick")
	bad = clean.duplicate(true)
	bad.world.extra = true
	rejected_snapshot(session, bad, "unknown field")
	bad = clean.duplicate(true)
	bad.world.rng_streams["broken"] = {"seed": 1, "state": "not-int"}
	rejected_snapshot(session, bad, "invalid RNG state")
	bad = clean.duplicate(true)
	bad.ledger.events[0].parent_event_ids = [3]
	rejected_snapshot(session, bad, "cycle/forward reference")
	bad = clean.duplicate(true)
	bad.ledger.events[0].actors = [999]
	rejected_snapshot(session, bad, "dangling entity reference")
	bad = clean.duplicate(true)
	bad.ledger.edges[0].parent_event_id = 999
	rejected_snapshot(session, bad, "invalid edge")
	bad = clean.duplicate(true)
	bad.ledger.events[0].facts = {"bad": NAN}
	rejected_snapshot(session, bad, "nonfinite value")
	for version: int in [0, 4, -1]:
		var envelope: Dictionary = saves.make_envelope(clean)
		envelope.schema_version = version
		check(not saves.validate(envelope).ok, "unsupported schema " + str(version))
	var envelope: Dictionary = saves.make_envelope(clean)
	envelope.snapshot.world.tick += 1
	check(not saves.validate(envelope).ok, "checksum detects modification")
	envelope = saves.make_envelope(clean)
	envelope["unknown"] = true
	check(not saves.validate(envelope).ok, "unknown envelope field")
	for malformed: String in ["{", "[]", "null", '{"$i":"9223372036854775808"}', '{"$i":"01"}', '{"$i":"-9223372036854775809"}', '{"$i":5}', '{"x":1}', '{"$unknown":true}']:
		var decoded: Variant = codec.decode(malformed)
		check(not codec.error.is_empty() or not saves.validate(decoded).ok, "malformed input rejected " + malformed)
	var extremes: Array = [-9223372036854775807 - 1, 9223372036854775807, 9007199254740993]
	check(codec.decode(codec.encode(extremes)) == extremes, "signed int64 extremes lossless")

func test_endurance() -> void:
	var session := Session.new(991)
	var start: int = Time.get_ticks_usec()
	for _i: int in range(10000):
		session.advance_time(1)
	var elapsed: int = Time.get_ticks_usec() - start
	print("MEASURE 10000 empty ticks us=", elapsed)
	for _cycle: int in range(20):
		exercise(session, 2)
		var before: Dictionary = session.snapshot()
		check(saves.save_snapshot("endurance", before).ok, "repeated save")
		var loaded: Dictionary = saves.load_slot("endurance")
		check(loaded.ok, "repeated load")
		if loaded.ok:
			check(session.restore_candidate(loaded.snapshot) and session.snapshot() == before, "repeated roundtrip")
	var empty := Session.new()
	start = Time.get_ticks_usec()
	var result: Dictionary = saves.save_snapshot("empty_measure", empty.snapshot())
	var save_us: int = Time.get_ticks_usec() - start
	start = Time.get_ticks_usec()
	check(saves.load_slot("empty_measure").ok, "empty baseline load")
	print("MEASURE empty save bytes=", result.get("bytes"), " save_us=", save_us, " load_us=", Time.get_ticks_usec() - start)

func test_isolation() -> void:
	check(DisplayServer.get_name() == "headless", "headless display driver")
	check(renderable_nodes == 0, "zero renderable node additions")
	check(root.get_child_count() == 0, "zero gameplay scene children")
	check(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) == initial_nodes, "no off-tree node growth")
	print("HEADLESS renderable_nodes_created=", renderable_nodes, " gameplay_children=", root.get_child_count(), " initial_nodes=", initial_nodes, " final_nodes=", int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))

func resign(envelope: Dictionary) -> Dictionary:
	return preload("res://persistence/integrity.gd").sign_envelope(envelope)

func test_migration_pipeline() -> void:
	var session := Session.new(702)
	exercise(session, 2)
	var source: Dictionary = resign({"format": "EOD_WORLD_SAVE", "schema_version": 0,
		"synthetic_payload": session.snapshot()})
	var original: Dictionary = source.duplicate(true)
	var fixture := MigrationSave.new("test")
	var result: Dictionary = fixture.validate(source)
	check(fixture.calls == 1 and fixture.received == original, "different source shape reaches migration unchanged")
	check(result.ok, "transformed current candidate accepted")
	check(source == original, "migration receives a deep copy of source")
	if result.ok:
		check(result.envelope.schema_version == 3 and not result.envelope.has("synthetic_payload"), "returned envelope is transformed current shape")
		check(result.snapshot == session.snapshot() and result.envelope.snapshot == result.snapshot, "returned snapshot comes from transformed candidate")
		check(saves.validate(result.envelope).ok, "transformed envelope passes real current-schema no-op")
		var restored := Session.new()
		check(restored.restore_candidate(result.snapshot) and restored.snapshot() == session.snapshot(), "effective migrated load installs transformed world")
	var corrupted: Dictionary = source.duplicate(true)
	corrupted.synthetic_payload.world.tick += 1
	var calls_before: int = fixture.calls
	check(not fixture.validate(corrupted).ok and fixture.calls == calls_before, "corrupt source rejected before migration")
	var current: Dictionary = saves.make_envelope(session.snapshot())
	var noop: Dictionary = saves.validate(current)
	check(noop.ok and noop.envelope == current and noop.snapshot == current.snapshot, "production schema-2 no-op unchanged")
	check(not saves.validate(source).ok, "synthetic schema is not registered in production")
	for invalid_result: Dictionary in [{"ok": false}, {"ok": true}, {"ok": true, "candidate": null}, {"ok": true, "candidate": source}]:
		fixture.result_override = invalid_result
		check(not fixture.validate(source).ok, "failed/missing/noncurrent migration candidate rejected")
	# Each candidate has a fresh valid checksum: rejection must be downstream.
	for field: String in ["extra", "engine_version", "content_manifest_version", "created_utc", "event_retention", "snapshot", "sim_tick", "schema_version"]:
		var invalid_candidate: Dictionary = current.duplicate(true)
		match field:
			"extra": invalid_candidate.extra = true
			"engine_version": invalid_candidate.engine_version = "unsupported"
			"content_manifest_version": invalid_candidate.content_manifest_version = 2
			"created_utc": invalid_candidate.created_utc = ""
			"event_retention": invalid_candidate.event_retention = {}
			"snapshot": invalid_candidate.snapshot.world.entity_next = 1
			"sim_tick": invalid_candidate.sim_tick += 1
			"schema_version": invalid_candidate.schema_version = 4
		fixture.result_override = {"ok": true, "candidate": resign(invalid_candidate)}
		check(not fixture.validate(source).ok, "validate migrated candidate field: " + field)
	fixture.result_override = {}
	for invalid_source: Variant in [null, [], {}, {"format": "EOD_WORLD_SAVE", "schema_version": "0"}, {"format": "EOD_WORLD_SAVE", "schema_version": 0, "integrity": {"algorithm": "other", "payload_hash": "invalid"}}]:
		calls_before = fixture.calls
		check(not fixture.validate(invalid_source).ok and fixture.calls == calls_before, "invalid minimal source never reaches migration")
	# Exercise real file decoding/loading through the same production pipeline.
	var file := FileAccess.open(fixture.slot_path("synthetic_migration"), FileAccess.WRITE)
	file.store_string(codec.encode(source))
	file.close()
	var loaded: Dictionary = fixture.load_slot("synthetic_migration", false)
	check(loaded.ok and loaded.snapshot == session.snapshot() and loaded.envelope.schema_version == 3, "disk load returns transformed candidate")

func test_build_compatibility() -> void:
	var session := Session.new(703)
	var original: Dictionary = saves.make_envelope(session.snapshot())
	var changed: Dictionary = original.duplicate(true)
	changed.game_build = "0.0.2-review-build"
	changed = resign(changed)
	var loaded: Dictionary = saves.validate(changed)
	check(loaded.ok and loaded.envelope.game_build == changed.game_build and loaded.snapshot == original.snapshot, "build label alone does not block validation")
	var file := FileAccess.open(saves.slot_path("build_metadata"), FileAccess.WRITE)
	file.store_string(codec.encode(changed))
	file.close()
	loaded = saves.load_slot("build_metadata", false)
	check(loaded.ok and loaded.envelope == changed, "different build loads from disk")
	for field: String in ["engine_version", "content_manifest_version", "schema_version", "game_build"]:
		var incompatible: Dictionary = changed.duplicate(true)
		match field:
			"engine_version": incompatible.engine_version = "4.7.3"
			"content_manifest_version": incompatible.content_manifest_version = 2
			"schema_version": incompatible.schema_version = 4
			"game_build": incompatible.game_build = 123
		check(not saves.validate(resign(incompatible)).ok, "compatibility/type gate retained: " + field)
