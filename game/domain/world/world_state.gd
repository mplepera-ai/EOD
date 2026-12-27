extends RefCounted
const IdAllocator = preload("res://core/ids/id_allocator.gd")
const Clock = preload("res://core/time/simulation_clock.gd")
const NamedRng = preload("res://core/rng/named_rng.gd")
const HumanStore = preload("res://domain/humans/human_store.gd")
const SpatialStore = preload("res://domain/spatial/spatial_store.gd")
var spell: Dictionary = {}
var spatial: RefCounted = SpatialStore.new()
var humans: RefCounted = HumanStore.new()
var world_id: int
var seed: int
var clock: RefCounted
var entity_allocator: RefCounted
var rng: RefCounted
var _identities: Dictionary = {}

func _init(seed_value: int = 1) -> void:
	seed = seed_value
	entity_allocator = IdAllocator.new()
	world_id = entity_allocator.allocate()
	clock = Clock.new()
	rng = NamedRng.new(seed)

func issue_identity() -> int:
	var id: int = entity_allocator.allocate()
	if id != 0:
		_identities[id] = true
	return id

func has_identity(id: int) -> bool:
	return id == world_id or _identities.has(id)

func ordered_ids() -> Array:
	var ids: Array = _identities.keys()
	ids.sort()
	return ids

func snapshot() -> Dictionary:
	var result: Dictionary = {"world_id": world_id, "seed": seed, "tick": clock.tick(),
		"entity_next": entity_allocator.next_value(), "identities": ordered_ids(),
		"rng_streams": rng.snapshot()}
	result.merge(humans.snapshot())
	if not spell.is_empty(): result.spell = spell.duplicate(true)
	result.spatial = spatial.snapshot()
	return result

func restore_validated(data: Dictionary) -> void:
	spell = data.get("spell",{}).duplicate(true)
	world_id = data.world_id
	seed = data.seed
	clock = Clock.new(data.tick)
	entity_allocator = IdAllocator.new(data.entity_next)
	rng = NamedRng.new(seed)
	rng.restore(data.rng_streams)
	humans = HumanStore.new()
	humans.restore_validated(data)
	spatial = SpatialStore.new()
	spatial.restore_validated(data.spatial)
	_identities.clear()
	for id: int in data.identities:
		_identities[id] = true
