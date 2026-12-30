extends RefCounted
## Named controls only. This adapter decides when to stop offering timber
## and when to report an interruption. Neither art nor input awards work.
const Crew = preload("res://prototypes/eod_build/supply_workers.gd")
const Plot = preload("res://prototypes/eod_build/cottage_plot.gd")
const BUILDER := 202
const Route = preload("res://prototypes/eod_build/supply_route.gd")

static func setup(profile: String, shortfall: int, needed: int) -> Dictionary:
	var map := Plot.parcel()
	var limit := needed
	match profile:
		"zero_need": shortfall = 0
		"no_timber": limit = 0
		"five": limit = needed - 1
		"occupied_cell": map.occupied.append(Vector2i(-2, 2))
		"service_route": map.service.append(Vector2i(2, -1))
		"reserved_cell": map.reserved[Vector2i.ZERO] = 502
		"closed_door": map.occupied.append(Plot.DOOR)
		"no_access":
			for x: int in range(-6, 7): map.occupied.append(Vector2i(x, 4))
			map.occupied.append_array([Vector2i(-1, 3), Vector2i(1, 3)])
		"normal", "paused", "blocked": pass
		_: assert(false, "Unknown cottage control")
	return {"map": map, "shortfall": shortfall, "limit": limit}

# Move the delivery crew clear of the new walls. A worker still at a source
# in a partial delivery control stays there. Only 202 may perform site work.
static func approach(s: Dictionary, progress: int) -> Dictionary:
	var result := {"positions": {}, "steps": 0}
	for worker: int in [201, BUILDER]:
		var start: Vector2i = s.workers[worker].pos
		if start != Route.destination(s, worker): continue
		var end: Vector2i = s.plot + (Vector2i(345, 25) if worker == 201 else Vector2i(178, -12))
		var leg := Route.leg(start, end, false)
		result.steps = maxi(result.steps, leg.ticks)
		leg.progress = mini(progress, leg.ticks)
		result.positions[worker] = Route.position(leg)
	return result

static func order(s: Dictionary) -> Dictionary:
	var h: Dictionary = s.home
	if h.supplying: return Crew.order(s)
	if h.reason not in ["ready", "approach"]: return {}
	var kind := "approach" if h.reason == "approach" else "build"
	if not h.interrupted:
		if h.profile == "paused" and h.stage == "frame": kind = "pause"
		if h.profile == "blocked" and h.stage == "roof": kind = "block"
	return {"kind": kind, "worker": BUILDER, "site": s.site, "household": h.household,
		"revision": h.tick, "stage": h.next}
