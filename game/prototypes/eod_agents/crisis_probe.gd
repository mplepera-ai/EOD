extends "day_probe.gd"
## Replay whole households. The second process can reverse the incoming bids
## to challenge order dependence without changing the actors or controller.
const Crisis = preload("crisis_run.gd")
const TestYard = Crisis.TestYard

func _controls(src: RefCounted) -> void:
	_bounds(src)
	assert(TestYard.roof_hold(false,false,3,true).begins_with("Shelter"))
	assert(TestYard.roof_hold(true,true,3,true).begins_with("Save"))
	assert(TestYard.roof_hold(true,false,2,true).begins_with("No spare"))
	assert(TestYard.roof_hold(true,false,3,false).begins_with("No safe"))
	assert(TestYard.roof_hold(true,false,3,true)=="")
	var blocked := Crisis.new(src,0,"surplus")
	blocked.yard.staging_clear = false
	blocked.simulate()
	assert(blocked.yard.shrine.is_empty() and blocked.yard.reserve==3)
	assert(blocked.yard.last_reason.begins_with("No safe"))
	print("STAGING_GUARD_OK shortage, emergency, unsafe site and separate three-unit supply")
	# One rested worker, three valid jobs. Aging protects routine work
	# from a fresh water round, but never from a real emergency.
	var r := Crisis.new(src,0,"quiet")
	var w: Dictionary = r.people[6]
	for need in w.person.needs: w.person.needs[need] = 0
	r.tick = 48
	r.yard._post(0,"mill")
	r.yard._post(48,"water")
	r.yard.emergency(48)
	var bids := []
	for o in r.yard.offers:
		var bid := r._bid(w,o)
		assert(not bid.is_empty())
		bids.append(bid)
	r._order_bids(bids)
	assert(bids.map(func(b: Array) -> int: return b[4])==[3,1,2])
	var award: Dictionary = r.yard.offers[0]
	r.yard.book(award,6,70)
	assert(not r.yard.can_receive(award.id,6,69) and not r.yard.can_receive(award.id,7,70))
	assert(not r.yard.can_receive(award.id,6,71) and r.yard.can_receive(award.id,6,70))
	r.yard.complete(award.id,6,70)
	assert(not r.yard.can_receive(award.id,6,70))
	print("AWARDS_OK emergency before aged job before routine water, early/late/wrong/duplicate rejected")

func _checks(r: RefCounted) -> void:
	var y: RefCounted = r.yard
	assert(r.finished and r.tick==Run.LENGTH)
	assert(y.stages.size()==(5 if y.scenario=="shortage" else 11))
	assert(y.shrine.size()==(5 if y.scenario in ["combined","surplus"] else 0))
	assert((y.first_loss>=0)==y.enabled("shortage"))
	assert((y.bridge>=0)==y.enabled("bridge"))
	assert((y.stopped>=0)==y.enabled("relief"))
	assert(y.alarms.size()==(4 if y.scenario=="combined" else (2 if y.scenario=="crops" else 0)))
	for a: Dictionary in y.alarms:
		assert(a.finish>a.start and a.finish-a.start<=96)
	for o: Dictionary in y.offers:
		if o.worker and o.end<=r.tick:
			assert(not y.can_receive(o.id,o.worker,o.end))
			assert(o.has("received")!=o.has("cancelled"))
		elif o.worker:
			assert(not y.can_receive(o.id,o.worker,o.end-1))
			assert(not y.can_receive(o.id,-1,o.end))
	for w: Dictionary in r.people.values():
		for e: Dictionary in w.events:
			if e.key=="socialize":
				var person := {"needs":{"hunger_bps":e.needs[0],"energy_bps":e.needs[1],"social_bps":e.needs[2]}}
				assert(Visits.clear_through(person,e.start,e.end))

func _initialize() -> void:
	assert(OS.is_debug_build())
	var args := OS.get_cmdline_user_args()
	var reverse := args[1]=="reverse"
	var src := Run.Source.new(false)
	var state: Dictionary = src.session.snapshot()
	var initial := JSON.stringify(src.initial)
	_controls(src)
	var out := FileAccess.open(args[0]+"/stress.jsonl",FileAccess.WRITE)
	for key in TestYard.CASES:
		for h in 4:
			var r := Crisis.new(src,h,key)
			r.reverse_bids = reverse
			r.simulate()
			_checks(r)
			var y: RefCounted = r.yard
			var site: Dictionary = src.initial.spatial.sites[h]
			var data := _record(r)
			data.center = [site.center_x_cm,site.center_z_cm]
			data.merge({"case":key,"incidents":y.journal,"shrine":y.shrine,"reserve":y.reserve,
				"alarms":y.alarms,"bridge":y.bridge,"stopped":y.stopped,"loss":y.first_loss,
				"delays":r.delays,"contests":r.contests,"responses":r.responses})
			var line := JSON.stringify(data)
			out.store_line(line)
			print("STRESS ",key," ",h," ",r.tick," ",line.sha256_text())
	out.close()
	assert(src.session.snapshot()==state and JSON.stringify(src.initial)==initial)
	print("CRISIS_OK all cases, receipt guards and immutable source")
	quit()
