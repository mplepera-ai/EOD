extends SceneTree
## Inject input on the actual viewport. Optional Mobile capture uses exactly the
## same controls, with the clock advanced in explicit 1/12-second intervals.
const Entry = preload("res://prototypes/eod_miracles/miracle_lab.tscn")
const Study = preload("res://prototypes/eod_miracles/grove/grove.tscn")
const Grove = preload("res://prototypes/eod_miracles/grove/grove_fixture.gd")
const Art = preload("res://prototypes/eod_miracles/grove/grove_art.gd")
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

func run() -> void:
	print("M2_SEASON detached grove, trial reserve, mock household and B harvest")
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
	check(lab.h.tick == 0, "M1 replay entry")
	button("grove")
	await scene_changed
	lab = current_scene
	check(lab.scene_file_path == Study.resource_path,"M2 tab")
	lab.set_process(false)
	await process_frame
	await process_frame
	print("M2_WINDOW ", root.size)
	if mode:
		await capture()
	else:
		controls()
		var normal := exercise(1,1)
		check(normal == exercise(4,1), "4x equals 1x")
		check(normal == exercise(1,8), "subdivided frames equal full ticks")
		check(normal == exercise(4,4), "subdivided fast frames")
		print("M2_SEASON_SHA256 ",var_to_str(normal).sha256_text())
	button("back")
	await scene_changed
	lab = current_scene
	check(lab.scene_file_path == Entry.resource_path and lab.h.reserve == 5 and lab.h.tick == 0,"M1 isolated restart")
	print("M2_SEASON checks=",checks," failures=",failures)
	quit(int(failures > 0))

func controls() -> void:
	var start: Dictionary = lab.model.snapshot()
	click(lab.to_global(Art.STORE))
	check("occupied" in lab.reason and lab.pending.is_empty(),"structure refused")
	click(lab.to_global(Art.DRY),true)
	check("dry plot" in lab.reason and lab.pending.is_empty(),"dry plot touch refused")
	click(lab.to_global(Art.ROOT))
	check("Dry roots" in lab.reason,"dry willow refused")
	button("harvest")
	check("mature" in lab.reason,"immature harvest refused")
	button("one")
	click(lab.to_global(Art.WELL),true)
	lab._process(2.0)
	check(lab.speed == 0 and lab.pending.cost == 2 and lab.model.snapshot() == start,"aim pauses before spending")
	var q: Dictionary = lab.pending
	button("cancel")
	check(not lab.model.commit(q).ok and lab.pending.is_empty(),"cancel preview")
	button("spring")
	lab.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(lab.speed == 0 and lab.pending.is_empty(),"lost focus")
	button("spring")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape,true)
	check(lab.pending.is_empty(),"Escape")
	button("spring")
	button("pause")
	check(lab.pending.is_empty(),"pause cancels")
	pointer(lab.to_global(Art.WELL),true,true)
	pointer(lab.to_global(Art.ROOT),false,true)
	check(lab.pending.is_empty() and lab.model.snapshot() == start,"drag off target cancels")
	button("spring")
	button("confirm")
	button("confirm")
	check(lab.model.opened and lab.model.commands.size() == 1 and lab.model.reserve == 3,"one debit on double input")
	check(lab.pending.is_empty() and lab.reason.is_empty(),"second confirm does not hit another control")
	button("step")
	check(lab.model.tick == 1 and lab.model.spring_left == 43 and lab.model.transit[0] == 1,"step once")
	button("four")
	lab._process(0.5)
	button("pause")
	check(lab.model.tick == 3 and lab.model.soil[1] == 1,"root soil")
	click(lab.to_global(lab.MARKS[Grove.WILLOW]),true)
	check(lab.pending.get("action") == "growth","touch marker")
	button("confirm")
	check(lab.model.boost == 3 and lab.model.reserve == 2,"growth committed")
	button("growth")
	check("active" in lab.reason and lab.pending.is_empty(),"no simultaneous boosts")
	button("four")
	lab._process(1.0)
	var before: Dictionary = lab.model.snapshot()
	button("notes")
	lab._process(1.0)
	check(lab.notes and lab.speed == 0 and before == lab.model.snapshot(),"notes hold time and own no water")
	button("notes")
	check(not lab.notes,"close notes")
	button("reset")
	check(lab.model.snapshot() == start and lab.fraction == 0.0,"clean restart")

func exercise(rate: int, slices: int) -> Array:
	button("reset")
	var history := []
	for i in Grove.END + 1:
		if i in [0,3,10]:
			button({0:"spring",3:"growth",10:"harvest"}[i])
			check(not lab.pending.is_empty() and lab.speed == 0, "valid request at tick " + str(i))
			button("confirm")
			button("four" if rate == 4 else "one")
		check(lab.model.balanced() and lab.model.tick == i, "whole tick " + str(i))
		history.append(lab.model.snapshot())
		for j in slices: lab._process(1.0 / (rate*slices))
	check(lab.speed == 0 and lab.model.loose.size() == 3 and lab.model.owned.size() == 2
		and lab.model.escaped == 9 and lab.model.used == 38 and lab.model.reserve == 2,"finite season")
	return history

func hold(n: int, tag := "") -> void:
	for i in n:
		lab._process(1.0 / 12)
		if mode == "film" or (i == 0 and tag):
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			if i == 0 and tag:
				check(image.save_png(folder.path_join(tag+".png")) == OK, "still " + tag)
				print("M2_STILL ",tag," frame=",frame," tick=",lab.model.tick," stage=",lab.model.stage()," ",lab.model.water())
			if mode == "film":
				check(image.save_jpg(folder.path_join("%03d.jpg" % frame),0.95) == OK,"frame")
		frame += 1

func capture() -> void:
	await hold(15,"opening")
	click(lab.to_global(Art.STORE))
	check("occupied" in lab.reason and lab.model.reserve == 5,"structure held")
	await hold(14,"blocked")
	click(lab.to_global(Art.WELL),true)
	await hold(18,"quote")
	button("confirm")
	button("one")
	await hold(36)
	click(lab.to_global(Art.ROOT),true)
	check(lab.model.tick == 3 and lab.pending.get("cost") == 1,"growth at tick 3")
	await hold(17,"wet")
	button("confirm")
	button("one")
	await hold(12)
	await hold(24,"leafing")
	await hold(48,"young")
	button("pause")
	check(lab.model.tick == 10 and lab.model.stage() == "Mature" and lab.model.loose.is_empty(),"mature without timber")
	await hold(20,"mature")
	button("harvest")
	await hold(16)
	button("confirm")
	check(lab.model.stage() == "Stump" and lab.model.owned.size() == 2 and lab.model.loose.size() == 3, "simulated harvest")
	await hold(19,"harvest")
	button("four")
	await hold(6)
	await hold(72,"spent")
	check(lab.model.tick == Grove.END and lab.model.balanced() and lab.model.escaped == 9, "boundary at rest")
	await hold(14,"end")
	button("notes")
	await hold(32,"notes")
	check(lab.notes and lab.model.trips() == [1,6],"observed watering deficits")
	print("M2_CAPTURE frames=",frame," fps=12 mode=",mode)
