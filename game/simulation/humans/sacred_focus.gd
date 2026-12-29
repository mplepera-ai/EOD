extends RefCounted
const CENTER := Vector2i(-3400,-600)
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const BUILD := "construct_sacred_focus"
const RECOGNITION := 200
const DEVOTION := 120
const REVERENCE := 100
const COST := 12
const LIMIT := 3
const SLOTS := [Vector2i(-260,0),Vector2i(0,-260),Vector2i(260,0)]

static func site() -> Dictionary:
	return {"site_type":"clearing","center_x_cm":CENTER.x,"center_z_cm":CENTER.y,"radius_cm":400,"tags":[]}

static func belief(v: Dictionary, subject: int) -> Dictionary:
	for b: Dictionary in v.beliefs:
		if b.subject_id==subject: return b
	return {}

static func totals(people: Array, subject: int) -> Dictionary:
	var counts := {"living":0,"recognition":0,"devotion":0}
	for v: Dictionary in people:
		if not v.alive: continue
		counts.living+=1
		var b := belief(v,subject)
		if b.get("recognition_bps",0)>0: counts.recognition+=1
		if b.get("devotion_bps",0)>0: counts.devotion+=1
	return counts

## Sample before conversations. Discard excess at either cap.
## No reward for completing or repeating an action.
static func accrue(d: Dictionary, counts: Dictionary) -> int:
	if d.reserve>=Spell.POWER_RESERVE or d.earned>=LIMIT:
		d.carry=0
		return 0
	d.carry+=mini(4,counts.recognition+2*counts.devotion)
	if d.carry<COST: return 0
	d.reserve+=1
	d.earned+=1
	d.carry=0 if d.reserve==Spell.POWER_RESERVE or d.earned==LIMIT else d.carry-COST
	return 1

static func reward(world: RefCounted, ledger: RefCounted, people: Array) -> bool:
	var d: Dictionary = world.spell.divine
	var counts := totals(people,d.god)
	if not accrue(d,counts): return true
	var parents := []
	for v: Dictionary in people:
		var b := belief(v,d.god)
		if v.alive and (b.get("recognition_bps",0)>0 or b.get("devotion_bps",0)>0):
			parents.append(b.last_update_event_id)
	parents.sort()
	return ledger.record_event({"source_system":"human.presence","event_type":"human.reserve_restored",
		"initiating_command":"presence","tick":world.clock.tick(),"actors":[],"targets":[d.god],
		"location":{},"parent_event_ids":parents,"facts":counts,"state_deltas":{"reserve":d.reserve},
		"importance":"notable","retention_policy":"full","tags":["human"]})>0

static func eligible(v: Dictionary, subject: int) -> bool:
	if v.is_empty() or not v.alive: return false
	var b := belief(v,subject)
	return b.get("recognition_bps",0)>=RECOGNITION and (b.devotion_bps>=DEVOTION or b.reverence_bps>=REVERENCE)

## Require the update for the specific memory, even when a later one
## has replaced its last-update pointer. Meaning emits interpretation,
## memory and optional update consecutively for each observer.
static func evidence(world: RefCounted, ledger: RefCounted, v: Dictionary, origin: int, claim: int) -> int:
	if not eligible(v,world.spell.divine.god): return 0
	var result := 0
	for key: int in v.memory_ids:
		var m: Dictionary = world.humans.read("memories",key)
		if claim and m.source_event_id==origin: return 0
		if m.source_event_id!=(claim if claim else origin): continue
		var reading: Dictionary = ledger.event(m.interpretation_event_id)
		if reading.facts.selected_key!="possible_keeper": continue
		var change: Dictionary = ledger.event(reading.event_id+2)
		if change.get("event_type")!="human.belief_updated" or change.actors!=[v.id]: continue
		if change.facts.subject_id!=world.spell.divine.god or change.facts.interpretation_event_id!=reading.event_id: continue
		var delta: Dictionary = change.facts.signed_deltas
		if delta.devotion_bps>0 or delta.reverence_bps>0: result=change.event_id
	return result

static func usable(spatial: Dictionary, site_id: Variant, object: Variant, actors: Array) -> bool:
	if not site_id is int or not object is int: return false
	var place := site()
	place.site_id=site_id
	if Spell.Targets.find(spatial.sites,site_id,"site_id")!=place: return false
	if object:
		var o := Spell.Targets.find(spatial.objects,object)
		var p := Spell.Targets.find(spatial.presences,object)
		if o.get("object_type")!="sacred_focus" or o.movable or o.x_cm!=CENTER.x or o.z_cm!=CENTER.y: return false
		if p.get("site_id")!=site_id or p.x_cm!=CENTER.x or p.z_cm!=CENTER.y: return false
	for p: Dictionary in spatial.presences:
		if p.entity_id in actors or p.entity_id==object: continue
		if p.site_id==site_id or Vector2i(p.x_cm,p.z_cm).distance_squared_to(CENTER)<=400*400: return false
	return true

static func supported(world: RefCounted, ledger: RefCounted, plan: Dictionary) -> bool:
	var built: int = world.spell.sacred.object
	if plan.action not in [BUILD,"pray","attend_focus"]: return false
	if (plan.action==BUILD)!=(built==0) or plan.people.size()!=(3 if not built else 1): return false
	if not plan.claim is int or not plan.origin is int: return false
	var claim: Dictionary = ledger.event(plan.claim)
	if claim.get("event_type")!="human.claim_shared" or claim.facts.origin!=plan.origin: return false
	var listener: int = claim.targets[0]
	var last := 0
	for row: Dictionary in plan.people:
		if not row.id is int or row.id<=last or not row.update is int: return false
		last=row.id
		var v: Dictionary = world.humans.read("villagers",last)
		if row.update<=0 or evidence(world,ledger,v,plan.origin,plan.claim if last==listener else 0)!=row.update: return false
		if plan.action=="pray" and belief(v,world.spell.divine.god).devotion_bps<DEVOTION: return false
	return built!=0 or plan.people.any(func(row):return row.id==listener)

static func record(world: RefCounted, ledger: RefCounted, plan: Dictionary, phase: String, parents: Array, object := 0) -> int:
	parents.sort()
	var facts := {"origin":plan.origin,"claim":plan.claim,"people":plan.people,"site":plan.site,"object":object}
	return ledger.record_event({"source_system":"human.focus","event_type":"human.focus_"+phase,
		"initiating_command":plan.action,"tick":world.clock.tick(),"actors":plan.people.map(func(r):return r.id),
		"targets":[object] if object else [plan.site],"location":{"x_cm":CENTER.x,"z_cm":CENTER.y},
		"parent_event_ids":parents,"facts":facts,"state_deltas":{"stones":3} if phase=="built" else {},
		"importance":"notable","retention_policy":"full","tags":["human"]})

## One clearing, first supported story in ledger order. Field work gets
## first use of the single optional site offer. Meals and talk still compete.
static func propose(world: RefCounted, ledger: RefCounted, provider: RefCounted, ids: Array, view := {}) -> bool:
	var t: int = world.clock.tick()
	var state: Dictionary = world.spell.sacred
	if t%24 or not state.pending.is_empty(): return true
	var spatial: Dictionary = world.spatial.snapshot() if view.is_empty() else view.spatial
	var place: int = spatial.sites[-1].site_id
	if not usable(spatial,place,state.object,[]): return true
	var history: Array = ledger.claims()
	if history.is_empty(): return true
	var built_claim: int = ledger.event(state.cause).facts.claim if state.object else 0
	# Eligibility, location and competing work are claim-independent.
	# Recheck the precise memory and interpretation for each claim below.
	var candidates := []
	for id: int in ids:
		if provider.context_for(id).has("field"): continue
		var p: Dictionary = Spell.Targets.find(spatial.presences,id) if view.is_empty() else view.presence[id]
		if p.state!="stationary" or not p.site_id: continue
		var v: Dictionary = world.humans.read("villagers",id) if view.is_empty() else view.roster[id]
		if eligible(v,world.spell.divine.god): candidates.append([v,p])
	for claim: Dictionary in history:
		if claim.event_type!="human.claim_shared": continue
		if state.object and built_claim!=claim.event_id: continue
		var listener: int = claim.targets[0]
		var origin: int = claim.facts.origin
		var people := []
		var action := BUILD
		if state.object: action="pray" if t%48==0 else "attend_focus"
		for pair: Array in candidates:
			var v: Dictionary = pair[0]
			var p: Dictionary = pair[1]
			var id: int = v.id
			var update := evidence(world,ledger,v,origin,claim.event_id if listener==id else 0)
			if not update: continue
			if action=="pray" and belief(v,world.spell.divine.god).devotion_bps<DEVOTION: continue
			people.append({"id":id,"update":update,"home":p.site_id,"start":[p.x_cm,p.z_cm]})
			if state.object: break
		if not state.object:
			var heard := people.filter(func(r):return r.id==listener)
			if heard.is_empty() or people.size()<3: continue
			people.erase(heard[0])
			people=people.slice(0,2)+heard
			people.sort_custom(func(a,b):return a.id<b.id)
		if world.spell.profile=="village":
			for row: Dictionary in people: row.village=true
		var plan := {"action":action,"site":place,"start":t,"origin":origin,"claim":claim.event_id,
			"people":people,"phase":"proposed"}
		if not supported(world,ledger,plan): continue
		var parents := [claim.event_id]
		if state.object: parents.append(state.cause)
		for row: Dictionary in people: parents.append(row.update)
		plan.anchor=record(world,ledger,plan,"proposed",parents)
		if not plan.anchor: return false
		state.pending=plan
		for row: Dictionary in people:
			var context: Dictionary = provider.context_for(row.id)
			context.field={"action":action,"site":place,"evidence":row.update}
			provider.supply(row.id,context)
		break
	return true

static func willing(world: RefCounted, ledger: RefCounted, j: Dictionary, row: Dictionary) -> bool:
	var v: Dictionary = world.humans.read("villagers",row.id)
	var intent: Variant = v.get("current_intent")
	if intent==null or intent.status!="active" or intent.action_key!=j.action or intent.start_tick!=j.start: return false
	if intent.target_id!=j.site or intent.planned_end_tick!=j.start+Config.CADENCE: return false
	var decision: Dictionary = ledger.event(intent.decision_event_id)
	return decision.get("actors")==[row.id] and decision.tick==j.start and decision.facts.selected_action==j.action \
		and decision.targets==[j.site] and row.update in decision.parent_event_ids and row.get("decision",decision.event_id)==decision.event_id

static func reserve(world: RefCounted, ledger: RefCounted) -> bool:
	var state: Dictionary = world.spell.sacred
	var j: Dictionary = state.pending
	if j.is_empty(): return true
	if j.phase!="proposed" or j.start!=world.clock.tick(): return false
	var parents := [j.anchor]
	for row: Dictionary in j.people:
		if not willing(world,ledger,j,row):
			state.pending={}
			return record(world,ledger,j,"declined",parents)>0
		row.decision=world.humans.read("villagers",row.id).current_intent.decision_event_id
		parents.append(row.decision)
	j.anchor=record(world,ledger,j,"willing",parents)
	j.phase="willing"
	return j.anchor>0

static func waypoint(row: Dictionary, index: int, age: int, site_id: int) -> Dictionary:
	var home := Vector2i(row.start[0],row.start[1])
	var goal: Vector2i = CENTER+SLOTS[index]
	var at := goal
	if age<6: at=home+(goal-home)*age/6
	if age>8: at=goal+(home-goal)*(age-8)/4
	# Skirt the cottage between the outer west row and the clearing.
	if home==Vector2i(-3500,-2850):
		var near := Vector2i(-3860,-2530)
		var far := Vector2i(-3860,-1680)
		if age in [1,11]: at=near
		elif age in [2,3]: at=near+(far-near)*(age-1)/2
		elif age in [4,5]: at=far+(goal-far)*(age-3)/3
		elif age in [9,10]: at=goal+(far-goal)*(age-8)/2
	if row.get("village",false):
		# Follow the home row to the outer west path, clear of both cottages.
		var edge:=Vector2i(home.x,signi(home.y)*(2850 if absi(home.y)>2200 else 1830))
		var corner:=Vector2i(-3850-120*index,edge.y)
		var turn:=Vector2i(corner.x,-1200 if home.y<0 else 500)
		var third:=(corner-edge)/3
		var path:=[home,edge,edge+third,corner-third,corner,turn,goal,goal,goal,turn,corner,edge,home]
		at=path[clampi(age,0,12)]
	var place: int = row.home if age in [0,12] else site_id if age>=6 and age<=8 else 0
	return {"entity_id":row.id,"site_id":place,"state":"stationary" if place else "walking","x_cm":at.x,"z_cm":at.y}

## Only staged worlds reach this point. Allocation, three abstract stones,
## cause and presence either publish together or the entire tick is rejected.
static func progress(world: RefCounted, ledger: RefCounted) -> bool:
	var state: Dictionary = world.spell.sacred
	var j: Dictionary = state.pending
	if j.is_empty(): return true
	var age: int = world.clock.tick()-j.start
	if age<1 or age>12 or ledger.event(j.anchor).tick>=world.clock.tick(): return false
	var spatial: Dictionary = world.spatial.snapshot()
	var actors: Array = j.people.map(func(r):return r.id)
	var valid := age>8 or (supported(world,ledger,j) and usable(spatial,j.site,state.object,actors))
	for i in j.people.size():
		var row: Dictionary = j.people[i]
		var p := Spell.Targets.find(spatial.presences,row.id)
		if p!=waypoint(row,i,age-1,j.site) or (age<=8 and not willing(world,ledger,j,row)): valid=false
	if not valid:
		# Release only our own walkers. Never relocate an actor who left.
		for i in j.people.size():
			var row: Dictionary = j.people[i]
			var p := Spell.Targets.find(spatial.presences,row.id)
			if p==waypoint(row,i,age-1,j.site): p.merge(waypoint(row,i,0,j.site),true)
		world.spatial.restore_validated(spatial)
		state.pending={}
		return record(world,ledger,j,"interrupted",[j.anchor])>0
	for i in j.people.size():
		var row: Dictionary = j.people[i]
		Spell.Targets.find(spatial.presences,row.id).merge(waypoint(row,i,age,j.site),true)
	if age==6:
		j.phase="arrived"
		j.anchor=record(world,ledger,j,j.phase,[j.anchor])
	if age==8:
		if j.phase!="arrived": return false
		if j.action==BUILD:
			var id: int = world.issue_identity()
			if not id or state.object: return false
			var p := {"entity_id":id,"x_cm":CENTER.x,"z_cm":CENTER.y,"state":"stationary"}
			spatial.objects.append(p.merged({"object_type":"sacred_focus","movable":false}))
			spatial.presences.append(p.merged({"site_id":j.site}))
			state.object=id
			state.cause=record(world,ledger,j,"built",[j.anchor],id)
			j.anchor=state.cause
		else:
			j.anchor=record(world,ledger,j,"visited",[state.cause,j.anchor],state.object)
		j.phase="returning"
	if not j.anchor: return false
	if age==12: state.pending={}
	world.spatial.restore_validated(spatial)
	return true
