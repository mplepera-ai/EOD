extends RefCounted
## Positive signed 64-bit IDs. MAX is reserved as the exhausted counter sentinel.
const LIMIT: int = 9223372036854775807
var _next: int = 1

func _init(next_value: int = 1) -> void:
	assert(next_value > 0)
	_next = next_value

func allocate() -> int:
	if _next >= LIMIT:
		return 0
	var value: int = _next
	_next += 1
	return value

func next_value() -> int:
	return _next
