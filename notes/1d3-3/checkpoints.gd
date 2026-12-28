extends "res://preview/drought_capture.gd"
const Play=preload("res://preview/sacred_focus.tscn")
var mark:int
var expected:Dictionary
var slot:String
func op(key: int,kind:String) -> void:
	print("START ",mark," ",kind," ",key)
	var event:=InputEventKey.new()
	event.keycode=key
	event.pressed=true
	var start:=Time.get_ticks_usec()
	var last:=start
	var peak:=0
	var frames:=0
	var feedback:=0
	var before:int=game.fields.tick
	game._unhandled_key_input(event)
	var worker=game.checkpoint_worker
	assert(worker and game.power=="" and game.pending.is_empty())
	for k in [KEY_F7,KEY_F8]:
		event.keycode=k
		game._unhandled_key_input(event)
		assert(is_same(worker,game.checkpoint_worker))
	while game.checkpoint_worker:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		peak=maxi(peak,now-last)
		last=now
		frames+=1
		if not game.checkpoint_worker: break
		assert(game.fields.tick==before and game.restart.disabled and game.buttons.rain.disabled)
		if not feedback and "history" in game.condition.text: feedback=now-start
		if frames==2:
			var camera: Dictionary=game.camera_controller.state()
			var wheel:=InputEventMouseButton.new()
			wheel.position=Vector2(620,320)
			wheel.button_index=MOUSE_BUTTON_WHEEL_DOWN
			wheel.pressed=true
			game.handle_world_input(wheel)
			assert(camera!=game.camera_controller.state())
			game.set_speed("Fast")
			assert(game.coordinator.runner.status().speed=="Pause")
	var end:=Time.get_ticks_usec()
	print("IO ",JSON.stringify({"mark":mark,"kind":kind,"elapsed":end-start,"frames":frames,"gap":peak,"feedback":feedback,"notice":game.notice,"bytes":FileAccess.get_file_as_bytes(slot).size()}))
	assert(not game.restart.disabled and not game.buttons.rain.disabled and frames>2 and feedback>0)
	assert(game.notice==("Checkpoint saved" if key==KEY_F7 else "Checkpoint restored from backup" if kind=="recovery" else "Checkpoint restored"))
	assert(game.fields.tick==mark and game.session.snapshot()==expected)

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	mark=int(args[1])
	var warm:=args[2]=="warm"
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_speed("Pause")
	await process_frame
	slot=game.store.slot_path("focus")
	assert(not FileAccess.file_exists(slot))
	assert(game.session.advance_time(20) and game.session.cast_power(game.session.preview_power("rain",0)).ok)
	assert(game.session.advance_time(mark-20) and game.refresh())
	game._sync()
	expected=game.session.snapshot()
	if warm:
		for i in 12: await RenderingServer.frame_post_draw
	game.buttons.rain.pressed.emit()
	await op(KEY_F7,"fresh")
	var first:=FileAccess.get_file_as_bytes(slot)
	assert(game.session.advance_time(12) and game.refresh())
	game._sync()
	await op(KEY_F8,"primary")
	await op(KEY_F7,"replacement")
	assert(FileAccess.get_file_as_bytes(slot+".bak")==first and first!=FileAccess.get_file_as_bytes(slot))
	var f:=FileAccess.open(slot,FileAccess.WRITE)
	f.store_buffer(first.slice(0,40))
	f.close()
	assert(game.session.advance_time(12) and game.refresh())
	game._sync()
	await op(KEY_F8,"recovery")
	print("CHECKPOINTS_OK ",mark," ",args[2])
	quit()
