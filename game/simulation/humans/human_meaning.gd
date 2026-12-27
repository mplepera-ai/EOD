extends RefCounted
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Schema = preload("res://domain/humans/human_schema.gd")

static func subjects(world: RefCounted) -> Dictionary:
	var result: Dictionary = {}
	for id: int in world.ordered_ids(): result[id] = true
	var stores: Dictionary = world.humans.snapshot()
	for name: String in Schema.STORES:
		for record: Dictionary in stores[name]: result.erase(record.id)
	return result

static func emit(world: RefCounted, ledger: RefCounted, owner: int, kind: String, facts: Dictionary, parents: Array, targets: Array = []) -> int:
	return ledger.record_event({"event_type": kind, "tick": world.clock.tick(), "location": {}, "actors": [owner],
		"targets": targets, "source_system": "human.meaning", "initiating_command": "process_human_event",
		"parent_event_ids": parents, "facts": facts, "state_deltas": {}, "importance": "notable", "retention_policy": "full", "tags": ["human", "meaning"]})

static func process(world: RefCounted, ledger: RefCounted, source_id: int, observers: Array, inputs: Array, candidates: Array) -> Dictionary:
	var source: Dictionary = ledger.event(source_id)
	if source.is_empty() or source.source_system == "human.meaning" or not Schema.sorted_ids(observers) or observers.size() != inputs.size(): return {"ok": false}
	var ordered: Array = Rules.sorted_candidates(candidates, subjects(world))
	if ordered.is_empty(): return {"ok": false}
	var observations: Array = []
	# Validate every observer before any event or RNG draw, including zero-quality inputs.
	for i: int in range(observers.size()):
		var villager: Dictionary = world.humans.read("villagers", observers[i])
		if villager.is_empty(): return {"ok": false}
		var observation: Dictionary = Rules.perceive(source.facts, inputs[i])
		if not observation.ok: return {"ok": false}
		for candidate: Dictionary in ordered:
			if Rules.score(candidate, villager.traits, observation).is_empty(): return {"ok": false}
		observations.append(observation)
	var results: Array = []
	for i: int in range(observers.size()):
		var observation: Dictionary = observations[i]
		if observation.quality_bps == 0: continue
		var owner: int = observers[i]
		var villager: Dictionary = world.humans.read("villagers", owner)
		var facts: Dictionary = {"source_event_id": source_id, "quality_bps": observation.quality_bps,
			"perceived_facts": observation.perceived_facts, "perception_input": inputs[i].duplicate(true)}
		facts.perception_input.perceivable_fact_keys.sort()
		var observation_id: int = emit(world, ledger, owner, "human.observation", facts, [source_id])
		if observation_id == 0: return {"ok": false}
		var interpretation: Dictionary = Rules.interpret(ordered, villager.traits, observation, world.rng)
		interpretation.observation_event_id = observation_id
		var interpretation_id: int = emit(world, ledger, owner, "human.interpretation", interpretation, [observation_id])
		if interpretation_id == 0: return {"ok": false}
		var memory_id: int = world.humans.register_memory(world, {"owner_id": owner, "source_event_id": source_id,
			"observation_event_id": observation_id, "interpretation_event_id": interpretation_id,
			"created_tick": world.clock.tick(), "last_reinforced_tick": world.clock.tick(),
			"encoded_facts": observation.perceived_facts.duplicate(true), "salience_bps": maxi(observation.quality_bps, interpretation.confidence_bps),
			"emotional_intensity_bps": 0, "retention_key": "normal"})
		if memory_id == 0: return {"ok": false}
		var memory_event_id: int = emit(world, ledger, owner, "human.memory_created", {"record": world.humans.read("memories", memory_id)}, [observation_id, interpretation_id], [memory_id])
		if memory_event_id == 0: return {"ok": false}
		var belief_id: int = 0
		var subject: int = interpretation.attributed_subject_id
		if subject != 0:
			# Re-read to retain the memory ID inserted by the store.
			villager = world.humans.read("villagers", owner)
			var old: Dictionary = Rules.zero_values()
			var existing: int = -1
			for j: int in range(villager.beliefs.size()):
				if villager.beliefs[j].subject_id == subject:
					existing = j
					for key: String in old: old[key] = villager.beliefs[j][key]
					break
			var change: Dictionary = Rules.belief_change(old, interpretation.belief_effects, interpretation.confidence_bps)
			var meaning_anchored: bool = false
			if existing >= 0:
				var anchor: Dictionary = ledger.event(villager.beliefs[existing].last_update_event_id)
				meaning_anchored = anchor.get("source_system") == "human.meaning" and anchor.get("event_type") == "human.belief_updated" and anchor.get("actors") == [owner] and anchor.get("facts", {}).get("subject_id") == subject
			if not meaning_anchored or change.new_values != old:
				change.merge({"subject_id": subject, "interpretation_event_id": interpretation_id, "memory_created_event_id": memory_event_id})
				belief_id = emit(world, ledger, owner, "human.belief_updated", change, [interpretation_id, memory_event_id], [subject])
				if belief_id == 0: return {"ok": false}
				var belief: Dictionary = change.new_values.duplicate(true)
				belief.merge({"subject_id": subject, "last_update_event_id": belief_id})
				if existing >= 0: villager.beliefs[existing] = belief
				else: villager.beliefs.append(belief)
				villager.beliefs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.subject_id < b.subject_id)
				world.humans.replace_villager(villager)
		results.append({"owner_id": owner, "observation_event_id": observation_id, "interpretation_event_id": interpretation_id,
			"memory_id": memory_id, "memory_created_event_id": memory_event_id, "belief_updated_event_id": belief_id})
	return {"ok": true, "observers": results}
