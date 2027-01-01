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
	var panel: CanvasLayer = scene.hud.days
	panel.set_process(false)
	scene.hud.open_days()
	panel.seek(198)
	panel.toggle()
	var follow := {0:6,160:7,250:6,400:12,455:13}
	await process_frame
	for i in 640:
		if follow.has(i): panel.pick(follow[i])
		await RenderingServer.frame_post_draw
		assert(panel.cursor==198000000+mini(i,620)*200000)
		var image := root.get_texture().get_image()
		assert(image.save_jpg(dest.path_join("day-%04d.jpg"%i),0.96)==OK)
		if i<620: panel._process(0.05)
		elif i==620: panel.toggle()
	assert(scene.play.seconds()==0 and panel.run.yard.stages.back()[0]==319)
	print("DAY_MOVIE_OK West Ridge ticks 198–322 at 4x, 640 frames at 20 fps")
	quit()
