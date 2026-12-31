extends SceneTree
## G-SEL-01. The ordered IDs are fixture expectations, independent of the picker.
const Village = preload("../village.tscn")
const ORDER := [38,36,39,37]
const FIVE := [38,36,39,37,38]
var scene: Node3D
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures<=8:
			push_error("%s @ %s scale %s"%[label,root.size,root.scaling_3d_scale])

func ids(actors: Array) -> Array:
	var result := []
	for index: int in actors:
		result.append(int(scene.people.Trace.data.ids[index]))
	return result

func selected() -> int:
	return int(scene.people.Trace.data.ids[scene.selected]) if scene.selected>=0 else -1

func finger(p: Vector2, down: bool, index := 0, cancel := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = p
	event.pressed = down
	event.canceled = cancel
	root.push_input(event,true)

func mouse(p: Vector2, down: bool, cancel := false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = p
	event.pressed = down
	event.canceled = cancel
	root.push_input(event,true)

func touch(p: Vector2) -> void:
	finger(p,true)
	finger(p,false)

func wide() -> Vector2:
	scene.command(KEY_HOME)
	scene.sample(28)
	return scene.actor_pixel(28)

func cycles() -> void:
	var p := wide()
	check(ids(scene.candidates(p))==ORDER,"projected order")
	check(ids(scene.candidates(p.round()))==ORDER,"integer pointer order")
	for path: String in ["direct","mouse","touch","jitter"]:
		scene.command(KEY_ESCAPE)
		var sequence := []
		for i in 5:
			match path:
				"direct": scene.tap(p)
				"mouse":
					mouse(p.round(),true)
					mouse(p.round(),false)
				"touch": touch(p)
				"jitter": touch(p+Vector2.DOWN*(i%2)*root.size.y/180.0)
			sequence.append(selected())
			check(ids(scene.tap_cycle)==ORDER,path+" cycle set")
		check(sequence==FIVE,path+" wrap")
		print("CYCLE ",root.size," ",root.scaling_3d_scale," ",path," ",sequence)
	check(scene.prior_tap.is_equal_approx(p),"no drift")
	scene.sample(28)
	touch(p)
	check(selected()==36,"identical seek keeps cycle")
	scene.sample(85)
	check(selected()==36 and scene.tap_cycle.is_empty(),"moving away retires cycle")

func controls() -> void:
	var p := wide()
	touch(p)
	# Exercise the real overlay hit areas with touch press and release.
	for button in [0,2,3,4]:
		touch(scene.ui.button(button).get_center())
		check(selected()==38 and ids(scene.tap_cycle)==ORDER,"button consumed")
	check(not scene.frozen and scene.evening and scene.wet and scene.inspect,"button effects")
	for button in [0,2,2,3,4]:
		touch(scene.ui.button(button).get_center())
	check(scene.frozen and not scene.evening and not scene.wet and not scene.inspect,"restore buttons")
	touch(scene.ui.button(1).get_center())
	check(is_equal_approx(scene.camera.size,scene.CLOSE) and selected()==38 and scene.tap_cycle.is_empty(),"zoom clears old group")
	var close: Vector2 = scene.actor_pixel(28)
	touch(close)
	touch(close)
	check(selected()==38 and ids(scene.tap_cycle)==[38],"close singleton")
	touch(scene.ui.button(1).get_center())
	check(scene.camera.size==scene.WIDE,"wide restored")
	touch(p)
	var other: Vector2 = scene.actor_pixel(0)
	touch(other)
	check(selected()==int(scene.people.Trace.data.ids[0]),"another person")
	touch(p)
	check(selected()==38 and ids(scene.tap_cycle)==ORDER,"return to group")
	var empty: Vector2 = scene.camera.unproject_position(Vector3(-43,0,-26))
	check(scene.candidates(empty).is_empty() and scene.layout.pick(scene.ground(empty))==-1,"empty control")
	touch(empty)
	check(scene.selected==-1 and scene.place==-1 and scene.tap_cycle.is_empty(),"empty clears")
	touch(p)
	scene.command(KEY_N)
	check(scene.tap_cycle.is_empty(),"keyboard selection replaces group")

func gestures() -> void:
	var p := wide()
	touch(p)
	mouse(p,true)
	mouse(p,false,true)
	finger(p,true)
	finger(p,false,0,true)
	finger(p,true)
	finger(p+Vector2.RIGHT*64,true,1)
	finger(p+Vector2.RIGHT*64,false,1)
	finger(p,false)
	check(selected()==38 and ids(scene.tap_cycle)==ORDER,"canceled mouse, touch and two fingers")
	touch(p)
	check(selected()==36,"cancellation did not advance")
	var d := Vector2.RIGHT*26
	mouse(p,true)
	var drag := InputEventMouseMotion.new()
	drag.position = p+d
	drag.relative = d
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag,true)
	mouse(p+d,false)
	var q: Vector2 = scene.actor_pixel(28)
	check(p.distance_to(q)>10 and selected()==36 and scene.tap_cycle.is_empty(),"pan is not a tap")
	touch(q)
	check(selected()==38 and ids(scene.tap_cycle)==ORDER,"pan restarts at new projection")
	touch(q)
	check(selected()==36,"pan second tap")
	# Leave a press in flight across the viewport change.
	finger(q,true)
	root.size = root.size+Vector2i(16,8)
	await process_frame
	await process_frame
	finger(q,false)
	check(selected()==36 and scene.tap_cycle.is_empty(),"resize cancels press and group")
	touch(scene.actor_pixel(28))
	check(selected()==38 and ids(scene.tap_cycle)==ORDER,"resize restarts at new projection")

func run() -> void:
	check(OS.is_debug_build(),"assertions enabled")
	scene = Village.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.frozen = true
	scene.set_process(false)
	for size: Vector2i in [Vector2i(640,360),Vector2i(1280,720),Vector2i(2400,1080)]:
		for scale: float in [1.0,0.75]:
			root.size = size
			root.scaling_3d_scale = scale
			await process_frame
			await process_frame
			check(root.get_visible_rect().size==Vector2(size) and root.scaling_3d_scale==scale,"viewport")
			cycles()
			controls()
			await gestures()
	print("G5A_INPUT checks=",checks," failures=",failures)
	quit(int(failures!=0))
