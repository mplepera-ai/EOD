extends RefCounted
## A fresh, unsaved Village Life session supplies both views. Walking is a
## counterfactual projection of its reservations, never an input to it.
const Island = preload("res://app/gameplay/starting_island.gd")
const Book = preload("res://presentation/read_models/village_book.gd")
const Routes = preload("routes.gd")
const Walker = preload("walker.gd")
const Visits = preload("visit_options.gd")
const WINDOW := 120
const RAIN_TICK := 20

var session: RefCounted
var rain: bool
var names := {}
var walkers := {}
var obstacles: Array
var trips := []
var source_jobs := {}
var positions := {}
var tick := -1
var initial := {}
var last_jobs := {}

func _init(with_rain: bool) -> void:
	rain = with_rain
	session = Island.create(true, true, true, true, true, true)
	if session == null or not session.awaken("village"):
		push_error("Village Life could not start")
		return
	var display: Dictionary = session.display_state()
	initial = display.world
	var book := Book.new()
	book.bind(session, display)
	for v: Dictionary in initial.villagers:
		var p := Routes.Field.Spell.Targets.find(initial.spatial.presences, v.id)
		names[v.id] = book.name_of(v.id)
		positions[v.id] = Routes.point(p)
		walkers[v.id] = Walker.new(positions[v.id], v.name_seed)

func _dispatch(w: Dictionary) -> void:
	# Refuse both sides of a visit if either walker is still away.
	# Field responses have no randomized delay or household queue here.
	var busy := {}
	for id: int in walkers:
		busy[id] = not walkers[id].job.is_empty()
	for r: Dictionary in Routes.starts(w):
		var refusal := ""
		if r.blocked:
			refusal = "source blocked"
		elif busy[r.actor] and not r.urgent:
			refusal = "already travelling"
		elif r.partner and busy[r.partner]:
			refusal = "partner away"
		trips.append(walkers[r.actor].begin(r, refusal))

func _observe(w: Dictionary) -> Dictionary:
	var jobs := {}
	for j: Dictionary in w.spell.jobs + w.spell.response.trips:
		jobs[j.actor] = j
		if j.start == tick:
			source_jobs[j.decision] = {"actor":j.actor, "action":j.action, "start":tick,
				"end":j.end, "goal":j.goal, "result":j.phase, "reason":j.get("reason", "")}
		if j.phase in ["blocked", "cancelled"]:
			source_jobs[j.decision].result = j.phase
			source_jobs[j.decision].reason = j.get("reason", "interrupted")
			var walker: RefCounted = walkers[j.actor]
			if walker.job.get("decision") == j.decision and walker.record.interrupt < 0:
				walker.cancel(tick, source_jobs[j.decision].reason)
	var group: Dictionary = w.spell.sacred.pending
	for row: Dictionary in group.get("people", []):
		jobs[row.id] = {"action":group.action, "decision":row.decision,
			"phase":group.phase, "end":group.start + Routes.Config.CADENCE}
		if group.start == tick:
			var goal: Vector2i = Routes.Focus.CENTER + Routes.Focus.SLOTS[group.people.find(row)]
			source_jobs[row.decision] = {"actor":row.id, "action":group.action,
				"start":tick, "goal":[goal.x,goal.y], "end":jobs[row.id].end, "result":group.phase, "reason":""}
	return jobs

# Occupancy is local to this interval. Older arrivals hold the point
# through departure. Simultaneous arrivals use the stable roster order.
func _walk(frame: Dictionary) -> void:
	var occupied := {}
	for walker in walkers.values():
		if not walker.job.is_empty() and not walker.returning and walker.record.arrival >= 0:
			occupied[walker.pos] = true
	for id: int in walkers:
		var walker: RefCounted = walkers[id]
		frame.walking[id] = walker.step(tick, obstacles, occupied)
		if walker.record.get("arrival", -1) == tick:
			occupied[walker.pos] = true

# Each output describes the interval (t-1,t]. Use the previous reservation
# for a final leg that ends exactly as the next window opens.
func advance() -> Dictionary:
	tick += 1
	var frame := {"tick":tick, "original":{}, "walking":{}}
	if tick <= WINDOW:
		if tick > 0 and not session.advance_time(1):
			push_error("Could not advance tick %d" % tick)
			return {}
		if rain and tick == RAIN_TICK and not session.cast_power(session.preview_power("rain", 0)).ok:
			push_error("Rain failed")
			return {}
		var w: Dictionary = session.display_state().world
		if tick % Routes.Config.CADENCE == 0:
			frame.review = Visits.schedule(w, session)
		frame.cells = w.spell.cells
		obstacles = Routes.obstacles(w)
		for id: int in walkers:
			var p := Routes.point(Routes.Field.Spell.Targets.find(w.spatial.presences, id))
			var j: Dictionary = last_jobs.get(id, {})
			var path := [positions[id]]
			if p != positions[id]:
				path.append(p)
			frame.original[id] = {"path":path, "action":j.get("action", "idle"),
				"decision":j.get("decision", 0), "phase":j.get("phase", "home"),
				"loaded":j.get("phase") == "pickup", "budget":0, "end":j.get("end",-1),
				"reason":j.get("reason","")}
			positions[id] = p
		_walk(frame)
		if tick < WINDOW:
			last_jobs = _observe(w)
			if tick % Routes.Config.CADENCE == 0:
				_dispatch(w)
	else:
		# Probe-only tail. No new jobs and no extra production ticks.
		_walk(frame)
	return frame

func busy() -> bool:
	for walker in walkers.values():
		if not walker.job.is_empty():
			return true
	return false
