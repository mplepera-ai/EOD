extends RefCounted
## Strict Phase 0A schema: no implicit coercion or ignored fields.
const EVENT_KEYS: Array = ["event_type", "tick", "location", "actors", "targets", "source_system", "initiating_command", "parent_event_ids", "facts", "state_deltas", "importance", "retention_policy", "tags"]

static func exact(value: Variant, keys: Array) -> bool:
	if not value is Dictionary or value.size() != keys.size():
		return false
	for key: String in keys:
		if not value.has(key):
			return false
	return true

static func integer(value: Variant, minimum: int = 0) -> bool:
	return value is int and value >= minimum

static func data_only(value: Variant, depth: int = 0) -> bool:
	if depth > 32:
		return false
	if value == null or value is int or value is bool or value is String:
		return true
	if value is Array:
		for item: Variant in value:
			if not data_only(item, depth + 1):
				return false
		return true
	if value is Dictionary:
		for key: Variant in value:
			if (not key is String and not key is StringName) or str(key).begins_with("$") or not data_only(value[key], depth + 1):
				return false
		return true
	return false

static func unique_ids(value: Variant) -> bool:
	if not value is Array:
		return false
	var seen: Dictionary = {}
	for id: Variant in value:
		if not integer(id, 1) or seen.has(id):
			return false
		seen[id] = true
	return true

static func event_shape(draft: Dictionary) -> bool:
	if not exact(draft, EVENT_KEYS) or not data_only(draft):
		return false
	if not integer(draft.tick) or not draft.event_type is String or draft.event_type.is_empty():
		return false
	if not draft.source_system is String or draft.source_system.is_empty():
		return false
	if not draft.initiating_command is String:
		return false
	if not draft.location is Dictionary or not draft.facts is Dictionary or not draft.state_deltas is Dictionary:
		return false
	if not unique_ids(draft.actors) or not unique_ids(draft.targets) or not unique_ids(draft.parent_event_ids):
		return false
	if not draft.importance in ["ephemeral", "notable", "historical", "foundational"]:
		return false
	if not draft.retention_policy in ["full", "compactable", "aggregate_only"]:
		return false
	if not draft.tags is Array:
		return false
	for tag: Variant in draft.tags:
		if not tag is String:
			return false
	return true

static func valid_draft(draft: Dictionary, tick: int, world: RefCounted, ledger: RefCounted) -> bool:
	if not event_shape(draft) or draft.tick != tick:
		return false
	for id: int in draft.actors + draft.targets:
		if not world.has_identity(id):
			return false
	for id: int in draft.parent_event_ids:
		if ledger.event(id).is_empty():
			return false
	return true

static func valid_snapshot(data: Variant) -> bool:
	if not exact(data, ["world", "ledger"]) or not data_only(data):
		return false
	var world: Variant = data.world
	var ledger: Variant = data.ledger
	if not exact(world, ["world_id", "seed", "tick", "entity_next", "identities", "rng_streams"]):
		return false
	if not integer(world.world_id, 1) or not world.seed is int or not integer(world.tick):
		return false
	if not integer(world.entity_next, 1) or world.entity_next <= world.world_id or not unique_ids(world.identities):
		return false
	var identities: Dictionary = {world.world_id: true}
	for id: int in world.identities:
		if id >= world.entity_next or identities.has(id):
			return false
		identities[id] = true
	if not world.rng_streams is Dictionary:
		return false
	for key: Variant in world.rng_streams:
		if not key is String or key.is_empty():
			return false
		var stream: Variant = world.rng_streams[key]
		if not exact(stream, ["seed", "state"]) or not stream.seed is int or not stream.state is int:
			return false
	if not exact(ledger, ["event_next", "events", "edges"]) or not integer(ledger.event_next, 1):
		return false
	if not ledger.events is Array or not ledger.edges is Array:
		return false
	var events: Dictionary = {}
	var expected_edges: Array = []
	var last_id: int = 0
	var last_tick: int = 0
	for record: Variant in ledger.events:
		var keys: Array = EVENT_KEYS.duplicate()
		keys.append("event_id")
		if not exact(record, keys) or not integer(record.event_id, 1):
			return false
		var draft: Dictionary = record.duplicate(true)
		draft.erase("event_id")
		if not event_shape(draft) or record.event_id <= last_id or record.event_id >= ledger.event_next:
			return false
		if record.tick < last_tick or record.tick > world.tick:
			return false
		for id: int in record.actors + record.targets:
			if not identities.has(id):
				return false
		for parent: int in record.parent_event_ids:
			if not events.has(parent):
				return false
			expected_edges.append({"child_event_id": record.event_id, "parent_event_id": parent, "relation": "causes", "weight": 1})
		events[record.event_id] = true
		last_id = record.event_id
		last_tick = record.tick
	# Parent-before-child storage rejects cycles, dangling endpoints and duplicate edges.
	return ledger.edges == expected_edges
