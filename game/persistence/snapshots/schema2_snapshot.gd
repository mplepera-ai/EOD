extends RefCounted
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

static func valid_snapshot(data: Variant, drought := false, focus := false, village := false) -> bool:
	if not exact(data, ["world", "ledger"]) or not data_only(data):
		return false
	if not exact(data.world, ["world_id", "seed", "tick", "entity_next", "identities", "rng_streams", "settlements", "households", "villagers", "memories"]):
		return false
	var prior: Dictionary = data.duplicate(true)
	for store: String in Human.STORES:
		prior.world.erase(store)
	if not Legacy.valid_snapshot(prior):
		return false
	if not Human.validate(data.world, data.ledger): return false
	var villagers: Dictionary = {}
	var events: Dictionary = {}
	for villager: Dictionary in data.world.villagers: villagers[villager.id] = villager
	for event: Dictionary in data.ledger.events: events[event.event_id] = event
	for event: Dictionary in data.ledger.events:
		if event.source_system == "human.utility" and not valid_decision(event, event.event_id, villagers, events, drought, focus, village): return false
	return Meaning.validate(data.world, data.ledger)

static func valid_decision(event: Dictionary, event_id: int, villagers: Dictionary, events: Dictionary, drought := false, focus := false, village := false) -> bool:
	if event.event_type != "human.decision" or event.actors.size() != 1 or not villagers.has(event.actors[0]): return false
	if not Selector.valid_trace(event.facts, event.actors[0], villagers, drought, focus, village): return false
	var old: Variant = event.facts.input.previous_intent
	if old != null and (not Human.valid_intent(old, event.actors[0], event.tick, villagers, events) or old.decision_event_id >= event_id): return false
	return event.targets == ([event.facts.selected_target] if event.facts.selected_target != 0 else [])
