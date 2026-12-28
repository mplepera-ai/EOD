extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game = preload("res://preview/sacred_focus.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	game.set_speed("Pause")
	for i in 6: await process_frame
	game.time_controls.buttons["1x"].pressed.emit()
	var start=Time.get_ticks_usec()
	var init=0.0
	for ms in [16,250,16]:
		for i in (16 if ms==250 else 120):
			OS.delay_msec(ms)
			await process_frame
		var now=Time.get_ticks_usec()
		var state=game.coordinator.runner.status()
		var t=game.fields.tick+state.pending_ticks
		print("clock ",ms," real ",(now-start)*0.000001," credited ",t-init," tick ",game.fields.tick," ",state)
		start=now
		init=t
	quit()
