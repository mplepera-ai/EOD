extends RefCounted
## Internal transition proof, never used for external snapshots.
## Unchanged identity/meaning/spatial structure preserves historical references.
const V = preload("res://persistence/snapshots/validation.gd")
const Legacy = preload("res://persistence/snapshots/schema1_snapshot.gd")
const Human = preload("res://domain/humans/human_schema.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")

static func valid(before: Dictionary, after: Dictionary, prefix: RefCounted, staged: RefCounted) -> bool:
	if not is_same(staged._base_index, prefix._index) or staged._base_next != prefix.next_id(): return false
	if not V.exact(after, before.keys()) or not after.tick is int or after.tick < before.tick: return false
	for key: String in before:
		if key not in ["tick", "rng_streams", "villagers"] and not Same.same_data(before[key], after[key]): return false
	var core: Dictionary = {}
	for key: String in ["world_id", "seed", "tick", "entity_next", "identities", "rng_streams"]: core[key] = after[key]
	if not Legacy.valid_snapshot({"world": core, "ledger": {"event_next": 1, "events": [], "edges": []}}): return false
	if not after.villagers is Array or after.villagers.size() != before.villagers.size(): return false
	var villagers: Dictionary = {}
	var refs: Dictionary = {}
	var intents := {}
	for i: int in range(after.villagers.size()):
		var v: Variant = after.villagers[i]
		if not Human.exact(v, Human.VILLAGER): return false
		for key: String in Human.VILLAGER:
			if key not in ["needs", "current_intent"] and not Same.same_data(v[key], before.villagers[i][key]): return false
		# All other human fields/stores are identical to the already-valid world.
		# Recheck only the changed values and relationships, including their types.
		if not Fixed.age_ticks(after.tick, v.birth_tick).ok: return false
		if not Human.normalized(v.needs, Human.NEEDS) or v.needs.health_bps != v.health.acute_urgency_bps: return false
		if not V.data_only(v.current_intent, 4): return false
		villagers[v.id] = v
		intents[v.id] = before.villagers[i].current_intent
		if v.current_intent is Dictionary and v.current_intent.get("decision_event_id") is int: refs[v.current_intent.decision_event_id] = true
	# Tail records are recursively read-only; validation never needs mutable copies.
	var tail: Array = staged._tail
	var previous_id: int = prefix.next_id() - 1
	var previous_tick: int = prefix._last_tick
	var available: Dictionary = {}
	for event: Dictionary in tail:
		var draft: Dictionary = event.duplicate(); draft.erase("event_id")
		if not V.exact(event, Legacy.EVENT_KEYS + ["event_id"]) or not event.event_id is int or event.event_id != previous_id + 1: return false
		if not V.data_only(event, 3): return false
		if not is_same(event, staged._record(event.event_id)): return false
		if not Legacy.event_shape(draft) or event.tick < previous_tick or event.tick > after.tick: return false
		for id: int in event.actors + event.targets:
			if id != after.world_id and id not in after.identities: return false
		for id: int in event.parent_event_ids:
			if not available.has(id) and prefix._record(id).is_empty(): return false
		if event.source_system == "human.utility":
			var input: Variant = event.facts.get("input")
			if not input is Dictionary: return false
			var old: Variant = input.get("previous_intent")
			if old is Dictionary and old.get("decision_event_id") is int: refs[old.decision_event_id] = true
		elif event.source_system != "human.maintenance": return false
		available[event.event_id] = event
		previous_id = event.event_id; previous_tick = event.tick
	if staged.next_id() != previous_id + 1 or staged._count != prefix._count + tail.size(): return false
	for id: int in refs:
		var record: Dictionary = staged._record(id)
		if not record.is_empty(): available[id] = record
	for villager: Dictionary in after.villagers:
		if not Human.valid_intent(villager.current_intent, villager.id, after.tick, villagers, available): return false
	for event: Dictionary in tail:
		if event.source_system != "human.utility": continue
		if not V.valid_decision(event, event.event_id, villagers, available): return false
		var actor: int = event.actors[0]
		if not Same.same_data(event.facts.input.previous_intent,intents[actor]): return false
		intents[actor] = {"action_key":event.facts.selected_action,"target_id":event.facts.selected_target,
			"decision_event_id":event.event_id,"start_tick":event.tick,
			"planned_end_tick":event.tick+preload("res://simulation/humans/human_config.gd").CADENCE,"status":"active"}
	for id: int in villagers:
		if not Same.same_data(villagers[id].current_intent,intents[id]): return false
	return true
