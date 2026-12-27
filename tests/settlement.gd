extends "res://tests/dry_spell.gd"
const Routine = preload("res://simulation/humans/settlement_routine.gd")
const World = preload("res://domain/world/world_state.gd")
const Ledger = preload("res://events/event_ledger.gd")
const View = preload("res://presentation/read_models/inspection_view_builder.gd")
const Settlement = preload("res://preview/working_settlement.tscn")

class LateFault extends Session:
	var interrupt := false
	var staged := false
	func _commit_candidate(data: Dictionary) -> bool:
		if interrupt:
			staged = data.world.villagers[3].needs.hunger_bps==900 and data.ledger.events[86].event_type=="human.task_completed"
			data.world.villagers[3].needs.hunger_bps -= 1
		return super._commit_candidate(data)

func actor(data: Dictionary,id: int) -> Dictionary:
	return Spell.Targets.find(data.world.villagers,id,"id")

func presence(data: Dictionary,id: int) -> Dictionary:
	return Spell.Targets.find(data.world.spatial.presences,id)

func job(data: Dictionary,id: int) -> Dictionary:
	return Spell.Targets.find(data.world.spell.jobs,id,"actor")

func activity(data: Dictionary,id: int) -> String:
	return View.activity(data,actor(data,id))

func actions(data: Dictionary,kind: String,id: int) -> Array:
	return data.ledger.events.filter(func(e):return e.event_type==kind and e.actors==[id])

func timeline() -> Dictionary:
	var s := fresh()
	var states := {0:initial}
	for t in [1,3,5,6,7,8,9,11,12,20,24,27,32,36,72]:
		check(s.advance_time(t-s.snapshot().world.tick),"advance "+str(t))
		var data: Dictionary = s.snapshot()
		states[t]=data
		var seats := {}
		var legal := true
		for p in data.world.spatial.presences:
			if p.state=="walking" and p.site_id!=0: legal=false
			if p.site_id<52: continue
			if seats.has(p.site_id): legal=false
			seats[p.site_id]=p.entity_id
		check(legal,"unique seat and legal walking membership "+str(t))
		if t<=12:
			var p := presence(data,9)
			print("ROUTE ",t," actor 9 ",[p.x_cm,p.z_cm]," site=",p.site_id," ",activity(data,9)," hunger=",actor(data,9).needs.hunger_bps)
	check(job(initial,9).decision==47 and job(initial,8).decision==46,"different decisions")
	check(job(initial,10).phase=="blocked" and job(initial,9).phase=="reserved","stable contention")
	check(59==job(initial,9).anchor and initial.ledger.events[47].actors==[10],"interposed decision of 10")
	check(presence(states[3],9)=={"entity_id":9,"state":"walking","site_id":0,"x_cm":-1528,"z_cm":-2610},"centimetre waypoint")
	check(presence(states[6],9).site_id==52 and presence(states[6],8).site_id==53,"different arrivals")
	check(actor(states[7],9).needs==actor(initial,9).needs,"arrival alone grants nothing")
	for pair in [[9,"hunger_bps",2100,900],[8,"energy_bps",1900,900]]:
		var id: int = pair[0]
		var needs: Dictionary = actor(initial,id).needs.duplicate(true)
		needs[pair[1]]=pair[3]
		check(actor(states[8],id).needs==needs,"only intended need changed")
		var e: Dictionary = actions(states[8],"human.task_completed",id)[0]
		check(e.state_deltas[pair[1]]=={"before":pair[2],"after":pair[3]} and e.parent_event_ids==[job(initial,id).decision,job(states[6],id).anchor],"actual relief and causal parents")
		check(actor(states[8],id).current_intent==actor(initial,id).current_intent,"decision stays anchored")
		check(presence(states[12],id)==presence(initial,id),"back home")
		check(actions(states[12],"human.task_completed",id).size()==1,"one relief before next decision")
	check(actions(states[12],"human.task_blocked",10).size()==1 and actor(states[8],10).needs==actor(initial,10).needs,"no blocked spam or remote benefit")
	check(actor(states[12],9).current_intent.action_key=="idle" and actor(states[12],9).needs.hunger_bps==1120,"next maintenance")
	check(actor(states[24],9).current_intent.action_key=="eat" and actor(states[24],9).current_intent.decision_event_id!=47,"fresh work")
	check(not states[72].ledger.events.any(func(e):return e.event_type=="human.claim_shared"),"no claims from ordinary work")
	for e in states[12].ledger.events:
		if e.source_system==Routine.SOURCE and e.actors[0] in [8,9,10]:
			print("EVENT ",e.event_id," t=",e.tick," ",e.actors," ",e.event_type," targets=",e.targets," parents=",e.parent_event_ids," ",e.state_deltas)
	return states

func interrupt(data: Dictionary, mode: String) -> void:
	# Fault injection on an unpublished copy. Exercise the actual trip service.
	var w := World.new()
	w.restore_validated(data.world)
	var l := Ledger.new()
	l.restore_validated(data.ledger)
	var m := Routine.Maintenance.new()
	var v: Dictionary = w.humans.read("villagers",9)
	var space: Dictionary = w.spatial.snapshot()
	var j := job({"world":{"spell":w.spell}},9)
	var p := Spell.Targets.find(space.presences,9)
	check(w.clock.advance(1),"interrupt clock")
	match mode:
		"superseded":
			check(m.decide(w,l,v,Routine.Context.empty(),[]) and v.current_intent.action_key=="idle","real replacement decision")
		"cancelled": v.current_intent=null
		"wrong site": p.site_id=0
		"travel interrupted": p.x_cm+=1
		"invalid site": j.site=999999
		"missing target": v.current_intent.target_id=999999
		"unavailable": space.sites[4].radius_cm=0
		"occupied":
			var other := Spell.Targets.find(space.presences,10)
			other.merge({"site_id":52,"x_cm":-820,"z_cm":-2250},true)
		"forged decision": j.decision=48
	w.spatial.restore_validated(space)
	w.humans.replace_villager(v)
	check(Routine.progress(w,l,m),"classify "+mode)
	check(j.phase in ["cancelled","blocked"] and w.humans.read("villagers",9).needs==actor(data,9).needs,"no benefit "+mode)
	check(not Session.new().restore_candidate({"world":w.snapshot(),"ledger":l.snapshot()}),"unpublished fault rejected "+mode)
	print("FAULT ",mode," ",j.phase," no relief")

func rejection(states: Dictionary) -> void:
	for mode in ["superseded","cancelled","travel interrupted","invalid site","missing target","occupied","forged decision"]:
		interrupt(states[3],mode)
	for mode in ["wrong site","unavailable"]: interrupt(states[7],mode)
	var w := World.new()
	var l := Ledger.new()
	w.restore_validated(states[6].world)
	l.restore_validated(states[6].ledger)
	check(not Routine.progress(w,l,Routine.Maintenance.new()) and l.snapshot()==states[6].ledger and w.snapshot()==states[6].world,"duplicate arrival")
	w.restore_validated(states[8].world)
	l.restore_validated(states[8].ledger)
	check(not Routine.progress(w,l,Routine.Maintenance.new()) and l.snapshot()==states[8].ledger and w.snapshot()==states[8].world,"duplicate relief")
	var session := LateFault.new()
	check(session.restore_candidate(states[7]),"fault setup")
	var world: RefCounted = session._world
	var ledger: RefCounted = session._ledger
	var index: Dictionary = ledger._index
	session.interrupt=true
	check(not session.advance_time(1) and session.staged and session.snapshot()==states[7] and is_same(world,session._world)
		and is_same(ledger,session._ledger) and is_same(index,ledger._index),"post-delta rollback")
	session.interrupt=false
	check(session.advance_time(1) and session.snapshot()==states[8],"identical clean retry")
	check(session.advance_time(64) and session.snapshot()==states[72],"complete continuation after retry")
	for field in ["actor","decision","site","target","start","end","depart","arrival","effect","home","anchor"]:
		for value in [true,1.0]:
			var bad: Dictionary = states[3].duplicate(true)
			job(bad,9)[field]=value
			check(not session.restore_candidate(bad),"reject "+field+" "+str(value))
	for value in [true,false,1.0,"1",null]:
		check(not session.advance_time(value) and session.snapshot()==states[72],"strict tick")
	for mode in ["stale","null","other","wrong end","double","forged arrival","wrong delta","duplicate seat","site","future"]:
		var bad: Dictionary = states[32].duplicate(true)
		var v := actor(bad,9)
		match mode:
			"stale": v.current_intent=actor(states[12],9).current_intent
			"null": v.current_intent=null
			"other": v.current_intent=actor(bad,8).current_intent
			"wrong end": v.current_intent.planned_end_tick+=1
			"double": v.needs.hunger_bps=0
			"forged arrival": bad.ledger.events[78].location.x_cm+=1
			"wrong delta": bad.ledger.events[86].state_deltas.hunger_bps.after+=1
			"duplicate seat": job(bad,8).site=job(bad,9).site
			"site": bad.world.spatial.sites[4].center_x_cm+=1
			"future": job(bad,9).arrival+=1
		check(not session.restore_candidate(bad) and not disk.validate(disk.make_envelope(bad)).ok and session.snapshot()==states[72],"reject signed "+mode)
	l.restore_validated(states[27].ledger)
	check(Routine.authorized(actor(states[27],9),job(states[27],9),27,l),"current decision permits travel")
	check(not Routine.authorized(actor(states[12],9),job(states[24],9),27,l),"old idle cannot authorize food")
	check(disk.validate(disk.make_envelope(states[32])).ok,"completed and newly supported decision")
	print("ROLLBACK complete, exact retry through 72, signed stale/null intent rejected")

func powers(states: Dictionary) -> void:
	var s := fresh()
	var old: Dictionary = s.preview_power("heal",9)
	check(s.advance_time(3),"travel")
	reject(s,old)
	var cmd: Dictionary = s.preview_power("heal",9)
	check(cmd.location=={"x_cm":-1528,"z_cm":-2610},"heal actual traveller")
	var event: Dictionary = s.cast_power(cmd).event
	var seen := []
	for m in s.snapshot().world.memories:
		if m.source_event_id==event.event_id: seen.append(m.owner_id)
	check(seen==[8,9,10],"walking witnesses")
	check(s.advance_time(9) and presence(s.snapshot(),9)==presence(initial,9) and s.event(event.event_id).location==cmd.location,"event position immutable")
	check(s.restore_candidate(states[20]) and s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(4),"rain and talk")
	var after: Dictionary = s.snapshot()
	var words: Array = after.ledger.events.filter(func(e):return e.event_type=="human.claim_shared")
	check(words.size()==2 and words[0].actors==[7] and words[0].targets==[6] and words[0].location=={"x_cm":-3000,"z_cm":-2850},"one social window")
	check(View.story_evidence(after,6).title=="Heard from 7" and View.story_evidence(after,25).title=="No story yet","no synthetic knowledge")
	check(not after.world.spell.jobs.any(func(j):return j.actor in [6,7,8,9]),"social choice excludes other work")
	print("SOCIAL ",words[0].event_id," ",words[0].parent_event_ids," ",words[0].location," ",words[0].facts)
	check(s.advance_time(48),"full run with stories")
	var history: Array = s.snapshot().ledger.events.filter(func(e):return e.event_type=="human.claim_shared")
	check(history.size()==3,"no double scheduler")

func screen(states: Dictionary) -> void:
	root.size=Vector2i(1280,720)
	for speed in ["1x","Fast"]:
		var g := Settlement.instantiate()
		root.add_child(g)
		g.set_process(false)
		await process_frame
		await process_frame
		tap(g,g.camera.unproject_position(g.world.pool().visual_position(9)+Vector3.UP*1.5))
		g.set_speed(speed)
		var factor := 1 if speed=="1x" else 4
		for i in 3: g._process(1.0/factor)
		g._process(0.5/factor)
		check(g.fields.tick==3 and g.session.snapshot()==states[3],"same authority "+speed)
		var p: Vector3 = g.world.pool().visual_position(9)
		check(absf(p.x+15.28)>0.5 and g.session.preview_power("heal",9).location.x_cm==-1528,"interpolation independent "+speed)
		g.camera_controller.rotate_by(0.08)
		g.camera_controller.zoom_by(0.96)
		g.camera_controller.pan(Vector2(24,0))
		var pool: Node = g.world.pool()
		var records: Array = g.world.applied_view().entities
		records.reverse()
		check(pool.apply_entities([]).ok and pool.apply_entities(records).ok and g.refresh(),"pool rebound")
		g._sync()
		check(g.panel.card().entity_id==9 and g.panel.card().activity=="Walking to the table" and g._ring.visible,"stable selected actor")
		g._process(3.0/factor)
		check(g.panel.card().activity=="Eating at the table","seated")
		g._process(2.0/factor)
		check(g.session.snapshot()==states[8] and "Done" in g.panel.card().activity,"skipped frames "+speed)
		print("SPEED ",speed," actor=",g.panel.card().entity_id," ",g.panel.card().activity," digest=",Codec.new().encode(g.session.snapshot()).sha256_text())
		g.queue_free()
		await process_frame

func run() -> void:
	var s := Island.create(true,true,true)
	check(s.awaken("settlement"),"open")
	initial=s.snapshot()
	var states := timeline()
	rejection(states)
	powers(states)
	await screen(states)
	print("SETTLEMENT checks=",checks," failures=",failures)
	quit(int(failures>0))
