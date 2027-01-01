extends RefCounted
## Stand-in for V. One deterministic fixture route, no utility or pathfinding.
const FORESTER := 201
const CARRIER := 202

static func order(s: Dictionary) -> Dictionary:
	if s.phase in ["done", "interrupted"]: return {}
	var worker: int = s.claim.get("worker", FORESTER if s.phase == "open" else CARRIER)
	var pos: Vector2i = s.workers[worker].pos
	var kind: String
	if not s.offer.is_empty():
		kind = s.offer.kind
	elif s.access.has(s.phase):
		kind = "move"
		var goal: Vector2i = s.access[s.phase]
		# A clear lane behind the waiting carrier, then around the forester.
		if s.phase == "to_tree" and pos.x < goal.x:
			goal = Vector2i(pos.x if pos.y == 0 else goal.x, -100)
		elif s.phase == "to_logs" and pos.y != goal.y:
			goal.x = pos.x
		var dx := goal.x - pos.x
		var dz := goal.y - pos.y
		if s.phase == "to_plot":
			pos += Vector2i(clampi(dx, -75, 75), clampi(dz, -35, 35))
		else:
			pos += Vector2i(clampi(dx, -105, 105), clampi(dz, -105, 105))
	else:
		kind = {"cut": "work", "load": "pickup", "unload": "deliver"}[s.phase]
	return {"kind": kind, "worker": worker, "source": 301, "site": s.site,
		"revision": s.tick, "claim_id": s.claim.get("id", 0), "pos": pos}
