extends "res://preview/capture.gd"
## Real viewport inputs with explicit time on the inherited scene clock.
## Cosmetic capture frames do not earn any simulation credit.
var now := 0

func frame(us: int) -> void:
	now+=us
	g._process(0.0)

func key(code: int, echo := false) -> void:
	for pressed in [true,false]:
		var event := InputEventKey.new()
		event.keycode=code
		event.pressed=pressed
		event.echo=echo
		root.push_input(event,true)

func finish_worker() -> void:
	var start := Time.get_ticks_msec()
	for i in 9000:
		if not g.busy: break
		await process_frame
		if Time.get_ticks_msec()-start>180000: break
	check(not g.busy and not g.checkpoint_worker,"checkpoint timeout")
	layout()
	print("WORKER ",g.feedback," elapsed_ms=",Time.get_ticks_msec()-start)

const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Play = preload("res://preview/touch_discovery.tscn")
var g: Node
var checks := 0
var profile := ""

func check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		push_error("FAIL "+label)
		quit(1)
		assert(ok,label)

func touch(p: Vector2, down: bool, index := 0, canceled := false) -> void:
	var e := InputEventScreenTouch.new()
	e.position=p
	e.index=index
	e.pressed=down
	e.canceled=canceled
	root.push_input(e,true)

func drag(p: Vector2, index := 0) -> void:
	var e := InputEventScreenDrag.new()
	e.position=p
	e.index=index
	root.push_input(e,true)

func tap(p: Vector2) -> void:
	touch(p,true)
	touch(p,false)

func click(p: Vector2, device := 0) -> void:
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position=p
		e.button_index=MOUSE_BUTTON_LEFT
		e.device=device
		e.pressed=down
		root.push_input(e,true)

func layout() -> void:
	var h = g.hud
	check(h.overflow.is_empty(),"text fit "+str(h.overflow))
	for group: Array in [h.hits.values(),h.regions]:
		for i in group.size():
			var r: Rect2 = group[i]
			check(h.safe.encloses(r) and r.size.x>=48 and r.size.y>=48,"bounds "+str(r))
			for j in i:
				check(not r.grow(-0.01).intersects(group[j]),"overlap "+str(r)+" "+str(group[j]))
	for key: String in h.hits:
		check(h.hit(button(key))==key,"reachable "+key)
	check(not g.time_controls.visible,"single clock")

func button(key: String) -> Vector2:
	check(g.hud.hits.has(key),"missing "+key+" "+str(g.hud.hits.keys())+" "+g.problem)
	return g.hud.hits[key].get_center()

func press(key: String) -> void:
	tap(button(key))
	layout()

func point(x: float, z: float) -> Vector2:
	return g.camera.unproject_position(Vector3(x,0.2,z))

func person(id: int) -> Vector2:
	return g.camera.unproject_position(g.world.pool().visual_position(id)+Vector3.UP*1.5)

func aim(p: Vector2) -> void:
	if g.hud.hit(p)=="block" and g.hud.hits.has("side"): press("side")
	check(g.hud.hit(p)=="","world covered "+str(p)+" "+g.hud.hit(p))
	tap(p)
	layout()

func text_has(word: String) -> bool:
	for op: Array in g.hud.paint:
		if op[0]=="text" and word in op[2]: return true
	return false

func shot(label: String) -> void:
	layout()
	await capture(label)

func digest(value: Variant) -> String:
	return Codec.new().encode(value).sha256_text()

func report() -> void:
	var d: Dictionary = g.session.snapshot()
	print("ROUTE ",d.world.tick," events=",d.ledger.events.size()," ledger=",digest(d.ledger),
		" rng=",digest(d.world.rng_streams)," spell=",digest(d.world.spell)," authority=",digest(d))

func commands(d: Dictionary) -> int:
	return d.ledger.events.filter(func(e):return e.source_system==g.Spell.SOURCE and e.facts.has("command")).size()

func commit(key: String, before: Dictionary, mouse := false) -> void:
	check(g.pending.power==key and g.session.snapshot()==before,"free preview "+key)
	var p := button("confirm")
	click(p,-1)
	check(g.session.snapshot()==before and g.pending.power==key,"ignore synthetic "+key)
	if mouse: click(p)
	else: tap(p)
	click(p,-1)
	layout()
	var after: Dictionary = g.session.snapshot()
	var divine: Dictionary = after.world.spell.divine
	check(divine.reserve==before.world.spell.divine.reserve-g.Spell.COST[key],"reserve "+key)
	check(divine.serial==before.world.spell.divine.serial+1 and commands(after)==commands(before)+1,"one command "+key)
	check(g.result.initiating_command==key and text_has("reserve") and not g.hud.hits.has("confirm"),"receipt "+key)
	check(divine.ready[key]==after.world.tick+g.Spell.DELAY[key],"cooldown "+key)
	print("STATE ",key," before=",digest(before)," after=",digest(after)," rng=",digest(before.world.rng_streams)," -> ",digest(after.world.rng_streams)," events=",before.ledger.events.size()," -> ",after.ledger.events.size()," ready=",divine.ready[key])
	print("CAST ",key," serial=",divine.serial," reserve=",divine.reserve," commands=",commands(after)," ",g.feedback)

func invalid(key: String, p: Vector2) -> void:
	var before: Dictionary = g.session.snapshot()
	aim(p)
	check(g.problem!="" and text_has("×") and not g.hud.hits.has("confirm"),"invalid "+key)
	check(g.session.snapshot()==before,"rejected unchanged "+key)
	print("INVALID ",key," ",g.problem," unchanged=",digest(before))

func decline(key: String, p: Vector2) -> void:
	var before: Dictionary = g.session.snapshot()
	aim(p)
	check(g.pending.get("power")==key and g.hud.hits.has("confirm"),"valid "+key+" "+g.problem)
	press("cancel")
	check(g.session.snapshot()==before and not g.power and not g.pending and not g.feedback,"declined "+key)
	print("CANCEL ",key," unchanged=",digest(before))

func advance(t: int) -> void:
	press("Fast")
	for i in range(t+1):
		var start: int = g.fields.tick
		if start>=t: break
		frame(mini(4,t-start)*250000)
		check(g.fields.tick>start and g.fields.tick-start<=4,"runner progress")
	check(g.fields.tick==t,"missed clock boundary")
	press("Pause")
	g.animate_attention(4.0)
	g.valley._process(4.0)

func route() -> void:
	if profile=="restart":
		key(KEY_F8)
		check(g.busy,"reader started")
		await finish_worker()
		check(g.feedback=="Checkpoint restored" and g.fields.tick==20,"reload")
	else:
		if profile in ["small","tablet","quiet","reduced"]:
			press("help")
			if profile in ["small","tablet"]: press("large")
			if profile in ["small","quiet"]: press("hints")
			if profile in ["small","reduced"]: press("reduced")
			await shot("controls")
			press("close")
		if profile in ["wide","small","orbit"]:
			press("camera")
			press("left")
			press("out")
			press("close")
		if profile in ["normal","small","tablet","wide"]: await inspect_villager(9)
		advance(20)
		check(g.fields.summary(0).stressed>0,"drought")
		if not g.preferences.hints: check(not g.hint,"hints disabled")
		await shot("drought")
		var before: Dictionary = g.session.snapshot()
		press("rain")
		invalid("rain",point(-31,0))
		await shot("invalid")
		decline("rain",point(-20,-10))
		press("rain")
		aim(point(-20,-10))
		check(g.pending.target==0,"west plot")
		await shot("preview")
		commit("rain",before)
		if profile=="grow":
			growth()
			return
		g.valley._process(0.35)
		g.animate_attention(0.65)
		await shot("rain")
		if profile=="normal":
			key(KEY_F7)
			check(g.busy,"writer started")
			await finish_worker()
			check(g.feedback=="Checkpoint saved","save")
	report()
	advance(24)
	report()
	check(g.fields.summary(0).recovering+g.fields.summary(0).healthy>0,"recovery")
	await shot("recovery")
	advance(32)
	report()

func inspect_villager(id: int) -> void:
	var p := person(id)
	aim(p)
	check(g.details.get("entity_id")==id and g._ring.visible and g.hud.hit(p)=="","visible villager "+str(id))
	await shot("villager")
	if g.hud.pages>1:
		press("more")
		check(g.hud.page==1,"read detail")
	if profile=="small": check(g.cluster.size()>1,"crowded fixture")
	if g.cluster.size()>1:
		var next: int = g.cluster[1]
		press("next")
		check(g.selection.selected_id()==next,"crowd cycle")
	press("close")
	check(g.selection.selected_id()==0,"escape")

func controls() -> void:
	press("Pause")
	var initial: Dictionary = g.session.snapshot()
	aim(point(-33,-6))
	check(g.hint!="" and text_has("villager"),"inspection hint")
	press("dismiss")
	check(not g.hint,"dismiss hint")
	aim(person(9))
	var drag_start := point(-20,0)
	touch(drag_start,true)
	drag(drag_start+Vector2(20,0))
	touch(drag_start+Vector2(20,0),false)
	check(g.selection.selected_id()==9 and g.details.entity_id==9,"stable selection")
	press("close")
	press("camera")
	press("home")
	press("close")
	press("help")
	tap(person(9))
	check(g.modal=="controls" and not g.details,"modal owns world")
	press("locked")
	press("sensitivity")
	press("close")
	var cam = g.camera_controller
	var home: Dictionary = cam.state()
	press("camera")
	press("right")
	check(cam.state().yaw==home.yaw and cam.sensitivity==1.5,"locked")
	press("in")
	check(cam.state().zoom<home.zoom,"one finger zoom")
	press("home")
	press("close")
	press("help")
	press("locked")
	press("sensitivity")
	press("sensitivity")
	press("close")
	var p := point(-20,-10)
	var q := point(-13,-8)
	touch(p,true)
	drag(p+Vector2(42,10))
	touch(p+Vector2(42,10),false)
	check(cam.state().focus!=home.focus and not g.details,"pan")
	press("camera")
	press("home")
	press("close")
	press("rain")
	aim(p)
	var yes := button("confirm")
	touch(yes,true)
	touch(p,false)
	touch(p,true)
	touch(yes,false)
	check(not g.pending and not g.power,"no cross panel release")
	press("rain")
	tap(g.hud.regions[-1].position+Vector2(14,18))
	check(not g.pending and not g.problem,"panel body blocks")
	aim(p)
	touch(button("confirm"),true)
	touch(p,true,1)
	touch(yes,false)
	touch(p,false,1)
	check(not g.power,"contested confirm")
	press("rain")
	aim(p)
	touch(p,true)
	touch(q,true,1)
	drag(q+Vector2(28,22),1)
	touch(q+Vector2(28,22),false,1)
	touch(p,false)
	check(not g.pending and not g.power and home.yaw!=cam.state().yaw and home.zoom!=cam.state().zoom,"pinch orbit")
	press("camera")
	press("home")
	press("close")
	press("1x")
	press("rain")
	aim(p)
	check(text_has("Aim held"),"live review")
	frame(1000000)
	press("sign")
	check(g.power=="sign" and not g.pending and text_has("Playing"),"switch cancels and restores speed")
	press("Pause")
	check(g.session.snapshot()==initial,"no command or tick")
	press("lens")
	check(g.selected==0 and text_has("moisture"),"field status")
	press("close")
	press("rain")
	press("side")
	aim(point(20,-10))
	check(g.pending.get("target")==2,"uncover east")
	press("cancel")
	for bad in [true,9.0]:
		check(g.session.preview_power("heal",bad).has("error"),"strict ID")
		check(g.session.preview_power("sign",{"x_cm":bad,"z_cm":0}).has("error"),"strict location")
	check(g.session.snapshot()==initial,"invalid types atomic")

func other_powers() -> void:
	var stone := person(66)
	var dest := point(-13,0)
	var before: Dictionary = g.session.snapshot()
	for interruption in ["cancel","focus","pinch"]:
		press("move")
		touch(stone,true)
		drag(dest)
		check(g.mode==g.Mode.DRAG and not g.hud.hits.has("confirm"),"drag preview")
		match interruption:
			"cancel": touch(dest,false,0,true)
			"focus": g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
			"pinch":
				touch(point(-20,-10),true,1)
				touch(point(-20,-10),false,1)
		touch(dest,false)
		check(g.session.snapshot()==before and not g.power and not g.source,"interrupted "+interruption)
		if interruption=="focus": g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
	press("move")
	aim(stone)
	check(g.source==66,"stone")
	invalid("move",point(-20,-10))
	decline("move",dest)
	press("move")
	touch(stone,true)
	drag(dest)
	await shot("drag")
	touch(dest,false)
	check(g.mode==g.Mode.CONFIRM and g.session.snapshot()==before,"release stages only")
	await shot("move-preview")
	commit("move",before)
	before=g.session.snapshot()
	press("heal")
	invalid("heal",point(-30,0))
	decline("heal",person(9))
	click(button("heal"))
	click(person(9))
	commit("heal",before,true)
	before=g.session.snapshot()
	press("camera")
	for i in 4: press("out")
	press("close")
	press("sign")
	invalid("sign",point(-86,0))
	decline("sign",point(-20,0))
	press("camera")
	press("home")
	press("close")
	press("sign")
	aim(point(-20,0))
	commit("sign",before)
	press("rain")
	check(text_has("Low reserve") and text_has("Affordable") and g.power=="rain","affordable suggestion")
	press("cancel")
	press("1x")
	press("growth")
	invalid("growth",point(-20,-10))
	press("cancel")
	press("Fast")
	press("lens")
	frame(2000000)
	check(text_has("Catching up") and g.fields.tick==4 and g.selected==0,"backlog with panel")
	press("Pause")
	frame(1000000)
	check(text_has("Paused") and text_has("Queued") and g.fields.tick==4,"paused backlog")
	press("Fast")
	frame(0)
	check(g.fields.tick==8 and not text_has("Catching up"),"drained")
	press("close")
	press("Pause")
	# Simulate a new completed tick arriving between preview and submit.
	advance(12)
	press("sign")
	aim(point(-20,0))
	check(g.mode==g.Mode.CONFIRM and g.pending.tick==12,"live quote before external tick")
	check(g.session.advance_time(1),"advance outside view")
	before=g.session.snapshot()
	press("confirm")
	print("STALE ",g.feedback," unchanged=",digest(before))
	check(g.session.snapshot()==before and text_has("No cast") and not g.pending and g.fields.tick==13,"stale receipt")

func growth() -> void:
	var before: Dictionary = g.session.snapshot()
	press("rain")
	invalid("rain",point(-20,-10))
	check(g.problem.begins_with("Ready in") and text_has("Ready in"),"cooldown")
	press("growth")
	invalid("growth",point(-30,0))
	decline("growth",point(-20,-10))
	press("growth")
	aim(point(-20,-10))
	commit("growth",before)

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Run on a rendered display")
		quit(1)
		return
	profile=OS.get_cmdline_user_args()[1]
	g=Play.instantiate()
	root.add_child(g)
	current_scene=g
	g.play_clock=g.PlayClock.new(func(): return now)
	await process_frame
	await process_frame
	if profile=="wide":
		g.simulated_safe_area=Rect2(48,8,864,408)
		g.rebuild()
		tap(Vector2(12,24))
		check(g.hud.hit(Vector2(12,24))=="block" and g.mode==g.Mode.NAVIGATE,"inset")
	print("VIEW ",profile," ",root.get_visible_rect()," safe=",g.hud.safe)
	check(g.coordinator.runner.status().speed=="1x","live opening")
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
		check(g.fields.tick==0 and g.fields.reserve==5 and g.preferences.large,"replay retains settings only")
		layout()
	elif profile=="late":
		advance(20)
		press("rain")
		aim(point(-20,-10))
		commit("rain",g.session.snapshot())
		advance(1800)
		for size in ["normal","large"]:
			check(text_has("After the drought") and text_has("+1734 s") and text_has("Reserve"),"late header")
			check(not g.session.preview_power("rain",0).has("error"),"rain available")
			await shot("reserve-"+size)
			press("rain")
			check(text_has("Ready"),"rain available on dock")
			await shot("available-"+size)
			press("cancel")
			press("help")
			press("large")
			press("close")
		report()
	elif profile=="silence":
		for i in 17: frame(4000000)
		check(g.fields.tick==68 and g.response.harvest and not g.sacred.object,"unassisted harvest")
		check(not g.hint and not g.feedback and not g.power and commands(g.session.snapshot())==0,"unobstructed")
		await shot("silence")
		report()
	else: await route()
	print("DISCOVERY_OK ",profile," checks=",checks)
	quit()
