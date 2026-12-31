extends RefCounted
## A detached schedule for one household. The day inspector and probes use
## these same half-open intervals. No time or selection enters the live world.
const Source = preload("journeys.gd")
const Yard = preload("day_yard.gd")
const Visits = preload("day_visits.gd")
const Care = Visits.Care
const Daily = Visits.Daily
const Config = Daily.Config
const Walker = Source.Walker
const LENGTH := 1800
const LONG_WAIT := 24
const PAIRS := [1,0,7,4,3,6,5,2,9,8]
var yard: RefCounted
var social := Visits.new()
var people := {}
var conflicts := []
var tick := 0
var finished := false
var prefer_skills := true
var use_duties := true

func _init(src: RefCounted, ward: int, wet: bool) -> void:
	yard = Yard.new(ward,wet)
	var group: Dictionary = src.initial.households[ward]
	var site: Dictionary = src.initial.spatial.sites[ward]
	var center := Vector2i(site.center_x_cm,site.center_z_cm)
	for v: Dictionary in src.initial.villagers:
		if v.household_id!=group.id or not v.alive: continue
		var slot: int = group.member_ids.find(v.id)
		var profile: Array = Yard.ROTA[ward][slot]
		var p := v.duplicate(true)
		p.current_intent = null
		# The walking inspector's live positions may already be in transit.
		var start := Source.Routes.Field.Spell.Targets.find(src.initial.spatial.presences,v.id)
		var a := Source.Routes.point(start)-center
		var pace := Walker.new(a,v.name_seed).pace
		yard.leads[profile[2]] = v.id
		people[v.id] = {"id":v.id,"name":src.names[v.id],"household":group.id,"person":p,
			"role":profile[0],"second":profile[1],"duty":profile[2],"friend":group.member_ids[PAIRS[slot]],
			"pace":pace,"origin":[a.x,a.y],"pos":[a.x,a.y],"next_visit":8+(v.name_seed*17)%49,
			"slot":slot,"ward":ward,"night":78+(v.name_seed*13)%12,
			"last_friend":0,"free":true,"current":{},"events":[],"due":{},"last_work":0,"last_job":"",
			"care_log":[],"peak":[0,0],"streak":0,"denied":""}
	if OS.is_debug_build():
		var roster_complete: bool = people.size()==10 and yard.leads.size()==10
		assert(roster_complete)

static func distance(a: Array, b: Array, pace: int) -> int:
	var length := Walker.length_cm(Vector2i(a[0]-b[0],a[1]-b[1]))
	@warning_ignore("integer_division")
	return (length+pace-1)/pace

static func event_at(w: Dictionary, now: int) -> Dictionary:
	var lo := 0
	var hi: int = w.events.size()
	while hi-lo>1:
		var mid := (hi+lo)>>1
		if w.events[mid].start<=now: lo = mid
		else: hi = mid
	return w.events[lo]

static func phase_at(e: Dictionary, now: int) -> Array:
	for phase: Array in e.legs:
		if now<phase[2]: return phase
	return e.legs.back()

static func position(leg: Array, now: float) -> Vector2:
	var a := Vector2(leg[3][0],leg[3][1])
	var b := Vector2(leg[4][0],leg[4][1])
	return a.lerp(b,clampf((now-leg[1])/(leg[2]-leg[1]),0,1))

func _event(w: Dictionary, action: String, reason: String) -> Dictionary:
	return {"actor":w.id,"key":action,"start":tick,"end":tick,"legs":[],"point":w.pos,
		"reason":reason,"partner":0,"order":0,"seat":-1,"needs":[w.person.needs.hunger_bps,
		w.person.needs.energy_bps,w.person.needs.social_bps]}

static func _step(e: Dictionary, kind: String, duration: int, goal: Array = []) -> void:
	if not duration: return
	var end: Array = e.point if goal.is_empty() else goal
	e.legs.append([kind,e.end,e.end+duration,e.point,end])
	e.point = end
	e.end += duration

static func _walk(w: Dictionary, e: Dictionary, dest: Array, laden := false) -> void:
	var pace: int = (w.pace*3)>>2 if laden else w.pace
	_step(e,"carry" if laden else "walk",distance(e.point,dest,pace),dest)

static func _book(w: Dictionary, e: Dictionary) -> void:
	assert(w.free and e.end>e.start)
	w.events.append(e)
	w.free = false
	w.current = e

func _idle(w: Dictionary, why: String) -> void:
	if not w.events.is_empty():
		var last: Dictionary = w.events.back()
		if last.key=="idle" and last.reason==why and last.end==tick:
			last.end += 1
			last.legs[0][2] += 1
			return
	var e := _event(w,"idle",why)
	_step(e,"wait",1)
	w.events.append(e)

func _finish(w: Dictionary) -> void:
	var e: Dictionary = w.current
	w.pos = e.point
	if e.key in ["eat","rest"]:
		var need: String = Daily.PRESSURE[e.key]
		var before: int = w.person.needs[need]
		w.person.needs[need] = maxi(0,before-Daily.RELIEF[e.key])
		w.care_log.append([e.key,w.due[e.key],e.start,tick,before,w.person.needs[need],e.seat])
		w.due.erase(e.key)
		if e.get("helper",w.id)!=w.id: social.record(tick,e.helper,w.id,"place")
	elif e.key=="sleep":
		w.person.needs.energy_bps = maxi(0,w.person.needs.energy_bps-Daily.RELIEF.rest)
		w.due.erase("rest")
	elif e.key=="socialize":
		if w.id<e.partner: social.finish(w,people[e.partner],tick)
	else:
		yard.complete(e.order,w.id,tick)
		var o: Dictionary = yard.offers[e.order-1]
		w.streak = w.streak+1 if w.last_job==e.key else 1
		w.last_work = tick
		w.last_job = e.key
		if o.lead!=w.id:
			social.record(tick,w.id,o.lead,"cover")
		if o.parent:
			var prior: Dictionary = yard.offers[o.parent-1]
			if prior.worker!=w.id: social.record(tick,prior.worker,w.id,"handoff")
	w.free = true

func _update(w: Dictionary) -> void:
	if not w.free and w.current.end==tick: _finish(w)
	for key in ["eat","rest"]:
		if not w.due.has(key) and Daily.willing(w.person,key): w.due[key] = tick
	w.peak[0] = maxi(w.peak[0],w.person.needs.hunger_bps)
	w.peak[1] = maxi(w.peak[1],w.person.needs.energy_bps)
	w.denied = ""

# Three rotating neighbors take the late watch. Their earlier rest gives
# them time to finish the evening water round without cutting anyone's sleep.
static func bedtime(w: Dictionary, now: int) -> int:
	@warning_ignore("integer_division")
	var day := now/Yard.DAY
	if (w.slot+3*day+w.ward)%10<3: return 79+(w.slot*7+w.ward*9)%23
	return 166+(w.slot*23+w.ward*9)%33

static func off_shift(w: Dictionary, now: int) -> bool:
	var local := now%Yard.DAY
	var start := bedtime(w,now)
	return local>=start and local<start+w.night

func crosses_bedtime(w: Dictionary, finish: int) -> bool:
	var start := bedtime(w,tick)
	return tick%Yard.DAY<start and tick%Yard.DAY+finish-tick>start

func _bedtime(w: Dictionary) -> void:
	if not w.free or not w.due.is_empty() or not off_shift(w,tick): return
	# Each villager returns to their own starting place. A meal can split
	# sleep. Do not credit a rest if there is no time left to sleep.
	var wake: int = tick-tick%Yard.DAY+bedtime(w,tick)+w.night
	var pulse := tick-tick%Config.CADENCE+Config.CADENCE
	var hunger: int = w.person.needs.hunger_bps
	while pulse<wake:
		hunger += Config.DRIFT.hunger_bps
		if Daily.willing({"needs":{"hunger_bps":hunger},"current_intent":null},"eat"):
			wake = pulse
			break
		pulse += Config.CADENCE
	var e := _event(w,"sleep","Off shift at home")
	_walk(w,e,w.origin)
	if wake-e.end<6:
		w.denied = "Off shift before meal or wake"
		return
	_step(e,"sleep",wake-e.end)
	_book(w,e)

# A seat can be reserved for the next guest while they are walking,
# as long as the previous guest will be gone by the actual arrival.
func _service_seat(w: Dictionary, key: String) -> int:
	var best := -1
	var first := 10000
	for seat in Yard.PLACES[key].size():
		if seat==2 and not yard.extras[key]: continue
		var arrival := tick+distance(w.pos,Yard.PLACES[key][seat],w.pace)
		if arrival>=yard.occupied.get(key+str(seat),0) and arrival<first:
			first = arrival
			best = seat
	return best

func _serve() -> void:
	var line := []
	for w: Dictionary in people.values():
		if not w.free: continue
		for key in w.due:
			var priority: int = Visits.Model.Selector.score_candidate(key,w.person,0).final_score
			line.append([w.due[key],-priority,w.id,key])
	line.sort()
	for row: Array in line:
		var w: Dictionary = people[row[2]]
		if not w.free: continue
		var key: String = row[3]
		var seat := _service_seat(w,key)
		if seat<0:
			if w.denied=="":
				w.denied = "Table full" if key=="eat" else "Mats full"
			continue
		var e := _event(w,key,"Hunger comes first" if key=="eat" else "Rest comes first")
		e.seat = seat
		if seat==2:
			e.preparation = yard.extras[key]
			e.helper = yard.offers[e.preparation-1].worker
			e.reason = "Extra place set by "+str(people[e.helper].name)
		_walk(w,e,Yard.PLACES[key][seat])
		_step(e,"service",4 if key=="eat" else 6)
		yard.seat_for(key,seat,e.end)
		_book(w,e)

func _social() -> void:
	var pool := []
	for w: Dictionary in people.values():
		if not off_shift(w,tick) and Visits.willing(w,tick): pool.append(w)
	if pool.size()<2: return
	for _i in 3:
		var seat: int = yard.free_place("socialize",tick)
		if seat<0: return
		var center: Array = Yard.PLACES.socialize[seat]
		var left := [center[0]-58,center[1]]
		var right := [center[0]+58,center[1]]
		var best := {}
		for a: Dictionary in pool:
			if not a.free: continue
			for b: Dictionary in pool:
				if not b.free or a.id>=b.id: continue
				var wait := maxi(distance(a.pos,left,a.pace),distance(b.pos,right,b.pace))
				@warning_ignore("integer_division")
				var duration: int = 5+(a.person.traits.sociability+b.person.traits.sociability)/3700
				if crosses_bedtime(a,tick+wait+duration) or crosses_bedtime(b,tick+wait+duration): continue
				var offer := social.invite(a,b,tick,tick+wait+duration)
				if offer.is_empty(): continue
				var score: int = offer.score-wait
				if best.is_empty() or score>best.score:
					best = {"a":a.id,"b":b.id,"length":duration,"wait":wait,"score":score,"info":offer}
		if best.is_empty(): return
		for id in [best.a,best.b]:
			var w: Dictionary = people[id]
			var e := _event(w,"socialize",best.info.why)
			e.partner = best.b if id==best.a else best.a
			e.seat = seat
			e.met = best.info.met
			e.help = best.info.help
			_walk(w,e,left if id==best.a else right)
			_step(e,"meet",tick+best.wait-e.end)
			_step(e,"visit",best.length)
			_book(w,e)
		yard.seat_for("socialize",seat,tick+best.wait+best.length)

func _first_call(w: Dictionary, order: Dictionary) -> bool:
	return prefer_skills and order.key!="water" and order.step<0 and tick-order.posted<7 \
		and w.role!=order.role and (not use_duties or order.lead!=w.id)

func _bid(w: Dictionary, order: Dictionary) -> Array:
	var walk := distance(w.pos,order.point,w.pace)
	var loaded: bool = not order.to.is_empty()
	if loaded: walk += distance(order.point,order.to,(w.pace*3)>>2)
	var duration: int = walk+order.time+2*int(order.step>=0 or order.has("roof"))+2*int(loaded)
	# Finish an accepted short assignment. Do not start one that would
	# take us more than one cadence past a service threshold.
	if crosses_bedtime(w,tick+duration) or not Visits.clear_through(w.person,tick,tick+maxi(0,duration-Config.CADENCE)):
		return []
	var skill := 0
	if prefer_skills: skill = 22 if w.role==order.role else (9 if w.second==order.role else 0)
	if _first_call(w,order):
		return []
	var duty := 21 if use_duties and order.lead==w.id else 0
	var urgent := 16 if order.step>=0 else 0
	var repeat_cost := mini(12,w.streak*4) if w.last_job==order.key else 0
	@warning_ignore("integer_division")
	var fairness := mini(16,(tick-w.last_work)/4)
	var score: int = 30+tick-order.posted+urgent+skill+duty+fairness-walk-repeat_cost
	# Lexicographic order. Water first, then highest score, oldest order,
	# longest since productive work, and stable order and villager IDs.
	return [int(order.key!="water"),-score,order.posted,w.last_work,order.id,w.id,skill,duty,walk]

func _order_bids(bids: Array) -> void:
	bids.sort()

func _work() -> void:
	var bids := []
	for w: Dictionary in people.values():
		if not w.free or not w.due.is_empty() or off_shift(w,tick): continue
		for o: Dictionary in yard.pending.values():
			if not yard.available(o,tick):
				w.denied = "Work point occupied"
				continue
			var bid := _bid(w,o)
			if not bid.is_empty(): bids.append(bid)
			elif _first_call(w,o):
				w.denied = "Lead or specialist has first call"
			else: w.denied = "Keeping time for food or rest"
	_order_bids(bids)
	# Resolve the sorted bids once per point. A losing worker can still
	# take another job this tick. Conflicts count bids, not idle seconds.
	var chosen := {}
	for bid: Array in bids:
		var w: Dictionary = people[bid[5]]
		if not w.free: continue
		var o: Dictionary = yard.offers[bid[4]-1]
		if chosen.has(o.key):
			w.denied = "Another worker got the site"
			conflicts.append([tick,w.id,o.id,chosen[o.key],-bid[1]])
			continue
		chosen[o.key] = w.id
		var why := "Cover for "+str(people[o.lead].name)
		if bid[7]: why = "My household duty"
		elif bid[6]: why = "My trade" if bid[6]==22 else "My second skill"
		if o.parent:
			var previous: int = yard.offers[o.parent-1].worker
			if previous!=w.id: why += " after "+str(people[previous].name)
			else: why = "Continue my previous job"
		var e := _event(w,o.key,why)
		e.order = o.id
		e.bid = bid
		if o.step>=0 or o.has("roof"): _step(e,"reply",2)
		_walk(w,e,o.point)
		if not o.to.is_empty():
			_step(e,"load",2)
			_walk(w,e,o.to,true)
		_step(e,"work",o.time)
		_book(w,e)
		yard.book(o,w.id,e.end)

func advance() -> void:
	if finished: return
	if tick>0 and tick%Config.CADENCE==0:
		for w: Dictionary in people.values():
			for key in Config.DRIFT:
				w.person.needs[key] = mini(10000,w.person.needs[key]+Config.DRIFT[key])
	for w: Dictionary in people.values(): _update(w)
	if tick==LENGTH:
		finished = true
		return
	yard.release(tick)
	_serve()
	for w in people.values(): _bedtime(w)
	_work()
	_social()
	for w: Dictionary in people.values():
		if w.free: _idle(w,w.denied if w.denied!="" else "No open task or mutual visit")
	tick += 1

func simulate() -> void:
	while not finished: advance()
