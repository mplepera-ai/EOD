extends SceneTree
## Inspect the real HUD on the pinned V5 archive and the candidate.
## Only tests read the independent completion receipts.
const Scene = preload("res://prototypes/eod_agents/people_demo.tscn")
const Island = preload("res://app/gameplay/starting_island.gd")
const CASES := {
	6: ["Alder", "set_table", 46, 23, 86, 4, 7, "Late · limit 12 s"],
	20: ["Moss", "rest", 58, 11, 93, 5, 8, "On time · 11 s"],
	9: ["Dara", "eat", 49, 12, 89, 4, 8, "At expiry · 12 s"],
}
var scene: Node3D
var old := false
var capture := false
var folder := ""

func _initialize() -> void:
	if not OS.is_debug_build() or OS.get_cmdline_user_args().size()!=2:
		printerr("Run with assertions and -- before|after /absolute/output")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	assert(args[0] in ["before","after"] and Engine.get_version_info().hash.begins_with("ed1daf0bf"))
	old = args[0]=="before"
	capture = DisplayServer.get_name()!="headless"
	if capture: assert(RenderingServer.get_current_rendering_method()=="mobile")
	folder = args[1]
	call_deferred("check")

func read_estimate() -> String:
	var label: Label = scene.hud.get("estimate")
	if not label or not label.visible: return ""
	return label.text

func inspect(id: int, expected: String) -> bool:
	scene.selected = id
	scene.show_frame()
	var text := read_estimate()
	if old:
		return text.is_empty() and ("Lease expired" in scene.hud.details.text)==(scene.play.current.tick>=12)
	return "Lease expired" not in scene.hud.details.text and text=="Walking estimate\n"+expected

func shot(name: String) -> void:
	if not capture: return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var bar: Control = scene.hud.bottom.get_parent()
	if name=="original": assert(bar.size==bar.get_combined_minimum_size())
	var bounds: Rect2 = bar.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,bar.size)
	assert(root.get_visible_rect().encloses(bounds))
	var screen := root.get_texture().get_image()
	assert(screen.save_jpg(folder.path_join(name+".jpg"),0.93)==OK)

func receipt(id: int, events: Array) -> Dictionary:
	var c: Array = CASES[id]
	var decision: Dictionary = scene.play.source.session.event(c[2])
	assert(decision.event_type=="human.decision" and decision.actors==[id] and decision.facts.selected_action==c[1])
	var matches := events.filter(func(e: Dictionary) -> bool:
		return e.tick<=scene.play.current.tick and e.event_type=="human.task_completed" and e.actors==[id] \
			and e.facts.decision==c[2] and c[2] in e.parent_event_ids and e.facts.action==c[1])
	assert(matches.size()==1)
	var r: Dictionary = matches[0]
	assert(r.event_id==c[4] and r.facts.arrival==c[5] and r.tick==c[6])
	match id:
		6: assert(r.state_deltas.extra_place==1)
		20: assert(r.state_deltas.energy_bps=={"before":1900,"after":900})
		9: assert(r.state_deltas.hunger_bps=={"before":2100,"after":900})
	return r

func check() -> void:
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	var p: RefCounted = scene.play
	var hud: CanvasLayer = scene.hud
	assert(scene.mode=="walking" and scene.selected==6 and p.source.names[6]=="Alder")
	p.spend(11000000)
	# The source has already computed tick 12. Dara's arrival must not leak.
	assert(inspect(6,"Limit at 12 s"))
	assert(inspect(20,"On time · 11 s"))
	assert(inspect(9,"Limit at 12 s"))
	p.spend(1000000)
	hud.pause.pressed.emit()
	assert(p.rate==0 and p.current.tick==12)
	# Playback runs one step ahead. Match the records against a clean
	# unprojected Village Life session stopped exactly at tick 12.
	var clean := Island.create(true,true,true,true,true,true)
	assert(clean.awaken("village"))
	for tick in 12: assert(clean.advance_time(1))
	var snapshot: Dictionary = p.source.session.snapshot()
	var source := var_to_bytes([p.current,p.upcoming,p.source.trips])
	var log := FileAccess.open(folder.path_join("inspection.csv"),FileAccess.WRITE)
	log.store_line("tick,actor,name,decision,action,limit,walking_arrival,walking_detail,estimate,original_detail,receipt,actual_arrival,completed")
	var receipts := FileAccess.open(folder.path_join("receipts.jsonl"),FileAccess.WRITE)
	for id: int in CASES:
		var c: Array = CASES[id]
		var sample: Dictionary = p.upcoming.walking[id]
		assert(sample.end==12 and sample.decision==c[2] and sample.action==c[1] and p.source.names[id]==c[0])
		assert(inspect(id,c[7]))
		var detail: String = hud.details.text
		var estimate := read_estimate().replace("\n"," · ")
		var actual := receipt(id,snapshot.ledger.events)
		assert(actual==clean.event(actual.event_id))
		receipts.store_line(JSON.stringify(actual))
		await shot(str(c[0]).to_lower())
		hud.compare.pressed.emit()
		scene.show_frame()
		assert(scene.mode=="original" and read_estimate()=="" and "Lease expired" not in hud.details.text)
		if id==6:
			assert(p.upcoming.original[id].action=="idle" and "Home" in hud.details.text)
			await shot("original")
		log.store_csv_line(["12",str(id),c[0],str(sample.decision),sample.action,str(sample.end),str(c[3]),
			detail,estimate,hud.details.text,str(actual.event_id),str(actual.facts.arrival),str(actual.tick)])
		hud.compare.pressed.emit()
		assert(inspect(id,c[7]))
		print("INSPECT ",c[0]," @12  ",detail,"  ",estimate,"  receipt ",actual.event_id," @",actual.tick)
	log.close()
	receipts.close()
	if capture and not old:
		root.size = Vector2i(832,468)
		await process_frame
		assert(inspect(6,CASES[6][7]))
		await shot("small")
	p.spend(4000000)
	assert(p.seconds()==12 and p.source.session.snapshot()==snapshot)
	assert(source==var_to_bytes([p.current,p.upcoming,p.source.trips]))
	hud.pause.pressed.emit()
	p.spend(10000000)
	assert(inspect(6,"Late · limit 12 s"))
	p.spend(1000000)
	assert(inspect(6,"Late arrival · 23 s"))
	for id in CASES:
		var decision: int = CASES[id][2]
		var rows: Array = p.source.trips.filter(func(row): return row.decision==decision)
		assert(rows.size()==1 and rows[0].arrival==CASES[id][3])
	p.spend(97000000)
	scene.show_frame()
	assert(p.current.tick==120 and hud.details.text=="End of sample" and read_estimate()=="")
	if not old and not capture: assert(check_routes())
	print("INSPECTION_OK ", "before" if old else "after", " · arrivals, receipts, pause, toggle, lookahead, end")
	quit()

# Compare both views for every selectable person against the frozen V1
# arrival classifications, including the last interval before a recall.
func check_routes() -> bool:
	var file := FileAccess.open(get_script().resource_path.get_base_dir().path_join("v1/trips.csv"),FileAccess.READ)
	var trips := {"quiet":{},"rain":{}}
	var header := file.get_csv_line()
	assert(header[9]=="arrival" and header[11]=="end" and header[12]=="lease")
	while file.get_position()<file.get_length():
		var row := file.get_csv_line()
		if row[1]=="walking": trips[row[0]][int(row[2])] = row
	file.close()
	var labels := {"early":"On time","boundary":"At expiry","late":"Late arrival"}
	for route in trips:
		scene.reset(route=="rain")
		assert(scene.actors.size()==40)
		var p: RefCounted = scene.play
		var shown := 0
		var recalls := 0
		for t in 120:
			assert(p.current.tick==t)
			for id in scene.actors:
				scene.selected = id
				scene.mode = "original"
				scene.hud.refresh()
				assert(read_estimate()=="" and "Lease expired" not in scene.hud.details.text)
				scene.mode = "walking"
				scene.hud.refresh()
				var s: Dictionary = p.upcoming.walking[id]
				if not s.decision:
					assert(read_estimate()=="")
					continue
				var row: PackedStringArray = trips[route][s.decision]
				var arrival := int(row[9])
				var limit := int(row[11])
				assert(int(row[3])==id and row[5]==s.action and limit==s.end)
				var expected := "Limit at %d s"%limit
				if arrival>=0 and arrival<=t: expected = "%s · %d s"%[labels[row[12]],arrival]
				elif t>=limit: expected = "Late · limit %d s"%limit
				assert(read_estimate()=="Walking estimate\n"+expected,str([route,t,id,expected,read_estimate()]))
				if s.decision!=p.source.walkers[id].record.decision: recalls += 1
				shown += 1
			p.spend(1000000)
		assert(shown==(3194 if route=="rain" else 3124))
		assert(recalls==(3 if route=="rain" else 2))
		print("ROUTE ",route," 4800 selections per view, ",shown," active estimates, ",recalls," pre-recall samples")
	return true
