extends SceneTree
## Capture the actual panel in fixed 50 ms display steps. No render writes.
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
	var panel: CanvasLayer = scene.hud.crew
	panel.set_process(false)
	scene.hud.open_crew()
	panel.select(1)
	panel.cycle()
	await process_frame
	for i in 410:
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.save_jpg(dest.path_join("crew-%04d.jpg"%i),0.96)==OK)
		assert(panel.cursor==mini(74000000,i*200000))
		panel._process(0.05)
	assert(panel.board.frame.done and panel.board.frame.delivered==6)
	assert(scene.play.seconds()==0)
	print("CREW_MOVIE_OK 410 frames, 20 fps, 4x last log with 2 s hold")
	quit()
