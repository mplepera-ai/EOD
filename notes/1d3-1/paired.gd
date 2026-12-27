extends "res://preview/focus_capture.gd"

func run() -> void:
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	await process_frame
	await process_frame
	game.set_speed("Pause")
	# A single WorldSession advance per interval avoids measuring frame cadence.
	assert(game.session.advance_time(20) and game.refresh())
	game._sync()
	use_power("rain",Vector3(-20,0.2,-10))
	assert(game.session.advance_time(40) and game.refresh())
	game._sync()
	game.animate_attention(5)
	game.valley._process(5)
	var before: Dictionary = game.session.snapshot()
	for id in [6,7,12,13,105]:
		game.camera_controller._focus=game.world.pool().visual_position(id)
		game.camera_controller._zoom=40
		game.camera_controller.sync_camera()
		await process_frame
		await inspect(id,str(id))
	assert(game.session.snapshot()==before)
	print("PAIRED_OK")
	quit()
