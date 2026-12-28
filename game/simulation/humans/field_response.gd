extends RefCounted
## The field leg of SettlementRoutine. One access point and one place
## per field. No private knowledge crosses from one actor to another.
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Local = preload("res://simulation/humans/local_witnesses.gd")
const POND := [-1260,480]
const RANGE_CM := 1750
const PICKUP := 4
const DELIVERY := 10
const TEND := 2
const CADENCE := 12

static func sites() -> Array:
	var layout := []
	for center: Vector2i in Spell.CENTRES:
		layout.append({"site_type":"field","center_x_cm":center.x*Spell.CELL_CM,
			"center_z_cm":center.y*Spell.CELL_CM,"radius_cm":1100,"tags":[]})
	layout.append({"site_type":"water","center_x_cm":POND[0],"center_z_cm":POND[1],"radius_cm":200,"tags":[]})
	layout.append({"site_type":"wilderness","center_x_cm":-4500,"center_z_cm":0,"radius_cm":600,"tags":[]})
	return layout

static func offer(world: RefCounted, provider: RefCounted, ids: Array, view: Dictionary) -> void:
	var s: Dictionary = world.spell
	var r: Dictionary = s.response
	var layout: Array = view.spatial.sites
	# Every offer reads the same field state. Check each encountered plot
	# once, even when several people remember it.
	var opportunities := {}
	for id: int in ids:
		var v: Dictionary = view.roster[id]
		var p: Dictionary = view.presence[id]
		if not v.alive or p.state!="stationary" or not p.site_id: continue
		for key: int in v.memory_ids:
			var m: Dictionary = world.humans.read("memories",key)
			var facts: Dictionary = m.encoded_facts
			if facts.get("sight")!="wilting": continue
			var plot := Local.Readings.PLACES.find(facts.place)
			var field: Dictionary = layout[12+plot]
			var dx: int = p.x_cm-field.center_x_cm
			var dz: int = p.z_cm-field.center_z_cm
			if dx*dx+dz*dz>RANGE_CM*RANGE_CM: continue
			if not opportunities.has(plot):
				var fetch: bool = r.free>0 and plot not in r.irrigated and not Spell.workable(s,plot,true).is_empty()
				opportunities[plot] = "fetch_water" if fetch else "tend_crops" if not Spell.workable(s,plot,false).is_empty() else ""
			if opportunities[plot]=="": continue
			var c: Dictionary = provider.context_for(id)
			c.field={"action":opportunities[plot],"site":field.site_id,"evidence":m.interpretation_event_id}
			provider.supply(id,c)
			break

static func record(ledger: RefCounted, tick: int, j: Dictionary, p: Dictionary, phase: String, delta := {}, reason := "") -> bool:
	var parents := [j.decision]
	if j.anchor: parents.append(j.anchor)
	var id: int = ledger.record_event({"event_type":"human.field_"+phase,"tick":tick,
		"source_system":"human.routine","initiating_command":j.action,"actors":[j.actor],"targets":[j.site],
		"location":Spell.Targets.position(p),"facts":{"plot":j.plot,"phase":phase,"reason":reason,"decision":j.decision},
		"parent_event_ids":parents,"state_deltas":delta,"importance":"notable","retention_policy":"full","tags":["human","routine"]})
	if id==0: return false
	j.phase=phase
	j.anchor=id
	j.reason=reason
	return true

static func reserve(world: RefCounted, ledger: RefCounted, ids: Array) -> bool:
	var t: int = world.clock.tick()
	var r: Dictionary = world.spell.response
	var layout: Array = world.spatial.snapshot().sites
	var taken := []
	r.trips=[]
	for id: int in ids:
		var intent: Variant = world.humans.read("villagers",id).current_intent
		if intent==null or intent.start_tick!=t or intent.action_key not in ["fetch_water","tend_crops"]: continue
		var field := Spell.Targets.find(layout,intent.target_id,"site_id")
		var plot := layout.find(field)-12
		if plot<0 or plot>=3: return false
		var p: Dictionary = world.spatial.read("presences",id)
		var water: bool = intent.action_key=="fetch_water"
		var j := {"actor":id,"action":intent.action_key,"decision":intent.decision_event_id,"start":t,
			"site":field.site_id,"plot":plot,"home":p.site_id,"origin":[p.x_cm,p.z_cm],"anchor":0,
			"goal":[field.center_x_cm,field.center_z_cm+(-700 if plot==1 else 700)],
			"effect":t+(DELIVERY if water else TEND),"end":t+CADENCE}
		if world.spell.profile=="village":
			j.village=true
			if not water and plot!=1: j.goal[1]=-1800
		r.trips.append(j)
		if field.site_id in taken or (water and (r.free==0 or r.held>0)):
			var reason := "Last load claimed" if water and r.free==0 else "Place taken"
			if not record(ledger,t,j,p,"blocked",{},reason): return false
			continue
		taken.append(field.site_id)
		if water:
			r.free-=1
			r.held+=1
		if not record(ledger,t,j,p,"reserved",{"free":-1,"held":1} if water else {}): return false
	return true

static func waypoint(j: Dictionary, age: int, pond: int) -> Dictionary:
	if j.get("village",false): return village_point(j,age,pond)
	var duration: int = j.effect-j.start
	var a: Array = j.origin
	var b: Array = j.goal
	var elapsed := age
	var site: int = j.site
	if j.has("turn") and age>j.turn:
		a=j.back
		b=j.origin
		elapsed-=j.turn
		duration=CADENCE-j.turn
		site=j.home
	elif age>duration:
		a=j.goal
		b=j.origin
		elapsed-=duration
		duration=CADENCE-duration
		site=j.home
	elif j.action=="fetch_water":
		if age<=PICKUP:
			b=POND
			duration=PICKUP
			site=pond
		else:
			a=POND
			elapsed-=PICKUP
			duration-=PICKUP
	@warning_ignore("integer_division")
	var x: int = a[0]+(b[0]-a[0])*elapsed/duration
	@warning_ignore("integer_division")
	var z: int = a[1]+(b[1]-a[1])*elapsed/duration
	return {"x_cm":x,"z_cm":z,"state":"stationary" if elapsed==duration or age==0 else "walking",
		"site_id":j.home if age==0 else (site if elapsed==duration else 0)}

static func live(j: Dictionary, v: Dictionary, ledger: RefCounted) -> bool:
	var intent: Variant = v.current_intent
	if not v.alive or not intent is Dictionary: return false
	for key in ["actor","decision","site","plot","home","start","effect","end","anchor"]:
		if not j.get(key) is int: return false
	var e: Dictionary = ledger.event(j.decision)
	return v.id==j.actor and intent.status=="active" and intent.action_key==j.action and intent.target_id==j.site \
		and intent.start_tick==j.start and intent.planned_end_tick==j.end and intent.decision_event_id==j.decision \
		and e.get("event_type")=="human.decision" and e.actors==[j.actor] and e.tick==j.start \
		and e.facts.selected_action==j.action and e.facts.selected_target==j.site

static func progress(world: RefCounted, ledger: RefCounted) -> bool:
	var t: int = world.clock.tick()
	var s: Dictionary = world.spell
	var r: Dictionary = s.response
	for j: Dictionary in r.trips:
		if j.phase in ["blocked","home"]: continue
		if not j.anchor is int or ledger.event(j.anchor).get("tick",t)>=t: return false
		for key in ["actor","decision","site","plot","home","start","effect","end"]:
			if not j.get(key) is int: return false
		if j.plot<0 or j.plot>=3 or j.end!=j.start+CADENCE: return false
		if j.effect!=j.start+(DELIVERY if j.action=="fetch_water" else TEND): return false
		var space: Dictionary = world.spatial.snapshot()
		var pond: int = space.sites[15].site_id
		var p := Spell.Targets.find(space.presences,j.actor)
		var age: int = t-j.start
		var prev := waypoint(j,age-1,pond)
		if age<1 or age>CADENCE or p.is_empty() or not prev.keys().all(func(k):return p[k]==prev[k]): return false
		var water: bool = j.action=="fetch_water"
		var active: bool = j.phase in ["reserved","pickup"]
		if active and not live(j,world.humans.read("villagers",j.actor),ledger):
			if not cancel(ledger,t,j,p,r,"Intent changed",age-1): return false
		var next := waypoint(j,age,pond)
		p.merge(next,true)
		world.spatial.restore_validated(space)
		if t==j.end:
			if not record(ledger,t,j,p,"home"): return false
			continue
		if j.phase in ["cancelled","completed"]: continue
		if water and age==PICKUP:
			if j.phase!="reserved" or r.held!=1 or p.site_id!=pond: return false
			if Spell.workable(s,j.plot,true).is_empty():
				if not cancel(ledger,t,j,p,r,"No dry beds"): return false
				continue
			r.held-=1
			r.carried+=1
			if not record(ledger,t,j,p,"pickup",{"held":-1,"carried":1}): return false
		if t!=j.effect: continue
		if p.site_id!=j.site or space.sites[12+j.plot].site_id!=j.site: return false
		if water and j.phase!="pickup": return false
		var work := Spell.new(s,t,ledger.next_id())
		if not work.labor(j,p):
			if not cancel(ledger,t,j,p,r,"No eligible beds"): return false
			continue
		for draft: Dictionary in work.drafts:
			if not ledger.record_event(draft): return false
		if not Local.deliver(world,ledger,work.first_id): return false
		j.anchor=work.first_id
		j.phase="completed"
	return r.free+r.held+r.carried+r.delivered==Spell.WATER_UNITS

static func cancel(ledger: RefCounted, t: int, j: Dictionary, p: Dictionary, r: Dictionary, reason: String, turn := -1) -> bool:
	var delta := {}
	if j.action=="fetch_water":
		var key := "carried" if j.phase=="pickup" else "held"
		if r[key]!=1: return false
		r[key]-=1
		r.free+=1
		delta[key]=-1
		delta.free=1
	j.turn=t-j.start if turn<0 else turn
	j.back=[p.x_cm,p.z_cm]
	return record(ledger,t,j,p,"cancelled",delta,reason)

# Follow the open row ends, along the south or north lip of the plots.
# The central stones stay between the two traversals. Use the same steps
# in reverse on a pickup cancellation so the return cannot cut the fence.
static func village_point(j: Dictionary, age: int, pond: int) -> Dictionary:
	var a: Array=j.origin
	var b: Array=j.goal
	var x: int=a[0]
	var apron := [x,-145]
	var gate := [-1100,-145]
	var route: Array
	var water: bool=j.action=="fetch_water"
	if water:
		var out: Array=[a,apron,[(x+gate[0])/2,-145],gate,POND]
		var back: Array=apron
		if j.plot==1:
			var bank := -950 if x<0 else 960
			var end: Array=[bank,150]
			out=[a,[bank,1460],end,[-1050,150],POND]
			back=end
		if j.get("turn",-1)==PICKUP:
			route=out.duplicate()
			for i in range(4,0,-1):
				route.append([(out[i][0]+out[i-1][0])/2,(out[i][1]+out[i-1][1])/2])
				route.append(out[i-1])
		else:
			var ford: Array=[-1100,150] if j.plot==1 else gate
			var span: int=b[0]-ford[0]
			route=out+[ford,[ford[0]+span/3,ford[1]],[ford[0]+2*span/3,ford[1]],[b[0],ford[1]],b,b,back,a]
	else:
		var turn: Array=[x,-1820] if j.plot!=1 else [signi(x)*960,150]
		route=[a,turn,b,b]
		for i in range(1,10):
			var start: Array=b if i<=4 else turn
			var end: Array=turn if i<=4 else a
			var n: int=i if i<=4 else i-4
			var length:=4 if i<=4 else 5
			route.append([start[0]+(end[0]-start[0])*n/length,start[1]+(end[1]-start[1])*n/length])
	var at: Array=route[clampi(age,0,CADENCE)]
	var site: int=j.home if age in [0,12] else pond if at==POND else j.site if at==b else 0
	return {"x_cm":at[0],"z_cm":at[1],"state":"stationary" if site else "walking","site_id":site}
