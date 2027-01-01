extends SceneTree
const Play = preload("../construction.tscn")
const Sequence = preload("sequence.gd")
const FPS := 24
var scene: Node3D
var folder: String
var frames := 0

func _initialize() -> void:
	call_deferred("run")

func setup() -> void:
	scene = Play.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	assert(scene.state.shot=="plot")
	for j in 3:
		await RenderingServer.frame_post_draw

func save(label: String, counters := false) -> void:
	if counters:
		for j in 3:
			await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==root.size)
	var result := image.save_png(folder.path_join(label+".png"))
	assert(result==OK)
	if counters:
		print(label," draws=",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			" primitives=",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
			" objects=",int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)))
	frames += 1

func _stills() -> void:
	scene.ui.visible = false
	for rich in [false,true]:
		scene.quality(rich)
		for i in 5:
			scene.jump(Sequence.PORTRAITS[i])
			await save(("live" if rich else "lean")+"-%d" % i,true)
	scene.quality(false)
	scene.jump(28.2)
	scene.overhead = true
	scene.compose()
	scene.ui.visible = true
	scene.ui.queue_redraw()
	await save("access")
	for t in [2.81,4.34,5.8,8.8,10.68,12.93,16.88,26.45,33.79,41.7]:
		scene.jump(t)
		await save("cut-%04d" % roundi(100*t))
	scene.decorate = false
	scene.jump(41)
	scene.ui.visible = false
	await save("structure",true)

func _restore() -> void:
	# Reach the third delivery by ordinary advancement. Capture a portable
	# display record and feed ONLY that record to a new scene at clock zero.
	for j in 858:
		scene._process(1.0/24)
	scene.frozen = true
	assert(scene.home.stage==2 and scene.state.pairs[2]=="site")
	var data := JSON.stringify(scene.state,"  ",true,true)
	var file := FileAccess.open(folder.path_join("paused.json"),FileAccess.WRITE)
	file.store_string(data+"\n")
	file.close()
	await save("paused",true)
	scene.free()
	await process_frame
	await setup()
	scene.frozen = true
	var restored: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("paused.json")))
	scene.present(restored)
	assert(scene.clock==0)
	await save("restored",true)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size()==2 and DirAccess.dir_exists_absolute(args[0]))
	assert(RenderingServer.get_current_rendering_method()=="mobile")
	folder = args[0]
	await setup()
	match args[1]:
		"stills": await _stills()
		"restore": await _restore()
		"film":
			for i in int(Sequence.END*FPS):
				scene.sample(i/float(FPS))
				await save("frame-%04d" % i)
				if i%96==0:
					print("FILM ",i)
		_:
			quit(2)
			return
	print("G3_CAPTURE_OK ",args[1]," ",root.size," frames=",frames)
	quit()
