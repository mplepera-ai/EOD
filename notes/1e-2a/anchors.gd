extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
const Book=preload("res://presentation/read_models/village_book.gd")
const Utility=preload("res://ai/humans/utility_selector.gd")
const Config=preload("res://simulation/humans/human_config.gd")
func _initialize() -> void:
	assert(OS.is_debug_build())
	assert(Book.INTENT_TICKS==Config.CADENCE and Book.PRESSURE==Utility.PRESSURE)
	for village in [false,true]:
		var s:=Island.create(true,true,true,true,true,village)
		var scenario:="village" if village else "focus"
		assert(s.awaken(scenario) and s.advance_time(20))
		if village:
			var meal: Dictionary=s.event(184)
			assert(s.event(86).parent_event_ids==[46] and s.event(86).tick==7)
			assert(meal.tick==20 and meal.actors==[13] and meal.parent_event_ids.has(86) and meal.parent_event_ids.has(117))
			var b:=Book.new()
			b.bind(s,s.display_state())
			var page:=b.page(["why",6,46])
			assert(page.links.follow==["why",13,117])
			var diner:=b.page(page.links.follow)
			assert(page.title=="Alder" and diner.title=="Holly" and diner.links.follow==["why",6,46])
			assert(b.page(diner.links.follow)==page)
			print("MEAL ",JSON.stringify([meal.parent_event_ids,page,diner]))
		assert(s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(36))
		var object:=104 if village else 105
		var id:=511 if village else 486
		var e: Dictionary=s.event(id)
		print("BUILD ",scenario," ",JSON.stringify([id,e.event_type,e.actors,e.targets,e.tick]))
		assert(e.event_type=="human.focus_built" and e.actors==([6,11,14] if village else [6,12,13]))
		assert(e.targets==[object] and s.display_state().world.spell.sacred.object==object)
	print("ANCHORS_OK")
	quit()
