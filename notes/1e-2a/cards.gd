extends "res://preview/discovery_capture.gd"
## Keep captures on the real scene, including Back, pagination, and loaded worlds.
var expected_bad:=false
var size_mode:=""

func open_person(id: int) -> void:
	if g.mode==g.Mode.INSPECT: press("close")
	g.cluster=[id]
	g.inspect_entity(id)
	g.rebuild()
	check(g.selection.selected_id()==id,"selected")
	layout()

func record(label: String) -> Dictionary:
	var card: Dictionary=g.inspection_card().duplicate(true)
	var actor: int=g.selection.selected_id()
	var v: Dictionary=g.coordinator.display().world.villagers.filter(func(p):return p.id==actor)[0]
	var row:={"tick":g.fields.tick,"actor":actor,"decision":v.current_intent.decision_event_id,
		"card":card,"links":g._links.duplicate(true),"captions":g.hud.captions.duplicate(true),
		"paint":g.hud.paint.filter(func(p): return p[0]=="text").map(func(p):return p[2])}
	print("CARD ",label," ",JSON.stringify(row))
	for page in g.hud.pages:
		layout()
		check(not g.hud.regions.back().has_point(person(actor)),"covered")
		await shot(label+"-"+str(page))
		if g.hud.pages>1: press("more")
	return row

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	expected_bad=args[1]=="before"
	size_mode=args[2]
	print("SOURCE ",args[3]," ",args[1]," ",root.size," ",size_mode)
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	await process_frame
	await process_frame
	g.rebuild()
	press("Pause")
	if size_mode=="large":
		press("help")
		press("large")
		press("close")
	advance(24)
	open_person(15)
	var direct:=await record("juniper")
	press("why")
	await record("fetch")
	press("back")
	var back:=await record("back")
	press("beliefs")
	press("back")
	var repeat:=await record("belief-back")
	check("Saw wilting crops at West Ridge." in back.card.copy,"missing supported observation")
	if expected_bad:
		check("Saw wilting" not in direct.card.copy and direct!=back,"parent X-02")
	else:
		check(direct==back and direct==repeat,"X-02 card fields")
	open_person(26)
	var idle:=await record("una")
	press("why")
	var why:=await record("idle")
	check(why.decision==219 and ("Hungry" in why.card.copy)==expected_bad and ("Hungry" in idle.card.copy)==expected_bad,"X-01 540")
	press("close")
	press("help")
	press("replay")
	press("replay")
	await scene_changed
	g=current_scene
	g.set_process(false)
	now=0
	g.play_clock=g.PlayClock.new(func():return now)
	press("Pause")
	check(g.fields.tick==0,"restart")
	open_person(6)
	var setter:=await record("alder")
	press("why")
	var job:=await record("setting")
	check(job.decision==46 and "Hunger then · low" in job.card.copy,"recorded hunger")
	check(("Hungry" in setter.card.copy)==expected_bad and ("Hungry" in job.card.copy)==expected_bad,"X-01 1300")
	print("CARDS_OK ",args[1]," ",size_mode," ",checks)
	quit()
