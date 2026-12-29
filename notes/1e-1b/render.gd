extends "res://preview/discovery_capture.gd"

func inspect(id: int,label: String) -> void:
	var before: Dictionary=g.session.snapshot()
	aim(person(id))
	for i in g.cluster.size():
		if g.details.get("entity_id")==id: break
		press("next")
	check(g.details.get("entity_id")==id and g._ring.visible,"identity "+str(id))
	print("CARD ",g.fields.tick," ",id," ",JSON.stringify(g.inspection_card()))
	await shot(label)
	for i in g.hud.pages-1: press("more")
	press("close")
	check(g.session.snapshot()==before,"unchanged card")

func run() -> void:
	profile=OS.get_cmdline_user_args()[1]
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.play_clock=g.PlayClock.new(func():return now)
	await process_frame
	await process_frame
	check(g.fields.profile=="village" and g.fields.tick==0,"scenario")
	if profile=="tablet":
		g.simulated_safe_area=Rect2(44,12,938,724)
		g.rebuild()
		tap(Vector2(12,24))
		check(g.hud.hit(Vector2(12,24))=="block" and g.mode==g.Mode.NAVIGATE,"inset")
	await shot("opening")
	if profile=="actions":
		controls()
		await other_powers()
		press("help")
		press("large")
		press("replay")
		check(g.fields.tick==13 and g.modal=="replay","replay requires confirmation")
		tap(button("replay"))
		for i in 30:
			await process_frame
			if current_scene!=null and current_scene!=g: break
		check(current_scene!=null and current_scene!=g,"replay timeout")
		g=current_scene
		g.set_process(false)
		check(g.fields.tick==0 and g.fields.reserve==5 and g.preferences.large and g.fields.profile=="village","replay")
		layout()
	elif profile=="power":
		advance(20)
		press("rain")
		invalid("rain",point(-32,0))
		decline("rain",point(-20,-10))
		press("rain")
		aim(point(-20,-10))
		commit("rain",g.session.snapshot())
		growth()
	else:
		advance(5)
		await shot("chores")
		var job: Dictionary=g.work.filter(func(j):return j.action=="set_table" and j.phase=="arrived")[0]
		await inspect(job.actor,"setting")
		press("help")
		press("large")
		press("reduced")
		press("close")
		frame(0)
		check(g.preferences.large and g.preferences.reduced,"preferences")
		await shot("reduced")
		await inspect(job.actor,"large")
		if profile=="normal":
			press("help")
			press("reduced")
			press("large")
			press("close")
			key(KEY_F7)
			check(g.busy and g.checkpoint_worker!=null,"worker")
			await shot("progress")
			await finish_worker()
			var before: Dictionary=g.session.snapshot()
			advance(13)
			key(KEY_F8)
			await finish_worker()
			check(before==g.session.snapshot(),"restore")
			for t in [16,24,28,30,33,38,68,116]:
				advance(t)
				print("SHOT ",t," ",JSON.stringify(g.trips))
				await shot("life-"+str(t))
			advance(120)
			report()
		elif profile=="interrupt":
			advance(29)
			check(g.response.carried==1,"carrying")
			await shot("before")
			press("rain")
			aim(point(-20,-10))
			commit("rain",g.session.snapshot())
			await shot("rain")
			advance(34)
			check(g.response.delivered==0 and g.response.free==2 and g.response.carried==0,"return load")
			await shot("cancelled")
			await inspect(g.trips[0].actor,"reason")
		else:
			advance(20)
			press("rain")
			aim(point(-20,-10))
			commit("rain",g.session.snapshot())
			advance(56)
			await shot("response")
			var ids:=[]
			for m: Dictionary in g.session.display_state().world.memories:
				var f: Dictionary=m.encoded_facts
				if f.get("sight","")=="shower" or f.get("report","")=="shower":
					if m.owner_id not in ids: ids.append(m.owner_id)
			for id: int in ids:
				if g.hud.hit(person(id))=="": await inspect(id,"story-"+str(id))
			report()
	print("RENDER_OK ",profile," ",checks)
	quit()
