extends RefCounted
const Schema = preload("res://domain/spatial/spatial_schema.gd")
var _state: Dictionary = Schema.empty()

func snapshot() -> Dictionary:
	return _state.duplicate(true)

func restore_validated(data: Dictionary) -> void:
	_state = data.duplicate(true)

func read(store: String, id: int = 0) -> Dictionary:
	if store == "island": return {} if _state.island == null else _state.island.duplicate(true)
	if not store in ["sites", "presences", "objects"]: return {}
	var id_key: String = "site_id" if store == "sites" else "entity_id"
	for record: Dictionary in _state[store]:
		if record[id_key] == id: return record.duplicate(true)
	return {}
