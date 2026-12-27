extends "res://app/bootstrap/world_session.gd"
## Test-only construction-order seam; never a production mutation API.
func scramble_runtime() -> void:
	var ids: Array = _world._identities.keys()
	ids.sort()
	ids.reverse()
	_world._identities.clear()
	for id: int in ids:
		_world._identities[id] = true
	for store: String in _world.humans._stores:
		var before: Dictionary = _world.humans._stores[store].duplicate(true)
		var keys: Array = before.keys()
		keys.sort()
		keys.reverse()
		_world.humans._stores[store].clear()
		for id: int in keys:
			_world.humans._stores[store][id] = before[id]

func runtime_ids(store: String) -> Array:
	return _world.humans._stores[store].keys()
