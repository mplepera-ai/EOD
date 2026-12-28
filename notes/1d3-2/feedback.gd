extends "res://preview/drought_capture.gd"
const Play = preload("res://preview/sacred_focus.tscn")

func run() -> void:
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_speed("Pause")
	await process_frame
	var mark := int(OS.get_cmdline_user_args()[1])
	assert(game.session.advance_time(20))
	assert(game.session.cast_power(game.session.preview_power("rain",0)).ok)
	assert(game.session.advance_time(mark-20) and game.refresh())
	game._sync()
	var checkpoint: Dictionary = game.session.snapshot()
	if "warm" in OS.get_cmdline_user_args():
		for i in 12: await process_frame
	for key in [KEY_F7,KEY_F8]:
		var start := Time.get_ticks_usec()
		var previous := start
		var peak := 0
		var frames := 0
		var feedback := ""
		var input := InputEventKey.new()
		input.keycode=key
		input.pressed=true
		game._unhandled_key_input(input)
		assert(game.checkpoint_worker)
		var worker = game.checkpoint_worker
		game._unhandled_key_input(input)
		assert(is_same(worker,game.checkpoint_worker))
		var camera: Dictionary = game.camera_controller.state()
		var paused: int = game.fields.tick
		while game.checkpoint_worker:
			await process_frame
			var now := Time.get_ticks_usec()
			peak=maxi(peak,now-previous)
			previous=now
			frames+=1
			if not game.checkpoint_worker: break
			assert(game.coordinator.runner.status().speed=="Pause" and game.fields.tick==paused)
			if frames==3:
				var wheel := InputEventMouseButton.new()
				wheel.position=Vector2(620,320)
				wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
				wheel.pressed=true
				game.handle_world_input(wheel)
				assert(camera!=game.camera_controller.state())
				game.set_speed("Fast")
				assert(game.coordinator.runner.status().speed=="Pause")
			if "Paused" in game.condition.text:
				if feedback=="": await capture("feedback-"+str(key))
				feedback=game.condition.text
		print("IO ",key," elapsed_us=",Time.get_ticks_usec()-start," frames=",frames," max_gap_us=",peak," label=",feedback," notice=",game.notice)
		assert(frames>3 and not feedback.is_empty() and game.session.snapshot()==checkpoint)
		if key==KEY_F7:
			assert(game.notice=="Checkpoint saved" and game.session.advance_time(12) and game.refresh())
			game._sync()
		else: assert(game.notice=="Checkpoint restored" and game.fields.tick==mark)
	print("FEEDBACK_OK ",mark)
	quit()
