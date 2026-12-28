extends "res://preview/witness_capture.gd"
const Drought = preload("res://preview/drought_silence.tscn")

# Scripted screenshots advance an injected source, never the live clock.
var simulated_us := 0
func advance_to(t: int) -> void:
	game.time_controls.buttons.Fast.pressed.emit()
	while game.fields.tick<t:
		var before: int = game.fields.tick
		simulated_us += mini(4,t-before)*250000
		game._process(0.0)
		assert(game.fields.tick>before)
	game.time_controls.buttons.Pause.pressed.emit()
	game.animate_attention(0.7 if t==24 else 4.0)
	game.valley._process(4)
	await process_frame

func replay() -> void:
	var previous: Dictionary = game.response.harvest.duplicate(true)
	if previous.is_empty(): previous=game.previous.duplicate(true)
	game.restart.pressed.emit()
	await scene_changed
	game=current_scene
	game.set_process(false)
	game.play_clock = game.PlayClock.new(func(): return simulated_us)
	game.set_speed("Pause")
	assert(game.previous==previous and game.fields.tick==0 and game.fields.reserve==5)
	assert(game.response.harvest.is_empty() and game.response.free==2)
	await process_frame

func use_power(key: String, point: Vector3) -> void:
	game.buttons[key].pressed.emit()
	touch(point)
	if key=="move": touch(Vector3(16,0.2,7))
	assert(game.pending.get("power")==key and not game.cast.disabled)
	print("AIM ",game.fields.tick," ",key," ",game.condition.text)
	game.cast.pressed.emit()
	assert(game.power=="" and game.fx.count>0)
	game.cancel_target()
	game.animate_attention(0.65)
	game.valley._process(0.36)

func run() -> void:
	game=Drought.instantiate()
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	game.play_clock = game.PlayClock.new(func(): return simulated_us)
	await process_frame
	await process_frame
	game.set_speed("Pause")
	var initial: Dictionary = game.session.snapshot()
	var west := Vector3(-20,0.2,-10)
	await capture("01-opening")
	await advance_to(24)
	game.animate_attention(0.7)
	await capture("02-stress")
	await advance_to(29)
	assert(game.bucket.visible)
	touch(game.world.pool().visual_position(15)+Vector3.UP*1.5)
	await process_frame
	assert(game.panel.card().entity_id==15 and "Carrying" in game.panel.card().activity)
	print("CARRIER ",game.panel.card().activity," ",game.panel.card().evidence)
	await capture("03-carrier")
	game.panel.clear_requested.emit()
	await game.checkpoint(false)
	await advance_to(34)
	await game.checkpoint(true)
	assert(game.fields.tick==29 and game.bucket.visible and game.notice=="Checkpoint restored")
	for route in ["silence","early","late"]:
		if route!="silence":
			await replay()
			assert(game.session.snapshot()==initial)
			await advance_to(20 if route=="early" else 42)
			use_power("rain",west)
			if route=="early": await capture("04-rain")
		await advance_to(66)
		assert(not game.ended and game.time_controls.visible and game.restart.visible)
		print("RESULT ",route," ",game.response.harvest," ",game.condition.text)
		await capture("harvest-"+route)
	await advance_to(76)
	assert(game.fields.tick==76)
	use_power("sign",Vector3(12,0.2,-5))
	assert(game.fx.lights.get_child_count()>0)
	await capture("05-aftermath")
	await replay()
	use_power("move",Vector3(9,1,0))
	use_power("heal",Vector3(-20,1.5,-28.5))
	assert(game.fields.reserve==2)
	await replay()
	await advance_to(20)
	use_power("rain",west)
	use_power("growth",west)
	assert(game.fields.reserve==2)
	print("DROUGHT_CAPTURE_OK")
	quit()
