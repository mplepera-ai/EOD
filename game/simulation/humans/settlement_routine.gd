extends RefCounted
## One bounded service window per household. All times are absolute simulation ticks.
const Daily = preload("res://simulation/humans/daily_life.gd")
const Focus = preload("res://simulation/humans/sacred_focus.gd")
const Response = preload("res://simulation/humans/field_response.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const Stories = preload("res://simulation/humans/story_exchange.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Local = preload("res://simulation/humans/local_witnesses.gd")
const SOURCE := "human.routine"
const NEED := {"eat":"hunger_bps","rest":"energy_bps"}
const RELIEF := {"eat":1200,"rest":1000}
const COMMONS := [Vector2i(-2500,-2200),Vector2i(2500,-2200),Vector2i(-2500,2200),Vector2i(2500,2200)]

static func sites() -> Array:
	var result := []
	for home: Vector2i in COMMONS:
		for action in ["eat","rest"]:
			result.append({"site_type":action,"center_x_cm":signi(home.x)*(820 if action=="eat" else 1500),
				"center_z_cm":signi(home.y)*(2250 if action=="eat" else 2140),"radius_cm":230,"tags":[]})
	return result

## The outer row has a short open path past the cottages. Need pressures,
## not an actor command, distinguish meal and rest choices.
static func on_lane(index: int) -> bool:
	var column := index%5
	var outer := (index%10<5)==(index<20)
	return outer and (column>=2 if index%20<10 else column<=2)

static func prepare(spec: Dictionary) -> void:
	var index: int = spec.name_seed
	if not on_lane(index): return
	var tired := index%5==2
	spec.needs.hunger_bps = 600 if tired else 2100
	spec.needs.energy_bps = 1900 if tired else 400

static func destination(spatial: Dictionary, home: int, action: String) -> Dictionary:
	for i in 4:
		if spatial.sites[i].site_id==home and NEED.has(action):
			return spatial.sites[4+i*2+(0 if action=="eat" else 1)]
	return {}

static func available(spatial: Dictionary, home: Variant, site: Variant, action: String, tick: Variant, continuous := false) -> bool:
	if not home is int or not site is int or not tick is int or tick<0 or (not continuous and tick>=Spell.DURATION) or tick%24>=12: return false
	var d := destination(spatial,home,action)
	return not d.is_empty() and d.site_id==site and d.site_type==action and d.radius_cm>0

# Read once per fork after travel. All offers precede decisions. Never retain
# this detached view across a mutation of positions or villagers.
static func observations(world: RefCounted, ids: Array) -> Dictionary:
	var spatial: Dictionary = world.spatial.snapshot()
	var by_id := {}
	for p: Dictionary in spatial.presences: by_id[p.entity_id] = p
	var roster := {}
	for id: int in ids: roster[id] = world.humans.read("villagers",id)
	return {"spatial":spatial,"presence":by_id,"roster":roster}

static func offers(world: RefCounted, ids: Array, view: Dictionary) -> RefCounted:
	var provider := Context.new()
	if world.spell.profile=="village": return provider
	var spatial: Dictionary = view.spatial
	for id: int in ids:
		var v: Dictionary = view.roster[id]
		if not v.alive or not on_lane(v.name_seed): continue
		var p: Dictionary = view.presence[id]
		if p.state!="stationary": continue
		var c := Context.empty()
		for action in NEED:
			var d := destination(spatial,p.site_id,action)
			var key := "food_available" if action=="eat" else "rest_available"
			c[key] = available(spatial,p.site_id,d.get("site_id"),action,world.clock.tick(),world.spell.profile in ["drought","focus","village"])
		provider.supply(id,c)
	return provider

static func matching(v: Dictionary, job: Dictionary, tick: Variant) -> bool:
	var intent: Variant = v.current_intent
	if not tick is int or not v.alive or not intent is Dictionary or intent.status!="active": return false
	for field in ["actor","decision","target","start","end","site","arrival","effect","depart"]:
		if not job.get(field) is int: return false
	for field in ["decision_event_id","target_id","start_tick","planned_end_tick"]:
		if not intent.get(field) is int: return false
	return job.actor==v.id and job.decision==intent.decision_event_id and job.action==intent.action_key \
		and job.action in NEED and job.target==0 and intent.target_id==job.target \
		and job.start==intent.start_tick and job.end==intent.planned_end_tick and job.end==job.start+Config.CADENCE \
		and job.depart==job.start+1 and job.arrival==job.start+6 and job.effect==job.start+8 \
		and tick>=job.start and tick<job.end

static func authorized(v: Dictionary, job: Dictionary, tick: Variant, ledger: RefCounted) -> bool:
	if not matching(v,job,tick): return false
	var decision: Dictionary = ledger.event(job.decision)
	return decision.get("event_type")=="human.decision" and decision.actors==[v.id] \
		and decision.tick==job.start and decision.facts.selected_action==job.action and decision.facts.selected_target==job.target

static func emit(ledger: RefCounted, j: Dictionary, tick: int, p: Dictionary, phase: String, delta := {}, reason := "") -> bool:
	var parents := [j.decision]
	if j.anchor: parents.append(j.anchor)
	var facts := {"decision":j.decision,"action":j.action,"target":j.target,"home":j.home,
		"site":j.site,"depart":j.depart,"arrival":j.arrival,"effect":j.effect,"end":j.end,
		"status":phase,"reason":reason}
	var id: int = ledger.record_event({"source_system":SOURCE,"event_type":"human.task_"+phase,
		"initiating_command":"daily_routine","tick":tick,"actors":[j.actor],"targets":[j.site],
		"parent_event_ids":parents,"location":{"x_cm":p.x_cm,"z_cm":p.z_cm},"facts":facts,
		"state_deltas":delta,"importance":"notable","retention_policy":"full","tags":["human","routine"]})
	if id==0: return false
	j.phase = phase
	j.reason = reason
	j.anchor = id
	return true

static func reserve(world: RefCounted, ledger: RefCounted, ids: Array) -> bool:
	if world.spell.profile=="village": return Daily.reserve(world,ledger,ids)
	var tick: int = world.clock.tick()
	var spatial: Dictionary = world.spatial.snapshot()
	var occupied := {}
	for p: Dictionary in spatial.presences:
		if p.site_id: occupied[p.site_id] = true
	var jobs: Array = world.spell.jobs
	for j: Dictionary in jobs:
		if j.phase not in ["blocked","cancelled","home"]: occupied[j.site] = true
	for id: int in ids:
		var v: Dictionary = world.humans.read("villagers",id)
		var intent: Variant = v.current_intent
		if intent==null or intent.start_tick!=tick or intent.action_key not in NEED: continue
		var p: Dictionary = world.spatial.read("presences",id)
		var d := destination(spatial,p.site_id,intent.action_key)
		if d.is_empty() or jobs.any(func(x):return x.actor==id): return false
		var j := {"actor":id,"decision":intent.decision_event_id,"action":intent.action_key,"target":intent.target_id,
			"start":tick,"end":intent.planned_end_tick,"depart":tick+1,"arrival":tick+6,"effect":tick+8,
			"home":p.site_id,"site":d.site_id,"origin":[p.x_cm,p.z_cm],"goal":[d.center_x_cm,d.center_z_cm],"anchor":0}
		if not authorized(v,j,tick,ledger): return false
		if occupied.has(j.site):
			if not emit(ledger,j,tick,p,"blocked",{},"place taken"): return false
		else:
			occupied[j.site] = true
			if not emit(ledger,j,tick,p,"reserved"): return false
		jobs.append(j)
	return true

static func travel(p: Dictionary, a: Array, b: Array, elapsed: int, duration: int, site: int) -> void:
	# Signed integer arithmetic. Arrival snaps exactly to the authored point.
	@warning_ignore("integer_division")
	p.x_cm = a[0]+(b[0]-a[0])*elapsed/duration
	@warning_ignore("integer_division")
	p.z_cm = a[1]+(b[1]-a[1])*elapsed/duration
	p.state = "stationary" if elapsed==duration else "walking"
	p.site_id = site if elapsed==duration else 0

static func progress(world: RefCounted, ledger: RefCounted, maintenance: RefCounted) -> bool:
	var tick: int = world.clock.tick()
	if world.spell.profile=="village": return Daily.progress(world,ledger,maintenance)
	# Reject a replayed boundary before examining the approach waypoint.
	# A person already seated is not an interrupted walker.
	for pending: Dictionary in world.spell.jobs:
		if pending.phase in ["blocked","cancelled","home"]: continue
		if not pending.anchor is int: return false
		var last: Dictionary = ledger.event(pending.anchor)
		if last.is_empty() or last.tick>=tick: return false
	var spatial: Dictionary = world.spatial.snapshot()
	for j: Dictionary in world.spell.jobs:
		if j.phase in ["blocked","cancelled","home"]: continue
		var v: Dictionary = world.humans.read("villagers",j.actor)
		var p: Dictionary = {}
		for row: Dictionary in spatial.presences:
			if row.entity_id==j.actor: p=row
		if p.is_empty(): return false
		if j.phase=="completed":
			if tick<=j.effect or tick>j.end: return false
			travel(p,j.goal,j.origin,tick-j.effect,j.end-j.effect,j.home)
			if tick==j.end and not emit(ledger,j,tick,p,"home"): return false
			continue
		var d := destination(spatial,j.home,j.action)
		if not authorized(v,j,tick,ledger) or d.is_empty() or d.site_id!=j.site or [d.center_x_cm,d.center_z_cm]!=j.goal:
			p.state="stationary"
			if not emit(ledger,j,tick,p,"cancelled",{},"intent or route changed"): return false
			continue
		var taken := false
		for other: Dictionary in spatial.presences:
			if other.entity_id!=j.actor and (other.site_id==j.site or [other.x_cm,other.z_cm]==j.goal): taken=true
		if taken:
			p.state="stationary"
			if not emit(ledger,j,tick,p,"cancelled",{},"place occupied"): return false
			continue
		if tick==j.depart:
			if j.phase!="reserved" or p.site_id!=j.home or [p.x_cm,p.z_cm]!=j.origin: return false
			if not emit(ledger,j,tick,p,"departed"): return false
		elif tick<=j.arrival:
			var previous := {}
			travel(previous,j.origin,j.goal,tick-j.depart-1,j.arrival-j.depart,j.site)
			if previous.x_cm!=p.x_cm or previous.z_cm!=p.z_cm or p.site_id!=0 or p.state!="walking":
				p.state="stationary"
				if not emit(ledger,j,tick,p,"cancelled",{},"trip interrupted"): return false
				continue
		if tick<=j.arrival:
			if j.phase!="departed": return false
			travel(p,j.origin,j.goal,tick-j.depart,j.arrival-j.depart,j.site)
			if tick==j.arrival and not emit(ledger,j,tick,p,"arrived"): return false
			continue
		if j.phase!="arrived" or tick>j.effect: return false
		if p.site_id!=j.site or [p.x_cm,p.z_cm]!=j.goal or p.state!="stationary":
			if not emit(ledger,j,tick,p,"cancelled",{},"left before service"): return false
			continue
		if tick!=j.effect: continue
		if not available(spatial,j.home,j.site,j.action,tick,world.spell.profile in ["drought","focus","village"]):
			if not emit(ledger,j,tick,p,"blocked",{},"service unavailable"): return false
			continue
		var key: String = NEED[j.action]
		var after := v.duplicate(true)
		after.needs[key] = maxi(0,v.needs[key]-RELIEF[j.action])
		var delta := {key:{"before":v.needs[key],"after":after.needs[key]}}
		if not emit(ledger,j,tick,p,"completed",delta): return false
		if not maintenance.thresholds(world,ledger,v,after,[j.anchor]): return false
		world.humans.replace_villager(after)
	world.spatial.restore_validated(spatial)
	return true

static func open(world: RefCounted, ledger: RefCounted) -> bool:
	var ids: Array = world.humans.ordered_villager_ids()
	var view := observations(world,ids)
	var provider := offers(world,ids,view)
	var maintenance := Maintenance.new()
	if world.spell.profile=="village": Daily.offer(world,provider,view)
	for id: int in ids:
		var v: Dictionary = world.humans.read("villagers",id)
		if world.spell.profile!="village" and not on_lane(v.name_seed): continue
		if not maintenance.decide(world,ledger,v,provider.context_for(id),[]): return false
		world.humans.replace_villager(v)
	return reserve(world,ledger,ids)

static func step(world: RefCounted, ledger: RefCounted, maintenance: RefCounted, ids: Array) -> bool:
	if not progress(world,ledger,maintenance): return false
	var drought: bool = world.spell.profile in ["drought","focus","village"]
	if drought and not Response.progress(world,ledger): return false
	var sacred: bool = world.spell.profile in ["focus","village"]
	if sacred and not Focus.progress(world,ledger): return false
	if world.clock.tick()%Config.CADENCE!=0: return true
	world.spell.jobs = []
	var view := observations(world,ids)
	var provider := offers(world,ids,view)
	if drought: Response.offer(world,provider,ids,view)
	if sacred and (not Focus.reward(world,ledger,view.roster.values()) or not Focus.propose(world,ledger,provider,ids,view)): return false
	if not Stories.opportunity(world,ledger,maintenance,ids,provider,view): return false
	if drought and not Response.reserve(world,ledger,ids): return false
	if sacred and not Focus.reserve(world,ledger): return false
	return reserve(world,ledger,ids)

## Shared by the live transaction and detached save verification. Never infer
## witnesses from final positions or carry visual transforms into authority.
static func publish(world: RefCounted, ledger: RefCounted, work: RefCounted) -> bool:
	for draft: Dictionary in work.drafts:
		if ledger.record_event(draft)==0: return false
	return work.drafts.is_empty() or Local.deliver(world,ledger,work.first_id)

static func advance(world: RefCounted, ledger: RefCounted, maintenance: RefCounted, ids: Array) -> bool:
	if not world.clock.advance(1) or not step(world,ledger,maintenance,ids): return false
	var work := Spell.new(world.spell,world.clock.tick(),ledger.next_id())
	work.weather()
	if world.spell.profile in ["drought","focus","village"]: work.check_fields()
	return publish(world,ledger,work)

static func cast(world: RefCounted, ledger: RefCounted, expected: Dictionary) -> bool:
	var work := Spell.new(world.spell,world.clock.tick(),ledger.next_id())
	var physical: Dictionary = world.snapshot()
	work.apply(expected,physical)
	if expected.power=="move": world.spatial.restore_validated(physical.spatial)
	if expected.power=="heal":
		world.humans.replace_villager(Spell.Targets.find(physical.villagers,expected.target,"id"))
	return publish(world,ledger,work)
