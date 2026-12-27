extends "res://tests/witness_restart.gd"
const TIMES := {"before":20,"assembly":52,"eve":55,"built":56,"visit":80,"continued":108}

func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	var s := Session.new()
	var disk := Saves.new()
	if mode in ["write","repeat"]:
		s=Island.create(true,true,true,true,true)
		assert(s.awaken("focus"))
		s.draw_random(STREAM)
		assert(s.advance_time(20))
		assert(s.cast_power(s.preview_power("rain",0)).ok)
	else:
		assert(mode in ["before","assembly","eve","built"])
		var result := disk.load_slot(mode,false)
		assert(result.ok and s.restore_candidate(result.snapshot))
	for slot: String in TIMES:
		var now: int = s.snapshot().world.tick
		if now>TIMES[slot]: continue
		assert(s.advance_time(TIMES[slot]-now))
		var data: Dictionary = s.snapshot()
		if mode=="write" and slot in ["before","assembly","eve","built"]:
			assert(disk.save_snapshot(slot,data).ok)
		print("BOUNDARY ",slot)
		report(s)
		var state: Dictionary = data.world.spell.sacred
		var built: Array = data.ledger.events.filter(func(e):return e.event_type=="human.focus_built")
		print("spatial=",digest(data.world.spatial)," collective=",digest(state)," reserve=",data.world.spell.divine.reserve)
		if data.world.tick<56:
			assert(not state.object and built.is_empty())
			continue
		assert(state.object==105 and state.cause==486 and built.size()==1)
		var obj: Dictionary = data.world.spatial.objects[-1]
		assert(obj.entity_id==105 and not obj.movable and obj.object_type=="sacred_focus")
		assert(obj.x_cm==-3400 and obj.z_cm==-600 and data.world.spatial.presences[-1].site_id==65)
		assert(built[0].actors==[6,12,13] and built[0].facts.claim==241 and built[0].facts.origin==176)
		print("object=",obj.entity_id," at=",obj.x_cm,",",obj.z_cm," cause=",state.cause," actors=",built[0].actors,
			" evidence=",digest(built[0].facts)," edges=",digest(data.ledger.edges))
	print("next=",s.draw_random(STREAM))
	print("FOCUS_RESTART_OK")
	quit()
