extends RefCounted
const IdAllocator = preload("res://core/ids/id_allocator.gd")
const Clock = preload("res://core/time/simulation_clock.gd")
const NamedRng = preload("res://core/rng/named_rng.gd")
const HumanStore = preload("res://domain/humans/human_store.gd")
const SpatialStore = preload("res://domain/spatial/spatial_store.gd")
var spatial: RefCounted
var humans: RefCounted
var world_id: int
var seed: int
var clock: RefCounted
var entity_allocator: RefCounted
var rng: RefCounted
var _identities: Dictionary = {}
var _maintenance_source: RefCounted = null

func _init(seed_value: int = 1, initialize: bool = true) -> void:
	seed = seed_value
	if not initialize: return
	spatial = SpatialStore.new()
	humans = HumanStore.new()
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
	result.spatial = spatial.snapshot()
	return result

func fork_maintenance(diagnostics: RefCounted = null, ordered_villager_ids: Array = []) -> RefCounted:
	# Cadence changes clock/RNG and villager needs/current intent only. Other stores
	# are recursively read-only and structurally shared with the immutable source.
	if diagnostics != null: diagnostics.begin("candidate_world_construction")
	var fork: RefCounted = get_script().new(seed, false)
	if diagnostics != null: diagnostics.end("candidate_world_construction")
	fork.world_id = world_id
	fork.seed = seed
	if diagnostics != null: diagnostics.begin("candidate_clock_creation")
	fork.clock = Clock.new(clock.tick())
	if diagnostics != null: diagnostics.end("candidate_clock_creation")
	fork.entity_allocator = IdAllocator.new(entity_allocator.next_value())
	if diagnostics != null: diagnostics.begin("candidate_rng_clone")
	fork.rng = NamedRng.new(seed)
	fork.rng.restore(rng.snapshot())
	if diagnostics != null: diagnostics.end("candidate_rng_clone")
	if diagnostics != null: diagnostics.begin("candidate_human_fork")
	fork.humans = humans.fork_maintenance(diagnostics, ordered_villager_ids)
	if diagnostics != null: diagnostics.end("candidate_human_fork")
	if diagnostics != null: diagnostics.begin("candidate_spatial_fork")
	fork.spatial = spatial.fork_maintenance()
	if diagnostics != null: diagnostics.end("candidate_spatial_fork")
	if diagnostics != null: diagnostics.begin("candidate_identity_duplicate")
	fork._identities = _identities.duplicate()
	if diagnostics != null: diagnostics.end("candidate_identity_duplicate")
	fork._maintenance_source = self
	return fork

func validation_view() -> Dictionary:
	# Narrow internal view for synchronous incremental validation. It must not
	# escape the cadence commit and the validator must treat every value as read-only.
	var result: Dictionary = {"world_id": world_id, "seed": seed, "tick": clock.tick(),
		"entity_next": entity_allocator.next_value(), "identities": ordered_ids(),
		"rng_streams": rng.snapshot()}
	result.merge(humans.validation_view())
	result.spatial = spatial.validation_view()
	return result

func restore_validated(data: Dictionary) -> void:
	_maintenance_source = null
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

func restore_detached(data: Dictionary) -> void:
	# Internal cadence transaction adopts an already deep-detached snapshot.
	_maintenance_source = null
	world_id = data.world_id
	seed = data.seed
	clock = Clock.new(data.tick)
	entity_allocator = IdAllocator.new(data.entity_next)
	rng = NamedRng.new(seed)
	rng.restore(data.rng_streams)
	humans = HumanStore.new()
	humans.restore_detached(data)
	spatial = SpatialStore.new()
	spatial.restore_detached(data.spatial)
	_identities.clear()
	for id: int in data.identities: _identities[id] = true
