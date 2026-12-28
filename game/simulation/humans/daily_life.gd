extends RefCounted
## Daily work for revision 8 only. All leases expire within one maintenance interval.
const Config = preload("res://simulation/humans/human_config.gd")
const PRESSURE := {"eat":"hunger_bps","rest":"energy_bps","set_table":"hunger_bps","socialize":"social_bps"}
const RELIEF := {"eat":1200,"rest":1000,"socialize":60}

static func rank_for(v: Dictionary, action: String, daily: Dictionary, window: int) -> Array:
	var last: Dictionary=daily.last.get(str(v.id),{})
	var pressure: int=v.needs[PRESSURE[action]]
	return [last.get(action,-1),-pressure,posmod(v.name_seed-3*window,10),v.id]

static func willing(v: Dictionary, action: String) -> bool:
	if v.current_intent!=null and v.current_intent.action_key==action and action!="socialize": return false
	return v.needs[PRESSURE[action]]>=(800 if action=="rest" else 1000)

# The ordinary offers are made after provenanced work and speech have first refusal.
static func offer(world: RefCounted, provider: RefCounted, view: Dictionary) -> void:
	var daily: Dictionary=world.spell.daily
	daily.denied={}
	# Local field memories have already been checked. Allocate finite paths
	# after the story offers are known. Keep a non-speaking worker available
	# when one exists, then prefer the shortest approach to the row end.
	var requests := []
	for v: Dictionary in view.roster.values():
		var c: Dictionary=provider.context_for(v.id)
		if not c.has("field") or c.field.action not in ["fetch_water","tend_crops"]: continue
		var site: int=c.field.site
		var old: Variant=v.current_intent
		if old==null or old.target_id!=site or old.action_key!=c.field.action:
			var index: int=view.spatial.sites.find_custom(func(row):return row.site_id==site)
			var dx: int=view.presence[v.id].x_cm-view.spatial.sites[index].center_x_cm
			requests.append([int(c.social_partner_id!=0),absi(dx),site,v.id,c.field])
		c.erase("field")
		provider.supply(v.id,c)
	requests.sort()
	var assigned := {}
	var carrier := false
	for row: Array in requests:
		if assigned.has(row[2]) or (carrier and row[4].action=="fetch_water"): continue
		var c: Dictionary=provider.context_for(row[3])
		c.field=row[4]
		provider.supply(row[3],c)
		assigned[row[2]]=true
		if row[4].action=="fetch_water": carrier=true
	@warning_ignore("integer_division")
	var window: int=world.clock.tick()/Config.CADENCE
	for h in 4:
		var home: int=view.spatial.sites[h].site_id
		var table: int=view.spatial.sites[4+2*h].site_id
		var free := []
		for v: Dictionary in view.roster.values():
			var p: Dictionary=view.presence[v.id]
			var c: Dictionary=provider.context_for(v.id)
			if not v.alive or p.site_id!=home or p.state!="stationary" or c.has("field") or c.social_partner_id: continue
			free.append(v)
		var extra: bool=daily.ready.has(str(table))
		# Alternate which need gets first choice of the remaining places.
		var order:=["eat","rest"] if (window+h)%2==0 else ["rest","eat"]
		for action: String in order+["set_table"]:
			if action=="set_table" and extra: continue
			var queue := []
			for v: Dictionary in free:
				if willing(v,action) and (action!="set_table" or daily.denied.get(str(v.id))=="eat"): queue.append(rank_for(v,action,daily,window+h))
			queue.sort()
			var capacity := 2+int(action=="eat" and extra)
			if action=="set_table": capacity=1
			for rank in queue:
				var id: int=rank[-1]
				if capacity==0:
					if action!="set_table": daily.denied[str(id)]=action
					continue
				var c: Dictionary=provider.context_for(id)
				match action:
					"eat": c.food_available=true
					"rest": c.rest_available=true
					"set_table":
						if not daily.denied.has(str(id)): continue
						# The household registration establishes the shared table.
						c.field={"action":action,"site":table,"evidence":2+h*11}
				provider.supply(id,c)
				free.erase(view.roster[id])
				daily.denied.erase(str(id))
				capacity-=1
		company(provider,view,free,daily,window)

# Two neighbors may meet in their shared commons. Never assign the listener
# of a claim to an ordinary visit. Prefer an overlooked neighbor and leave
# two windows before the same pair meets again.
static func company(provider: RefCounted, view: Dictionary, free: Array, daily: Dictionary, window: int) -> void:
	var queue := []
	var t:=window*Config.CADENCE
	for v: Dictionary in free:
		if not willing(v,"socialize"): continue
		var rank:=rank_for(v,"socialize",daily,window)
		rank[1]-=v.traits.sociability
		queue.append(rank)
	queue.sort()
	var count:=0
	while not queue.is_empty() and count<3:
		var a: int=queue.pop_front()[-1]
		var p: Dictionary=view.presence[a]
		for row: Array in queue:
			var b: int=row[-1]
			var q: Dictionary=view.presence[b]
			if p.z_cm!=q.z_cm or absi(p.x_cm-q.x_cm)!=500: continue
			var previous: int=daily.partners.get(pair_key(a,b),-36)
			if t-previous<36: continue
			if [a,b].any(func(id):
				var old: Variant=view.roster[id].current_intent
				return old!=null and old.action_key=="socialize" and old.target_id in [a,b]
			): continue
			for id in [a,b]:
				var c: Dictionary=provider.context_for(id)
				c.social_partner_id=b if id==a else a
				provider.supply(id,c)
				daily.denied.erase(str(id))
			queue.erase(row)
			count+=1
			break

static func pair_key(a: int,b: int) -> String:
	return "%d/%d"%[mini(a,b),maxi(a,b)]

static func destination(site: Dictionary, action: String, seat: int) -> Array:
	var x: int=site.center_x_cm
	var z: int=site.center_z_cm
	if action=="set_table": return [x,z-signi(z)*200]
	if action=="eat": return [x+signi(x)*110,z+[-150,150,0][seat]]
	return [x+[-95,95][seat],z]

static func live(v: Dictionary, j: Dictionary, ledger: RefCounted) -> bool:
	var intent: Variant=v.get("current_intent")
	if not v.alive or not intent is Dictionary or intent.status!="active": return false
	for k in ["actor","decision","start","depart","arrival","effect","finish","end","home","site","seat","target","anchor"]:
		if not j.get(k) is int: return false
	var e: Dictionary=ledger.event(j.decision)
	return v.id==j.actor and intent.action_key==j.action and intent.decision_event_id==j.decision \
		and intent.target_id==j.target and intent.start_tick==j.start and intent.planned_end_tick==j.end \
		and j.end==j.start+Config.CADENCE and e.get("actors")==[j.actor] and e.tick==j.start \
		and e.event_type=="human.decision" and e.facts.selected_action==j.action and e.facts.selected_target==j.target

static func reserve(world: RefCounted, ledger: RefCounted, ids: Array) -> bool:
	var s: Dictionary=world.spell
	var t: int=world.clock.tick()
	var space: Dictionary=world.spatial.snapshot()
	var used := {}
	var reports := {}
	for e: Dictionary in ledger.claims():
		if e.tick==t:
			reports[e.actors[0]]=true
			reports[e.targets[0]]=true
	if not s.jobs.is_empty(): return false
	for id: int in ids:
		var v: Dictionary=world.humans.read("villagers",id)
		var intent: Variant=v.current_intent
		if intent==null or intent.start_tick!=t or intent.action_key not in PRESSURE or reports.has(id): continue
		var p: Dictionary=world.spatial.read("presences",id)
		var h: int=space.sites.find_custom(func(row):return row.site_id==p.site_id)
		if h<0 or h>=4 or p.state!="stationary": return false
		var action: String=intent.action_key
		if action=="socialize":
			var other: Dictionary=world.humans.read("villagers",intent.target_id)
			var reply: Variant=other.current_intent
			if reply==null or reply.start_tick!=t or reply.action_key!="socialize" or reply.target_id!=id: continue
			var q: Dictionary=world.spatial.read("presences",other.id)
			if q.site_id!=p.site_id or q.state!="stationary" or p.z_cm!=q.z_cm or absi(p.x_cm-q.x_cm)!=500: return false
			var wait: int=(mini(id,other.id)+h)%3
			var duration: int=5+(v.traits.sociability+other.traits.sociability)/3700
			var meet: int=t+2+wait
			var goal: Array=[p.x_cm+signi(q.x_cm-p.x_cm)*140,p.z_cm]
			if p.z_cm==-1550: goal[1]=-1810
			var visit := {"actor":id,"decision":intent.decision_event_id,"action":action,"target":other.id,
				"start":t,"end":t+12,"depart":t+wait,"arrival":meet,"effect":mini(t+10,meet+duration),
				"finish":mini(t+10,meet+duration)+2,"home":p.site_id,"site":p.site_id,"seat":0,
				"origin":[p.x_cm,p.z_cm],"goal":goal,"anchor":0,"phase":"reserved"}
			if not live(v,visit,ledger) or not clear(space,id,goal): return false
			s.jobs.append(visit)
			continue
		var site: Dictionary=space.sites[4+2*h+int(action=="rest")]
		var key := str(site.site_id)+action
		var seat: int=used.get(key,0)
		var ready: bool=s.daily.ready.has(str(site.site_id))
		if action=="set_table":
			if ready or seat or intent.target_id!=site.site_id: return false
		elif seat>=2+int(action=="eat" and ready): return false
		used[key]=seat+1
		var goal := destination(site,action,seat)
		if not clear(space,id,goal): return false
		var delay: int=(v.name_seed+h+(t/12))%3
		# A longer crossing starts sooner. A free place can be used for a
		# slower meal or longer rest by someone with a stronger need.
		if absi(p.x_cm)>=3000: delay=mini(delay,1)
		var service: int=2+mini(2-delay,v.needs[PRESSURE[action]]/950)
		var j := {"actor":id,"decision":intent.decision_event_id,"action":action,"target":intent.target_id,
			"start":t,"end":t+12,"depart":t+delay,"arrival":t+4+delay,"effect":t+4+service+delay,
			"finish":t+8+service+delay,"home":p.site_id,"site":site.site_id,"seat":seat,
			"origin":[p.x_cm,p.z_cm],"goal":goal,"anchor":0,"phase":"reserved"}
		if not live(v,j,ledger): return false
		s.jobs.append(j)
	return true

static func clear(space: Dictionary, id: int, goal: Array) -> bool:
	for p: Dictionary in space.presences:
		if p.entity_id!=id and [p.x_cm,p.z_cm]==goal: return false
	return true

static func waypoint(j: Dictionary, t: int) -> Dictionary:
	var a: Array=j.origin
	var b: Array=j.goal
	if j.action=="socialize":
		var step:=clampi(mini(t-j.depart,j.finish-t),0,2)
		return {"x_cm":a[0]+(b[0]-a[0])*step/2,"z_cm":a[1]+(b[1]-a[1])*step/2,
			"site_id":0 if step==1 else j.home,"state":"walking" if step==1 else "stationary"}
	var lane: int=signi(a[1])*(2630+65*j.seat if absi(a[1])>2200 else 1820)
	var first := [a[0],lane]
	# Walk the clear strip between the cottage walls and the crop boundary.
	var approach: int=signi(b[0])*1100 if j.action!="rest" else b[0]
	# Leave the standing row diagonally where the first strip is open.
	var lead := mini(520,maxi(0,absi(a[0])-absi(approach))/3)
	if a[1]==-1550 and absi(a[0])==3000: lead=0
	first[0]-=signi(a[0])*lead
	var last := [approach,lane]
	var middle := [(first[0]+approach)/2,lane]
	if j.action=="set_table" and absi(a[1])>2200:
		last=[approach,signi(b[1])*2300]
	var path := [a,first,middle,last,b]
	var at: Array=path[clampi(t-j.depart,0,4)]
	if t>j.effect: at=path[clampi(j.finish-t,0,4)]
	var site: int=j.home if t<=j.depart or t>=j.finish else j.site if t>=j.arrival and t<=j.effect else 0
	return {"x_cm":at[0],"z_cm":at[1],"site_id":site,"state":"stationary" if site else "walking"}

static func apply(world: RefCounted, ledger: RefCounted, maintenance: RefCounted, j: Dictionary, p: Dictionary) -> bool:
	var daily: Dictionary=world.spell.daily
	var key := str(j.site)
	var parents := [j.decision]
	var delta := {}
	var v: Dictionary=world.humans.read("villagers",j.actor)
	var after := v.duplicate(true)
	if j.action=="set_table":
		if daily.ready.has(key): return false
		delta.extra_place=1
	else:
		var need: String=PRESSURE[j.action]
		after.needs[need]=maxi(0,v.needs[need]-RELIEF[j.action])
		delta[need]={"before":v.needs[need],"after":after.needs[need]}
		if j.seat==2:
			if not daily.ready.has(key): return false
			parents.append(daily.ready[key])
			delta.extra_place=-1
	var id: int=ledger.record_event({"source_system":"human.routine","event_type":"human.task_completed",
		"initiating_command":"daily_routine","tick":j.effect,"actors":[j.actor],"targets":[j.site],
		"parent_event_ids":parents,"location":{"x_cm":p.x_cm,"z_cm":p.z_cm},
		"facts":{"action":j.action,"home":j.home,"seat":j.seat,"decision":j.decision,"arrival":j.arrival,"depart":j.depart},
		"state_deltas":delta,"importance":"notable","retention_policy":"full","tags":["human","routine"]})
	if not id or not maintenance.thresholds(world,ledger,v,after,[id]): return false
	if j.action=="set_table": daily.ready[key]=id
	elif j.seat==2: daily.ready.erase(key)
	world.humans.replace_villager(after)
	if not daily.last.has(str(j.actor)): daily.last[str(j.actor)]={}
	daily.last[str(j.actor)][j.action]=j.start
	j.anchor=id
	j.phase="completed"
	return true

static func exchange(world: RefCounted,ledger: RefCounted,maintenance: RefCounted,j: Dictionary,other: Dictionary) -> bool:
	if j.actor>j.target: return other.phase=="completed" and other.anchor==j.anchor
	var daily: Dictionary=world.spell.daily
	var change := {}
	var people := []
	for job: Dictionary in [j,other]:
		var v: Dictionary=world.humans.read("villagers",job.actor)
		if not live(v,job,ledger) or job.phase!="arrived" or job.anchor or job.effect!=world.clock.tick(): return false
		var after:=v.duplicate(true)
		after.needs.social_bps=maxi(0,v.needs.social_bps-RELIEF.socialize)
		change[str(v.id)]={"before":v.needs.social_bps,"after":after.needs.social_bps}
		people.append([v,after])
	var id: int=ledger.record_event({"source_system":"human.routine","event_type":"human.visit_completed",
		"initiating_command":"daily_routine","tick":j.effect,"actors":[j.actor,j.target],"targets":[j.home],
		"parent_event_ids":[j.decision,other.decision],"location":{"x_cm":j.goal[0],"z_cm":j.goal[1]},
		"facts":{"home":j.home,"action":"socialize","arrival":j.arrival},"state_deltas":change,
		"importance":"notable","retention_policy":"full","tags":["human","routine"]})
	if not id: return false
	for pair: Array in people:
		if not maintenance.thresholds(world,ledger,pair[0],pair[1],[id]): return false
		world.humans.replace_villager(pair[1])
		var key:=str(pair[0].id)
		if not daily.last.has(key): daily.last[key]={}
		daily.last[key].socialize=j.start
	daily.partners[pair_key(j.actor,j.target)]=j.start
	for job: Dictionary in [j,other]:
		job.anchor=id
		job.phase="completed"
	return true

static func progress(world: RefCounted, ledger: RefCounted, maintenance: RefCounted) -> bool:
	var t: int=world.clock.tick()
	var space: Dictionary=world.spatial.snapshot()
	var by_id := {}
	for j: Dictionary in world.spell.jobs:
		if by_id.has(j.actor): return false
		by_id[j.actor]=j
	for j: Dictionary in world.spell.jobs:
		if j.phase in ["home","cancelled"]: continue
		var v: Dictionary=world.humans.read("villagers",j.actor)
		if t<=j.start or t>j.finish: return false
		var index: int=space.presences.find_custom(func(row):return row.entity_id==j.actor)
		if index<0: return false
		var p: Dictionary=space.presences[index]
		var prev:=waypoint(j,t-1)
		var intact: bool=prev.keys().all(func(k):return p[k]==prev[k])
		if t<=j.effect and j.anchor!=0: return false
		if t<=j.effect and j.action!="socialize":
			var n: int=space.sites.find_custom(func(row):return row.site_id==j.site)
			if n<4 or n>=12 or destination(space.sites[n],j.action,j.seat)!=j.goal: return false
		if not intact or (t<=j.effect and (not live(v,j,ledger) or not clear(space,j.actor,j.goal))):
			if t>j.effect: return false
			if not interrupt(ledger,t,j,p): return false
			if j.action=="socialize":
				var partner: Dictionary=by_id.get(j.target,{})
				if partner.get("target")!=j.actor: return false
				var k: int=space.presences.find_custom(func(row):return row.entity_id==j.target)
				if k<0 or not interrupt(ledger,t,partner,space.presences[k]): return false
			continue
		p.merge(waypoint(j,t),true)
		if t==j.finish: j.phase="home"
		elif t>j.effect: j.phase="returning"
		elif t==j.effect:
			if j.phase!="arrived" or p.site_id!=j.site: return false
			if j.action!="socialize" and not apply(world,ledger,maintenance,j,p): return false
		elif t>=j.arrival: j.phase="arrived"
		elif t>j.depart: j.phase="departed"
	for j: Dictionary in world.spell.jobs:
		if j.action!="socialize" or j.effect!=t or j.phase=="cancelled": continue
		var other: Dictionary=by_id.get(j.target,{})
		if other.get("target")!=j.actor or other.action!="socialize" or other.home!=j.home: return false
		if not exchange(world,ledger,maintenance,j,other): return false
	world.spatial.restore_validated(space)
	return true

# No player action changes a household intent mid-trip. If a valid worker
# withdraws, end the lease at the actual point. Never grant remote relief.
static func interrupt(ledger: RefCounted,t: int,j: Dictionary,p: Dictionary) -> bool:
	if j.anchor: return false
	p.state="stationary"
	j.phase="cancelled"
	j.anchor=ledger.record_event({"source_system":"human.routine","event_type":"human.task_cancelled",
		"initiating_command":"daily_routine","tick":t,"actors":[j.actor],"targets":[j.site],
		"parent_event_ids":[j.decision],"location":{"x_cm":p.x_cm,"z_cm":p.z_cm},
		"facts":{"action":j.action,"reason":"Interrupted"},"state_deltas":{},"importance":"notable",
		"retention_policy":"full","tags":["human","routine"]})
	return j.anchor>0
