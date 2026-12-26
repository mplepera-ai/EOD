extends RefCounted
const Config = preload("res://simulation/humans/human_config.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const NEEDS: Array = ["hunger_bps", "energy_bps", "safety_bps", "social_bps", "health_bps"]
const MUTABLE_VILLAGER_FIELDS: Array = ["needs", "current_intent"]
const EMPTY_DICTIONARY: Dictionary = {}
const EMPTY_ARRAY: Array = []
const HUMAN_TAGS: Array = ["human"]
var _latest: Dictionary = {}
var _diagnostics: RefCounted = null

func seed_causes(ledger: RefCounted) -> void:
	# One history scan per transaction, never one scan per villager/cadence.
	for event: Dictionary in ledger.snapshot().events:
		if event.event_type == "human.need_threshold_crossed" and event.actors.size() == 1 and event.facts.get("need_key") in NEEDS:
			remember(event.actors[0], event.facts.need_key, event.event_id)

func remember(id: int, key: String, event_id: int) -> void:
	if not _latest.has(id): _latest[id] = {}
	_latest[id][key] = event_id

func emit(world: RefCounted, ledger: RefCounted, id: int, kind: String, facts: Dictionary, deltas: Dictionary, parents: Array, target: int = 0) -> int:
	if _diagnostics != null: _diagnostics.begin("decision_record_construction")
	var threshold: bool = kind == "human.need_threshold_crossed"
	var draft: Dictionary = {"event_type": kind, "tick": world.clock.tick(),
		"location": EMPTY_DICTIONARY if threshold else {}, "actors": [id],
		"targets": [target] if target != 0 else EMPTY_ARRAY if threshold else [],
		"source_system": "human.utility" if kind == "human.decision" else "human.maintenance",
		"initiating_command": "human_update", "parent_event_ids": EMPTY_ARRAY if threshold and parents.is_empty() else parents,
		"facts": facts, "state_deltas": deltas, "importance": "notable", "retention_policy": "full",
		"tags": HUMAN_TAGS if threshold else ["human"]}
	if _diagnostics != null: _diagnostics.end("decision_record_construction")
	if _diagnostics != null: _diagnostics.begin("event_ledger_staging")
	var event_id: int = ledger.record_owned_threshold_event(draft) if kind == "human.need_threshold_crossed" else ledger.record_owned_event(draft)
	if _diagnostics != null:
		_diagnostics.end("event_ledger_staging")
		if event_id != 0: _diagnostics.count("ledger_events")
	return event_id

func thresholds(world: RefCounted, ledger: RefCounted, before: Dictionary, after: Dictionary, evidence: Array) -> bool:
	return thresholds_from_needs(world, ledger, before.needs, after, evidence)

func thresholds_from_needs(world: RefCounted, ledger: RefCounted, before_needs: Dictionary, after: Dictionary, evidence: Array) -> bool:
	for key: String in NEEDS:
		var old_value: int = before_needs[key]
		var new_value: int = after.needs[key]
		if not Config.crosses_band(old_value, new_value): continue
		var event_id: int = emit(world, ledger, after.id, "human.need_threshold_crossed",
			{"need_key": key, "old_value": old_value, "new_value": new_value,
				"old_band": Config.band(old_value), "new_band": Config.band(new_value)},
			{key: {"before": old_value, "after": new_value}}, evidence)
		if event_id == 0: return false
		remember(after.id, key, event_id)
	return true

func threshold_if_crossed(world: RefCounted, ledger: RefCounted, after: Dictionary, key: String, old_value: int, new_value: int, evidence: Array) -> bool:
	if not Config.crosses_band(old_value, new_value): return true
	var old_band: String = Config.band(old_value)
	var new_band: String = Config.band(new_value)
	var event_id: int
	if evidence.is_empty():
		event_id = ledger.record_threshold_crossing(world.clock.tick(), after.id, key, old_value, new_value,
			old_band, new_band, _diagnostics)
		if _diagnostics != null and event_id != 0: _diagnostics.count("ledger_events")
	else:
		if _diagnostics != null: _diagnostics.begin("threshold_event_construction")
		var facts: Dictionary = {"need_key": key, "old_value": old_value, "new_value": new_value,
			"old_band": old_band, "new_band": new_band}
		var deltas: Dictionary = {key: {"before": old_value, "after": new_value}}
		if _diagnostics != null: _diagnostics.end("threshold_event_construction")
		event_id = emit(world, ledger, after.id, "human.need_threshold_crossed", facts, deltas, evidence)
	if event_id == 0: return false
	remember(after.id, key, event_id)
	return true

func drift_and_thresholds(world: RefCounted, ledger: RefCounted, after: Dictionary, evidence: Array) -> bool:
	# Retain five scalars rather than duplicating the complete needs dictionary for
	# every villager. Drift is still completed before crossings are emitted.
	var old_hunger: int = after.needs.hunger_bps
	var old_energy: int = after.needs.energy_bps
	var old_social: int = after.needs.social_bps
	var old_health: int = after.needs.health_bps
	after.needs.hunger_bps = mini(10000, old_hunger + 220)
	after.needs.energy_bps = mini(10000, old_energy + 160)
	after.needs.social_bps = mini(10000, old_social + 25)
	after.needs.health_bps = after.health.acute_urgency_bps
	return threshold_if_crossed(world, ledger, after, "hunger_bps", old_hunger, after.needs.hunger_bps, evidence) \
		and threshold_if_crossed(world, ledger, after, "energy_bps", old_energy, after.needs.energy_bps, evidence) \
		and threshold_if_crossed(world, ledger, after, "social_bps", old_social, after.needs.social_bps, evidence) \
		and threshold_if_crossed(world, ledger, after, "health_bps", old_health, after.needs.health_bps, evidence)

func decide(world: RefCounted, ledger: RefCounted, villager: Dictionary, context: Dictionary, evidence: Array, trusted_provider_input: bool = false) -> bool:
	if _diagnostics != null: _diagnostics.begin("context_utility_evaluation")
	if _diagnostics != null: _diagnostics.begin("context_validation")
	# The cadence provider stores only contexts validated by WorldSession and its
	# default is valid by construction. Explicit update callers still validate here.
	var valid_context: bool = trusted_provider_input or Context.valid(context, villager.id, world.humans)
	if _diagnostics != null: _diagnostics.end("context_validation")
	if not valid_context or world.clock.tick() > Fixed.MAX - Config.CADENCE: return false
	var old: Variant = villager.current_intent
	if old != null and old.action_key == "idle" and old.target_id == 0 and Selector.idle_only(context):
		if _diagnostics != null:
			_diagnostics.end("context_utility_evaluation")
			_diagnostics.count("no_decision")
		return true
	if _diagnostics != null: _diagnostics.begin("utility_choose")
	var choice: Dictionary = Selector.choose(villager, context, world.rng)
	if _diagnostics != null: _diagnostics.end("utility_choose")
	if _diagnostics != null: _diagnostics.end("context_utility_evaluation")
	if old != null and old.action_key == choice.selected_action and old.target_id == choice.selected_target:
		if _diagnostics != null: _diagnostics.count("no_decision")
		return true # Keep original decision and scheduling metadata; global cadence still reevaluates.
	if _diagnostics != null: _diagnostics.count("decision_events")
	if _diagnostics != null: _diagnostics.begin("decision_record_construction")
	if _diagnostics != null: _diagnostics.begin("decision_materialize")
	var trace: Dictionary = Selector.materialize(villager, context, choice)
	if _diagnostics != null: _diagnostics.end("decision_materialize")
	var parents: Array = evidence.duplicate()
	for event_id: int in _latest.get(villager.id, {}).values():
		if not event_id in parents: parents.append(event_id)
	parents.sort()
	if _diagnostics != null: _diagnostics.end("decision_record_construction")
	var event_id: int = emit(world, ledger, villager.id, "human.decision", trace,
		{"previous_intent": old, "action_key": trace.selected_action, "target_id": trace.selected_target}, parents, trace.selected_target)
	if event_id == 0: return false
	var new_intent: Dictionary = {"action_key": trace.selected_action, "target_id": trace.selected_target,
		"decision_event_id": event_id, "start_tick": world.clock.tick(), "planned_end_tick": world.clock.tick() + Config.CADENCE, "status": "active"}
	world.humans._freeze(new_intent)
	villager.current_intent = new_intent
	return true

func step(world: RefCounted, ledger: RefCounted, ids: Array, provider: RefCounted) -> bool:
	for id: int in ids:
		if _diagnostics != null: _diagnostics.begin("villager_retrieval_copy")
		var after: Dictionary = world.humans._maintenance_villager(id)
		if _diagnostics != null: _diagnostics.end("villager_retrieval_copy")
		if _diagnostics != null: _diagnostics.begin("need_drift_threshold")
		var thresholds_valid: bool = drift_and_thresholds(world, ledger, after, [])
		if _diagnostics != null: _diagnostics.end("need_drift_threshold")
		if not thresholds_valid: return false
		# Provider-owned classification is updated with the stored context. An existing
		# matching idle intent can therefore skip five dictionary reads and utility entry.
		if after.current_intent != null and after.current_intent.action_key == "idle" \
			and after.current_intent.target_id == 0 and world.clock.tick() <= Fixed.MAX - Config.CADENCE \
			and provider._maintenance_idle_only(id):
			if _diagnostics != null:
				_diagnostics.begin("idle_context_fast_path")
				_diagnostics.end("idle_context_fast_path")
				_diagnostics.count("no_decision")
			continue
		if _diagnostics != null: _diagnostics.begin("context_provider_lookup")
		var context: Dictionary = provider._maintenance_context_for(id)
		if _diagnostics != null: _diagnostics.end("context_provider_lookup")
		if not decide(world, ledger, after, context, [], true): return false
		if _diagnostics != null: _diagnostics.begin("villager_replacement")
		# Direct transaction-private record is already installed in the candidate.
		if _diagnostics != null: _diagnostics.end("villager_replacement")
	return true
