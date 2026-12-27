extends "res://preview/witness_capture.gd"
const Settlement = preload("res://preview/working_settlement.tscn")

func select_person(id: int) -> void:
	if game.panel.visible: game.panel.clear_requested.emit()
	touch(game.world.pool().visual_position(id)+Vector3.UP*1.5)
	await process_frame
	await process_frame
	assert(game.panel.visible and game.panel.card().entity_id==id)
	print("SELECT ",game.fields.tick," ",id," ",game.panel.card().activity)

func elapse(amount: int) -> void:
	game.time_controls.buttons.Fast.pressed.emit()
	game._process(amount/4.0)
	game.time_controls.buttons.Pause.pressed.emit()
	await process_frame

func run() -> void:
	game = Settlement.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	await process_frame
	await process_frame
	game.set_speed("Pause")
	await select_person(9)
	await capture("01-plan")
	await elapse(3)
	assert(game.panel.card().entity_id==9 and "Walking" in game.panel.card().activity)
	print("TRAVEL ",game.panel.card().activity)
	await capture("02-travel")
	await select_person(10)
	assert("Blocked" in game.panel.card().activity)
	await capture("03-blocked")
	await select_person(9)
	game.checkpoint(false)
	await elapse(3)
	await capture("04-arrived")
	await select_person(8)
	assert("Resting" in game.panel.card().activity)
	await capture("05-rest")
	game.checkpoint(true)
	assert(game.fields.tick==3 and game.notice=="Checkpoint restored")
	await select_person(9)
	await elapse(3)
	await elapse(2)
	assert(game.fields.tick==8 and "Done" in game.panel.card().activity)
	print("RESULT ",game.panel.card().activity)
	await capture("06-result")
	game.panel.clear_requested.emit()
	for i in 3: await elapse(4)
	game.buttons.rain.pressed.emit()
	touch(Vector3(-20,0.2,-10))
	assert(game.pending.target==0 and game.fields.tick==20)
	game.cast.pressed.emit()
	game.animate_attention(4)
	game.valley._process(4)
	await elapse(4)
	assert(game.exchanges.size()==2)
	await select_person(6)
	assert(game.panel.card().evidence.title=="Heard from 7")
	await capture("07-claim")
	game.restart.pressed.emit()
	await scene_changed
	game = current_scene
	game.set_process(false)
	assert(game.fields.tick==0 and game.fields.reserve==5)
	print("SETTLEMENT_CAPTURE_OK")
	quit()
