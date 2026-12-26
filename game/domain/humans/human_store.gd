extends RefCounted
const Schema = preload("res://domain/humans/human_schema.gd")
var _stores: Dictionary = {"settlements": {}, "households": {}, "villagers": {}, "memories": {}}
var _maintenance_shared_frozen: bool = false
var _maintenance_ids: Array = []

static func _freeze(value: Variant) -> void:
	if value is Dictionary:
		if value.is_read_only(): return
		for child: Variant in value.values(): _freeze(child)
		value.make_read_only()
	elif value is Array:
		if value.is_read_only(): return
		for child: Variant in value: _freeze(child)
		value.make_read_only()

static func villager_spec(name_seed: int, birth_tick: int) -> Dictionary:
	var traits: Dictionary = {}
	for trait_key: String in Schema.TRAITS:
		traits[trait_key] = 5000
	return {"name_seed": name_seed, "birth_tick": birth_tick, "body_profile": "standard",
		"health": {"condition_bps": 10000, "acute_urgency_bps": 0},
		"needs": {"hunger_bps": 0, "energy_bps": 0, "safety_bps": 0, "social_bps": 0, "health_bps": 0}, "traits": traits}

func read(store: String, id: int) -> Dictionary:
	return _stores.get(store, {}).get(id, {}).duplicate(true)

func _maintenance_villager(id: int) -> Dictionary:
	# Transaction-private mutable access. A maintenance fork owns the record, needs,
	# and current intent; all shared nested values are recursively read-only.
	return _stores.villagers.get(id, {})

func fork_maintenance(diagnostics: RefCounted = null, ordered_ids: Array = []) -> RefCounted:
	# Freeze the authoritative source before sharing values that maintenance cannot
	# mutate. Each candidate villager owns its mutable surface.
	if not _maintenance_shared_frozen:
		if diagnostics != null: diagnostics.begin("candidate_shared_freeze")
		for store: String in ["settlements", "households", "memories"]: _freeze(_stores[store])
		for before: Dictionary in _stores.villagers.values():
			for key: String in ["health", "traits", "memory_ids", "beliefs"]: _freeze(before[key])
			if before.current_intent is Dictionary: _freeze(before.current_intent)
		_maintenance_shared_frozen = true
		if diagnostics != null: diagnostics.end("candidate_shared_freeze")
	var fork: RefCounted = get_script().new()
	if diagnostics != null: diagnostics.begin("candidate_villager_preparation")
	var ids: Array = ordered_ids
	if ids.is_empty():
		ids = _stores.villagers.keys()
		ids.sort()
	var villagers: Dictionary = {}
	for id: int in ids:
		var before: Dictionary = _stores.villagers[id]
		var needs: Dictionary = before.needs
		# Fixed-schema construction avoids generic Dictionary duplication. Only the
		# villager shell and needs are mutable in a maintenance candidate.
		villagers[id] = {"id": before.id, "name_seed": before.name_seed, "birth_tick": before.birth_tick,
			"body_profile": before.body_profile, "household_id": before.household_id,
			"settlement_id": before.settlement_id, "alive": before.alive, "health": before.health,
			"needs": {"hunger_bps": needs.hunger_bps, "energy_bps": needs.energy_bps,
				"safety_bps": needs.safety_bps, "social_bps": needs.social_bps, "health_bps": needs.health_bps},
			"traits": before.traits, "current_intent": before.current_intent,
			"memory_ids": before.memory_ids, "beliefs": before.beliefs}
	fork._stores = {"settlements": _stores.settlements, "households": _stores.households,
		"villagers": villagers, "memories": _stores.memories}
	fork._maintenance_ids = ids
	fork._maintenance_shared_frozen = true
	if diagnostics != null: diagnostics.end("candidate_villager_preparation")
	return fork

func snapshot() -> Dictionary:
	var result: Dictionary = {}
	for store: String in Schema.STORES:
		result[store] = []
		var ids: Array = _stores[store].keys()
		ids.sort()
		for id: int in ids:
			result[store].append(_stores[store][id].duplicate(true))
	return result

func validation_view() -> Dictionary:
	# Internal read-only cadence view. The returned containers are ephemeral and
	# records remain owned by the detached candidate; callers must never retain it.
	var result: Dictionary = {}
	for store: String in Schema.STORES:
		result[store] = []
		var ids: Array = _stores[store].keys()
		ids.sort()
		for id: int in ids: result[store].append(_stores[store][id])
	return result

func restore_validated(world: Dictionary) -> void:
	_maintenance_shared_frozen = false
	_maintenance_ids = []
	_stores = {"settlements": {}, "households": {}, "villagers": {}, "memories": {}}
	for store: String in Schema.STORES:
		for record: Dictionary in world[store]:
			_stores[store][record.id] = record.duplicate(true)

func restore_detached(world: Dictionary) -> void:
	# Internal transaction only: caller owns a deep-detached snapshot.
	_maintenance_shared_frozen = false
	_maintenance_ids = []
	_stores = {"settlements": {}, "households": {}, "villagers": {}, "memories": {}}
	for store: String in Schema.STORES:
		for record: Dictionary in world[store]: _stores[store][record.id] = record

func register_settlement(world: RefCounted, name_seed: int, region_key: String) -> int:
	if region_key.is_empty():
		return 0
	var id: int = world.issue_identity()
	if id == 0:
		return 0
	_stores.settlements[id] = {"id": id, "name_seed": name_seed, "civilization_id": 0,
		"region_key": region_key, "household_ids": [], "villager_ids": []}
	return id

func register_household(world: RefCounted, settlement_id: int, region: String, specs: Array) -> Dictionary:
	if not _stores.settlements.has(settlement_id) or region.is_empty() or specs.is_empty():
		return {}
	for spec: Variant in specs:
		if not Schema.valid_spec(spec, world.clock.tick()):
			return {}
	var id: int = world.issue_identity()
	if id == 0:
		return {}
	var members: Array = []
	for spec: Dictionary in specs:
		var member: int = world.issue_identity()
		if member == 0:
			return {}
		var record: Dictionary = spec.duplicate(true)
		record.merge({"id": member, "household_id": id, "settlement_id": settlement_id, "alive": true,
			"current_intent": null, "memory_ids": [], "beliefs": []})
		_stores.villagers[member] = record
		members.append(member)
	_stores.households[id] = {"id": id, "settlement_id": settlement_id, "member_ids": members.duplicate(), "home_region_key": region}
	_stores.settlements[settlement_id].household_ids.append(id)
	_stores.settlements[settlement_id].villager_ids.append_array(members)
	return {"household_id": id, "member_ids": members}

func register_memory(world: RefCounted, fields: Dictionary) -> int:
	var keys: Array = Schema.MEMORY.duplicate()
	keys.erase("id")
	if not Schema.exact(fields, keys) or not fields.owner_id is int or not _stores.villagers.has(fields.owner_id):
		return 0
	var id: int = world.issue_identity()
	if id == 0:
		return 0
	var record: Dictionary = fields.duplicate(true)
	record.id = id
	_stores.memories[id] = record
	_stores.villagers[fields.owner_id].memory_ids.append(id)
	return id

func ordered_villager_ids() -> Array:
	var ids: Array = _stores.villagers.keys()
	ids.sort()
	return ids

func replace_villager(record: Dictionary) -> void:
	# Internal service operation on a detached transaction; session validates before publication.
	_stores.villagers[record.id] = record.duplicate(true)

func replace_detached_villager(record: Dictionary) -> void:
	# Internal cadence transaction owns this newly constructed record.
	_stores.villagers[record.id] = record
