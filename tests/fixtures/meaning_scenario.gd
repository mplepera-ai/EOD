extends RefCounted
## Production-facing deterministic scenario data only; no parallel simulation model.
const Session = preload("res://app/bootstrap/world_session.gd")
const Store = preload("res://domain/humans/human_store.gd")

static func create(count: int = 40, households: int = 12) -> Dictionary:
	var session := Session.new(350026)
	var settlement: int = session.register_settlement(10, "island.starting_village")
	var ordinal: int = 0
	for h: int in range(households):
		var specs: Array = []
		@warning_ignore("integer_division")
		var size: int = count / households + (1 if h < count % households else 0)
		for _i: int in range(size):
			var spec: Dictionary = Store.villager_spec(ordinal, -2000000)
			spec.traits.skepticism = 0 if ordinal % 2 == 0 else 10000
			specs.append(spec)
			ordinal += 1
		if session.register_household(settlement, "home", specs).is_empty(): return {}
	var subject: int = session.allocate_entity()
	return {"session": session, "subject_id": subject}

static func actual(session: RefCounted, marker: int = 1) -> int:
	return session.record_event({"event_type": "fixture.anomaly", "tick": session.snapshot().world.tick,
		"location": {}, "actors": [], "targets": [], "source_system": "fixture.objective", "initiating_command": "anomaly",
		"parent_event_ids": [], "facts": {"visible_signal": 4000, "visible_detail": {"shape": "ring", "samples": [1, 2]}, "hidden_secret": "HIDDEN_TOKEN", "hidden_marker": marker},
		"state_deltas": {}, "importance": "notable", "retention_policy": "full", "tags": ["test"]})

static func perception(quality: int = 10000) -> Dictionary:
	return {"visibility_bps": quality, "distance_quality_bps": 10000, "attention_bps": 10000,
		"perceivable_fact_keys": ["visible_signal", "visible_detail"]}

static func candidate(key: String = "generic", subject: int = 0, support: int = 8000) -> Dictionary:
	return {"interpretation_key": key, "base_support_bps": support, "trait_weights": {}, "evidence_weights": {},
		"attributed_subject_id": subject, "belief_effects": {}, "valence_key": "neutral"}

static func candidates(subject: int) -> Array:
	var agent: Dictionary = candidate("agent_model", subject, 4000)
	agent.trait_weights = {"skepticism": -4000}
	agent.evidence_weights = {"observation_quality_bps": 1000, "visible_signal": 500}
	agent.belief_effects = {"recognition": 3000, "trust": 1000}
	var natural: Dictionary = candidate("natural_model", 0, 4000)
	natural.trait_weights = {"skepticism": 4000}
	natural.evidence_weights = agent.evidence_weights.duplicate(true)
	return [natural, agent] # Production must sort this caller-supplied catalog.

static func request(session: RefCounted, observer_count: int) -> Dictionary:
	var ids: Array = []
	var inputs: Array = []
	var villagers: Array = session.snapshot().world.villagers
	for i: int in range(observer_count):
		ids.append(villagers[i].id)
		inputs.append(perception(0 if i % 5 == 0 else (5000 if i % 3 == 0 else 10000)))
	return {"ids": ids, "inputs": inputs}
