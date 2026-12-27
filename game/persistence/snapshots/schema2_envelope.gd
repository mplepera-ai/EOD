extends RefCounted
## Frozen Code Baseline 0.2 envelope/snapshot rules; independent of current schema.
const Legacy = preload("res://persistence/snapshots/schema2_snapshot.gd")
const Integrity = preload("res://persistence/integrity.gd")

static func valid(source: Dictionary) -> bool:
	if not Legacy.exact(source, ["format", "schema_version", "game_build", "engine_version", "world_id", "created_utc", "saved_utc", "sim_tick", "content_manifest_version", "rng_streams", "snapshot", "event_retention", "integrity"]):
		return false
	if source.format != "EOD_WORLD_SAVE" or not source.schema_version is int or source.schema_version != 2:
		return false
	if not source.game_build is String or source.engine_version != "4.7.2" or not source.content_manifest_version is int or source.content_manifest_version != 1:
		return false
	if not source.created_utc is String or not source.saved_utc is String or source.created_utc.is_empty() or source.saved_utc.is_empty():
		return false
	if source.event_retention != {"mode": "full", "compaction": false} or not Integrity.verify(source):
		return false
	if not Legacy.valid_snapshot(source.snapshot):
		return false
	return source.world_id == source.snapshot.world.world_id and source.sim_tick == source.snapshot.world.tick and source.rng_streams == source.snapshot.world.rng_streams
