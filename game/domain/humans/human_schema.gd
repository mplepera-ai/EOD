extends RefCounted
const Fixed = preload("res://core/numeric/fixed_point.gd")
const STORES: Array = ["settlements", "households", "villagers", "memories"]
const HEALTH: Array = ["condition_bps", "acute_urgency_bps"]
const NEEDS: Array = ["hunger_bps", "energy_bps", "safety_bps", "social_bps", "health_bps"]
const TRAITS: Array = ["curiosity", "caution", "sociability", "skepticism", "compassion", "ambition", "boldness"]
const BELIEF: Array = ["subject_id", "recognition_bps", "devotion_bps", "trust_bps", "fear_bps", "reverence_bps", "dependence_bps", "last_update_event_id"]
const VILLAGER: Array = ["id", "name_seed", "birth_tick", "body_profile", "household_id", "settlement_id", "alive", "health", "needs", "traits", "current_intent", "memory_ids", "beliefs"]
const MEMORY: Array = ["id", "owner_id", "source_event_id", "observation_event_id", "interpretation_event_id", "created_tick", "last_reinforced_tick", "encoded_facts", "salience_bps", "emotional_intensity_bps", "retention_key"]
const SPEC: Array = ["name_seed", "birth_tick", "body_profile", "health", "needs", "traits"]

static func exact(value: Variant, keys: Array) -> bool:
	if not value is Dictionary or value.size() != keys.size():
		return false
	for key: String in keys:
		if not value.has(key):
			return false
	return true

static func sorted_ids(value: Variant) -> bool:
	if not value is Array:
		return false
	var previous: int = 0
	for id: Variant in value:
		if not id is int or id <= previous:
			return false
		previous = id
	return true

static func normalized(record: Variant, fields: Array) -> bool:
	if not exact(record, fields):
		return false
	for key: String in fields:
		if not Fixed.in_range(record[key]):
			return false
	return true

static func valid_spec(spec: Variant, tick: int) -> bool:
	if not exact(spec, SPEC) or not spec.name_seed is int or not Fixed.age_ticks(tick, spec.birth_tick).ok:
		return false
	# One neutral stable profile key; no visual assets or biological behavior.
	if spec.body_profile != "standard":
		return false
	return normalized(spec.health, HEALTH) and normalized(spec.needs, NEEDS) and normalized(spec.traits, TRAITS) and spec.health.acute_urgency_bps == spec.needs.health_bps

static func validate(world: Dictionary, ledger: Dictionary) -> bool:
	if not sorted_ids(world.identities):
		return false
	var identities: Dictionary = {}
	for id: int in world.identities:
		identities[id] = true
	var typed: Dictionary = {}
	var indexes: Dictionary = {}
	for store: String in STORES:
		if not world[store] is Array:
			return false
		var index: Dictionary = {}
		var last: int = 0
		for record: Variant in world[store]:
			if not record is Dictionary or not record.get("id") is int:
				return false
			var id: int = record.id
			if id <= last or not identities.has(id) or typed.has(id):
				return false
			typed[id] = store
			index[id] = record
			last = id
		indexes[store] = index
	var events: Dictionary = {}
	for event: Dictionary in ledger.events:
		events[event.event_id] = event
	var expected_households: Dictionary = {}
	var expected_villagers: Dictionary = {}
	var expected_members: Dictionary = {}
	var expected_memories: Dictionary = {}
	for s: Dictionary in world.settlements:
		if not exact(s, ["id", "name_seed", "civilization_id", "region_key", "household_ids", "villager_ids"]):
			return false
		if not s.name_seed is int or not s.civilization_id is int or s.civilization_id != 0 or not s.region_key is String or s.region_key.is_empty():
			return false
		if not sorted_ids(s.household_ids) or not sorted_ids(s.villager_ids):
			return false
		expected_households[s.id] = []
		expected_villagers[s.id] = []
	for h: Dictionary in world.households:
		if not exact(h, ["id", "settlement_id", "member_ids", "home_region_key"]):
			return false
		if not h.settlement_id is int or not indexes.settlements.has(h.settlement_id) or not sorted_ids(h.member_ids) or h.member_ids.is_empty():
			return false
		if not h.home_region_key is String or h.home_region_key.is_empty():
			return false
		expected_households[h.settlement_id].append(h.id)
		expected_members[h.id] = []
	for v: Dictionary in world.villagers:
		if not exact(v, VILLAGER):
			return false
		var spec: Dictionary = {}
		for key: String in SPEC:
			spec[key] = v[key]
		if not valid_spec(spec, world.tick) or not v.alive is bool or not v.alive:
			return false
		if not v.household_id is int or not v.settlement_id is int or not indexes.households.has(v.household_id) or not indexes.settlements.has(v.settlement_id):
			return false
		if indexes.households[v.household_id].settlement_id != v.settlement_id or not sorted_ids(v.memory_ids):
			return false
		if not valid_intent(v.current_intent, v.id, world.tick, indexes.villagers, events):
			return false
		if not valid_beliefs(v.beliefs, identities, typed, events):
			return false
		expected_villagers[v.settlement_id].append(v.id)
		expected_members[v.household_id].append(v.id)
		expected_memories[v.id] = []
	for memory: Dictionary in world.memories:
		if not exact(memory, MEMORY) or not memory.owner_id is int or not indexes.villagers.has(memory.owner_id):
			return false
		if not memory.source_event_id is int or not events.has(memory.source_event_id) or not memory.observation_event_id is int or not events.has(memory.observation_event_id):
			return false
		if not memory.interpretation_event_id is int or (memory.interpretation_event_id != 0 and not events.has(memory.interpretation_event_id)):
			return false
		if not Fixed.in_range(memory.created_tick, 0, world.tick) or not Fixed.in_range(memory.last_reinforced_tick, memory.created_tick, world.tick):
			return false
		if not memory.encoded_facts is Dictionary or not Fixed.in_range(memory.salience_bps) or not Fixed.in_range(memory.emotional_intensity_bps) or not memory.retention_key in ["normal", "pinned"]:
			return false
		var observation: Dictionary = events[memory.observation_event_id]
		if observation.event_type != "human.observation" or not memory.owner_id in observation.actors or not memory.source_event_id in observation.parent_event_ids:
			return false
		if observation.facts.get("source_event_id") != memory.source_event_id or not observation.facts.get("perceived_facts") is Dictionary or memory.encoded_facts != observation.facts.perceived_facts:
			return false
		if events[memory.source_event_id].tick > observation.tick or observation.tick > memory.created_tick:
			return false
		if memory.interpretation_event_id != 0:
			var interpretation: Dictionary = events[memory.interpretation_event_id]
			if interpretation.event_type != "human.interpretation" or not memory.owner_id in interpretation.actors or not memory.observation_event_id in interpretation.parent_event_ids or interpretation.tick > memory.created_tick:
				return false
		expected_memories[memory.owner_id].append(memory.id)
	for s: Dictionary in world.settlements:
		if s.household_ids != expected_households[s.id] or s.villager_ids != expected_villagers[s.id]:
			return false
	for h: Dictionary in world.households:
		if h.member_ids != expected_members[h.id]:
			return false
	for v: Dictionary in world.villagers:
		if v.memory_ids != expected_memories[v.id]:
			return false
	return true

static func valid_beliefs(beliefs: Variant, identities: Dictionary, typed: Dictionary, events: Dictionary) -> bool:
	if not beliefs is Array:
		return false
	var last: int = 0
	for belief: Variant in beliefs:
		if not exact(belief, BELIEF) or not belief.subject_id is int or belief.subject_id <= last or not identities.has(belief.subject_id) or typed.has(belief.subject_id):
			return false
		for key: String in BELIEF:
			if key.ends_with("_bps") and not Fixed.in_range(belief[key]):
				return false
		if not belief.last_update_event_id is int or (belief.last_update_event_id != 0 and not events.has(belief.last_update_event_id)):
			return false
		last = belief.subject_id
	return true

static func valid_intent(intent: Variant, owner_id: int, tick: int, villagers: Dictionary, events: Dictionary) -> bool:
	if intent == null:
		return true
	if not exact(intent, ["action_key", "target_id", "decision_event_id", "start_tick", "planned_end_tick", "status"]):
		return false
	if not intent.action_key in ["idle", "eat", "rest", "seek_safety", "socialize", "seek_care", "attend_focus", "construct_sacred_focus", "pray", "set_table", "fetch_water", "tend_crops"] or intent.status != "active":
		return false
	if not intent.target_id is int or not intent.decision_event_id is int or not events.has(intent.decision_event_id):
		return false
	if not Fixed.in_range(intent.start_tick, 0, tick) or intent.start_tick > Fixed.MAX - 12 or not intent.planned_end_tick is int or intent.planned_end_tick != intent.start_tick + 12:
		return false
	var decision: Dictionary = events[intent.decision_event_id]
	if decision.event_type != "human.decision" or not owner_id in decision.actors or decision.tick != intent.start_tick:
		return false
	if decision.source_system == "human.utility":
		if decision.facts.get("selected_action") != intent.action_key or decision.facts.get("selected_target") != intent.target_id: return false
	if intent.action_key in ["attend_focus", "construct_sacred_focus", "pray", "set_table", "fetch_water","tend_crops"]:
		return decision.source_system=="human.utility" and intent.target_id>0
	if intent.action_key == "socialize":
		return intent.target_id != owner_id and villagers.has(intent.target_id)
	return intent.target_id == 0
