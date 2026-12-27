extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const Validator = preload("res://app/bootstrap/incremental_tick_validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const CALLS := 400

func _initialize() -> void:
	call_deferred("run")

func measure_validator(session: RefCounted) -> int:
	var ids: Array = session._world.humans.ordered_villager_ids()
	var world: RefCounted = session._world.fork_maintenance()
	var ledger: RefCounted = session._ledger.fork_tick()
	var m := Maintenance.new()
	m._latest = ledger.latest_causes()
	assert(world.clock.advance(12))
	assert(m.step(world, ledger, ids, session._context_provider))
	assert(Validator.valid_threshold_only_maintenance(session._world, world, session._ledger, ledger))
	var ok := 0
	var start := Time.get_ticks_usec()
	for i: int in range(CALLS):
		if Validator.valid_threshold_only_maintenance(session._world, world, session._ledger, ledger):
			ok += 1
	var elapsed := Time.get_ticks_usec() - start
	assert(ok == CALLS)
	return elapsed

func run() -> void:
	var session: RefCounted = Starting.create()
	var result := {"tick_us": [], "event_ticks": [], "static_bytes": [OS.get_static_memory_usage()],
		"validator_batch_us": {}, "calls": CALLS, "stages_us": []}
	for tick: int in range(1, 289):
		var initial_id: int = session._ledger.next_id()
		var start := Time.get_ticks_usec()
		var ok: bool = session.advance_time(1)
		result.tick_us.append(Time.get_ticks_usec() - start)
		assert(ok)
		if session._ledger.next_id() != initial_id: result.event_ticks.append(tick)
		if tick in [156, 288]: result.static_bytes.append(OS.get_static_memory_usage())
	var snapshot: Dictionary = session.snapshot()
	result.digest = Codec.new().encode(snapshot).sha256_text()
	# A separate diagnostic trajectory keeps stage timers and validation loops
	# outside every wall-time and memory observation.
	session = Starting.create()
	session.enable_cadence_diagnostics(32)
	for tick: int in range(1, 289):
		if tick in [181, 265]:
			result.validator_batch_us[str(tick + 11)] = measure_validator(session)
		assert(session.advance_time(1))
	assert(snapshot == session.snapshot())
	result.stage_names = ["candidate_copy_restore", "maintenance_iteration", "validation_commit",
		"need_drift_threshold", "tick_validation", "ledger_finish_tick", "candidate_villager_preparation"]
	for row: Dictionary in session.cadence_diagnostics():
		var values := [row.tick]
		for stage: String in result.stage_names: values.append(row.stage_us[stage])
		result.stages_us.append(values)
	print(JSON.stringify(result))
	quit()
