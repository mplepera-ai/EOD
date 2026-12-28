extends "res://preview/discovery_capture.gd"
# Supplementary views only. The film and opening measurements use home_view.
func run() -> void:
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	for shot_data in [[5,-18,-21,"neighbors"],[6,-11,-22,"meal"],[28,-12,3,"pond"],
			[31,-16,-2,"carrying"],[33,-19,-5,"pouring"],[38,-20,-17,"crop"]]:
		advance(shot_data[0])
		var before: Dictionary=g.session.snapshot()
		var camera=g.camera_controller
		camera._focus=Vector3(shot_data[1],0,shot_data[2])
		camera._zoom=19.2
		camera.sync_camera()
		g._animate()
		await shot(shot_data[3])
		check(before==g.session.snapshot(),"camera")
		print("DETAIL ",shot_data[0]," ",shot_data[3]," ",g.bucket.visible)
		g.home_view()
	advance(120)
	report()
	print("DETAIL_OK ",checks)
	quit()
