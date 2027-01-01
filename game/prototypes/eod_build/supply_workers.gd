extends RefCounted
## Explicit fixture adapter until V supplies routes and decisions. The two
## off-duty scenarios are inputs, never inferred worker preferences.
const First = preload("res://prototypes/eod_build/scripted_workers.gd")
const Route = preload("res://prototypes/eod_build/supply_route.gd")

static func order(s: Dictionary, scenario := "shift") -> Dictionary:
	if s.phase in ["interrupted", "supplied"]: return {}
	if not s.has("task") and s.phase != "done": return First.order(s)
	var task: Dictionary = s.get("task", {"task_id": 603, "source": 302, "owner": 0})
	var worker: int = task.owner
	var kind := "request"
	var bids := []
	match s.phase:
		"offered":
			worker = 0
			kind = "claim"
			bids = s.offer.eligible.duplicate()
		"approach":
			kind = "move"
			if task.task_id == 604 and worker == 201:
				if scenario == "shift": kind = "miss"
				if scenario == "meal": kind = "meal"
		"missed": kind = "wait"
		"reassign":
			worker = 202 if s.off_shift == 201 else 201
			kind = "handoff"
		"cut": kind = "work"
		"load": kind = "pickup"
		"to_plot":
			kind = "move"
			if scenario == "shift" and s.cargo.size() == 2 and s.trip.progress == 4 \
					and s.custody.permit == s.custody.pickup:
				kind = "blocked_path"
		"blocked": kind = "wait" if s.tick - s.since < 3 else "resume"
		"unload": kind = "deliver"
	var pos: Vector2i = s.workers[worker].pos if worker else Vector2i.ZERO
	if kind == "move": pos = Route.position(s.trip, true)
	return {"kind": kind, "worker": worker, "source": task.source, "site": s.site,
		"revision": s.tick, "task_id": task.task_id, "bids": bids, "pos": pos,
		"ticket": s.claim.get("id", s.get("custody", {}).get("permit", 0))}
