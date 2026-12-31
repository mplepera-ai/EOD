extends RefCounted
## One experimental walker. No task ownership, costs, effects or household writes.
const Routes = preload("routes.gd")

var pos: Vector2i
var pace: int
var job := {}
var remaining: Array[Vector2i] = []
var trail: Array[Vector2i] = []
var returning := false
var loaded := false
var record := {}
var waiting := ""

func _init(origin: Vector2i, seed_index: int) -> void:
	pos = origin
	pace = 100 + (seed_index * 17 + 37) % 61

static func stagger(r: Dictionary) -> int:
	if r.urgent:
		return 0
	# A reciprocal visit shares a departure slot. Vary phase across windows.
	var key: int = mini(r.actor, r.partner) if r.partner else r.actor
	@warning_ignore("integer_division")
	var window: int = r.start / Routes.Config.CADENCE
	# Mix higher ID bits as the four households start exactly 12 IDs apart.
	return posmod((key - 6) * 7 + (key >> 3) * 5 + window * 5, Routes.Config.CADENCE)

func _way_home() -> Array[Vector2i]:
	if returning:
		return remaining.duplicate()
	var reverse := trail.duplicate()
	reverse.reverse()
	if not reverse.is_empty() and reverse.front() == pos:
		reverse.pop_front()
	return reverse

func begin(r: Dictionary, refused: String) -> Dictionary:
	var row := {"decision":r.decision, "actor":r.actor, "action":r.action,
		"start":r.start, "end":r.end, "pace":pace, "urgent":r.urgent,
		"release":r.start + stagger(r), "depart":-1, "pickup":-1, "arrival":-1,
		"finish":-1, "interrupt":-1, "wait_ticks":0, "result":refused}
	if not refused.is_empty():
		return row
	var approach: Array[Vector2i] = []
	if not job.is_empty():
		# New urgent requests depart from here via the known clear way home.
		# Never jump an actor back onto the original departure marker.
		assert(r.urgent)
		record.result = "recalled for " + r.action
		record.interrupt = r.start
		approach = _way_home()
	if OS.is_debug_build():
		var approach_end = (pos if approach.is_empty() else approach.back())
		assert(approach_end == r.home)
	job = r
	record = row
	record.result = "in progress"
	remaining = approach.duplicate()
	remaining.append_array(r.out)
	trail = [r.home]
	# A cancellation on the approach must continue to home, not retrace
	# the last job. This count separates that portion of the route.
	record.approach = approach.size()
	returning = false
	loaded = false
	waiting = ""
	return row

func cancel(t: int, reason: String) -> void:
	if job.is_empty() or returning:
		return
	record.interrupt = t
	record.result = reason
	if record.approach:
		remaining = remaining.slice(0, record.approach)
	else:
		remaining = _way_home()
	returning = true
	loaded = false
	waiting = ""
	if remaining.is_empty():
		_finish(t)

func _finish(t: int) -> void:
	assert(pos == job.home)
	record.finish = t
	if record.interrupt == -1:
		record.result = "round trip"
	job = {}
	waiting = ""

# Smallest integer cm covering a segment. No floating point or frame
# duration participates in the budget or in any arrival decision.
static func length_cm(delta: Vector2i) -> int:
	var lo := 0
	var hi := absi(delta.x) + absi(delta.y)
	var square := delta.length_squared()
	while lo < hi:
		var mid := (lo + hi) >> 1
		if mid * mid < square:
			lo = mid + 1
		else:
			hi = mid
	return lo

# Both a village leg and a crew approach spend the same integer budget.
static func toward(origin: Vector2i, target: Vector2i, budget: int, distance: int) -> Vector2i:
	if distance<=budget: return target
	@warning_ignore("integer_division")
	return origin+((target-origin)*budget)/distance

func step(t: int, obstacles: Array, occupied := {}) -> Dictionary:
	var sample := {"path":[pos], "decision":0, "action":"idle", "phase":"home",
		"loaded":false, "budget":0, "end":-1, "reason":""}
	if job.is_empty():
		return sample
	sample.decision = job.decision
	sample.action = job.action
	sample.end = job.end
	if not returning and t <= record.release:
		sample.phase = "scheduled"
		return sample
	if not returning and record.arrival >= 0:
		if t <= record.arrival + job.hold:
			sample.phase = "at destination"
			return sample
		returning = true
		remaining.assign(job.back)
	sample.phase = "return" if returning else "outbound"
	sample.loaded = loaded
	sample.budget = (pace * 3) >> 2 if loaded else pace
	var left: int = sample.budget
	waiting = ""
	while left > 0 and not remaining.is_empty():
		var target := remaining.front() as Vector2i
		var delta := target - pos
		var distance := length_cm(delta)
		var next := toward(pos,target,left,distance)
		if next == pos and distance > 0:
			break
		waiting = Routes.obstruction(pos, next, obstacles)
		# Yield at the edge of a destination, not on top of a stationary
		# visitor. This is physical spacing, never a new household lease.
		if not returning and remaining.size() == 1 and occupied.has(target) \
				and next.distance_squared_to(target) < 100 * 100:
			waiting = "destination occupied"
		if not waiting.is_empty():
			record.wait_ticks += 1
			sample.reason = waiting
			sample.phase = "blocked"
			break
		if next != pos:
			if record.depart < 0:
				record.depart = t - 1
			pos = next
			sample.path.append(pos)
		left -= mini(distance, left)
		if pos != target:
			break
		remaining.pop_front()
		if returning:
			continue
		if record.approach:
			record.approach -= 1
		else:
			trail.append(pos)
		if job.action == "fetch_water" and pos == Routes.POND and not loaded:
			record.pickup = t
			loaded = true
			break
	if remaining.is_empty():
		if returning:
			_finish(t)
		else:
			record.arrival = t
			loaded = false
	return sample
