extends SceneTree
## A fresh process reads the exact Village checkpoint created by each writer.
const Island=preload("res://app/gameplay/starting_island.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const Book=preload("res://presentation/read_models/village_book.gd")
const WAITING={6:110,23:124,39:137,42:138,43:139,51:147}

class Records extends RefCounted:
	var original: RefCounted
	var omitted:=0
	var truncated:=0
	func event(id: int) -> Dictionary:
		if id==omitted: return {}
		var e: Dictionary=original.event(id)
		if id==truncated:
			e=e.duplicate(true)
			e.facts.candidates.pop_front()
		return e

func probe(s: RefCounted, at: Array, mode: String) -> void:
	var view: Dictionary=s.display_state().duplicate(true)
	var records:=Records.new()
	records.original=s
	var book:=Book.new()
	book.bind(records,view)
	var page:=book.page(at)
	var text: String=page.copy
	for forbidden in ["Table full","every seat","won this time","Staying home","priority","All meal","All mats","vs 5"]:
		assert(forbidden not in text)
	var opening:=book.page(["person",at[1],0])
	assert("Hungry" not in text and "Hungry" not in opening.copy)
	if mode=="single":
		assert("Only task offered" in text and "Set another place" in text and "No meal was offered" in text)
		assert("Table full" not in opening.copy and "Task scores" not in text and "Hunger then · low." in text)
	elif mode=="none":
		assert("No task was offered. No recorded cause." in text)
		assert("Task scores" not in text and "Only task" not in text)
		if view.world.tick==24: assert("Earlier" in page.chapter and "Missed" not in text)
	else:
		assert("Pray 18" in text and "Talk with Gale 20" in text and "Sociability" in text)
	print("PAGE ",view.world.tick," ",at," ",JSON.stringify(page))
	# Challenge an inference from current household use, other needs or rank.
	var altered:=view.duplicate(true)
	var daily: Dictionary=altered.world.spell.daily
	daily.last[str(at[1])]={"eat":99999,"rest":99999}
	for v in altered.world.villagers:
		if v.id!=at[1]:
			v.needs.hunger_bps=9999
			v.needs.energy_bps=9999
	book.bind(records,altered)
	assert(book.page(at)==page)
	assert(book.page(["person",at[1],0])==opening)
	if mode=="none" and view.world.tick==24:
		for replacement in ["eat","rest"]:
			var later:=altered.duplicate(true)
			later.world.spell.daily.denied[str(at[1])]=replacement
			book.bind(records,later)
			assert(book.page(at)==page)
	records.omitted=at[2]
	book.bind(records,view.duplicate(true))
	var gap:=book.page(at)
	assert("Available tasks are unknown" in gap.copy and not gap.links)
	records.omitted=0
	records.truncated=at[2]
	book.bind(records,view.duplicate(true))
	var incomplete:=book.page(at)
	assert("incomplete" in incomplete.copy and "No task was offered" not in incomplete.copy)
	print("GAPS ",at," ",gap.copy," / ",incomplete.copy)

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and args.size()==2)
	var t:=int(args[0])
	var s: RefCounted
	if args[1]=="write":
		assert(not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")))
		s=Island.create(true,true,true,true,true,true)
		assert(s.awaken("village"))
		if t==96:
			assert(s.advance_time(20) and s.cast_power(s.preview_power("rain",0)).ok)
		assert(s.advance_time(t-s.display_state().world.tick))
		assert(Job.write("village",s.snapshot()).ok)
	else:
		assert(args[1]=="read")
		var loaded:=Job.read("village")
		assert(loaded.ok and not loaded.recovered)
		s=loaded.session
	var before: Dictionary=s.snapshot()
	assert(before.world.tick==t)
	if t==96:
		probe(s,["why",11,751],"multi")
	else:
		probe(s,["why",6,46],"single")
		print("DENIED ",t," ",JSON.stringify(before.world.spell.daily.denied))
		for id in WAITING: probe(s,["why",id,WAITING[id]],"none")
	assert(s.snapshot()==before)
	print("OFFERS_OK ",t," ",args[1])
	quit()
