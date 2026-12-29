extends RefCounted
const Fixed = preload("res://core/numeric/fixed_point.gd")
const ACTIONS: Array = ["attend_focus", "construct_sacred_focus", "eat", "fetch_water", "idle", "pray", "rest", "seek_care", "seek_safety", "set_table", "socialize", "tend_crops"]
const PRESSURE: Dictionary = {"set_table":"hunger_bps","attend_focus":"social_bps","construct_sacred_focus":"social_bps","pray":"social_bps","fetch_water":"hunger_bps", "tend_crops":"hunger_bps", "eat": "hunger_bps", "idle": "", "rest": "energy_bps", "seek_care": "health_bps", "seek_safety": "safety_bps", "socialize": "social_bps"}
const WEIGHTS: Dictionary = {"set_table":{},"attend_focus":{},"construct_sacred_focus":{},"pray":{},"fetch_water":{}, "tend_crops":{}, "eat": {}, "idle": {}, "rest": {"caution": 1000, "boldness": -500},
	"seek_care": {"caution": 2000, "boldness": -1000}, "seek_safety": {"caution": 3000, "boldness": -2500}, "socialize": {"sociability": 3000}}
const STREAM: String = "human.utility_tiebreak"

static func feasible(action: String, context: Dictionary) -> bool:
	match action:
		"attend_focus", "construct_sacred_focus", "pray", "fetch_water","set_table","tend_crops": return context.has("field") and context.field.action==action
		"eat": return context.food_available
		"rest": return context.rest_available
		"seek_care": return context.care_available
		"seek_safety": return context.safety_destination_available
		"socialize": return context.social_partner_id != 0
	return action == "idle"

static func apply_bps_modifier(score: int, bps: int) -> int:
	return Fixed.multiply_nonnegative(score, bps).value

static func score_candidate(action: String, villager: Dictionary, target: int) -> Dictionary:
	var pressure: String = PRESSURE[action]
	var need: int = 0 if pressure.is_empty() else villager.needs[pressure]
	@warning_ignore("integer_division")
	var base: int = 5 if action == "idle" else clampi(need / 100, 0, 100)
	var contributions: Array = []
	var trait_bps: int = 10000
	for key: String in WEIGHTS[action]:
		var centered: int = villager.traits[key] - 5000
		var contribution: int = Fixed.multiply(centered, WEIGHTS[action][key]).value
		contributions.append({"trait_key": key, "centered_bps": centered, "weight_bps": WEIGHTS[action][key], "contribution_bps": contribution})
		trait_bps += contribution
	trait_bps = clampi(trait_bps, 2500, 20000)
	# ADR-033: ordered extensible chain; only these two terms are authorized.
	var chain: Array = [{"key": "trait", "bps": trait_bps}, {"key": "context", "bps": 10000}]
	var score: int = base
	for modifier: Dictionary in chain:
		modifier.input = score
		score = apply_bps_modifier(score, modifier.bps)
		modifier.output = score
	var current: Variant = villager.current_intent
	var continuation: int = 5 if current != null and current.action_key == action and current.target_id == target else 0
	return {"action_key": action, "target_id": target, "pressure_key": pressure, "need_bps": need,
		"base_desire": base, "trait_contributions": contributions, "modifiers": chain,
		"continuation_component": continuation, "bounded_adjustment": continuation, "final_score": clampi(score + continuation, 0, 10000)}

static func target_for(action: String, context: Dictionary) -> int:
	if action=="socialize": return context.social_partner_id
	if action in ["attend_focus", "construct_sacred_focus", "pray", "fetch_water","set_table","tend_crops"]: return context.field.site
	return 0

static func select(villager: Dictionary, context: Dictionary, rng: RefCounted) -> Dictionary:
	var candidates: Array = []
	var ties: Array = []
	var best: int = -1
	for action: String in ACTIONS:
		if not feasible(action, context): continue
		var target := target_for(action,context)
		var candidate: Dictionary = score_candidate(action, villager, target)
		candidates.append(candidate)
		if candidate.final_score > best:
			best = candidate.final_score
			ties = [candidate]
		elif candidate.final_score == best:
			ties.append(candidate)
	var index: int = 0
	var tie_break: Dictionary = {}
	if ties.size() > 1:
		var draw: int = rng.draw(STREAM)
		index = draw % ties.size()
		var keys: Array = []
		for candidate: Dictionary in ties: keys.append(candidate.action_key)
		tie_break = {"stream": STREAM, "action_keys": keys, "draw": draw, "selected_index": index}
	return {"candidates": candidates, "selected_action": ties[index].action_key,
		"selected_target": ties[index].target_id, "tie_break": tie_break,
		"input": {"needs": villager.needs.duplicate(true), "traits": villager.traits.duplicate(true),
			"previous_intent": villager.current_intent, "context": context.duplicate(true)}}

static func exact(value: Variant, keys: Array) -> bool:
	if not value is Dictionary or value.size() != keys.size(): return false
	for key: String in keys:
		if not value.has(key): return false
	return true

static func valid_trace(trace: Variant, owner: int, villagers: Dictionary, drought := false, focus := false, village := false) -> bool:
	if not exact(trace, ["candidates", "selected_action", "selected_target", "tie_break", "input"]): return false
	if not exact(trace.input, ["needs", "traits", "previous_intent", "context"]): return false
	var input: Dictionary = trace.input
	if not exact(input.needs, ["hunger_bps", "energy_bps", "safety_bps", "social_bps", "health_bps"]): return false
	if not exact(input.traits, ["curiosity", "caution", "sociability", "skepticism", "compassion", "ambition", "boldness"]): return false
	for value: Variant in input.needs.values() + input.traits.values():
		if not Fixed.in_range(value): return false
	var fields := ["food_available", "rest_available", "safety_destination_available", "social_partner_id", "care_available"]
	if drought and input.context is Dictionary and input.context.has("field"):
		if not preload("res://ai/humans/action_context.gd").valid_work(input.context.field,focus,village): return false
		fields.append("field")
	if not exact(input.context,fields): return false
	for key: String in ["food_available", "rest_available", "safety_destination_available", "care_available"]:
		if not input.context[key] is bool: return false
	var partner: Variant = input.context.social_partner_id
	if not partner is int or (partner != 0 and (partner == owner or not villagers.has(partner))): return false
	var old: Variant = input.previous_intent
	if old != null:
		if not village and old is Dictionary and old.get("action_key")=="set_table": return false
		if not exact(old, ["action_key", "target_id", "decision_event_id", "start_tick", "planned_end_tick", "status"]): return false
		if not old.action_key in ACTIONS or not old.target_id is int: return false
	if not trace.candidates is Array or not trace.tie_break is Dictionary: return false
	var expected: Array = []
	var ties: Array = []
	var best: int = -1
	var villager: Dictionary = {"needs": input.needs, "traits": input.traits, "current_intent": old}
	for action: String in ACTIONS:
		if not feasible(action, input.context): continue
		var target := target_for(action,input.context)
		var candidate: Dictionary = score_candidate(action, villager, target)
		expected.append(candidate)
		if candidate.final_score > best:
			best = candidate.final_score
			ties = [candidate]
		elif candidate.final_score == best: ties.append(candidate)
	if expected != trace.candidates: return false
	var index: int = 0
	if ties.size() == 1:
		if not trace.tie_break.is_empty(): return false
	else:
		var tie: Dictionary = trace.tie_break
		if not exact(tie, ["stream", "action_keys", "draw", "selected_index"]): return false
		if tie.stream != STREAM or not Fixed.in_range(tie.draw, 0, 4294967295) or not tie.selected_index is int: return false
		var keys: Array = []
		for candidate: Dictionary in ties: keys.append(candidate.action_key)
		index = tie.draw % ties.size()
		if tie.action_keys != keys or tie.selected_index != index: return false
	return trace.selected_action == ties[index].action_key and trace.selected_target is int and trace.selected_target == ties[index].target_id
