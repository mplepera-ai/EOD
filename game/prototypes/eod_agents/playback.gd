extends RefCounted
## A one-interval lookahead lets the view follow all turns within a tick.
## Frame time buys fixed ticks, never distance.
const Journeys = preload("journeys.gd")
var source: RefCounted
var current: Dictionary
var upcoming: Dictionary
var time_us := 0
var rate := 1
var on_tick: Callable

func _init(rain: bool, observer := Callable()) -> void:
	source = Journeys.new(rain)
	on_tick = observer
	current = source.advance()
	if on_tick.is_valid():
		on_tick.call(current)
	upcoming = source.advance()

func spend(elapsed_us: int) -> void:
	time_us += elapsed_us * rate
	while time_us >= 1000000 and current.tick < Journeys.WINDOW:
		time_us -= 1000000
		current = upcoming
		if on_tick.is_valid():
			on_tick.call(current)
		if current.tick < Journeys.WINDOW:
			upcoming = source.advance()
		else:
			time_us = 0
			rate = 0

func seconds() -> float:
	return current.tick + time_us / 1000000.0

static func distance(path: Array) -> float:
	var total := 0.0
	for i in range(1, path.size()):
		total += path[i-1].distance_to(path[i])
	return total

# Never lerp a chord through a corner. Geometry is presentation-only here.
static func at(path: Array, fraction: float) -> Vector2:
	var along := distance(path) * fraction
	for i in range(1, path.size()):
		var segment: float = path[i-1].distance_to(path[i])
		if segment > 0 and along < segment:
			return Vector2(path[i-1]).lerp(path[i], along / segment)
		along -= segment
	return Vector2(path.back())

func position(mode: String, id: int) -> Vector2:
	if time_us == 0:
		return Vector2(current[mode][id].path.back())
	return at(upcoming[mode][id].path, time_us / 1000000.0)
