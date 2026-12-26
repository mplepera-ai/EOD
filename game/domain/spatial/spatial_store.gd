extends RefCounted
const Schema = preload("res://domain/spatial/spatial_schema.gd")
var _state: Dictionary = Schema.empty()

static func _freeze(value: Variant) -> void:
	if value is Dictionary:
		if value.is_read_only(): return
		for child: Variant in value.values(): _freeze(child)
		value.make_read_only()
	elif value is Array:
		if value.is_read_only(): return
		for child: Variant in value: _freeze(child)
		value.make_read_only()

func fork_maintenance() -> RefCounted:
	_freeze(_state)
	var fork: RefCounted = get_script().new()
	fork._state = _state
	return fork

func snapshot() -> Dictionary:
	return _state.duplicate(true)

func validation_view() -> Dictionary:
	# Internal incremental validation is read-only and consumes this immediately.
	return _state

func restore_validated(data: Dictionary) -> void:
	_state = data.duplicate(true)

func restore_detached(data: Dictionary) -> void:
	# Internal transaction only: caller owns a deep-detached snapshot.
	_state = data

func read(store: String, id: int = 0) -> Dictionary:
	if store == "island": return {} if _state.island == null else _state.island.duplicate(true)
	if not store in ["sites", "presences", "objects"]: return {}
	var id_key: String = "site_id" if store == "sites" else "entity_id"
	for record: Dictionary in _state[store]:
		if record[id_key] == id: return record.duplicate(true)
	return {}
