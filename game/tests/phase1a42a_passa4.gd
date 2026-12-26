extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const IdAllocator = preload("res://core/ids/id_allocator.gd")
const Fault = preload("res://tests/fixtures/phase1a41_fault_session.gd")
var checks: int = 0
var failures: int = 0

func _initialize() -> void: call_deferred("run")
func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1; print("FAIL: ", label)

func cadence_transaction(owner: RefCounted) -> Dictionary:
	var world: RefCounted = owner._world.fork_maintenance()
	assert(world.clock.advance(12))
	var ledger: RefCounted = owner._ledger.fork_tick()
	var maintenance := Maintenance.new()
	maintenance._latest = ledger.latest_causes()
	assert(maintenance.step(world, ledger, world.humans.ordered_villager_ids(), owner._context_provider))
	return {"world": world, "ledger": ledger}

func mutate_villager(record: Dictionary, field: String) -> void:
	match field:
		"id": record.id += 1000
		"name_seed": record.name_seed += 1
		"birth_tick": record.birth_tick += 1
		"body_profile": record.body_profile = "adversarial"
		"household_id": record.household_id = 0
		"settlement_id": record.settlement_id = 0
		"alive": record.alive = false
		"health":
			var value: Dictionary = record.health.duplicate(true); value.condition_bps = 1; record.health = value
		"traits":
			var value: Dictionary = record.traits.duplicate(true); value.caution = 1; record.traits = value
		"memory_ids":
			var value: Array = record.memory_ids.duplicate(true); value.append(9999); record.memory_ids = value
		"beliefs":
			var value: Array = record.beliefs.duplicate(true); value.append({"adversarial": true}); record.beliefs = value

func run() -> void:
	var owner: RefCounted = Starting.create()
	check(owner.advance_time(132), "threshold fixture reaches tick 132")
	var before_material: String = Codec.new().encode(owner.snapshot())
	var valid: Dictionary = cadence_transaction(owner)
	check(valid.ledger._tail.size() == 40, "threshold fixture emits forty events")
	check(TickValidation.is_threshold_only_maintenance(owner._world, valid.world, owner._ledger, valid.ledger), "threshold-only route recognized")
	check(TickValidation.valid_threshold_only_maintenance(owner._world, valid.world, owner._ledger, valid.ledger), "valid threshold-only transaction accepted")
	check(Codec.new().encode(owner.snapshot()) == before_material, "candidate construction and mutation preserve authoritative before-image")
	var authorized_probe: RefCounted = owner._world.fork_maintenance()
	var probe: Dictionary = authorized_probe.humans._maintenance_villager(authorized_probe.humans.ordered_villager_ids()[0])
	probe.needs.hunger_bps += 1
	probe.current_intent = null
	check(Codec.new().encode(owner.snapshot()) == before_material, "every writable maintenance field is candidate-owned")

	var forbidden_fields: Array = ["id", "name_seed", "birth_tick", "body_profile", "household_id", "settlement_id",
		"alive", "health", "traits", "memory_ids", "beliefs"]
	for field: String in forbidden_fields:
		var attack: Dictionary = cadence_transaction(owner)
		mutate_villager(attack.world.humans._maintenance_villager(attack.world.humans.ordered_villager_ids()[0]), field)
		check(not TickValidation.valid_threshold_only_maintenance(owner._world, attack.world, owner._ledger, attack.ledger),
			"threshold validator rejects villager field: " + field)
	for store: String in ["settlements", "households", "memories"]:
		var attack: Dictionary = cadence_transaction(owner)
		attack.world.humans._stores[store] = attack.world.humans._stores[store].duplicate(true)
		check(not TickValidation.valid_threshold_only_maintenance(owner._world, attack.world, owner._ledger, attack.ledger),
			"threshold validator rejects replaced store: " + store)
	var spatial_attack: Dictionary = cadence_transaction(owner)
	spatial_attack.world.spatial._state = spatial_attack.world.spatial._state.duplicate(true)
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, spatial_attack.world, owner._ledger, spatial_attack.ledger), "threshold validator rejects spatial replacement")
	var world_id_attack: Dictionary = cadence_transaction(owner); world_id_attack.world.world_id += 1
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, world_id_attack.world, owner._ledger, world_id_attack.ledger), "threshold validator rejects world id")
	var seed_attack: Dictionary = cadence_transaction(owner); seed_attack.world.seed += 1
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, seed_attack.world, owner._ledger, seed_attack.ledger), "threshold validator rejects seed")
	var allocator_attack: Dictionary = cadence_transaction(owner)
	allocator_attack.world.entity_allocator = IdAllocator.new(allocator_attack.world.entity_allocator.next_value() + 1)
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, allocator_attack.world, owner._ledger, allocator_attack.ledger), "threshold validator rejects allocator mutation")
	var identity_attack: Dictionary = cadence_transaction(owner); identity_attack.world._identities[9999] = true
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, identity_attack.world, owner._ledger, identity_attack.ledger), "threshold validator rejects identity mutation")
	var needs_attack: Dictionary = cadence_transaction(owner)
	needs_attack.world.humans._maintenance_villager(needs_attack.world.humans.ordered_villager_ids()[0]).needs.hunger_bps += 1
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, needs_attack.world, owner._ledger, needs_attack.ledger), "threshold validator rejects incorrect drift")
	var intent_attack: Dictionary = cadence_transaction(owner)
	intent_attack.world.humans._maintenance_villager(intent_attack.world.humans.ordered_villager_ids()[0]).current_intent = null
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, intent_attack.world, owner._ledger, intent_attack.ledger), "threshold validator rejects intent mutation")
	var rng_attack: Dictionary = cadence_transaction(owner); rng_attack.world.rng._streams[""] = RandomNumberGenerator.new()
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, rng_attack.world, owner._ledger, rng_attack.ledger), "threshold validator rejects invalid RNG stream")

	var missing: Dictionary = cadence_transaction(owner); missing.ledger._tail.pop_back()
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, missing.world, owner._ledger, missing.ledger), "missing threshold event rejected")
	var duplicated: Dictionary = cadence_transaction(owner); duplicated.ledger._tail.append(duplicated.ledger._tail[0])
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, duplicated.world, owner._ledger, duplicated.ledger), "duplicated threshold event rejected")
	var reordered: Dictionary = cadence_transaction(owner)
	var first: Variant = reordered.ledger._tail[0]; reordered.ledger._tail[0] = reordered.ledger._tail[1]; reordered.ledger._tail[1] = first
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, reordered.world, owner._ledger, reordered.ledger), "reordered threshold event rejected")
	var altered: Dictionary = cadence_transaction(owner)
	var altered_event: Dictionary = altered.ledger._tail[0].duplicate(true); altered_event.facts.old_value += 1; altered.ledger._tail[0] = altered_event
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, altered.world, owner._ledger, altered.ledger), "altered threshold event rejected")
	var extra: Dictionary = cadence_transaction(owner); extra.ledger._tail.append(extra.ledger._tail[-1])
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, extra.world, owner._ledger, extra.ledger), "extra threshold event rejected")
	var latest_attack: Dictionary = cadence_transaction(owner); latest_attack.ledger._latest.clear()
	check(not TickValidation.valid_threshold_only_maintenance(owner._world, latest_attack.world, owner._ledger, latest_attack.ledger), "altered latest threshold causes rejected")

	var decision_owner: RefCounted = Starting.create()
	var decision: Dictionary = cadence_transaction(decision_owner)
	check(decision.ledger._tail.size() == 40 and decision.ledger._tail[0].event_type == "human.decision", "decision fixture emits decisions")
	check(not TickValidation.is_threshold_only_maintenance(decision_owner._world, decision.world, decision_owner._ledger, decision.ledger), "decision event forces generic fallback")
	check(TickValidation.valid(decision_owner._world.validation_view(), decision.world.validation_view(), decision_owner._ledger, decision.ledger), "generic fallback accepts valid decision cadence")

	var prefix_material: String = Codec.new().encode(owner._ledger.snapshot())
	var staged: RefCounted = owner._ledger.fork_tick()
	var draft: Dictionary = owner._ledger.event(1); draft.erase("event_id"); draft.tick = owner._world.clock.tick(); draft.parent_event_ids = [1]
	var staged_first: int = staged.record_owned_event(draft)
	var child: Dictionary = owner._ledger.event(1); child.erase("event_id"); child.tick = owner._world.clock.tick(); child.parent_event_ids = [staged_first]
	var staged_second: int = staged.record_owned_event(child)
	check(staged_first != 0 and staged_second == staged_first + 1 and not staged._record(staged_first).is_empty(), "same-tick parent lookup resolves deferred records")
	check(Codec.new().encode(owner._ledger.snapshot()) == prefix_material, "aborted deferred ledger preserves history and prefix")
	staged.finish_tick()
	var detached: Dictionary = staged.event(staged_first); detached.facts = {"mutated": true}
	check(staged.event(staged_first).facts != detached.facts and staged.snapshot().events.size() == owner._ledger.snapshot().events.size() + 2, "batch publication preserves immutable detached history")

	var fault := Fault.new(); check(fault.restore_candidate(Starting.create().snapshot()), "fault fixture restored")
	check(fault.advance_time(11), "fault fixture reaches boundary")
	var fault_before: String = Codec.new().encode(fault.snapshot()); fault.mode = "abort"
	check(not fault.advance_time(1) and Codec.new().encode(fault.snapshot()) == fault_before, "transaction failure remains atomic")

	var semantic: RefCounted = Starting.create()
	check(semantic.advance_time(156), "short semantic run reaches tick 156")
	var snapshot: Dictionary = semantic.snapshot()
	check(digest(snapshot) == "b01f78ff8de22f615e8f4ee529bc155d2640667562568129f52415f099c1ba51", "A3 snapshot semantics preserved through tick 156")
	check(digest(snapshot.world.rng_streams) == "44136fa355b3678a1146ad16f7e8649e94fb4fc21fe77e8310c060f61caaff8a", "RNG state and draw sequence preserved")
	check(digest(snapshot.ledger.events) == "63c01d33380b2004eba729442eed3e911a2f874e57d7e6f437211fb013de6dd0", "event IDs order and content preserved")
	print("PASS_A4_TARGETED checks=", checks, " failures=", failures, " forbidden_villager_fields=", forbidden_fields.size())
	quit(0 if failures == 0 else 1)
