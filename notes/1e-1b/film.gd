extends "res://preview/discovery_capture.gd"

# One uncut frame every 100 ms of scene clock. Encoding is offline.
func run() -> void:
	var args := OS.get_cmdline_user_args()
	g=load("res://preview/"+args[1]+".tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.valley.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	for i in 1201:
		if i:
			now+=100000
			g._process(0.1)
			g.valley._process(0.1)
		check(g.fields.tick==floori(i/10.0) and g.coordinator.runner.status().speed=="1x","matched time")
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		check(image.save_jpg(args[0]+"/%04d.jpg"%i,0.94)==OK,"write")
		if i%100==0: print("FILM ",i," ",g.fields.tick)
	report()
	print("FILM_OK")
	quit()
