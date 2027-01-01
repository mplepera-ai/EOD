extends SceneTree
## Mobile renderer only. Counters are observations, never simulation timing.
const Scene = preload("../village.tscn")
const Legacy = preload("res://preview/valley.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const WIDTHS := [66.0,25.6]
const EYES := [Vector3.ZERO, Vector3(-21.4,0,-19.4)]
const FPS := 24
var scene: Node3D
var folder: String
var count := 0

class Plots extends RefCounted:
	var profile := "village"
	var cells: Array = Spell.initial(1,"village").cells

func _initialize() -> void:
	call_deferred("run")

func settle(n: int) -> void:
	for i in n:
		await RenderingServer.frame_post_draw

func save(label: String, report := true) -> void:
	await settle(4 if report else 1)
	var frame := root.get_texture().get_image()
	assert(frame.get_size()==root.size)
	var error := frame.save_png(folder.path_join(label+".png"))
	assert(error==OK)
	count += 1
	if report:
		print(label," draws=",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
			" primitives=",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))

func seen_materials() -> int:
	var seen := {}
	for node in scene.find_children("*","GeometryInstance3D",true,false):
		if not node.is_visible_in_tree():
			continue
		if node.material_override:
			seen[node.material_override.get_instance_id()] = true
			continue
		var mesh: Mesh = node.mesh if node is MeshInstance3D else node.multimesh.mesh
		seen[mesh.surface_get_material(0).get_instance_id()] = true
	return seen.size()

func portraits(draft: bool) -> void:
	scene.ui.visible = false
	scene.sample(scene.START)
	for i in 2:
		scene.view(EYES[i],WIDTHS[i])
		for j in 2:
			scene.weather(j==1,false)
			var suffix := "wide" if i==0 else "close"
			var title := ("dusk-" if j else "day-")+suffix
			await save(title)
	print("G4 foliage trees=",scene.land.trees.size()," opaque materials=",seen_materials())
	scene.view(Vector3(-6.5,0,-4),25.6)
	scene.weather(false,false)
	await save("mill")
	scene.view(Vector3(-23,0,8),25.6)
	await save("water")
	scene.command(KEY_1)
	scene.ui.visible = true
	scene.weather(false,true)
	await save("rain")
	print("G4 rain materials=",seen_materials())
	scene.command(KEY_P)
	await save("access")
	scene.command(KEY_P)
	scene.command(KEY_HOME)
	scene.weather(false,false)
	scene.sample(66)
	scene.view(Vector3(-12,0,-22),25.6)
	scene.tap(scene.actor_pixel(8))
	await save("selected")
	scene.command(KEY_HOME)
	scene.sample(0)
	scene.view(Vector3(-24.5,0,-23.4),23.6,0.0)
	scene.tap(scene.actor_pixel(2))
	await save("roof")
	scene.command(KEY_HOME)
	scene.sample(52)
	scene.view(Vector3(-14.0,0,2.3),21.6,-0.25)
	scene.tap(scene.actor_pixel(9))
	await save("water-run")
	scene.command(KEY_HOME)
	scene.sample(28)
	var tap: Vector2 = scene.actor_pixel(28)
	for i in 2:
		scene.tap(tap)
		await save("crowd-%d"%(i+1))
	if draft:
		return
	scene.ui.visible = false
	scene.sample(scene.START)
	# Before view is the inherited Valley, without its simulation, HUD
	# or old actors. Hold the same forty G4 proxies in both frames.
	scene.village.hide()
	scene.land.hide()
	var valley := Legacy.new()
	scene.add_child(valley)
	valley.build(Plots.new())
	valley.set_process(false)
	valley.rotors.rotation.z = -scene.START*0.38
	valley.box(valley,Vector3(310,0.3,310),Vector3.DOWN*0.15,"8cad60")
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = Vector3(-53,-28,0)
	lamp.light_energy = 1.18
	scene.add_child(lamp)
	for i in 2:
		scene.view(EYES[i],WIDTHS[i])
		await save("before-wide" if i==0 else "before-close")
	print("Reference 3D materials=",seen_materials())

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(args.size()==2 and DirAccess.dir_exists_absolute(args[0]))
	assert(RenderingServer.get_current_rendering_method()=="mobile")
	folder = args[0]
	scene = Scene.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	assert(scene.people.positions.size()==40)
	await settle(5)
	match args[1]:
		"stills","draft": await portraits(args[1]=="draft")
		"trim": await trim_test()
		"profile": await profile()
		"film": await film()
		_:
			quit(2)
			return
	print("G4_CAPTURE_OK ",args[1]," ",root.size," frames=",count)
	quit()

func trim_test() -> void:
	scene.ui.visible = false
	for i in 6:
		scene.view(EYES[i%2],WIDTHS[i%2],scene.ANGLE+floorf(i*0.5)*1.29)
		var n: int = scene.land.trim(scene.camera,true)
		await save("all-%d"%i)
		var original := root.get_texture().get_image().get_data()
		var kept: int = scene.land.trim(scene.camera)
		await save("trim-%d"%i)
		var trimmed := root.get_texture().get_image().get_data()
		print("Test ",i," trees=",kept,"/",n," identical=",original==trimmed)
		if original!=trimmed:
			push_error("Viewport mismatch")

func traverse(zoom: int, t: float) -> void:
	var angle := t*TAU
	var p := Vector3(-cos(angle)*6,0,sin(angle)*4)
	if zoom==1:
		p = Vector3(-25*cos(angle),0,19*sin(angle))
	scene.view(p,WIDTHS[zoom],scene.ANGLE+0.156*sin(angle))
	var shower := t>=0.115 and t<0.435
	var late := t>=0.5
	if shower!=scene.wet or late!=scene.evening:
		scene.weather(late,shower)
	scene.sample(31.5+t*45.0)

func profile() -> void:
	# Measure complete post-draw to post-draw intervals. Include the
	# normal HUD, camera work, pose updates and renderer. No readbacks.
	var rows := PackedStringArray(["zoom,pass,index,us,draws,primitives,materials"])
	var samples := 120
	for zoom in 2:
		for run_index in 2:
			traverse(zoom,0)
			await settle(12)
			var mats := seen_materials()
			var start := Time.get_ticks_usec()
			for i in samples:
				traverse(zoom,i/float(samples-1))
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec()
				var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
				var triangles := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
				rows.append("%s,%d,%d,%d,%d,%d,%d"%["wide" if zoom==0 else "close",run_index+1,i,
					now-start,draws,triangles,mats])
				start = now
				count += 1
			print("Traversal ",zoom," pass ",run_index+1," done")
	var file := FileAccess.open(folder.path_join("timing.csv"),FileAccess.WRITE)
	file.store_string("\n".join(rows)+"\n")
	file.close()

func film() -> void:
	# Cut between six real-time shots. Seek all motion by the same clock.
	scene.ui.visible = false
	for shot in 6:
		var duration: int = [4,4,4,3,3,4][shot]
		var start: float = [26,30,47,51,55,59][shot]
		scene.weather(shot>=4,shot==3)
		for i in FPS*duration:
			var t := smoothstep(0,1,i/float(FPS*duration-1))
			match shot:
				0: scene.view(Vector3(-2*t,0,0),66-6*t,0.19-0.16*t)
				1: scene.view(Vector3(-25+4*t,0,-21+t),23.5,-0.16+0.29*t)
				2: scene.view(Vector3(-22+7*t,0,7-3.5*t),22,0.28-0.39*t)
				3: scene.view(Vector3(-21,0,-10),26.0,-0.08+0.17*t)
				4: scene.view(Vector3(-6*t,0,-17),24.6,0.37-0.17*t)
				5: scene.view(Vector3(-1,0,0),59+7*t,0.25-0.13*t)
			scene.sample(start+i/float(FPS))
			await save("frame-%04d"%count,false)
		print("Shot ",shot+1," · ",count)
