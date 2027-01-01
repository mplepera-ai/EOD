extends SceneTree
## Capture the exact live scene with explicit sample times. Require Mobile.
const Scene = preload("../labor.tscn")
const FPS := 24
const ACT_POSES := [0.25,0.29,0.29,0.30,0.46,0.5,0.37,0.62,0.45,0.38]
var scene: Node3D
var folder: String
var frames := 0

func _initialize() -> void:
	call_deferred("run")

func save(t: float, file: String) -> void:
	scene.sample(t)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image.get_size()==root.size)
	var code := image.save_png(folder.path_join(file+".png"))
	assert(code==OK)
	frames += 1

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size()==2 and DirAccess.dir_exists_absolute(args[0]))
	assert(RenderingServer.get_current_rendering_method()=="mobile")
	folder = args[0]
	scene = Scene.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	assert(scene.delivery.porter.is_inside_tree())
	for j in 4:
		await RenderingServer.frame_post_draw
	match args[1]:
		"shots":
			for t in [0.0,0.54,0.96,2.54,4.95,6.62,11.1,16.27,18.32,20.0]:
				await save(t,"detail-%05d" % roundi(100*t))
			for v in [1,2]:
				scene.view = v
				for t in [0.96,4.95,11.1,18.32,20.0]:
					await save(t,"%s-%05d" % ["close" if v==1 else "play",roundi(100*t)])
				print("View ",v," size=",scene.camera.size," eye=",scene.camera.position,
					" draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		"film":
			for i in int(scene.Delivery.END*FPS):
				await save(i/float(FPS),"frame-%04d" % i)
				if i%48==0:
					print("DELIVERY ",i)
		"poses", "cycles":
			for i in scene.Worker.ACTIONS.size():
				scene.select(i)
				var action: String = scene.Worker.ACTIONS[i]
				if args[1]=="poses":
					await save(ACT_POSES[i]*scene.DURATION[i],action)
					scene.view = 1
					await save(ACT_POSES[i]*scene.DURATION[i],action+"-side")
				else:
					# Four matched seconds of walking show V1 pace, not a time warp.
					var duration: float = scene.DURATION[i]
					for j in FPS*4:
						var t := j/float(FPS)
						if i in [1,2]:
							t += 2.0 if i==2 else 0.0
						elif i in [4,6]:
							t = clampf(t-0.9,0,duration)
						else:
							t = fposmod(t,duration)
						await save(t,"%02d-%03d" % [i,j])
					print("ACTION ",action)
		_:
			quit(2)
			return
	print("G2_CAPTURE_OK ",args[1]," ",root.size," frames=",frames)
	quit()
