extends "res://preview/drought_capture.gd"
const Play=preload("res://preview/sacred_focus.tscn")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
func run() -> void:
	var mark:=int(OS.get_cmdline_user_args()[1])
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_speed("Pause")
	for i in 8: await process_frame
	assert(game.session.advance_time(20) and game.session.cast_power(game.session.preview_power("rain",0)).ok)
	assert(game.session.advance_time(mark-20) and game.refresh())
	game._sync()
	var prior:Dictionary=game.session.snapshot()
	game.checkpoint(false)
	while game.checkpoint_worker and not game.checkpoint_worker.is_started(): await process_frame
	assert(game.checkpoint_worker.is_alive())
	var start:=Time.get_ticks_usec()
	game.free()
	print("JOIN ",mark," ",Time.get_ticks_usec()-start)
	var loaded:=Job.read("focus")
	assert(loaded.ok and loaded.session.snapshot()==prior)
	print("QUIT_OK ",mark)
	quit()
	return
