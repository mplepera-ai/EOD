extends SceneTree
## Debug-only V3 controls. No saved profiles or sibling code.
const Run = preload("crew_run.gd")
const Care = Run.Care
const Cases = Run.Cases

func _initialize() -> void:
	assert(OS.is_debug_build() and OS.get_cmdline_user_args().size()==1)
	assert(FileAccess.get_sha256(Cases.HOME)=="f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff")
	var out := OS.get_cmdline_user_args()[0]
	for key in Run.KEYS:
		var run := Run.new(key)
		var input := run.home.duplicate(true)
		var fixed := run.supplier.data.duplicate(true)
		var result := run.replay()
		assert(run.failure.is_empty() and run.done and run.tick<Run.LIMIT)
		assert(run.home==input and run.supplier.data==fixed)
		assert(result==Run.new(key).replay())
		assert(run.supplier.total("site")==(3 if key=="shortage" else 6))
		assert(not run.supplier.total("cargo") and not run.supplier.total("loose"))
		var file := FileAccess.open(out.path_join(key+".json"),FileAccess.WRITE)
		file.store_line(JSON.stringify(result))
		file.close()
		print("CREW ",key," through ",run.tick," events ",run.events.size()," receipts ",run.supplier.seen.size()," delivered ",run.supplier.total("site"))
	check_priority()
	check_grants()
	check_receipts()
	print("CREW_OK")
	quit()

func check_priority() -> void:
	var v := Cases.Store.villager_spec(1,-2000000)
	v.current_intent = null
	v.needs.social_bps = 10000
	v.traits.sociability = 10000
	v.needs.hunger_bps = 999
	v.needs.energy_bps = 799
	var ok := Care.before_visit(v,"",true)
	assert(ok=="socialize" and Care.pair(ok,ok)==["socialize","socialize"])
	assert(Care.pair(ok,"idle")==["idle","idle"])
	for key in ["eat","rest"]:
		var need: String = Care.Daily.PRESSURE[key]
		v.needs[need] += 1
		var wait := Care.before_visit(v,"",true)
		assert(wait=="await_"+key and Care.pair(ok,wait)==["idle",wait])
		assert(Care.pair(wait,ok)==[wait,"idle"])
		v.current_intent = {"action_key":key,"target_id":0}
		assert(Care.before_visit(v,"",true)==wait)
		v.current_intent = null
		assert(Care.before_visit(v,key,true)==key)
		v.needs[need] -= 1
		assert(Care.before_visit(v,"",true)=="socialize")
	assert(Care.pair("eat","rest")==["eat","rest"])
	for key in ["meal","rest"]:
		var edge := 1000 if key=="meal" else 800
		for pressure in [edge-1,edge]:
			var test := Run.new(key)
			if key=="meal": test.hunger_at_half = pressure
			else: test.fatigue_at_pickup = pressure
			test.replay()
			assert(not test.failure and test.supplier.total("site")==6)
			var count := 0
			for e in test.events:
				if e.op=="receipt" and e.record.action==key: count += 1
			assert(count==int(pressure>=edge))
	var no_mat := Run.new("rest")
	no_mat.supplier.data.answers.oak_rest.erase("rest_place")
	no_mat.replay()
	assert(no_mat.failure and no_mat.supplier.cargo().size()==2 and no_mat.supplier.total("site")==0)
	print("BREAKS_OK hunger 999 vs 1000, fatigue 799 vs 800, missing mat holds both logs")
	print("CARE_OK both thresholds, pending service, repeat, one-sided, willing pair and return to company")

func until(r: RefCounted, t: int) -> void:
	while r.tick<t and not r.done: r.advance()

func check_grants() -> void:
	var delayed := Run.new("supply")
	delayed.supplier.data.answers.oak.delay = 7
	until(delayed,6)
	assert(delayed.crew[201].pos==[0,0] and delayed.crew[201].stage=="pending")
	assert(delayed.supplier.seen.is_empty())
	delayed.replay()
	assert(delayed.tick==77 and not delayed.failure)
	for key in ["worker","revision","task","expires","units"]:
		var r := Run.new("supply")
		r.supplier.data.answers.oak[key] = 0
		until(r,5)
		assert(r.done and r.failure and r.supplier.seen.is_empty() and r.crew[201].pos==[0,0],key)
	var overload := Run.new("supply")
	overload.supplier.data.answers.oak_pair.units = 3
	overload.replay()
	assert(overload.failure and overload.supplier.total("loose")==3 and overload.supplier.total("cargo")==0)
	var missing := Run.new("supply")
	missing.supplier.data.answers.erase("oak")
	missing.replay()
	assert(missing.failure and missing.tick==Run.LIMIT and missing.supplier.seen.is_empty())
	var expired := Run.new("supply")
	until(expired,21)
	expired.crew[202].expires = 22
	expired.advance()
	assert(expired.failure and expired.supplier.cargo()==["301-1","301-2"] and expired.supplier.total("site")==0)
	print("GRANTS_OK delayed, wrong worker, outdated, wrong task, expired, empty, missing, cargo held after expiry")

func check_receipts() -> void:
	var run := Run.new("supply")
	var w: Dictionary = run.crew[201]
	until(run,4)
	assert(run.supplier.observe(w,"half",run.tick).is_empty())
	until(run,9)
	assert(w.arrived==run.tick and run.supplier.observe(w,"half",run.tick).is_empty())
	until(run,11)
	assert(run.supplier.observe(w,"half",run.tick+1).is_empty())
	var other: Dictionary = run.crew[202]
	until(run,20)
	assert(other.arrived==run.tick and run.supplier.observe(other,"pickup",run.tick).is_empty())
	var wrong := other.duplicate(true)
	wrong.pos = [0,0]
	assert(run.supplier.observe(wrong,"pickup",run.tick+1).is_empty())
	wrong = other.duplicate(true)
	wrong.claim += 1
	assert(run.supplier.observe(wrong,"pickup",run.tick+1).is_empty())
	until(run,21)
	assert(run.supplier.observe(other,"deliver",run.tick+1).is_empty())
	until(run,27)
	var retry := other.duplicate(true)
	var delivery: Dictionary = run.supplier.data.receipts["oak_pair/deliver"]
	delivery.site = 999
	assert(run.supplier.observe(retry,"deliver",28).is_empty() and run.supplier.total("site")==0)
	delivery.site = 501
	wrong = retry.duplicate(true)
	wrong.pos = [200,400]
	assert(run.supplier.observe(wrong,"deliver",run.tick+1).is_empty())
	until(run,28)
	assert(run.supplier.observe(retry,"deliver",run.tick).is_empty() and run.supplier.total("site")==2)
	var relief := Run.new("relief")
	until(relief,10)
	var old: Dictionary = relief.crew[201].duplicate(true)
	until(relief,12)
	assert(relief.crew[202].stage=="pending" and relief.crew[202].pos==[100,0])
	assert(relief.supplier.observe(old,"cut",13).is_empty())
	var contested := Run.new("last_log")
	until(contested,64)
	for worker in contested.crew.values():
		assert(worker.stage=="pending" and not worker.claim)
		assert(contested.supplier.observe(worker,"pickup",65).is_empty())
	print("RECEIPTS_OK early actions, same tick, wrong point, wrong claim, duplicate work and delivery, stale handoff, approach only")
