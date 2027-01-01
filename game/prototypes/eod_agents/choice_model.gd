extends RefCounted
## V2 is a detached preference, never a grant or an instruction to move.
const Selector = preload("res://ai/humans/utility_selector.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Rng = preload("res://core/rng/named_rng.gd")
const Daily = preload("res://simulation/humans/daily_life.gd")
const Focus = preload("res://simulation/humans/sacred_focus.gd")
const Walker = preload("walker.gd")
const Book = preload("res://presentation/read_models/village_book.gd")

static func title(action: String, neighbor := "Gale") -> String:
	return {"idle":"Wait","fell":"Cut timber","haul":"Carry timber","socialize":"Talk with "+neighbor}.get(
		action,Book.TASK.get(action,action))

static func _belief_check(d: Dictionary, task: Dictionary) -> String:
	# Only reopen the recorded pair of offers. Recognition alone does not
	# establish permission to pray or a conversation with another person.
	var v: Dictionary = d.person
	if task.kind=="socialize":
		if task.source!=v.id or task.site==v.id or task.site<=0 or task.site!=d.context.social_partner_id:
			return "No matching neighbor"
		if not d.partner_event or d.partner_target!=v.id: return "No reciprocal invitation"
	else:
		var field: Dictionary = d.context.get("field",{})
		if not Context.valid_work(field,true) or field.action!="pray" or not d.focus_object:
			return "No prayer offer at the cairn"
		var b := Focus.belief(v,69)
		if not Focus.eligible(v,69) or b.devotion_bps<Focus.DEVOTION:
			return "Belief threshold unmet"
		if task.site!=field.site or task.source!=field.evidence or b.last_update_event_id!=field.evidence:
			return "Missing matching evidence"
	return ""

static func _exclude(d: Dictionary, task: Dictionary) -> String:
	if task.revision!=d.revision: return "Outdated offer"
	if task.expires<=d.tick: return "Offer expired"
	if not task.reachable: return "Route closed"
	var v: Dictionary = d.person
	if not v.alive: return "Worker unavailable"
	if task.kind in ["pray","socialize"]:
		if d.case!="fern" or task.remaining<=0: return "No invitation"
		return _belief_check(d,task)
	if d.case=="fern" or d.worker.id!=v.id: return "Wrong worker"
	var h: Dictionary = d.fixture
	match task.kind:
		"eat":
			if "eat" not in d.worker.offers or task.site!=h.meal.id or task.source!=h.meal.id:
				return "No meal offer"
			if mini(h.meal.portions,task.remaining)<=0: return "No portions left"
			if not Daily.willing(v,"eat"): return "Not ready for a meal"
		"rest":
			if not d.mat or task.remaining<=0 or task.site!=h.household.id or task.source!=v.id:
				return "No resting place"
			if not Daily.willing(v,"rest"): return "Not ready to rest"
		"fell","haul":
			var permission := "fell" if task.kind=="fell" else "haul_when_ready"
			if permission not in d.worker.offers: return "Task outside this offer"
			if task.site!=h.home.id or h.household.shelter_shortfall<=0: return "No open shelter request"
			var tree := _tree(h,task.source)
			if tree.is_empty() or tree.get("control",false): return "Tree outside the request"
			if d.at_site+d.in_transit>=h.home.required_timber: return "Timber covered"
			if task.kind=="fell":
				if task.source in d.felled or tree.yield_timber<=0 or task.remaining<tree.yield_timber:
					return "No standing allocation"
				if d.at_site+d.in_transit+d.loose>=h.home.required_timber: return "Enough cut wood"
			else:
				if task.source not in d.felled or mini(d.loose,task.remaining)<=0: return "No loose timber here"
				if h.carry_limit<=0: return "No carrying capacity"
		_: return "Unsupported task"
	return ""

static func _tree(h: Dictionary, id: int) -> Dictionary:
	for tree in h.trees:
		if tree.id==id: return tree
	return {}

static func _leg(start: Array, end: Array, pace: int) -> Dictionary:
	var cm := Walker.length_cm(Vector2i(start[0]-end[0],start[1]-end[1]))
	@warning_ignore("integer_division")
	return {"cm":cm,"pace":pace,"ticks":(cm+pace-1)/pace}

static func _work(d: Dictionary, task: Dictionary) -> Dictionary:
	var h: Dictionary = d.fixture
	var tree := _tree(h,task.source)
	var pace := Walker.new(Vector2i.ZERO,d.person.name_seed).pace
	var start: Array = d.worker.pos
	var ticks := 0
	var legs := []
	for end in d.get("approach_via",[])+[tree.pos]:
		var approach := _leg(start,end,pace)
		legs.append(approach)
		ticks += approach.ticks
		start = end
	var remaining: int = h.home.required_timber-d.at_site-d.in_transit
	var units: int
	if task.kind=="haul":
		var loaded := _leg(tree.pos,h.home.pos,(pace*3)>>2)
		legs.append(loaded)
		ticks += loaded.ticks
		units = mini(remaining,mini(h.carry_limit,mini(task.remaining,d.loose)))
	else:
		units = mini(remaining-d.loose,tree.yield_timber)
	# Experimental common scale: share of the six-unit requirement this
	# option addresses, discounted by 2% per walking tick. No work credited.
	@warning_ignore("integer_division")
	var base: int = units*100/h.home.required_timber
	var factor := maxi(0,10000-200*ticks)
	var points := Selector.apply_bps_modifier(base,factor)
	return {"action_key":task.kind,"target_id":task.source,"base_desire":base,
		"units":units,"required":h.home.required_timber,"legs":legs,"walking_ticks":ticks,
		"modifiers":[{"key":"walk","bps":factor,"input":base,"output":points}],
		"continuation_component":0,"final_score":points}

static func _select(d: Dictionary, ctx: Dictionary, work: Dictionary) -> Dictionary:
	var rng := Rng.new(d.decision)
	if work.is_empty(): return Selector.select(d.person,ctx,rng)
	# Never draw for an intermediate tie before the work offer is included.
	var scores := [work]
	for key in Selector.ACTIONS:
		if Selector.feasible(key,ctx):
			scores.append(Selector.score_candidate(key,d.person,Selector.target_for(key,ctx)))
	scores.sort_custom(func(a,b): return a.action_key<b.action_key)
	var best := 0
	for score in scores: best = maxi(best,score.final_score)
	var top := scores.filter(func(row): return row.final_score==best)
	var tie := {}
	var index := 0
	if top.size()>1:
		var draw: int = rng.draw(Selector.STREAM)
		index = draw%top.size()
		tie = {"stream":Selector.STREAM,"action_keys":top.map(func(r):return r.action_key),
			"draw":draw,"selected_index":index}
	return {"candidates":scores,"selected_action":top[index].action_key,
		"selected_target":top[index].target_id,"tie_break":tie}

# These three fixture windows contain at most one offer per action and one
# work kind. Keep service targets at zero as required by the real selector.
static func evaluate(d: Dictionary, late_hold := false) -> Dictionary:
	if not d.get("tasks") is Array:
		return {"error":"Unknown offer list"}
	var ctx := Context.empty()
	var work := {}
	var eligible := {}
	var excluded := []
	var tasks: Array = d.tasks.duplicate(true)
	var ids := {}
	var kinds := {}
	for task in tasks:
		if not task is Dictionary or not task.get("kind") is String or not task.get("reachable") is bool:
			return {"error":"Incomplete task"}
		for field in ["id","revision","expires","source","site","remaining"]:
			if not task.get(field) is int: return {"error":"Incomplete task"}
		if task.id<=0 or ids.has(task.id) or kinds.has(task.kind): return {"error":"Ambiguous task"}
		ids[task.id] = true
		kinds[task.kind] = true
	tasks.sort_custom(func(a,b): return a.id<b.id)
	for task in tasks:
		var why := _exclude(d,task)
		if why.is_empty() and task.kind in ["fell","haul"]:
			var cost := _work(d,task)
			if not work.is_empty(): return {"error":"Ambiguous work alternatives"}
			if d.tick+cost.walking_ticks>=task.expires: why = "Route outlasts offer"
			else: work = cost
		if not why.is_empty():
			excluded.append({"id":task.id,"kind":task.kind,"reason":why})
			continue
		eligible[task.kind] = task.id
		match task.kind:
			"eat": ctx.food_available = true
			"rest": ctx.rest_available = true
			"socialize": ctx.social_partner_id = task.site
			"pray": ctx.field = d.context.field.duplicate()
	var trace := _select(d,ctx,work)
	var key: String = trace.selected_action
	var reason := "Highest score"
	if not trace.tie_break.is_empty(): reason = "Seeded tie-break"
	elif eligible.is_empty(): reason = "No eligible task"
	elif key=="idle": reason = "Waiting scores higher"
	elif eligible.size()==1: reason = "Only offer beats waiting"
	var result := {"input":d.person.duplicate(true),"case":d.case,"basis":d.basis,"tick":d.tick,"worker":d.person.id,
		"decision":d.decision,"tasks":tasks,"considered":eligible.values(),"excluded":excluded,
		"eligible":eligible,"scores":trace.candidates,"tie_break":trace.tie_break,
		"preference":{"action":key,"task":eligible.get(key,"idle"),"target":trace.selected_target,"reason":reason}}
	# A late change in capacity is deliberately downstream of ranking.
	result.household = {"late_hold":late_hold,"awarded":false,"status":"No request" if key=="idle"
		else ("No longer available" if late_hold else "Awaiting confirmation")}
	return result
