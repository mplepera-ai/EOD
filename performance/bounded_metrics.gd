extends RefCounted
## Fixed storage. Raw samples retained for exact percentile recomputation.
var _values: PackedFloat64Array = PackedFloat64Array()
var _count: int = 0
var dropped: int = 0
func _init(capacity: int = 640) -> void:
	_values.resize(clampi(capacity, 1, 120000))
func record(value: float) -> void:
	if not is_finite(value) or value < 0.0: return
	if _count >= _values.size():
		dropped += 1
		return
	_values[_count] = value
	_count += 1
func values() -> PackedFloat64Array:
	return _values.slice(0, _count)
func capacity() -> int: return _values.size()
func summary() -> Dictionary:
	if _count == 0: return {"count": 0, "dropped": dropped, "mean": null, "median": null, "p95": null, "p99": null, "max": null}
	var sorted: PackedFloat64Array = values()
	sorted.sort()
	var total: float = 0.0
	for value: float in sorted: total += value
	return {"count": _count, "dropped": dropped, "mean": total / _count, "median": sorted[int(ceil(_count * 0.5)) - 1],
		"p95": sorted[int(ceil(_count * 0.95)) - 1], "p99": sorted[int(ceil(_count * 0.99)) - 1], "max": sorted[-1]}
