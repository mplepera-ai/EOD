extends "res://preview/drought_capture.gd"
const Play=preload("res://preview/sacred_focus.tscn")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
class Refuse extends "res://preview/sacred_focus.gd":
	var refuse:=true
	func _start_job(task:Callable) -> Error:
		if refuse: return ERR_CANT_CREATE
		return super._start_job(task)

func key(code:int) -> void:
	for down in [true,false]:
		var e:=InputEventKey.new()
		e.keycode=code
		e.pressed=down
		Input.parse_input_event(e)
		await process_frame

func click(button:Button) -> void:
	for down in [true,false]:
		var e:=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=button.get_global_rect().get_center()
		e.pressed=down
		Input.parse_input_event(e)
		await process_frame

func finish() -> void:
	while game.checkpoint_worker: await process_frame
	assert(game.coordinator.runner.status().speed=="Pause" and not game.restart.disabled)

func run() -> void:
	var mark:=int(OS.get_cmdline_user_args()[1])
	if mark:
		game=Play.instantiate()
	else:
		# Instantiate the fault subclass directly. Replacing the script of
		# an initialized node would orphan its unparented HUD children.
		game=Refuse.new()
		game.name="SacredFocus"
		game.scene_file_path=Play.resource_path
		game.add_child(preload("res://presentation/world/world_root.tscn").instantiate())
	root.add_child(game)
	current_scene=game
	game.set_speed("Pause")
	for i in 8: await process_frame
	await click(game.time_controls.buttons.Fast)
	assert(game.coordinator.runner.status().speed=="Fast")
	while game.fields.tick<3: await process_frame
	await click(game.time_controls.buttons.Pause)
	assert(game.coordinator.runner.status().speed=="Pause")
	var prior:Dictionary=game.session.snapshot()
	var debt:float=game.coordinator.runner.status().pending_ticks
	await click(game.buttons.rain)
	touch(Vector3(-20,0.2,-10))
	assert(not game.pending.is_empty())
	await key(KEY_F7)
	await finish()
	assert("Could not start" in game.notice and game.session.snapshot()==prior and game.pending.is_empty())
	print("REFUSAL_OK ",game.notice)
	game.refuse=false
	await key(KEY_F8)
	await finish()
	assert("No valid" in game.notice and game.session.snapshot()==prior and game.coordinator.runner.status().pending_ticks==debt)
	print("MISSING_OK debt=",debt)
	await key(KEY_F7)
	assert(game.checkpoint_worker)
	game.restart.pressed.emit()
	game.arm("rain")
	game.confirm()
	game.checkpoint(true)
	assert(game.power=="" and game.session.snapshot()==prior)
	await finish()
	assert(game.notice=="Checkpoint saved" and game.coordinator.runner.status().pending_ticks==debt)
	assert(game.session.advance_time(2) and game.refresh())
	game._sync()
	game.checkpoint(true)
	while not game.checkpoint_worker.is_started(): await process_frame
	assert(game.session.advance_time(1) and game.refresh())
	game._sync()
	var newer:Dictionary=game.session.snapshot()
	await finish()
	assert(game.session.snapshot()==newer and "previous state" in game.notice)
	print("STALE_OK ",game.notice)
	await key(KEY_F8)
	await finish()
	assert(game.notice=="Checkpoint restored" and game.session.snapshot()==prior and game.coordinator.runner.status().pending_ticks==0.0)
	await click(game.time_controls.buttons["1x"])
	assert(game.coordinator.runner.status().speed=="1x")
	while game.fields.tick==prior.world.tick: await process_frame
	await click(game.restart)
	for i in 3: await process_frame
	assert(current_scene!=null and current_scene.fields.tick<prior.world.tick)
	print("WORKERS_OK")
	quit()
