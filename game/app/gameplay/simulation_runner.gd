extends RefCounted
## Scheduling only: the callback always receives ONE existing fixed tick.
const SPEEDS: Dictionary = {"Pause": 0.0, "1x": 1.0, "Fast": 4.0}
const MAX_TICKS_PER_FRAME: int = 4
const MAX_PENDING_TICKS: float = 1099511627776.0
var _advance: Callable
var _speed: String = "Pause"
var _pending: float = 0.0
var _base_rate: float = 1.0
var _last_error: String = ""

func _init(advance: Callable, base_rate: float = 1.0) -> void:
	_advance = advance
	if is_finite(base_rate) and base_rate > 0.0: _base_rate = base_rate

func set_speed(value: String) -> bool:
	if not SPEEDS.has(value): return false
	_speed = value
	return true

# Already rate-weighted by the continuous scene. Control events can accrue
# debt but only step() may drain it, once per active frame. Round back to the
# microsecond lattice before summing to avoid missing an exact tick boundary.
func credit_us(amount: int) -> bool:
	var current := roundi(_pending * 1000000.0)
	if amount < 0 or amount > int(MAX_PENDING_TICKS) * 1000000 - current:
		_last_error = "Elapsed time exceeds scheduler range"
		return false
	_pending = (current + amount) / 1000000.0
	return true

func step(elapsed: float) -> int:
	if not is_finite(elapsed) or elapsed < 0.0:
		_last_error = "Invalid elapsed time"
		return 0
	_last_error = ""
	if _speed == "Pause": return 0
	var requested: float = elapsed * _base_rate * SPEEDS[_speed]
	if not is_finite(requested) or not is_finite(_pending + requested) or _pending + requested > MAX_PENDING_TICKS:
		_last_error = "Elapsed time exceeds scheduler range"
		return 0
	_pending += requested
	var done: int = 0
	while _pending >= 1.0 and done < MAX_TICKS_PER_FRAME:
		if not _advance.call(1):
			_last_error = "Simulation advance rejected"
			break
		_pending -= 1.0
		done += 1
	return done

func status() -> Dictionary:
	return {"speed": _speed, "pending_ticks": _pending, "catching_up": _pending >= 1.0, "error": _last_error}
