extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
func _initialize() -> void: call_deferred("run")
func digest(value: Variant) -> String: return Codec.new().encode(value).sha256_text()
func checkpoint(session: RefCounted) -> Dictionary:
	var s: Dictionary = session.snapshot()
	assert(Validation.valid_snapshot(s))
	return {"tick": s.world.tick, "snapshot_digest": digest(s), "rng": s.world.rng_streams, "rng_digest": digest(s.world.rng_streams),
		"entity_next": s.world.entity_next, "event_count": s.ledger.events.size(), "edge_count": s.ledger.edges.size(),
		"event_next": s.ledger.event_next, "final_event_id": s.ledger.events[-1].event_id,
		"meaning_digest": digest({"memories": s.world.memories, "villagers": s.world.villagers}), "spatial_digest": digest(s.world.spatial)}
func run() -> void:
	var session: RefCounted = Starting.create()
	var rows: Array = []
	for tick: int in range(601):
		if tick > 0: assert(session.advance_time(1))
		if tick in [0, 1, 10, 50, 100, 300, 600]: rows.append(checkpoint(session))
	var mixed: RefCounted = Starting.create()
	assert(mixed.advance_time(50))
	assert(mixed.register_settlement(771, "mixed.reference") > 0)
	var save_text: String = Codec.new().encode(mixed.snapshot())
	var restored := preload("res://app/bootstrap/world_session.gd").new()
	assert(restored.restore_candidate(Codec.new().decode(save_text)))
	for tick: int in range(50): assert(restored.advance_time(1))
	rows.append({"mixed_registration_save_restore_continuation": checkpoint(restored)})
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	file.store_string(JSON.stringify(rows, "\t", true)); file.close()
	print("REFERENCE_COMPLETE checkpoints=7")
	quit()
