extends "checkpoints.gd"

# First checkpoint input after scene creation. A separate process supplied
# the old bytes. Include first rendering costs, as for the cold writer.
func run() -> void:
	mark=int(OS.get_cmdline_user_args()[1])
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_speed("Pause")
	await process_frame
	slot=game.store.slot_path("focus")
	assert(FileAccess.file_exists(slot))
	var control:=preload("res://app/gameplay/starting_island.gd").create(true,true,true,true,true)
	assert(control.awaken("focus") and control.advance_time(20))
	assert(control.cast_power(control.preview_power("rain",0)).ok and control.advance_time(mark-20))
	expected=control.snapshot()
	await op(KEY_F8,"first_read")
	print("COLD_READ_OK ",mark)
	quit()
