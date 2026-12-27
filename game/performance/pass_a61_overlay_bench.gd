extends SceneTree
## Isolated cost of _valid_latest_overlay() at the tick-276 transaction (40 actors,
## each with an existing key updated and one carried key).
const Starting = preload("res://app/gameplay/starting_island.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var s: RefCounted = Starting.create()
	for i: int in range(264): assert(s.advance_time(1))
	var ids: Array = s._world.humans.ordered_villager_ids()
	var world: RefCounted = s._world.fork_maintenance(null, ids)
	var ledger: RefCounted = s._ledger.fork_tick()
	var m := Maintenance.new(); m._latest = ledger.latest_causes()
	assert(world.clock.advance(12)); assert(m.step(world, ledger, ids, s._context_provider))
	var updates: Dictionary = {}
	for e: Dictionary in ledger._tail:
		if not updates.has(e.actors[0]): updates[e.actors[0]] = {}
		updates[e.actors[0]][e.facts.need_key] = e.event_id
	assert(TickValidation._valid_latest_overlay(s._ledger._latest, ledger._latest, updates))
	var n: int = 20000; var ok: int = 0
	var start: int = Time.get_ticks_usec()
	for i: int in range(n):
		if TickValidation._valid_latest_overlay(s._ledger._latest, ledger._latest, updates): ok += 1
	var us: float = float(Time.get_ticks_usec() - start) / n
	print("OVERLAY_BENCH us_per_call=", us, " ok=", ok == n); quit()
