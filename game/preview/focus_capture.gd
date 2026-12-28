extends "res://preview/drought_capture.gd"
const Play = preload("res://preview/sacred_focus.tscn")

func inspect(id: int, label: String) -> void:
	var before: Dictionary = game.session.snapshot()
	touch(game.world.pool().visual_position(id)+Vector3.UP*1.5)
	await process_frame
	await process_frame
	print(label," ",game.panel.card())
	assert(game.panel.card().get("entity_id")==id)
	await capture(label)
	game.panel.clear_requested.emit()
	assert(game.session.snapshot()==before)

func run() -> void:
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	game.play_clock = game.PlayClock.new(func(): return simulated_us)
	await process_frame
	await process_frame
	game.set_speed("Pause")
	await advance_to(20)
	use_power("rain",Vector3(-20,0.2,-10))
	await advance_to(24)
	await capture("01-story")
	await inspect(6,"02-listener")
	await inspect(7,"03-witness")
	await advance_to(52)
	assert(game.sacred.pending.phase=="willing")
	await capture("04-assembly")
	await game.checkpoint(false)
	await advance_to(56)
	assert(game.sacred.object==105)
	await game.checkpoint(true)
	assert(game.fields.tick==52 and not game.world.pool().mapping().has(105))
	game.cancel_target()
	await advance_to(60)
	assert(game.sacred.object==105 and game.fields.reserve==4)
	await inspect(105,"05-cairn")
	await advance_to(79)
	assert(game.sacred.pending.action=="attend_focus")
	await capture("06-visit")
	await advance_to(103)
	assert(game.sacred.pending.action=="pray" and game.fields.reserve==5)
	await capture("07-prayer")
	await replay()
	await advance_to(67)
	assert(game.sacred.object==0 and game.counts.recognition==0)
	await capture("08-silence")
	print("FOCUS_CAPTURE_OK")
	quit()
