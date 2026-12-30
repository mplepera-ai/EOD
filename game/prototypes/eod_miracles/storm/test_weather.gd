extends SceneTree
## Inject input on the actual viewport. Optional Mobile capture uses exactly the
## same controls, with the clock advanced in explicit 1/12-second intervals.
const Entry = preload("res://prototypes/eod_miracles/miracle_lab.tscn")
const Study = preload("res://prototypes/eod_miracles/storm/storm.tscn")
const Patch = preload("res://prototypes/eod_miracles/storm/fire_patch.gd")
const Art = preload("res://prototypes/eod_miracles/storm/patch_art.gd")
var lab: Node
var checks := 0
var failures := 0
var mode := ""
var folder := ""
var frame := 0

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", what)

func _initialize() -> void:
	call_deferred("run")

func pointer(p: Vector2, down: bool, touch := false) -> void:
	var e: InputEvent
	if touch:
		e = InputEventScreenTouch.new()
	else:
		e = InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
	e.position = p
	e.pressed = down
	root.push_input(e,true)

func click(p: Vector2, touch := false) -> void:
	if not touch:
		var m := InputEventMouseMotion.new()
		m.position = p
		root.push_input(m,true)
	pointer(p,true,touch)
	pointer(p,false,touch)

func button(name: String) -> void:
	click(lab.buttons[name].get_global_rect().get_center())

func tile(i: int, touch := false) -> void:
	click(lab.to_global(Art.center(i)),touch)

func run() -> void:
	print("M3_WEATHER detached grass, mock cottage, trial costs")
	var args := OS.get_cmdline_user_args()
	if args.size() == 2:
		mode = args[0]
		folder = args[1]
		assert(mode in ["film","stills"] and DirAccess.dir_exists_absolute(folder))
	lab = Entry.instantiate()
	root.add_child(lab)
	current_scene = lab
	await process_frame
	await process_frame
	check(lab.h.tick == 0,"Divine Hand entry")
	button("storm")
	await scene_changed
	lab = current_scene
	check(lab.scene_file_path == Study.resource_path,"Fire & Weather link")
	lab.set_process(false)
	await process_frame
	await process_frame
	print("M3_WINDOW ",root.size)
	if mode:
		await capture()
	else:
		controls()
		for route in ["dry","wet","gust","rain","extinguish","lightning","damp","no_fuel"]:
			var normal := exercise(route,1,1)
			check(normal == exercise(route,4,1),route+" 4x equals 1x")
			check(normal == exercise(route,1,8),route+" 1x split frames")
			check(normal == exercise(route,4,8),route+" 4x split frames")
			print("M3_SCENE_SHA256 ",route," ",var_to_str(normal).sha256_text())
	button("back")
	await scene_changed
	lab = current_scene
	check(lab.scene_file_path == Entry.resource_path and lab.h.tick == 0 and lab.h.reserve == 5,"clean return")
	print("M3_WEATHER checks=",checks," failures=",failures)
	quit(int(failures > 0))

func controls() -> void:
	for i in Patch.COUNT: check(Art.target(Art.center(i)) == i,"hit cell "+str(i))
	for p in [Vector2(59,190),Vector2(960,200),Vector2(800,640),Vector2(500,189)]:
		check(Art.target(p) == -1,"outside")
	var start: Dictionary = lab.model.snapshot()
	tile(Patch.HOUSE)
	check("Protected" in lab.reason and lab.buttons.confirm.disabled,"protected proxy")
	tile(Patch.WET,true)
	check("wet" in lab.reason and not lab.pending,"wet touch refusal")
	button("one")
	lab._process(0.375)
	tile(Patch.DAMP,true)
	lab._process(3)
	check(lab.pending.chance == 50 and lab.fraction == 0.375 and lab.speed == 0,"hold fractional time during aim")
	button("cancel")
	check(not lab.pending and lab.model.snapshot() == start,"cancel")
	tile(Patch.START)
	lab.notification(Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT)
	button("confirm")
	check(not lab.pending and not lab.speed and lab.model.snapshot() == start,"focus loss")
	tile(Patch.START)
	button("pause")
	button("confirm")
	check(lab.model.snapshot() == start,"pause cancels quote")
	pointer(lab.to_global(Art.center(Patch.START)),true)
	pointer(lab.to_global(Art.center(Patch.HOUSE)),false)
	check(not lab.pending and not lab.reason,"release off target")
	button("gust")
	button("E")
	check("already" in lab.reason and not lab.pending,"no redundant gust")
	button("W")
	check(lab.pending.direction == "W","direction control")
	button("S")
	button("confirm")
	button("confirm")
	check(lab.model.wind == "S" and lab.model.reserve == 4,"same tick double press")
	button("step")
	check(lab.model.tick == 1 and lab.model.gust_left == 2 and lab.fraction == 0,"step whole tick")
	button("reset")
	check(lab.model.snapshot() == start and not lab.pending,"restart isolated")

func exercise(route: String,rate: int,slices: int) -> Array:
	button("wet" if route == "wet" else "dry")
	if route == "no_fuel": tile(Patch.ROCK)
	elif route == "damp": tile(Patch.DAMP)
	elif route == "lightning": button("lightning")
	else: tile(Patch.START)
	check(lab.buttons.confirm.disabled == (route in ["wet","no_fuel"]),route+" enabled")
	button("confirm")
	if route == "gust":
		button("gust")
		button("confirm")
	button("one" if rate == 1 else "four")
	var history := []
	for i in Patch.END+1:
		if i == 1 and route in ["rain","extinguish"]:
			button(route)
			button("confirm")
			button("one" if rate == 1 else "four")
		check(lab.model.tick == i,route+" tick "+str(i))
		history.append(lab.model.snapshot())
		for j in slices: lab._process(1.0/(rate*slices))
	check(lab.speed == 0 and lab.buttons.confirm.disabled,"end freeze")
	return history

func hold(n: int, tag := "") -> void:
	for i in n:
		lab._process(1.0/12)
		if mode == "film" or (i == 0 and tag):
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if i == 0 and tag:
				check(image.save_png(folder.path_join(tag+".png")) == OK,"still "+tag)
				print("M3_STILL ",tag," frame=",frame," tick=",lab.model.tick," lit=",45-lab.model.fire.count(0),
					" heat=",lab.model.heat," reserve=",lab.model.reserve)
			if mode == "film":
				check(image.save_jpg(folder.path_join("%03d.jpg" % frame),0.95) == OK,"frame")
		frame += 1

func capture() -> void:
	await hold(14,"opening")
	button("wet")
	tile(Patch.START,true)
	check(not lab.pending and lab.model.reserve == 5,"wet denial")
	await hold(22,"wet")
	button("dry")
	tile(Patch.DAMP)
	await hold(21,"damp")
	tile(Patch.START)
	await hold(22,"before")
	button("confirm")
	button("one")
	await hold(12)
	await hold(36,"east")
	await hold(12,"exposed")
	button("pause")
	check(lab.model.heat == 2 and lab.model.tick == 5,"dry exposure")
	await hold(19,"after")
	button("reset")
	button("spark")
	button("confirm")
	button("gust")
	await hold(20,"gust")
	button("confirm")
	button("one")
	await hold(12)
	await hold(12,"north")
	check(lab.model.fire[12] and not lab.model.fire[22],"north spread")
	button("extinguish")
	await hold(16,"suppress")
	button("confirm")
	check(lab.model.fire.count(0) == 44 and lab.model.fire[3] > 0 and lab.model.heat == 0,
		"the third tile is beyond the cross")
	await hold(14,"mist")
	button("dry")
	button("lightning")
	await hold(17,"strike")
	button("confirm")
	await hold(12,"bolt")
	button("step")
	button("rain")
	await hold(17,"rain")
	button("confirm")
	await hold(15,"shower")
	button("four")
	await hold(18)
	button("pause")
	check(lab.model.tick == 7 and lab.model.heat == 0 and lab.model.fire.count(0) == 45,"rain after bolt")
	await hold(20,"contained")
	print("M3_CAPTURE frames=",frame," fps=12 mode=",mode)
