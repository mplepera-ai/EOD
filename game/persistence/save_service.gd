extends RefCounted
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Migrations = preload("res://persistence/migrations/migration_registry.gd")
const Integrity = preload("res://persistence/integrity.gd")
const ENGINE_VERSION: String = "4.7.2"
const Storage = preload("res://persistence/codecs/continuous_storage.gd")
const WARNING_BYTES := 2000000
const CONTINUOUS_BYTES := 5000000
const MAX_BYTES: int = 10000000
var _root: String
var _codec: RefCounted = Codec.new()

func _init(profile: String = "test") -> void:
	assert(profile in ["test", "development", "player"])
	_root = "user://profiles/" + profile

func slot_path(slot: String) -> String:
	if slot.is_empty() or slot.length() > 64:
		return ""
	for character: String in slot:
		if not character in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-":
			return ""
	return _root.path_join(slot + ".json")

func make_envelope(snapshot: Dictionary, created: String = "") -> Dictionary:
	var now: String = Time.get_datetime_string_from_system(true) + "Z"
	var body: Dictionary = {"format": "EOD_WORLD_SAVE", "schema_version": Migrations.CURRENT_SCHEMA,
		"game_build": "0.0.1-dev", "engine_version": ENGINE_VERSION,
		"world_id": snapshot.world.world_id, "created_utc": now if created.is_empty() else created,
		"saved_utc": now, "sim_tick": snapshot.world.tick, "content_manifest_version": 1,
		"rng_streams": snapshot.world.rng_streams.duplicate(true), "snapshot": snapshot.duplicate(true),
		"event_retention": {"mode": "full", "compaction": false}}
	return Integrity.sign_envelope(body)

func validate(source: Variant) -> Dictionary:
	# Source shapes may differ from the current schema. Verify before transforming.
	if not source is Dictionary or source.get("format") != "EOD_WORLD_SAVE" or not source.get("schema_version") is int:
		return _failure("Invalid source format/schema")
	# Keep an operation-local copy. A migration can change even nested fields.
	source = source.duplicate(true)
	if not _valid_integrity(source):
		return _failure("Invalid source integrity or checksum mismatch")
	var migration: Dictionary = _migrate(source.duplicate(true))
	if not migration.get("ok") is bool or not migration.get("ok", false) or not migration.has("candidate"):
		return _failure("Migration failed or returned no candidate")
	var candidate: Variant = migration.candidate
	var metadata := _metadata(candidate)
	if not metadata.ok: return metadata
	if not Same.same_data(candidate,source) and not _valid_integrity(candidate):
		return _failure("Invalid candidate integrity or checksum mismatch")
	if not _verify_snapshot(candidate.snapshot):
		return _failure("Invalid authoritative state")
	if not _matches(candidate,candidate.snapshot):
		return _failure("Envelope/snapshot mismatch")
	return {"ok": true, "snapshot": candidate.snapshot.duplicate(true), "envelope": candidate.duplicate(true)}

func _matches(candidate: Dictionary, snapshot: Dictionary) -> bool:
	return candidate.world_id == snapshot.world.world_id and candidate.sim_tick == snapshot.world.tick and candidate.rng_streams == snapshot.world.rng_streams

func _metadata(candidate: Variant) -> Dictionary:
	if not Validation.exact(candidate, ["format", "schema_version", "game_build", "engine_version", "world_id", "created_utc", "saved_utc", "sim_tick", "content_manifest_version", "rng_streams", "snapshot", "event_retention", "integrity"]):
		return _failure("Invalid candidate envelope fields")
	if candidate.format != "EOD_WORLD_SAVE" or not candidate.schema_version is int or candidate.schema_version != Migrations.CURRENT_SCHEMA:
		return _failure("Invalid candidate format/schema")
	# Build labels are descriptive; engine compatibility stays strict pending an
	# engine-upgrade ADR and its required regression verification.
	if not candidate.game_build is String:
		return _failure("Invalid build metadata")
	if candidate.engine_version != ENGINE_VERSION or not candidate.content_manifest_version is int or candidate.content_manifest_version != 1:
		return _failure("Unsupported engine/content version")
	if not candidate.created_utc is String or not candidate.saved_utc is String or candidate.created_utc.is_empty() or candidate.saved_utc.is_empty():
		return _failure("Invalid timestamps")
	if candidate.event_retention != {"mode": "full", "compaction": false}:
		return _failure("Unsupported retention")
	return {"ok":true}

func _verify_snapshot(snapshot: Variant) -> bool:
	return Validation.valid_snapshot(snapshot)

func _valid_integrity(envelope: Dictionary) -> bool:
	return Integrity.verify(envelope)

func _migrate(verified_source: Dictionary) -> Dictionary:
	# Overridable transform seam; production registry owns actual schema steps.
	return Migrations.migrate(verified_source)

func _read_bytes(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return _failure("Save not found: " + path)
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return _failure("Cannot open save")
	var length := file.get_length()
	if length<=0 or length > MAX_BYTES:
		file.close()
		return _failure("Save exceeds hard size limit")
	var bytes := file.get_buffer(length)
	file.close()
	if bytes.size()!=length: return _failure("Incomplete save")
	return {"ok":true,"bytes":bytes}

func _decode_bytes(bytes: PackedByteArray) -> Dictionary:
	var length := bytes.size()
	# Only a JSON object (possibly with BOM and whitespace) is legacy.
	# Once classified, a failed container never falls back to text.
	var start := 3 if bytes.slice(0,3)==PackedByteArray([239,187,191]) else 0
	while start<length and bytes[start] in [9,10,13,32]: start+=1
	var compressed := start==length or bytes[start]!=123
	var raw := Storage.unpack(bytes) if compressed else bytes
	if raw.is_empty(): return _failure("Invalid or unsupported save container")
	var content := raw.get_string_from_utf8()
	if compressed and content.to_utf8_buffer()!=raw: return _failure("Invalid save text")
	var envelope: Variant = _codec.decode(content)
	if not _codec.error.is_empty():
		return _failure(_codec.error)
	return {"ok":true,"envelope":envelope,"raw_bytes":raw.size(),"compressed":compressed}

func _read(path: String) -> Dictionary:
	var file := _read_bytes(path)
	if not file.ok: return file
	var decoded := _decode_bytes(file.bytes)
	if not decoded.ok: return decoded
	var result := validate(decoded.envelope)
	if result.ok:
		result.bytes = file.bytes.size()
		result.raw_bytes = decoded.raw_bytes
		result.compressed = decoded.compressed
		result.warning = result.bytes>=WARNING_BYTES
		result.file_digest = Storage.digest(file.bytes)
		result.stored = file.bytes
	return result

# A transaction compares the actual temporary bytes to its private originals.
# No digest cache or path-based shortcut survives this call.
func _readback(path: String, expected: PackedByteArray) -> bool:
	var file := _read_bytes(path)
	return file.ok and file.bytes == expected

# Generic slots accept any verified world. A specialized caller may further
# restrict both generation selection and which primary may replace a backup.
func _accepts_slot(_slot: String, _snapshot: Dictionary) -> bool:
	return true

func _read_generation(path: String, slot: String) -> Dictionary:
	var result := _read(path)
	if result.ok and not _accepts_slot(slot, result.snapshot):
		return _failure("Checkpoint scenario does not match slot")
	return result

func load_slot(slot: String, allow_backup: bool = true) -> Dictionary:
	var path: String = slot_path(slot)
	if path.is_empty():
		return _failure("Invalid slot")
	var primary: Dictionary = _read_generation(path, slot)
	if primary.ok:
		primary.erase("stored")
		primary.source = path
		primary.recovered = false
		return primary
	if allow_backup:
		var backup: Dictionary = _read_generation(path + ".bak", slot)
		if backup.ok:
			backup.erase("stored")
			backup.source = path + ".bak"
			backup.recovered = true
			backup.primary_error = primary.error
			return backup
	return primary

func save_snapshot(slot: String, snapshot: Dictionary) -> Dictionary:
	var path: String = slot_path(slot)
	# Never hold the caller's mutable revision across an I/O callback.
	snapshot = snapshot.duplicate(true)
	if path.is_empty() or not _accepts_slot(slot, snapshot) or not Validation.valid_snapshot(snapshot):
		return _failure("Invalid slot or snapshot")
	var absolute_root: String = ProjectSettings.globalize_path(_root)
	if DirAccess.make_dir_recursive_absolute(absolute_root) != OK:
		return _failure("Cannot create profile directory")
	var previous: Dictionary = _read_generation(path, slot)
	var created: String = ""
	if previous.ok:
		created = previous.envelope.created_utc
	var envelope: Dictionary = make_envelope(snapshot.duplicate(true), created)
	var text: String = _codec.encode(envelope)
	var raw := text.to_utf8_buffer()
	var continuous: bool = snapshot.world.get("spell",{}).get("profile") in ["drought","focus","village"]
	var bytes := Storage.pack(raw) if continuous else raw
	if continuous and raw.size()>Storage.MAX_DECODED:
		return _failure("History exceeds the 16 MiB decoded safety limit. No new checkpoint saved.")
	if bytes.is_empty(): return _failure("Could not encode checkpoint")
	if continuous and bytes.size()>=CONTINUOUS_BYTES: return _failure("Save reaches 5 MB hard limit")
	if bytes.size() > MAX_BYTES:
		return _failure("Save exceeds hard size limit")
	var candidate: String = path + ".tmp"
	var written := _write_buffer(candidate,bytes) if continuous else _write_candidate(candidate,text)
	if not written:
		return _failure("Candidate write interrupted/failed")
	if continuous:
		# Replay above proves the detached snapshot. Bind that proof to this
		# one current-schema encoding only. Check the entire decoded signed
		# envelope, not just its hash, before publishing the candidate.
		if not _verified_copy(candidate,bytes,envelope,snapshot):
			return _failure("Candidate validation failed")
	else:
		var validated: Dictionary = _read(candidate)
		if not validated.ok or validated.stored!=bytes:
			return _failure("Candidate validation failed")
	# Prepare and validate backup without touching the last valid primary.
	if previous.ok:
		var backup_temp: String = path + ".bak.tmp"
		if DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(backup_temp)) != OK:
			return _failure("Backup copy failed")
		# The prior primary underwent full external validation above. Require
		# byte-for-byte identity, even when it was a legacy plain save.
		if not _readback(backup_temp,previous.stored):
			return _failure("Backup validation failed")
		if not _replace(backup_temp, path + ".bak"):
			return _failure("Backup replacement failed")
	# Same-directory atomic OS rename; never delete the destination first.
	if not _replace(candidate, path):
		return _failure("Primary replacement failed")
	return {"ok":true,"path":path,"bytes":bytes.size(),"raw_bytes":raw.size(),
		"compressed":continuous,"warning":bytes.size()>=WARNING_BYTES}

func _verified_copy(path: String, bytes: PackedByteArray, envelope: Dictionary, original: Dictionary) -> bool:
	var temp := _read_bytes(path)
	if not temp.ok or temp.bytes != bytes: return false
	var decoded := _decode_bytes(temp.bytes)
	if not decoded.ok or not decoded.compressed or not _metadata(decoded.envelope).ok: return false
	var copy: Dictionary = decoded.envelope
	return _valid_integrity(copy) and _matches(copy,original) and Same.same_data(copy,envelope) and Same.same_data(copy.snapshot,original)

func _write_candidate(path: String, content: String) -> bool:
	return _write_buffer(path,content.to_utf8_buffer())

func _write_buffer(path: String, bytes: PackedByteArray) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	var written := file.store_buffer(bytes)
	file.flush()
	var status: Error = file.get_error()
	file.close()
	return written and status == OK

func _replace(source: String, destination: String) -> bool:
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(source), ProjectSettings.globalize_path(destination)) == OK

func _failure(message: String) -> Dictionary:
	return {"ok": false, "error": message}

func save_autosave(generation: int, snapshot: Dictionary) -> Dictionary:
	if generation < 0:
		return _failure("Invalid autosave generation")
	return save_snapshot("autosave_" + str(generation % 3), snapshot)

func load_autosave(generation: int) -> Dictionary:
	if generation < 0:
		return _failure("Invalid autosave generation")
	# Caller supplies its checkpoint generation; there is no hidden simulation state.
	var failed: Array = []
	for offset: int in range(3):
		var index: int = (generation % 3 - offset + 3) % 3
		var result: Dictionary = load_slot("autosave_" + str(index), false)
		if result.ok:
			result.recovered = offset > 0
			result.failed_sources = failed
			return result
		failed.append(result.error)
	return {"ok": false, "error": "No valid autosave in three-slot rotation", "failed_sources": failed}
