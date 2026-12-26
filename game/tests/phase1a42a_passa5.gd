extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const IdAllocator = preload("res://core/ids/id_allocator.gd")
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
	var world: RefCounted = owner._world.fork_maintenance()
	assert(world.clock.advance(12))
	var ledger: RefCounted = owner._ledger.fork_tick()
	var maintenance := Maintenance.new(); maintenance._latest = ledger.latest_causes()
	assert(maintenance.step(world, ledger, world.humans.ordered_villager_ids(), owner._context_provider))
	return {"world": world, "ledger": ledger}
func first_villager(transaction: Dictionary) -> Dictionary:
	var id: int = transaction.world.humans.ordered_villager_ids()[0]
	return transaction.world.humans._maintenance_villager(id)
func rejected(owner: RefCounted, transaction: Dictionary) -> bool:
	return not TickValidation.valid_threshold_only_maintenance(owner._world, transaction.world, owner._ledger, transaction.ledger)

func run() -> void:
	var boundary_values: Array = [0, 1, 2499, 2500, 2501, 4999, 5000, 5001, 7499, 7500, 7501, 9999, 10000]
	for value: int in boundary_values:
		var expected: int = 0 if value < 2500 else 1 if value < 5000 else 2 if value < 7500 else 3
		check(Config.band_index(value) == expected, "numeric band boundary " + str(value))
		check(Config.band(value) == ["low", "moderate", "high", "critical"][expected], "text band equivalence " + str(value))
	var drift_equivalent: bool = true
	for drift: int in [25, 160, 220]:
		for old_value: int in range(10001):
			var new_value: int = mini(10000, old_value + drift)
			if Config.crosses_band(old_value, new_value) != (Config.band(old_value) != Config.band(new_value)):
				drift_equivalent = false
	check(drift_equivalent, "numeric crossing matches text bands for every relevant drift transition")

	var owner: RefCounted = Starting.create(); check(owner.advance_time(132), "threshold fixture reaches tick 132")
	var valid: Dictionary = cadence_transaction(owner)
	check(valid.ledger._tail.size() == 40, "threshold fixture emits forty events")
	check(TickValidation.valid_threshold_only_maintenance(owner._world, valid.world, owner._ledger, valid.ledger), "combined threshold validator accepts valid transaction")
	var committed: RefCounted = Starting.create(); check(committed.advance_time(156), "semantic fixture reaches tick 156")
	var committed_snapshot: Dictionary = committed.snapshot()
	check(digest(committed_snapshot) == "b01f78ff8de22f615e8f4ee529bc155d2640667562568129f52415f099c1ba51", "complete A4 snapshot remains identical")
	check(digest(committed_snapshot.ledger.events) == "63c01d33380b2004eba729442eed3e911a2f874e57d7e6f437211fb013de6dd0", "threshold events remain byte-semantic identical")

	var attack: Dictionary = cadence_transaction(owner); first_villager(attack).extra = 1
	check(rejected(owner, attack), "added villager field rejected")
	attack = cadence_transaction(owner); first_villager(attack).erase("name_seed")
	check(rejected(owner, attack), "missing villager field rejected")
	attack = cadence_transaction(owner); first_villager(attack).name_seed = true
	check(rejected(owner, attack), "wrong immutable scalar type rejected")
	attack = cadence_transaction(owner); first_villager(attack).name_seed += 1
	check(rejected(owner, attack), "altered immutable scalar rejected")
	attack = cadence_transaction(owner)
	var attacked: Dictionary = first_villager(attack); attacked.needs = owner._world.humans._stores.villagers[attacked.id].needs
	check(rejected(owner, attack), "shared mutable needs container rejected")
	attack = cadence_transaction(owner); attacked = first_villager(attack); attacked.health = attacked.health.duplicate(true)
	check(rejected(owner, attack), "detached immutable container rejected")
	attack = cadence_transaction(owner); attacked = first_villager(attack); attacked.needs.erase("hunger_bps"); attacked.needs.extra = 0
	check(rejected(owner, attack), "invalid needs key rejected")
	attack = cadence_transaction(owner); first_villager(attack).needs.hunger_bps = true
	check(rejected(owner, attack), "invalid needs value rejected")
	attack = cadence_transaction(owner); first_villager(attack).current_intent = null
	check(rejected(owner, attack), "invalid changed intent rejected")
	attack = cadence_transaction(owner); attack.world.humans._stores.memories = attack.world.humans._stores.memories.duplicate(true)
	check(rejected(owner, attack), "altered non-villager store rejected")
	attack = cadence_transaction(owner); attack.world.spatial._state = attack.world.spatial._state.duplicate(true)
	check(rejected(owner, attack), "altered spatial state rejected")
	attack = cadence_transaction(owner); attack.world.entity_allocator = IdAllocator.new(attack.world.entity_allocator.next_value() + 1)
	check(rejected(owner, attack), "altered allocator rejected")
	attack = cadence_transaction(owner); attack.world._identities[9999] = true
	check(rejected(owner, attack), "altered identity map rejected")
	attack = cadence_transaction(owner); attack.world.world_id += 1
	check(rejected(owner, attack), "altered world id rejected")
	attack = cadence_transaction(owner); attack.world.seed += 1
	check(rejected(owner, attack), "altered world seed rejected")

	var memory_session: RefCounted = Starting.create(); check(memory_session.advance_time(48), "multiple maintenance forks commit")
	var prior_snapshot: Dictionary = memory_session.snapshot(); var prior_material: String = Codec.new().encode(prior_snapshot)
	var original_event: Dictionary = memory_session.event(1)
	var owner_id: int = memory_session._world.humans.ordered_villager_ids()[0]
	var input: Dictionary = {"visibility_bps": 10000, "distance_quality_bps": 10000, "attention_bps": 10000,
		"perceivable_fact_keys": ["record"]}
	var interpretation: Dictionary = {"interpretation_key": "memory.regression", "base_support_bps": 5000,
		"trait_weights": {}, "evidence_weights": {}, "attributed_subject_id": 0, "belief_effects": {}, "valence_key": "neutral"}
	var meaning: Dictionary = memory_session.process_human_event(1, [owner_id], [input], [interpretation])
	check(meaning.ok and meaning.observers.size() == 1, "normal meaning command creates memory after repeated forks")
	var memory_id: int = meaning.observers[0].memory_id if meaning.ok else 0
	check(memory_id > 0 and memory_session.read_human("memories", memory_id).owner_id == owner_id, "new memory record is attached")
	check(memory_id in memory_session.read_human("villagers", owner_id).memory_ids, "villager memory_ids updates through normal transaction")
	check(Codec.new().encode(prior_snapshot) == prior_material and memory_session.event(1) == original_event, "prior snapshot and ledger history remain unchanged")
	check(Validation.valid_snapshot(memory_session.snapshot()), "post-fork memory result passes full snapshot validation")

	var fault := Fault.new(); check(fault.restore_candidate(Starting.create().snapshot()), "fault fixture restored")
	check(fault.advance_time(11), "fault fixture reaches cadence edge")
	var before_abort: String = Codec.new().encode(fault.snapshot()); fault.mode = "abort"
	check(not fault.advance_time(1) and Codec.new().encode(fault.snapshot()) == before_abort, "failed transaction remains atomic")
	print("PASS_A5_TARGETED checks=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
