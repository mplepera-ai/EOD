extends RefCounted
## Application service owns domain and ledger; no circular domain/event dependency.
const Routine = preload("res://simulation/humans/settlement_routine.gd")
const Stories = preload("res://simulation/humans/story_exchange.gd")
const Local = preload("res://simulation/humans/local_witnesses.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const WorldState = preload("res://domain/world/world_state.gd")
const EventLedger = preload("res://events/event_ledger.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const Meaning = preload("res://simulation/humans/human_meaning.gd")
const HumanSchema = preload("res://domain/humans/human_schema.gd")
const SpatialSchema = preload("res://domain/spatial/spatial_schema.gd")
const SpatialQueries = preload("res://simulation/spatial/spatial_queries.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Continuous = preload("res://app/bootstrap/continuous_transition.gd")
var _revision := {}
var _work := {}
var _publishing := false
var _waiting: Array[Callable] = []
var _context_provider: RefCounted = Context.new()
var _world: RefCounted
var _ledger: RefCounted

func _init(seed_value: int = 1) -> void:
	_world = WorldState.new(seed_value)
	_ledger = EventLedger.new()

func advance_time(ticks: Variant) -> bool:
	if not ticks is int: return false
	if ticks < 0 or ticks > Fixed.MAX - _world.clock.tick():
		return false
	if _publishing: return false
	if not _revision.is_empty() and not Continuous.anchored(_revision,_world,_ledger): return false
	if not _world.spell.is_empty():
		_publishing = true
		var accepted := _advance_spell(ticks)
		_complete_publication()
		return accepted
	var target_tick: int = _world.clock.tick() + ticks
	var ids: Array = _world.humans.ordered_villager_ids()
	# Read scalar birth ticks from owned live records; no mutable reference escapes.
	# This preflight must not clone unrelated human stores on every clock-only tick.
	for id: int in ids:
		if not Fixed.age_ticks(target_tick, _world.humans._stores.villagers[id].birth_tick).ok:
			return false
	if ids.is_empty() or ticks == 0: return _world.clock.advance(ticks)
	# Before the next cadence, the clock is the only mutable authority. Range and
	# every villager age were checked above; later time preserves all references.
	if ticks < Config.CADENCE - _world.clock.tick() % Config.CADENCE:
		var clock: RefCounted = preload("res://core/time/simulation_clock.gd").new(target_tick)
		_world.clock = clock
		return true
	var world: RefCounted = WorldState.new()
	var before: Dictionary = _world.snapshot()
	var ledger: RefCounted = _ledger.fork_tick()
	world.restore_validated(before)
	var maintenance := Maintenance.new()
	maintenance._latest = ledger.latest_causes()
	var until_boundary: int = Config.CADENCE - world.clock.tick() % Config.CADENCE
	while until_boundary <= target_tick - world.clock.tick():
		world.clock.advance(until_boundary)
		if not maintenance.step(world, ledger, ids, _context_provider): return false
		until_boundary = Config.CADENCE
	world.clock.advance(target_tick - world.clock.tick())
	return _commit_tick(before, world, ledger)

func _commit_tick(before: Dictionary, world: RefCounted, ledger: RefCounted) -> bool:
	if not TickValidation.valid(before, world.snapshot(), _ledger, ledger): return false
	ledger.finish_tick()
	_world = world
	_ledger = ledger
	return true

func allocate_entity() -> int:
	# Awakened worlds issue identities only inside replayable transactions.
	if not _world.spell.is_empty(): return 0
	return _world.issue_identity()

func draw_random(stream_name: String) -> int:
	if _world.spell.get("profile") in ["settlement","drought","focus","village"] and stream_name.begins_with("human."): return -1
	if stream_name==Stories.STREAM and _world.spell.get("profile")=="stories": return -1
	if stream_name.is_empty() or stream_name.begins_with("$"):
		return -1
	if not _revision.is_empty():
		if _publishing or not Continuous.anchored(_revision,_world,_ledger): return -1
		var fork: RefCounted = _world.fork_continuous()
		var value: int = fork.rng.draw(stream_name)
		_world = fork
		_revision = Continuous.seal(_world,_ledger)
		return value
	return _world.rng.draw(stream_name)

func ordered_ids() -> Array:
	return _world.ordered_ids()

func record_event(draft: Dictionary) -> int:
	if _world.spell.get("profile") in ["witnesses","stories","settlement","drought","focus","village"] or draft.get("source_system") == Spell.SOURCE: return 0
	if not Validation.valid_draft(draft, _world.clock.tick(), _world, _ledger):
		return 0
	return _ledger.record_event(draft)

func event(id: int) -> Dictionary:
	return _ledger.event(id)

func query_causes(id: int, depth: int = 32) -> Array:
	return _ledger.query_causes(id, depth)

func snapshot() -> Dictionary:
	return {"world": _world.snapshot(), "ledger": _ledger.snapshot()}

func display_state() -> Dictionary:
	if _revision.is_empty(): return snapshot()
	var world: Dictionary = _world.snapshot(true)
	world.spell.erase("frames")
	world.spell.erase("gatherings")
	var display := {"world":world,"ledger":_ledger.display(world.spell)}
	EventLedger._freeze(display)
	return display

func live_work() -> Dictionary:
	return _work.merged({"published":_ledger.visits.duplicate()})

func restore_candidate(data: Dictionary) -> bool:
	if _publishing: return false
	if not _commit_candidate(data): return false
	# External world replacement starts a new provider-input lifecycle.
	_context_provider = Context.new()
	return true

func _commit_candidate(data: Dictionary) -> bool:
	if _publishing and not _revision.is_empty(): return false
	if not Validation.valid_snapshot(data):
		return false
	var world: RefCounted = WorldState.new()
	var ledger: RefCounted = EventLedger.new()
	world.restore_validated(data.world)
	ledger.restore_validated(data.ledger)
	_revision = Continuous.seal(world,ledger) if world.spell.get("profile") in ["drought","focus","village"] else {}
	_work = {}
	_world = world
	_ledger = ledger
	return true

func read_human(store: String, id: int) -> Dictionary:
	return _world.humans.read(store, id)

func villager_age_ticks(id: int) -> Dictionary:
	var villager: Dictionary = read_human("villagers", id)
	if villager.is_empty():
		return {"ok": false}
	return preload("res://core/numeric/fixed_point.gd").age_ticks(_world.clock.tick(), villager.birth_tick)

func register_settlement(name_seed: int, region_key: String) -> int:
	return _human_transaction("settlement", [name_seed, region_key]).get("id", 0)

func register_household(settlement_id: int, home_region_key: String, villagers: Array) -> Dictionary:
	return _human_transaction("household", [settlement_id, home_region_key, villagers])

func register_memory(fields: Dictionary) -> int:
	return _human_transaction("memory", [fields]).get("id", 0)

func _human_transaction(kind: String, arguments: Array) -> Dictionary:
	# No callbacks or externally observable mutation until the final validated swap.
	var state: Dictionary = snapshot()
	var world: RefCounted = WorldState.new()
	var ledger: RefCounted = EventLedger.new()
	world.restore_validated(state.world)
	ledger.restore_validated(state.ledger)
	var result: Dictionary = {}
	match kind:
		"settlement":
			var id: int = world.humans.register_settlement(world, arguments[0], arguments[1])
			if id == 0 or _registration_event(world, ledger, "settlement", id) == 0:
				return {}
			result = {"id": id}
		"household":
			result = world.humans.register_household(world, arguments[0], arguments[1], arguments[2])
			if result.is_empty():
				return {}
			var parent: int = _registration_event(world, ledger, "household", result.household_id)
			if parent == 0:
				return {}
			for member: int in result.member_ids:
				if _registration_event(world, ledger, "villager", member, [parent]) == 0:
					return {}
		"memory":
			var id: int = world.humans.register_memory(world, arguments[0])
			if id == 0:
				return {}
			var memory: Dictionary = world.humans.read("memories", id)
			var parents: Array = [memory.observation_event_id]
			if memory.interpretation_event_id != 0:
				parents.append(memory.interpretation_event_id)
			if _registration_event(world, ledger, "memory", id, parents) == 0:
				return {}
			result = {"id": id}
	var candidate: Dictionary = {"world": world.snapshot(), "ledger": ledger.snapshot()}
	if not _commit_candidate(candidate):
		return {}
	return result.duplicate(true)

func _registration_event(world: RefCounted, ledger: RefCounted, kind: String, id: int, parents: Array = []) -> int:
	var stores: Dictionary = {"settlement": "settlements", "household": "households", "villager": "villagers", "memory": "memories"}
	var event_type: String = "human." + kind + "_registered" if kind != "memory" else "human.memory_created"
	var actor: int = world.humans.read("memories", id).owner_id if kind == "memory" else id
	var draft: Dictionary = {"event_type": event_type, "tick": world.clock.tick(), "location": {}, "actors": [actor],
		"targets": [id] if kind == "memory" else [], "source_system": "human.registration", "initiating_command": "register_" + kind,
		"parent_event_ids": parents, "facts": {"record": world.humans.read(stores[kind], id)},
		"state_deltas": {"registered_id": id}, "importance": "foundational", "retention_policy": "full", "tags": ["registration"]}
	if not Validation.valid_draft(draft, world.clock.tick(), world, ledger):
		return 0
	return ledger.record_event(draft)

func villager_life_stage(id: int) -> String:
	var age: Dictionary = villager_age_ticks(id)
	return Config.life_stage(age.value) if age.ok else ""

func action_context(id: int) -> Dictionary:
	return _context_provider.context_for(id) if not read_human("villagers", id).is_empty() else {}

func set_action_context(id: int, context: Dictionary, reevaluate: bool = false, evidence: Array = []) -> bool:
	if read_human("villagers", id).is_empty() or not Context.valid(context, id, _world.humans): return false
	if not _human_update(id, {}, {}, context, reevaluate, evidence): return false
	_context_provider.supply(id, context)
	return true

func set_human_state(id: int, needs: Dictionary, health: Dictionary, reevaluate: bool = false, evidence: Array = []) -> bool:
	if not HumanSchema.normalized(needs, HumanSchema.NEEDS) or not HumanSchema.normalized(health, HumanSchema.HEALTH): return false
	if needs.health_bps != health.acute_urgency_bps: return false
	return _human_update(id, needs, health, _context_provider.context_for(id), reevaluate, evidence)

func reevaluate_intent(id: int, evidence: Array = []) -> bool:
	return _human_update(id, {}, {}, _context_provider.context_for(id), true, evidence)

func _human_update(id: int, needs: Dictionary, health: Dictionary, context: Dictionary, reevaluate: bool, evidence: Array) -> bool:
	if _world.spell.get("profile") in ["settlement","drought","focus","village"]: return false
	var before: Dictionary = read_human("villagers", id)
	if before.is_empty() or not HumanSchema.sorted_ids(evidence): return false
	for event_id: int in evidence:
		if _ledger.event(event_id).is_empty(): return false
	var world: RefCounted = WorldState.new()
	var ledger: RefCounted = EventLedger.new()
	world.restore_validated(_world.snapshot())
	ledger.restore_validated(_ledger.snapshot())
	var after: Dictionary = before.duplicate(true)
	if not needs.is_empty():
		after.needs = needs.duplicate(true)
		after.health = health.duplicate(true)
	var maintenance := Maintenance.new()
	maintenance.seed_causes(ledger)
	if not maintenance.thresholds(world, ledger, before, after, evidence): return false
	if reevaluate and not maintenance.decide(world, ledger, after, context, evidence): return false
	world.humans.replace_villager(after)
	return _commit_candidate({"world": world.snapshot(), "ledger": ledger.snapshot()})

func why_current_intent(id: int, depth: int = 32) -> Dictionary:
	var villager: Dictionary = read_human("villagers", id)
	if villager.is_empty() or villager.current_intent == null: return {}
	var decision: Dictionary = event(villager.current_intent.decision_event_id)
	return {"intent": villager.current_intent, "decision": decision,
		"causes": query_causes(decision.event_id, clampi(depth, 0, 32))}

func process_human_event(source_event_id: int, observer_ids: Array, perception_inputs: Array, candidates: Array) -> Dictionary:
	if _world.spell.get("profile") in ["witnesses","stories","settlement","drought","focus","village"]: return {"ok":false}
	var world: RefCounted = WorldState.new()
	var ledger: RefCounted = EventLedger.new()
	world.restore_validated(_world.snapshot())
	ledger.restore_validated(_ledger.snapshot())
	var result: Dictionary = Meaning.process(world, ledger, source_event_id, observer_ids, perception_inputs, candidates)
	if not result.ok or not _commit_candidate({"world": world.snapshot(), "ledger": ledger.snapshot()}): return {"ok": false}
	return result.duplicate(true)

func why_interpretation(owner_id: int, interpretation_id: int) -> Dictionary:
	var interpretation: Dictionary = event(interpretation_id)
	if interpretation.get("source_system") != "human.meaning" or interpretation.get("event_type") != "human.interpretation" or interpretation.actors != [owner_id]: return {}
	var observation: Dictionary = event(interpretation.facts.observation_event_id)
	var source: Dictionary = event(observation.facts.source_event_id)
	# Explicitly project the source to identity/time/type. Hidden actual facts are not villager knowledge.
	return {"interpretation": interpretation, "observation": observation,
		"source_reference": {"event_id": source.event_id, "event_type": source.event_type, "tick": source.tick},
		"causes": query_causes(interpretation_id, 3)}

func why_memory(owner_id: int, memory_id: int) -> Dictionary:
	var memory: Dictionary = read_human("memories", memory_id)
	if memory.get("owner_id") != owner_id: return {}
	var chain: Dictionary = why_interpretation(owner_id, memory.interpretation_event_id)
	if chain.is_empty(): return {"memory": memory, "meaning_evidence_available": false}
	chain.memory = memory
	return chain

func why_belief(owner_id: int, subject_id: int) -> Dictionary:
	var villager: Dictionary = read_human("villagers", owner_id)
	if villager.is_empty(): return {}
	for belief: Dictionary in villager.beliefs:
		if belief.subject_id != subject_id: continue
		var update: Dictionary = event(belief.last_update_event_id)
		if update.get("source_system") != "human.meaning" or update.get("event_type") != "human.belief_updated":
			return {"belief": belief, "meaning_evidence_available": false}
		var memory_event: Dictionary = event(update.facts.memory_created_event_id)
		var chain: Dictionary = why_memory(owner_id, memory_event.facts.record.id)
		chain.belief = belief
		chain.belief_update = update
		chain.memory_created = memory_event
		chain.causes = query_causes(update.event_id, 4)
		return chain
	return {}

func read_spatial(store: String, id: int = 0) -> Dictionary:
	return _world.spatial.read(store, id)

func spatial_within_radius(x_cm: Variant, z_cm: Variant, radius_cm: Variant) -> Array:
	return SpatialQueries.within_radius(_world.spatial.snapshot(), x_cm, z_cm, radius_cm)

func spatial_at_site(site_id: Variant) -> Array:
	return SpatialQueries.at_site(_world.spatial.snapshot(), site_id)

func spatial_containing_sites(x_cm: Variant, z_cm: Variant) -> Array:
	return SpatialQueries.containing_sites(_world.spatial.snapshot(), x_cm, z_cm)

func spatial_distance_squared(first: Variant, second: Variant) -> Dictionary:
	return SpatialQueries.distance_squared(_world.spatial.snapshot(), first, second)

func register_island(fields: Dictionary) -> int:
	return _register_spatial("island", fields)

func register_site(fields: Dictionary) -> int:
	return _register_spatial("sites", fields)

func register_world_object(fields: Dictionary) -> int:
	return _register_spatial("objects", fields)

func register_spatial_presence(fields: Dictionary) -> bool:
	return _register_spatial("presences", fields) != 0

func _register_spatial(store: String, fields: Dictionary) -> int:
	var state: Dictionary = snapshot()
	var spatial: Dictionary = state.world.spatial
	var record: Dictionary = fields.duplicate(true)
	var id: int = 0
	if store == "presences":
		if not SpatialSchema.exact(record, SpatialSchema.PRESENCE) or not record.entity_id is int: return 0
		id = record.entity_id
		spatial.presences.append(record)
		spatial.presences.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.entity_id < b.entity_id)
	else:
		var keys: Array = (SpatialSchema.ISLAND if store == "island" else SpatialSchema.SITE if store == "sites" else SpatialSchema.OBJECT).duplicate()
		var id_key: String = "island_id" if store == "island" else "site_id" if store == "sites" else "entity_id"
		keys.erase(id_key)
		if not SpatialSchema.exact(record, keys) or state.world.entity_next >= Fixed.MAX: return 0
		id = state.world.entity_next
		state.world.entity_next += 1
		state.world.identities.append(id)
		record[id_key] = id
		if store == "island":
			if spatial.island != null: return 0
			spatial.island = record
		else:
			spatial[store].append(record)
			if store == "objects":
				spatial.presences.append({"entity_id": id, "x_cm": record.x_cm, "z_cm": record.z_cm, "site_id": 0, "state": record.state})
	return id if _commit_candidate(state) else 0

func awaken(profile := "rain") -> bool:
	if not _world.spell.is_empty() or _world.clock.tick() != 0: return false
	var world := WorldState.new()
	world.restore_validated(_world.snapshot())
	world.spell = Spell.initial(world.issue_identity(),profile)
	if profile in ["witnesses","stories","settlement","drought","focus","village"]:
		# Only this scenario identifies the public hypothesis with the reserved subject.
		world.spell.legend = world.spell.divine.god if profile in ["focus","village"] else world.issue_identity()
	if profile in ["settlement","drought","focus","village"]:
		if world.spatial.snapshot().sites.size()!=(18 if profile in ["focus","village"] else 17 if profile=="drought" else 12): return false
		var ledger: RefCounted = _ledger.fork_tick()
		if not Routine.open(world,ledger): return false
		return _commit_candidate({"world":world.snapshot(),"ledger":ledger.snapshot()})
	return _commit_candidate({"world":world.snapshot(),"ledger":_ledger.snapshot()})

func preview_power(power: Variant, target: Variant) -> Dictionary:
	if _world.spell.is_empty(): return {"error":"No dry spell"}
	return Spell.quote(_world.spell,_world.clock.tick(),power,target,_world.snapshot() if power in ["move","sign","heal"] else {})

func request_checkpoint(writer: Callable) -> void:
	if _publishing: _waiting.append(writer)
	else: writer.call(snapshot())

func _complete_publication() -> void:
	_publishing = false
	var waiting := _waiting
	_waiting = []
	for writer in waiting: writer.call(snapshot())

func cast_power(cmd: Variant) -> Dictionary:
	if _publishing: return {"ok":false,"error":"Finishing previous action"}
	_publishing = true
	var receipt := _cast_power(cmd)
	_complete_publication()
	return receipt

func _cast_power(cmd: Variant) -> Dictionary:
	if not cmd is Dictionary or not Validation.data_only(cmd): return {"ok":false,"error":"Invalid request"}
	var expected := preview_power(cmd.get("power"),cmd.get("target"))
	if expected.has("error") or not Same.same_data(expected,cmd):
		return {"ok":false,"error":expected.get("error","Target changed. Select again.")}
	if not _revision.is_empty():
		var first: int = _ledger.next_id()
		if not _transition(0,expected): return {"ok":false,"error":"Could not commit miracle"}
		return {"ok":true,"event":event(first)}
	var world := WorldState.new()
	world.restore_validated(_world.snapshot())
	var ledger: RefCounted = _ledger.fork_tick()
	if world.spell.profile in ["settlement","drought","focus","village"]:
		var first: int = ledger.next_id()
		if not Routine.cast(world,ledger,expected) or not _commit_candidate({"world":world.snapshot(),"ledger":ledger.snapshot()}):
			return {"ok":false,"error":"Could not commit miracle"}
		return {"ok":true,"event":event(first)}
	var work := Spell.new(world.spell,world.clock.tick(),ledger.next_id())
	var physical := world.snapshot()
	work.apply(expected,physical)
	if expected.power == "move": world.spatial.restore_validated(physical.spatial)
	if expected.power == "heal":
		world.humans.replace_villager(Spell.Targets.find(physical.villagers,expected.target,"id"))
	if not _publish_spell(world,ledger,work): return {"ok":false,"error":"Could not commit miracle"}
	return {"ok":true,"event":event(work.first_id)}

func _witnesses(world: RefCounted, ledger: RefCounted, first: int) -> bool:
	return world.spell.profile not in ["witnesses","stories","settlement","drought","focus","village"] or Local.deliver(world,ledger,first)

func _publish_spell(world: RefCounted, ledger: RefCounted, work: RefCounted) -> bool:
	for draft: Dictionary in work.drafts:
		if ledger.record_event(draft) == 0: return false
	if not _witnesses(world,ledger,work.first_id): return false
	return _commit_candidate({"world":world.snapshot(),"ledger":ledger.snapshot()})

func _advance_spell(ticks: int) -> bool:
	if _world.spell.profile not in ["drought","focus","village"] and ticks > Spell.DURATION - _world.clock.tick(): return false
	if ticks == 0: return true
	if not _revision.is_empty(): return _transition(ticks,{})
	var world := WorldState.new()
	world.restore_validated(_world.snapshot())
	var ledger: RefCounted = _ledger.fork_tick()
	var maintenance := Maintenance.new()
	maintenance._latest = ledger.latest_causes()
	var ids: Array = world.humans.ordered_villager_ids()
	for i in range(ticks):
		if world.spell.profile in ["settlement","drought","focus","village"]:
			if not Routine.advance(world,ledger,maintenance,ids): return false
			continue
		if not world.clock.advance(1): return false
		var tick: int = world.clock.tick()
		if tick % Config.CADENCE == 0:
			if world.spell.profile=="stories":
				if not Stories.opportunity(world,ledger,maintenance,ids): return false
			elif not maintenance.step(world,ledger,ids,_context_provider): return false
		var work := Spell.new(world.spell,tick,ledger.next_id())
		work.weather()
		for draft: Dictionary in work.drafts:
			if ledger.record_event(draft) == 0: return false
		if not work.drafts.is_empty() and not _witnesses(world,ledger,work.first_id): return false
	return _commit_candidate({"world":world.snapshot(),"ledger":ledger.snapshot()})

# Test seam deliberately exposes only a detached proposal, never the proof.
func _stage_live(_data: Dictionary) -> void:
	pass

func _transition(ticks: int, command: Dictionary) -> bool:
	var a := _revision
	if not _publishing or not Continuous.anchored(a,_world,_ledger): return false
	var staged := Continuous.run(a,ticks,command)
	if staged.is_empty(): return false
	var changes := Continuous.proposal(staged)
	_stage_live(changes)
	if not is_same(a,_revision) or not Continuous.anchored(a,_world,_ledger): return false
	var proof := Continuous.prove(a,ticks,command,changes)
	if proof.is_empty(): return false
	_work = {"prefix":a.root.count,"steps":ticks,"appended":changes.events.size(),
		"stage":staged.ledger.visits.duplicate(),"proof":proof.ledger.visits.duplicate()}
	_revision = Continuous.seal(proof.world,proof.ledger)
	_world = proof.world
	_ledger = proof.ledger
	return true
