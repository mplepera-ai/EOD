extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
const Routine=Island.Routine
const Daily=Routine.Daily
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const Save=Job.Saves
const Same=Island.Session.Same
var count:=0

class Fault extends "res://app/bootstrap/world_session.gd":
	var kind: String
	func _stage_live(data: Dictionary) -> void:
		match kind:
			"intent": data.world.spell.jobs[0].decision+=1
			"seat": data.world.spell.jobs[0].seat=true
			"amount": data.world.villagers[0].needs.hunger_bps+=1
			"position": data.world.spatial.presences[0].z_cm+=1
			"outcome": data.events.pop_back()
			"reward": data.world.spell.daily.ready.clear()
			"power": data.world.spell.divine.reserve+=1

class Rename extends Job.Continuous:
	var attempted:=false
	func _replace(src: String,dst: String) -> bool:
		if dst.ends_with(".json"):
			attempted=true
			return false
		return super._replace(src,dst)

func check(value: bool,label: String) -> void:
	count+=1
	if not value:
		push_error("FAIL: "+label)
		quit(1)
		assert(false,label)

func fresh() -> RefCounted:
	var s:=Island.create(true,true,true,true,true,true)
	check(s.awaken("village"),"open")
	return s

func fork(d: Dictionary) -> Array:
	var w:=Island.Session.WorldState.new()
	w.restore_validated(d.world)
	var l:=Island.Session.EventLedger.new()
	l.restore_validated(d.ledger)
	return [w,l]

func selection(d: Dictionary) -> void:
	var ids:={}
	var positions:={}
	var starts:={}
	var settings:={}
	for j: Dictionary in d.world.spell.jobs:
		check(not ids.has(j.actor) and not positions.has(str(j.goal)),"exclusive place and participant")
		positions[str(j.goal)]=true
		ids[j.actor]=j
		starts[j.depart]=true
		var decision: Dictionary=d.ledger.events[j.decision-1]
		check(decision.actors==[j.actor] and decision.facts.selected_action==j.action,"decision")
		if j.action=="set_table": settings[j.home]=true
	check(starts.size()==3 and settings.size()==4,"staggered")
	var pair:=fork(d)
	var w=pair[0]
	var view:=Routine.observations(w,w.humans.ordered_villager_ids())
	var a: Dictionary=view.roster[6]
	var b: Dictionary=view.roster[7]
	check(a.needs==b.needs,"matched demand")
	check(Daily.rank_for(a,"eat",w.spell.daily,0)<Daily.rank_for(b,"eat",w.spell.daily,0),"stable")
	check(Daily.rank_for(b,"eat",w.spell.daily,7)<Daily.rank_for(a,"eat",w.spell.daily,7),"rotated")
	for v: Dictionary in view.roster.values():
		for k in v.needs: v.needs[k]=0
	var provider:=Routine.Context.new()
	Daily.offer(w,provider,view)
	for id in view.roster:
		check(provider.context_for(id)==Routine.Context.empty(),"quiet")
	check(not Daily.reserve(w,pair[1],w.humans.ordered_villager_ids()),"no second reservation")
	print("OFFERS_OK ",count," claims=",ids.size()," homes=",settings," delays=",starts.keys())

func interrupts(d: Dictionary) -> void:
	for reason in ["seat","intent","partner","left","site"]:
		var pair:=fork(d)
		var w=pair[0]
		var l=pair[1]
		var j: Dictionary=w.spell.jobs.filter(func(x):return x.action==("socialize" if reason=="partner" else "eat"))[0]
		var before: Dictionary=w.humans.read("villagers",j.actor)
		var space: Dictionary=w.spatial.snapshot()
		match reason:
			"seat":
				space.presences[40].x_cm=j.goal[0]
				space.presences[40].z_cm=j.goal[1]
			"intent","partner":
				var changed:=before.duplicate(true)
				changed.current_intent.decision_event_id+=1
				w.humans.replace_villager(changed)
			"left":
				var row:=Routine.Spell.Targets.find(space.presences,j.actor)
				row.x_cm+=1
			"site":
				Routine.Spell.Targets.find(space.sites,j.site,"site_id").center_x_cm+=1
		w.spatial.restore_validated(space)
		check(w.clock.advance(1),"advance isolated")
		var progressed:=Daily.progress(w,l,Routine.Maintenance.new())
		if reason=="site": check(not progressed,"invalid site")
		else:
			check(progressed and j.phase=="cancelled" and l.event(j.anchor).event_type=="human.task_cancelled","release "+reason)
			if reason=="partner":
				check(w.spell.jobs.any(func(x):return x.actor==j.target and x.phase=="cancelled"),"both withdrawn")
		check(before.needs==w.humans.read("villagers",j.actor).needs,"no benefit")
	print("INTERRUPTS_OK ",count)

func transactions(d: Dictionary) -> void:
	var s:=Fault.new()
	check(s.restore_candidate(d),"fault fixture")
	for key in ["intent","seat","amount","position","outcome","reward","power"]:
		s.kind=key
		if key=="power": check(not s.cast_power(s.preview_power("rain",0)).ok,"command rollback")
		else: check(not s.advance_time(8),"reject "+key)
		check(Same.same_data(s.snapshot(),d),"rollback "+key)
	s.kind=""
	var control:=fresh()
	check(control.advance_time(8) and s.advance_time(8) and s.snapshot()==control.snapshot(),"retry")
	var completed: Dictionary=s.snapshot()
	var pair:=fork(completed)
	check(not Daily.progress(pair[0],pair[1],Routine.Maintenance.new()),"repeated completion")
	check(not completed.world.spell.daily.ready.is_empty(),"prepared")
	check(completed.world.memories.is_empty(),"ordinary exchanges have no stories")
	check(s.advance_time(16),"next window")
	var seen:={}
	for e in s.snapshot().ledger.events:
		if e.event_type=="human.visit_completed":
			check(e.actors.size()==2 and e.parent_event_ids.size()==2,"reciprocal")
		if e.state_deltas.get("extra_place")==-1:
			var cause: int=e.parent_event_ids[1]
			check(not seen.has(cause) and s.event(cause).facts.action=="set_table" and e.targets==s.event(cause).targets,"one diner")
			seen[cause]=true
	check(seen.size()==4,"later service")
	print("TRANSACTIONS_OK ",count," consumed=",seen)

func environment() -> void:
	for cast in [25,29,-1]:
		var s:=fresh()
		check(s.advance_time(24),"drought")
		var r: Dictionary=s.display_state().world.spell.response
		check(r.held==1 and r.free==1 and r.trips.size()==1,"one carrier")
		if cast>0:
			check(s.advance_time(cast-24) and s.cast_power(s.preview_power("rain",0)).ok,"rain")
			check(s.advance_time(34-cast),"cancel")
		else: check(s.advance_time(10),"deliver")
		r=s.display_state().world.spell.response
		check(r.held+r.carried==0 and r.free+r.delivered==2 and r.delivered==int(cast==-1),"finite")
		check(r.trips[0].phase==("completed" if cast==-1 else "cancelled"),"outcome")
		check(s.advance_time(2) and s.display_state().world.spell.response.trips.all(func(x):return x.start==36),"expiry")
		print("WATER ",cast," ",r.trips[0].phase," ",r.free," ",r.delivered)
	var s:=fresh()
	check(s.advance_time(2),"moving")
	var old: Dictionary=s.snapshot()
	for point in [[-1100,0],[-820,-2250],[-1500,-2140],[-1260,480],[-2000,-300],[-3400,-600],[-3500,-2850]]:
		var cmd: Dictionary=s.preview_power("move",{"entity_id":66,"x_cm":point[0],"z_cm":point[1]})
		check(cmd.has("error") and not s.cast_power(cmd).ok and s.snapshot()==old,"protected")
	var move: Dictionary=s.preview_power("move",{"entity_id":66,"x_cm":-1300,"z_cm":0})
	check(move.get("placement_version")==3 and s.cast_power(move).ok,"move")
	check(s.advance_time(34) and s.display_state().world.spell.response.delivered==1,"service after Move")
	var valid: Dictionary=s.snapshot()
	check(Island.Session.new().restore_candidate(valid),"move replay")
	for e: Dictionary in valid.ledger.events:
		if e.event_type=="island.move": e.facts.command.erase("placement_version")
	check(not s.restore_candidate(valid),"no downgrade")
	print("ENVIRONMENT_OK ",count)

func disk_cases(s: RefCounted) -> void:
	var disk:=Save.new("development")
	var path:=disk.slot_path("village")
	var focus:=Island.create(true,true,true,true,true)
	check(focus.awaken("focus"),"legacy")
	var foreign: Dictionary=focus.snapshot()
	check(not Job.write("village",foreign).ok and not FileAccess.file_exists(path),"no foreign write")
	check(not Job.write("focus",s.snapshot()).ok and not Job.write("drought",s.snapshot()).ok,"reverse")
	check(not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")),"before IO")
	check(s.advance_time(5),"service")
	var original: Dictionary=s.snapshot()
	check(Job.write("village",original).ok,"baseline")
	var good:=FileAccess.get_file_as_bytes(path)
	var alien:=Save.Storage.pack(Save.Codec.new().encode(disk.make_envelope(foreign)).to_utf8_buffer())
	for label in ["decision","type","time","seat","partner","anchor","duplicate","origin","missing","reward","trace","profile"]:
		var d:=original.duplicate(true)
		var jobs: Array=d.world.spell.jobs
		var j: Dictionary=jobs[0]
		match label:
			"decision": j.decision+=1
			"type": j.target=true
			"time": j.effect+=1
			"seat": j.seat+=1
			"partner": jobs.filter(func(x):return x.action=="socialize")[0].target=j.actor
			"anchor": j.anchor=j.decision
			"duplicate": jobs.append(j.duplicate(true))
			"origin": j.origin[0]+=1
			"missing": jobs.pop_back()
			"reward": d.world.spell.daily.ready["52"]=j.decision
			"trace": d.ledger.events[j.decision-1].facts.input.context.field.evidence+=1
			"profile": d.world.spell.profile="focus"
		check(not s.restore_candidate(d) and s.snapshot()==original,"reject "+label)
		var wire:=Save.Codec.new().encode(disk.make_envelope(d)).to_utf8_buffer()
		for data in [wire,Save.Storage.pack(wire)]:
			check(data.size()>0 and disk._write_buffer(path,data) and not Job.read("village").ok,"signed "+label)
	check(disk._write_buffer(path,alien) and disk._write_buffer(path+".bak",good),"install")
	var reader:=Job.read("village")
	check(reader.ok and reader.recovered and reader.session.snapshot()==original,"foreign recovery")
	var fail:=Rename.new("development")
	check(s.advance_time(1) and not fail.save_snapshot("village",s.snapshot()).ok and fail.attempted,"rename")
	check(FileAccess.get_file_as_bytes(path)==alien and FileAccess.get_file_as_bytes(path+".bak")==good,"untouched")
	check(Job.write("village",s.snapshot()).ok and FileAccess.get_file_as_bytes(path+".bak")==good,"no rotation")
	check(disk._write_buffer(path,good.slice(0,30)) and Job.read("village").recovered,"truncation")
	check(disk._write_buffer(path+".bak",alien) and not Job.read("village").ok,"neither generation")
	print("STORAGE_OK ",count," 12 signed mutations x 2 formats")

func _initialize() -> void:
	if not OS.is_debug_build() or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles")):
		quit(2)
		return
	var s:=fresh()
	var d: Dictionary=s.snapshot()
	var pair:=[{"speaker":6,"listener":7}]
	check(Routine.Stories.fresh_pairs(pair,{6:7}).is_empty(),"continued speaker")
	check(Routine.Stories.fresh_pairs(pair,{7:6}).is_empty(),"continued listener")
	check(Routine.Stories.fresh_pairs(pair,{6:8,7:9})==pair,"different previous partners")
	selection(d)
	interrupts(d)
	transactions(d)
	environment()
	disk_cases(s)
	print("LOGIC_OK ",count)
	quit()
