extends "res://preview/witness_capture.gd"
const Stories = preload("res://preview/stories_travel.tscn")

func run() -> void:
	game = Stories.instantiate()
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
	assert(game.pending.target==0 and game.fields.tick==20)
	game.cast.pressed.emit()
	assert(game.pulses.size()==9 and game.exchanges.is_empty())
	game.animate_attention(4)
	game.valley._process(4)
	game.time_controls.buttons.Fast.pressed.emit()
	game._process(1.0)
	game.time_controls.buttons.Pause.pressed.emit()
	assert(game.fields.tick==24 and game.exchanges.size()==2 and game.pulses.is_empty())
	game.animate_attention(0.25)
	await capture("01-talk")
	game.animate_attention(4)
	game.checkpoint(false)
	game.checkpoint(true)
	assert(game.notice=="Checkpoint restored" and game.exchanges.is_empty())
	for pair in [[7,"02-speaker","Saw"],[6,"03-listener","Heard from"],[9,"04-both","Saw"],[25,"05-control","No story"]]:
		touch(game.world.pool().visual_position(pair[0])+Vector3.UP*1.5)
		await process_frame
		await process_frame
		var card: Dictionary = game.panel.card()
		print("CARD ",pair[0]," ",card.get("evidence"))
		assert(game.panel.visible and card.entity_id==pair[0] and pair[2] in card.evidence.title)
		if pair[0]==9: assert("Heard from" in card.evidence.line)
		await capture(pair[1])
		game.panel.clear_requested.emit()
	game.set_speed("Fast")
	for i in 3: game._process(1.0)
	game.set_speed("Pause")
	game.animate_attention(4)
	touch(game.world.pool().visual_position(12)+Vector3.UP*1.5)
	await process_frame
	await process_frame
	assert(game.fields.tick==36 and game.panel.card().evidence.line.ends_with("?"))
	print("CARD 12 ",game.panel.card().evidence)
	await capture("06-tentative")
	game.restart.pressed.emit()
	await scene_changed
	game = current_scene
	game.set_process(false)
	assert(game.fields.tick==0 and game.fields.reserve==5 and game.exchanges.is_empty())
	game.buttons.sign.pressed.emit()
	touch(Vector3(12,0.2,-5))
	game.cast.pressed.emit()
	game.set_speed("Fast")
	for i in 3: game._process(1.0)
	assert(game.fields.tick==12 and game.exchanges.size()>0)
	assert(game.fx.active_sign==-1 and game.fx.lights.get_child_count()==0)
	print("EXPIRED SIGN conversations=",game.exchanges.size()," lights=0")
	print("STORY_CAPTURE_OK")
	quit()
