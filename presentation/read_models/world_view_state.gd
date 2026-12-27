extends RefCounted
## Completed presentation-only data; all public reads are detached copies.
var _data: Dictionary

func _init(data: Dictionary) -> void:
	_data = data.duplicate(true)

func snapshot() -> Dictionary:
	return _data.duplicate(true)

func entities() -> Array:
	return _data.entities.duplicate(true)

func sites() -> Array:
	return _data.sites.duplicate(true)

func material_digest() -> String:
	return JSON.stringify(_data, "", true).sha256_text()
