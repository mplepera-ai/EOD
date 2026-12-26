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


func run() -> void:
	for tick in [144, 192]:
		for kind in ["clean", "latest", "tick"]:
			var owner = Starting.create()
			owner.advance_time(tick - 12)
			var before = owner._world
			var prefix = owner._ledger
			var tx = cadence_transaction(owner)
			var e = tx.ledger._tail[0]
			assert(e.tick == tick)
			if kind == "latest":
				tx.ledger._latest[e.actors[0]][e.facts.need_key] = float(e.event_id)
			elif kind == "tick":
				var bad = e.duplicate(true)
				bad.tick = float(e.tick)
				tx.ledger._tail[0] = bad
				tx.ledger._tail_lookup[e.event_id] = bad
			var published = owner._commit_tick(before, tx.world, tx.ledger)
			check(published == (kind == "clean"), str(tick) + " " + kind)
			if kind != "clean":
				check(is_same(owner._world, before) and is_same(owner._ledger, prefix), "atomic rejection " + str(tick) + " " + kind)
	print("Numeric type probe checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
