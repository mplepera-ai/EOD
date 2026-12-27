extends "res://tests/phase1a42a_passa61.gd"
## Independent candidates use the same fork, context and step operations as advance_time.
const Session = preload("res://app/bootstrap/world_session.gd")
const FOOD := {"food_available": true, "rest_available": false, "safety_destination_available": false,
	"social_partner_id": 0, "care_available": false}

func stage(s: RefCounted, n: int) -> Dictionary:
	var ids: Array = s._world.humans.ordered_villager_ids()
	var world: RefCounted = s._world.fork_maintenance(null, ids)
	var ledger: RefCounted = s._ledger.fork_tick()
	var m := Maintenance.new()
	m._latest = ledger.latest_causes()
	for i in range(n):
		assert(world.clock.advance(12))
		assert(m.step(world, ledger, ids, s._context_provider))
	return {"world": world, "ledger": ledger}

func valid(s: RefCounted, tx: Dictionary) -> bool:
	if tx.ledger._tail.is_empty():
		return TickValidation.valid_no_event_maintenance(s._world, tx.world, s._ledger, tx.ledger)
	if TickValidation.is_threshold_only_maintenance(s._world, tx.world, s._ledger, tx.ledger):
		return TickValidation.valid_threshold_only_maintenance(s._world, tx.world, s._ledger, tx.ledger)
	return TickValidation.valid(s._world.validation_view(), tx.world.validation_view(), s._ledger, tx.ledger)

func frozen(value: Variant) -> bool:
	if value is Dictionary or value is Array:
		if not value.is_read_only(): return false
		for child: Variant in (value.values() if value is Dictionary else value):
			if not frozen(child): return false
	return true

func check_fork(s: RefCounted, label: String) -> void:
	var before := typed_fingerprint(s._ledger._latest)
	var index := typed_fingerprint(s._ledger._index)
	var fork: RefCounted = s._ledger.fork_tick()
	check(frozen(s._ledger._latest) and frozen(s._ledger._index), label + " publication frozen")
	check(fork.record_threshold_crossing(s._world.clock.tick()+12, 6, "hunger_bps", 2400, 2620, "low", "moderate") > 0, label + " fork")
	check(before == typed_fingerprint(s._ledger._latest) and index == typed_fingerprint(s._ledger._index), label + " fork isolated")

func tamper(ledger: RefCounted, prefix: RefCounted, attack: String, key: String) -> void:
	var latest: Dictionary = ledger._latest
	var id: int = latest.get(6, {}).get(key, 0)
	match attack:
		"freeze":
			latest.make_read_only()
			check(not latest[6].is_read_only(), "shallow freeze")
		"float": latest[6][key] = float(id)
		"wrong": latest[6][key] = id-1
		"zero": latest[6][key] = 0
		"negative": latest[6][key] = -1
		"stale": latest[6][key] = prefix._latest[6][key]
		"future": latest[6][key] = ledger.next_id()
		"other actor": latest[6][key] = latest[7][key]
		"other need": latest[6][key] = latest[6].energy_bps
		"decision": latest[6][key] = ledger._tail[1].event_id
		"string": latest[6][key] = str(id)
		"true": latest[6][key] = true
		"false": latest[6][key] = false
		"null": latest[6][key] = null
		"dict": latest[6][key] = {}
		"array": latest[6][key] = []
		"new actor": latest[999] = {key: id}
		"delete actor": latest.erase(6)
		"float actor":
			latest[6.0] = latest[6]
			latest.erase(6)
		"bad actor": latest[6] = []
		"new key": latest[6].invalid = id
		"name key":
			latest[6].erase(key)
			latest[6][StringName(key)] = id
		"delete key": latest[6].erase(key)
		"delete carried": latest[6].erase("hunger_bps")
		"float carried": latest[6].hunger_bps = float(latest[6].hunger_bps)
		"detached untouched":
			check(is_same(latest[7], prefix._latest[7]), "untouched actor starts shared")
			latest[7] = latest[7].duplicate()
		"shared actor": latest[6] = prefix._latest[6]
		"shared root": ledger._latest = prefix._latest
		"detached root": ledger._latest = latest.duplicate(true)
		"extra lookup": ledger._tail_lookup[1] = ledger._tail[0]
		"detached index": ledger._index = prefix._index.duplicate()
		"wrong last": ledger._last_tick -= 1
		"false actor", "false targets", "false parents", "false order", "bad event id":
			# Fully frozen forgeries exercise the shape proof independently of ownership.
			var forged: Dictionary = ledger._tail[0].duplicate(true)
			match attack:
				"false actor": forged.actors = [7]
				"false targets": forged.targets = [7]
				"false parents": forged.parent_event_ids = [1]
				"false order": forged.tick -= 1
				"bad event id": forged.event_id = float(id)
			ledger._freeze(forged)
			ledger._tail[0] = forged
			ledger._tail_lookup[id] = forged
		"mutable facts", "mutable delta", "mutable actors", "mutable parents", "mutable decision", "false crossing", "lost cause":
			var at := 1 if attack in ["mutable decision", "lost cause"] else 0
			var event: Dictionary = ledger._tail[at].duplicate()
			match attack:
				"mutable facts", "mutable decision": event.facts = event.facts.duplicate()
				"mutable delta": event.state_deltas = event.state_deltas.duplicate(true)
				"mutable actors": event.actors = event.actors.duplicate()
				"mutable parents": event.parent_event_ids = event.parent_event_ids.duplicate()
				"false crossing":
					event.facts = event.facts.duplicate()
					event.facts.old_value -= 1
					event.facts.make_read_only()
				"lost cause":
					event.parent_event_ids = []
					event.parent_event_ids.make_read_only()
			event.make_read_only()
			ledger._tail[at] = event
			ledger._tail_lookup[event.event_id] = event
		_: assert(false, attack)

func scenario(start: int, n: int, mixed: bool, attacks: Array, key: String = "hunger_bps") -> void:
	var control := session_at(start)
	if "detached untouched" in attacks:
		var other: Dictionary = control.read_human("villagers", 7)
		other.needs.energy_bps = 0
		assert(control.set_human_state(7, other.needs, other.health))
	if mixed: assert(control.set_action_context(6, FOOD))
	control.draw_random("a62")
	var initial: Dictionary = control.snapshot()
	var clean := stage(control, n)
	var label := str(start) + "->" + str(start+12*n) + (" mixed" if mixed else " default")
	var kinds := {}
	for event: Dictionary in clean.ledger._tail: kinds[event.event_type] = true
	print(label, " staged=", clean.ledger._tail.size(), " types=", kinds, " actor6=", clean.ledger._latest.get(6))
	if mixed:
		check(kinds.size() == 2 and not TickValidation.is_threshold_only_maintenance(control._world, clean.world, control._ledger, clean.ledger), label + " generic")
		if start == 132 and n == 1:
			check(clean.ledger._tail.size() == 41 and clean.ledger._latest[6].hunger_bps == 86 and clean.ledger._tail[1].event_type == "human.decision", "review fixture")
	check(valid(control, clean) and clean.world.clock.tick() == start+12*n, label + " clean validation")
	check(control.advance_time(n*12), label + " production control")
	check_fork(control, label)
	var expected := typed_fingerprint(control._ledger._latest)
	check(control.advance_time(12), label + " continued control")
	var final := digest(control.snapshot())
	for attack: String in attacks:
		var name := label + " " + attack
		var s := Session.new()
		# Reconstruct only the previously validated fixture, never the corrupt candidate.
		s._world.restore_validated(initial.world)
		s._ledger.restore_validated(initial.ledger)
		if mixed: s._context_provider.supply(6, FOOD)
		var world: RefCounted = s._world
		var prefix: RefCounted = s._ledger
		var index: Dictionary = prefix._index
		var latest: Dictionary = prefix._latest
		var fingerprint := typed_fingerprint(latest)
		var index_bytes := typed_fingerprint(index)
		var snap := digest(s.snapshot())
		var tx := stage(s, n)
		if attack == "mutable intent":
			var actor: Dictionary = tx.world.humans._maintenance_villager(6)
			actor.current_intent = actor.current_intent.duplicate()
		else:
			tamper(tx.ledger, prefix, attack, key)
		var accepted := valid(s, tx)
		var committed: bool = s._commit_tick(world, tx.world, tx.ledger)
		check(not accepted, name + " validation")
		check(not committed, name + " publication")
		if committed:
			if attack in ["freeze", "float"]:
				var prior: Variant = s._ledger._latest[6][key]
				var fork: RefCounted = s._ledger.fork_tick()
				fork.record_threshold_crossing(start+12*n+12, 6, key, 2400, 2620, "low", "moderate")
				print(name, " published=", prior, " type=", type_string(typeof(prior)), " child_frozen=", s._ledger._latest[6].is_read_only(), " after uncommitted fork=", s._ledger._latest[6][key])
			continue
		check(is_same(s._world, world) and is_same(s._ledger, prefix), name + " authority")
		check(snap == digest(s.snapshot()), name + " snapshot")
		check(is_same(latest, prefix._latest) and fingerprint == typed_fingerprint(latest), name + " latest")
		check(is_same(index, prefix._index) and index_bytes == typed_fingerprint(index), name + " index")
		check(prefix.next_id() == initial.ledger.event_next and world.entity_allocator.next_value() == initial.world.entity_next, name + " allocators")
		check(var_to_bytes(world.rng.snapshot()) == var_to_bytes(initial.world.rng_streams), name + " RNG")
		check(frozen(index) and frozen(latest), name + " prefix")
		var retry := stage(s, n)
		var alias: Dictionary = retry.ledger._latest
		var events: Array = retry.ledger._tail.duplicate()
		check(valid(s, retry) and s._commit_tick(world, retry.world, retry.ledger), name + " retry")
		check(frozen(alias) and events.all(frozen) and expected == typed_fingerprint(s._ledger._latest), name + " retained aliases")
		check_fork(s, name)
		check(s.advance_time(12) and final == digest(s.snapshot()) and typed_fingerprint(control._ledger._latest) == typed_fingerprint(s._ledger._latest), name + " continuation")
		rejected_cases += 1

func run() -> void:
	scenario(132, 1, true, ["freeze", "float", "wrong", "zero", "negative", "future", "other actor", "decision",
		"string", "true", "false", "null", "dict", "array", "new actor", "delete actor", "float actor",
		"bad actor", "new key", "name key", "delete key", "shared root", "extra lookup", "detached index",
		"wrong last", "mutable facts", "mutable actors", "mutable delta", "mutable parents", "mutable decision",
		"false crossing", "lost cause", "mutable intent", "false actor", "false targets",
		"false parents", "false order", "bad event id"])
	scenario(180, 1, true, ["freeze", "float", "delete carried", "float carried", "shared actor", "delete key", "name key"], "energy_bps")
	scenario(180, 1, true, ["detached untouched"], "energy_bps")
	scenario(264, 1, true, ["float", "stale", "delete key", "other need", "shared actor"])
	scenario(132, 12, true, ["freeze", "float", "wrong", "delete key"])
	scenario(0, 1, false, ["detached root", "extra lookup"])
	scenario(144, 1, false, ["detached root"])
	scenario(132, 1, false, ["mutable actors", "mutable delta", "name key"])
	print("PASS_A62 checks=", checks, " failures=", failures, " rejected=", rejected_cases)
	quit(1 if failures else 0)
