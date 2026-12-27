extends RefCounted
const Session = preload("res://app/bootstrap/world_session.gd")
const Scenario = preload("res://tests/fixtures/meaning_scenario.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
var t: SceneTree

func _init(runner: SceneTree) -> void:
	t = runner

func check(ok: bool, label: String) -> void:
	t.check(ok, label)

func reject(s: RefCounted, state: Dictionary, label: String) -> void:
	var before: Dictionary = s.snapshot()
	check(not s.restore_candidate(state) and s.snapshot() == before, "meaning restore atomic rejection: " + label)

func event_in(state: Dictionary, id: int) -> Dictionary:
	for event: Dictionary in state.ledger.events:
		if event.event_id == id: return event
	return {}

func apply_one(s: RefCounted, subject: int, effects: Dictionary, confidence: int = 8000) -> Dictionary:
	var source: int = Scenario.actual(s)
	var candidate: Dictionary = Scenario.candidate("bounded", subject, confidence)
	candidate.belief_effects = effects.duplicate(true)
	return s.process_human_event(source, [4], [Scenario.perception()], [candidate])

func test_perception() -> void:
	var fixture: Dictionary = Scenario.create(3, 1)
	var s: RefCounted = fixture.session
	var source: int = Scenario.actual(s)
	var before: Dictionary = s.snapshot()
	var input: Dictionary = Scenario.perception(5000)
	input.distance_quality_bps = 5000
	input.attention_bps = 5000
	var result: Dictionary = s.process_human_event(source, [4, 5], [input, Scenario.perception(0)], [Scenario.candidate()])
	check(result.ok and result.observers.size() == 1, "only usable explicit observer receives meaning")
	if not result.ok or result.observers.is_empty(): return
	var row: Dictionary = result.observers[0]
	var observation: Dictionary = s.event(row.observation_event_id)
	check(observation.facts.quality_bps == 1250, "three fixed-point factors 5000 cubed")
	check(observation.parent_event_ids == [source] and observation.actors == [4], "observation actual parent and owner")
	check(observation.facts.perceived_facts.keys() == ["visible_detail", "visible_signal"], "only explicit sorted perceivable keys copied")
	check(s.read_human("villagers", 5) == before.world.villagers[1] and s.read_human("villagers", 6) == before.world.villagers[2], "zero-quality candidate and noncandidate remain ignorant")
	for event: Dictionary in s.snapshot().ledger.events:
		if event.source_system == "human.meaning":
			check(event.actors == [4] and not JSON.stringify(event.facts).contains("HIDDEN_TOKEN") and not JSON.stringify(event.facts).contains("hidden_marker"), "no hidden fact in any pipeline event")
	check(s.read_human("memories", row.memory_id).encoded_facts == observation.facts.perceived_facts, "memory copies only perceived facts")
	var why: Dictionary = s.why_memory(4, row.memory_id)
	check(why.source_reference == {"event_id": source, "event_type": "fixture.anomaly", "tick": 0}, "WHY source reference explicitly separated from observer knowledge")
	check(not JSON.stringify(why).contains("HIDDEN_TOKEN") and not why.source_reference.has("facts"), "WHY hidden-fact non-leakage")
	check(s.event(source).facts.hidden_secret == "HIDDEN_TOKEN", "objective ledger still retains actual hidden facts")
	input.perceivable_fact_keys.clear()
	why.memory.encoded_facts.visible_detail.samples[0] = 99
	observation.facts.perceived_facts.clear()
	check(s.read_human("memories", row.memory_id).encoded_facts.visible_detail.samples == [1, 2], "nested input and WHY copy isolation")
	check(s.why_memory(5, row.memory_id).is_empty() and s.why_interpretation(5, row.interpretation_event_id).is_empty(), "WHY owner boundary")
	before = s.snapshot()
	for factor: String in ["visibility_bps", "distance_quality_bps", "attention_bps"]:
		var zero: Dictionary = Scenario.perception()
		zero[factor] = 0
		check(s.process_human_event(source, [4], [zero], [Scenario.candidate()]).ok and s.snapshot() == before, "each zero factor produces no event memory belief IDs or RNG")
	var tiny: Dictionary = Scenario.perception(1)
	tiny.distance_quality_bps = 1
	check(s.process_human_event(source, [4], [tiny], [Scenario.candidate()]).ok and s.snapshot() == before, "rounded-zero quality gives no observation")
	check(s.process_human_event(source, [], [], [Scenario.candidate()]).ok and s.snapshot() == before, "empty candidate observer set is a no-op")
	for invalid: Variant in [-1, 10001, 0.5, true, "5000"]:
		var bad: Dictionary = Scenario.perception()
		bad.visibility_bps = invalid
		check(not s.process_human_event(source, [4], [bad], [Scenario.candidate()]).ok and s.snapshot() == before, "invalid perception normalized input")
	for keys: Array in [["missing"], ["visible_signal", "visible_signal"], [1]]:
		var bad: Dictionary = Scenario.perception()
		bad.perceivable_fact_keys = keys
		check(not s.process_human_event(source, [4], [bad], [Scenario.candidate()]).ok and s.snapshot() == before, "invalid perceivable key set")
	for ids: Array in [[5, 4], [4, 4], [2], [999], [4.0]]:
		var inputs: Array = []
		for _id: Variant in ids: inputs.append(Scenario.perception())
		check(not s.process_human_event(source, ids, inputs, [Scenario.candidate()]).ok and s.snapshot() == before, "observer set sorted unique resolved villagers")
	check(not s.process_human_event(source, [4, 5], [Scenario.perception()], [Scenario.candidate()]).ok, "observer-input alignment required")
	check(not s.process_human_event(999, [4], [Scenario.perception()], [Scenario.candidate()]).ok, "objective source resolution")
	var hidden: Dictionary = Scenario.candidate()
	hidden.evidence_weights = {"hidden_marker": 1000}
	check(not s.process_human_event(source, [4], [Scenario.perception()], [hidden]).ok and s.snapshot() == before, "hidden numeric evidence cannot bypass observation")
	hidden.evidence_weights = {"visible_detail": 1000}
	check(not s.process_human_event(source, [4], [Scenario.perception()], [hidden]).ok, "nonnumeric observed evidence rejected")
	hidden = Scenario.candidate()
	hidden.evidence = {"hidden_marker": 10000}
	check(not s.process_human_event(source, [4], [Scenario.perception()], [hidden]).ok, "no caller-injected separate evidence dictionary")
	check(not s.process_human_event(row.observation_event_id, [5], [Scenario.perception()], [Scenario.candidate()]).ok, "meaning events are not a rumor/source relay")
	var original: Dictionary = Scenario.create(1, 1)
	var actual_id: int = Scenario.actual(original.session)
	var changed: Dictionary = original.session.snapshot()
	event_in(changed, actual_id).facts.hidden_secret = "DIFFERENT_SECRET"
	event_in(changed, actual_id).facts.hidden_marker = 9999
	var comparison := Session.new()
	check(comparison.restore_candidate(changed), "alternate hidden objective facts fixture")
	check(original.session.process_human_event(actual_id, [4], [Scenario.perception()], Scenario.candidates(original.subject_id)).ok and comparison.process_human_event(actual_id, [4], [Scenario.perception()], Scenario.candidates(original.subject_id)).ok, "same observed inputs despite different objective hidden facts")
	check(original.session.snapshot().world == comparison.snapshot().world, "hidden facts have no effect on authoritative human state or RNG")
	var original_events: Array = original.session.snapshot().ledger.events.filter(func(e: Dictionary) -> bool: return e.source_system == "human.meaning")
	var changed_events: Array = comparison.snapshot().ledger.events.filter(func(e: Dictionary) -> bool: return e.source_system == "human.meaning")
	check(original_events == changed_events, "hidden facts have no effect on observation interpretation memory or belief traces")

func test_interpretation() -> void:
	var fixture: Dictionary = Scenario.create(2, 1)
	var s: RefCounted = fixture.session
	var source: int = Scenario.actual(s)
	var result: Dictionary = s.process_human_event(source, [4, 5], [Scenario.perception(), Scenario.perception()], Scenario.candidates(fixture.subject_id))
	check(result.ok and result.observers.size() == 2, "diverse observers process same objective event")
	if not result.ok: return
	var first: Dictionary = s.event(result.observers[0].interpretation_event_id).facts
	var second: Dictionary = s.event(result.observers[1].interpretation_event_id).facts
	check(first.selected_key == "agent_model" and second.selected_key == "natural_model", "centered traits select different generic candidates")
	check(first.confidence_bps == 7200 and second.confidence_bps == 7200, "4000 base +2000 traits +1000 quality +200 visible support")
	check(first.candidates[0].candidate.interpretation_key == "agent_model" and first.candidates[1].candidate.interpretation_key == "natural_model", "stable candidate ordering")
	check(first.candidates.size() == 2 and first.candidates[1].support_bps == 3200, "all real candidate support totals retained")
	check(s.read_human("villagers", 4).beliefs[0].recognition_bps == 2160 and s.read_human("villagers", 4).beliefs[0].trust_bps == 720, "confidence-scaled recognition and trust")
	check(s.read_human("villagers", 5).beliefs.is_empty() and result.observers[1].belief_updated_event_id == 0, "zero subject does not create belief")
	var v: Dictionary = s.read_human("villagers", 4)
	v.traits.curiosity = 6000
	var candidate: Dictionary = Scenario.candidate("math", 0, 1000)
	candidate.trait_weights = {"curiosity": 5000}
	candidate.evidence_weights = {"observation_quality_bps": 2500, "visible_signal": 5000}
	var row: Dictionary = Rules.score(candidate, v.traits, {"quality_bps": 8000, "perceived_facts": {"visible_signal": 4000}})
	check(row.support_bps == 5500 and row.trait_contributions[0].contribution_bps == 500, "independent exact support math")
	candidate.base_support_bps = 10000
	check(Rules.score(candidate, v.traits, {"quality_bps": 10000, "perceived_facts": {"visible_signal": 10000}}).support_bps == 10000, "support upper clamp")
	candidate.base_support_bps = 0
	candidate.trait_weights = {"curiosity": -10000}
	candidate.evidence_weights = {}
	check(Rules.score(candidate, v.traits, {"quality_bps": 10000, "perceived_facts": {}}).support_bps == 0, "support lower clamp")
	var before: Dictionary = s.snapshot()
	for mode: String in ["duplicate", "empty", "base", "trait_key", "trait_weight", "evidence_weight", "effect", "dimension", "subject", "valence", "key"]:
		var bad: Dictionary = Scenario.candidate()
		var candidates: Array = [bad]
		match mode:
			"duplicate": candidates.append(bad.duplicate(true))
			"empty": candidates.clear()
			"base": bad.base_support_bps = 10001
			"trait_key": bad.trait_weights = {"religion": 1}
			"trait_weight": bad.trait_weights = {"skepticism": -10001}
			"evidence_weight": bad.evidence_weights = {"observation_quality_bps": 0.5}
			"effect": bad.belief_effects = {"trust": 5001}
			"dimension": bad.belief_effects = {"good_evil": 1}
			"subject": bad.attributed_subject_id = 999
			"valence": bad.valence_key = ""
			"key": bad.interpretation_key = ""
		check(not s.process_human_event(source, [4], [Scenario.perception()], candidates).ok and s.snapshot() == before, "candidate rejection " + mode)
	for subject: int in [1, 2, 3, 4, result.observers[0].memory_id]:
		check(not s.process_human_event(source, [4], [Scenario.perception()], [Scenario.candidate("bad_subject", subject)]).ok and s.snapshot() == before, "subject must be reserved global untyped identity")

func test_beliefs_and_why() -> void:
	var fixture: Dictionary = Scenario.create(1, 1)
	var s: RefCounted = fixture.session
	var effects: Dictionary = {}
	for dimension: String in Rules.DIMENSIONS: effects[dimension] = 5000
	var first_result: Dictionary = {}
	for iteration: int in range(3):
		var result: Dictionary = apply_one(s, fixture.subject_id, effects)
		check(result.ok, "positive six-dimension update")
		if not result.ok: return
		if iteration == 0: first_result = result
		var belief: Dictionary = s.read_human("villagers", 4).beliefs[0]
		for dimension: String in Rules.DIMENSIONS:
			check(belief[dimension + "_bps"] == mini(10000, (iteration + 1) * 4000), "independent dimension bounded positive " + dimension)
		var update: Dictionary = s.event(result.observers[0].belief_updated_event_id)
		check(update.facts.signed_deltas.fear_bps == 4000 and update.facts.signed_deltas.dependence_bps == 4000, "frozen fear/dependence fixed-point invariants")
	for dimension: String in Rules.DIMENSIONS: effects[dimension] = -5000
	for iteration: int in range(3):
		var result: Dictionary = apply_one(s, fixture.subject_id, effects)
		check(result.ok, "negative six-dimension update")
		if not result.ok: return
		for dimension: String in Rules.DIMENSIONS:
			check(s.read_human("villagers", 4).beliefs[0][dimension + "_bps"] == maxi(0, 10000 - (iteration + 1) * 4000), "signed lower clamp " + dimension)
	var independent: Dictionary = apply_one(s, fixture.subject_id, {"fear": 5000, "dependence": 2500, "recognition": 1250}, 10000)
	check(independent.ok, "independent belief axes")
	var belief: Dictionary = s.read_human("villagers", 4).beliefs[0]
	check(belief.fear_bps == 5000 and belief.dependence_bps == 2500 and belief.recognition_bps == 1250 and belief.trust_bps == 0 and belief.devotion_bps == 0 and belief.reverence_bps == 0, "no alignment aggregate or dimension coupling")
	var why: Dictionary = s.why_belief(4, fixture.subject_id)
	var observation: Dictionary = why.observation
	var interpretation: Dictionary = why.interpretation
	var created: Dictionary = why.memory_created
	var update: Dictionary = why.belief_update
	check(observation.parent_event_ids == [why.source_reference.event_id], "actual -> observation")
	check(interpretation.parent_event_ids == [observation.event_id], "observation -> interpretation")
	check(created.parent_event_ids == [observation.event_id, interpretation.event_id], "observation/interpretation -> memory creation")
	check(update.parent_event_ids == [interpretation.event_id, created.event_id], "interpretation/memory creation -> belief update")
	check(why.causes.size() == 6 and not JSON.stringify(why).contains("HIDDEN_TOKEN"), "bounded full belief WHY graph excludes hidden knowledge")
	check(why.memory.salience_bps == 10000 and why.memory.emotional_intensity_bps == 0 and why.memory.retention_key == "normal" and why.memory.created_tick == why.memory.last_reinforced_tick, "exact memory development defaults")
	check(s.read_human("villagers", 4).memory_ids.size() == 7 and s.snapshot().world.memories.size() == 7, "memory owner reciprocity over updates")
	var frozen: Dictionary = s.read_human("memories", first_result.observers[0].memory_id)
	check(frozen.salience_bps == 10000 and frozen.last_reinforced_tick == frozen.created_tick, "prior memories never reinforced or decayed")
	why.belief.fear_bps = 0
	why.belief_update.facts.new_values.fear_bps = 0
	check(s.read_human("villagers", 4).beliefs[0].fear_bps == 5000, "belief WHY detached read")
	check(s.why_belief(999, fixture.subject_id).is_empty() and s.why_belief(4, 999).is_empty(), "unknown belief WHY empty")
	var zero: Dictionary = apply_one(s, 0, {"recognition": 5000})
	check(zero.ok and zero.observers[0].belief_updated_event_id == 0 and s.read_human("villagers", 4).beliefs[0] == belief, "zero attribution never alters existing beliefs")
	var neutral: Dictionary = apply_one(s, fixture.subject_id, {"recognition": 5000, "trust": -5000}, 0)
	check(neutral.ok and s.read_human("villagers", 4).beliefs[0].recognition_bps == 1250 and s.read_human("villagers", 4).beliefs[0].trust_bps == 0, "zero confidence produces zero signed deltas")
	for dimension: String in Rules.DIMENSIONS:
		var bad: Dictionary = Scenario.candidate("bounded", fixture.subject_id)
		bad.belief_effects = {dimension: -5001}
		var previous: Dictionary = s.snapshot()
		check(not s.process_human_event(previous.ledger.events[3].event_id, [4], [Scenario.perception()], [bad]).ok and s.snapshot() == previous, "signed negative effect limit " + dimension)
	var second_subject: int = s.allocate_entity()
	check(apply_one(s, second_subject, {"trust": 2000}).ok and s.read_human("villagers", 4).beliefs.size() == 2, "independent sorted second-subject belief")
	test_belief_noop_correction()
	test_unanchored_belief_correction()

func test_ties_and_atomicity() -> void:
	var fixture: Dictionary = Scenario.create(2, 1)
	var s: RefCounted = fixture.session
	var source: int = Scenario.actual(s)
	var candidates: Array = [Scenario.candidate("z_model", fixture.subject_id, 5000), Scenario.candidate("a_model", fixture.subject_id, 5000)]
	var save := Save.new("test")
	check(save.save_snapshot("b3_tie_before", s.snapshot()).ok, "real pre-tie save")
	var loaded := Session.new()
	var disk: Dictionary = save.load_slot("b3_tie_before", false)
	check(disk.ok and loaded.restore_candidate(disk.snapshot), "real pre-tie load")
	var result: Dictionary = s.process_human_event(source, [4, 5], [Scenario.perception(), Scenario.perception()], candidates)
	check(result.ok and loaded.process_human_event(source, [4, 5], [Scenario.perception(), Scenario.perception()], candidates).ok and s.snapshot() == loaded.snapshot(), "named interpretation tie deterministic after save/load")
	if not result.ok: return
	var facts: Dictionary = s.event(result.observers[0].interpretation_event_id).facts
	check(facts.tie_break.interpretation_keys == ["a_model", "z_model"] and facts.tie_break.stream == "human.interpretation_tiebreak", "stable keys and reserved named stream")
	check(facts.selected_key == facts.tie_break.interpretation_keys[facts.tie_break.selected_index], "actual draw chooses selected interpretation")
	check(s.snapshot().world.rng_streams.keys() == ["human.interpretation_tiebreak"], "no hidden/global RNG streams")
	check(save.save_snapshot("b3_tie_after", s.snapshot()).ok, "post-draw save")
	disk = save.load_slot("b3_tie_after", false)
	check(disk.ok and loaded.restore_candidate(disk.snapshot), "post-draw load")
	check(s.process_human_event(source, [4], [Scenario.perception()], candidates).ok and loaded.process_human_event(source, [4], [Scenario.perception()], candidates).ok and s.snapshot() == loaded.snapshot(), "persisted stream state continues another tie")
	var before: Dictionary = s.snapshot()
	var bad_input: Dictionary = Scenario.perception()
	bad_input.attention_bps = -1
	check(not s.process_human_event(source, [4, 5], [Scenario.perception(), bad_input], candidates).ok and s.snapshot() == before, "later invalid observer rolls back entire request")
	var exhausted: Dictionary = before.duplicate(true)
	exhausted.world.entity_next = Fixed.MAX - 1
	check(s.restore_candidate(exhausted), "near entity exhaustion fixture")
	check(not s.process_human_event(source, [4, 5], [Scenario.perception(), Scenario.perception()], candidates).ok and s.snapshot() == exhausted, "late memory allocation failure rolls back IDs events RNG and belief")
	exhausted = before.duplicate(true)
	exhausted.ledger.event_next = Fixed.MAX - 2
	check(s.restore_candidate(exhausted), "near event exhaustion fixture")
	check(not s.process_human_event(source, [4], [Scenario.perception()], candidates).ok and s.snapshot() == exhausted, "mid-chain event failure rolls back entire pipeline")
	var forged: Dictionary = t.draft(s)
	forged.source_system = "human.meaning"
	forged.event_type = "human.observation"
	check(s.record_event(forged) == 0 and s.snapshot() == exhausted, "public event API cannot publish partial controlled meaning chain")

func test_persisted_validation() -> void:
	var fixture: Dictionary = Scenario.create(2, 1)
	var s: RefCounted = fixture.session
	var result: Dictionary = apply_one(s, fixture.subject_id, {"recognition": 3000, "trust": 1000})
	check(result.ok, "meaning validation fixture")
	if not result.ok: return
	var row: Dictionary = result.observers[0]
	var before: Dictionary = s.snapshot()
	for mode: String in ["hidden_observation", "quality", "perception_float", "support", "trait_input", "selected", "effects", "subject", "salience", "emotional", "memory_owner", "memory_facts", "belief_delta", "bool_delta", "bool_perceived", "belief_old", "belief_new", "belief_link", "parent", "missing_chain"]:
		var bad: Dictionary = before.duplicate(true)
		var observation: Dictionary = event_in(bad, row.observation_event_id)
		var interpretation: Dictionary = event_in(bad, row.interpretation_event_id)
		var belief: Dictionary = event_in(bad, row.belief_updated_event_id)
		match mode:
			"hidden_observation": observation.facts.perceived_facts.hidden_secret = "HIDDEN_TOKEN"
			"quality": observation.facts.quality_bps -= 1
			"perception_float": observation.facts.perception_input.attention_bps = 1.0
			"support": interpretation.facts.candidates[0].support_bps -= 1
			"trait_input": interpretation.facts.trait_inputs.skepticism = 10001
			"selected": interpretation.facts.selected_key = "invented"
			"effects": interpretation.facts.belief_effects.recognition = 5001
			"subject": interpretation.facts.attributed_subject_id = 4
			"salience": bad.world.memories[0].salience_bps = 1
			"emotional": bad.world.memories[0].emotional_intensity_bps = 1
			"memory_owner": bad.world.memories[0].owner_id = 5
			"memory_facts": bad.world.memories[0].encoded_facts.hidden_secret = "HIDDEN_TOKEN"
			"belief_delta": belief.facts.signed_deltas.trust_bps += 1
			"bool_delta": belief.facts.signed_deltas.fear_bps = false
			"bool_perceived": observation.facts.perceived_facts.visible_detail.samples[0] = true
			"belief_old": belief.facts.old_values.trust_bps += 1
			"belief_new": bad.world.villagers[0].beliefs[0].trust_bps += 1
			"belief_link": bad.world.villagers[0].beliefs[0].last_update_event_id = row.interpretation_event_id
			"parent": belief.parent_event_ids = [row.observation_event_id]
			"missing_chain":
				bad.ledger.events.pop_back()
				bad.ledger.edges = bad.ledger.edges.filter(func(edge: Dictionary) -> bool: return edge.child_event_id != row.belief_updated_event_id)
				bad.world.villagers[0].beliefs.clear()
		reject(s, bad, mode)
	var save := Save.new("test")
	check(save.save_snapshot("b3_valid", before).ok, "meaning real disk save")
	var disk: Dictionary = save.load_slot("b3_valid", false)
	check(disk.ok and disk.snapshot == before, "meaning exact disk roundtrip")
	var malformed: Dictionary = before.duplicate(true)
	event_in(malformed, row.interpretation_event_id).facts.confidence_bps = 9999
	var envelope: Dictionary = save.make_envelope(malformed)
	var file := FileAccess.open(save.slot_path("b3_malformed_signed"), FileAccess.WRITE)
	file.store_string(Codec.new().encode(envelope))
	file.close()
	check(not save.load_slot("b3_malformed_signed", false).ok and s.snapshot() == before, "checksum-valid malformed meaning rejected by real load path")

func digest(s: RefCounted) -> String:
	return Codec.new().encode(s.snapshot()).sha256_text()

func test_integration() -> void:
	var started: int = Time.get_ticks_usec()
	var fixture: Dictionary = Scenario.create()
	check(not fixture.is_empty(), "standard 40/12 fixture creation")
	var s: RefCounted = fixture.session
	var creation_us: int = Time.get_ticks_usec() - started
	started = Time.get_ticks_usec()
	check(s.advance_time(30 * 288), "standard 30-day maintenance with protected cadence")
	var advance_us: int = Time.get_ticks_usec() - started
	var source: int = Scenario.actual(s)
	var request: Dictionary = Scenario.request(s, 12)
	started = Time.get_ticks_usec()
	var result: Dictionary = s.process_human_event(source, request.ids, request.inputs, Scenario.candidates(fixture.subject_id))
	var meaning_us: int = Time.get_ticks_usec() - started
	check(result.ok and result.observers.size() == 9, "standard subset of nine actual witnesses")
	if not result.ok: return
	var repeated: Dictionary = Scenario.create()
	check(repeated.session.advance_time(30 * 288), "repeat standard advance")
	var source2: int = Scenario.actual(repeated.session)
	var reversed_candidates: Array = Scenario.candidates(repeated.subject_id)
	reversed_candidates.reverse()
	check(repeated.session.process_human_event(source2, request.ids, request.inputs, reversed_candidates).ok and digest(s) == digest(repeated.session), "standard repeat-run digest and input catalog-order independence")
	var save := Save.new("test")
	started = Time.get_ticks_usec()
	check(save.save_snapshot("b3_standard", s.snapshot()).ok, "standard meaning save")
	var save_us: int = Time.get_ticks_usec() - started
	started = Time.get_ticks_usec()
	var disk: Dictionary = save.load_slot("b3_standard", false)
	var load_us: int = Time.get_ticks_usec() - started
	var loaded := Session.new()
	check(disk.ok and loaded.restore_candidate(disk.snapshot) and digest(loaded) == digest(s), "standard load identical material digest")
	var encoded: String = Codec.new().encode(save.make_envelope(s.snapshot()))
	check(encoded.to_utf8_buffer().size() < 5000000, "integrated standard hard save budget under 5MB")
	print("B3_STANDARD villagers=40 households=12 days=30 observers=9 create_us=", creation_us, " advance_us=", advance_us, " meaning_us=", meaning_us, " save_us=", save_us, " load_us=", load_us, " bytes=", encoded.to_utf8_buffer().size(), " events=", s.snapshot().ledger.events.size(), " digest=", digest(s))
	check(s.advance_time(12) and loaded.advance_time(12), "standard post-load maintenance")
	check(Scenario.actual(s, 2) == Scenario.actual(loaded, 2), "post-load EventId continuation")
	var continued_source: int = s.snapshot().ledger.events[-1].event_id
	check(s.process_human_event(continued_source, request.ids, request.inputs, Scenario.candidates(fixture.subject_id)).ok and loaded.process_human_event(continued_source, request.ids, request.inputs, Scenario.candidates(fixture.subject_id)).ok and digest(s) == digest(loaded), "standard save/load pipeline continuation digest")
	var stress: Dictionary = Scenario.create(100, 25)
	started = Time.get_ticks_usec()
	check(stress.session.advance_time(30 * 288), "100-villager 30-day integrated stress")
	var stress_advance: int = Time.get_ticks_usec() - started
	var stress_source: int = Scenario.actual(stress.session)
	var stress_request: Dictionary = Scenario.request(stress.session, 30)
	started = Time.get_ticks_usec()
	var stress_result: Dictionary = stress.session.process_human_event(stress_source, stress_request.ids, stress_request.inputs, Scenario.candidates(stress.subject_id))
	var stress_meaning: int = Time.get_ticks_usec() - started
	check(stress_result.ok and stress_result.observers.size() == 24, "100-villager explicit bounded observer set")
	encoded = Codec.new().encode(save.make_envelope(stress.session.snapshot()))
	check(encoded.to_utf8_buffer().size() < 10000000, "integrated stress hard cap unchanged under 10MB")
	check(save.save_snapshot("b3_stress", stress.session.snapshot()).ok and save.load_slot("b3_stress", false).snapshot == stress.session.snapshot(), "stress exact save/load")
	print("B3_STRESS villagers=100 days=30 observers=24 advance_us=", stress_advance, " meaning_us=", stress_meaning, " bytes=", encoded.to_utf8_buffer().size(), " events=", stress.session.snapshot().ledger.events.size(), " digest=", digest(stress.session))

func check_reaffirmation(s: RefCounted, subject: int, effects: Dictionary, confidence: int, label: String) -> Dictionary:
	var before: Dictionary = s.snapshot()
	var belief: Dictionary = s.read_human("villagers", 4).beliefs[0]
	var why: Dictionary = s.why_belief(4, subject)
	var result: Dictionary = apply_one(s, subject, effects, confidence)
	check(result.ok, label + " succeeds")
	if not result.ok: return {}
	var row: Dictionary = result.observers[0]
	check(row.belief_updated_event_id == 0, label + " returns no belief event")
	check(s.read_human("villagers", 4).beliefs[0] == belief, label + " preserves every belief field and anchor")
	check(s.why_belief(4, subject) == why, label + " preserves complete material WHY")
	check(s.snapshot().world.memories.size() == before.world.memories.size() + 1, label + " still allocates memory")
	check(s.snapshot().ledger.events.size() == before.ledger.events.size() + 4, label + " publishes source plus observation interpretation memory only")
	check(s.event(row.observation_event_id).event_type == "human.observation" and s.event(row.interpretation_event_id).event_type == "human.interpretation" and s.event(row.memory_created_event_id).event_type == "human.memory_created", label + " complete observation path")
	check(s.read_human("villagers", 4).memory_ids.has(row.memory_id) and s.read_human("memories", row.memory_id).owner_id == 4, label + " memory remains reciprocal")
	return row

func without_updates(state: Dictionary, removed: Array) -> Dictionary:
	var result: Dictionary = state.duplicate(true)
	result.ledger.events = result.ledger.events.filter(func(e: Dictionary) -> bool: return not e.event_id in removed)
	result.ledger.edges = result.ledger.edges.filter(func(e: Dictionary) -> bool: return not e.child_event_id in removed)
	return result

func test_belief_noop_correction() -> void:
	var fixture: Dictionary = Scenario.create(1, 1)
	var s: RefCounted = fixture.session
	var subject: int = fixture.subject_id
	var first: Dictionary = apply_one(s, subject, {"recognition": 5000}, 0)
	check(first.ok and first.observers[0].belief_updated_event_id > 0, "first zero-confidence attribution still forms belief")
	var formation: Dictionary = s.read_human("villagers", 4).beliefs[0]
	check(formation.last_update_event_id == first.observers[0].belief_updated_event_id, "first zero formation anchors event")
	for dimension: String in Rules.DIMENSIONS: check(formation[dimension + "_bps"] == 0, "first attribution numeric zero " + dimension)
	var missing_first: Dictionary = without_updates(s.snapshot(), [formation.last_update_event_id])
	missing_first.world.villagers[0].beliefs.clear()
	reject(s, missing_first, "first zero attribution cannot omit formation")
	var material: Dictionary = apply_one(s, subject, {"recognition": 2500, "trust": 1000}, 10000)
	check(material.ok and material.observers[0].belief_updated_event_id > formation.last_update_event_id, "material existing update emits newer anchor")
	var prior: Dictionary = s.read_human("villagers", 4).beliefs[0]
	check(prior.recognition_bps == 2500 and prior.trust_bps == 1000 and prior.last_update_event_id == material.observers[0].belief_updated_event_id, "material vector and anchor exact")
	var missing_material: Dictionary = without_updates(s.snapshot(), [prior.last_update_event_id])
	missing_material.world.villagers[0].beliefs[0] = formation
	reject(s, missing_material, "material result cannot omit update")
	var noop: Dictionary = check_reaffirmation(s, subject, {"recognition": 5000, "trust": -5000}, 0, "existing zero confidence")
	var zero_effects: Dictionary = {}
	for dimension: String in Rules.DIMENSIONS: zero_effects[dimension] = 0
	check_reaffirmation(s, subject, zero_effects, 10000, "existing all-zero effects")
	check_reaffirmation(s, subject, {}, 10000, "existing absent effects")
	var save := Save.new("test")
	var before_save: Dictionary = s.snapshot()
	var prior_why: Dictionary = s.why_belief(4, subject)
	check(save.save_snapshot("b3_1_noop", before_save).ok, "no-op reaffirmation saves")
	var disk: Dictionary = save.load_slot("b3_1_noop", false)
	var loaded := Session.new()
	check(disk.ok and loaded.restore_candidate(disk.snapshot) and loaded.snapshot() == before_save, "corrected omitted chains roundtrip exactly")
	check(loaded.why_belief(4, subject) == prior_why and loaded.read_human("villagers", 4).beliefs[0] == prior, "load preserves prior belief and material WHY anchor")
	for effects: Dictionary in [zero_effects, {"recognition": 1000}, {"trust": -5000}]:
		check(apply_one(s, subject, effects, 10000).ok and apply_one(loaded, subject, effects, 10000).ok and s.snapshot() == loaded.snapshot(), "normal/load continuation identical across no-op and material deltas")
	# Construct the formerly emitted no-op with valid IDs, edges, math and final anchor.
	var forged: Dictionary = before_save.duplicate(true)
	var bogus: Dictionary = s.event(prior.last_update_event_id)
	bogus.event_id = forged.ledger.event_next
	forged.ledger.event_next += 1
	bogus.parent_event_ids = [noop.interpretation_event_id, noop.memory_created_event_id]
	var old_values: Dictionary = Rules.zero_values()
	for key: String in old_values: old_values[key] = prior[key]
	bogus.facts = Rules.belief_change(old_values, {"recognition": 5000, "trust": -5000}, 0)
	bogus.facts.merge({"subject_id": subject, "interpretation_event_id": noop.interpretation_event_id, "memory_created_event_id": noop.memory_created_event_id})
	forged.ledger.events.append(bogus)
	for parent: int in bogus.parent_event_ids:
		forged.ledger.edges.append({"child_event_id": bogus.event_id, "parent_event_id": parent, "relation": "causes", "weight": 1})
	forged.world.villagers[0].beliefs[0].last_update_event_id = bogus.event_id
	reject(s, forged, "explicit no-op event after prior belief history")
	check(not save.validate(save.make_envelope(forged)).ok, "signed explicit no-op rejected by persistence")
	# Saturation must suppress even when the confidence-scaled formula delta is nonzero.
	var saturated: Dictionary = Scenario.create(1, 1)
	var full: RefCounted = saturated.session
	var upward: Dictionary = {}
	var downward: Dictionary = {}
	for dimension: String in Rules.DIMENSIONS:
		upward[dimension] = 5000
		downward[dimension] = -5000
	check(apply_one(full, saturated.subject_id, upward, 10000).ok and apply_one(full, saturated.subject_id, upward, 10000).ok, "reach upper saturation materially")
	check_reaffirmation(full, saturated.subject_id, upward, 10000, "upper clamp-saturated")
	check(apply_one(full, saturated.subject_id, downward, 10000).ok and apply_one(full, saturated.subject_id, downward, 10000).ok, "reach lower saturation materially")
	check_reaffirmation(full, saturated.subject_id, downward, 10000, "lower clamp-saturated")
	var empty_first: Dictionary = Scenario.create(1, 1)
	var created: Dictionary = apply_one(empty_first.session, empty_first.subject_id, {}, 10000)
	check(created.ok and created.observers[0].belief_updated_event_id > 0, "first all-zero effects still creates belief event")
	# A future saturated vector cannot justify omitting an earlier material increase.
	var temporal: Dictionary = Scenario.create(1, 1)
	var history: RefCounted = temporal.session
	check(apply_one(history, temporal.subject_id, {}, 10000).ok, "temporal zero formation")
	var up: Dictionary = apply_one(history, temporal.subject_id, {"recognition": 5000}, 10000)
	var down: Dictionary = apply_one(history, temporal.subject_id, {"recognition": -5000}, 10000)
	check(up.ok and down.ok and apply_one(history, temporal.subject_id, {"recognition": 5000}, 10000).ok and apply_one(history, temporal.subject_id, {"recognition": 5000}, 10000).ok, "temporal later saturated history")
	var future_justified: Dictionary = without_updates(history.snapshot(), [up.observers[0].belief_updated_event_id, down.observers[0].belief_updated_event_id])
	reject(history, future_justified, "later saturation cannot justify earlier omitted material update")

func test_unanchored_belief_correction() -> void:
	for nonmeaning_anchor: bool in [false, true]:
		var fixture: Dictionary = Scenario.create(1, 1)
		var s: RefCounted = fixture.session
		var subject: int = fixture.subject_id
		var anchor_id: int = Scenario.actual(s) if nonmeaning_anchor else 0
		var stored: Dictionary = Rules.zero_values()
		for key: String in stored: stored[key] = 3500
		stored.merge({"subject_id": subject, "last_update_event_id": anchor_id})
		var initial: Dictionary = s.snapshot()
		initial.world.villagers[0].beliefs.append(stored.duplicate(true))
		check(s.restore_candidate(initial) and s.snapshot() == initial, "accepted stored belief with zero or non-meaning anchor")
		var save := Save.new("test")
		check(save.validate(save.make_envelope(initial)).ok, "unanchored fixture passes authoritative persistence validation")
		check(s.why_belief(4, subject).get("meaning_evidence_available") == false, "stored belief initially lacks meaning WHY")
		var result: Dictionary = apply_one(s, subject, {}, 10000)
		check(result.ok, "unanchored numeric no-op commits rather than rolling back")
		if not result.ok: continue
		var row: Dictionary = result.observers[0]
		check(row.belief_updated_event_id > 0 and row.belief_updated_event_id != anchor_id, "first meaning anchor emitted for stored belief")
		var expected: Dictionary = stored.duplicate(true)
		expected.last_update_event_id = row.belief_updated_event_id
		check(s.read_human("villagers", 4).beliefs[0] == expected, "all stored dimensions preserved and only anchor replaced")
		var update: Dictionary = s.event(row.belief_updated_event_id)
		check(update.source_system == "human.meaning" and update.event_type == "human.belief_updated" and update.actors == [4] and update.facts.subject_id == subject, "new anchor matches all four provenance fields")
		check(update.facts.old_values == update.facts.new_values, "first stored-belief meaning event is numerically no-op")
		check(s.snapshot().ledger.events.size() == initial.ledger.events.size() + 5, "source plus complete four-event meaning chain created")
		check(s.event(row.observation_event_id).event_type == "human.observation" and s.event(row.interpretation_event_id).event_type == "human.interpretation" and s.event(row.memory_created_event_id).event_type == "human.memory_created", "unanchored no-op publishes observation interpretation memory")
		check(s.snapshot().world.memories.size() == initial.world.memories.size() + 1 and s.read_human("villagers", 4).memory_ids.has(row.memory_id), "new anchored memory retained by owner")
		var why: Dictionary = s.why_belief(4, subject)
		check(why.has("belief_update") and why.belief_update.event_id == row.belief_updated_event_id and why.memory_created.event_id == row.memory_created_event_id, "WHY exposes newly established meaning evidence")
		var slot: String = "b3_2_anchor_" + str(nonmeaning_anchor)
		check(save.save_snapshot(slot, s.snapshot()).ok, "newly anchored state saves")
		var disk: Dictionary = save.load_slot(slot, false)
		var loaded := Session.new()
		check(disk.ok and loaded.restore_candidate(disk.snapshot) and loaded.snapshot() == s.snapshot(), "newly anchored state roundtrips exactly")
		check(loaded.why_belief(4, subject) == why, "new meaning WHY survives roundtrip")
		check_reaffirmation(s, subject, {}, 10000, "second no-op after stored-belief anchoring")
		var repeated: Dictionary = apply_one(loaded, subject, {}, 10000)
		check(repeated.ok and repeated.observers[0].belief_updated_event_id == 0 and loaded.snapshot() == s.snapshot(), "loaded second no-op deterministic and suppressed")
		for effects: Dictionary in [{"trust": 1000}, {}, {"recognition": -5000}]:
			check(apply_one(s, subject, effects, 10000).ok and apply_one(loaded, subject, effects, 10000).ok and s.snapshot() == loaded.snapshot(), "stored-belief normal/load material and no-op continuation identical")
