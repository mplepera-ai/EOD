extends "res://persistence/save_service.gd"
var calls: int = 0
var stale_integrity: bool = false
func _migrate(source: Dictionary) -> Dictionary:
	calls += 1
	var result: Dictionary = super._migrate(source)
	if stale_integrity and result.get("ok", false):
		result.candidate.integrity = source.integrity.duplicate(true)
	return result
