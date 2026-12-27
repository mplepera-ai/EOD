extends RefCounted
const Schema = preload("res://domain/humans/human_schema.gd")
var _stores: Dictionary = {"settlements": {}, "households": {}, "villagers": {}, "memories": {}}

static func villager_spec(name_seed: int, birth_tick: int) -> Dictionary:
	var traits: Dictionary = {}
	for trait_key: String in Schema.TRAITS:
		traits[trait_key] = 5000
	return {"name_seed": name_seed, "birth_tick": birth_tick, "body_profile": "standard",
		"health": {"condition_bps": 10000, "acute_urgency_bps": 0},
		"needs": {"hunger_bps": 0, "energy_bps": 0, "safety_bps": 0, "social_bps": 0, "health_bps": 0}, "traits": traits}

func read(store: String, id: int) -> Dictionary:
	return _stores.get(store, {}).get(id, {}).duplicate(true)

func snapshot() -> Dictionary:
	var result: Dictionary = {}
	for store: String in Schema.STORES:
		result[store] = []
		var ids: Array = _stores[store].keys()
		ids.sort()
		for id: int in ids:
			result[store].append(_stores[store][id].duplicate(true))
	return result

func restore_validated(world: Dictionary) -> void:
	for store: String in Schema.STORES:
		_stores[store].clear()
		for record: Dictionary in world[store]:
			_stores[store][record.id] = record.duplicate(true)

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
