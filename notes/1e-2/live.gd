extends "res://preview/discovery_capture.gd"
## Use the scene's real PlayClock and real post-draw callbacks throughout.
var start := 0
var committed := 0
var simulation_us := 0
var last_commit := 0
var pending_page := 0
var turn_key := ""

func page_input(key_name: String) -> void:
	pending_page=Time.get_ticks_usec()
	turn_key=key_name
	if key_name=="open":
		for v: Dictionary in g.coordinator.display().world.villagers:
			if g.hud.hit(person(v.id))=="":
				inspect_live(v.id)
				break
		check(g.mode==g.Mode.INSPECT,"inspection")
	else:
		press(key_name)
	print("INPUT ",committed," ",turn_key," ",Time.get_ticks_usec()-pending_page," ",g.reading)


func advance_one(n: int) -> bool:
	var begin := Time.get_ticks_usec()
	assert(n==1)
	var ok: bool=g.session.advance_time(n)
	var end := Time.get_ticks_usec()
	simulation_us+=end-begin
	check(ok,"advance")
	if ok:
		committed+=1
		last_commit=end-start
	return ok

func inspect_live(id: int) -> void:
	aim(person(id))
	for i in range(g.cluster.size()):
		if g.details.get("entity_id")==id: break
		press("next")
	check(g.details.get("entity_id")==id,"identity")
	print("CARD ",committed," ",id," ",JSON.stringify(g.inspection_card()))

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[1]
	var goal := int(args[2])
	var rate := 4 if mode=="Fast" else 1
	var rain := mode=="1x"
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	press("Pause")
	g.coordinator.runner._advance=advance_one
	for i in 6: await RenderingServer.frame_post_draw
	check(g.fields.tick==0 and Engine.time_scale==1.0,"warmup")
	print("BEGIN ",mode," ",goal," ",Time.get_datetime_string_from_system(true))
	start=Time.get_ticks_usec()
	press(mode)
	var clock=g.play_clock
	print("INITIAL ",clock.requested_us," ",clock.paused_us)
	var previous:=start
	var tick:=0
	var deadline:=false
	var cumulative:=0
	var frames:=0
	while Time.get_ticks_usec()-start<(goal+300)*1000000:
		await RenderingServer.frame_post_draw
		var stamp:=Time.get_ticks_usec()
		var status: Dictionary=g.coordinator.runner.status()
		var count:=committed-tick
		tick=committed
		check(tick==g.fields.tick and status.speed==mode and count<=4 and status.error=="" and g.coordinator.last_error=="","frame status")
		frames+=1
		var sim:=simulation_us-cumulative
		cumulative=simulation_us
		var elapsed:=stamp-start
		var admitted:=tick*1000000+roundi(status.pending_ticks*1000000)
		check(admitted==clock.requested_us,"credit accounting")
		# frame, elapsed us, gap us, tick, pending s, steps, simulation us,
		# last commit us, admitted us, catching up, visible catch-up indicator
		print("F ",frames," ",elapsed," ",stamp-previous," ",tick," ",status.pending_ticks," ",count," ",sim," ",last_commit," ",admitted," ",int(status.catching_up)," ",int(text_has("Catching up")))
		print("DRAW ",frames," ",int(g.mode==g.Mode.INSPECT)," ",stamp-previous)
		if pending_page:
			print("PAGE_US ",frames," ",turn_key," ",stamp-pending_page)
			pending_page=0
		previous=stamp
		if not deadline and elapsed*rate>=goal*1000000:
			print("DEADLINE ",frames," ",elapsed," ",tick," ",status.pending_ticks)
			deadline=true
		if count and rain:
			var input_start:=Time.get_ticks_usec()
			if tick>=20 and g.fields.divine.showers==0:
				check(tick==20,"rain boundary")
				press("rain")
				aim(point(-20,-10))
				check(g.held=="1x" and g.pending.target==0,"hold at west")
				press("confirm")
				check(g.fields.divine.showers==1,"rain")
				print("RAIN ",tick," at_us=",input_start-start," input_us=",Time.get_ticks_usec()-input_start)
		if count:
			for mark in ([60,300,600,1080,1500] if rain else [8,40,72]):
				var step:=10 if rain else 5
				var actions:=["open","why","back","beliefs","account" if g.hud.hits.has("account") else "back","close"]
				for i in actions.size():
					var at: int=mark+i*step
					if tick>=at and tick-count<at: page_input(actions[i])
		if tick>=goal and deadline: break
	press("Pause")
	check(tick>=goal and deadline and clock.inactive_us==0,"complete uninterrupted session")
	print("STOP ",clock.requested_us," ",g.coordinator.runner.status().pending_ticks," active_us=",clock.active_us," paused_us=",clock.paused_us)
	print("END ",tick," ",last_commit," ",previous-start," ",frames," ",Time.get_datetime_string_from_system(true))
	await shot("endpoint")
	report()
	print("LIVE_OK ",mode," ",goal)
	quit()
