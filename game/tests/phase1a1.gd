extends RefCounted
const Session = preload("res://app/bootstrap/world_session.gd")
const Schema = preload("res://domain/spatial/spatial_schema.gd")
const Queries = preload("res://simulation/spatial/spatial_queries.gd")
const Scenario = preload("res://tests/fixtures/meaning_scenario.gd")
const Save = preload("res://persistence/save_service.gd")
const Integrity = preload("res://persistence/integrity.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Old = preload("res://persistence/snapshots/schema2_envelope.gd")
const Boundary = preload("res://tests/boundary_scan.gd")
const GOLDEN_HASH: String = "fc417cd5d1737cc0ebd313684a01a5d54a759443fd04e9d3d13f6c0e6797770c"
var t: SceneTree

func _init(runner: SceneTree) -> void:
	t = runner

func check(ok: bool, label: String) -> void:
	t.check(ok, label)

func island() -> Dictionary:
	return {"width_cm": 16000, "depth_cm": 16000, "cell_size_cm": 100, "origin": "center_xz"}

func site(x: int = 0) -> Dictionary:
	return {"site_type": "anchor", "center_x_cm": x, "center_z_cm": 0, "radius_cm": 1000, "tags": ["public", "test"]}

func object_fields() -> Dictionary:
	return {"object_type": "stone", "x_cm": 300, "z_cm": 400, "state": "stationary", "movable": true}

func fixture(population: int = 2, households: int = 1) -> Dictionary:
	var result: Dictionary = Scenario.create(population, households)
	var s: RefCounted = result.session
	result.island_id = s.register_island(island())
	result.site_id = s.register_site(site())
	result.second_site_id = s.register_site(site(2000))
	result.object_id = s.register_world_object(object_fields())
	var villagers: Array = s.snapshot().world.villagers
	villagers.reverse() # Registration order is deliberately not persisted order.
	for v: Dictionary in villagers:
		s.register_spatial_presence({"entity_id": v.id, "x_cm": 0, "z_cm": 0, "site_id": result.site_id, "state": "stationary"})
	return result

func reject(s: RefCounted, candidate: Dictionary, label: String) -> void:
	var before: Dictionary = s.snapshot()
	check(not s.restore_candidate(candidate) and s.snapshot() == before, "spatial atomic restore rejection: " + label)
	var save := Save.new("test")
	check(not save.validate(Integrity.sign_envelope(save.make_envelope(candidate))).ok, "signed malformed spatial snapshot rejected: " + label)

func test_registration() -> void:
	var empty := Session.new(123)
	check(empty.snapshot().world.spatial == Schema.empty(), "generic new world has no scenario content")
	var before: Dictionary = empty.snapshot()
	check(empty.register_site(site()) == 0 and empty.snapshot() == before, "site before island rolls back allocator")
	check(empty.register_world_object(object_fields()) == 0 and empty.snapshot() == before, "object before island rolls back allocator")
	var f: Dictionary = fixture()
	var s: RefCounted = f.session
	check(f.island_id > 0 and f.site_id > f.island_id and f.second_site_id > f.site_id and f.object_id > f.second_site_id, "spatial records share global monotonic EntityId allocator")
	check(s.read_spatial("island").island_id == f.island_id and s.read_spatial("sites", f.site_id).site_type == "anchor", "authoritative island and site reads")
	check(s.snapshot().world.spatial.presences.size() == 3 and s.snapshot().world.spatial.objects.size() == 1, "villager and object presence retained")
	var record: Dictionary = s.read_spatial("sites", f.site_id)
	record.tags.clear()
	check(s.read_spatial("sites", f.site_id).tags == ["public", "test"], "nested site read detached")
	var detached: Dictionary = s.snapshot()
	detached.world.spatial.presences.clear()
	check(s.snapshot().world.spatial.presences.size() == 3, "spatial snapshot detached")
	before = s.snapshot()
	check(s.register_island(island()) == 0 and s.snapshot() == before, "second island forbidden atomically")
	check(not s.register_spatial_presence(s.read_spatial("presences", 4)) and s.snapshot() == before, "duplicate presence rejected without mutation")
	for field: String in ["width_cm", "depth_cm", "cell_size_cm"]:
		for value: Variant in [true, false, 100.0, "100", null, 0, -1, Schema.MAX_CM + 1]:
			var fresh := Session.new()
			var old: Dictionary = fresh.snapshot()
			var invalid: Dictionary = island()
			invalid[field] = value
			check(fresh.register_island(invalid) == 0 and fresh.snapshot() == old, "strict island registration " + field)
	for field: String in ["x_cm", "z_cm", "movable"]:
		var invalid: Dictionary = object_fields()
		invalid[field] = 1 if field == "movable" else true
		check(s.register_world_object(invalid) == 0 and s.snapshot() == before, "strict object registration " + field)
	var invalid_presence: Dictionary = s.read_spatial("presences", 4)
	invalid_presence.entity_id = 4.0
	check(not s.register_spatial_presence(invalid_presence) and s.snapshot() == before, "public presence ID coercion rejected")
	check(s.read_spatial("unknown", 4).is_empty() and s.read_spatial("sites", 999).is_empty(), "missing records return detached empty result")

func test_queries() -> void:
	var f: Dictionary = fixture()
	var s: RefCounted = f.session
	var before: Dictionary = s.snapshot()
	check(s.spatial_distance_squared(4, f.object_id) == {"ok": true, "distance_squared_cm2": 250000}, "integer Pythagorean distance")
	check(s.spatial_distance_squared(f.object_id, 4) == s.spatial_distance_squared(4, f.object_id), "distance symmetric")
	check(s.spatial_distance_squared(4, 4).distance_squared_cm2 == 0, "self distance zero")
	check(s.spatial_within_radius(0, 0, 499) == [4, 5], "radius excludes outside object")
	check(s.spatial_within_radius(0, 0, 500) == [4, 5, f.object_id], "radius includes exact boundary in EntityId order")
	check(s.spatial_within_radius(0, 0, 0) == [4, 5], "zero radius includes coincident villagers")
	check(s.spatial_at_site(f.site_id) == [4, 5] and s.spatial_at_site(0).is_empty(), "membership uses explicit nonzero site ID")
	check(s.spatial_containing_sites(1000, 0) == [f.site_id, f.second_site_id], "overlapping site boundaries sorted by site ID")
	check(s.spatial_containing_sites(-1001, 0).is_empty(), "outside site circle excluded")
	for bad: Variant in [true, false, 0.0, "0", null, 9223372036854775807]:
		check(s.spatial_within_radius(bad, 0, 100).is_empty(), "query strict bounded x")
		check(s.spatial_within_radius(0, bad, 100).is_empty(), "query strict bounded z")
		check(s.spatial_within_radius(0, 0, bad).is_empty(), "query strict bounded radius")
		check(s.spatial_at_site(bad).is_empty() and not s.spatial_distance_squared(bad, 4).ok, "query strict ID")
	check(not s.spatial_distance_squared(999, 4).ok and s.spatial_at_site(999).is_empty(), "queries reject unlocated identity")
	check(s.snapshot() == before, "queries consume no IDs ticks RNG or state")
	var broad := Session.new()
	var extent: Dictionary = island()
	extent.width_cm = Schema.MAX_CM
	extent.depth_cm = Schema.MAX_CM
	check(broad.register_island(extent) > 0, "maximum safe coordinate extent")
	var a: Dictionary = object_fields()
	a.x_cm = -500000
	a.z_cm = -500000
	var b: Dictionary = a.duplicate(true)
	b.x_cm = 500000
	b.z_cm = 500000
	var first: int = broad.register_world_object(a)
	var second: int = broad.register_world_object(b)
	check(first > 0 and second > 0 and broad.spatial_distance_squared(first, second).distance_squared_cm2 == 2000000000000, "extreme signed squared distance does not overflow")

func test_validation() -> void:
	var f: Dictionary = fixture()
	var s: RefCounted = f.session
	var clean: Dictionary = s.snapshot()
	var specs: Array = [["island", ["island_id", "width_cm", "depth_cm", "cell_size_cm"]], ["sites", ["site_id", "center_x_cm", "center_z_cm", "radius_cm"]], ["presences", ["entity_id", "x_cm", "z_cm", "site_id"]], ["objects", ["entity_id", "x_cm", "z_cm"]]]
	for spec: Array in specs:
		for field: String in spec[1]:
			for value: Variant in [true, false, 0.0, 1.0, "1", null, 9223372036854775807]:
				var bad: Dictionary = clean.duplicate(true)
				var record: Dictionary = bad.world.spatial.island if spec[0] == "island" else bad.world.spatial[spec[0]][0]
				record[field] = value
				reject(s, bad, spec[0] + "." + field + " wrong type/range")
	for mode: String in ["missing", "extra", "no_island", "duplicate_site", "duplicate_object", "duplicate_presence", "site_order", "presence_order", "island_dangling", "site_dangling", "object_dangling", "presence_dangling", "site_ref", "human_alias", "island_alias", "site_alias", "object_position", "object_state", "object_no_presence", "out_of_bounds", "site_outside", "presence_outside_site", "negative_radius", "odd_extent", "grid_division", "origin", "tags_order", "tags_duplicate", "bad_tags", "empty_state", "bad_movable", "malformed_store", "malformed_record"]:
		var bad: Dictionary = clean.duplicate(true)
		var sp: Dictionary = bad.world.spatial
		match mode:
			"missing": bad.world.erase("spatial")
			"extra": sp.environment_cells = []
			"no_island": sp.island = null
			"duplicate_site": sp.sites.append(sp.sites[0].duplicate(true))
			"duplicate_object": sp.objects.append(sp.objects[0].duplicate(true))
			"duplicate_presence": sp.presences.append(sp.presences[0].duplicate(true))
			"site_order": sp.sites.reverse()
			"presence_order": sp.presences.reverse()
			"island_dangling": sp.island.island_id = 999
			"site_dangling": sp.sites[0].site_id = 999
			"object_dangling": sp.objects[0].entity_id = 999
			"presence_dangling": sp.presences[0].entity_id = 999
			"site_ref": sp.presences[0].site_id = 999
			"human_alias": sp.island.island_id = 4
			"island_alias": sp.sites[0].site_id = sp.island.island_id
			"site_alias": sp.objects[0].entity_id = sp.sites[0].site_id
			"object_position": sp.objects[0].x_cm += 1
			"object_state": sp.objects[0].state = "other"
			"object_no_presence": sp.presences.pop_back()
			"out_of_bounds": sp.presences[0].x_cm = 8001
			"site_outside": sp.sites[0].center_x_cm = 7500
			"presence_outside_site": sp.presences[0].x_cm = 1001
			"negative_radius": sp.sites[0].radius_cm = -1
			"odd_extent": sp.island.width_cm = 15999
			"grid_division": sp.island.cell_size_cm = 101
			"origin": sp.island.origin = "other"
			"tags_order": sp.sites[0].tags.reverse()
			"tags_duplicate": sp.sites[0].tags = ["same", "same"]
			"bad_tags": sp.sites[0].tags = [true]
			"empty_state": sp.presences[0].state = ""
			"bad_movable": sp.objects[0].movable = 1
			"malformed_store": sp.objects = {}
			"malformed_record": sp.sites[0] = []
		reject(s, bad, mode)
	var invalid: Dictionary = clean.duplicate(true)
	invalid.world.spatial.island = 1
	reject(s, invalid, "malformed island scalar")
	test_belief_subject_collisions()

func test_migration() -> void:
	check(FileAccess.get_sha256("res://tests/fixtures/schema2_golden.json") == GOLDEN_HASH, "frozen real schema2 fixture hash")
	var raw: String = FileAccess.get_file_as_string("res://tests/fixtures/schema2_golden.json")
	var original: Dictionary = Codec.new().decode(raw)
	check(Old.valid(original), "historical source checksum and full semantics valid")
	var untouched: Dictionary = original.duplicate(true)
	var save := Save.new("test")
	var file := FileAccess.open(save.slot_path("p1_old"), FileAccess.WRITE)
	file.store_string(raw)
	file.close()
	var loaded: Dictionary = save.load_slot("p1_old", false)
	check(loaded.ok and loaded.envelope.schema_version == 3, "real schema2 disk save migrates to schema3")
	if not loaded.ok: return
	var expected: Dictionary = original.duplicate(true)
	expected.schema_version = 3
	expected.snapshot.world.spatial = Schema.empty()
	check(loaded.envelope == Integrity.sign_envelope(expected), "migration preserves every old field and metadata exactly")
	check(original == untouched and loaded.snapshot.world.spatial == Schema.empty(), "no source mutation or scenario population")
	check(Integrity.verify(loaded.envelope) and loaded.envelope.integrity != original.integrity, "migrated result re-signed")
	check(save.validate(loaded.envelope).envelope == loaded.envelope, "schema3 no-op does not re-sign or rewrite")
	var s := Session.new()
	check(s.restore_candidate(loaded.snapshot), "migrated meaning history restores")
	var other := Session.new()
	check(other.restore_candidate(loaded.snapshot), "deterministic migrated comparison installs")
	check(s.allocate_entity() == original.snapshot.world.entity_next and other.allocate_entity() == original.snapshot.world.entity_next, "migration preserves allocator continuation")
	check(s.draw_random("p1.migration") == other.draw_random("p1.migration") and s.advance_time(250) and other.advance_time(250) and s.snapshot() == other.snapshot(), "migrated human maintenance and RNG continuation")
	var live: Dictionary = s.snapshot()
	for mode: String in ["checksum", "human", "meaning", "utility", "extra_spatial", "counter", "metadata", "schema_bool", "schema_float"]:
		var bad: Dictionary = original.duplicate(true)
		match mode:
			"checksum": bad.snapshot.world.seed += 1
			"human": bad.snapshot.world.villagers[0].household_id = 999
			"meaning":
				for event: Dictionary in bad.snapshot.ledger.events:
					if event.event_type == "human.belief_updated":
						event.facts.new_values.trust_bps += 1
						break
			"utility":
				for event: Dictionary in bad.snapshot.ledger.events:
					if event.event_type == "human.decision":
						event.facts.selected_target = 999
						break
			"extra_spatial": bad.snapshot.world.spatial = Schema.empty()
			"counter": bad.snapshot.world.entity_next = 1
			"metadata": bad.sim_tick += 1
			"schema_bool": bad.schema_version = true
			"schema_float": bad.schema_version = 2.0
		if mode != "checksum": bad = Integrity.sign_envelope(bad)
		var before: Dictionary = bad.duplicate(true)
		var rejected: Dictionary = save.validate(bad)
		check(not rejected.ok and bad == before and s.snapshot() == live, "invalid old source rejected unchanged: " + mode)
	print("P1_MIGRATION schema2_sha256=", GOLDEN_HASH, " old_events=", original.snapshot.ledger.events.size(), " preservation=PASS empty_spatial=PASS re-sign=PASS")

func test_continuation() -> void:
	for population: int in [40, 100]:
		var f: Dictionary = fixture(population, 12 if population == 40 else 25)
		var s: RefCounted = f.session
		check(s.snapshot().world.spatial.presences.size() == population + 1, "all authored villagers spatially registered")
		var save := Save.new("test")
		var slot: String = "p1_spatial_" + str(population)
		var spatial: Dictionary = s.snapshot().world.spatial
		check(s.advance_time(30 * 2400), "spatial fixture retains 30-day human maintenance")
		check(s.snapshot().world.spatial == spatial, "ticks do not execute movement")
		var saved: Dictionary = save.save_snapshot(slot, s.snapshot())
		var loaded: Dictionary = save.load_slot(slot, false)
		var resumed := Session.new()
		check(saved.ok and loaded.ok and resumed.restore_candidate(loaded.snapshot) and resumed.snapshot() == s.snapshot(), "complete spatial disk roundtrip")
		for step: int in range(3):
			check(s.draw_random("p1.continuation") == resumed.draw_random("p1.continuation"), "spatial continuation named RNG")
			check(s.register_site(site(-2000 - step * 1000)) == resumed.register_site(site(-2000 - step * 1000)), "spatial continuation IDs")
			check(s.advance_time(240) and resumed.advance_time(240) and s.snapshot() == resumed.snapshot(), "spatial continuation full authoritative equality")
		check(s.spatial_within_radius(0, 0, 500) == resumed.spatial_within_radius(0, 0, 500), "spatial queries stable after reload")
		var encoded: String = Codec.new().encode(s.snapshot())
		var bytes: int = encoded.to_utf8_buffer().size()
		check(bytes < (2000000 if population == 40 else 5000000), "spatial standard/stress warning budget retained")
		check(bytes < (5000000 if population == 40 else 10000000), "spatial hard save budgets retained")
		print("P1_SPATIAL population=", population, " presences=", spatial.presences.size(), " bytes=", bytes, " events=", s.snapshot().ledger.events.size(), " digest=", encoded.sha256_text())

func dependency_violation(source: String, layer: String) -> bool:
	for prefix: String in ["res://presentation/", "res://app/", "res://persistence/", "res://events/"]:
		if source.contains(prefix): return true
	return layer == "domain" and source.contains("res://simulation/")

func test_dependencies() -> void:
	for layer: String in ["domain", "simulation"]:
		var path: String = "res://" + layer + "/spatial"
		check(Boundary.scan(path).violations.is_empty(), "spatial modules pure RefCounted without frame callbacks")
		var dir := DirAccess.open(path)
		for file: String in dir.get_files():
			if file.ends_with(".gd"):
				check(not dependency_violation(FileAccess.get_file_as_string(path.path_join(file)), layer), "spatial dependency direction " + file)
	for edge: String in ["res://presentation/", "res://app/", "res://persistence/", "res://events/", "res://simulation/"]:
		check(dependency_violation('preload("' + edge + 'fake.gd")', "domain"), "negative control forbidden spatial dependency " + edge)
	check(not dependency_violation('preload("res://domain/spatial/spatial_schema.gd")', "simulation"), "simulation to domain allowed")
	var migration: String = FileAccess.get_file_as_string("res://persistence/migrations/migration_registry.gd")
	check(migration.contains("schema2_envelope.gd") and migration.contains("spatial_schema.gd") and not migration.contains("world_session.gd") and not migration.contains("save_service.gd"), "migration uses schema/integrity without app/save cycle")
	check(t.renderable_nodes == 0 and int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) == t.initial_nodes, "spatial foundation creates no nodes")
	print("P1_DEPENDENCIES domain/spatial pure; simulation/spatial -> domain/spatial; migration -> frozen schema2 + spatial schema + integrity; negative controls PASS")

func test_belief_subject_collisions() -> void:
	var f: Dictionary = fixture()
	var s: RefCounted = f.session
	# Two current beliefs on the second villager exercise both nested traversals.
	var subjects: Array = [f.subject_id, s.allocate_entity()]
	for subject: int in subjects:
		var result: Dictionary = s.process_human_event(Scenario.actual(s), [5], [Scenario.perception()], [Scenario.candidate("subject", subject, 10000)])
		check(result.ok and result.observers[0].belief_updated_event_id > 0, "production meaning creates a real reserved-subject belief")
	var clean: Dictionary = s.snapshot()
	check(clean.world.villagers[0].beliefs.is_empty() and clean.world.villagers[1].beliefs.size() == 2, "subject reservations come from every villager and every belief")
	check(s.restore_candidate(clean) and s.snapshot() == clean, "non-aliasing belief/spatial state positive restore control")
	var save := Save.new("test")
	check(save.validate(save.make_envelope(clean)).ok, "non-aliasing belief/spatial state positive signed-save control")
	for subject: int in subjects:
		for kind: String in ["island", "site", "object"]:
			var bad: Dictionary = clean.duplicate(true)
			var spatial: Dictionary = bad.world.spatial
			match kind:
				"island": spatial.island.island_id = subject
				"site":
					spatial.sites[0].site_id = subject
					spatial.sites.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.site_id < b.site_id)
					for presence: Dictionary in spatial.presences:
						if presence.site_id == f.site_id: presence.site_id = subject
				"object":
					spatial.objects[0].entity_id = subject
					for presence: Dictionary in spatial.presences:
						if presence.entity_id == f.object_id: presence.entity_id = subject
					spatial.presences.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.entity_id < b.entity_id)
			# Preserve all non-spatial contracts, and repair ordering/reciprocity above
			# so the only new conflict is the currently referenced belief subject.
			var prior: Dictionary = save.make_envelope(bad)
			prior.schema_version = 2
			prior.snapshot.world.erase("spatial")
			check(Old.valid(Integrity.sign_envelope(prior)), "alias fixture retains valid historical human/meaning state: " + kind)
			reject(s, bad, "current belief subject aliases " + kind + " " + str(subject))
