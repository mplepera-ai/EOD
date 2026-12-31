extends SceneTree
## A continuous 4x passage of the West Ridge schedule. Change the
## highlighted person without advancing the production village.
const Scene = preload("res://prototypes/eod_agents/people_demo.tscn")

func _initialize() -> void:
	assert(OS.is_debug_build() and RenderingServer.get_current_rendering_method()=="mobile")
	call_deferred("render")

func render() -> void:
	var dest := OS.get_cmdline_user_args()[0]
	root.size = Vector2i(1280,720)
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	var panel: CanvasLayer = scene.hud.trials
	panel.set_process(false)
	scene.hud.open_trials()
	panel.seek(38)
	panel.toggle()
	var follow := {0:6,100:9,170:13,295:11,456:10,560:12,645:6}
	await process_frame
	for i in 740:
		if follow.has(i): panel.pick(follow[i])
		await RenderingServer.frame_post_draw
		assert(panel.playhead==38000000+mini(i,720)*200000)
		var image := root.get_texture().get_image()
		assert(image.save_jpg(dest.path_join("trial-%04d.jpg"%i),0.96)==OK)
		if i<720: panel._process(0.05)
		elif i==720: panel.toggle()
	assert(scene.play.seconds()==0 and panel.run.yard.stages.back()[0]==423)
	print("TRIAL_MOVIE_OK West Ridge ticks 38–182 at 4x, 740 frames at 20 fps")
	quit()
