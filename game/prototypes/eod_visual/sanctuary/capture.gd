extends SceneTree
const Study = preload("../sanctuary.tscn")
var scene: Node3D
var folder: String
var count := 0

func _initialize() -> void:
	call_deferred("run")

func settle(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw

func save(label: String, report := true) -> void:
	await settle(4 if report else 1)
	var shot := root.get_texture().get_image()
	assert(shot.get_size()==root.size)
	var err := shot.save_png(folder.path_join(label+".png"))
	assert(err==OK)
	if report:
		print(label," draws=",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			" primitives=",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	count += 1

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size()==2 and DirAccess.dir_exists_absolute(args[0]))
	assert(RenderingServer.get_current_rendering_method()=="mobile")
	folder = args[0]
	scene = Study.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	scene.hud.visible = false
	await settle(6)
	match args[1]:
		"draft","stills": await portraits(args[1]=="draft")
		"details": await details()
		"film": await film()
		"profile": await profile()
		_:
			quit(2)
			return
	print("G5_CAPTURE_OK ",args[1]," ",root.size," frames=",count)
	quit()

func portraits(draft: bool) -> void:
	for i in 16:
		if draft and i not in [0,2,8,11,12,15]:
			continue
		scene.present(i)
		await save("stage-%02d"%i)
	scene.present(11)
	scene.light(true)
	await save("dusk")
	scene.light(false)
	scene.preset(1)
	for i in [0,2,8,11,12]:
		scene.present(i)
		await save("sky-%02d"%i)
	scene.present(11)
	scene.site.detail(false,scene.people.close)
	await save("near-mesh-wide")
	scene.preset(2)
	scene.present(12)
	await save("entry")
	scene.hud.visible = true
	scene.preset(0)
	await save("hud")
	scene.preset(3)
	await save("plan")
	scene.present(2)
	await save("shrine-plan")
	scene.preset(0)
	scene.stones()
	await save("history")
	if draft:
		return
	scene.stones()
	scene.hud.visible = false
	for i in range(15,-1,-1):
		scene.present(i)
		await save("back-%02d"%i)
		var a := FileAccess.get_sha256(folder.path_join("stage-%02d.png"%i))
		var b := FileAccess.get_sha256(folder.path_join("back-%02d.png"%i))
		if a.is_empty() or a!=b:
			push_error("Reverse differs at "+str(i))
	scene.present(1)
	var prior := scene
	scene = Study.instantiate()
	root.add_child(scene)
	current_scene = scene
	prior.queue_free()
	scene.set_process(false)
	scene.hud.visible = false
	scene.present(1)
	await save("restore-shrine")
	scene.present(8)
	await save("restore-hall")
	for row in [["stage-01","restore-shrine"],["stage-08","restore-hall"]]:
		var a := FileAccess.get_sha256(folder.path_join(row[0]+".png"))
		var b := FileAccess.get_sha256(folder.path_join(row[1]+".png"))
		if a.is_empty() or a!=b:
			push_error("Restore differs at "+row[0])
	print("G5 matched 16 reverse frames and two fresh restores")

func film() -> void:
	# Each cut selects one published example. No time-based construction.
	for shot in [[0,48],[1,24],[2,48],[3,36],[4,24],[5,24],[6,24],[7,30],[8,36],[9,24],[10,24],[11,48],[12,72],[11,66]]:
		scene.present(shot[0])
		scene.light(count==462)
		for i in shot[1]:
			var t := smoothstep(0,1,i/float(shot[1]-1))
			if count<156:
				var a := smoothstep(0,155,count)
				scene.view(Vector3(-34,1.96,-5.94),8.25,2.47+0.344*a,0.42)
			elif count<390:
				scene.preset(0)
			elif count<462:
				scene.view(Vector3(-34,2.916,-0.87),12.4,2.61+0.62*t,0.386)
			else:
				scene.view(Vector3(-34,3.035,-1.72),15.3+2*t,3.85+0.21*t,0.588)
			scene.pose(31.5+count/24.0)
			await save("frame-%04d"%count,false)
		print("Gallery shot ",shot[0]," total ",count)

func profile() -> void:
	# Same circuit for each pass. No readbacks, VSync or encoder here.
	var rows := PackedStringArray(["view,pass,index,us,draws,primitives"])
	scene.hud.visible = true
	scene.present(11)
	for zoom in 2:
		for repeat in 2:
			scene.preset(zoom)
			await settle(12)
			var start := Time.get_ticks_usec()
			for i in 96:
				var t := i/95.0
				var base: Array = scene.EYES[zoom]
				scene.view(base[0],base[1],base[2]+0.25*sin(TAU*t),base[3])
				scene.pose(31.5+4*t)
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
				var primitives := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
				rows.append("%s,%d,%d,%d,%d,%d"%["wide" if zoom else "close",repeat+1,i,now-start,draws,primitives])
				start = now
				count += 1
			print("Traversal ",zoom," pass ",repeat+1," done")
	var file := FileAccess.open(folder.path_join("timing.csv"),FileAccess.WRITE)
	file.store_string("\n".join(rows)+"\n")
	file.close()

func details() -> void:
	for i in [0,2,3]:
		scene.present(i)
		scene.view(Vector3(-34,1.96,-5.94),8.25,2.737,0.42)
		await save("shrine-%02d"%i)
	for i in [8,10,11,12,15]:
		scene.present(i)
		scene.view(Vector3(-34,3.210,1.6),10.48,3.866,0.417)
		await save("hall-%02d"%i)
	scene.present(6)
	scene.view(Vector3(-30.2,0.52,0.39),6.8,3.49,0.94)
	await save("loads")
	scene.present(12)
	scene.view(Vector3(-34,1.75,1.6),10.7,PI*1.5,0.464)
	await save("aisle")
