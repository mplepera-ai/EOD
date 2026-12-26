extends "res://persistence/save_service.gd"
## Synthetic prior shape exists only in this fixture, never in the registry.
var calls: int = 0
var received: Dictionary = {}
var result_override: Dictionary = {}

func _migrate(verified_source: Dictionary) -> Dictionary:
	calls += 1
	received = verified_source.duplicate(true)
	if not result_override.is_empty():
		return result_override.duplicate(true)
	if verified_source.schema_version == 3:
		return super._migrate(verified_source)
	var candidate: Dictionary = make_envelope(verified_source.synthetic_payload)
	# Mutation proves that even nested source data is isolated from the caller.
	verified_source.synthetic_payload.world.tick = -99
	return {"ok": true, "candidate": candidate}
