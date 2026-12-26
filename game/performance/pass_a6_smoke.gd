extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args(); assert(args.size() >= 1)
	var session: RefCounted = Starting.create(); session.enable_cadence_diagnostics(32)
	var tick_ms: Array = []
	for _tick: int in range(156):
		var start: int = Time.get_ticks_usec(); assert(session.advance_time(1))
		tick_ms.append((Time.get_ticks_usec() - start) / 1000.0)
	var snapshot: Dictionary = session.snapshot()
	var result: Dictionary = {"ticks": 156, "cadence": 12, "tick_ms": tick_ms,
		"cadence_stages": session.cadence_diagnostics(), "snapshot_digest": Codec.new().encode(snapshot).sha256_text(),
		"rng_digest": Codec.new().encode(snapshot.world.rng_streams).sha256_text(),
		"events_digest": Codec.new().encode(snapshot.ledger.events).sha256_text(),
		"latest_causes_digest": Codec.new().encode(session._ledger.latest_causes()).sha256_text()}
	var file := FileAccess.open(args[0], FileAccess.WRITE); file.store_string(JSON.stringify(result, "\t", true)); file.close()
	print("PASS_A6_SMOKE_COMPLETE cadence_samples=", result.cadence_stages.size()); quit()
