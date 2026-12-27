extends "res://tests/witness_restart.gd"
const TIMES := {"transit":29,"transition":34,"contention":36,"harvest":66,"after":76,"continued":96}

func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	var s := Session.new()
	var disk := Saves.new()
	if mode in ["write","repeat"]:
		s=Island.create(true,true,true,true)
		assert(s.awaken("drought"))
		s.draw_random(STREAM)
	else:
		assert(mode in ["transit","transition","after"])
		var result := disk.load_slot(mode,false)
		assert(result.ok and s.restore_candidate(result.snapshot))
	for slot: String in TIMES:
		var now: int = s.snapshot().world.tick
		if now>TIMES[slot]: continue
		assert(s.advance_time(TIMES[slot]-now))
		var data: Dictionary = s.snapshot()
		if mode=="write" and slot in ["transit","transition","after"]:
			assert(disk.save_snapshot(slot,data).ok)
		print("BOUNDARY ",slot)
		report(s)
		var r: Dictionary = data.world.spell.response
		var count: int = data.ledger.events.filter(func(e):return e.event_type=="island.water_crops").size()
		assert(r.free+r.held+r.carried+r.delivered==2 and r.delivered==count)
		assert(count==(0 if slot=="transit" else (1 if slot in ["transition","contention"] else 2)))
		var claim_ids := []
		for e: Dictionary in data.ledger.events:
			if e.event_type=="human.claim_shared": claim_ids.append([e.event_id,e.actors[0],e.targets[0]])
		print("supply=",[r.free,r.held,r.carried,r.delivered]," harvest=",r.harvest," claims=",claim_ids,
			" cells=",digest(data.world.spell.cells)," trips=",digest(r.trips)," spatial=",digest(data.world.spatial))
		if slot=="after": assert(s.cast_power(s.preview_power("sign",{"x_cm":1200,"z_cm":-500})).ok)
	print("next=",s.draw_random(STREAM))
	print("DROUGHT_RESTART_OK")
	quit()
