extends "res://tests/witness_restart.gd"
const Stories = preload("res://simulation/humans/story_exchange.gd")
const TIMES := {"before":23,"after":24,"expiry":47,"finish":72}

func checkpoint(s: RefCounted, slot: String) -> void:
	var data: Dictionary = s.snapshot()
	var tick: int = data.world.tick
	print("BOUNDARY ",slot)
	report(s)
	if tick<72:
		var next: int = tick+12-tick%12
		var choices := Stories.plan(data.world.spatial.presences,data.world.villagers,data.ledger.events,next)
		var pairs := []
		for pair: Dictionary in choices: pairs.append([pair.speaker,pair.listener,pair.anchor])
		print("eligible at ",next," before any new input ",pairs)
	for e: Dictionary in data.ledger.events:
		if e.source_system==Stories.SOURCE:
			print(e.event_id," t=",e.tick," ",e.actors," -> ",e.targets," ",e.facts.ordinal," ",e.facts.tone," draw=",e.facts.draw)

func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	var s := Session.new()
	var disk := Saves.new()
	if mode in ["write","repeat"]:
		s = Island.create(true,true)
		assert(s.awaken("stories"))
		s.draw_random(STREAM)
		assert(s.advance_time(20) and s.cast_power(s.preview_power("rain",0)).ok)
	else:
		assert(mode in ["before","after","expiry"])
		var loaded := disk.load_slot(mode,false)
		assert(loaded.ok and s.restore_candidate(loaded.snapshot))
	for slot: String in TIMES:
		var now: int = s.snapshot().world.tick
		if now>TIMES[slot]: continue
		if now==24 and slot=="expiry":
			assert(s.advance_time(2) and s.cast_power(s.preview_power("rain",0)).ok)
			now = 26
		assert(s.advance_time(TIMES[slot]-now))
		if mode=="write" and slot!="finish": assert(disk.save_snapshot(slot,s.snapshot()).ok)
		checkpoint(s,slot)
	print("next=",s.draw_random(STREAM))
	print("STORIES_RESTART_OK")
	quit()
