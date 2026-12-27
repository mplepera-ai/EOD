extends "res://preview/capture.gd"
var g: Node
func choose(key: String, p: Vector3) -> void:
	g.buttons[key].pressed.emit()
	tap_at(p)

func tap_at(p: Vector3) -> void:
	for down in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = g.camera.unproject_position(p)
		e.pressed = down
		g.handle_world_input(e)

func run() -> void:
	g = preload("res://preview/divine_powers.tscn").instantiate()
	root.add_child(g)
	current_scene = g
	g.set_process(false)
	await process_frame
	await process_frame
	await capture("palette")
	choose("move",Vector3(9,1,0))
	tap_at(Vector3(16,0.2,6))
	assert(not g.pending.is_empty())
	await capture("destination")
	g.cast.pressed.emit()
	choose("heal",Vector3(-20,1.5,-28.5))
	assert(not g.pending.is_empty())
	await capture("healing")
	g.cast.pressed.emit()
	choose("sign",Vector3(12,0.2,-5))
	g.cast.pressed.emit()
	assert(g.fields.reserve==1)
	await capture("light")
	g.restart.pressed.emit()
	await scene_changed
	g = current_scene
	g.set_process(false)
	g.set_speed("Fast")
	for i in 5: g._process(1.0)
	choose("rain",Vector3(-20,0.2,-10))
	g.cast.pressed.emit()
	choose("growth",Vector3(-20,0.2,-10))
	assert(not g.pending.is_empty())
	await capture("growth")
	g.cast.pressed.emit()
	await capture("shoots")
	print("POWERS_CAPTURE_OK")
	quit()
