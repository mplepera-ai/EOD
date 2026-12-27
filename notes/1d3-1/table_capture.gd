extends "res://preview/focus_capture.gd"

func run() -> void:
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	await process_frame
	await process_frame
	game.set_speed("Pause")
	game.camera_controller._focus=Vector3(11,0,13)
	game.camera_controller._zoom=44
	game.camera_controller.sync_camera()
	game.buttons.move.pressed.emit()
	touch(Vector3(9,1,0))
	touch(Vector3(11.005,0.2,13.005))
	assert(game.pending.target=={"entity_id":68,"x_cm":1100,"z_cm":1300})
	game.cast.pressed.emit()
	await create_timer(0.7).timeout
	await advance_to(2)
	var before: Dictionary = game.session.snapshot()
	game.buttons.move.pressed.emit()
	touch(Vector3(11,1,13))
	touch(Vector3(8.205,0.2,22.505))
	assert(game.target=={"entity_id":68,"x_cm":820,"z_cm":2250})
	assert(game.cast.disabled and game.pending.is_empty() and game.condition.text=="Keep the table clear")
	assert(game.session.snapshot()==before and game.fields.reserve==4)
	await process_frame
	await capture("table")
	touch(Vector3(8.205,0.2,20.195))
	assert(not game.cast.disabled and game.pending.target.z_cm==2019)
	game.cast.pressed.emit()
	assert(game.fields.reserve==3 and game.fields.divine.serial==2)
	print("TABLE_OK preview rejected, neighbor committed")
	quit()
