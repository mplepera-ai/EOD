extends RefCounted
## Persistent radix index. Published nodes/records are recursively read-only.
const IdAllocator = preload("res://core/ids/id_allocator.gd")
var _allocator: RefCounted = IdAllocator.new()
var _index: Dictionary = {}
var _latest: Dictionary = {}
var _tail: Array = []
var _base_next: int = 1
var _base_index: Dictionary = {}
var _last_tick: int = 0
var _count: int = 0
var _height: int = 0

func _init() -> void: _index.make_read_only()

static func _freeze(value: Variant) -> void:
	if value is Dictionary:
		for child: Variant in value.values(): _freeze(child)
		value.make_read_only()
	elif value is Array:
		for child: Variant in value: _freeze(child)
		value.make_read_only()

static func _put(node: Dictionary, id: int, shift: int, record: Dictionary) -> Dictionary:
	var result: Dictionary = node.duplicate()
	var key: int = (id >> shift) & 15
	result[key] = record if shift == 0 else _put(node.get(key, {}), id, shift - 4, record)
	result.make_read_only()
	return result

func _record(id: int) -> Dictionary:
	if id <= 0: return {}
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

func fork_tick() -> RefCounted:
	var fork: RefCounted = get_script().new()
	fork._allocator = IdAllocator.new(next_id())
	fork._index = _index
	fork._latest = _latest.duplicate(true)
	fork._base_next = next_id()
	fork._base_index = _index
	fork._last_tick = _last_tick
	fork._count = _count
	fork._height = _height
	return fork

func latest_causes() -> Dictionary: return _latest.duplicate(true)
func staged_events() -> Array: return _tail.duplicate(true)
func finish_tick() -> void: _tail.clear(); _base_next = next_id()

func _append(record: Dictionary) -> void:
	_freeze(record)
	while _height < 60 and record.event_id >> (_height + 4) != 0:
		_index = {0: _index}; _index.make_read_only(); _height += 4
	_index = _put(_index, record.event_id, _height, record)
	_last_tick = record.tick
	_count += 1
	if record.event_type == "human.need_threshold_crossed" and record.actors.size() == 1 and record.facts.get("need_key") in ["hunger_bps", "energy_bps", "safety_bps", "social_bps", "health_bps"]:
		var actor: int = record.actors[0]
		if not _latest.has(actor): _latest[actor] = {}
		_latest[actor][record.facts.need_key] = record.event_id

func record_event(draft: Dictionary) -> int:
	for parent: int in draft.parent_event_ids:
		if _record(parent).is_empty(): return 0
	var id: int = _allocator.allocate()
	if id == 0: return 0
	var record: Dictionary = draft.duplicate(true); record.event_id = id
	_append(record)
	_tail.append(record)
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
	var edges: Array = []
	for record: Dictionary in events:
		for parent: int in record.parent_event_ids:
			edges.append({"child_event_id": record.event_id, "parent_event_id": parent, "relation": "causes", "weight": 1})
	return {"event_next": next_id(), "events": events, "edges": edges}

func restore_validated(data: Dictionary) -> void:
	_allocator = IdAllocator.new(data.event_next)
	_index = {}; _index.make_read_only()
	_latest = {}; _tail = []; _count = 0; _last_tick = 0; _height = 0
	for record: Dictionary in data.events: _append(record.duplicate(true))
	_base_next = next_id()
	_base_index = _index
