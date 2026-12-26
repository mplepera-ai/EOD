extends "res://persistence/save_service.gd"
## Test-only I/O seam; all validation/backup/replacement logic remains production.
var fault: String = ""

func _write_candidate(path: String, content: String) -> bool:
	if fault == "interrupted":
		super._write_candidate(path, content.substr(0, 23))
		return false
	if fault == "invalid":
		return super._write_candidate(path, "{invalid")
	return super._write_candidate(path, content)

func _replace(source: String, destination: String) -> bool:
	if fault == "replace" and not destination.ends_with(".bak"):
		return false
	if fault == "backup" and destination.ends_with(".bak"):
		return false
	return super._replace(source, destination)
