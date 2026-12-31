extends SceneTree
## Debug-only V3 controls. No saved profiles or sibling code.
const Run = preload("crew_run.gd")
const Care = Run.Care
const Cases = Run.Cases

func _initialize() -> void:
	var valid_probe_args: bool = OS.is_debug_build() and OS.get_cmdline_user_args().size()==1
	assert(valid_probe_args)
	if OS.is_debug_build():
		var fixture_matches: bool = FileAccess.get_sha256(Cases.HOME)=="f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff"
		assert(fixture_matches)
	var out := OS.get_cmdline_user_args()[0]
	for key in Run.KEYS:
		var run := Run.new(key)
		var input := run.home.duplicate(true)
		var fixed := run.supplier.data.duplicate(true)
		var result := run.replay()
		assert(run.failure.is_empty() and run.done and run.tick<Run.LIMIT)
		assert(run.home==input and run.supplier.data==fixed)
		var second_replay = Run.new(key).replay()
		assert(result==second_replay)
		if OS.is_debug_build():
			var site_has_expected_load: bool = run.supplier.total("site")==(3 if key=="shortage" else 6)
			assert(site_has_expected_load)
			var no_unclaimed_timber: bool = not run.supplier.total("cargo") and not run.supplier.total("loose")
			assert(no_unclaimed_timber)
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
	if OS.is_debug_build():
		var mutual_visit: bool = ok=="socialize" and Care.pair(ok,ok)==["socialize","socialize"]
		assert(mutual_visit)
		var unanswered_visit = Care.pair(ok,"idle")
		assert(unanswered_visit==["idle","idle"])
	for key in ["eat","rest"]:
		var need: String = Care.Daily.PRESSURE[key]
		v.needs[need] += 1
		var wait := Care.before_visit(v,"",true)
		if OS.is_debug_build():
			var partner_waits: bool = wait=="await_"+key and Care.pair(ok,wait)==["idle",wait]
			assert(partner_waits)
			var reversed_pair = Care.pair(wait,ok)
			assert(reversed_pair==[wait,"idle"])
		v.current_intent = {"action_key":key,"target_id":0}
		if OS.is_debug_build():
			var repeat_request = Care.before_visit(v,"",true)
			assert(repeat_request==wait)
		v.current_intent = null
		if OS.is_debug_build():
			var booked_service = Care.before_visit(v,key,true)
			assert(booked_service==key)
		v.needs[need] -= 1
		if OS.is_debug_build():
			var after_service = Care.before_visit(v,"",true)
			assert(after_service=="socialize")
		var both_busy = Care.pair("eat","rest")
		assert(both_busy==["eat","rest"])
	for key in ["meal","rest"]:
		var edge := 1000 if key=="meal" else 800
		for pressure in [edge-1,edge]:
			var test := Run.new(key)
			if key=="meal": test.hunger_at_half = pressure
			else: test.fatigue_at_pickup = pressure
			test.replay()
			if OS.is_debug_build():
				var delivery_complete: bool = not test.failure and test.supplier.total("site")==6
				assert(delivery_complete)
			var count := 0
			for e in test.events:
				if e.op=="receipt" and e.record.action==key: count += 1
			if OS.is_debug_build():
				var expected_breaks = int(pressure>=edge)
				assert(count==expected_breaks)
	var no_mat := Run.new("rest")
	no_mat.supplier.data.answers.oak_rest.erase("rest_place")
	no_mat.replay()
	if OS.is_debug_build():
		var missing_mat_holds_cargo: bool = no_mat.failure and no_mat.supplier.cargo().size()==2 and no_mat.supplier.total("site")==0
		assert(missing_mat_holds_cargo)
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
	if OS.is_debug_build():
		var overload_rejected: bool = overload.failure and overload.supplier.total("loose")==3 and overload.supplier.total("cargo")==0
		assert(overload_rejected)
	var missing := Run.new("supply")
	missing.supplier.data.answers.erase("oak")
	missing.replay()
	assert(missing.failure and missing.tick==Run.LIMIT and missing.supplier.seen.is_empty())
	var expired := Run.new("supply")
	until(expired,21)
	expired.crew[202].expires = 22
	expired.advance()
	if OS.is_debug_build():
		var expired_claim_holds_cargo: bool = expired.failure and expired.supplier.cargo()==["301-1","301-2"] and expired.supplier.total("site")==0
		assert(expired_claim_holds_cargo)
	print("GRANTS_OK delayed, wrong worker, outdated, wrong task, expired, empty, missing, cargo held after expiry")

func check_receipts() -> void:
	var run := Run.new("supply")
	var w: Dictionary = run.crew[201]
	until(run,4)
	var early_work = run.supplier.observe(w,"half",run.tick)
	assert(early_work.is_empty())
	until(run,9)
	var same_tick_work_refused: bool = w.arrived==run.tick and run.supplier.observe(w,"half",run.tick).is_empty()
	assert(same_tick_work_refused)
	until(run,11)
	var duplicate_work = run.supplier.observe(w,"half",run.tick+1)
	assert(duplicate_work.is_empty())
	var other: Dictionary = run.crew[202]
	until(run,20)
	var same_tick_pickup_refused: bool = other.arrived==run.tick and run.supplier.observe(other,"pickup",run.tick).is_empty()
	assert(same_tick_pickup_refused)
	var wrong := other.duplicate(true)
	wrong.pos = [0,0]
	var wrong_location = run.supplier.observe(wrong,"pickup",run.tick+1)
	assert(wrong_location.is_empty())
	wrong = other.duplicate(true)
	wrong.claim += 1
	var wrong_claim = run.supplier.observe(wrong,"pickup",run.tick+1)
	assert(wrong_claim.is_empty())
	until(run,21)
	var early_delivery = run.supplier.observe(other,"deliver",run.tick+1)
	assert(early_delivery.is_empty())
	until(run,27)
	var retry := other.duplicate(true)
	var delivery: Dictionary = run.supplier.data.receipts["oak_pair/deliver"]
	delivery.site = 999
	var wrong_site = run.supplier.observe(retry,"deliver",28)
	if OS.is_debug_build():
		var wrong_site_refused: bool = wrong_site.is_empty() and run.supplier.total("site")==0
		assert(wrong_site_refused)
	delivery.site = 501
	wrong = retry.duplicate(true)
	wrong.pos = [200,400]
	var wrong_position = run.supplier.observe(wrong,"deliver",run.tick+1)
	assert(wrong_position.is_empty())
	until(run,28)
	var duplicate_delivery = run.supplier.observe(retry,"deliver",run.tick)
	if OS.is_debug_build():
		var duplicate_refused: bool = duplicate_delivery.is_empty() and run.supplier.total("site")==2
		assert(duplicate_refused)
	var relief := Run.new("relief")
	until(relief,10)
	var old: Dictionary = relief.crew[201].duplicate(true)
	until(relief,12)
	assert(relief.crew[202].stage=="pending" and relief.crew[202].pos==[100,0])
	var stale_cut = relief.supplier.observe(old,"cut",13)
	assert(stale_cut.is_empty())
	var contested := Run.new("last_log")
	until(contested,64)
	for worker in contested.crew.values():
		assert(worker.stage=="pending" and not worker.claim)
		var unclaimed_pickup = contested.supplier.observe(worker,"pickup",65)
		assert(unclaimed_pickup.is_empty())
	print("RECEIPTS_OK early actions, same tick, wrong point, wrong claim, duplicate work and delivery, stale handoff, approach only")
