extends SceneTree
## Follow the event high-water mark, not just the intent still visible at the
## end of the window. Repeated actions can retain an older decision ID.
const Island = preload("res://app/gameplay/starting_island.gd")
const Book = preload("res://presentation/read_models/village_book.gd")

func _initialize() -> void:
	var route := OS.get_cmdline_user_args()[0]
	assert(OS.is_debug_build() and route in ["silence","rain"])
	var s := Island.create(true,true,true,true,true,true)
	assert(s.awaken("village"))
	var book := Book.new()
	var cursor := 1
	var count := 0
	for tick in 1801:
		if tick: assert(s.advance_time(1))
		if tick==20 and route=="rain": assert(s.cast_power(s.preview_power("rain",0)).ok)
		var view: Dictionary=s.display_state()
		assert(view.world.tick==tick)
		if cursor==view.ledger.event_next: continue
		book.bind(s,view)
		while cursor<view.ledger.event_next:
			var e: Dictionary=s.event(cursor)
			assert(e.event_id==cursor and e.tick==tick)
			cursor+=1
			if e.event_type!="human.decision": continue
			var actor: int=e.actors[0]
			var jobs:=[]
			for row in e.facts.candidates:
				if row.action_key!="idle": jobs.append(row.action_key)
			var why:=book.page(["why",actor,e.event_id])
			var person:=book.page(["person",actor,0])
			print("ROW ",JSON.stringify([e.event_id,tick,actor,e.facts.input.needs.hunger_bps,jobs,
				e.facts.selected_action,why.chapter,why.copy,person.copy]))
			count+=1
	var snapshot: Dictionary=s.snapshot()
	var events: Array=snapshot.ledger.events.filter(func(e): return e.event_type=="human.decision")
	assert(count==events.size())
	print("IDS ",JSON.stringify(events.map(func(e):return e.event_id)))
	print("CENSUS_OK ",route," ",count)
	quit()
