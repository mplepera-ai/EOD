extends RefCounted
const Session = preload("res://tests/fixtures/ordered_session.gd")
const Store = preload("res://domain/humans/human_store.gd")
const Schema = preload("res://domain/humans/human_schema.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Integrity = preload("res://persistence/integrity.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Save = preload("res://persistence/save_service.gd")
const Counting = preload("res://tests/fixtures/counting_migration.gd")
const GOLDEN_HASH: String = "804f237b690b48ccfb6f12509618de95ad0e5c29968e583ae5827fba05a28b93"
var t: SceneTree

func _init(runner: SceneTree) -> void:
	t = runner

func check(condition: bool, label: String) -> void:
	t.check(condition, label)

func test_fixed() -> void:
	check(Fixed.SCALE == 10000, "BPS scale")
	for value: int in [0, 2500, 5000, 10000]:
		check(Fixed.in_range(value), "normalized valid endpoint/interior")
	for value: Variant in [-1, 10001, 0.5, true, "5000"]:
		check(not Fixed.in_range(value), "reject nonnormalized type/range")
	check(Fixed.in_range(2500, 2500, 20000) and Fixed.in_range(20000, 2500, 20000), "soft modifier bounds")
	check(Fixed.in_range(-10000, -10000, 10000), "signed BPS bounds")
	check(Fixed.clamp_bps(-1).value == 0 and Fixed.clamp_bps(10001).value == 10000, "explicit integer clamp")
	check(not Fixed.clamp_bps(1.0).ok, "clamp rejects float")
	for row: Array in [[5000, 5000, 2500], [1, 4999, 0], [1, 5000, 1], [-1, 5000, -1], [1, -5000, -1], [-1, -5000, 1], [10000, 20000, 20000]]:
		var result: Dictionary = Fixed.multiply(row[0], row[1])
		check(result.ok and result.value == row[2], "signed symmetric half-up multiplication")
	check(not Fixed.multiply_nonnegative(-1, 10000).ok, "nonnegative helper rejects negative")
	check(Fixed.multiply_nonnegative(5000, 5000).value == 2500, "nonnegative multiplication")
	check(Fixed.divide(1, 3).value == 3333 and Fixed.divide(-1, 6).value == -1667, "signed division rounding")
	check(not Fixed.divide(1, 0).ok, "zero divisor rejected")
	check(Fixed.divide(1, -2).value == -5000 and Fixed.divide(-1, -2).value == 5000, "negative divisor sign restored")
	check(not Fixed.multiply(Fixed.MAX, 2).ok and not Fixed.multiply(Fixed.MIN, 0).ok, "intermediate and absolute overflow guarded")
	check(not Fixed.multiply(2.0, 5000).ok, "float multiplication rejected")
	check(Fixed.multiply_divide(Fixed.MAX, 1, 1).value == Fixed.MAX, "safe maximum result")
	check(Fixed.age_ticks(0, -Fixed.MAX).value == Fixed.MAX, "maximum representable pre-epoch age")
	check(not Fixed.age_ticks(1, -Fixed.MAX).ok and not Fixed.age_ticks(0, Fixed.MIN).ok, "age overflow rejected")
	check(not Fixed.age_ticks(0, 1).ok, "future birth rejected")

func small_world() -> RefCounted:
	var s := Session.new(814)
	var settlement: int = s.register_settlement(21, "island.starting_village")
	check(settlement == 2, "settlement consumes global EntityId")
	var household: Dictionary = s.register_household(settlement, "home", [Store.villager_spec(22, -123), Store.villager_spec(23, 0)])
	check(household == {"household_id": 3, "member_ids": [4, 5]}, "atomic household/villager IDs")
	return s

func reject(s: RefCounted, state: Dictionary, label: String) -> void:
	var before: Dictionary = s.snapshot()
	check(not s.restore_candidate(state), "reject " + label)
	check(s.snapshot() == before, "no partial replacement: " + label)

func test_registration() -> void:
	var s: RefCounted = small_world()
	var state: Dictionary = s.snapshot()
	check(state.world.identities == [2, 3, 4, 5], "typed IDs remain in global registry")
	check(state.world.settlements[0].household_ids == [3] and state.world.settlements[0].villager_ids == [4, 5], "settlement reciprocity")
	var v: Dictionary = s.read_human("villagers", 4)
	check(v.current_intent == null and v.memory_ids == [] and v.beliefs == [] and v.alive, "creation extension points empty, alive true")
	check(Schema.exact(v, Schema.VILLAGER), "exact villager record")
	check(s.villager_age_ticks(4).value == 123 and v.birth_tick == -123, "pre-epoch birth and derived age")
	check(not s.villager_age_ticks(999).ok, "unknown age query")
	v.needs.hunger_bps = 10000
	v.traits.caution = 10000
	check(s.read_human("villagers", 4).needs.hunger_bps == 0 and s.read_human("villagers", 4).traits.caution == 5000, "detached nested read")
	var detached: Dictionary = s.snapshot()
	detached.world.households[0].member_ids.clear()
	check(s.snapshot() == state, "detached snapshot membership")
	check(state.ledger.events.map(func(e: Dictionary) -> String: return e.event_type) == ["human.settlement_registered", "human.household_registered", "human.villager_registered", "human.villager_registered"], "registration events, not births")
	check(s.query_causes(3)[0].parent_event_id == 2, "villager registration linked to household transaction")
	check(s.register_household(2, "home", []).is_empty(), "empty household rejected")
	check(s.register_household(999, "home", [Store.villager_spec(1, 0)]).is_empty(), "missing settlement rejected")
	var bad_spec: Dictionary = Store.villager_spec(1, 0)
	bad_spec.health.condition_bps = 0.5
	check(s.register_household(2, "home", [Store.villager_spec(2, 0), bad_spec]).is_empty(), "mixed valid/invalid creation rejects entire batch")
	check(s.snapshot() == state, "failed creation preserves IDs/events/RNG/state")
	var exhausted: Dictionary = state.duplicate(true)
	exhausted.world.entity_next = Fixed.MAX - 1
	var limited := Session.new()
	check(limited.restore_candidate(exhausted), "near-exhausted valid world")
	check(limited.register_household(2, "home", [Store.villager_spec(1, 0)]).is_empty() and limited.snapshot() == exhausted, "mid-transaction allocator exhaustion rolls back")
	exhausted = state.duplicate(true)
	exhausted.ledger.event_next = Fixed.MAX - 1
	check(limited.restore_candidate(exhausted), "near-exhausted event allocator")
	check(limited.register_household(2, "home", [Store.villager_spec(1, 0)]).is_empty() and limited.snapshot() == exhausted, "event exhaustion rolls back record transaction")
	var age_limit: Dictionary = state.duplicate(true)
	age_limit.world.villagers[0].birth_tick = -Fixed.MAX
	check(limited.restore_candidate(age_limit), "maximum valid age in domain")
	check(not limited.advance_time(1) and limited.snapshot() == age_limit, "advance preserves age arithmetic invariant")
	check(s.advance_time(11), "pre-cadence time advance")
	check(s.read_human("villagers", 4).needs.hunger_bps == 0 and s.read_human("villagers", 4).current_intent == null, "no needs drift or AI introduced")

func test_validation() -> void:
	var s: RefCounted = small_world()
	var clean: Dictionary = s.snapshot()
	for field: String in ["id", "name_seed", "birth_tick", "body_profile", "alive", "health", "needs", "traits", "current_intent", "memory_ids", "beliefs", "household_id", "settlement_id"]:
		var bad: Dictionary = clean.duplicate(true)
		bad.world.villagers[0].erase(field)
		reject(s, bad, "missing villager " + field)
	for group: String in ["health", "needs", "traits"]:
		for field: String in clean.world.villagers[0][group]:
			for invalid: Variant in [-1, 10001, 0.5]:
				var bad: Dictionary = clean.duplicate(true)
				bad.world.villagers[0][group][field] = invalid
				reject(s, bad, "fixed-point " + group + "." + field)
	for mode: String in ["unknown", "future_birth", "age_overflow", "dead", "bad_profile", "health_mirror", "missing_identity", "duplicate_type", "empty_household", "nonreciprocal", "duplicate_member", "unsorted_members", "dangling_household", "extra_settlement", "extra_household", "bad_civilization", "bad_intent", "bad_belief", "unsorted_store"]:
		var bad: Dictionary = clean.duplicate(true)
		match mode:
			"unknown": bad.world.villagers[0].extra = 1
			"future_birth": bad.world.villagers[0].birth_tick = 1
			"age_overflow": bad.world.villagers[0].birth_tick = Fixed.MIN
			"dead": bad.world.villagers[0].alive = false
			"bad_profile": bad.world.villagers[0].body_profile = "res://mesh"
			"health_mirror": bad.world.villagers[0].needs.health_bps = 1
			"missing_identity": bad.world.identities.erase(4)
			"duplicate_type": bad.world.households[0].id = 2
			"empty_household": bad.world.households[0].member_ids = []
			"nonreciprocal": bad.world.settlements[0].villager_ids = [4]
			"duplicate_member": bad.world.households[0].member_ids = [4, 4, 5]
			"unsorted_members": bad.world.households[0].member_ids.reverse()
			"dangling_household": bad.world.villagers[0].household_id = 999
			"extra_settlement": bad.world.settlements[0].extra = 1
			"extra_household": bad.world.households[0].extra = 1
			"bad_civilization": bad.world.settlements[0].civilization_id = 4
			"bad_intent": bad.world.villagers[0].current_intent = {"action_key": "eat"}
			"bad_belief": bad.world.villagers[0].beliefs = [{"subject_id": 2}]
			"unsorted_store": bad.world.villagers.reverse()
		reject(s, bad, mode)
	var other: int = s.register_settlement(99, "second")
	var bad: Dictionary = s.snapshot()
	bad.world.villagers[0].settlement_id = other
	reject(s, bad, "cross-settlement household member")
	check(not s.register_household(other, "home", [Store.villager_spec(88, 0)]).is_empty(), "second valid household")
	for store: String in ["settlements", "households", "villagers"]:
		bad = s.snapshot()
		bad.world[store].reverse()
		reject(s, bad, "unsorted typed store " + store)


func test_optional_intent_shape() -> void:
	# Storage schema validation only; no selection, scoring, or behavior execution.
	var s: RefCounted = small_world()
	var draft: Dictionary = t.draft(s)
	draft.event_type = "human.decision"
	draft.actors = [4]
	var event: int = s.record_event(draft)
	var state: Dictionary = s.snapshot()
	state.world.villagers[0].current_intent = {"action_key": "idle", "target_id": 0,
		"decision_event_id": event, "start_tick": 0, "planned_end_tick": 12, "status": "active"}
	check(s.restore_candidate(state), "optional exact intent record validates without selecting an action")
	for field: String in ["action_key", "target_id", "decision_event_id", "start_tick", "planned_end_tick", "status"]:
		var bad: Dictionary = state.duplicate(true)
		match field:
			"action_key": bad.world.villagers[0].current_intent[field] = "move"
			"target_id": bad.world.villagers[0].current_intent[field] = 5
			"decision_event_id": bad.world.villagers[0].current_intent[field] = 1
			"start_tick": bad.world.villagers[0].current_intent[field] = -1
			"planned_end_tick": bad.world.villagers[0].current_intent[field] = 13
			"status": bad.world.villagers[0].current_intent[field] = "done"
		reject(s, bad, "optional intent " + field)
	state.world.villagers[0].current_intent.action_key = "socialize"
	state.world.villagers[0].current_intent.target_id = 5
	check(s.restore_candidate(state), "optional social target resolves to another villager")
	for target: int in [0, 4, 999]:
		var bad: Dictionary = state.duplicate(true)
		bad.world.villagers[0].current_intent.target_id = target
		reject(s, bad, "invalid social target")

func test_memories() -> void:
	var s: RefCounted = small_world()
	var source: int = s.record_event(t.draft(s))
	var observation: Dictionary = t.draft(s, [source])
	observation.event_type = "human.observation"
	observation.actors = [4]
	observation.facts = {"source_event_id": source, "quality_bps": 5000, "perceived_facts": {"visible": 7}}
	var observed: int = s.record_event(observation)
	var fields: Dictionary = {"owner_id": 4, "source_event_id": source, "observation_event_id": observed,
		"interpretation_event_id": 0, "created_tick": 0, "last_reinforced_tick": 0, "encoded_facts": {"visible": 7},
		"salience_bps": 5000, "emotional_intensity_bps": 0, "retention_key": "normal"}
	var id: int = s.register_memory(fields)
	check(id > 5 and s.read_human("villagers", 4).memory_ids == [id], "memory registration reciprocal identity")
	fields.encoded_facts.visible = 9
	check(s.read_human("memories", id).encoded_facts.visible == 7, "memory input copy isolation")
	fields.encoded_facts.visible = 7
	check(s.register_memory(fields) == id + 1, "second independently addressed stored memory")
	var clean: Dictionary = s.snapshot()
	var unsorted: Dictionary = clean.duplicate(true)
	unsorted.world.memories.reverse()
	reject(s, unsorted, "unsorted memory store")
	for field: String in ["owner_id", "source_event_id", "observation_event_id", "interpretation_event_id", "created_tick", "last_reinforced_tick", "encoded_facts", "salience_bps", "emotional_intensity_bps", "retention_key"]:
		var bad: Dictionary = clean.duplicate(true)
		match field:
			"owner_id", "source_event_id", "observation_event_id", "interpretation_event_id": bad.world.memories[0][field] = 999
			"created_tick": bad.world.memories[0][field] = -1
			"last_reinforced_tick": bad.world.memories[0][field] = -1
			"encoded_facts": bad.world.memories[0][field] = {"float": 0.5}
			"salience_bps", "emotional_intensity_bps": bad.world.memories[0][field] = 10001
			"retention_key": bad.world.memories[0][field] = "deleted"
		reject(s, bad, "memory " + field)
	var bad: Dictionary = clean.duplicate(true)
	bad.world.villagers[0].memory_ids = []
	reject(s, bad, "memory owner reciprocity")
	for mode: String in ["owner_observation", "source_lineage", "encoded_hidden_fact", "not_observation", "interpretation"]:
		bad = clean.duplicate(true)
		match mode:
			"owner_observation": bad.world.memories[0].owner_id = 5
			"source_lineage": bad.world.memories[0].source_event_id = 1
			"encoded_hidden_fact": bad.world.memories[0].encoded_facts.hidden = 999
			"not_observation": bad.world.memories[0].observation_event_id = source
			"interpretation": bad.world.memories[0].interpretation_event_id = source
		reject(s, bad, "memory lineage " + mode)
	var subject: int = s.allocate_entity()
	var belief: Dictionary = {"subject_id": subject, "recognition_bps": 0, "devotion_bps": 0, "trust_bps": 0, "fear_bps": 0, "reverence_bps": 0, "dependence_bps": 0, "last_update_event_id": 0}
	var stored: Dictionary = s.snapshot()
	stored.world.villagers[0].beliefs = [belief]
	check(s.restore_candidate(stored), "schema accepts exact untyped-subject belief record storage only")
	for invalid_subject: int in [2, 3, 4, id, 999]:
		bad = stored.duplicate(true)
		bad.world.villagers[0].beliefs[0].subject_id = invalid_subject
		reject(s, bad, "belief subject must resolve and remain untyped")
	for field: String in Schema.BELIEF:
		if field.ends_with("_bps"):
			bad = stored.duplicate(true)
			bad.world.villagers[0].beliefs[0][field] = 10001
			reject(s, bad, "belief bounds " + field)
	check(saves_roundtrip(s, "memory_roundtrip"), "schema 2 memory/belief storage roundtrip")

func saves_roundtrip(s: RefCounted, slot: String) -> bool:
	var save := Save.new()
	if not save.save_snapshot(slot, s.snapshot()).ok:
		return false
	var load_result: Dictionary = save.load_slot(slot, false)
	return load_result.ok and load_result.snapshot == s.snapshot()

func make_population(count: int, households: int) -> RefCounted:
	var s := Session.new(910)
	var settlement: int = s.register_settlement(1, "standard")
	for h: int in range(households):
		var specs: Array = []
		@warning_ignore("integer_division")
		var members: int = count / households + (1 if h < count % households else 0)
		for member: int in range(members):
			specs.append(Store.villager_spec(h * 10 + member, -1000 - member))
		check(not s.register_household(settlement, "home", specs).is_empty(), "population transaction")
	return s

func test_order_and_roundtrip() -> void:
	var s: RefCounted = make_population(40, 12)
	var control: RefCounted = make_population(40, 12)
	check(s.snapshot().world.villagers.size() == 40 and s.snapshot().world.households.size() == 12, "standard 40/12 fixture")
	s.scramble_runtime()
	check(s.runtime_ids("villagers")[0] > s.runtime_ids("villagers")[-1], "intentionally reversed runtime insertion")
	check(s.snapshot() == control.snapshot(), "all snapshots explicitly sorted")
	check(saves_roundtrip(s, "human_current"), "current schema2 roundtrip")
	var save := Save.new()
	var result: Dictionary = save.load_slot("human_current", false)
	var loaded := Session.new()
	check(loaded.restore_candidate(result.snapshot), "restore human world")
	t.exercise(control, 3)
	t.exercise(loaded, 3)
	var household: Array = [Store.villager_spec(777, -50)]
	check(control.register_household(2, "new", household) == loaded.register_household(2, "new", household), "post-load registration same IDs")
	check(control.snapshot() == loaded.snapshot(), "human continuation events RNG IDs equal")
	var start: int = Time.get_ticks_usec()
	var larger: RefCounted = make_population(100, 25)
	var text: String = Codec.new().encode(save.make_envelope(larger.snapshot()))
	check(text.to_utf8_buffer().size() < 10000000, "bounded storage fixture within save cap")
	check(saves_roundtrip(larger, "hundred"), "100-person storage roundtrip")
	print("HUMAN_STORAGE 100 villagers creation/save/load_us=", Time.get_ticks_usec() - start, " bytes=", text.to_utf8_buffer().size())

func test_golden() -> void:
	check(FileAccess.get_sha256("res://tests/fixtures/schema1_golden.json") == GOLDEN_HASH, "frozen golden fixture hash")
	var original: Dictionary = Codec.new().decode(FileAccess.get_file_as_string("res://tests/fixtures/schema1_golden.json"))
	var immutable: Dictionary = original.duplicate(true)
	var save := Counting.new()
	var file := FileAccess.open(save.slot_path("golden_schema1"), FileAccess.WRITE)
	file.store_string(FileAccess.get_file_as_string("res://tests/fixtures/schema1_golden.json"))
	file.close()
	var loaded: Dictionary = save.load_slot("golden_schema1", false)
	check(loaded.ok and save.calls == 1, "real golden source migrated through SaveService")
	if not loaded.ok:
		return
	check(original == immutable, "source fixture untouched")
	var expected: Dictionary = original.duplicate(true)
	expected.schema_version = 3
	expected.snapshot.world.spatial = {"island": null, "sites": [], "presences": [], "objects": []}
	for store: String in Schema.STORES:
		expected.snapshot.world[store] = []
	check(loaded.envelope == Integrity.sign_envelope(expected), "migration preserves all old metadata and state exactly")
	check(Integrity.verify(loaded.envelope) and loaded.envelope.integrity != original.integrity, "transformed integrity re-signed")
	var current: Dictionary = save.validate(loaded.envelope)
	check(current.ok and current.envelope == loaded.envelope, "current schema2 no-op unchanged")
	var session := Session.new()
	check(session.restore_candidate(loaded.snapshot), "install migrated golden")
	check(session.allocate_entity() == original.snapshot.world.entity_next, "migrated EntityId continues exactly")
	check(session.record_event(t.draft(session)) == original.snapshot.ledger.event_next, "migrated EventId continues exactly")
	var rng := preload("res://core/rng/named_rng.gd").new(original.snapshot.world.seed)
	rng.restore(original.snapshot.world.rng_streams)
	check(session.draw_random("golden.primary") == rng.draw("golden.primary"), "golden RNG continuation")
	check(session.advance_time(5) and session.snapshot().world.tick == original.sim_tick + 5, "golden clock continues")
	var corrupt: Dictionary = original.duplicate(true)
	corrupt.snapshot.world.tick += 1
	var calls: int = save.calls
	check(not save.validate(corrupt).ok and save.calls == calls, "tamper rejected before production migration")
	for mode: String in ["extra_world", "missing_world", "ids", "event_counter", "rng", "metadata", "edges"]:
		var bad: Dictionary = original.duplicate(true)
		match mode:
			"extra_world": bad.snapshot.world.extra = []
			"missing_world": bad.snapshot.world.erase("identities")
			"ids": bad.snapshot.world.entity_next = 1
			"event_counter": bad.snapshot.ledger.event_next = 1
			"rng": bad.snapshot.world.rng_streams["bad"] = {"seed": 1, "state": "bad"}
			"metadata": bad.game_build = 5
			"edges": bad.snapshot.ledger.edges[0].parent_event_id = 999
		bad = Integrity.sign_envelope(bad)
		check(Integrity.verify(bad) and not save.validate(bad).ok, "checksum-valid malformed old schema rejected: " + mode)
	save.stale_integrity = true
	check(not save.validate(original).ok, "stale transformed integrity rejected")
	check(saves_roundtrip(session, "golden_upgraded"), "migrated world writes normal schema2 atomically")
	print("GOLDEN schema1 sha256=", GOLDEN_HASH, " preservation=PASS re-sign=PASS")

func dependencies_violate(migration: String, integrity: String) -> bool:
	return migration.contains("save_service.gd") or integrity.contains("save_service.gd") or integrity.contains("migration_registry.gd")

func test_dependencies() -> void:
	var migration: String = FileAccess.get_file_as_string("res://persistence/migrations/migration_registry.gd")
	var integrity: String = FileAccess.get_file_as_string("res://persistence/integrity.gd")
	var save: String = FileAccess.get_file_as_string("res://persistence/save_service.gd")
	check(not dependencies_violate(migration, integrity), "integrity dependency direction")
	check(save.contains('preload("res://persistence/integrity.gd")') and migration.contains('preload("res://persistence/integrity.gd")') and integrity.contains('preload("res://persistence/codecs/canonical_json.gd")'), "required dependency edges present")
	check(dependencies_violate(migration + 'preload("res://persistence/save_service.gd")', integrity), "negative control migration->save")
	check(dependencies_violate(migration, integrity + 'preload("res://persistence/migrations/migration_registry.gd")'), "negative control integrity->migration")
	check(dependencies_violate(migration, integrity + 'preload("res://persistence/save_service.gd")'), "negative control integrity->save")
	var graph: Dictionary = {}
	for module: String in ["core", "domain", "events", "app", "persistence"]:
		dependency_graph("res://" + module, graph)
	var any_cycle: bool = false
	for path: String in graph:
		any_cycle = any_cycle or cyclic(graph, path, {}, {})
	check(not any_cycle, "production preload graph has no circular dependency")
	check(cyclic({"a": ["b"], "b": ["a"]}, "a", {}, {}), "cycle detector negative control")
	check(graph["res://persistence/integrity.gd"] == ["res://persistence/codecs/canonical_json.gd"], "integrity depends only on canonical codec")
	print("DEPENDENCIES save/migration -> integrity -> canonical codec; reverse-edge negative controls PASS")

func dependency_graph(path: String, graph: Dictionary) -> void:
	var directory := DirAccess.open(path)
	var regex := RegEx.new()
	regex.compile('(?:preload|load)\\("(res://[^" ]+)"\\)')
	for file: String in directory.get_files():
		if not file.ends_with(".gd"):
			continue
		var full: String = path.path_join(file)
		graph[full] = []
		for found: RegExMatch in regex.search_all(FileAccess.get_file_as_string(full)):
			graph[full].append(found.get_string(1))
	for folder: String in directory.get_directories():
		dependency_graph(path.path_join(folder), graph)

func cyclic(graph: Dictionary, path: String, visiting: Dictionary, done: Dictionary) -> bool:
	if visiting.has(path):
		return true
	if done.has(path):
		return false
	visiting[path] = true
	for dependency: String in graph.get(path, []):
		if cyclic(graph, dependency, visiting, done):
			return true
	visiting.erase(path)
	done[path] = true
	return false
