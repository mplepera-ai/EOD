extends "res://preview/drought_capture.gd"
const Play = preload("res://preview/sacred_focus.tscn")
const Codec = preload("res://persistence/codecs/canonical_json.gd")

func run() -> void:
	game = Play.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_speed("Pause")
	for i in 6: await process_frame
	var args := OS.get_cmdline_user_args()
	var mode := args[1]
	var goal := int(args[2])
	assert(game.fields.tick==0 and Engine.time_scale==1.0)
	var times := PackedInt64Array()
	var previous := Time.get_ticks_usec()
	var start := previous
	var tick := 0
	var high := 0.0
	var late := 0
	print("DESKTOP ",mode," ",goal," ",Time.get_datetime_string_from_system(true)," UTC")
	game.time_controls.buttons[mode].pressed.emit()
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var gap := now-previous
		times.append(gap)
		previous = now
		var state: Dictionary = game.coordinator.runner.status()
		assert(state.error.is_empty() and state.speed==mode and game.coordinator.last_error.is_empty())
		high = maxf(high,state.pending_ticks)
		if state.catching_up: late+=1
		if gap>=150000: print("GAP ",game.fields.tick," ",gap)
		if game.fields.tick!=tick:
			tick=game.fields.tick
			print("T ",tick," ",now-start," ",state.pending_ticks," ",times.size()," ",gap)
			if tick==20:
				game.buttons.rain.pressed.emit()
				touch(Vector3(-20,0.2,-10))
				assert(game.pending.power=="rain" and game.pending.target==0)
				game.cast.pressed.emit()
				assert(game.fields.divine.showers==1)
			if tick==56:
				assert(game.sacred.object==105 and game.sacred.cause==486)
				assert(game.session.event(486).actors==[6,12,13])
			if tick in [60,600,1080]:
				var id := 12 if tick==60 else 105
				touch(game.world.pool().visual_position(id)+Vector3.UP*1.5)
				assert(game.panel.card().get("entity_id")==id)
				print("CARD ",tick," ",JSON.stringify(game.panel.card()))
			if tick in [66,612,1092]: game.panel.clear_requested.emit()
		if tick>=goal and (mode!="1x" or now-start>=goal*1000000): break
	game.set_speed("Pause")
	var elapsed := previous-start
	times.sort()
	print("SUMMARY ",JSON.stringify({"mode":mode,"elapsed_us":elapsed,"ticks":tick,"frames":times.size(),
		"pending":game.coordinator.runner.status().pending_ticks,"max_pending":high,"backlog_frames":late,
		"median_us":times[int(times.size()*0.5)],"p95_us":times[int(times.size()*0.95)],"max_us":times[-1]}))
	await capture("endpoint")
	print("DIGEST ",tick," ",Codec.new().encode(game.session.snapshot()).sha256_text())
	print("DESKTOP_OK ",Time.get_datetime_string_from_system(true))
	quit()
