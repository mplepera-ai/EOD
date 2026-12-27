extends RefCounted
## Internal transition proof, never used for external snapshots.
## Unchanged identity/meaning/spatial structure preserves historical references.
const V = preload("res://persistence/snapshots/validation.gd")
const Legacy = preload("res://persistence/snapshots/schema1_snapshot.gd")
const Human = preload("res://domain/humans/human_schema.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const IMMUTABLE_SCALAR_FIELDS: Array = ["id", "name_seed", "birth_tick", "body_profile", "household_id", "settlement_id", "alive"]
const IMMUTABLE_SHARED_FIELDS: Array = ["health", "traits", "memory_ids", "beliefs"]
const NEED_DRIFTS: Array = [220, 160, 0, 25, 0]
# Preserved public test seam from Pass A3/A4.
const IMMUTABLE_VILLAGER_FIELDS: Array = ["id", "name_seed", "birth_tick", "body_profile", "household_id",
	"settlement_id", "alive", "health", "traits", "memory_ids", "beliefs"]

static func _same_transaction_data(actual: Variant, expected: Variant) -> bool:
	# Cadence candidates deliberately share only fields that maintenance treats as
	# read-only. Identity is exact equality; other values retain the strict typed walk.
	if typeof(actual) != typeof(expected): return false
	if actual is Dictionary:
		if is_same(actual, expected): return true
		if actual.size() != expected.size(): return false
		for key: Variant in expected:
			if not actual.has(key) or not _same_transaction_data(actual[key], expected[key]): return false
		return true
	if actual is Array:
		if is_same(actual, expected): return true
		if actual.size() != expected.size(): return false
		for i: int in range(actual.size()):
			if not _same_transaction_data(actual[i], expected[i]): return false
		return true
	return actual == expected

static func _valid_rng_states(states: Variant) -> bool:
	if not states is Dictionary: return false
	for key: Variant in states:
		if not key is String or key.is_empty(): return false
		var stream: Variant = states[key]
		if not V.exact(stream, ["seed", "state"]) or not stream.seed is int or not stream.state is int: return false
	return true

static func _maintenance_header(before_world: RefCounted, after_world: RefCounted) -> int:
	# Validate top-level ownership once. Specialized validators combine each
	# villager's structural and semantic checks in their ordered pass below.
	if not is_same(after_world._maintenance_source, before_world): return -1
	if after_world.world_id != before_world.world_id or after_world.seed != before_world.seed: return -1
	if after_world.entity_allocator.next_value() != before_world.entity_allocator.next_value(): return -1
	if after_world._identities != before_world._identities or is_same(after_world._identities, before_world._identities): return -1
	var before_tick: int = before_world.clock.tick()
	var after_tick: int = after_world.clock.tick()
	if after_tick < before_tick: return -1
	@warning_ignore("integer_division")
	var boundaries: int = after_tick / Config.CADENCE - before_tick / Config.CADENCE
	if boundaries <= 0 or not _valid_rng_states(after_world.rng.snapshot()): return -1
	if not is_same(after_world.spatial._state, before_world.spatial._state): return -1
	var before_stores: Dictionary = before_world.humans._stores
	var after_stores: Dictionary = after_world.humans._stores
	if is_same(after_stores, before_stores): return -1
	for store: String in ["settlements", "households", "memories"]:
		if not is_same(after_stores[store], before_stores[store]): return -1
	if is_same(after_stores.villagers, before_stores.villagers): return -1
	if after_stores.villagers.size() != before_stores.villagers.size(): return -1
	return boundaries

static func _valid_owned_villager(before: Dictionary, after: Variant, after_tick: int) -> bool:
	if not after is Dictionary or is_same(after, before) or not _exact_villager(after): return false
	for key: String in IMMUTABLE_SCALAR_FIELDS:
		if typeof(after[key]) != typeof(before[key]) or after[key] != before[key]: return false
	for key: String in IMMUTABLE_SHARED_FIELDS:
		if not is_same(after[key], before[key]): return false
	if is_same(after.needs, before.needs) or not _exact_needs(after.needs): return false
	if before.current_intent is Dictionary and not is_same(after.current_intent, before.current_intent) and after.current_intent == before.current_intent:
		return false
	return Fixed.age_ticks(after_tick, after.birth_tick).ok

static func _exact_villager(value: Dictionary) -> bool:
	return value.size() == 13 and value.has("id") and value.has("name_seed") and value.has("birth_tick") \
		and value.has("body_profile") and value.has("household_id") and value.has("settlement_id") \
		and value.has("alive") and value.has("health") and value.has("needs") and value.has("traits") \
		and value.has("current_intent") and value.has("memory_ids") and value.has("beliefs")

static func _exact_needs(value: Variant) -> bool:
	return value is Dictionary and value.size() == 5 and value.has("hunger_bps") and value.has("energy_bps") \
		and value.has("safety_bps") and value.has("social_bps") and value.has("health_bps")

static func _maintenance_ids(before_villagers: Dictionary, after_world: RefCounted) -> Array:
	var ids: Array = after_world.humans._maintenance_ids
	if ids.size() != before_villagers.size(): return []
	var previous: int = 0
	for id: Variant in ids:
		if not id is int or id <= previous or not before_villagers.has(id): return []
		previous = id
	return ids

static func _same_unchanged_intent(before: Variant, after: Variant) -> bool:
	if typeof(after) != typeof(before): return false
	if after is Dictionary: return is_same(after, before)
	return after == before

static func _valid_fork_prefix(prefix: RefCounted, staged: RefCounted) -> bool:
	if staged._tail.is_read_only() or staged._tail_lookup.is_read_only(): return false
	return staged._deferred_index and is_same(staged._base_index, prefix._index) \
		and is_same(staged._index, prefix._index) and staged._base_next == prefix.next_id() \
		and staged._height == prefix._height

static func valid_no_event_maintenance(before_world: RefCounted, after_world: RefCounted, prefix: RefCounted, staged: RefCounted) -> bool:
	# Complete mutation surface for an event-free HumanMaintenance.step transaction:
	# clock.tick, RNG stream state, and each villager's needs/current_intent. With no
	# staged event, current_intent must remain identical and needs must equal exact drift.
	if not _valid_fork_prefix(prefix, staged): return false
	if not staged._tail.is_empty() or not staged._tail_lookup.is_empty(): return false
	if staged.next_id() != prefix.next_id() or staged._count != prefix._count: return false
	if staged._last_tick != prefix._last_tick or staged._height != prefix._height: return false
	if not is_same(staged._latest, prefix._latest) or not staged._latest.is_read_only(): return false
	var boundaries: int = _maintenance_header(before_world, after_world)
	if boundaries <= 0: return false
	var after_tick: int = after_world.clock.tick()
	var before_stores: Dictionary = before_world.humans._stores
	var after_stores: Dictionary = after_world.humans._stores
	var ids: Array = _maintenance_ids(before_stores.villagers, after_world)
	if ids.is_empty() and not before_stores.villagers.is_empty(): return false
	for id: int in ids:
		if not after_stores.villagers.has(id): return false
		var before: Dictionary = before_stores.villagers[id]
		var after_value: Variant = after_stores.villagers[id]
		if not _valid_owned_villager(before, after_value, after_tick): return false
		var after: Dictionary = after_value
		var expected_hunger: int = mini(10000, before.needs.hunger_bps + 220 * boundaries)
		var expected_energy: int = mini(10000, before.needs.energy_bps + 160 * boundaries)
		var expected_social: int = mini(10000, before.needs.social_bps + 25 * boundaries)
		if not after.needs.hunger_bps is int or after.needs.hunger_bps != expected_hunger: return false
		if not after.needs.energy_bps is int or after.needs.energy_bps != expected_energy: return false
		if not after.needs.social_bps is int or after.needs.social_bps != expected_social: return false
		if not after.needs.safety_bps is int or after.needs.safety_bps != before.needs.safety_bps: return false
		if not after.needs.health_bps is int or after.needs.health_bps != after.health.acute_urgency_bps: return false
		if Config.crosses_band(before.needs.hunger_bps, expected_hunger): return false
		if Config.crosses_band(before.needs.energy_bps, expected_energy): return false
		if Config.crosses_band(before.needs.social_bps, expected_social): return false
		if Config.crosses_band(before.needs.safety_bps, after.needs.safety_bps): return false
		if Config.crosses_band(before.needs.health_bps, after.needs.health_bps): return false
		if not _same_unchanged_intent(before.current_intent, after.current_intent): return false
	return true

static func is_threshold_only_maintenance(before_world: RefCounted, after_world: RefCounted, prefix: RefCounted, staged: RefCounted) -> bool:
	if staged._tail.is_empty(): return false
	for event: Variant in staged._tail:
		if not event is Dictionary or not event.get("event_type") is String or not event.get("source_system") is String: return false
		if event.event_type != "human.need_threshold_crossed" or event.get("source_system") != "human.maintenance":
			return false
	return true

static func _threshold_template() -> Dictionary:
	var delta: Dictionary = {"before": 0, "after": 0}
	return {"event": {"event_type": "human.need_threshold_crossed", "tick": 0, "location": {}, "actors": [0],
		"targets": [], "source_system": "human.maintenance", "initiating_command": "human_update", "parent_event_ids": [],
		"facts": {"need_key": "hunger_bps", "old_value": 0, "new_value": 0, "old_band": "low", "new_band": "low"},
		"state_deltas": {"hunger_bps": delta}, "importance": "notable",
		"retention_policy": "full", "tags": ["human"], "event_id": 0}, "delta": delta}

static func _threshold_event(event: Dictionary, template: Dictionary, event_id: int, tick: int, actor: int, key: String, old_value: int, new_value: int) -> bool:
	# Reuse one mutable expected shape for the entire validation pass. Native deep
	# equality proved faster than scripted field checks while avoiding per-event shape allocation.
	var expected: Dictionary = template.event
	expected.tick = tick
	expected.actors[0] = actor
	expected.event_id = event_id
	expected.facts.need_key = key
	expected.facts.old_value = old_value
	expected.facts.new_value = new_value
	expected.facts.old_band = Config.band(old_value)
	expected.facts.new_band = Config.band(new_value)
	var deltas: Dictionary = expected.state_deltas
	if not deltas.has(key):
		deltas.clear()
		deltas[key] = template.delta
	template.delta.before = old_value
	template.delta.after = new_value
	# Native equality proves the complete fixed shape, but says nothing about
	# ownership. These are all containers in a cadence threshold record.
	if event != expected or not event.facts.need_key is String or not event.state_deltas.keys()[0] is String: return false
	return event.is_read_only() and event.actors.is_read_only() and event.targets.is_read_only() \
		and event.location.is_read_only() and event.parent_event_ids.is_read_only() and event.tags.is_read_only() \
		and event.facts.is_read_only() and event.state_deltas.is_read_only() and event.state_deltas[key].is_read_only()

static func _valid_latest_overlay(prefix: Dictionary, actual: Dictionary, updates: Dictionary) -> bool:
	if updates.is_empty(): return is_same(actual, prefix) and actual.is_read_only()
	# finish_tick freezes a writable root and the touched actor dictionaries.
	# A shallow-frozen replacement would bypass that recursive freeze.
	if actual.is_read_only() or is_same(actual, prefix): return false
	var expected_count := prefix.size()
	for actor: int in updates:
		if not prefix.has(actor): expected_count += 1
	if actual.size() != expected_count: return false
	for actor: Variant in actual:
		if not actor is int or not actual[actor] is Dictionary: return false
		var current: Dictionary = actual[actor]
		if not updates.has(actor):
			if not prefix.has(actor) or not is_same(current, prefix[actor]): return false
			continue
		var prior: Dictionary = prefix.get(actor, {})
		if is_same(current, prior): return false
		var changes: Dictionary = updates[actor]
		var expected_size := prior.size()
		for key: String in changes:
			if not prior.has(key): expected_size += 1
		if current.size() != expected_size: return false
		# Godot treats StringName keys as String equivalents and integral
		# floats as equal to ints. Check actual types before comparing values.
		for key: Variant in current:
			if not key is String: return false
			var value: Variant = current[key]
			if not value is int or value != changes.get(key, prior.get(key)): return false
	return true

static func _frozen_tree(value: Variant, depth: int = 0) -> bool:
	if depth > 32: return false
	if value is Dictionary or value is Array:
		if not value.is_read_only(): return false
		for child: Variant in (value.values() if value is Dictionary else value):
			if not _frozen_tree(child, depth + 1): return false
	return true

static func valid_threshold_only_maintenance(before_world: RefCounted, after_world: RefCounted, prefix: RefCounted, staged: RefCounted) -> bool:
	if not _valid_fork_prefix(prefix, staged): return false
	var boundaries: int = _maintenance_header(before_world, after_world)
	if boundaries <= 0 or staged._tail.is_empty(): return false
	if staged._tail_lookup.size() != staged._tail.size(): return false
	var prefix_next: int = prefix.next_id()
	if staged.next_id() != prefix_next + staged._tail.size(): return false
	if staged._count != prefix._count + staged._tail.size(): return false
	var before_tick: int = before_world.clock.tick()
	@warning_ignore("integer_division")
	var first_tick: int = (before_tick / Config.CADENCE + 1) * Config.CADENCE
	var before_villagers: Dictionary = before_world.humans._stores.villagers
	var after_villagers: Dictionary = after_world.humans._stores.villagers
	var ids: Array = _maintenance_ids(before_villagers, after_world)
	if ids.is_empty() and not before_villagers.is_empty(): return false
	return _valid_cadence_tail(ids, before_villagers, after_villagers, first_tick, boundaries,
		after_world.clock.tick(), prefix, staged, false)

# Replay only the current boundaries, in step() order. Each actor emits its
# crossings before its optional decision. Decisions consume IDs but never
# replace latest causes. Generic records have already passed shape validation.
static func _valid_cadence_tail(ids: Array, before_villagers: Dictionary, after_villagers: Dictionary,
		first_tick: int, boundaries: int, after_tick: int, prefix: RefCounted, staged: RefCounted, mixed: bool) -> bool:
	var prefix_next: int = prefix.next_id()
	var event_index: int = 0
	var latest_updates: Dictionary = {}
	var event_template: Dictionary = _threshold_template()
	for boundary: int in range(boundaries):
		var tick: int = first_tick + boundary * Config.CADENCE
		for id: int in ids:
			if not after_villagers.has(id): return false
			var before: Dictionary = before_villagers[id]
			var after_value: Variant = after_villagers[id]
			if boundary == 0:
				if not _valid_owned_villager(before, after_value, after_tick): return false
			var after: Dictionary = after_value
			if boundary == 0 and not mixed:
				if not _same_unchanged_intent(before.current_intent, after.current_intent): return false
			for need_index: int in range(5):
				var key: String = Human.NEEDS[need_index]
				var old_value: int
				var new_value: int
				if key == "health_bps":
					old_value = before.needs[key] if boundary == 0 else before.health.acute_urgency_bps
					new_value = before.health.acute_urgency_bps
				else:
					var drift: int = NEED_DRIFTS[need_index]
					old_value = mini(10000, before.needs[key] + drift * boundary)
					new_value = mini(10000, before.needs[key] + drift * (boundary + 1))
				if boundary == boundaries - 1 and (not after.needs[key] is int or after.needs[key] != new_value): return false
				if not Config.crosses_band(old_value, new_value): continue
				if event_index >= staged._tail.size(): return false
				if not staged._tail[event_index] is Dictionary: return false
				var event: Dictionary = staged._tail[event_index]
				var expected_id: int = prefix_next + event_index
				if not _threshold_event(event, event_template, expected_id, tick, id, key, old_value, new_value): return false
				if not staged._tail_lookup.has(expected_id) or not is_same(event, staged._tail_lookup[expected_id]): return false
				# Deferred _record() is exactly the tail lookup just proven above.
				if not latest_updates.has(id): latest_updates[id] = {}
				latest_updates[id][key] = expected_id
				event_index += 1
			if mixed and event_index < staged._tail.size():
				var decision: Dictionary = staged._tail[event_index]
				if decision.source_system != "human.utility" or decision.tick != tick or decision.actors != [id]: continue
				var causes: Dictionary = prefix._latest.get(id, {}).duplicate()
				if latest_updates.has(id): causes.merge(latest_updates[id], true)
				var parents := causes.values()
				parents.sort()
				if decision.parent_event_ids != parents: return false
				event_index += 1
	if event_index != staged._tail.size(): return false
	if not _valid_latest_overlay(prefix._latest, staged._latest, latest_updates): return false
	if staged._last_tick != staged._tail[-1].tick: return false
	return true

static func valid(before: Dictionary, after: Dictionary, prefix: RefCounted, staged: RefCounted) -> bool:
	if not _valid_fork_prefix(prefix, staged) or staged._tail.is_empty(): return false
	if staged._tail_lookup.size() != staged._tail.size(): return false
	if not V.exact(after, before.keys()) or not after.tick is int or after.tick < before.tick: return false
	for key: String in before:
		if key not in ["tick", "rng_streams", "villagers"] and not _same_transaction_data(before[key], after[key]): return false
	var core: Dictionary = {}
	for key: String in ["world_id", "seed", "tick", "entity_next", "identities", "rng_streams"]: core[key] = after[key]
	if not Legacy.valid_snapshot({"world": core, "ledger": {"event_next": 1, "events": [], "edges": []}}): return false
	if not after.villagers is Array or after.villagers.size() != before.villagers.size(): return false
	var villagers: Dictionary = {}
	var prior: Dictionary = {}
	var refs: Dictionary = {}
	var unchanged_intents: Dictionary = {}
	for i: int in range(after.villagers.size()):
		var v: Variant = after.villagers[i]
		if not Human.exact(v, Human.VILLAGER): return false
		for key: String in Human.VILLAGER:
			if key not in ["needs", "current_intent"] and not _same_transaction_data(v[key], before.villagers[i][key]): return false
		# All other human fields/stores are identical to the already-valid world.
		# Recheck only the changed values and relationships, including their types.
		if not Fixed.age_ticks(after.tick, v.birth_tick).ok: return false
		if not Human.normalized(v.needs, Human.NEEDS) or v.needs.health_bps != v.health.acute_urgency_bps: return false
		var intent_unchanged: bool = _same_transaction_data(v.current_intent, before.villagers[i].current_intent)
		unchanged_intents[v.id] = intent_unchanged
		if not intent_unchanged and (not V.data_only(v.current_intent, 4) or not _frozen_tree(v.current_intent)): return false
		villagers[v.id] = v
		prior[v.id] = before.villagers[i]
		if not intent_unchanged and v.current_intent is Dictionary and v.current_intent.get("decision_event_id") is int: refs[v.current_intent.decision_event_id] = true
	# Tail records are recursively read-only; validation never needs mutable copies.
	var tail: Array = staged._tail
	var previous_id: int = prefix.next_id() - 1
	var previous_tick: int = prefix._last_tick
	var available: Dictionary = {}
	for event: Variant in tail:
		if not event is Dictionary: return false
		if not event.get("event_id") is int or event.event_id != previous_id + 1: return false
		if not event.get("tick") is int or event.tick < previous_tick or event.tick > after.tick: return false
		if not event.get("source_system") is String or not V.data_only(event, 3): return false
		if not is_same(event, staged._tail_lookup.get(event.event_id)): return false
		if event.source_system == "human.utility":
			var draft: Dictionary = event.duplicate()
			draft.erase("event_id")
			if not Legacy.event_shape(draft) or not _frozen_tree(event): return false
			for id: int in event.actors + event.targets:
				if id != after.world_id and id not in after.identities: return false
			for id: int in event.parent_event_ids:
				if not available.has(id) and prefix._record(id).is_empty(): return false
			var input: Variant = event.facts.get("input")
			if not input is Dictionary: return false
			var old: Variant = input.get("previous_intent")
			if old is Dictionary and old.get("decision_event_id") is int: refs[old.decision_event_id] = true
		elif event.source_system != "human.maintenance": return false
		available[event.event_id] = event
		previous_id = event.event_id; previous_tick = event.tick
	if staged.next_id() != previous_id + 1 or staged._count != prefix._count + tail.size(): return false
	# Prove the entire threshold shape (including the ordered villager,
	# empty targets and parents) before resolving any intent references.
	# Only variable-shape decisions need a separate draft and schema walk.
	@warning_ignore("integer_division")
	var first_tick: int = (before.tick / Config.CADENCE + 1) * Config.CADENCE
	@warning_ignore("integer_division")
	var boundaries: int = after.tick / Config.CADENCE - before.tick / Config.CADENCE
	if boundaries <= 0: return false
	if not _valid_cadence_tail(prior.keys(), prior, villagers, first_tick, boundaries, after.tick, prefix, staged, true): return false
	for id: int in refs:
		var record: Dictionary = staged._record(id)
		if not record.is_empty(): available[id] = record
	for villager: Dictionary in after.villagers:
		# An identical intent was valid in the accepted immutable before image. Time
		# only advances here, so its bounds and references remain valid unchanged.
		if not unchanged_intents[villager.id] and not Human.valid_intent(villager.current_intent, villager.id, after.tick, villagers, available): return false
	for event: Dictionary in tail:
		if event.source_system == "human.utility" and not V.valid_decision(event, event.event_id, villagers, available): return false
	return true
