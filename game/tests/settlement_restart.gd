extends "res://tests/witness_restart.gd"
const TIMES := {"transit":3,"before":7,"after":8,"home":12,"rain":20,"talk":24,"finish":72}

func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	var s := Session.new()
	var disk := Saves.new()
	if mode in ["write","repeat"]:
		s = Island.create(true,true,true)
		assert(s.awaken("settlement"))
		s.draw_random(STREAM)
	else:
		assert(mode in ["transit","before","after"])
		var read := disk.load_slot(mode,false)
		assert(read.ok and s.restore_candidate(read.snapshot))
	for slot: String in TIMES:
		var now: int = s.snapshot().world.tick
		if now>TIMES[slot]: continue
		assert(s.advance_time(TIMES[slot]-now))
		if slot=="rain": assert(s.cast_power(s.preview_power("rain",0)).ok)
		if mode=="write" and slot in ["transit","before","after"]: assert(disk.save_snapshot(slot,s.snapshot()).ok)
		print("BOUNDARY ",slot)
		report(s)
		var data: Dictionary = s.snapshot()
		var jobs: Array = data.world.spell.jobs
		var completed := 0
		var claims := []
		var observers := []
		for e: Dictionary in data.ledger.events:
			if e.event_type=="human.task_completed" and e.actors==[9] and e.tick<=8: completed+=1
			if e.event_type=="human.claim_shared": claims.append([e.event_id,e.actors[0],e.targets[0]])
		for m: Dictionary in data.world.memories:
			if m.encoded_facts.get("sight")=="steadier": observers.append(m.owner_id)
		var p := s.read_spatial("presences",9)
		print("actor=9 site=",p.site_id," at=",[p.x_cm,p.z_cm]," ",p.state," hunger=",s.read_human("villagers",9).needs.hunger_bps,
			" first meal=",completed," observers=",observers," claims=",claims," trips=",digest(jobs)," spatial=",digest(data.world.spatial))
		assert(completed==int(data.world.tick>=8))
		if slot=="transit":
			var quote := s.preview_power("heal",9)
			assert(quote.location=={"x_cm":p.x_cm,"z_cm":p.z_cm} and s.cast_power(quote).ok)
	print("next=",s.draw_random(STREAM))
	print("SETTLEMENT_RESTART_OK")
	quit()
