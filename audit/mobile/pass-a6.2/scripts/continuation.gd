extends SceneTree
## Exercise persistence with non-empty RNG state, independent of the untouched benchmark.
const Starting = preload("res://app/gameplay/starting_island.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const POINTS := [0, 12, 144, 156, 192, 240, 276, 288, 600]

func _initialize() -> void:
	call_deferred("run")

func digest(value: Variant) -> String:
	var text := Codec.new().encode(value)
	assert(not text.is_empty())
	return text.sha256_text()

func typed(value: Variant) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(var_to_bytes(value))
	return hash.finish().hex_encode()

func sample(session: RefCounted) -> Dictionary:
	var s: Dictionary = session.snapshot()
	var latest: Dictionary = session._ledger.latest_causes()
	# The snapshot codec forbids integer dictionary keys. Independently rebuild
	# the map from ordered threshold events and compare exact Variant types.
	var rebuilt := {}
	for event: Dictionary in s.ledger.events:
		assert(event.event_id is int and event.event_id > 0)
		for parent: Variant in event.parent_event_ids:
			assert(parent is int and parent > 0 and parent < event.event_id)
		if event.event_type != "human.need_threshold_crossed": continue
		var actor: int = event.actors[0]
		if not rebuilt.has(actor): rebuilt[actor] = {}
		rebuilt[actor][event.facts.need_key] = event.event_id
	assert(var_to_bytes(latest) == var_to_bytes(rebuilt))
	assert(s.ledger.event_next == session._ledger.next_id())
	assert(s.world.entity_next == session._world.entity_allocator.next_value())
	var result := {"tick": s.world.tick, "snapshot": digest(s), "events": digest(s.ledger.events),
		"latest": typed(latest), "rng": typed(s.world.rng_streams), "count": s.ledger.events.size(),
		"event_next": s.ledger.event_next, "entity_next": s.world.entity_next, "draws": []}
	for name: String in ["audit", "control", "audit"]:
		result.draws.append(session.draw_random(name))
	return result

func run() -> void:
	var service := Save.new("test")
	var original: RefCounted = Starting.create()
	for name: String in ["audit", "control"]: assert(original.draw_random(name) >= 0)
	var trace := HashingContext.new()
	trace.start(HashingContext.HASH_SHA256)
	var prior := {}
	var prior_hash := ""
	var expected_latest := {}
	var seen := 0
	var restored := []
	for tick: int in range(601):
		if tick > 0: assert(original.advance_time(1))
		for other: RefCounted in restored: assert(other.advance_time(1))
		var ledger = original._ledger
		while seen < ledger.next_id()-1:
			seen += 1
			var event: Dictionary = ledger._record(seen)
			assert(event.is_read_only() and event.event_id is int and event.event_id == seen)
			assert(event.facts.is_read_only() and event.actors.is_read_only() and event.state_deltas.is_read_only())
			if event.event_type == "human.need_threshold_crossed":
				var actor: int = event.actors[0]
				if not expected_latest.has(actor): expected_latest[actor] = {}
				expected_latest[actor][event.facts.need_key] = seen
		assert(var_to_bytes(expected_latest) == var_to_bytes(ledger._latest))
		assert(ledger._index.is_read_only())
		if tick % 12 == 0:
			if prior.size() > 0: assert(typed(prior) == prior_hash)
			prior = ledger._index
			prior_hash = typed(prior)
		trace.update(var_to_bytes([tick, seen, ledger.next_id(), original._world.entity_allocator.next_value(),
			original._world.rng.snapshot(), ledger._latest]))
		if tick not in POINTS: continue
		if tick in [144, 192, 276, 288]:
			var slot := "continuation" + str(tick)
			assert(service.save_snapshot(slot, original.snapshot()).ok)
			var loaded: Dictionary = service.load_slot(slot, false)
			assert(loaded.ok)
			var session := Session.new()
			assert(session.restore_candidate(loaded.snapshot))
			restored.append(session)
		var expected := sample(original)
		for other: RefCounted in restored:
			assert(sample(other) == expected)
			assert(var_to_bytes(original._world.rng.snapshot()) == var_to_bytes(other._world.rng.snapshot()))
		print(JSON.stringify(expected))
	print("TRACE ", trace.finish().hex_encode())
	print("CONTINUATION_OK")
	quit()
