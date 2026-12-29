extends SceneTree
## Test inputs only. No cutoff in production. Each reader runs in a fresh process.
const Island=preload("res://app/gameplay/starting_island.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const ROUTES={"rain":[2063,16757927,16841730],"silence":[2123,16722827,16804223],"focus":[4223,16774119,16827571]}

func digest(d: Dictionary) -> String:
	return Job.Saves.Codec.new().encode(d).sha256_text()

func survey(d: Dictionary) -> void:
	var count:=[0,0,0]
	for e in d.ledger.events:
		if e.event_type!="human.decision": continue
		var jobs: Array=e.facts.candidates.filter(func(row):return row.action_key!="idle")
		count[mini(jobs.size(),2)]+=1
		if jobs.size()>1: print("OPTIONS ",JSON.stringify(e))
		if e.tick==12 and e.actors[0] in [6,23,39,42,43,51]:
			print("OFFER ",e.event_id," ",e.actors[0]," ",e.facts.selected_action," ",jobs.size()," ",e.facts.input.needs.hunger_bps," ",e.facts.input.context.food_available)
	print("COUNTS ",count)
	for m in d.world.memories:
		if m.created_tick<=56 and m.encoded_facts.get("sight")=="shower":
			print("DIRECT ",m.owner_id," ",m.id," ",m.interpretation_event_id," ",d.ledger.events[m.interpretation_event_id-1].facts.selected_key)

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and args.size()==2)
	var route:=args[0]
	var slot:="focus" if route=="focus" else "village"
	var marks: Array=ROUTES[route]
	var last: int=marks[0]
	var store:=Job.Continuous.new("development")
	var path:=store.slot_path(slot)
	var s: RefCounted
	if args[1]=="write":
		assert(not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"))
		s=Island.create(true,true,true,true,true,slot=="village")
		assert(s.awaken(slot))
		if route!="silence":
			assert(s.advance_time(20) and s.cast_power(s.preview_power("rain",0)).ok)
		assert(s.advance_time(1800-s.display_state().world.tick))
		var d: Dictionary=s.snapshot()
		if slot=="village": survey(d)
		var first:=Job.write(slot,d)
		assert(first.ok)
		var original:=FileAccess.get_file_as_bytes(path)
		print("STATE 1800 ",first.raw_bytes," ",digest(d))
		assert(s.advance_time(last-1800))
		d=s.snapshot()
		var saved:=Job.write(slot,d)
		assert(saved.ok and saved.raw_bytes==marks[1])
		print("STATE ",last," ",saved.raw_bytes," ",digest(d))
		var primary:=FileAccess.get_file_as_bytes(path)
		assert(primary!=original and FileAccess.get_file_as_bytes(path+".bak")==original)
		assert(s.advance_time(1))
		d=s.snapshot()
		var before:=digest(d)
		var raw:=Job.Saves.Codec.new().encode(store.make_envelope(d)).to_utf8_buffer().size()
		assert(raw==marks[2])
		var refused:=Job.write(slot,d)
		assert(not refused.ok and "decoded safety limit" in refused.error)
		assert(digest(s.snapshot())==before and s.snapshot()==d)
		assert(FileAccess.get_file_as_bytes(path)==primary and FileAccess.get_file_as_bytes(path+".bak")==original)
		print("STATE ",last+1," ",raw," ",before)
		print("REFUSED ",refused.error," primary=",primary.size()," backup=",original.size()," both unchanged")
		assert(s.advance_time(12))
	else:
		assert(args[1]=="read")
		var restored:=Job.read(slot)
		assert(restored.ok and not restored.recovered)
		s=restored.session
		assert(s.display_state().world.tick==last)
		print("STATE ",last," ",marks[1]," ",digest(s.snapshot()))
		assert(s.advance_time(13))
	assert(s.display_state().world.tick==last+13)
	print("END ",last+13," ",digest(s.snapshot()))
	print("ADJACENT_OK ",route," ",args[1])
	quit()
