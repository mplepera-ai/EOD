extends "res://preview/discovery_capture.gd"
# Observe detached display records and newly published events, never animation activity.
const View=preload("res://presentation/read_models/inspection_view_builder.gd")
const Jobs=preload("res://simulation/humans/settlement_routine.gd")
var cursor:=1
var earlier:={}
var activity:={}
var report_at:={}
var seen:={}

func sample() -> void:
	var d: Dictionary=g.session.display_state()
	var w: Dictionary=d.world
	var t: int=w.tick
	var s: Dictionary=w.spell
	while cursor<d.ledger.event_next:
		var e: Dictionary=g.session.event(cursor)
		cursor+=1
		if e.event_type=="human.claim_shared":
			for id in e.actors+e.targets: report_at[id]=t
		if e.source_system=="human.utility": seen[e.actors[0]]=e
		if e.source_system in ["human.routine","human.focus","human.conversation","island.spell"]:
			print("EVENT ",JSON.stringify([e.event_id,e.tick,e.event_type,e.actors,e.targets,e.parent_event_ids,e.facts.get("action",""),e.state_deltas,e.location]))
	var jobs:={}
	for j: Dictionary in s.jobs+s.response.trips:
		check(not jobs.has(j.actor),"unique")
		jobs[j.actor]=j
	var data:=[]
	for i in 40:
		var v: Dictionary=w.villagers[i]
		var id: int=v.id
		var p: Dictionary=w.spatial.presences[i]
		var xy:=[p.x_cm,p.z_cm]
		var moved: bool=earlier.get(id,xy)!=xy
		earlier[id]=xy
		var label:=View.activity(d,v)
		var state:="idle"
		var j: Dictionary=jobs.get(id,{})
		var action: String="" if v.current_intent==null else v.current_intent.action_key
		if not j.is_empty():
			if j.phase in ["blocked","cancelled"] and not moved: state="blocked"
			elif j.phase=="reserved" and not moved: state="waiting"
			elif j.phase=="arrived":
				state={"rest":"rest","eat":"eating","set_table":"work","socialize":"social"}[j.action]
			elif j.phase=="completed" and j.get("effect",-1)==t:
				state={"rest":"rest","eat":"eating","set_table":"work","socialize":"social"}.get(j.action,"work")
			elif j.phase=="pickup" and t==j.start+4: state="work"
			elif j.phase=="pickup" and not moved: state="waiting"
			elif j.phase=="completed" and not moved: state="waiting"
			elif moved: state="travel"
			elif j.phase=="home": state="idle"
			elif j.phase=="departed" and t==j.depart: state="waiting"
			else: state="unknown"
			if state not in ["idle","blocked"]:
				check(seen[id].event_id==j.decision and seen[id].facts.selected_action==j.action,"decision")
		elif s.sacred.pending.get("people",[]).any(func(x):return x.id==id):
			state="sacred" if s.sacred.pending.phase=="arrived" or (s.sacred.pending.phase=="returning" and t==s.sacred.pending.start+8) else "travel" if moved else "waiting"
		elif report_at.get(id,-1)==t: state="social"
		elif moved: state="travel" # final leg at a cadence boundary, checked against prior primary below
		elif s.get("daily",{}).get("denied",{}).has(str(id)): state="blocked"
		if moved and state in ["blocked","waiting","idle"]: state="travel"
		if moved and not t%12: check(activity.get(id) in ["travel","sacred","work","rest","social","eating"],"scheduled return")
		activity[id]=state
		data.append([id,state,action,j.get("phase",""),label,xy,v.current_intent.decision_event_id if action else 0])
	print("SAMPLE ",t," ",JSON.stringify(data))

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	root.size=Vector2i(1280,720)
	g=load("res://preview/"+args[0]+".tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	print("PLAY ",args)
	for t in range(int(args[2])+1):
		if t: frame(1000000)
		check(g.fields.tick==t,"clock")
		if (args[1]=="rain" and t==20) or (args[1]=="repeat" and t in [29,42]):
			press("rain")
			aim(point(-20 if t!=42 else 20,-10))
			check(g.held=="1x","held")
			commit("rain",g.session.snapshot())
		sample()
		if t in [0,20,56,108,120,300,600,1800]:
			report()
			if t in [56,108]:
				for v: Dictionary in g.session.display_state().world.villagers:
					print("VIEW ",t," ",v.id," ",JSON.stringify(View.build(g.session.display_state(),v.id).snapshot()))
	print("SURVEY_OK ",checks)
	quit()
