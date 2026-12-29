extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Book = preload("res://presentation/read_models/village_book.gd")
func _initialize() -> void:
	var s:=Island.create(true,true,true,true,true,true)
	assert(OS.is_debug_build() and s.awaken("village"))
	var previous:=0
	for t in [24,600,1800]:
		assert(s.advance_time(t-previous))
		previous=t
		var view: Dictionary=s.display_state()
		var cold:=[]
		var warm:=[]
		var direct: Dictionary
		var at:=["person",15,0]
		for i in 31:
			var b:=Book.new()
			b.bind(s,view)
			var start:=Time.get_ticks_usec()
			direct=b.page(at)
			var middle:=Time.get_ticks_usec()
			var repeat:=b.page(at)
			var end:=Time.get_ticks_usec()
			assert(direct==repeat)
			cold.append(middle-start)
			warm.append(end-middle)
		print("COST ",t," ",JSON.stringify([cold,warm,direct]))
		if t==24:
			var e: Dictionary=s.event(211)
			print("EVIDENCE ",JSON.stringify([e.parent_event_ids,e.facts.input.context.field,s.event(171),s.event(172)]))
			var b:=Book.new()
			b.bind(s,view)
			b.page(["why",15,211])
			print("RETURN ",JSON.stringify(b.page(at)))
	print("OPEN_OK")
	quit()
