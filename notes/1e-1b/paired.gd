extends "res://preview/discovery_capture.gd"
# Same clock and input path. Perturb only camera, card, preference and speed choices.
func run() -> void:
	var args:=OS.get_cmdline_user_args()
	root.size=Vector2i(1280,720)
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	var active: bool=args[1]=="inspect"
	var fast: bool=args[2]=="Fast"
	if fast: press("Fast")
	if active:
		press("help")
		press("reduced")
		press("hints")
		press("close")
		press("camera")
		press("left")
		press("out")
		press("close")
	for t: int in [0,20,56,108,109,110,111,120,300,600,1800]:
		while g.fields.tick<t:
			frame(mini(4,t-g.fields.tick)*250000 if fast else 1000000)
			check(not g.coordinator.last_error and not g.coordinator.runner.status().error,"advance")
		if t==20 and args[0]=="rain":
			press("rain")
			aim(point(-20,-10))
			commit("rain",g.session.snapshot())
		if active:
			var before: Dictionary=g.session.display_state()
			for v: Dictionary in before.world.villagers:
				if g.hud.hit(person(v.id))!="": continue
				aim(person(v.id))
				if g.details.is_empty(): continue
				print("READ ",t," ",JSON.stringify(g.inspection_card()))
				if g.cluster.size()>1: press("next")
				press("close")
				break
			press("camera")
			press("right")
			press("close")
			for i in 3: g._animate()
			check(g.session.display_state()==before,"read-only animation")
		check(g.fields.tick==t,"exact endpoint")
		report()
	print("PAIRED_OK ",args," ",checks)
	quit()
