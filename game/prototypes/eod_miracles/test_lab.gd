extends SceneTree
## Run headless for input + replay or pass an output directory on Mobile to film.
const Lab = preload("res://prototypes/eod_miracles/miracle_lab.tscn")
const Hand = preload("res://prototypes/eod_miracles/hand_fixture.gd")
const Land = preload("res://prototypes/eod_miracles/clearing.gd")
var g: Node2D
var checks := 0
var failures := 0
var out := ""
var frame_number := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func click(at: Vector2) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = at
	root.push_input(motion,true)
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = at
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e,true)

func button(key: String) -> void:
	click(g.buttons[key].get_global_rect().get_center())

func touch(p: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p
	e.pressed = down
	root.push_input(e,true)

func drag(p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.position = p
	root.push_input(e,true)

func at(p: Vector2i) -> Vector2:
	return g.to_global(Land.screen(p))

func aim() -> void:
	click(at(Hand.START))
	click(at(Hand.DOCK))

func run() -> void:
	g = Lab.instantiate()
	root.add_child(g)
	current_scene = g
	g.set_process(false)
	await process_frame
	await process_frame
	print("M1_LAB detached transfer fixture | one 300-1 | mock carrier, rack and reserve")
	if OS.get_cmdline_user_args().size():
		out = OS.get_cmdline_user_args()[0]
		await film()
	else:
		input_checks()
		var quiet := compare(false,1)
		var assisted := compare(true,1)
		check(compare(false,4) == quiet and compare(true,4) == assisted, "equal trace at 1x and 4x")
		check(quiet[0].custody == "loose" and assisted[0].custody == "site", "divergence at tick 0")
		check(quiet[8].custody == "cargo" and quiet[11].custody == "site", "quiet pickup 8, arrival 11")
		check(quiet[-1].reserve == 5 and assisted[-1].reserve == 4, "one trial price")
		print("QUIET ", quiet[-1].history)
		print("ASSISTED ", assisted[-1].history, " ", assisted[-1].charges, " ", assisted[-1].effects)
		print("TRACE_SHA256 ", var_to_str([quiet,assisted]).sha256_text())
	print("M1_LAB checks=",checks," failures=",failures)
	quit(int(failures > 0))

func input_checks() -> void:
	aim()
	check(g.selected and g.pending.get("ok",false) and g.h.reserve == 5, "viewport mouse preview")
	g._process(4.0)
	check(g.h.tick == 0 and g.h.position == Hand.START, "paused aim")
	var q: Dictionary = g.pending
	button("cancel")
	check(not g.selected and not g.h.confirm(q).ok and g.h.reserve == 5, "cancel clears quote")
	aim()
	q = g.pending
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not g.selected and not g.h.confirm(q).ok and g.speed == 0, "focus loss")
	aim()
	button("pause")
	check(not g.selected and g.h.reserve == 5 and g.h.transfers.is_empty(), "pause clears aim")
	touch(at(Hand.START),true)
	drag(at(Hand.DOCK))
	touch(g.buttons.action.get_global_rect().get_center(),false)
	check(g.pointer == -1 and not g.selected and g.h.transfers.is_empty(), "release over confirm cancels")
	aim()
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	root.push_input(escape,true)
	check(not g.selected and g.h.transfers.is_empty(), "Escape")
	touch(at(Hand.START),true)
	drag(at(Vector2i(700,500)))
	touch(at(Vector2i(700,500)),false)
	check(g.selected and not g.pending.get("ok",true) and "Water" in g.message, "water rejected on drag")
	check(g.h.reserve == 5 and g.h.position == Hand.START, "drag release never spends")
	button("cancel")
	touch(at(Hand.START),true)
	drag(at(Hand.DOCK))
	touch(at(Hand.DOCK),false)
	check(g.pending.get("ok",false) and g.h.custody == "loose", "touch drag preview")
	button("action")
	button("action")
	check(g.h.custody == "site" and g.h.charges.size() == 1 and g.h.reserve == 4, "same-frame confirm")
	button("reset")
	button("rack")
	aim()
	check(not g.h.handoff and not g.pending.get("ok",true), "missing handoff")
	button("action")
	check(g.pending.get("ok",false) and g.target == Hand.SAFE and g.h.reserve == 5, "offer ground only")
	button("action")
	check(g.h.custody == "loose" and g.h.position == Hand.SAFE, "ground after explicit confirmation")
	button("four")
	g._process(0.5)
	button("pause")
	g._process(0.3)
	button("action")
	button("action")
	check(g.pending.get("ok",false) and g.target != Hand.SAFE, "fresh ground fallback after cooldown")
	button("reset")
	aim()
	q = g.pending
	button("one")
	g._process(8)
	check(g.h.tick == 8 and g.h.custody == "cargo" and not g.selected
		and not g.h.confirm(q).ok and g.h.reserve == 5, "worker beats pending aim")

func compare(assist: bool, rate: int) -> Array:
	button("reset")
	if assist:
		aim()
		button("action")
	button("one" if rate == 1 else "four")
	var snapshots := []
	for i in 17:
		if i: g._process(1.0/rate)
		var h: RefCounted = g.h
		check(h.tick == i and h.conserved(), "single owner at tick " + str(i))
		snapshots.append({"tick":h.tick, "revision":h.revision, "worker":h.worker,
			"piece":Hand.PIECE, "position":h.position, "custody":h.custody,
			"reserve":h.reserve, "ready":h.ready, "history":h.history,
			"transfers":h.transfers, "charges":h.charges, "effects":h.effects}.duplicate(true))
	return snapshots

func frames(count: int, still := "") -> void:
	for i in count:
		g._process(1.0/12)
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if i == 0 and still:
			check(image.save_png(out.path_join(still + ".png")) == OK, "still " + still)
		check(image.save_jpg(out.path_join("%03d.jpg" % frame_number),0.94) == OK, "film frame")
		frame_number += 1

func film() -> void:
	await frames(15,"opening")
	touch(at(Hand.START),true)
	await frames(10)
	var wet := Vector2i(700,500)
	drag(at(wet))
	touch(at(wet),false)
	check("Water" in g.message and g.h.reserve == 5, "filmed refusal")
	await frames(30,"refused")
	button("cancel")
	await frames(8)
	touch(at(Hand.START),true)
	await frames(7)
	for i in 10:
		drag(at(Hand.START).lerp(at(Hand.DOCK),(i+1)/10.0))
		await frames(1)
	touch(at(Hand.DOCK),false)
	check(g.pending.get("ok",false) and g.h.reserve == 5, "filmed preview")
	await frames(24,"preview")
	button("action")
	await frames(11)
	check(g.h.custody == "site" and g.h.reserve == 4, "filmed delivery")
	await frames(29,"delivered")
	button("reset")
	button("four")
	await frames(24)
	await frames(9,"carrier")
	await frames(11,"quiet")
	check(g.h.custody == "site" and g.h.reserve == 5, "filmed quiet control")
	print("M1_FILM 12fps frames=",frame_number)
