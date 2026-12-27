extends "res://tests/dry_spell.gd"
const Powers = preload("res://preview/divine_powers.tscn")
var game: Node

func click(p: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = p
	root.push_input(motion,true)
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = p
		root.push_input(e,true)

func button(b: Button) -> void:
	click(b.get_global_rect().get_center())

func run() -> void:
	root.size = Vector2i(1152,648)
	game = Powers.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	await process_frame
	await process_frame
	var original: Dictionary = game.session.snapshot()
	var crop: Vector2 = game.camera.unproject_position(Vector3(-20,0.2,-10))
	button(game.buttons.rain)
	click(crop)
	check(game.pending.get("power")=="rain","viewport aim")
	button(game.buttons.sign)
	check(game.pending.is_empty() and game.power=="sign","switch clears")
	click(crop)
	game.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.pending.is_empty() and game.power.is_empty(),"focus loss")
	button(game.buttons.rain)
	click(crop)
	await process_frame
	button(game.cancel)
	check(game.pending.is_empty() and game.session.snapshot()==original,"viewport cancel")
	button(game.buttons.rain)
	click(crop)
	button(game.time_controls.buttons.Pause)
	check(game.pending.is_empty() and game.session.snapshot()==original,"pause clears")
	button(game.buttons.rain)
	click(crop)
	await process_frame
	button(game.cast)
	await process_frame
	check(game.fields.reserve==3 and game.fx.count==1 and game.fields.tick==0,"paused viewport commit")
	var old: Dictionary = game.session.snapshot()
	button(game.buttons.move)
	var stone: Vector2 = game.camera.unproject_position(Vector3(9,1,0))
	click(stone)
	click(game.camera.unproject_position(Vector3(16,0.2,7)))
	check(game.pending.get("power")=="move","source and destination")
	var p := InputEventScreenTouch.new()
	p.pressed = true
	p.position = Vector2(502,260)
	game.handle_world_input(p)
	var drag := InputEventScreenDrag.new()
	drag.position = Vector2(546,245)
	game.handle_world_input(drag)
	p.pressed = false
	game.handle_world_input(p)
	check(game.pending.is_empty() and game.source==0 and game.session.snapshot()==old,"drag clears")
	button(game.buttons.sign)
	click(crop)
	for i in 2:
		p.pressed = true
		p.index = i
		p.position = Vector2(400+i*100,240)
		game.handle_world_input(p)
	drag.index = 1
	drag.position = Vector2(550,295)
	game.handle_world_input(drag)
	for i in 2:
		p.pressed = false
		p.index = i
		game.handle_world_input(p)
	check(game.power.is_empty() and game.pending.is_empty() and game.session.snapshot()==old,"pinch and rotate clear")
	print("POWER_INPUT checks=",checks," failures=",failures)
	quit(int(failures>0))
