extends RefCounted
## Read-only question at a committed maintenance boundary. If neighbors with a
## meal or mat were still free to visit, who could meet without displacing an
## existing visit? No change is submitted to the session or the walkers.
const Care = preload("care_priority.gd")
const Daily = preload("res://simulation/humans/daily_life.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Rng = preload("res://core/rng/named_rng.gd")
const Book = preload("res://presentation/read_models/village_book.gd")

static func _neighbor(j: Dictionary, view: Dictionary, event: Dictionary, tick: int) -> Dictionary:
	var id: int = j.actor
	var p: Dictionary = view.presence[id]
	var v: Dictionary = view.roster[id]
	if j.start!=tick or j.phase!="reserved" or not v.alive or p.state!="stationary" or p.site_id!=j.home:
		return {}
	if event.get("event_type")!="human.decision" or event.actors!=[id] or event.tick!=tick:
		return {}
	var trace: Dictionary = event.facts
	if trace.selected_action!=j.action or not Selector.valid_trace(trace,id,view.roster,true,true,true):
		return {}
	var read := Book.new()._offers(trace)
	if read.is_empty() or read.jobs.size()!=1: return {}
	# Offers precede drift. Only social pressure enters Daily.company. Skip
	# capped values because the exact pre-drift pressure is then ambiguous.
	var input: Dictionary = trace.input
	if tick>0 and input.needs.social_bps==10000: return {}
	var before := {"id":id, "traits":input.traits, "name_seed":v.name_seed,
		"needs":input.needs.duplicate(), "current_intent":input.previous_intent}
	if tick>0: before.needs.social_bps -= Daily.Config.DRIFT.social_bps
	return before

static func _clear(view: Dictionary, a: int, b: int) -> bool:
	# Both ordinary visit goals from Daily.reserve must be clear.
	var p: Dictionary = view.presence[a]
	var q: Dictionary = view.presence[b]
	var goal := [p.x_cm+signi(q.x_cm-p.x_cm)*140, -1810 if p.z_cm==-1550 else p.z_cm]
	return Daily.clear(view.spatial,a,goal)

static func project(world: Dictionary, source: RefCounted) -> Dictionary:
	var tick: int = world.tick
	if tick % Daily.Config.CADENCE: return {}
	@warning_ignore("integer_division")
	var window: int = tick / Daily.Config.CADENCE
	var view := {"presence":{}, "roster":{}, "spatial":world.spatial}
	for p in world.spatial.presences: view.presence[p.entity_id] = p
	for v in world.villagers: view.roster[v.id] = v
	var groups := {}
	var original_visits := {}
	var rows := {}
	for j in world.spell.jobs:
		if j.action=="socialize" and j.actor<j.target:
			original_visits[j.home] = original_visits.get(j.home,0)+1
		if j.action not in ["eat","rest"]: continue
		var event: Dictionary = source.event(j.decision)
		var before := _neighbor(j,view,event,tick)
		if before.is_empty(): continue
		view.roster[j.actor] = before
		if not groups.has(j.home): groups[j.home] = []
		groups[j.home].append(before)
		rows[j.actor] = {"event":j.decision,"home":j.home,"tick":tick,"worker":j.actor,
			"original":event.facts,"pre_drift_social":before.needs.social_bps,
			"partner":0,"excluded":"No eligible match","proposal":{}}
	for home in groups:
		var provider := Context.new()
		var visits: int = original_visits.get(home,0)
		# Daily.company erases denials. Give it an independent copy.
		Daily.company(provider,view,groups[home],world.spell.daily.duplicate(true),window)
		for v in groups[home]:
			var a: int = v.id
			var row: Dictionary = rows[a]
			row.existing_visits = original_visits.get(home,0)
			if not Daily.willing(v,"socialize"):
				row.excluded = "Below the visit threshold"
				continue
			var b: int = provider.context_for(a).social_partner_id
			if not b or a>b: continue
			if visits>=3 or not (_clear(view,a,b) and _clear(view,b,a)):
				var reason := "Visit limit reached" if visits>=3 else "Meeting point occupied"
				row.excluded = reason
				rows[b].excluded = reason
				continue
			for id in [a,b]:
				var r: Dictionary = rows[id]
				r.partner = provider.context_for(id).social_partner_id
				r.excluded = ""
				r.place = visits+1
				var input: Dictionary = r.original.input
				var ctx: Dictionary = input.context.duplicate(true)
				ctx.social_partner_id = r.partner
				var person := {"traits":input.traits,"needs":input.needs,"current_intent":input.previous_intent}
				r.proposal = Selector.select(person,ctx,Rng.new(r.event))
			visits += 1
		for v in groups[home]:
			var r: Dictionary = rows[v.id]
			if r.partner:
				r.mutual = r.proposal.selected_action=="socialize" and rows[r.partner].proposal.selected_action=="socialize"
	return rows

# Keep the raw preference trace separate from the decision that can run.
static func schedule(world: Dictionary, source: RefCounted) -> Dictionary:
	var rows := project(world,source)
	var plan := Care.schedule(rows)
	for id in rows:
		rows[id].scheduled = plan[id]
		rows[id].visit_agreed = plan[id]=="socialize"
	return rows
