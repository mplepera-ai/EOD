extends RefCounted
const Starting = preload("res://app/gameplay/starting_island.gd")
const Fault = preload("res://tests/fixtures/phase1a41_fault_session.gd")
const V = preload("res://persistence/snapshots/validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
var t: SceneTree
func _init(tree: SceneTree) -> void: t = tree
func check(ok: bool, label: String) -> void: t.check(ok, label)
func material(s: RefCounted) -> String: return Codec.new().encode(s.snapshot())
func readonly(value: Variant) -> bool:
	if value is Dictionary:
		if not value.is_read_only(): return false
		for child: Variant in value.values():
			if not readonly(child): return false
	elif value is Array:
		if not value.is_read_only(): return false
		for child: Variant in value:
			if not readonly(child): return false
	return true
func test_atomicity() -> void:
	var initial: Dictionary = Starting.create().snapshot()
	for mode: String in ["abort", "identity", "entity_next", "age", "needs", "health", "intent", "intent_owner", "household", "spatial", "rng", "event_actor", "event_tick", "event_meaning", "event_trace", "event_parent", "event_depth", "event_input"]:
		var session := Fault.new(); check(session.restore_candidate(initial), "restore fault fixture")
		check(session.advance_time(11), "clock-only transition")
		var before: String = material(session); session.mode = mode
		check(not session.advance_time(1), "reject injected " + mode)
		check(session.staged_changed, "failure after staged events and edges " + mode)
		if mode == "abort": check(session.staged_edges > 0, "abort discards newly staged causal edges")
		check(material(session) == before, "complete atomic rollback " + mode)
		if mode != "abort": check(session.oracle_rejected, "full validator agrees " + mode)
		check(V.valid_snapshot(session.snapshot()), "failed tick leaves full-valid live state")
		session.mode = ""; check(session.advance_time(1), "retry succeeds")
		check(V.valid_snapshot(session.snapshot()), "successful retry full-valid")
func test_immutability() -> void:
	var session: RefCounted = Starting.create(); check(session.advance_time(12), "initial cadence")
	var before: String = material(session)
	var fork: RefCounted = session._ledger.fork_tick()
	check(is_same(fork._index, session._ledger._index), "fork shares immutable prefix")
	check(readonly(fork._index), "all prefix nodes and nested values read-only")
	var event: Dictionary = fork.event(1); event.facts.clear(); event.actors.clear()
	var snap: Dictionary = fork.snapshot(); snap.events.clear(); snap.edges.clear()
	var latest: Dictionary = fork.latest_causes(); latest.clear()
	# The latest map now shares a frozen prefix until the first staged write.
	var prefix: Dictionary = session._ledger._latest
	var next_id: int = session._ledger.next_id()
	check(is_same(fork._latest, prefix) and readonly(prefix), "latest prefix shared read-only")
	var staged: int = fork.record_threshold_crossing(24, 6, "hunger_bps", 2400, 2600, "low", "moderate")
	check(staged == next_id and fork._latest[6].hunger_bps == staged and not is_same(fork._latest, prefix)
		and prefix.is_empty() and session._ledger.next_id() == next_id, "staged write detaches latest and allocator")
	check(material(session) == before, "all mutable candidate copies detached")
	var original: Dictionary = session.event(1)
	for tick: int in range(100): check(session.advance_time(1), "later tick")
	check(session.event(1) == original, "historical record unchanged after later ticks")
	check(readonly(session._ledger._index), "newly committed records deeply frozen")
	check(V.valid_snapshot(session.snapshot()), "full oracle after immutability sequence")
	var external: Dictionary = session.snapshot()
	for record: Dictionary in external.ledger.events:
		if record.source_system == "human.utility":
			record.facts.selected_action = "invalid"; break
	before = material(session)
	check(not session.restore_candidate(external), "external import still validates historical decisions")
	check(material(session) == before, "failed external restore atomic")
func test_equivalence() -> void:
	var golden: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/phase1a41-golden.json"))
	var session: RefCounted = Starting.create()
	var index: int = 0
	for tick: int in range(601):
		if tick > 0: check(session.advance_time(1), "golden advance")
		if tick not in [0, 1, 10, 50, 100, 300, 600]: continue
		var s: Dictionary = session.snapshot(); var row: Dictionary = golden[index]; index += 1
		check(material(session).sha256_text() == row.snapshot_digest, "complete golden material at " + str(tick))
		check(Codec.new().encode(s.world.rng_streams).sha256_text() == row.rng_digest, "golden RNG")
		check(s.world.tick == row.tick and s.world.entity_next == row.entity_next, "golden clock and EntityId")
		check(s.ledger.events.size() == row.event_count and s.ledger.edges.size() == row.edge_count and s.ledger.events[-1].event_id == row.final_event_id, "golden ledger counts/order")
		check(V.valid_snapshot(s), "checkpoint full oracle")
	var mixed: RefCounted = Starting.create(); check(mixed.advance_time(50), "mixed tick")
	check(mixed.register_settlement(771, "mixed.reference") > 0, "mixed registration")
	var encoded: String = material(mixed)
	var path: String = "user://phase1a41-mixed.json"
	var file := FileAccess.open(path, FileAccess.WRITE); file.store_string(encoded); file.close()
	var restored := preload("res://app/bootstrap/world_session.gd").new()
	check(restored.restore_candidate(Codec.new().decode(FileAccess.get_file_as_string(path))), "mixed disk save/restore")
	for tick: int in range(50): check(restored.advance_time(1), "mixed continuation")
	check(material(restored).sha256_text() == golden[-1].mixed_registration_save_restore_continuation.snapshot_digest, "mixed golden equality")
	check(V.valid_snapshot(restored.snapshot()), "mixed full oracle")
