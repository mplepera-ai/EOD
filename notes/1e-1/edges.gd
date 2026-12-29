extends "res://preview/discovery_capture.gd"

func corners() -> void:
	layout()
	for k: String in g.hud.hits:
		var r: Rect2=g.hud.hits[k]
		for x in [r.position.x+0.1,r.end.x-0.1]:
			for y in [r.position.y+0.1,r.end.y-0.1]:
				check(g.hud.hit(Vector2(x,y))==k,"corner "+k)

func mouse_button(index: MouseButton, pressed: bool) -> void:
	var e:=InputEventMouseButton.new()
	e.button_index=index
	e.pressed=pressed
	e.position=point(-20,-10)
	root.push_input(e,true)

func run() -> void:
	root.size=Vector2i(1280,720)
	g=Play.instantiate()
	root.add_child(g)
	current_scene=g
	g.play_clock=g.PlayClock.new(func():return now)
	g.set_process(false)
	press("Pause")
	var before: Dictionary=g.session.snapshot()
	var camera=g.camera_controller
	var start: Dictionary=camera.state()
	mouse_button(MOUSE_BUTTON_WHEEL_UP,true)
	mouse_button(MOUSE_BUTTON_RIGHT,true)
	var motion:=InputEventMouseMotion.new()
	motion.position=point(-20,-10)
	motion.relative=Vector2(60,0)
	root.push_input(motion,true)
	mouse_button(MOUSE_BUTTON_RIGHT,false)
	check(camera.state().zoom<start.zoom and camera.state().yaw!=start.yaw,"wheel orbit")
	camera.pan(Vector2(9000,9000))
	check(Vector2(camera.state().focus.x,camera.state().focus.z).length()<=72.001,"bounded pan")
	press("camera")
	press("home")
	press("close")
	for size in [Vector2i(640,360),Vector2i(832,468),Vector2i(960,432),Vector2i(1024,768),Vector2i(1280,720)]:
		root.size=size
		g.simulated_safe_area=Rect2(48,8,864,408) if size.x==960 else Rect2()
		g.rebuild()
		for large in [false,true]:
			corners()
			press("camera")
			corners()
			press("close")
			press("rain")
			aim(point(-20,-10))
			corners()
			var yes:=button("confirm")
			touch(yes,true)
			key(KEY_ESCAPE)
			touch(yes,false)
			check(not g.pending and not g.power,"late release")
			press("help")
			corners()
			press("large")
			press("close")
		print("CORNERS ",size," safe=",g.hud.safe)
	check(g.session.snapshot()==before,"all navigation free")
	press("move")
	aim(person(66))
	aim(point(-13,0))
	commit("move",before)
	press("1x")
	aim(person(9))
	var first: Vector3=g.world.pool().visual_position(9)
	var moved:=false
	for i in 16:
		frame(1000000)
		check(g.selection.selected_id()==9 and g.details.entity_id==9 and g._ring.visible,"follow villager")
		if g.world.pool().visual_position(9)!=first: moved=true
	check(moved,"moving villager fixture")
	press("close")
	print("EDGES_OK ",checks)
	quit()
