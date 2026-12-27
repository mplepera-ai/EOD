extends RefCounted
## Semantic validation of the new controlled pipeline; accepted legacy storage remains valid.
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Schema = preload("res://domain/humans/human_schema.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")

static func same_data(actual: Variant, expected: Variant) -> bool:
	# Variant equality alone must not allow a bool to substitute for an integer component.
	if typeof(actual) != typeof(expected): return false
	if (expected is Array or expected is Dictionary) and is_same(actual,expected): return true
	if actual is Dictionary:
		if actual.size() != expected.size(): return false
		for key: Variant in expected:
			if not actual.has(key) or not same_data(actual[key], expected[key]): return false
		return true
	if actual is Array:
		if actual.size() != expected.size(): return false
		for i: int in range(actual.size()):
			if not same_data(actual[i], expected[i]): return false
		return true
	return actual == expected

static func interpretation_valid(facts: Dictionary, observation: Dictionary, subjects: Dictionary) -> bool:
	if not Schema.exact(facts, ["candidates", "selected_key", "confidence_bps", "attributed_subject_id", "belief_effects", "valence_key", "tie_break", "trait_inputs", "observation_event_id"]): return false
	if not Schema.normalized(facts.trait_inputs, Schema.TRAITS) or not facts.candidates is Array or facts.candidates.is_empty(): return false
	var best: int = -1
	var ties: Array = []
	var previous: String = ""
	for row: Variant in facts.candidates:
		if not Schema.exact(row, ["candidate", "trait_contributions", "evidence_contributions", "support_bps"]) or not Rules.candidate_valid(row.candidate, subjects): return false
		var key: String = row.candidate.interpretation_key
		if key <= previous or not same_data(row, Rules.score(row.candidate, facts.trait_inputs, observation)): return false
		previous = key
		if row.support_bps > best:
			best = row.support_bps
			ties = [row.candidate]
		elif row.support_bps == best: ties.append(row.candidate)
	var index: int = 0
	if not facts.tie_break is Dictionary: return false
	if ties.size() == 1:
		if not facts.tie_break.is_empty(): return false
	else:
		var tie: Dictionary = facts.tie_break
		if not Schema.exact(tie, ["stream", "interpretation_keys", "draw", "selected_index"]): return false
		if tie.stream != Rules.STREAM or not Fixed.in_range(tie.draw, 0, 4294967295) or not tie.selected_index is int: return false
		var keys: Array = []
		for candidate: Dictionary in ties: keys.append(candidate.interpretation_key)
		index = tie.draw % ties.size()
		if tie.interpretation_keys != keys or tie.selected_index != index: return false
	var chosen: Dictionary = ties[index]
	return facts.selected_key == chosen.interpretation_key and facts.confidence_bps is int and facts.confidence_bps == best and facts.attributed_subject_id is int and facts.attributed_subject_id == chosen.attributed_subject_id and facts.belief_effects == chosen.belief_effects and facts.valence_key == chosen.valence_key

static func validate(world: Dictionary, ledger: Dictionary) -> bool:
	var subjects: Dictionary = {}
	var villagers: Dictionary = {}
	var memories: Dictionary = {}
	var events: Dictionary = {}
	for id: int in world.identities: subjects[id] = true
	for name: String in Schema.STORES:
		for record: Dictionary in world[name]: subjects.erase(record.id)
	for villager: Dictionary in world.villagers: villagers[villager.id] = villager
	for memory: Dictionary in world.memories: memories[memory.id] = memory
	for event: Dictionary in ledger.events: events[event.event_id] = event
	var observations: Dictionary = {}
	var interpretations: Dictionary = {}
	var memory_events: Dictionary = {}
	var omission_allowed: Dictionary = {}
	var beliefs: Dictionary = {}
	var latest: Dictionary = {}
	for event: Dictionary in ledger.events:
		if event.source_system != "human.meaning": continue
		if event.actors.size() != 1 or not villagers.has(event.actors[0]) or event.initiating_command != "process_human_event" or event.state_deltas != {}: return false
		var owner: int = event.actors[0]
		var facts: Dictionary = event.facts
		match event.event_type:
			"human.observation":
				if not Schema.exact(facts, ["source_event_id", "quality_bps", "perceived_facts", "perception_input"]) or not facts.source_event_id is int or not events.has(facts.source_event_id): return false
				var source: Dictionary = events[facts.source_event_id]
				if source.source_system == "human.meaning" or event.parent_event_ids != [source.event_id] or event.targets != []: return false
				var seen: Dictionary = Rules.perceive(source.facts, facts.perception_input)
				if not seen.ok or seen.quality_bps == 0 or not facts.quality_bps is int or seen.quality_bps != facts.quality_bps or not same_data(seen.perceived_facts, facts.perceived_facts): return false
				observations[event.event_id] = 0
			"human.interpretation":
				if not facts.get("observation_event_id") is int or not observations.has(facts.observation_event_id) or observations[facts.observation_event_id] != 0: return false
				var observation: Dictionary = events[facts.observation_event_id]
				if observation.actors != [owner] or event.parent_event_ids != [observation.event_id] or event.targets != []: return false
				if not interpretation_valid(facts, observation.facts, subjects): return false
				observations[observation.event_id] = event.event_id
				interpretations[event.event_id] = 0
			"human.memory_created":
				if not Schema.exact(facts, ["record"]) or not Schema.exact(facts.record, Schema.MEMORY): return false
				var record: Dictionary = facts.record
				if not record.get("id") is int or not memories.has(record.id) or not same_data(record, memories[record.id]) or record.owner_id != owner: return false
				if not interpretations.has(record.interpretation_event_id) or interpretations[record.interpretation_event_id] != 0: return false
				var interpretation: Dictionary = events[record.interpretation_event_id]
				var observation: Dictionary = events[interpretation.facts.observation_event_id]
				if interpretation.actors != [owner] or record.observation_event_id != observation.event_id or record.source_event_id != observation.facts.source_event_id: return false
				if record.encoded_facts != observation.facts.perceived_facts or record.salience_bps != maxi(observation.facts.quality_bps, interpretation.facts.confidence_bps): return false
				if record.created_tick != event.tick or record.last_reinforced_tick != event.tick or record.emotional_intensity_bps != 0 or record.retention_key != "normal": return false
				if event.parent_event_ids != [observation.event_id, interpretation.event_id] or event.targets != [record.id]: return false
				interpretations[interpretation.event_id] = event.event_id
				memory_events[event.event_id] = 0
				# Capture eligibility now; a later belief vector must never justify an earlier omission.
				var key: String = str(owner) + ":" + str(interpretation.facts.attributed_subject_id)
				omission_allowed[event.event_id] = false
				if latest.has(key):
					var prior: Dictionary = events[latest[key]].facts.new_values
					var change: Dictionary = Rules.belief_change(prior, interpretation.facts.belief_effects, interpretation.facts.confidence_bps)
					omission_allowed[event.event_id] = change.new_values == prior
			"human.belief_updated":
				if not Schema.exact(facts, ["old_values", "signed_deltas", "new_values", "subject_id", "interpretation_event_id", "memory_created_event_id"]): return false
				if not facts.subject_id is int or not subjects.has(facts.subject_id) or not facts.interpretation_event_id is int or not interpretations.has(facts.interpretation_event_id): return false
				if not facts.memory_created_event_id is int or not memory_events.has(facts.memory_created_event_id) or memory_events[facts.memory_created_event_id] != 0: return false
				var interpretation: Dictionary = events[facts.interpretation_event_id]
				var memory_event: Dictionary = events[facts.memory_created_event_id]
				if interpretation.actors != [owner] or memory_event.actors != [owner] or interpretation.facts.attributed_subject_id != facts.subject_id or interpretations[interpretation.event_id] != memory_event.event_id: return false
				if event.parent_event_ids != [interpretation.event_id, memory_event.event_id] or event.targets != [facts.subject_id]: return false
				if not Schema.normalized(facts.old_values, Rules.zero_values().keys()): return false
				var change: Dictionary = Rules.belief_change(facts.old_values, interpretation.facts.belief_effects, interpretation.facts.confidence_bps)
				if not same_data(facts.signed_deltas, change.signed_deltas) or not same_data(facts.new_values, change.new_values): return false
				var key: String = str(owner) + ":" + str(facts.subject_id)
				if latest.has(key) and facts.old_values != events[latest[key]].facts.new_values: return false
				if latest.has(key) and facts.new_values == facts.old_values: return false
				latest[key] = event.event_id
				memory_events[memory_event.event_id] = event.event_id
				beliefs[event.event_id] = owner
			_: return false
	# Reject partial controlled transactions and missing/mismatched final records.
	for observation_id: int in observations:
		if observations[observation_id] == 0: return false
	for interpretation_id: int in interpretations:
		var memory_event_id: int = interpretations[interpretation_id]
		if memory_event_id == 0: return false
		var has_subject: bool = events[interpretation_id].facts.attributed_subject_id != 0
		if not has_subject and memory_events[memory_event_id] != 0: return false
		if has_subject and memory_events[memory_event_id] == 0 and not omission_allowed[memory_event_id]: return false
	for key: String in latest:
		var update: Dictionary = events[latest[key]]
		var found: bool = false
		for belief: Dictionary in villagers[update.actors[0]].beliefs:
			if belief.subject_id == update.facts.subject_id:
				var expected: Dictionary = update.facts.new_values.duplicate(true)
				expected.merge({"subject_id": belief.subject_id, "last_update_event_id": update.event_id})
				if not same_data(belief, expected): return false
				found = true
		if not found: return false
	for villager: Dictionary in world.villagers:
		for belief: Dictionary in villager.beliefs:
			if events.has(belief.last_update_event_id) and events[belief.last_update_event_id].source_system == "human.meaning":
				var update: Dictionary = events[belief.last_update_event_id]
				if not beliefs.has(update.event_id) or beliefs[update.event_id] != villager.id or update.facts.subject_id != belief.subject_id: return false
	return true
