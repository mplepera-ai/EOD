extends RefCounted
## Persistent radix index. Published nodes/records are recursively read-only.
const IdAllocator = preload("res://core/ids/id_allocator.gd")
const EMPTY_DICTIONARY: Dictionary = {}
const EMPTY_ARRAY: Array = []
const HUMAN_TAGS: Array = ["human"]
var _allocator: RefCounted = IdAllocator.new()
var _index: Dictionary = {}
var _latest: Dictionary = {}
var _tail: Array = []
var _base_next: int = 1
var _base_index: Dictionary = {}
var _last_tick: int = 0
var _count: int = 0
var _height: int = 0
var _tail_lookup: Dictionary = {}
var _deferred_index: bool = false

func _init() -> void: _index.make_read_only()

static func _freeze(value: Variant) -> void:
	if value is Dictionary:
		if value.is_read_only(): return
		for child: Variant in value.values(): _freeze(child)
		value.make_read_only()
	elif value is Array:
		if value.is_read_only(): return
		for child: Variant in value: _freeze(child)
		value.make_read_only()

static func _freeze_owned_threshold(record: Dictionary) -> void:
	# Threshold drafts have a fixed shallow shape and are exclusively owned here.
	# Freeze each known nested container once without a recursive generic walk.
	record.location.make_read_only()
	record.actors.make_read_only()
	record.targets.make_read_only()
	record.parent_event_ids.make_read_only()
	record.facts.make_read_only()
	for delta: Dictionary in record.state_deltas.values(): delta.make_read_only()
	record.state_deltas.make_read_only()
	record.tags.make_read_only()
	record.make_read_only()

static func _put(node: Dictionary, id: int, shift: int, record: Dictionary) -> Dictionary:
	var result: Dictionary = node.duplicate()
	var key: int = (id >> shift) & 15
	result[key] = record if shift == 0 else _put(node.get(key, {}), id, shift - 4, record)
	result.make_read_only()
	return result

func _record(id: int) -> Dictionary:
	if id <= 0: return {}
	if _tail_lookup.has(id): return _tail_lookup[id]
	if _height < 60 and id >> (_height + 4) != 0: return {}
	var node: Dictionary = _index
	for shift: int in range(_height, -1, -4):
		var key: int = (id >> shift) & 15
		if not node.has(key): return {}
		node = node[key]
	return node

static func _collect(node: Dictionary, shift: int, result: Array) -> void:
	var keys: Array = node.keys(); keys.sort()
	for key: int in keys:
		if shift == 0: result.append(node[key].duplicate(true))
		else: _collect(node[key], shift - 4, result)

func next_id() -> int: return _allocator.next_value()

func fork_tick(diagnostics: RefCounted = null) -> RefCounted:
	var fork: RefCounted = get_script().new()
	fork._allocator = IdAllocator.new(next_id())
	fork._index = _index
	if diagnostics != null: diagnostics.begin("latest_clone_cow_setup")
	# Published latest-cause maps are immutable. Event-free transactions identity-
	# share them; the first update copies only the root and touched actor map.
	if not _latest.is_read_only(): _freeze(_latest)
	fork._latest = _latest
	if diagnostics != null: diagnostics.end("latest_clone_cow_setup")
	fork._base_next = next_id()
	fork._base_index = _index
	fork._last_tick = _last_tick
	fork._count = _count
	fork._height = _height
	fork._deferred_index = true
	return fork

func latest_causes() -> Dictionary: return _latest.duplicate(true)
func staged_events() -> Array: return _tail.duplicate(true)
func finish_tick() -> void:
	if _deferred_index and not _tail.is_empty():
		var maximum_id: int = _tail[-1].event_id
		while _height < 60 and maximum_id >> (_height + 4) != 0:
			_index = {0: _index}; _index.make_read_only(); _height += 4
		_index = _put_many(_index, _tail, _height)
	_tail.clear()
	_tail_lookup.clear()
	if not _latest.is_read_only(): _freeze(_latest)
	_deferred_index = false
	_base_next = next_id()
	_base_index = _index

static func _put_many(node: Dictionary, records: Array, shift: int) -> Dictionary:
	var result: Dictionary = node.duplicate()
	var groups: Dictionary = {}
	for record: Dictionary in records:
		var key: int = (record.event_id >> shift) & 15
		if not groups.has(key): groups[key] = []
		groups[key].append(record)
	for key: Variant in groups:
		var group: Array = groups[key]
		if shift == 0:
			result[key] = group[0]
		else:
			result[key] = _put_many(node.get(key, {}), group, shift - 4)
	result.make_read_only()
	return result

func _append(record: Dictionary, owned_threshold: bool = false) -> void:
	if owned_threshold: _freeze_owned_threshold(record)
	else: _freeze(record)
	while _height < 60 and record.event_id >> (_height + 4) != 0:
		_index = {0: _index}; _index.make_read_only(); _height += 4
	_index = _put(_index, record.event_id, _height, record)
	_last_tick = record.tick
	_count += 1
	_update_latest(record)

func _stage(record: Dictionary, owned_threshold: bool = false) -> void:
	if owned_threshold: _freeze_owned_threshold(record)
	else: _freeze(record)
	_tail.append(record)
	_tail_lookup[record.event_id] = record
	_last_tick = record.tick
	_count += 1
	_update_latest(record)

func _update_latest(record: Dictionary) -> void:
	if record.event_type != "human.need_threshold_crossed" or record.actors.size() != 1:
		return
	var need_key: Variant = record.facts.get("need_key")
	if need_key not in ["hunger_bps", "energy_bps", "safety_bps", "social_bps", "health_bps"]:
		return
	var actor: int = record.actors[0]
	if _latest.is_read_only(): _latest = _latest.duplicate()
	var actor_latest: Dictionary = _latest.get(actor, {})
	if actor_latest.is_read_only(): actor_latest = actor_latest.duplicate()
	actor_latest[need_key] = record.event_id
	_latest[actor] = actor_latest

func _record_event(draft: Dictionary, owned: bool, owned_threshold: bool = false) -> int:
	for parent: int in draft.parent_event_ids:
		if _record(parent).is_empty(): return 0
	var id: int = _allocator.allocate()
	if id == 0: return 0
	var record: Dictionary = draft if owned else draft.duplicate(true)
	record.event_id = id
	if _deferred_index: _stage(record, owned_threshold)
	else:
		_append(record, owned_threshold)
		_tail.append(record)
	return id

func record_event(draft: Dictionary) -> int:
	return _record_event(draft, false)

func record_owned_event(draft: Dictionary) -> int:
	# Internal transaction path: the caller relinquishes its newly built draft.
	return _record_event(draft, true)

func record_owned_threshold_event(draft: Dictionary) -> int:
	return _record_event(draft, true, true)

func record_threshold_crossing(tick: int, actor: int, need_key: String, old_value: int, new_value: int,
		old_band: String, new_band: String, diagnostics: RefCounted = null) -> int:
	# Cadence-only fixed shape. There are no parents or targets, so allocation can
	# proceed directly without the generic draft/parent routing path.
	var id: int = _allocator.allocate()
	if id == 0: return 0
	if diagnostics != null: diagnostics.begin("threshold_event_construction")
	var record: Dictionary = {"event_type": "human.need_threshold_crossed", "tick": tick,
		"location": EMPTY_DICTIONARY, "actors": [actor], "targets": EMPTY_ARRAY,
		"source_system": "human.maintenance", "initiating_command": "human_update",
		"parent_event_ids": EMPTY_ARRAY,
		"facts": {"need_key": need_key, "old_value": old_value, "new_value": new_value,
			"old_band": old_band, "new_band": new_band},
		"state_deltas": {need_key: {"before": old_value, "after": new_value}},
		"importance": "notable", "retention_policy": "full", "tags": HUMAN_TAGS, "event_id": id}
	if diagnostics != null: diagnostics.end("threshold_event_construction")
	if diagnostics != null: diagnostics.begin("event_ledger_staging")
	if _deferred_index: _stage(record, true)
	else:
		_append(record, true)
		_tail.append(record)
	if diagnostics != null: diagnostics.end("event_ledger_staging")
	return id

func event(id: int) -> Dictionary: return _record(id).duplicate(true)

func query_causes(id: int, depth: int = 32) -> Array:
	var result: Array = []
	var frontier: Array = [id]
	var visited: Dictionary = {}
	for _level: int in range(maxi(0, depth)):
		var next_frontier: Array = []; frontier.sort()
		for child: int in frontier:
			if visited.has(child): continue
			visited[child] = true
			for parent: int in _record(child).get("parent_event_ids", []):
				result.append({"child_event_id": child, "parent_event_id": parent, "relation": "causes", "weight": 1})
				next_frontier.append(parent)
		frontier = next_frontier
	return result

func snapshot() -> Dictionary:
	var events: Array = []; _collect(_index, _height, events)
	if _deferred_index:
		for record: Dictionary in _tail: events.append(record.duplicate(true))
	var edges: Array = []
	for record: Dictionary in events:
		for parent: int in record.parent_event_ids:
			edges.append({"child_event_id": record.event_id, "parent_event_id": parent, "relation": "causes", "weight": 1})
	return {"event_next": next_id(), "events": events, "edges": edges}

func restore_validated(data: Dictionary) -> void:
	_allocator = IdAllocator.new(data.event_next)
	_index = {}; _index.make_read_only()
	_latest = {}; _tail = []; _count = 0; _last_tick = 0; _height = 0
	_tail_lookup = {}; _deferred_index = false
	for record: Dictionary in data.events: _append(record.duplicate(true))
	_freeze(_latest)
	_base_next = next_id()
	_base_index = _index
