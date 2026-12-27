extends "res://tests/drought.gd"

func copy_of(d: Dictionary) -> RefCounted:
	var s := Fault.new()
	check(s.restore_candidate(d),"restore "+str(d.world.tick))
	return s

func tamper(s: RefCounted, d: Dictionary, field: String, value: Variant) -> void:
	var bad: Dictionary = d.duplicate(true)
	var r: Dictionary = bad.world.spell.response
	if field in r: r[field]=value
	else: r.trips[0][field]=value
	var before: Dictionary = s.snapshot()
	check(not s.restore_candidate(bad) and s.snapshot()==before,"reject "+field+" "+str(value))
	if value is int or value is bool:
		check(not disk.validate(disk.make_envelope(bad)).ok,"signed forgery "+field)

func interrupted(d: Dictionary) -> void:
	var w := World.new()
	var l := Ledger.new()
	w.restore_validated(d.world)
	l.restore_validated(d.ledger)
	var v: Dictionary = w.humans.read("villagers",15)
	v.current_intent=null
	w.humans.replace_villager(v)
	check(w.clock.advance(1) and Response.progress(w,l),"cancel after pickup")
	var r: Dictionary = w.spell.response
	check(supply(r)==[2,0,0,0] and r.trips[0].phase=="cancelled","release carried unit")
	for i in 5:
		check(w.clock.advance(1) and Response.progress(w,l),"return from cancellation")
	check(w.spell.cells==d.world.spell.cells and r.delivered==0,"no remote wetting")
	check(not Session.new().restore_candidate({"world":w.snapshot(),"ledger":l.snapshot()}),"null intent has no proof")

func run() -> void:
	var s := Island.create(true,true,true,true)
	check(s.awaken("drought"),"integrated opening")
	initial=s.snapshot()
	var old := Island.create(true,true,true)
	check(old.awaken("settlement") and old.advance_time(72) and not old.advance_time(1),"old timer preserved")
	check(old.snapshot().world.spell.jobs.is_empty(),"no new round at old horizon")
	var d12 := advance(s,12)
	check(events(d12,"human.field_reserved").is_empty(),"no work without evidence")
	var d24 := advance(s,24)
	var j: Dictionary = d24.world.spell.response.trips[0]
	var decision: Dictionary = d24.ledger.events[j.decision-1]
	var evidence: int = decision.facts.input.context.field.evidence
	var source: Dictionary = d24.ledger.events[evidence-1]
	check(source.actors==[j.actor] and source.event_type=="human.interpretation" and evidence in decision.parent_event_ids,"own evidence")
	check(j.actor==15 and supply(d24.world.spell.response)==[1,1,0,0],"claim only")
	var d28 := advance(s,28)
	check(s.read_spatial("presences",15).site_id==63 and supply(d28.world.spell.response)==[1,0,1,0],"physical pickup")
	var d29 := advance(s,29)
	check(s.read_spatial("presences",15).site_id==0,"carrying between sites")
	interrupted(d29)
	var d33 := advance(s,33)
	var d34 := advance(s,34)
	var first: Dictionary = events(d34,"island.water_crops")[0]
	check(first.actors==[15] and first.targets==[60] and first.facts.cells.size()==3 and first.tick==34,"localized delivery")
	for row: Array in first.facts.cells:
		var cell: Dictionary = d34.world.spell.cells[row[0]-1]
		check(row[1]==d33.world.spell.cells[row[0]-1].water and row[2]==row[1]+Spell.BUCKET and cell.water==row[2]-Spell.DRY and cell.state=="recovering","water then weather")
	check(d34.world.spell.divine==initial.world.spell.divine and d34.world.spell.cells[3].state=="stressed","no cost or blanket benefit")
	print("CHAIN evidence=",evidence," decision=",j.decision," reserved=",j.anchor,
		" pickup=",d28.world.spell.response.trips[0].anchor," water=",first.event_id," cells=",first.facts.cells)
	var d36 := advance(s,36)
	var contest: Array = d36.world.spell.response.trips.filter(func(x):return x.action=="fetch_water")
	check(contest.size()>=2 and contest[0].actor==23 and contest[0].phase=="reserved" and contest[1].phase=="blocked"
		and contest[1].reason=="Last load claimed" and supply(d36.world.spell.response)==[0,1,0,1],"last unit")
	print("CONTENTION ",contest.map(func(x):return [x.actor,x.phase,x.reason]))
	var d37 := advance(s,37)
	var d38 := advance(s,38)
	check(d37.world.spell.cells[3].severe==6 and d38.world.spell.cells[3].state=="damaged","irreversible seventh tick")
	check(events(d38,"island.tend_crops").size()==1 and d38.world.spell.cells[0].state=="healthy","tended wet beds")
	for d: Dictionary in [d37,d38]:
		var edge := copy_of(d)
		cast_at(edge,"rain",0)
		var cell: Dictionary = edge.snapshot().world.spell.cells[3]
		check(cell.state==("recovering" if d.world.tick==37 else "damaged"),"rain respects threshold")
		print("EDGE bed=4 rain=",d.world.tick," state=",cell.state)
	var d46 := advance(s,46)
	check(supply(d46.world.spell.response)==[0,0,0,2],"depleted")
	var d66 := advance(s,66)
	check(Spell.workable(d66.world.spell,1,true).is_empty() and Spell.workable(d66.world.spell,1,false).is_empty(),"lost plot ineligible")
	check(Spell.workable(d66.world.spell,0,false).is_empty(),"no tending dry beds")
	var a := advance(s,84)
	cast_at(s,"rain",1)
	check(s.preview_power("growth",1).get("error")=="Crops permanently lost" and s.snapshot().world.spell.response.harvest==a.world.spell.response.harvest,"after harvest water cannot revive")
	check(s.snapshot().world.spell.cells[9].state=="damaged" and s.snapshot().world.spell.cells[9].water>0,"wet soil and dead crop")
	var w := World.new()
	var l := Ledger.new()
	w.restore_validated(d34.world)
	l.restore_validated(d34.ledger)
	check(not Response.progress(w,l) and w.snapshot()==d34.world and l.snapshot()==d34.ledger,"duplicate delivery")
	var retry := copy_of(d33)
	var index: Dictionary = retry._ledger._index
	retry.abort=true
	check(not retry.advance_time(1) and retry.snapshot()==d33 and is_same(index,retry._ledger._index),"rollback staged water")
	retry.abort=false
	check(retry.advance_time(1) and retry.snapshot()==d34 and retry.advance_time(32) and retry.snapshot()==d66,"exact clean retry")
	for d: Dictionary in [d24,d29,d34]:
		var wet := copy_of(d)
		cast_at(wet,"rain",0)
		var result := advance(wet,35)
		var expected := [1,0,0,1] if d.world.tick==34 else [2,0,0,0]
		check(supply(result.world.spell.response)==expected and result.world.spell.divine.reserve==3,"rain in flight or same tick")
		if d.world.tick==34: check(events(result,"island.rain")[0].event_id>first.event_id,"delivery precedes same tick command")
		print("RAIN t=",d.world.tick," supply=",supply(result.world.spell.response))
	for name in ["actor","decision","start","end","effect","site","home","anchor","plot","free","held","carried","delivered"]:
		for value in [true,1.0]: tamper(s,d29,name,value)
	tamper(s,d29,"free",2)
	tamper(s,d29,"effect",35)
	tamper(s,d29,"decision",j.decision+1)
	tamper(s,d66,"harvest",{"beds":[9,9,9]})
	for key in ["tick","target","serial"]:
		for value in [false,1.0]:
			var bad: Dictionary = s.preview_power("sign",{"x_cm":0,"z_cm":0})
			bad[key]=value
			reject(s,bad)
	var changed: Dictionary = d34.duplicate(true)
	changed.ledger.events[first.event_id-1].facts.cells[0][2]+=1
	check(not disk.validate(disk.make_envelope(changed)).ok,"signed labor forgery")
	print("BOUNDARIES checks=",checks," failures=",failures)
	quit(int(failures>0))
