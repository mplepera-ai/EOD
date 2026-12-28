extends RefCounted
const SpellCheck = preload("res://persistence/snapshots/spell_validation.gd")
const Schema2 = preload("res://persistence/snapshots/schema2_snapshot.gd")
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const Legacy = preload("res://persistence/snapshots/schema1_snapshot.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Meaning = preload("res://persistence/snapshots/meaning_validation.gd")
const Human = preload("res://domain/humans/human_schema.gd")

static func exact(value: Variant, keys: Array) -> bool:
	return Legacy.exact(value, keys)

static func integer(value: Variant, minimum: int = 0) -> bool:
	return Legacy.integer(value, minimum)

static func data_only(value: Variant, depth: int = 0) -> bool:
	return Legacy.data_only(value, depth)

static func unique_ids(value: Variant) -> bool:
	return Legacy.unique_ids(value)

static func event_shape(value: Dictionary) -> bool:
	return Legacy.event_shape(value)

static func valid_draft(draft: Dictionary, tick: int, world: RefCounted, ledger: RefCounted) -> bool:
	if not Legacy.valid_draft(draft, tick, world, ledger): return false
	if draft.source_system == "human.meaning": return false # Only the atomic meaning service publishes this pipeline.
	if draft.source_system != "human.utility": return true
	var villagers: Dictionary = {}
	for id: int in world.humans.ordered_villager_ids(): villagers[id] = world.humans.read("villagers", id)
	var events: Dictionary = {}
	for event: Dictionary in ledger.snapshot().events: events[event.event_id] = event
	return valid_decision(draft, ledger.next_id(), villagers, events)

static func valid_snapshot(data: Variant, legacy_spell := false) -> bool:
	if not exact(data, ["world", "ledger"]) or not data_only(data): return false
	if not data.world is Dictionary or not data.world.has("spatial"): return false
	var prior: Dictionary = data.duplicate(true)
	prior.world.erase("spatial")
	prior.world.erase("spell")
	var spell: Variant = data.world.get("spell")
	if not Schema2.valid_snapshot(prior,spell is Dictionary and spell.get("profile") in ["drought","focus","village"], spell is Dictionary and spell.get("profile") in ["focus","village"], spell is Dictionary and spell.get("profile")=="village"): return false
	# A replayed continuous ledger allocates exactly one id per append.
	if spell is Dictionary and spell.get("profile") in ["drought","focus","village"] and data.ledger.event_next!=data.ledger.events.size()+1: return false
	return Spatial.validate(data.world.spatial, data.world) and SpellCheck.valid(data.world,data.ledger.events,legacy_spell)

static func valid_decision(event: Dictionary, event_id: int, villagers: Dictionary, events: Dictionary) -> bool:
	if event.event_type != "human.decision" or event.actors.size() != 1 or not villagers.has(event.actors[0]): return false
	if not Selector.valid_trace(event.facts, event.actors[0], villagers): return false
	var old: Variant = event.facts.input.previous_intent
	if old != null and (not Human.valid_intent(old, event.actors[0], event.tick, villagers, events) or old.decision_event_id >= event_id): return false
	return event.targets == ([event.facts.selected_target] if event.facts.selected_target != 0 else [])
