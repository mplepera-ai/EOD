extends RefCounted
## B2 fixture distances only. A tick is half a second at normal playback.
## Estimate each leg independently. The collection deadline excludes the
## loaded journey, but includes arrival, service and two ticks of grace.
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const EMPTY_CM := 60
const LADEN_CM := 45
const GRACE := 2

static func source_point(s: Dictionary) -> Vector2i:
	var tree: Vector2i = s.trees[s.task.source].pos
	return tree + (Vector2i(-115, 0) if s.task.kind == "fell" else Vector2i(-40, 105))

static func destination(s: Dictionary, worker: int) -> Vector2i:
	return s.plot + Vector2i(135, 55 if worker == 201 else -50)

static func leg(origin: Vector2i, target: Vector2i, loaded: bool) -> Dictionary:
	var squared := Spatial.distance_squared(origin.x, origin.y, target.x, target.y)
	var pace := LADEN_CM if loaded else EMPTY_CM
	var ticks := 0
	while ticks * ticks * pace * pace < squared: ticks += 1
	return {"from": [origin.x, origin.y], "to": [target.x, target.y],
		"pace_cm": pace, "ticks": ticks, "progress": 0}

static func position(trip: Dictionary, next_step := false) -> Vector2i:
	var n: int = mini(trip.progress + int(next_step), trip.ticks)
	if n == trip.ticks: return Vector2i(trip.to[0], trip.to[1])
	var pos := Vector2i.ZERO
	for axis: int in 2:
		var offset: int = trip.to[axis] - trip.from[axis]
		pos[axis] = trip.from[axis] + Fixed.multiply_divide(offset, n, trip.ticks).value
	return pos

static func quote(s: Dictionary, worker: int, issue_tick: int, service: int) -> Dictionary:
	var source := source_point(s)
	var approach := leg(s.workers[worker].pos, source, false)
	var transport := {} if s.task.kind == "fell" else leg(source, destination(s, worker), true)
	# An actor already there still has to report arrival on a separate tick.
	var arrival: int = issue_tick + maxi(1, approach.ticks)
	return {"worker": worker, "approach": approach, "arrival": arrival,
		"service_ticks": service, "transport": transport, "unload_ticks": int(not transport.is_empty()),
		"expiry": arrival + service + GRACE + 1}
