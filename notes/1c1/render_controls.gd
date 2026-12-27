extends "res://preview/power_capture.gd"
## Extra rendered regression route using the parent touch helpers.
func confirm_one(key: String) -> void:
	assert(g.pending.get("power")==key and not g.cast.disabled)
	g.cast.pressed.emit()
	assert(not g.pulses.is_empty())
	print(key," observers=",g.pulses.keys())
	g.animate_attention(4)

func run() -> void:
	g = preload("res://preview/local_witnesses.tscn").instantiate()
	root.add_child(g)
	current_scene = g
	g.set_process(false)
	await process_frame
	await process_frame
	g.set_speed("Pause")
	choose("move",Vector3(9,1,0))
	tap_at(Vector3(16,0.2,7))
	confirm_one("move")
	choose("heal",Vector3(-20,1.5,-28.5))
	confirm_one("heal")
	choose("sign",Vector3(12,0.2,-5))
	confirm_one("sign")
	assert(g.fields.reserve==1)
	var state: Dictionary = g.session.snapshot()
	g.checkpoint(false)
	g.set_speed("Fast")
	g._process(1.0)
	g.checkpoint(true)
	assert(g.notice=="Checkpoint restored" and g.session.snapshot()==state and g.pulses.is_empty())
	g.restart.pressed.emit()
	await scene_changed
	g = current_scene
	g.set_process(false)
	assert(g.fields.reserve==5 and g.fields.profile=="witnesses" and g.pulses.is_empty())
	g.set_speed("Fast")
	for i in 5: g._process(1.0)
	g.set_speed("Pause")
	g.animate_attention(4)
	choose("rain",Vector3(-20,0.2,-10))
	confirm_one("rain")
	choose("growth",Vector3(-20,0.2,-10))
	confirm_one("growth")
	assert(g.fields.tick==20 and g.fields.reserve==2)
	print("WITNESS_CONTROLS_OK")
	quit()
