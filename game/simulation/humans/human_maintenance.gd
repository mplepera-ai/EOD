extends RefCounted
const Config = preload("res://simulation/humans/human_config.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const NEEDS: Array = ["hunger_bps", "energy_bps", "safety_bps", "social_bps", "health_bps"]
var _latest: Dictionary = {}

func seed_causes(ledger: RefCounted) -> void:
	# One history scan per transaction, never one scan per villager/cadence.
	for event: Dictionary in ledger.snapshot().events:
		if event.event_type == "human.need_threshold_crossed" and event.actors.size() == 1 and event.facts.get("need_key") in NEEDS:
			remember(event.actors[0], event.facts.need_key, event.event_id)

func remember(id: int, key: String, event_id: int) -> void:
	if not _latest.has(id): _latest[id] = {}
	_latest[id][key] = event_id

func emit(world: RefCounted, ledger: RefCounted, id: int, kind: String, facts: Dictionary, deltas: Dictionary, parents: Array, target: int = 0) -> int:
	return ledger.record_event({"event_type": kind, "tick": world.clock.tick(), "location": {}, "actors": [id],
		"targets": [target] if target != 0 else [], "source_system": "human.utility" if kind == "human.decision" else "human.maintenance",
		"initiating_command": "human_update", "parent_event_ids": parents, "facts": facts,
		"state_deltas": deltas, "importance": "notable", "retention_policy": "full", "tags": ["human"]})

func thresholds(world: RefCounted, ledger: RefCounted, before: Dictionary, after: Dictionary, evidence: Array) -> bool:
	for key: String in NEEDS:
		var old_band: String = Config.band(before.needs[key])
		var new_band: String = Config.band(after.needs[key])
		if old_band == new_band: continue
		var event_id: int = emit(world, ledger, after.id, "human.need_threshold_crossed",
			{"need_key": key, "old_value": before.needs[key], "new_value": after.needs[key], "old_band": old_band, "new_band": new_band},
			{key: {"before": before.needs[key], "after": after.needs[key]}}, evidence)
		if event_id == 0: return false
		remember(after.id, key, event_id)
	return true

func decide(world: RefCounted, ledger: RefCounted, villager: Dictionary, context: Dictionary, evidence: Array) -> bool:
	if not Context.valid(context, villager.id, world.humans, world.spell.get("profile") in ["drought","focus","village"], world.spell.get("profile") in ["focus","village"], world.spell.get("profile")=="village") or world.clock.tick() > Fixed.MAX - Config.CADENCE: return false
	var trace: Dictionary = Selector.select(villager, context, world.rng)
	var old: Variant = villager.current_intent
	if old != null and old.action_key == trace.selected_action and old.target_id == trace.selected_target:
		return true # Keep original decision and scheduling metadata; global cadence still reevaluates.
	var parents: Array = evidence.duplicate()
	if context.has("field") and trace.selected_action==context.field.action:
		parents.append(context.field.evidence)
	for event_id: int in _latest.get(villager.id, {}).values():
		if not event_id in parents: parents.append(event_id)
	parents.sort()
	var event_id: int = emit(world, ledger, villager.id, "human.decision", trace,
		{"previous_intent": old, "action_key": trace.selected_action, "target_id": trace.selected_target}, parents, trace.selected_target)
	if event_id == 0: return false
	villager.current_intent = {"action_key": trace.selected_action, "target_id": trace.selected_target,
		"decision_event_id": event_id, "start_tick": world.clock.tick(), "planned_end_tick": world.clock.tick() + Config.CADENCE, "status": "active"}
	return true

func step(world: RefCounted, ledger: RefCounted, ids: Array, provider: RefCounted) -> bool:
	for id: int in ids:
		var before: Dictionary = world.humans.read("villagers", id)
		var after: Dictionary = before.duplicate(true)
		for key: String in Config.DRIFT: after.needs[key] = mini(10000, after.needs[key] + Config.DRIFT[key])
		after.needs.health_bps = after.health.acute_urgency_bps
		if not thresholds(world, ledger, before, after, []) or not decide(world, ledger, after, provider.context_for(id), []): return false
		world.humans.replace_villager(after)
	return true
