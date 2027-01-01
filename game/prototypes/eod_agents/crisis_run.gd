extends "day_run.gd"
## Use the V4 household intact. Only scenario-specific events and work bids
## change. Never interrupt personal care, a laden worker or a pending meal.
const TestYard = preload("crisis_yard.gd")
var responses := {}
var delays := {}
var contests := []
var reverse_bids := false

func _init(src: RefCounted, index: int, scenario: String) -> void:
	super(src,index,false)
	var lead: Dictionary = yard.leads
	yard = TestYard.new(index,false)
	yard.leads = lead
	yard.scenario = scenario
	for id in people: responses[id] = 0

func _first_call(w: Dictionary, order: Dictionary) -> bool:
	if order.has("alarm"): return false
	return super(w,order)

func _bid(w: Dictionary, order: Dictionary) -> Array:
	if order.get("replaces",0)==w.id: return []
	var bid := super(w,order)
	if bid.is_empty(): return []
	if order.has("alarm"):
		bid[0] = -3 if order.key=="tend" else -2
	elif tick-order.posted>=48 and not order.has("roof"):
		# An older ordinary job can pass the next ordinary water round.
		bid[0] = -1
	return bid

func _rank(bid: Array) -> Array:
	# Never obscure a worker's underlying score with priority offsets.
	var o: Dictionary = yard.offers[bid[4]-1]
	var rank := [bid[0]]
	if bid[0]<0: rank.append(o.posted)
	if o.has("alarm"):
		var previous: int = yard.offers[o.parent-1].worker if o.parent else 0
		rank.append(int(previous==bid[5]))
		rank.append(responses[bid[5]])
	rank.append_array(bid.slice(1))
	return rank

func _order_bids(bids: Array) -> void:
	if reverse_bids: bids.reverse()
	bids.sort_custom(func(a: Array, b: Array) -> bool: return _rank(a)<_rank(b))
	if not bids.is_empty() and bids[0][0]<0:
		contests.append([tick,bids.map(_rank)])

func _cancel_visit(a: Dictionary, b: Dictionary) -> void:
	assert(a.current.partner==b.id and b.current.partner==a.id)
	for w: Dictionary in [a,b]:
		var e: Dictionary = w.current
		var visit_leg: Array = e.legs.back()
		assert(visit_leg[0]=="visit" and visit_leg[1]<tick and e.end>tick)
		visit_leg[2] = tick
		e.end = tick
		e.cancelled = true
		w.pos = e.point
		w.free = true
		yard.occupied["socialize"+str(e.seat)] = tick
	yard.note(tick,"return","Both neighbors leave the conversation. No visit is credited.",a.id,0,b.id)

func _recall(task: Dictionary) -> void:
	if not yard.available(task,tick): return
	for w: Dictionary in people.values():
		if w.free and w.due.is_empty() and not off_shift(w,tick) and not _bid(w,task).is_empty(): return
	# Only recall a pair when one can cover the incident immediately.
	# Walkers still coming to meet are not teleported into a job.
	for a: Dictionary in people.values():
		if a.free or a.current.key!="socialize" or a.id>a.current.partner: continue
		if a.current.legs.back()[1]>=tick: continue
		var b: Dictionary = people[a.current.partner]
		if _bid(a,task).is_empty() and _bid(b,task).is_empty(): continue
		_cancel_visit(a,b)
		return

func _site_events() -> void:
	for w: Dictionary in people.values():
		if w.free or not w.current.order: continue
		var e: Dictionary = w.current
		var o: Dictionary = yard.offers[e.order-1]
		if o.step==1 and yard.enabled("bridge") and yard.bridge<0 and tick==e.legs[-2][1]:
			# Closure at the pickup boundary. Replace only future legs, keeping
			# the original pickup, worker, order and two units in their custody.
			var revised := {"point":o.point,"end":tick,"legs":e.legs.slice(0,-2)}
			_walk(w,revised,TestYard.VIA,true)
			_walk(w,revised,o.to,true)
			_step(revised,"work",o.time)
			yard.reroute(w,tick,revised.legs,revised.end)
		if o.step==2 and yard.enabled("relief") and yard.stopped<0 and tick==e.legs.back()[1]+TestYard.PARTIAL:
			yard.interrupt(w,tick)
			if yard.scenario=="combined": yard.emergency(tick)

func _blocked(o: Dictionary) -> String:
	if o.id==yard.blocked_order and yard.locked: return "Tree unavailable"
	if o.has("replaces") and tick<yard.stopped+TestYard.REPAIR: return "Site under repair"
	if o.step==3 and yard.bridge>=0 and tick<yard.bridge+TestYard.REOPEN: return "Crossing closed"
	if o.has("roof") and yard.danger(): return "Crop emergency"
	if not yard.available(o,tick): return "Station in use"
	var eligible := false
	var reserved := false
	for w: Dictionary in people.values():
		if not w.free or off_shift(w,tick) or not w.due.is_empty(): continue
		eligible = true
		if _first_call(w,o): reserved = true
	if reserved: return "Specialist window"
	if eligible: return "Insufficient time before care or no eligible relief"
	return "No free worker after care and other assignments"

func _work() -> void:
	_site_events()
	# Match the dispatch order when tending and a second delivery compete.
	var urgent := []
	for o: Dictionary in yard.pending.values():
		if o.has("alarm") and yard.available(o,tick):
			urgent.append([int(o.key!="tend"),o.posted,o.id])
	urgent.sort()
	if not urgent.is_empty(): _recall(yard.pending[urgent[0][2]])
	super()
	for o: Dictionary in yard.pending.values():
		var why := _blocked(o)
		if not delays.has(o.id): delays[o.id] = []
		var parts: Array = delays[o.id]
		if parts.is_empty() or parts.back()[2]!=why: parts.append([tick,tick,why])
		parts.back()[1] = tick+1
	for w: Dictionary in people.values():
		if w.free or w.current.start!=tick or w.current.order==0: continue
		var e: Dictionary = w.current
		var o: Dictionary = yard.offers[e.order-1]
		if o.has("alarm"):
			responses[w.id] += 1
			e.reason = "Emergency delivery" if o.key=="water" else "Tend the watered row"
			yard.note(tick,"respond",e.reason,w.id,o.id)
		elif o.has("replaces"):
			e.reason = "Take over for "+str(people[o.replaces].name)
			yard.note(tick,"cover","A new worker takes the unfinished frame.",w.id,o.id,o.replaces)
		elif o.has("roof"):
			e.reason = "Spare supplies for the shrine"
			yard.note(tick,"volunteer",e.reason,w.id,o.id)

func _social() -> void:
	# Pending requests have already been offered to every eligible worker.
	# Do not start a new conversation until both emergency services finish.
	if not yard.danger(): super()
