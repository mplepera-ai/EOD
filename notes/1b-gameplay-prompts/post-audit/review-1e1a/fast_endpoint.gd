extends "res://preview/discovery_capture.gd"
func run() -> void:
	root.size=Vector2i(960,540)
	for pre in [104,105,106,107]:
		now=0
		g=Play.instantiate()
		root.add_child(g)
		current_scene=g
		g.set_process(false)
		g.play_clock=g.PlayClock.new(func():return now)
		press("Fast")
		for n in pre:
			frame(250000)
		check(g.fields.tick==pre,"entry tick")
		frame(1500000)
		var status: Dictionary=g.coordinator.runner.status()
		check(g.fields.tick==pre+4,"four-step limit")
		check(is_equal_approx(float(status.pending_ticks),2.0),"pending balance")
		print("FRAME ",pre," -> ",g.fields.tick," pending=",status.pending_ticks)
		press("Pause")
		report()
		g.free()
	print("ENDPOINTS_OK")
	quit()
