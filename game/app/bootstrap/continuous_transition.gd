extends RefCounted
## A revision is issued only after external validation or a proved transition.
## Every mutable store is owned by one fork. Only sealed event nodes are shared.
const Ledger = preload("res://events/event_ledger.gd")
const Routine = preload("res://simulation/humans/settlement_routine.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const Shape = preload("res://persistence/snapshots/schema1_snapshot.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")

static func seal(world: RefCounted, ledger: RefCounted) -> Dictionary:
	var revision := {"world":world, "ledger":ledger, "root":ledger.seal(),
		"tick":world.clock.tick(), "next":world.entity_allocator.next_value(),
		"seed":world.seed, "id":world.world_id, "rng":world.rng.snapshot(),
		"spell":world.spell, "stores":world.humans._stores,
		"space":world.spatial._state, "ids":world._identities}
	for key in ["rng","spell","stores","space","ids"]: Ledger._freeze(revision[key])
	revision.make_read_only()
	return revision

static func anchored(a: Dictionary, w: RefCounted, l: RefCounted) -> bool:
	return not a.is_empty() and is_same(w,a.world) and is_same(l,a.ledger) and l.anchored(a.root) \
		and a.tick==w.clock.tick() and a.next==w.entity_allocator.next_value() \
		and a.id==w.world_id and a.seed==w.seed and Same.same_data(a.rng,w.rng.snapshot()) \
		and is_same(a.spell,w.spell) and is_same(a.stores,w.humans._stores) \
		and is_same(a.space,w.spatial._state) and is_same(a.ids,w._identities)

# Compute one requested suffix only. Never take before-state from the proposal.
static func run(a: Dictionary, ticks: int, command: Dictionary) -> Dictionary:
	var world: RefCounted = a.world.fork_continuous()
	var ledger: RefCounted = a.ledger.fork_tick()
	if command.is_empty():
		if ticks<=0 or ticks>preload("res://core/numeric/fixed_point.gd").MAX-a.tick: return {}
		var maintenance := Routine.Maintenance.new()
		maintenance._latest = ledger.latest_causes()
		var ids: Array = world.humans.ordered_villager_ids()
		for i in ticks:
			if not Routine.advance(world,ledger,maintenance,ids): return {}
	else:
		if ticks!=0: return {}
		var quote := Spell.quote(world.spell,a.tick,command.get("power"),command.get("target"),world.snapshot(true))
		if quote.has("error") or not Same.same_data(quote,command): return {}
		if not Routine.cast(world,ledger,quote): return {}
	return {"world":world,"ledger":ledger}

static func proposal(staged: Dictionary) -> Dictionary:
	return {"world":staged.world.snapshot(true),"events":staged.ledger.staged_events(),
		"event_next":staged.ledger.next_id(),"latest":staged.ledger.latest_causes()}

# Independent fork, exact typed endpoint and ordered append comparison. The
# proposal is never adopted, even on success. Derive edges from ordered parents.
static func prove(a: Dictionary, ticks: int, command: Dictionary, data: Dictionary) -> Dictionary:
	var proof := run(a,ticks,command)
	if proof.is_empty(): return {}
	var ledger: RefCounted = proof.ledger
	var world: RefCounted = proof.world
	if not is_same(ledger._base_index,a.root.root) or ledger._base_next!=a.root.next: return {}
	if not Same.same_data(data,{"world":world.snapshot(true),"events":ledger._tail,
			"event_next":ledger.next_id(),"latest":ledger.latest_causes()}): return {}
	if world.clock.tick()!=a.tick+ticks or ledger.next_id()!=a.root.next+ledger._tail.size(): return {}
	var last: int = a.tick
	var intents := {}
	var people: Dictionary = world.humans._stores.villagers
	for id in people: intents[id] = a.stores.villagers[id].current_intent
	for i in ledger._tail.size():
		var e: Dictionary = ledger._tail[i]
		if e.event_id!=a.root.next+i or e.tick<last or e.tick>world.clock.tick(): return {}
		if not is_same(e,ledger._record(e.event_id)): return {}
		var draft := e.duplicate()
		draft.erase("event_id")
		if not Shape.event_shape(draft): return {}
		for id in e.actors+e.targets:
			if not world.has_identity(id): return {}
		for parent in e.parent_event_ids:
			if parent>=e.event_id or ledger._record(parent).is_empty(): return {}
		last = e.tick
		if e.source_system!="human.utility": continue
		if e.event_type!="human.decision" or e.actors.size()!=1: return {}
		var actor: int = e.actors[0]
		if not people.has(actor) or not Selector.valid_trace(e.facts,actor,people,true,a.spell.profile in ["focus","village"],a.spell.profile=="village"): return {}
		if not Same.same_data(e.facts.input.previous_intent,intents[actor]): return {}
		var target: int = e.facts.selected_target
		if e.targets!=([target] if target else []): return {}
		intents[actor] = {"action_key":e.facts.selected_action,"target_id":target,
			"decision_event_id":e.event_id,"start_tick":e.tick,"planned_end_tick":e.tick+Config.CADENCE,"status":"active"}
	for id in people:
		if not Same.same_data(intents[id],people[id].current_intent): return {}
	return proof
