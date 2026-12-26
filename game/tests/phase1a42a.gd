extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Rng = preload("res://core/rng/named_rng.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Fault = preload("res://tests/fixtures/phase1a41_fault_session.gd")
const WorldState = preload("res://domain/world/world_state.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const HumanSchema = preload("res://domain/humans/human_schema.gd")
var checks: int = 0
var failures: int = 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1; print("FAIL: ", label)
func _initialize() -> void: call_deferred("run")
func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()
func legacy_select(villager: Dictionary, context: Dictionary, rng: RefCounted) -> Dictionary:
	var candidates: Array = []; var ties: Array = []; var best: int = -1
	for action: String in Selector.ACTIONS:
		if not Selector.feasible(action, context): continue
		var target: int = context.social_partner_id if action == "socialize" else 0
		var candidate: Dictionary = Selector.score_candidate(action, villager, target)
		candidates.append(candidate)
		if candidate.final_score > best: best = candidate.final_score; ties = [candidate]
		elif candidate.final_score == best: ties.append(candidate)
	var index: int = 0; var tie_break: Dictionary = {}
	if ties.size() > 1:
		var draw: int = rng.draw(Selector.STREAM); index = draw % ties.size()
		var keys: Array = []
		for candidate: Dictionary in ties: keys.append(candidate.action_key)
		tie_break = {"stream": Selector.STREAM, "action_keys": keys, "draw": draw, "selected_index": index}
	return {"candidates": candidates, "selected_action": ties[index].action_key, "selected_target": ties[index].target_id,
		"tie_break": tie_break, "input": {"needs": villager.needs.duplicate(true), "traits": villager.traits.duplicate(true),
		"previous_intent": villager.current_intent, "context": context.duplicate(true)}}
func score_equivalence_matrix(template: Dictionary) -> int:
	var needs: Array = [
		{"hunger_bps": 0, "energy_bps": 0, "safety_bps": 0, "social_bps": 0, "health_bps": 0},
		{"hunger_bps": 500, "energy_bps": 500, "safety_bps": 500, "social_bps": 500, "health_bps": 500},
		{"hunger_bps": 10000, "energy_bps": 1, "safety_bps": 9999, "social_bps": 5001, "health_bps": 2500},
		{"hunger_bps": 1234, "energy_bps": 9876, "safety_bps": 4321, "social_bps": 6789, "health_bps": 3456}]
	var traits: Array = []
	for value: int in [0, 2500, 5000, 10000]:
		var row: Dictionary = {}
		for key: String in template.traits: row[key] = value
		traits.append(row)
	var contexts: Array = [
		{"food_available": false, "rest_available": false, "safety_destination_available": false, "social_partner_id": 0, "care_available": false},
		{"food_available": true, "rest_available": true, "safety_destination_available": true, "social_partner_id": 0, "care_available": true},
		{"food_available": true, "rest_available": false, "safety_destination_available": false, "social_partner_id": 2, "care_available": false},
		{"food_available": false, "rest_available": true, "safety_destination_available": true, "social_partner_id": 3, "care_available": true}]
	var continuations: Array = [null,
		{"action_key": "eat", "target_id": 0}, {"action_key": "socialize", "target_id": 2},
		{"action_key": "idle", "target_id": 0}]
	var comparisons: int = 0
	for need_values: Dictionary in needs:
		for trait_values: Dictionary in traits:
			for context_values: Dictionary in contexts:
				for continuation: Variant in continuations:
					var villager: Dictionary = template.duplicate(true)
					villager.needs = need_values.duplicate()
					villager.traits = trait_values.duplicate()
					villager.current_intent = continuation
					for action: String in Selector.ACTIONS:
						var target: int = context_values.social_partner_id if action == "socialize" else 0
						check(Selector.score_value(action, villager, target) == Selector.score_candidate(action, villager, target).final_score,
							"score equivalence matrix row " + str(comparisons))
						comparisons += 1
	return comparisons
func no_event_transaction(owner: RefCounted) -> Dictionary:
	var world: RefCounted = owner._world.fork_maintenance()
	assert(world.clock.advance(12))
	var ledger: RefCounted = owner._ledger.fork_tick()
	var maintenance := Maintenance.new()
	maintenance._latest = ledger.latest_causes()
	assert(maintenance.step(world, ledger, world.humans.ordered_villager_ids(), owner._context_provider))
	assert(ledger._tail.is_empty())
	return {"world": world, "ledger": ledger}
func mutate_forbidden_villager_field(record: Dictionary, field: String) -> void:
	match field:
		"id": record.id += 1000
		"name_seed": record.name_seed += 1
		"birth_tick": record.birth_tick += 1
		"body_profile": record.body_profile = "adversarial"
		"household_id": record.household_id = 0
		"settlement_id": record.settlement_id = 0
		"alive": record.alive = false
		"health":
			var health: Dictionary = record.health.duplicate(true); health.condition_bps = 1; record.health = health
		"traits":
			var traits: Dictionary = record.traits.duplicate(true); traits.caution = 1; record.traits = traits
		"memory_ids":
			var memory_ids: Array = record.memory_ids.duplicate(true); memory_ids.append(9999); record.memory_ids = memory_ids
		"beliefs":
			var beliefs: Array = record.beliefs.duplicate(true); beliefs.append({"adversarial": true}); record.beliefs = beliefs
func run() -> void:
	var session: RefCounted = Starting.create()
	var expected: Dictionary = {11: "bf376c41d42f0ed685cacc763afdc2e4cc2caf82ce22eee244d8400b240e26b7",
		12: "acd9bde2c5e1a9c59212c9c84fa475845719b4d3947b2777e2905cf27bed75a4",
		23: "7cbfa8189794b3abb455313a8fbe769f8b28d06c18fa16345f08892d040d447e",
		24: "b4268487df9d07f146ca820f8c647df50470b3916386ec8668531ef1aa1904b3"}
	for tick: int in range(1, 25):
		check(session.advance_time(1), "advance tick " + str(tick))
		if expected.has(tick): check(digest(session.snapshot()) == expected[tick], "basis material at tick " + str(tick))
	var snapshot: Dictionary = session.snapshot()
	var decisions: Array = snapshot.ledger.events.filter(func(event: Dictionary) -> bool: return event.event_type == "human.decision")
	check(snapshot.ledger.events.size() == 85 and snapshot.ledger.edges.size() == 40 and snapshot.ledger.event_next == 86, "event counts unchanged")
	check(decisions.size() == 40 and decisions.front().event_id == 46 and decisions.back().event_id == 85, "decision event order and IDs unchanged")
	check(digest(decisions) == "9cd591125e7cb2d0799e60ba7d6b70497970796a499478ae435e3bfe1c275178", "DecisionTrace material unchanged")
	check(snapshot.world.rng_streams == {}, "representative cadence RNG state unchanged")
	var villager: Dictionary = snapshot.world.villagers[0].duplicate(true)
	villager.current_intent = null
	villager.needs.hunger_bps = 500; villager.needs.energy_bps = 500
	var context: Dictionary = {"food_available": true, "rest_available": true, "safety_destination_available": false, "social_partner_id": 0, "care_available": false}
	var old_rng := Rng.new(991); var new_rng := Rng.new(991)
	var old_trace: Dictionary = legacy_select(villager, context, old_rng)
	var new_trace: Dictionary = Selector.materialize(villager, context, Selector.choose(villager, context, new_rng))
	check(old_trace == new_trace, "optimized selection material equals legacy selection")
	check(old_rng.snapshot() == new_rng.snapshot(), "RNG draw count position and state unchanged")
	var empty_context: Dictionary = {"food_available": false, "rest_available": false, "safety_destination_available": false, "social_partner_id": 0, "care_available": false}
	var idle_old_rng := Rng.new(992); var idle_new_rng := Rng.new(992)
	var idle_old_trace: Dictionary = legacy_select(villager, empty_context, idle_old_rng)
	var idle_new_trace: Dictionary = Selector.materialize(villager, empty_context, Selector.choose(villager, empty_context, idle_new_rng))
	check(idle_old_trace == idle_new_trace, "idle-only shortcut preserves complete DecisionTrace material")
	check(idle_old_rng.snapshot() == idle_new_rng.snapshot() and idle_new_rng.snapshot().is_empty(), "idle-only shortcut preserves zero RNG draws")
	var matrix_comparisons: int = score_equivalence_matrix(villager)
	check(matrix_comparisons == 1536, "broad score equivalence matrix covers every action")
	check(Maintenance.MUTABLE_VILLAGER_FIELDS == ["needs", "current_intent"], "maintenance mutation surface is explicitly limited")
	var enumerated_immutable: Array = HumanSchema.VILLAGER.filter(func(key: String) -> bool: return key not in Maintenance.MUTABLE_VILLAGER_FIELDS)
	check(enumerated_immutable == TickValidation.IMMUTABLE_VILLAGER_FIELDS, "validator enumerates every forbidden villager field")
	var owner: RefCounted = Starting.create()
	check(owner.advance_time(11), "ownership fixture reaches cadence edge")
	var before_encoded: String = Codec.new().encode(owner.snapshot())
	var candidate: RefCounted = owner._world.fork_maintenance()
	var probe: Dictionary = candidate.humans._maintenance_villager(candidate.humans.ordered_villager_ids()[0])
	probe.needs.hunger_bps = 9999
	probe.current_intent = {"adversarial": true}
	check(Codec.new().encode(owner.snapshot()) == before_encoded, "nested candidate mutation cannot alias authoritative before world")
	candidate = owner._world.fork_maintenance()
	candidate.clock.advance(1)
	var candidate_ledger: RefCounted = owner._ledger.fork_tick()
	var candidate_maintenance := Maintenance.new()
	candidate_maintenance._latest = candidate_ledger.latest_causes()
	check(candidate_maintenance.step(candidate, candidate_ledger, candidate.humans.ordered_villager_ids(), owner._context_provider), "adversarial candidate mutation succeeds")
	check(Codec.new().encode(owner.snapshot()) == before_encoded, "maintenance candidate cannot alter authoritative before world")
	var no_event_owner: RefCounted = Starting.create()
	check(no_event_owner.advance_time(12), "no-event delta fixture reaches established intents")
	var valid_delta: Dictionary = no_event_transaction(no_event_owner)
	check(TickValidation.valid_no_event_maintenance(no_event_owner._world, valid_delta.world, no_event_owner._ledger, valid_delta.ledger), "valid maintenance-only delta accepted")
	for forbidden: String in ["id", "name_seed", "birth_tick", "body_profile", "household_id", "settlement_id", "alive", "health", "traits", "memory_ids", "beliefs"]:
		var attack: Dictionary = no_event_transaction(no_event_owner)
		var attacked: Dictionary = attack.world.humans._maintenance_villager(attack.world.humans.ordered_villager_ids()[0])
		mutate_forbidden_villager_field(attacked, forbidden)
		check(not TickValidation.valid_no_event_maintenance(no_event_owner._world, attack.world, no_event_owner._ledger, attack.ledger), "forbidden villager mutation rejected: " + forbidden)
	var needs_attack: Dictionary = no_event_transaction(no_event_owner)
	needs_attack.world.humans._maintenance_villager(needs_attack.world.humans.ordered_villager_ids()[0]).needs.hunger_bps += 1
	check(not TickValidation.valid_no_event_maintenance(no_event_owner._world, needs_attack.world, no_event_owner._ledger, needs_attack.ledger), "non-drift need mutation rejected")
	var intent_attack: Dictionary = no_event_transaction(no_event_owner)
	intent_attack.world.humans._maintenance_villager(intent_attack.world.humans.ordered_villager_ids()[0]).current_intent = null
	check(not TickValidation.valid_no_event_maintenance(no_event_owner._world, intent_attack.world, no_event_owner._ledger, intent_attack.ledger), "intent mutation without event rejected")
	var spatial_attack: Dictionary = no_event_transaction(no_event_owner)
	spatial_attack.world.spatial._state = spatial_attack.world.spatial._state.duplicate(true)
	spatial_attack.world.spatial._state.presences[0].x_cm += 1
	check(not TickValidation.valid_no_event_maintenance(no_event_owner._world, spatial_attack.world, no_event_owner._ledger, spatial_attack.ledger), "spatial mutation rejected")
	var validation_owner: RefCounted = Starting.create()
	check(validation_owner.advance_time(12), "validation strictness fixture reaches first decision")
	var validation_before: Dictionary = validation_owner._world.snapshot()
	var invalid_candidate := WorldState.new()
	invalid_candidate.restore_detached(validation_before)
	invalid_candidate.clock.advance(12)
	var invalid_villager: Dictionary = invalid_candidate.humans.read("villagers", invalid_candidate.humans.ordered_villager_ids()[0])
	invalid_villager.current_intent.action_key = "invalid"
	invalid_candidate.humans.replace_detached_villager(invalid_villager)
	var validation_ledger: RefCounted = validation_owner._ledger.fork_tick()
	check(not TickValidation.valid(validation_before, invalid_candidate.validation_view(), validation_owner._ledger, validation_ledger), "changed invalid intent still takes strict validation path")
	var fault := Fault.new(); check(fault.restore_candidate(Starting.create().snapshot()), "fault fixture restore")
	check(fault.advance_time(11), "fault fixture reaches cadence edge")
	var before: String = Codec.new().encode(fault.snapshot()); fault.mode = "abort"
	check(not fault.advance_time(1) and Codec.new().encode(fault.snapshot()) == before, "failed cadence candidate remains atomic")
	var bounded: RefCounted = Starting.create(); bounded.enable_cadence_diagnostics(2)
	check(bounded.advance_time(12) and bounded.advance_time(12) and bounded.advance_time(12) and bounded.cadence_diagnostics().size() == 2, "diagnostic rows bounded and non-authoritative")
	print("PASS_A3_TARGETED checks=", checks, " failures=", failures, " score_matrix_comparisons=", matrix_comparisons,
		" forbidden_villager_fields=11")
	quit(0 if failures == 0 else 1)
