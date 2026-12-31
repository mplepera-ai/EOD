extends SceneTree
## Godot Mobile, existing output directory after -- followed by stills or orbit.
const Show = preload("showcase.tscn")
const FPS := 24
const SECONDS := 16

func _initialize() -> void:
	call_deferred("run")

func save_frame(file: String) -> void:
	var frame := root.get_texture().get_image()
	assert(frame.get_size() == root.size)
	assert(frame.save_png(file) == OK)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size() == 2 and DirAccess.dir_exists_absolute(args[0]))
	assert(RenderingServer.get_current_rendering_method() == "mobile")
	var scene := Show.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	assert(scene.looks.size() == 2 and scene.looks[0].has_node("Porter"))
	for look in 2:
		scene.set_look(look)
		var label := "B" if look else "A"
		if args[1] == "orbit":
			scene.home(scene.CLOSE)
			scene.orbit = true
			for j in 3:
				await RenderingServer.frame_post_draw
			for i in FPS*SECONDS:
				scene.pose(i/float(FPS))
				await RenderingServer.frame_post_draw
				save_frame(args[0].path_join("%s-%04d.png" % [label,i]))
				if i%48==0:
					print("ORBIT ",label," ",i)
		else:
			assert(args[1] == "stills")
			for zoom in [scene.PLAY, scene.CLOSE]:
				scene.home(zoom)
				scene.pose(0.0)
				for i in 4:
					await RenderingServer.frame_post_draw
				var shot := "%s-%s-%d" % [label,"play" if zoom==scene.PLAY else "close",root.size.y]
				print(shot," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
					" primitives=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
					" camera=",scene.camera.transform," size=",scene.camera.size," sun=",scene.sun.rotation_degrees)
				save_frame(args[0].path_join(shot+".png"))
	print("CAPTURE_OK")
	quit()
