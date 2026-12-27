extends SceneTree
## Pass A6.1 matched diagnostic. The 156-tick A6 smoke never reaches a threshold
## transaction for an actor already in the latest-cause map (first one is tick 192),
## so this run extends to tick 288 and also times the validator directly at the two
## existing-actor threshold boundaries (192: new key, 276: updated key).
const Starting = preload("res://app/gameplay/starting_island.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const TickValidation = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const REPEATS: int = 400
func _initialize() -> void: call_deferred("run")
func validator_ms(session: RefCounted) -> float:
	var ids: Array = session._world.humans.ordered_villager_ids()
	var world: RefCounted = session._world.fork_maintenance(null, ids)
	var ledger: RefCounted = session._ledger.fork_tick()
	var m := Maintenance.new(); m._latest = ledger.latest_causes()
	assert(world.clock.advance(12)); assert(m.step(world, ledger, ids, session._context_provider))
	assert(TickValidation.valid_threshold_only_maintenance(session._world, world, session._ledger, ledger))
	var accepted: int = 0
	var start: int = Time.get_ticks_usec()
	for i: int in range(REPEATS):
		if TickValidation.valid_threshold_only_maintenance(session._world, world, session._ledger, ledger): accepted += 1
	var elapsed: float = (Time.get_ticks_usec() - start) / 1000.0
	if accepted != REPEATS: return -1.0
	return elapsed / REPEATS
func run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args(); assert(args.size() >= 1)
	var session: RefCounted = Starting.create()
	var tick_ms: Array = []
	var validator: Dictionary = {}
	for tick: int in range(1, 289):
		# Session sits on the preceding cadence tick (180 or 264) before this advance.
		if tick == 181 or tick == 265: validator[str(tick + 11)] = validator_ms(session)
		var start: int = Time.get_ticks_usec(); assert(session.advance_time(1))
		tick_ms.append((Time.get_ticks_usec() - start) / 1000.0)
	var result: Dictionary = {"ticks": 288, "tick_ms": tick_ms, "validator_ms": validator, "validator_repeats": REPEATS,
		"snapshot_digest": Codec.new().encode(session.snapshot()).sha256_text()}
	var file := FileAccess.open(args[0], FileAccess.WRITE); file.store_string(JSON.stringify(result, "\t", true)); file.close()
	print("PASS_A6_1_SMOKE_COMPLETE validator_192=", validator["192"], " validator_276=", validator["276"]); quit()
