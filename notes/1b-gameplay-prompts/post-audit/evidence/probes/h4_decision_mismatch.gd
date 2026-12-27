extends SceneTree
## H4 · stale or null intent beside a committed eating decision (tick 144).
## Works on the mobile line (fork_maintenance) and the gameplay line (restore_validated).
const Island = preload("res://app/gameplay/starting_island.gd")
const World = preload("res://domain/world/world_state.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const FOOD := {"food_available":true,"rest_available":false,"safety_destination_available":false,
	"social_partner_id":0,"care_available":false}

func digest(s) -> String:
	return Codec.new().encode(s.snapshot()).sha256_text()

func fork(s) -> Dictionary:
	var ids: Array = s._world.humans.ordered_villager_ids()
	if s._world.has_method("fork_maintenance"):
		return {"before": s._world, "world": s._world.fork_maintenance(null, ids), "ledger": s._ledger.fork_tick(null) if s._ledger.fork_tick.get_argument_count() > 0 else s._ledger.fork_tick()}
	var before: Dictionary = s._world.snapshot()
	var w := World.new()
	w.restore_validated(before)
	return {"before": before, "world": w, "ledger": s._ledger.fork_tick()}

func run_case(base_snapshot: Dictionary, fault: String) -> Dictionary:
	var s = Island.Session.new()
	assert(s.restore_candidate(base_snapshot))
	assert(s.set_action_context(6, FOOD))
	var live_world = s._world
	var live_ledger = s._ledger
	var d0 := digest(s)
	var next0: int = s._ledger.next_id()
	var f: Dictionary = fork(s)
	var w = f.world
	var ledger = f.ledger
	var m := Maintenance.new()
	m._latest = ledger.latest_causes()
	var old: Variant = w.humans.read("villagers", 6).current_intent
	assert(w.clock.advance(12))
	assert(m.step(w, ledger, w.humans.ordered_villager_ids(), s._context_provider))
	var actor: Dictionary = w.humans.read("villagers", 6)
	var decision: int = actor.current_intent.decision_event_id
	var selected: String = ledger.event(decision).facts.selected_action
	match fault:
		"prior": actor.current_intent = old.duplicate(true) if old is Dictionary else old
		"prior_ref":
			# Reuse the exact pre-tick intent object (no copy) from the published before-world.
			var live_before = f.before
			if live_before is Dictionary: actor.current_intent = old
			else: actor.current_intent = live_before.humans._stores.villagers[6].current_intent
		"null": actor.current_intent = null
		"clean": pass
		"prior_inplace", "null_inplace":
			# Surgical: edit only current_intent inside the staged store, keep every other field reference.
			var staged: Dictionary = w.humans._stores.villagers[6]
			var before_intent: Variant = (f.before.humans._stores.villagers[6].current_intent) if not f.before is Dictionary else old
			staged["current_intent"] = before_intent if fault == "prior_inplace" else null
	if fault not in ["clean", "prior_inplace", "null_inplace"]: w.humans.replace_villager(actor)
	var accepted: bool = s._commit_tick(f.before, w, ledger)
	var row := {"fault": fault, "prior_decision": old.decision_event_id if old is Dictionary else 0,
		"eating_decision": decision, "selected": selected, "accepted": accepted,
		"world_same": is_same(s._world, live_world), "ledger_same": is_same(s._ledger, live_ledger),
		"digest_same": digest(s) == d0, "next_id_before": next0, "next_id_after": s._ledger.next_id()}
	if accepted:
		var ok: bool = s.advance_time(12)
		row.continued_to_156 = ok
		row.events_at_156 = s.snapshot().ledger.events.size()
		row.intent6_at_156 = s.read_human("villagers", 6).current_intent
	else:
		row.retry_ok = s.advance_time(24)
		row.events_at_156 = s.snapshot().ledger.events.size()
	return row

func _initialize() -> void:
	var base = Island.create()
	assert(base.advance_time(132))
	var snap: Dictionary = base.snapshot()
	var clean := run_case(snap, "clean")
	print("H4 ", JSON.stringify(clean))
	var bad := 0
	for fault in ["prior", "prior_ref", "null", "prior_inplace", "null_inplace"]:
		var row := run_case(snap, fault)
		print("H4 ", JSON.stringify(row))
		if row.accepted: bad += 1
	print("H4_DONE accepted_corruptions=", bad, " clean_accepted=", clean.accepted)
	quit(0)
