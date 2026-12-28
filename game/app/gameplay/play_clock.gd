extends RefCounted
## The scene supplies a monotonic microsecond clock. Settle the previous
## interval before changing speed or either independent foreground gate.
var _now: Callable
var _last: int
var focused := true
var suspended := false
var active_us := 0
var paused_us := 0
var inactive_us := 0
var requested_us := 0
var reversals := 0
var _unadmitted := 0

func _init(source: Callable) -> void:
	_now = source
	_last = _now.call()

func foreground() -> bool:
	return focused and not suspended

func sample(runner: RefCounted) -> bool:
	var now: int = _now.call()
	if now < _last:
		# Do not credit an interval twice after a backwards source jump.
		reversals += 1
		now = _last
	var elapsed := now - _last
	_last = now
	var rate := int(runner.SPEEDS[runner.status().speed])
	if not foreground():
		inactive_us += elapsed
	elif rate == 0:
		paused_us += elapsed
	else:
		active_us += elapsed
		requested_us += elapsed * rate
		_unadmitted += elapsed * rate
	if not runner.credit_us(_unadmitted): return false
	_unadmitted = 0
	return true

func focus(runner: RefCounted, value: bool) -> void:
	sample(runner)
	focused = value

func suspend(runner: RefCounted, value: bool) -> void:
	sample(runner)
	suspended = value
