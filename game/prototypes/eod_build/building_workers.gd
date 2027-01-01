extends RefCounted
## Fixture dispatcher. The same selection rule runs with six available or
## with worker 201 still holding the last log. Inputs never award materials.
const Run = preload("res://prototypes/eod_build/building_run.gd")
const Plans = Run.Plans
const Tasks = Run.Tasks
const SCENARIOS := ["six", "late", "partial", "cancel", "repair"]

static func start(source: Run.Source, profile: String) -> Run:
	assert(profile in SCENARIOS)
	return Run.new(source, profile in ["late", "repair"])

static func order(s: Dictionary, profile: String) -> Dictionary:
	for site: int in [Plans.HOME, Plans.SHED]:
		if not s.projects.has(site): return Run.command(s, "propose", site)
		if s.projects[site].cancelled: continue
		if s.projects[site].index < 0: return Run.command(s, "reserve", site)
	if s.paused: return {}
	if not s.job.is_empty():
		var id: int = s.job.site
		if not s.incoming.is_empty(): return Run.command(s, "unload", Plans.HOME)
		var p: Dictionary = s.projects[id]
		# Trigger the example once at installation. Returning with the next load
		# can have the same stage, position and empty site stock.
		if (s.job.kind == "build" and p.index == 1 and p.stock.is_empty()
				and s.pos == p.plan.work and s.receipt.facts.cause == "install"):
			if profile == "partial": return Run.command(s, "pause", id)
			if profile == "cancel" and id == Plans.HOME: return Run.command(s, "cancel", id)
		return Run.command(s, Tasks.next_action(s).kind, id)
	var shed: Dictionary = s.projects[Plans.SHED]
	if profile == "repair" and Tasks.capacity(shed) and shed.repairs == 0:
		return Run.command(s, "damage", Plans.SHED)
	if shed.damaged and s.yard.is_empty() and not s.stored.is_empty():
		return Run.command(s, "withdraw", Plans.SHED)
	var next := Tasks.choice(s)
	if next: return Run.command(s, "claim", next)
	if not s.incoming.is_empty(): return Run.command(s, "unload", Plans.HOME)
	if Tasks.capacity(shed) > s.stored.size() and not s.yard.is_empty():
		return Run.command(s, "store", Plans.SHED)
	return {}
