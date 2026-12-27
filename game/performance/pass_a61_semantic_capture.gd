extends SceneTree
## Pass A6.1 semantic capture: the Pass A6 sample schema extended through a chosen
## tick, plus a type-preserving digest of the in-memory latest-cause map (canonical
## JSON alone cannot tell an integer event ID from an integer-equivalent float).
const Starting = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
func _initialize() -> void: call_deferred("run")
func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()
func typed_digest(value: Variant) -> String:
	var context := HashingContext.new(); context.start(HashingContext.HASH_SHA256)
	context.update(var_to_bytes(value)); return context.finish().hex_encode()
func run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args(); assert(args.size() == 3)
	var last_tick: int = int(args[2])
	var session: RefCounted = Starting.create(); var samples: Array = []
	for tick: int in range(last_tick + 1):
		if tick > 0: assert(session.advance_time(1))
		var snapshot: Dictionary = session.snapshot()
		samples.append({"tick": tick, "snapshot_digest": digest(snapshot), "rng_digest": digest(snapshot.world.rng_streams),
			"events_digest": digest(snapshot.ledger.events), "latest_causes_digest": digest(session._ledger.latest_causes()),
			"latest_causes_typed_digest": typed_digest(session._ledger._latest),
			"event_count": snapshot.ledger.events.size(), "next_event_id": session._ledger.next_id()})
	var payload: Dictionary = {"ticks": last_tick, "samples": samples}
	var result: Dictionary = {"capture_schema": "phase1a42a-pass-a6-1-v1", "capture_source": args[1],
		"implementation_sha256": FileAccess.get_file_as_string("res://performance/pass_a61_semantic_capture.gd").sha256_text(),
		"semantic_sha256": digest(payload), "semantic_payload": payload}
	var file := FileAccess.open(args[0], FileAccess.WRITE); file.store_string(JSON.stringify(result, "\t", true)); file.close()
	print("PASS_A6_1_SEMANTIC_CAPTURE_COMPLETE ticks=", last_tick, " semantic_sha256=", result.semantic_sha256); quit()
