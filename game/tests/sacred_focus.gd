extends "res://tests/drought.gd"
const Focus = preload("res://simulation/humans/sacred_focus.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Inspect = preload("res://presentation/read_models/inspection_view_builder.gd")
const Runner = preload("res://app/gameplay/simulation_runner.gd")

class Partial extends Session:
	var fail := false
	func _stage_live(data: Dictionary) -> void:
		if fail and data.world.spell.sacred.object:
			data.world.spatial.presences.pop_back()
	func _commit_candidate(data: Dictionary) -> bool:
		_stage_live(data)
		return super._commit_candidate(data)

func boundaries() -> void:
	for row in [[200,120,0,true],[200,0,100,true],[199,120,100,false],[200,119,0,false],
			[200,0,99,false],[10000,0,0,false]]:
		var b := {"subject_id":69,"recognition_bps":row[0],"devotion_bps":row[1],"reverence_bps":row[2]}
		check(Focus.eligible({"alive":true,"beliefs":[b]},69)==row[3],"threshold "+str(row))
	var sample := [{"alive":true,"beliefs":[]},{"alive":false,"beliefs":[]},
		{"alive":true,"beliefs":[{"subject_id":68,"recognition_bps":100,"devotion_bps":100}]},
		{"alive":true,"beliefs":[{"subject_id":69,"recognition_bps":1,"devotion_bps":0}]}]
	var one := Focus.totals(sample,69)
	check(one=={"living":3,"recognition":1,"devotion":0},"dead, missing, unrelated and recognition only")
	var d := {"carry":0,"earned":0,"reserve":0}
	for i in 1000: Focus.accrue(d,{"recognition":0,"devotion":0})
	check(d=={"carry":0,"earned":0,"reserve":0},"silence yields nothing")
	for i in 11: Focus.accrue(d,one)
	check(d.carry==11 and d.reserve==0,"recognition only delay")
	check(Focus.accrue(d,one)==1 and d.reserve==1 and d.carry==0,"recognition only 144 ticks")
	var both := {"recognition":1,"devotion":1}
	d={"carry":10,"earned":0,"reserve":0}
	check(Focus.accrue(d,both)==1 and d.carry==1,"carry across award")
	d.reserve=5
	check(Focus.accrue(d,both)==0 and d.carry==0,"full discards")
	d={"carry":0,"earned":0,"reserve":0}
	var ticks := []
	for i in 10000:
		if Focus.accrue(d,{"recognition":40,"devotion":40}):
			ticks.append((i+1)*12)
			d.reserve-=1
	check(ticks==[36,72,108] and d.carry==0 and d.earned==3,"lifetime limit despite repeated spend")

func proposal_cases(d: Dictionary) -> void:
	var w := World.new()
	var l := Ledger.new()
	w.restore_validated(d.world)
	l.restore_validated(d.ledger)
	var plan: Dictionary = w.spell.sacred.pending
	check(Focus.supported(w,l,plan),"two direct and one new listener")
	var prior: Dictionary = l.snapshot()
	check(Focus.propose(w,l,Context.new(),w.humans.ordered_villager_ids()) and l.snapshot()==prior,"occupied proposal")
	for key in ["short","one","duplicate","unrelated","direct","decimal","bool"]:
		var bad: Dictionary = plan.duplicate(true)
		match key:
			"short": bad.people.pop_back()
			"one": bad.people.resize(1)
			"duplicate": bad.people[1]=bad.people[0]
			"unrelated": bad.origin=148
			"direct": bad.people=[bad.people[1],bad.people[2],{"id":14,"update":212}]
			"decimal": bad.people[0].id=6.0
			"bool": bad.people[0].id=true
		check(not Focus.supported(w,l,bad),key)
	check(not Focus.usable(d.world.spatial,64,0,[]),"wrong site")
	check(not Focus.usable(d.world.spatial,65,105,[]),"missing destination")
	var v: Dictionary = w.humans.read("villagers",6)
	v.current_intent=null
	w.humans.replace_villager(v)
	plan.phase="proposed"
	check(Focus.reserve(w,l) and w.spell.sacred.pending.is_empty() and l.event(l.next_id()-1).event_type=="human.focus_declined","defeated proposal")

func disrupted(d: Dictionary) -> void:
	for key in ["eligibility","departure","obstruction","intent","site"]:
		var w := World.new()
		var l := Ledger.new()
		w.restore_validated(d.world)
		l.restore_validated(d.ledger)
		var spatial: Dictionary = w.spatial.snapshot()
		var v: Dictionary = w.humans.read("villagers",6)
		match key:
			"eligibility": v.beliefs[0].reverence_bps=99
			"departure": spatial.presences[0].x_cm+=1
			"obstruction": spatial.presences[1].site_id=65
			"intent": v.current_intent=null
			"site": spatial.sites[-1].radius_cm=0
		w.humans.replace_villager(v)
		w.spatial.restore_validated(spatial)
		check(w.clock.advance(1) and Focus.progress(w,l),"cancel "+key)
		check(not w.spell.sacred.object and w.spell.sacred.pending.is_empty() and w.spatial.snapshot().objects.size()==3
			and l.event(l.next_id()-1).event_type=="human.focus_interrupted","no contribution "+key)

func fixture() -> void:
	var s := fresh()
	advance(s,20)
	cast_at(s,"rain",0)
	var d: Dictionary = s.snapshot()
	check(d.world.spell.divine.reserve==3 and d.world.spell.sacred.pending.is_empty(),"no refund or instant quorum")
	reject(s,s.preview_power("rain",0))
	for bad in [true,0.0]:
		var cmd: Dictionary = s.preview_power("growth",0)
		cmd.target=bad
		reject(s,cmd)
	d=advance(s,24)
	check(Focus.totals(d.world.villagers,69)=={"living":40,"recognition":6,"devotion":4},"different judgments")
	check(d.ledger.events[240].actors==[7] and d.ledger.events[240].targets==[6] and d.ledger.events[240].facts.origin==176,"claim")
	check(s.read_human("villagers",7).beliefs.is_empty(),"speaker can remain unsure")
	for row in [[6,210,0,105],[12,212,130,0],[13,231,141,0]]:
		var b := Focus.belief(s.read_human("villagers",row[0]),69)
		check([b.recognition_bps,b.devotion_bps,b.reverence_bps]==row.slice(1),"individual "+str(row))
	d=advance(s,48)
	proposal_cases(d)
	check(d.world.spell.divine.reserve==4 and d.world.spell.sacred.pending.anchor==441,"delayed reserve and willingness")
	var eve := advance(s,55)
	disrupted(eve)
	var damaged := Partial.new()
	check(damaged.restore_candidate(eve),"stage eve")
	damaged.fail=true
	var index: Dictionary = damaged._ledger._index
	check(not damaged.advance_time(1) and damaged.snapshot()==eve and is_same(index,damaged._ledger._index),"reject partial publication")
	damaged.fail=false
	var built := advance(s,56)
	check(damaged.advance_time(1) and damaged.snapshot()==built,"exact retry")
	var e: Dictionary = built.ledger.events[485]
	check(e.event_type=="human.focus_built" and e.actors==[6,12,13] and e.targets==[105] and e.state_deltas.stones==3,"collective construction")
	check(e.facts.people.map(func(r):return [r.update,r.decision])==[[245,416],[204,420],[208,421]],"individual causes")
	check(not Focus.supported(s._world,s._ledger,eve.world.spell.sacred.pending),"cannot rebuild")
	check(s.preview_power("move",{"entity_id":105,"x_cm":-3400,"z_cm":-250}).has("error"),"fixed stones")
	var card: Dictionary = Inspect.build(built,105).snapshot()
	check("7 saw rain" in card.history and "6 · heard" in card.history,"site history")
	card.history=""
	var partial: Dictionary = built.duplicate(true)
	partial.ledger.events=[]
	check("incomplete" in Inspect.build(partial,105).snapshot().history and s.snapshot()==built,"inspection isolated")
	for key in ["cause","object","carry","decision","movable"]:
		var bad: Dictionary = built.duplicate(true)
		match key:
			"cause": bad.world.spell.sacred.cause=441
			"object": bad.world.spell.sacred.object=true
			"carry": bad.world.spell.divine.carry=1
			"decision": bad.ledger.events[485].facts.people[0].decision=420
			"movable": bad.world.spatial.objects[-1].movable=true
		check(not disk.validate(disk.make_envelope(bad)).ok and not s.restore_candidate(bad) and s.snapshot()==built,"signed forgery "+key)
	var scheduled := fresh()
	check(scheduled.restore_candidate(eve),"restore scheduler")
	var runner := Runner.new(scheduled.advance_time)
	runner.set_speed("Fast")
	check(runner.step(2.0)==4 and runner.status().catching_up,"queue")
	runner.set_speed("Pause")
	var paused: Dictionary = scheduled.snapshot()
	check(runner.step(1000.0)==0 and scheduled.snapshot()==paused,"no paused benefit")
	runner.set_speed("Fast")
	check(runner.step(0.0)==4 and scheduled.snapshot()==advance(s,63),"catch up matches batch")
	d=advance(s,108)
	check(events(d,"human.focus_built").size()==1 and events(d,"human.focus_visited").map(func(x):return x.initiating_command)==["attend_focus","pray"],"single site and visits")
	check(events(d,"human.reserve_restored").map(func(x):return x.tick)==[48,84] and d.world.spell.divine.reserve==5,"forecast")
	print("FIXTURE ",e," authority=",Codec.new().encode(d).sha256_text())

func alternative_routes() -> void:
	# Salient but not helpful. Acknowledgment alone cannot start construction.
	var light := fresh()
	cast_at(light,"sign",{"x_cm":-2500,"z_cm":-1550})
	var only := advance(light,96)
	var counts := Focus.totals(only.world.villagers,69)
	check(counts.recognition>0 and counts.devotion==0 and events(only,"human.focus_proposed").is_empty(),"recognized sign alone")
	# Spend the rest on distant lights. No witnesses, no direct refund.
	var spent := fresh()
	advance(spent,20)
	cast_at(spent,"rain",0)
	var far := {"x_cm":-6900,"z_cm":0}
	cast_at(spent,"sign",far)
	advance(spent,24)
	cast_at(spent,"sign",far)
	advance(spent,28)
	cast_at(spent,"sign",far)
	check(spent.snapshot().world.spell.divine.reserve==0,"spent to zero")
	var later := advance(spent,168)
	check(events(later,"human.reserve_restored").map(func(e):return e.tick)==[48,84,120]
		and later.world.spell.divine.reserve==3 and later.world.spell.divine.carry==0,"actual capped schedule")
	# Both old destinations are protected now. Keep the real PR #9
	# obstruction history and its interruption test through tick 84.
	var blocked := fresh()
	advance(blocked,20)
	cast_at(blocked,"rain",0)
	advance(blocked,48)
	check(blocked.preview_power("move",{"entity_id":66,"x_cm":-2150,"z_cm":0}).get("error")=="Keep fields clear",
		"old approach is inside West Ridge")
	advance(blocked,50)
	var bytes := FileAccess.get_file_as_bytes("res://tests/fixtures/1d3-clearing.json.gz")
	var envelope: Dictionary = Codec.new().decode(bytes.decompress_dynamic(1000000,FileAccess.COMPRESSION_GZIP).get_string_from_utf8())
	var old := disk.validate(envelope)
	check(old.ok and blocked.restore_candidate(old.snapshot) and old.snapshot.world.tick==50,"restore both historical moves")
	var stopped := advance(blocked,84)
	check(Codec.new().encode(stopped).sha256_text()=="b646d8f19570c757576794cd177e4d5d141e97c85cab72004c524b8cb0c3bf5d"
		and events(stopped,"human.focus_interrupted").size()==1 and stopped.world.spatial.objects.size()==3
		and not stopped.world.spell.sacred.object and stopped.world.spell.sacred.pending.is_empty(),"occupied clearing stays blocked")

func run() -> void:
	var s := Island.create(true,true,true,true,true)
	check(s.awaken("focus"),"open")
	initial=s.snapshot()
	boundaries()
	fixture()
	alternative_routes()
	var quiet := advance(s,108)
	check(quiet.world.spell.sacred.object==0 and events(quiet,"human.task_completed").size()>8 and quiet.world.spell.divine.earned==0,"working silence")
	var empty := fresh()
	cast_at(empty,"heal",9)
	cast_at(empty,"rain",0)
	cast_at(empty,"sign",{"x_cm":1200,"z_cm":-500})
	check(empty.snapshot().world.spell.divine.reserve==0 and empty.preview_power("move",{}).has("error"),"empty reserve")
	var rain := Island.create()
	check(rain.awaken(),"rain profile")
	var legacy: Dictionary = rain.snapshot()
	legacy.world.spell.erase("profile")
	legacy.world.spell.version=1
	var source := disk.make_envelope(legacy)
	var original := source.duplicate(true)
	var migrated := disk.validate(source)
	check(migrated.ok and migrated.snapshot==rain.snapshot() and source==original and disk.validate(migrated.envelope).ok,"detached signed rain migration")
	source.snapshot.world.spell.version=2
	check(not disk.validate(source).ok,"source integrity")
	print("SACRED_FOCUS checks=",checks," failures=",failures)
	quit(int(failures>0))
