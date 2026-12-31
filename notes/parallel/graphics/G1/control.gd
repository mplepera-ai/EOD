extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var scene = load("res://preview/village_life.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	for i in 5:
		await RenderingServer.frame_post_draw
	print(scene.camera_controller.state(), " camera=",scene.camera.transform," sun=",scene.get_node("WorldRoot/Sun").rotation_degrees, " draws=", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	assert(RenderingServer.get_current_rendering_method() == "mobile")
	var image := root.get_texture().get_image()
	assert(image.save_png(OS.get_cmdline_user_args()[0]) == OK)
	quit()
