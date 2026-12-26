extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const EventLedger = preload("res://events/event_ledger.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Human = preload("res://domain/humans/human_schema.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Fault = preload("res://tests/fixtures/phase1a41_fault_session.gd")
var checks: int = 0
var failures: int = 0

func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1; print("FAIL: ", label)
func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()

func cadence_transaction(owner: RefCounted) -> Dictionary:
	var ids: Array = owner._world.humans.ordered_villager_ids()
	var world: RefCounted = owner._world.fork_maintenance(null, ids)
	assert(world.clock.advance(12))
	var ledger: RefCounted = owner._ledger.fork_tick()
	var maintenance := Maintenance.new(); maintenance._latest = ledger.latest_causes()
	assert(maintenance.step(world, ledger, ids, owner._context_provider))
	return {"world": world, "ledger": ledger}

func threshold_corruption_rejected(owner: RefCounted, kind: String) -> bool:
	var transaction: Dictionary = cadence_transaction(owner)
	var original: Dictionary = transaction.ledger._tail[0]
	var bad: Dictionary = original.duplicate(true)
	match kind:
		"added": bad.extra = 1
		"missing": bad.erase("importance")
		"tick_type": bad.tick = true
		"actor": bad.actors[0] += 1
		"location": bad.location.extra = 1
		"facts_added": bad.facts.extra = 1
		"facts_type": bad.facts.old_value = true
		"delta_added": bad.state_deltas[bad.facts.need_key].extra = 1
		"band": bad.facts.old_band = "critical"
		"tag": bad.tags[0] = "changed"
	transaction.ledger._tail[0] = bad
	transaction.ledger._tail_lookup[original.event_id] = bad
	return not TickValidation.valid_threshold_only_maintenance(owner._world, transaction.world, owner._ledger, transaction.ledger)

func decision_draft(tick: int, actor: int, parent: int) -> Dictionary:
	return {"event_type": "human.decision", "tick": tick, "location": {}, "actors": [actor], "targets": [],
		"source_system": "human.utility", "initiating_command": "human_update", "parent_event_ids": [parent],
		"facts": {}, "state_deltas": {}, "importance": "notable", "retention_policy": "full", "tags": ["human"]}

func run() -> void:
	# The predecessor is available through validation, then cleared before publication.
	var owner: RefCounted = Starting.create(); check(owner.advance_time(132), "lifetime fixture reaches threshold edge")
	var transaction: Dictionary = cadence_transaction(owner)
	check(is_same(transaction.world._maintenance_source, owner._world), "candidate retains exact before-world for synchronous proof")
	check(TickValidation.valid_threshold_only_maintenance(owner._world, transaction.world, owner._ledger, transaction.ledger), "specialized validator sees exact before-world")
	var before_world: RefCounted = owner._world
	transaction.world.world_id += 1
	check(not owner._commit_tick(before_world, transaction.world, transaction.ledger), "corrupt candidate fails commit")
	check(is_same(owner._world, before_world) and owner._world._maintenance_source == null, "failed validation neither publishes nor mutates source")

	var endurance: RefCounted = Starting.create()
	var chain_clear: bool = true
	for _boundary: int in range(24):
		if not endurance.advance_time(12) or endurance._world._maintenance_source != null:
			chain_clear = false; break
	check(chain_clear and endurance._world.clock.tick() == 288, "repeated cadence commits retain no predecessor chain")
	check(Validation.valid_snapshot(endurance.snapshot()), "chain-cleared endurance snapshot remains valid")

	# Latest-cause COW: published maps are immutable and event-free forks share identity.
	var prefix := EventLedger.new()
	var initial: int = prefix.record_threshold_crossing(12, 10, "hunger_bps", 2400, 2600, "low", "moderate")
	prefix.finish_tick()
	check(initial == 1 and prefix._latest.is_read_only() and prefix._latest[10].is_read_only(), "published latest map is recursively read-only")
	var empty_fork: RefCounted = prefix.fork_tick()
	check(is_same(empty_fork._latest, prefix._latest), "event-free fork identity-shares latest map")
	var prefix_material: Dictionary = prefix._latest.duplicate(true)
	var next_one: int = empty_fork.record_threshold_crossing(24, 10, "hunger_bps", 4900, 5100, "moderate", "high")
	check(next_one == 2 and not is_same(empty_fork._latest, prefix._latest), "first latest update copies root")
	check(not is_same(empty_fork._latest[10], prefix._latest[10]) and prefix._latest == prefix_material, "touched actor copy protects prefix")
	var next_two: int = empty_fork.record_threshold_crossing(24, 10, "hunger_bps", 7400, 7600, "high", "critical")
	check(next_two == 3 and empty_fork._latest[10].hunger_bps == 3, "multiple same actor/key updates retain newest event")
	var other_actor: int = empty_fork.record_threshold_crossing(24, 11, "social_bps", 2490, 2515, "low", "moderate")
	check(other_actor == 4 and empty_fork._latest[11].social_bps == 4 and prefix._latest == prefix_material, "multiple actors preserve prefix")
	var decision: int = empty_fork.record_owned_event(decision_draft(24, 10, next_two))
	check(decision == 5 and not empty_fork._record(next_two).is_empty(), "same-tick decision resolves staged threshold parent")
	check(empty_fork._latest[10].hunger_bps == next_two, "decision does not disturb latest threshold cause")

	# Fixed-schema HumanStore fork has exact values, owned mutable surface and shared immutable surface.
	var fork_owner: RefCounted = Starting.create(); check(fork_owner.advance_time(12), "manual fork fixture has immutable intent")
	var ids: Array = fork_owner._world.humans.ordered_villager_ids()
	var fork_world: RefCounted = fork_owner._world.fork_maintenance(null, ids)
	check(is_same(fork_world.humans._maintenance_ids, ids), "ordered id list is reused by transaction")
	var source_villager: Dictionary = fork_owner._world.humans._stores.villagers[ids[0]]
	var forked_villager: Dictionary = fork_world.humans._stores.villagers[ids[0]]
	check(Human.exact(forked_villager, Human.VILLAGER) and Human.exact(forked_villager.needs, Human.NEEDS), "manual villager construction preserves exact schemas")
	check(not is_same(forked_villager, source_villager) and not is_same(forked_villager.needs, source_villager.needs), "candidate owns villager shell and needs")
	var shared_ok: bool = true
	for key: String in ["health", "traits", "current_intent", "memory_ids", "beliefs"]:
		if not is_same(forked_villager[key], source_villager[key]): shared_ok = false
	check(shared_ok, "all immutable nested fields identity-share")
	var old_hunger: int = source_villager.needs.hunger_bps
	forked_villager.needs.hunger_bps += 1
	check(source_villager.needs.hunger_bps == old_hunger, "candidate need mutation cannot alter source")

	# Threshold records share only recursively read-only fixed containers.
	var threshold_owner: RefCounted = Starting.create(); check(threshold_owner.advance_time(132), "threshold record fixture reaches tick 132")
	var threshold_tx: Dictionary = cadence_transaction(threshold_owner)
	check(threshold_tx.ledger._tail.size() == 40, "threshold transaction retains one event per crossing")
	var first: Dictionary = threshold_tx.ledger._tail[0]
	var second: Dictionary = threshold_tx.ledger._tail[1]
	check(is_same(first.location, second.location) and first.location.is_read_only(), "shared empty location is immutable")
	check(is_same(first.targets, second.targets) and first.targets.is_read_only(), "shared empty targets are immutable")
	check(is_same(first.parent_event_ids, second.parent_event_ids) and first.parent_event_ids.is_read_only(), "shared empty parents are immutable")
	check(is_same(first.tags, second.tags) and first.tags.is_read_only(), "shared human tags are immutable")
	for kind: String in ["added", "missing", "tick_type", "actor", "location", "facts_added", "facts_type", "delta_added", "band", "tag"]:
		check(threshold_corruption_rejected(threshold_owner, kind), "threshold corruption rejected: " + kind)

	# A real cadence can stage a threshold and a decision with that threshold as cause.
	var causal: RefCounted = Starting.create(); check(causal.advance_time(132), "causal fixture reaches threshold edge")
	var actor: int = causal._world.humans.ordered_villager_ids()[0]
	var food_context: Dictionary = {"food_available": true, "rest_available": false,
		"safety_destination_available": false, "social_partner_id": 0, "care_available": false}
	check(causal.set_action_context(actor, food_context), "provider accepts non-idle context")
	check(causal.advance_time(12), "threshold plus decision cadence commits")
	var threshold_id: int = 0; var decision_event: Dictionary = {}
	for event: Dictionary in causal.snapshot().ledger.events:
		if event.tick != 144 or actor not in event.actors: continue
		if event.event_type == "human.need_threshold_crossed": threshold_id = event.event_id
		elif event.event_type == "human.decision": decision_event = event
	check(threshold_id > 0 and not decision_event.is_empty() and threshold_id in decision_event.parent_event_ids,
		"same-tick decision retains newly staged threshold cause")

	var semantic: RefCounted = Starting.create(); check(semantic.advance_time(156), "semantic fixture reaches tick 156")
	var semantic_snapshot: Dictionary = semantic.snapshot()
	check(digest(semantic_snapshot) == "b01f78ff8de22f615e8f4ee529bc155d2640667562568129f52415f099c1ba51", "final snapshot remains exact")
	check(digest(semantic_snapshot.ledger.events) == "63c01d33380b2004eba729442eed3e911a2f874e57d7e6f437211fb013de6dd0", "event order ids and content remain exact")
	var loaded: RefCounted = Starting.create()
	check(loaded.restore_candidate(semantic_snapshot), "save snapshot restores through external validator")
	check(digest(loaded.snapshot()) == digest(semantic_snapshot) and loaded._world._maintenance_source == null,
		"save/load round trip is exact and retains no predecessor")

	var fault := Fault.new(); check(fault.restore_candidate(Starting.create().snapshot()), "fault fixture restored")
	check(fault.advance_time(11), "fault fixture reaches cadence edge")
	var before_abort: String = Codec.new().encode(fault.snapshot()); fault.mode = "abort"
	check(not fault.advance_time(1) and Codec.new().encode(fault.snapshot()) == before_abort, "failed candidate remains atomic")
	print("PASS_A6_TARGETED checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
