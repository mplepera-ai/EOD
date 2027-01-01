extends "res://preview/discovery_capture.gd"
## Viewport tours use the existing injected clock. The live test uses real time.
var film:=false
var serial:=0
var dir: String
var rendered:=true

func pick(id: int) -> void:
	if g.mode==g.Mode.INSPECT: press("close")
	var p:=person(id)
	if g.hud.hit(p)!="":
		press("camera")
		press("out")
		press("close")
		p=person(id)
	check(g.hud.hit(p)=="","covered "+str(id)+" at "+str(p))
	tap(p)
	for i in g.cluster.size():
		if g.selection.selected_id()==id: break
		press("next")
	check(g.selection.selected_id()==id and g._ring.visible,"select "+str(id))
	layout()

func see(label: String, words: String="", frames:=10) -> void:
	layout()
	if words:
		var d: Dictionary=g.inspection_card()
		check(words in d.copy or words in d.chapter,"missing "+words+" in "+str(d))
		print("PAGE ",label," ",g.fields.tick," ",g.selection.selected_id()," ",JSON.stringify(d))
		check(not g.hud.regions.back().has_point(person(g.selection.selected_id())),"covered selection")
	if not rendered: return
	await shot(label)
	if film:
		for i in frames-1: await RenderingServer.frame_post_draw
		if label in ["available","used","diner","speaker","direct","listener","none","clearing","choice","fetch","pickup","result","home"]:
			for i in g.hud.pages-1:
				press("more")
				for j in 8: await RenderingServer.frame_post_draw

func record_draw() -> void:
	if not rendered: return
	check(root.get_texture().get_image().save_jpg(dir+"/%04d.jpg"%serial,0.95)==OK,"encode")
	serial+=1

func restart() -> void:
	press("help")
	press("replay")
	check(g.modal=="replay","confirmation")
	await see("restart","",6)
	tap(button("replay"))
	await scene_changed
	g=current_scene
	g.set_process(false)
	check(g.fields.tick==0 and not g.reading and not g.trail,"new world")
	now=0
	g.play_clock=g.PlayClock.new(func():return now)
	press("Pause")
	await see("quiet","",5)

func queue_tap(p: Vector2) -> void:
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=p
		e.index=2
		e.pressed=down
		Input.parse_input_event(e)
	await process_frame
	await process_frame

func west(t: int) -> void:
	advance(t)
	press("rain")
	aim(point(-20,-10))
	commit("rain",g.session.snapshot())

func read_rain() -> void:
	advance(56)
	pick(6)
	press("beliefs")
	await see("listener","Heard from")
	press("account")
	await see("memory","keeper")
	if g.hud.pages>1:
		press("more")
		await see("details","Keeper")
	var page: int=g.hud.page
	var cam: Dictionary=g.camera_controller.state()
	press("follow")
	check(g.selection.selected_id()==7,"switch speaker")
	await see("speaker","Unsure")
	press("account")
	await see("direct","Saw rain")
	press("back")
	key(KEY_ESCAPE)
	check(g.selection.selected_id()==6 and g.hud.page==page and g.camera_controller.state()==cam,"return")
	await see("back","Heard from")
	press("back")
	press("values")
	await see("levels","Reverence")
	for i in g.hud.pages-1:
		press("more")
		await see("levels-"+str(i),"Recognition",5)
	press("close")
	pick(39)
	press("beliefs")
	await see("none","No memory")
	press("close")
	var id: int=g.sacred.object
	check(id>0,"focus")
	pick(id)
	await see("clearing","Built the cairn")
	press("builders")
	await see("group","Builder")
	press("another")
	await see("builder","Builder")
	press("follow")
	await see("choice","Build the cairn")
	press("follow")
	await see("builder-memory","Saw rain")
	key(KEY_ESCAPE)
	press("back")
	check(g.selection.selected_id()==id,"back to cairn")
	press("close")
	report()

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	rendered=DisplayServer.get_name()!="headless"
	dir=args[0]
	profile=args[1]
	film=profile=="film"
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.play_clock=g.PlayClock.new(func():return now)
	if rendered:
		await process_frame
		await process_frame
	else: root.size=Vector2i(640,360) if profile=="small" else Vector2i(1280,720)
	g.set_process(false)
	if profile=="wide" and rendered: g.simulated_safe_area=Rect2(65,10,830,412)
	if profile=="tablet" and rendered: g.simulated_safe_area=Rect2(44,12,938,724)
	g.rebuild()
	press("Pause")
	if profile in ["small","wide","tablet"]:
		press("help")
		press("large")
		press("reduced")
		press("close")
	if profile=="locks":
		advance(5)
		pick(6)
		await queue_tap(button("why"))
		check(g.reading==["why",6,46],"queued why")
		await queue_tap(g.hud.regions.back().get_center())
		check(g.reading==["why",6,46] and g.fields.reserve==5,"panel shield")
		key(KEY_BACK)
		check(not g.trail and g.selection.selected_id()==6,"back key")
		press("close")
		key(KEY_F7)
		check(g.busy,"saving")
		await shot("busy")
		tap(person(6))
		check(not g.reading and not g.selection.selected_id(),"locked")
		await finish_worker()
		pick(6)
		press("why")
		var old=g.book
		key(KEY_F8)
		await finish_worker()
		check(g.fields.tick==5 and g.book!=old and not g.trail and not g.reading and not g.details,"same tick invalidation")
		pick(6)
		press("why")
		g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not g.reading and not g.trail and not g.hud.hits.has("back"),"blur")
		g.notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_IN)
		pick(6)
		press("help")
		press("replay")
		check(g.modal=="replay" and g.fields.tick==5,"confirmation")
		tap(button("replay"))
		for i in 30:
			await process_frame
			if current_scene and current_scene!=g: break
		check(current_scene and current_scene!=g,"new scene")
		g=current_scene
		check(g.fields.tick==0 and not g.reading and not g.trail,"replay clears")
	elif profile in ["water","early","late"]:
		advance(24)
		pick(15)
		press("why")
		await see("fetch","wilting")
		if profile=="early":
			press("close")
			west(25)
		advance(28)
		if profile=="early":
			pick(15)
			press("why")
			await see("released","before pickup")
		else:
			await see("pickup","Picked up")
			if profile=="late":
				press("close")
				west(29)
		advance(34)
		if profile=="late":
			pick(15)
			press("why")
		await see("result","Watered" if profile=="water" else "No water delivered")
		advance(36)
		await see("home","Back home")
	elif profile=="offers":
		advance(12)
		pick(6)
		press("why")
		await see("wait","Missed a table place")
		advance(24)
		await see("before","No recorded cause")
		check("Missed" not in g.inspection_card().copy,"expired denial")
		await restart()
		west(20)
		advance(56)
		pick(12)
		press("beliefs")
		await see("cloud","passing cloud")
		pick(13)
		press("beliefs")
		await see("recovery","Unsure")
		press("account")
		press("older")
		await see("earlier-rain","passing cloud")
		press("close")
		advance(96)
		pick(11)
		press("why")
		await see("options","Sociability")
		check(g.reading==["why",11,751],"two tasks")
	elif profile=="double":
		west(29)
		advance(42)
		press("rain")
		aim(point(20,-10))
		commit("rain",g.session.snapshot())
		advance(56)
		pick(7)
		press("beliefs")
		await see("cloud","cloud")
	else:
		if film and rendered: RenderingServer.frame_post_draw.connect(record_draw)
		await see("opening","",5)
		if film:
			for t in [1,2,3,4]:
				advance(t)
				await see("approach"+str(t),"",1)
		advance(5)
		pick(6)
		await see("table","Setting")
		click(button("why"))
		await see("reason","No meal was offered.")
		advance(7)
		await see("available","Still available")
		advance(20)
		await see("used","used it")
		press("follow")
		check(g.selection.selected_id()==13,"meal")
		await see("diner","Hunger fell")
		if film: press("back")
		else: press("follow")
		check(g.selection.selected_id()==6 and g.trail.size()==1,"cycle or back")
		await see("return","Earlier")
		press("close")
		press("1x")
		press("rain")
		aim(point(-20,-10))
		check(g.held=="1x","preview held")
		await see("hold","",4)
		commit("rain",g.session.snapshot())
		press("Pause")
		if film:
			for t in [21,22,24,27,31,36,42,48,50,52,54]:
				advance(t)
				await see("rain"+str(t),"",1)
		await read_rain()
		if profile=="normal": isolation()
		if film:
			await restart()
			advance(24)
			pick(15)
			press("why")
			await see("fetch","wilting")
			for t in range(25,37):
				advance(t)
				if t==28: await see("pickup","Picked up")
				elif t==34: await see("result","Watered")
				elif t==36: await see("home","Back home")
				else: await see("walk"+str(t),"",1)
			if rendered: RenderingServer.frame_post_draw.disconnect(record_draw)
	print("TOUR_OK ",profile," checks=",checks," frames=",serial)
	quit()

class HiddenSource extends RefCounted:
	var original: RefCounted
	func event(id: int) -> Dictionary:
		var e: Dictionary=original.event(id).duplicate(true)
		match id:
			191,448: e.facts.clear()
			202: e.facts.selected_key="possible_keeper"
			281:
				e.facts.origin=15
				e.facts.draw=1
			453: e.facts.input.traits.caution=0
		return e

func transcript() -> Array:
	g.rebuild()
	return [g.inspection_card(),g._links,g.hud.captions,g.hud.hits,g.hud.regions,g.hint,g.feedback,
		g.hud.paint.filter(func(row):return row[0]=="text")].duplicate(true)

func isolation() -> void:
	var original=g.session
	var hidden:=HiddenSource.new()
	hidden.original=original
	for id in [6,39,g.sacred.object]:
		pick(id)
		for key_name in (["builders"] if id==g.sacred.object else ["beliefs","account"] if id==6 else ["beliefs"]):
			press(key_name)
			var before:=transcript()
			g.session=hidden
			g.book=g.Book.new()
			g.book.bind(hidden,g.coordinator.display())
			g._revision={}
			check(transcript()==before,"hidden facts affected HUD")
			g.session=original
			g.book=g.Book.new()
			g.book.bind(original,g.coordinator.display())
			g._revision={}
			check(transcript()==before,"restore HUD")
			print("PRIVATE_OK ",id," ",key_name)
		press("close")

func layout() -> void:
	var prior:=checks
	super.layout()
	print("GEOMETRY ",JSON.stringify([g.fields.tick,g.selection.selected_id(),g.hud.pages,g.hud.hits.size(),checks-prior,g.hud.hits.keys()]))
