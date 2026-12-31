extends SceneTree
## Real Mobile captures. With no FPS, take matched stills over the opening minute.
const Scene = preload("res://prototypes/eod_agents/people_demo.tscn")
const MARKS := [0,1,3,5,8,12,13,16,20,23,25,28,32,36,39,42,48,52,54,58,59,60]

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and args.size() >= 2)
	assert(RenderingServer.get_current_rendering_method() == "mobile")
	var rate := int(args[2]) if args.size() == 3 else 0
	var rain := args[1] == "rain"
	root.size = Vector2i(1024,576)
	var scene := Scene.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	if rain:
		scene.reset(true)
	scene.selected = 14 if rain else 6
	var marks: Array = range(60*rate) if rate else MARKS
	for index: int in marks:
		@warning_ignore("integer_division")
		var us: int = index * 1000000 / maxi(1,rate)
		scene.play.spend(us - scene.play.current.tick * 1000000 - scene.play.time_us)
		for mode in ["original","walking"]:
			scene.mode = mode
			scene.show_frame()
			await RenderingServer.frame_post_draw
			var pic := root.get_texture().get_image()
			var name := "%s-%s-%04d.jpg" % [args[1],mode,index]
			assert(pic.save_jpg(args[0].path_join(name),0.93) == OK)
		if index % maxi(1,rate) == 0:
			print("PAIR ",args[1]," ",scene.play.seconds())
	if not rate:
		scene.follow = true
		scene.show_frame()
		await RenderingServer.frame_post_draw
		var pic := root.get_texture().get_image()
		assert(pic.save_jpg(args[0].path_join(args[1]+"-follow.jpg"),0.93) == OK)
	print("CAPTURE_OK ", args[1], " ", marks.size())
	quit()
