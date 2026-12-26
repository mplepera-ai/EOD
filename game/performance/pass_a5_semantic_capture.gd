extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
func _initialize() -> void: call_deferred("run")
func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()
func run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args(); assert(args.size() == 2)
	var session: RefCounted = Starting.create(); var samples: Array = []
	for tick: int in range(157):
		if tick > 0: assert(session.advance_time(1))
		var snapshot: Dictionary = session.snapshot()
		samples.append({"tick": tick, "snapshot_digest": digest(snapshot), "rng_digest": digest(snapshot.world.rng_streams),
			"events_digest": digest(snapshot.ledger.events), "latest_causes_digest": digest(session._ledger.latest_causes())})
	var payload: Dictionary = {"ticks": 156, "samples": samples}
	var result: Dictionary = {"capture_schema": "phase1a42a-pass-a5-v1", "capture_source": args[1],
		"implementation_sha256": FileAccess.get_file_as_string("res://performance/pass_a5_semantic_capture.gd").sha256_text(),
		"semantic_sha256": digest(payload), "semantic_payload": payload}
	var file := FileAccess.open(args[0], FileAccess.WRITE); file.store_string(JSON.stringify(result, "\t", true)); file.close()
	print("PASS_A5_SEMANTIC_CAPTURE_COMPLETE semantic_sha256=", result.semantic_sha256); quit()
