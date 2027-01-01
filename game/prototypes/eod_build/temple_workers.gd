extends RefCounted
## Scripted volunteer choices, supply reports and interruptions. A stopped
## order never means a request to retry a refusal or to spend divine power.
const Run = preload("res://prototypes/eod_build/temple_run.gd")
const Fixtures = Run.Council
const HALL = Run.HALL
const HOUSE = Run.HOUSE

static func start(example: String) -> Run:
	return Run.new(Fixtures.new(example))

static func order(run: Run) -> Dictionary:
	var s := run.view()
	if not s.reviewed: return run.request("review")
	if s.hold or s.support.reason: return {}
	if not s.projects.has(HALL): return run.request("propose")
	if s.food_short: return run.request("meals")
	var site := HOUSE if s.balance.shortfall else HALL
	if not s.projects.has(site): return run.request("propose", site)
	if Run.interruption(s): return run.request("pause", site)
	if not Run.holds(s, site).is_empty() or s.cards[site].units: return {}
	if not s.shift: return run.request("decline" if s.example == "declined" else "volunteer", site)
	if s.projects[site].index < 0: return run.request("reserve", site)
	if s.job.is_empty(): return run.request("claim", site)
	return run.request(Run.Tasks.next_action(s).kind, site)
