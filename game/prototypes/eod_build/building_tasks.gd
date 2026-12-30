extends RefCounted
## Read-only planning and inspection. Evaluate needs in a stable order.
const Plans = preload("res://prototypes/eod_build/building_plans.gd")
const Land = preload("res://prototypes/eod_build/building_land.gd")
const Route = preload("res://prototypes/eod_build/supply_route.gd")

static func complete(p: Dictionary) -> bool:
	return not p.cancelled and p.index == p.plan.stages.size() - 1

static func capacity(p: Dictionary) -> int:
	return p.plan.units if complete(p) and not p.damaged else 0

static func eligible(s: Dictionary, site: int) -> String:
	var p: Dictionary = s.projects[site]
	if p.cancelled: return "cancelled"
	if p.index < 0: return "no_footprint"
	if capacity(p): return "in_service"
	var reason := Land.survey(s.land, p.plan, site)
	if not reason.is_empty(): return reason
	if not s.job.is_empty(): return "crew_busy"
	if p.plan.has("fitting") and s.fitting == "missing": return "missing_" + p.plan.fitting.material
	if s.yard.size() < remaining(p): return "shortage"
	return ""

static func remaining(p: Dictionary) -> int:
	return p.plan.stages.back().installed - p.used.size() - p.stock.size()

static func choice(s: Dictionary) -> int:
	var chosen := 0
	for site: int in s.projects:
		if not eligible(s, site).is_empty(): continue
		if not chosen or _earlier(s.projects[site], s.projects[chosen]): chosen = site
	return chosen

static func _earlier(a: Dictionary, b: Dictionary) -> bool:
	if a.damaged != b.damaged: return a.damaged
	if a.plan.priority != b.plan.priority: return a.plan.priority < b.plan.priority
	return a.site < b.site

static func next_cost(p: Dictionary) -> int:
	if p.damaged: return 1
	if p.cancelled or p.index < 0 or complete(p): return 0
	return Plans.installment(p.plan.stages, p.index)

static func next_action(s: Dictionary) -> Dictionary:
	var job: Dictionary = s.job
	var p: Dictionary = s.projects[job.site]
	var outward: bool = job.kind in ["build", "repair", "store"]
	var rack: Vector2i = s.get("rack", Land.RACK)
	var source: Vector2i = rack if outward else p.plan.work
	var destination: Vector2i = p.plan.work if outward else rack
	var action := "deliver"
	if s.cargo.is_empty():
		if job.kind in ["build", "repair"] and p.stock.size() >= next_cost(p):
			action = "work"
		else:
			destination = source
			action = "pickup"
	if s.pos != destination:
		var leg := Route.leg(s.pos, destination, not s.cargo.is_empty())
		return {"kind": "move", "position": Route.position(leg, true)}
	return {"kind": action, "position": destination}

static func card(s: Dictionary, p: Dictionary) -> Dictionary:
	var active: bool = s.job.get("site") == p.site
	var stage := "proposed"
	if p.cancelled: stage = "cancelled"
	elif p.index >= 0: stage = p.plan.stages[p.index].name
	var reason := eligible(s, p.site)
	if active: reason = "paused" if s.paused else s.job.kind
	elif reason.is_empty(): reason = "ready"
	var held: int = s.job.get("held", []).size()
	var accessible: int = s.yard.size() + s.stored.size()
	# Transfers between the yard and the rack never consume free stock.
	if s.job.get("kind") in ["store", "withdraw", "salvage"]:
		accessible += s.cargo.size()
	elif active: accessible += s.cargo.size()
	else: accessible -= held
	return {"site": p.site, "name": p.plan.name, "owner": p.plan.owner, "stage": stage,
		"reason": reason, "units": capacity(p), "need": p.plan.need, "damaged": p.damaged,
		"labor": p.labor, "required_labor": p.plan.stages.back().labor,
		"required": p.plan.stages.back().installed, "used": p.used.duplicate(), "stock": p.stock.duplicate(),
		"missing": 0 if p.cancelled else maxi(0, remaining(p) - accessible),
		"next_cost": next_cost(p), "active": active, "reserved": p.site in s.land.plots.values()}

static func balance(s: Dictionary) -> Dictionary:
	var installed := 0
	var staged := 0
	var shelter := 0
	var storage := 0
	var gathering := 0
	for p: Dictionary in s.projects.values():
		installed += p.used.size()
		staged += p.stock.size()
		if p.plan.need == "shelter": shelter += capacity(p)
		if p.plan.need == "storage": storage += capacity(p)
		if p.plan.need == "gathering": gathering += capacity(p)
	var result := {"incoming": s.incoming.size(), "yard": s.yard.size(), "held": s.job.get("held", []).size(),
		"cargo": s.cargo.size(), "staged": staged, "installed": installed,
		"stored": s.stored.size(), "lost": s.lost.size(), "labor": s.labor,
		"storage": storage, "shelter": shelter, "shortfall": s.needs.shelter - shelter}
	if s.needs.has("gathering"): result.gathering = gathering
	if s.has("pad"): result.stone = s.fitting
	return result
