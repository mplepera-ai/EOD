extends SceneTree
const Scene = preload("res://preview/sacred_focus.tscn")
func _initialize() -> void:
	call_deferred("run")

func counts() -> Array:
	return ["replay","history","full_state","encode"].map(func(key): return Engine.get_meta(key,0))

func run() -> void:
	var game = Scene.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	await process_frame
	var s = game.session
	var base := counts()
	assert(base[0]>0 and base[1]>0 and base[2]>0)
	for stop in [20,56,108,300,600,1080,1800]:
		var last: int = game.fields.tick
		assert(s.advance_time(stop-last-1) and s.advance_time(1))
		if stop==20: assert(s.cast_power(s.preview_power("rain",0)).ok)
		assert(game.refresh())
		game._sync()
		assert(game.fields.tick==stop and game.coordinator.inspection()!=null)
		print("TRACE ",stop," ",counts()," ",JSON.stringify(s.live_work()))
		assert(counts()==base)
	var snapshot: Dictionary = s.snapshot()
	assert(s.restore_candidate(snapshot))
	var events: Array = snapshot.ledger.events
	var ledger = s._ledger
	var maintenance = s.Maintenance.new()
	maintenance.seed_causes(ledger)
	assert(ledger.latest_causes()==maintenance._latest)
	assert(ledger.claims()==events.filter(func(e):return e.source_system=="human.conversation"))
	assert(ledger.social_records()==events.filter(func(e):return e.source_system=="human.conversation" or (e.source_system=="human.meaning" and e.event_type=="human.memory_created")))
	assert(ledger.display(snapshot.world.spell).events==events.filter(func(e):return e.source_system in ["human.conversation","human.meaning","island.spell"] or e.event_type=="human.focus_built"))
	var checked := counts()
	assert(checked[0]>base[0] and checked[1]>base[1] and checked[2]>base[2])
	assert(s.advance_time(1) and game.refresh())
	game._sync()
	assert(counts()==checked)
	print("TRACE_OK ",base," ",checked)
	quit()
