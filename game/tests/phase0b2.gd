extends RefCounted
const Session = preload("res://tests/fixtures/ordered_session.gd")
const Store = preload("res://domain/humans/human_store.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const B1 = preload("res://tests/phase0b1.gd")
var t: SceneTree

func _init(runner: SceneTree) -> void:
	t = runner

func check(ok: bool, label: String) -> void:
	t.check(ok, label)

func make_world(count: int = 1, households: int = 1) -> RefCounted:
	var s := Session.new(923)
	var settlement: int = s.register_settlement(1, "island.starting_village")
	for h: int in range(households):
		var specs: Array = []
		@warning_ignore("integer_division")
		var size: int = count / households + (1 if h < count % households else 0)
		for m: int in range(size):
			var spec: Dictionary = Store.villager_spec(h * 10 + m, -(18 + m) * Config.TICKS_PER_YEAR)
			spec.traits.caution = 3000 + h * 100
			specs.append(spec)
		check(not s.register_household(settlement, "home", specs).is_empty(), "B2 create through production API")
	return s

func neutral_world() -> RefCounted:
	var s := Session.new(923)
	var settlement: int = s.register_settlement(1, "island.starting_village")
	check(not s.register_household(settlement, "home", [Store.villager_spec(1, 0), Store.villager_spec(2, 0), Store.villager_spec(3, 0)]).is_empty(), "neutral household")
	return s

func needs(s: RefCounted, id: int, values: Dictionary, evaluate: bool = false, evidence: Array = []) -> bool:
	var v: Dictionary = s.read_human("villagers", id)
	for key: String in values: v.needs[key] = values[key]
	v.health.acute_urgency_bps = v.needs.health_bps
	return s.set_human_state(id, v.needs, v.health, evaluate, evidence)

func all_context(partner: int = 0) -> Dictionary:
	return {"food_available": true, "rest_available": true, "safety_destination_available": true, "social_partner_id": partner, "care_available": true}

func trace(s: RefCounted, id: int = 4) -> Dictionary:
	return s.why_current_intent(id).decision.facts

func test_cadence() -> void:
	var s: RefCounted = make_world()
	var before: Dictionary = s.snapshot()
	check(s.advance_time(0) and s.snapshot() == before, "zero advance untouched")
	check(not s.advance_time(-1) and s.snapshot() == before, "negative advance untouched")
	check(s.advance_time(11), "advance just before first boundary")
	check(s.read_human("villagers", 4).needs == before.world.villagers[0].needs and s.read_human("villagers", 4).current_intent == null, "no pre-boundary maintenance")
	check(s.advance_time(1), "cross boundary")
	var v: Dictionary = s.read_human("villagers", 4)
	check(v.needs.hunger_bps == Config.DRIFT.hunger_bps and v.needs.energy_bps == Config.DRIFT.energy_bps and v.needs.social_bps == Config.DRIFT.social_bps, "configured drift once")
	check(v.needs.safety_bps == 0 and v.needs.health_bps == v.health.acute_urgency_bps, "health mirrored safety unchanged")
	check(v.current_intent.action_key == "idle" and v.current_intent.start_tick == 12 and v.current_intent.planned_end_tick == 24, "initial scheduling metadata")
	var events: int = s.snapshot().ledger.events.size()
	check(s.advance_time(12) and s.snapshot().ledger.events.size() == events, "unchanged decision and within-band drift emit no telemetry")
	check(s.read_human("villagers", 4).current_intent == v.current_intent, "unchanged intent retains original WHY event")
	check(needs(s, 4, {"hunger_bps": 9999, "energy_bps": 9999, "social_bps": 9999, "safety_bps": 4321, "health_bps": 6789}), "direct controlled needs and health")
	check(s.advance_time(12), "bounded drift")
	v = s.read_human("villagers", 4)
	check(v.needs.hunger_bps == 10000 and v.needs.energy_bps == 10000 and v.needs.social_bps == 10000 and v.needs.safety_bps == 4321 and v.needs.health_bps == 6789, "saturation and mirror")
	before = s.snapshot()
	check(not needs(s, 4, {"hunger_bps": 0.5}) and s.snapshot() == before, "float setter rejects atomically")
	v.health.acute_urgency_bps = 1
	check(not s.set_human_state(4, v.needs, v.health) and s.snapshot() == before, "mismatched mirror rejected")
	var large: RefCounted = make_world(3)
	var small: RefCounted = make_world(3)
	check(large.advance_time(288), "large jump")
	for step: int in range(24): check(small.advance_time(12), "cadence advance " + str(step))
	check(large.snapshot() == small.snapshot(), "288 equals 24x12 state ledger and RNG")
	var shifted: RefCounted = make_world(3)
	check(shifted.advance_time(7) and shifted.advance_time(281) and shifted.snapshot() == large.snapshot(), "non-boundary jump partition equivalence")
	var empty := Session.new()
	check(empty.advance_time(288) and empty.snapshot().ledger.events.is_empty() and empty.snapshot().world.rng_streams.is_empty(), "empty worlds no events or streams")
	var previous_tick: int = -1
	var previous_id: int = 0
	for event: Dictionary in large.snapshot().ledger.events:
		if not event.event_type in ["human.decision", "human.need_threshold_crossed"]: continue
		if event.tick != previous_tick: previous_id = 0
		check(event.tick >= previous_tick and event.actors[0] >= previous_id, "chronological ascending villager order")
		previous_tick = event.tick
		previous_id = event.actors[0]
		if event.event_type == "human.need_threshold_crossed":
			check(event.facts.old_band != event.facts.new_band, "only real threshold transitions")

func test_life_and_rollback() -> void:
	for row: Array in [[0, "young_child"], [4 * Config.TICKS_PER_YEAR - 1, "young_child"], [4 * Config.TICKS_PER_YEAR, "child"], [13 * Config.TICKS_PER_YEAR - 1, "child"], [13 * Config.TICKS_PER_YEAR, "adolescent"], [18 * Config.TICKS_PER_YEAR, "adult"], [60 * Config.TICKS_PER_YEAR - 1, "adult"], [60 * Config.TICKS_PER_YEAR, "elder"], [1000 * Config.TICKS_PER_YEAR, "elder"]]:
		var s := Session.new()
		var settlement: int = s.register_settlement(1, "r")
		check(not s.register_household(settlement, "h", [Store.villager_spec(1, -row[0])]).is_empty(), "pre-epoch age fixture")
		check(s.villager_life_stage(4) == row[1], "derived life boundary " + str(row[0]))
		check(not s.read_human("villagers", 4).has("life_stage"), "life stage never persisted")
	var s: RefCounted = make_world()
	check(s.villager_life_stage(999) == "", "unknown life query")
	var exhausted: Dictionary = s.snapshot()
	exhausted.ledger.event_next = Fixed.MAX - 1
	check(s.restore_candidate(exhausted), "exhausted ledger fixture")
	# First decision can allocate once; second boundary threshold later fails: whole jump rolls back.
	check(not s.advance_time(288) and s.snapshot() == exhausted, "late maintenance failure rolls back clock needs RNG events")
	var near_end: Dictionary = s.snapshot()
	near_end.world.tick = Fixed.MAX - 13
	near_end.world.villagers[0].birth_tick = 0
	check(s.restore_candidate(near_end), "near clock maximum")
	check(not s.advance_time(13) and s.snapshot() == near_end, "planned end overflow rejects before publication")

func test_context_and_semantics() -> void:
	var s: RefCounted = neutral_world()
	var before: Dictionary = s.snapshot()
	for invalid: Dictionary in [{}, {"food_available": true}, {"food_available": 1, "rest_available": false, "safety_destination_available": false, "social_partner_id": 0, "care_available": false}]:
		check(not s.set_action_context(4, invalid, true) and s.snapshot() == before, "malformed context atomic rejection")
	for partner: Variant in [4, 999, 2, -1, 5.0]:
		var context: Dictionary = all_context()
		context.social_partner_id = partner
		check(not s.set_action_context(4, context), "bad social context target")
	var supplied: Dictionary = all_context(5)
	check(s.set_action_context(4, supplied), "production context supply")
	supplied.food_available = false
	var read: Dictionary = s.action_context(4)
	read.food_available = false
	check(s.action_context(4).food_available, "context detached input and output")
	for row: Array in [["hunger_bps", "eat"], ["energy_bps", "rest"], ["safety_bps", "seek_safety"], ["social_bps", "socialize"], ["health_bps", "seek_care"]]:
		var zero: Dictionary = Store.villager_spec(1, 0).needs
		zero[row[0]] = 9000
		check(needs(s, 4, zero, true), "critical scenario " + row[0])
		check(s.read_human("villagers", 4).current_intent.action_key == row[1], "critical feasible choice " + row[1])
		check(trace(s).selected_target == (5 if row[1] == "socialize" else 0), "target contract")
	check(needs(s, 4, {"hunger_bps": 10000, "health_bps": 0}, true), "critical hunger")
	check(s.set_action_context(4, Context.empty(), true), "infeasible former intent reevaluation")
	check(trace(s).candidates.size() == 1 and trace(s).selected_action == "idle", "infeasible actions absent before scoring and continuation")
	var unchanged: Dictionary = s.snapshot()
	check(s.reevaluate_intent(4) and s.snapshot() == unchanged, "identical reevaluation no event or RNG spam")
	check(not s.reevaluate_intent(4, [999]) and s.snapshot() == unchanged, "dangling evidence rejected")
	check(s.read_human("villagers", 4).needs.hunger_bps == 10000, "intent never consumes food or satisfies need")
	check(s.set_action_context(4, all_context(5), true), "re-enable context")
	check(needs(s, 4, {"hunger_bps": 0, "social_bps": 10000}, true), "social intent")
	var old_event: int = s.read_human("villagers", 4).current_intent.decision_event_id
	check(s.set_action_context(4, all_context(6), true), "explicit target change")
	check(s.read_human("villagers", 4).current_intent.target_id == 6 and s.read_human("villagers", 4).current_intent.decision_event_id > old_event, "target material change emits decision")
	var bad: Dictionary = all_context(5)
	bad.extra = true
	check(not s.set_action_context(4, bad), "extra context key rejected")
	var stored: Dictionary = s.snapshot()
	check(s.restore_candidate(stored) and s.action_context(4) == Context.empty(), "external restore clears prior world provider inputs")
	check(s.snapshot() == stored, "provider lifecycle does not mutate persisted intent")

func test_formula_and_why() -> void:
	var s: RefCounted = neutral_world()
	check(s.set_action_context(4, all_context(5)), "all feasibility inputs")
	var evidence: int = s.record_event(t.draft(s))
	check(needs(s, 4, {"hunger_bps": 8000, "energy_bps": 7300, "safety_bps": 6000, "social_bps": 6100, "health_bps": 6500}, true, [evidence]), "state event causality")
	var why: Dictionary = s.why_current_intent(4)
	check(why.decision.facts.selected_action == "eat" and why.intent.decision_event_id == why.decision.event_id, "WHY resolves selected production trace")
	check(evidence in why.decision.parent_event_ids and why.causes.size() >= 6, "WHY actual evidence and threshold parents")
	for candidate: Dictionary in why.decision.facts.candidates:
		check(candidate.modifiers.size() == 2 and candidate.modifiers[0].key == "trait" and candidate.modifiers[1].key == "context", "ADR033 exact ordered subset")
		check(candidate.modifiers[0].bps == 10000 and candidate.modifiers[1].bps == 10000, "neutral traits and pinned context")
		check(candidate.final_score == candidate.base_desire and candidate.bounded_adjustment == 0, "real base and final scores")
		check(candidate.final_score >= 0 and candidate.final_score <= 10000, "score bounds")
	why.decision.facts.candidates.clear()
	check(not trace(s).candidates.is_empty(), "WHY read isolation")
	# Verify concrete rounded contributions, not just self-comparison with formula helper.
	var v: Dictionary = s.read_human("villagers", 4)
	v.traits.caution = 10000
	v.traits.boldness = 0
	v.traits.sociability = 10000
	var safety: Dictionary = Selector.score_candidate("seek_safety", v, 0)
	check(safety.modifiers[0].bps == 12750 and safety.modifiers[0].output == 77 and safety.final_score == 77, "centered signed traits 1500+1250 and half-up 76.5")
	check(Selector.score_candidate("rest", v, 0).modifiers[0].bps == 10750, "rest weights")
	check(Selector.score_candidate("seek_care", v, 0).modifiers[0].bps == 11500, "care weights")
	check(Selector.score_candidate("socialize", v, 5).modifiers[0].bps == 11500, "social weights")
	v.traits.caution = 0
	v.traits.boldness = 10000
	check(Selector.score_candidate("seek_safety", v, 0).modifiers[0].bps == 7250, "opposite traits change ranking pressure")
	var original: Dictionary = Selector.score_candidate("eat", v, 0)
	v.beliefs = [{"ignored": 999}]
	v.memory_ids = [999]
	v.body_profile = "not_a_scoring_term"
	v.traits.curiosity = 10000
	v.traits.skepticism = 0
	v.traits.compassion = 0
	v.traits.ambition = 10000
	check(Selector.score_candidate("eat", v, 0) == original, "deferred memory belief culture skill opportunity absent")
	var before: Dictionary = s.snapshot()
	var mutations: Array = ["score", "modifier", "choice", "target", "float", "extra"]
	for mode: String in mutations:
		var bad: Dictionary = before.duplicate(true)
		var facts: Dictionary = bad.ledger.events[-1].facts
		match mode:
			"score": facts.candidates[0].final_score += 1
			"modifier": facts.candidates[0].modifiers[1].bps = 9999
			"choice": facts.selected_action = "idle"
			"target": bad.world.villagers[0].current_intent.target_id = 5
			"float": facts.candidates[0].need_bps = 8000.0
			"extra": facts.candidates[0].modifiers.append({"key": "belief", "bps": 10000})
		check(not s.restore_candidate(bad) and s.snapshot() == before, "reject corrupted persisted DecisionTrace " + mode)
	check(s.why_current_intent(999).is_empty(), "WHY unknown villager")
	var fake: Dictionary = t.draft(s)
	fake.source_system = "human.utility"
	fake.event_type = "human.decision"
	fake.actors = [4]
	check(s.record_event(fake) == 0 and s.snapshot() == before, "public event API rejects missing real DecisionTrace")
	fake = s.event(s.read_human("villagers", 4).current_intent.decision_event_id)
	fake.erase("event_id")
	fake.facts.selected_action = "idle"
	check(s.record_event(fake) == 0 and s.snapshot() == before, "public event API rejects falsified selection")
	var varied := Session.new()
	var settlement: int = varied.register_settlement(1, "r")
	var cautious: Dictionary = Store.villager_spec(1, 0)
	cautious.needs.hunger_bps = 8000
	cautious.needs.safety_bps = 8000
	cautious.traits.caution = 10000
	cautious.traits.boldness = 0
	var bold: Dictionary = cautious.duplicate(true)
	bold.traits.caution = 0
	bold.traits.boldness = 10000
	check(not varied.register_household(settlement, "h", [cautious, bold]).is_empty(), "trait profile fixture through production registration")
	check(varied.set_action_context(4, all_context(), true) and varied.set_action_context(5, all_context(), true), "trait profile production selections")
	check(varied.read_human("villagers", 4).current_intent.action_key == "seek_safety" and varied.read_human("villagers", 5).current_intent.action_key == "eat", "traits alter actual selected intent")

func test_ties_and_hysteresis() -> void:
	var s: RefCounted = neutral_world()
	check(s.set_action_context(4, all_context()), "tie context")
	check(needs(s, 4, {"hunger_bps": 5000, "energy_bps": 5000}, true), "equal score selection")
	var facts: Dictionary = trace(s)
	check(facts.tie_break.action_keys == ["eat", "rest"] and facts.tie_break.stream == "human.utility_tiebreak", "sorted tie keys named stream")
	check(facts.selected_action == facts.tie_break.action_keys[facts.tie_break.selected_index], "actual tie draw selects winner")
	var before: Dictionary = s.snapshot()
	check(s.reevaluate_intent(4) and s.snapshot() == before, "continuation breaks reevaluation tie no new RNG or event")
	var current: String = facts.selected_action
	var challenger: String = "rest" if current == "eat" else "eat"
	var current_need: String = Selector.PRESSURE[current]
	var challenge_need: String = Selector.PRESSURE[challenger]
	check(needs(s, 4, {challenge_need: 5400}, true) and s.read_human("villagers", 4).current_intent.action_key == current, "+5 hysteresis resists +4 challenger")
	check(needs(s, 4, {challenge_need: 5600}, true) and s.read_human("villagers", 4).current_intent.action_key == challenger, "+6 challenger switches")
	var switching: Dictionary = trace(s)
	for candidate: Dictionary in switching.candidates:
		if candidate.action_key == current:
			check(candidate.continuation_component == 5 and candidate.bounded_adjustment == 5 and candidate.final_score == 55, "trace records applied continuation")
	check(needs(s, 4, {current_need: 6100}, false), "prepare adjusted exact tie")
	var save := Save.new("test")
	check(save.save_snapshot("b2_tie", s.snapshot()).ok, "tie save")
	var loaded := Session.new()
	var result: Dictionary = save.load_slot("b2_tie", false)
	check(result.ok and loaded.restore_candidate(result.snapshot), "tie load")
	check(loaded.set_action_context(4, all_context()), "explicit external context restored")
	check(s.reevaluate_intent(4) and loaded.reevaluate_intent(4) and s.snapshot() == loaded.snapshot(), "adjusted tie and RNG continue identically after real save/load")
	check(s.snapshot().world.rng_streams.keys() == ["human.utility_tiebreak"], "only authorized RNG stream created")
	var corrupt: Dictionary = before.duplicate(true)
	corrupt.ledger.events[-1].facts.tie_break.selected_index = 99
	var preserved: Dictionary = s.snapshot()
	check(not s.restore_candidate(corrupt) and s.snapshot() == preserved, "tampered tie metadata rejected atomically")

func configure_population(s: RefCounted) -> void:
	for v: Dictionary in s.snapshot().world.villagers:
		check(s.set_action_context(v.id, all_context()), "population provider interface")

func test_standard_and_growth() -> void:
	var start: int = Time.get_ticks_usec()
	var s: RefCounted = make_world(40, 12)
	configure_population(s)
	var creation: int = Time.get_ticks_usec() - start
	var repeated: RefCounted = make_world(40, 12)
	configure_population(repeated)
	repeated.scramble_runtime()
	start = Time.get_ticks_usec()
	var first_ok: bool = s.advance_time(288)
	var total_advance: int = Time.get_ticks_usec() - start
	check(first_ok and repeated.advance_time(288) and s.snapshot() == repeated.snapshot(), "40 villagers repeated-run and scrambled insertion determinism")
	var save := Save.new("test")
	check(save.save_snapshot("b2_standard", s.snapshot()).ok, "standard save")
	var result: Dictionary = save.load_slot("b2_standard", false)
	var loaded := Session.new()
	check(result.ok and loaded.restore_candidate(result.snapshot), "standard load")
	configure_population(loaded)
	start = Time.get_ticks_usec()
	var second_ok: bool = s.advance_time(288)
	total_advance += Time.get_ticks_usec() - start
	check(second_ok and loaded.advance_time(288) and s.snapshot() == loaded.snapshot(), "40-villager save/load continuation")
	start = Time.get_ticks_usec()
	check(s.advance_time(28 * 288), "standard total 30-day advance")
	total_advance += Time.get_ticks_usec() - start
	start = Time.get_ticks_usec()
	check(save.save_snapshot("b2_30days", s.snapshot()).ok, "30-day standard save")
	var save_us: int = Time.get_ticks_usec() - start
	start = Time.get_ticks_usec()
	result = save.load_slot("b2_30days", false)
	var load_us: int = Time.get_ticks_usec() - start
	check(result.ok and result.snapshot == s.snapshot(), "30-day exact load")
	var encoded: String = Codec.new().encode(save.make_envelope(s.snapshot()))
	check(not encoded.is_empty() and encoded.to_utf8_buffer().size() < 5000000, "standard save under 5MB hard budget")
	check(s.snapshot().world.memories.is_empty(), "no memory processing")
	print("B2_STANDARD population=40 households=12 days=30 create_us=", creation, " advance_30days_us=", total_advance, " save_us=", save_us, " load_us=", load_us, " bytes=", encoded.to_utf8_buffer().size(), " events=", s.snapshot().ledger.events.size())
	var stress: RefCounted = make_world(100, 25)
	configure_population(stress)
	start = Time.get_ticks_usec()
	check(stress.advance_time(30 * 288), "100 villagers bounded 30-day stress")
	var stress_us: int = Time.get_ticks_usec() - start
	encoded = Codec.new().encode(save.make_envelope(stress.snapshot()))
	check(not encoded.is_empty() and encoded.to_utf8_buffer().size() < 10000000, "stress under 10MB existing hard budget")
	print("B2_STRESS population=100 days=30 advance_us=", stress_us, " bytes=", encoded.to_utf8_buffer().size(), " events=", stress.snapshot().ledger.events.size())
	var graph: Dictionary = {}
	var legacy := B1.new(t)
	for module: String in ["core", "domain", "events", "app", "persistence", "simulation", "ai"]: legacy.dependency_graph("res://" + module, graph)
	var cycle: bool = false
	for path: String in graph: cycle = cycle or legacy.cyclic(graph, path, {}, {})
	check(not cycle, "complete production dependency graph including AI/simulation acyclic")
