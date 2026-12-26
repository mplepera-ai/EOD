extends RefCounted
## Generic fixed-point meaning rules. No source/world search or theology semantics.
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Schema = preload("res://domain/humans/human_schema.gd")
const DIMENSIONS: Array = ["recognition", "devotion", "trust", "fear", "reverence", "dependence"]
const STREAM: String = "human.interpretation_tiebreak"
const CANDIDATE_KEYS: Array = ["interpretation_key", "base_support_bps", "trait_weights", "evidence_weights", "attributed_subject_id", "belief_effects", "valence_key"]

static func perceive(facts: Dictionary, input: Variant) -> Dictionary:
	if not Schema.exact(input, ["visibility_bps", "distance_quality_bps", "attention_bps", "perceivable_fact_keys"]): return {"ok": false}
	for key: String in ["visibility_bps", "distance_quality_bps", "attention_bps"]:
		if not Fixed.in_range(input[key]): return {"ok": false}
	if not input.perceivable_fact_keys is Array: return {"ok": false}
	var seen: Dictionary = {}
	for key: Variant in input.perceivable_fact_keys:
		if not key is String or key.is_empty() or not facts.has(key) or seen.has(key): return {"ok": false}
		seen[key] = true
	var keys: Array = seen.keys()
	keys.sort()
	var perceived: Dictionary = {}
	for key: String in keys: perceived[key] = facts[key]
	var quality: int = Fixed.multiply_nonnegative(input.visibility_bps, input.distance_quality_bps).value
	quality = Fixed.multiply_nonnegative(quality, input.attention_bps).value
	return {"ok": true, "quality_bps": quality, "perceived_facts": perceived.duplicate(true)}

static func signed_weights(value: Variant, allowed: Array, bound: int) -> bool:
	if not value is Dictionary: return false
	for key: Variant in value:
		if not key is String or not key in allowed or not Fixed.in_range(value[key], -bound, bound): return false
	return true

static func candidate_valid(candidate: Variant, subjects: Dictionary) -> bool:
	if not Schema.exact(candidate, CANDIDATE_KEYS): return false
	if not candidate.interpretation_key is String or candidate.interpretation_key.is_empty() or not candidate.valence_key is String or candidate.valence_key.is_empty(): return false
	if not Fixed.in_range(candidate.base_support_bps) or not candidate.attributed_subject_id is int: return false
	if candidate.attributed_subject_id != 0 and not subjects.has(candidate.attributed_subject_id): return false
	if not signed_weights(candidate.trait_weights, Schema.TRAITS, 10000) or not signed_weights(candidate.belief_effects, DIMENSIONS, 5000): return false
	if not candidate.evidence_weights is Dictionary: return false
	for key: Variant in candidate.evidence_weights:
		if not key is String or key.is_empty() or not Fixed.in_range(candidate.evidence_weights[key], -10000, 10000): return false
	return true

static func sorted_candidates(candidates: Array, subjects: Dictionary) -> Array:
	if candidates.is_empty(): return []
	var by_key: Dictionary = {}
	for candidate: Variant in candidates:
		if not candidate_valid(candidate, subjects) or by_key.has(candidate.interpretation_key): return []
		by_key[candidate.interpretation_key] = candidate.duplicate(true)
	var keys: Array = by_key.keys()
	keys.sort()
	var sorted: Array = []
	for key: String in keys: sorted.append(by_key[key])
	return sorted

static func score(candidate: Dictionary, traits: Dictionary, observation: Dictionary) -> Dictionary:
	var total: int = candidate.base_support_bps
	var trait_parts: Array = []
	var evidence_parts: Array = []
	var keys: Array = candidate.trait_weights.keys()
	keys.sort()
	for key: String in keys:
		var centered: int = traits[key] - 5000
		var contribution: int = Fixed.multiply(centered, candidate.trait_weights[key]).value
		trait_parts.append({"trait_key": key, "centered_bps": centered, "weight_bps": candidate.trait_weights[key], "contribution_bps": contribution})
		total += contribution
	keys = candidate.evidence_weights.keys()
	keys.sort()
	for key: String in keys:
		var value: Variant = observation.quality_bps if key == "observation_quality_bps" else observation.perceived_facts.get(key)
		# Missing, hidden, nonnumeric and out-of-range evidence is a rejection, not an implicit zero.
		if not Fixed.in_range(value): return {}
		var contribution: int = Fixed.multiply(value, candidate.evidence_weights[key]).value
		evidence_parts.append({"evidence_key": key, "evidence_bps": value, "weight_bps": candidate.evidence_weights[key], "contribution_bps": contribution})
		total += contribution
	return {"candidate": candidate.duplicate(true), "trait_contributions": trait_parts,
		"evidence_contributions": evidence_parts, "support_bps": clampi(total, 0, 10000)}

static func interpret(candidates: Array, traits: Dictionary, observation: Dictionary, rng: RefCounted) -> Dictionary:
	var rows: Array = []
	var ties: Array = []
	var best: int = -1
	for candidate: Dictionary in candidates:
		var row: Dictionary = score(candidate, traits, observation)
		if row.is_empty(): return {}
		rows.append(row)
		if row.support_bps > best:
			best = row.support_bps
			ties = [row]
		elif row.support_bps == best: ties.append(row)
	var index: int = 0
	var tie: Dictionary = {}
	if ties.size() > 1:
		var draw: int = rng.draw(STREAM)
		index = draw % ties.size()
		var keys: Array = []
		for row: Dictionary in ties: keys.append(row.candidate.interpretation_key)
		tie = {"stream": STREAM, "interpretation_keys": keys, "draw": draw, "selected_index": index}
	var chosen: Dictionary = ties[index].candidate
	return {"candidates": rows, "selected_key": chosen.interpretation_key, "confidence_bps": best,
		"attributed_subject_id": chosen.attributed_subject_id, "belief_effects": chosen.belief_effects.duplicate(true),
		"valence_key": chosen.valence_key, "tie_break": tie, "trait_inputs": traits.duplicate(true)}

static func zero_values() -> Dictionary:
	var values: Dictionary = {}
	for dimension: String in DIMENSIONS: values[dimension + "_bps"] = 0
	return values

static func belief_change(old: Dictionary, effects: Dictionary, confidence: int) -> Dictionary:
	var deltas: Dictionary = {}
	var values: Dictionary = {}
	for dimension: String in DIMENSIONS:
		var key: String = dimension + "_bps"
		var delta: int = Fixed.multiply(effects.get(dimension, 0), confidence).value
		deltas[key] = delta
		values[key] = clampi(old[key] + delta, 0, 10000)
	return {"old_values": old.duplicate(true), "signed_deltas": deltas, "new_values": values}
