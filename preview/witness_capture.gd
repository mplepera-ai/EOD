extends "res://preview/capture.gd"
const Scene = preload("res://preview/local_witnesses.tscn")
var game: Node

func touch(pos: Vector3) -> void:
	for down in [true,false]:
		var tap := InputEventScreenTouch.new()
		tap.position = game.camera.unproject_position(pos)
		tap.pressed = down
		game.handle_world_input(tap)

func run() -> void:
	game = Scene.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	await process_frame
	await process_frame
	game.time_controls.buttons.Fast.pressed.emit()
	for i in 5: game._process(1.0)
	game.time_controls.buttons.Pause.pressed.emit()
	game.animate_attention(4)
	game.buttons.rain.pressed.emit()
	touch(Vector3(-20,0.2,-10))
	assert(game.pending.target == 0 and game.fields.tick == 20)
	game.cast.pressed.emit()
	assert(game.pulses.size() == 9 and game.fields.reserve == 3)
	game.animate_attention(0.82)
	game.valley._process(0.48)
	await capture("01-shower")
	game.animate_attention(4.0)
	game.valley._process(4.0)
	for pair in [[13,"02-near"],[11,"03-cloud"],[7,"04-edge"],[25,"05-distant"]]:
		touch(game.world.pool().visual_position(pair[0])+Vector3.UP*1.5)
		await process_frame
		await process_frame
		assert(game.panel.visible and game.panel.card().entity_id==pair[0])
		print("CARD ",pair[0]," ",game.panel.card().evidence)
		await capture(pair[1])
		game.panel.clear_requested.emit()
	assert(game.pulses.is_empty() and game.fields.tick==20)
	print("WITNESS_CAPTURE_OK")
	quit()
