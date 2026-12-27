extends SceneTree
## Run with the Mobile renderer and -- followed by an existing output folder.
func _initialize() -> void:
	call_deferred("run")

func capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.save_png(OS.get_cmdline_user_args()[0].path_join(name+".png")) == OK)

func run() -> void:
	var game = preload("res://preview/first_miracle.tscn").instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	await process_frame
	await process_frame
	await capture("opening")
	game.set_speed("Fast")
	for i in 5: game._process(1.0)
	for down in [true,false]:
		var tap := InputEventScreenTouch.new()
		tap.position = game.camera.unproject_position(Vector3(-20,0.2,-10))
		tap.pressed = down
		game.handle_world_input(tap)
	await capture("drought")
	game.cast.pressed.emit()
	game.valley._process(0.35)
	await capture("rain")
	game._process(1.0)
	game._process(0.25)
	game.valley._process(4.0)
	await capture("recovery")
	print("CAPTURE_OK")
	quit()
