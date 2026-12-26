extends RefCounted
const MINUTES_PER_TICK: int = 5
const TICKS_PER_DAY: int = 288
const DAYS_PER_YEAR: int = 360
const LIMIT: int = 9223372036854775807
var _tick: int = 0

func _init(tick: int = 0) -> void:
	assert(tick >= 0)
	_tick = tick

func advance(ticks: int) -> bool:
	if ticks < 0 or ticks > LIMIT - _tick:
		return false
	_tick += ticks
	return true

func tick() -> int:
	return _tick
