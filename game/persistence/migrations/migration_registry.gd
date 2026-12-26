extends RefCounted
const CURRENT_SCHEMA: int = 3
const Schema2 = preload("res://persistence/snapshots/schema2_envelope.gd")
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const OldSchema = preload("res://persistence/snapshots/schema1_envelope.gd")
const Integrity = preload("res://persistence/integrity.gd")

static func migrate(envelope: Dictionary) -> Dictionary:
	var candidate: Dictionary = envelope.duplicate(true)
	if candidate.get("schema_version") == 1:
		if not OldSchema.valid(candidate):
			return {"ok": false, "error": "Invalid frozen schema-1 source"}
		candidate = migrate_1_to_2(candidate)
	if candidate.get("schema_version") == 2:
		if not Schema2.valid(candidate): return {"ok": false, "error": "Invalid frozen schema-2 source"}
		candidate = migrate_2_to_3(candidate)
	if candidate.get("schema_version") != CURRENT_SCHEMA:
		return {"ok": false, "error": "Unsupported schema; no migration registered"}
	return {"ok": true, "candidate": candidate}

static func migrate_1_to_2(source: Dictionary) -> Dictionary:
	var candidate: Dictionary = source.duplicate(true)
	for store: String in ["settlements", "households", "villagers", "memories"]:
		candidate.snapshot.world[store] = []
	candidate.schema_version = 2
	return Integrity.sign_envelope(candidate)

static func migrate_2_to_3(source: Dictionary) -> Dictionary:
	var candidate: Dictionary = source.duplicate(true)
	candidate.snapshot.world.spatial = Spatial.empty()
	candidate.schema_version = 3
	return Integrity.sign_envelope(candidate)
