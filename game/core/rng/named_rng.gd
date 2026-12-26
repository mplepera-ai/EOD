extends RefCounted
## Explicit seed derivation, independent streams, engine-pinned PCG implementation.
var _seed: int
var _streams: Dictionary = {}

func _init(seed_value: int = 1) -> void:
	_seed = seed_value

func draw(stream_name: String) -> int:
	assert(not stream_name.is_empty())
	if not _streams.has(stream_name):
		var rng := RandomNumberGenerator.new()
		var digest: String = (str(_seed) + ":" + stream_name).sha256_text()
		rng.seed = digest.substr(0, 15).hex_to_int()
		_streams[stream_name] = rng
	var stream: RandomNumberGenerator = _streams[stream_name]
	return stream.randi()

func snapshot() -> Dictionary:
	var result: Dictionary = {}
	var names: Array = _streams.keys()
	names.sort()
	for key: String in names:
		var rng: RandomNumberGenerator = _streams[key]
		result[key] = {"seed": rng.seed, "state": rng.state}
	return result

func restore(states: Dictionary) -> void:
	_streams.clear()
	var names: Array = states.keys()
	names.sort()
	for key: String in names:
		var rng := RandomNumberGenerator.new()
		rng.seed = states[key].seed
		rng.state = states[key].state
		_streams[key] = rng
