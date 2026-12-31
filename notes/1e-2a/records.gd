extends SceneTree
## No altered value ever reaches the simulation, validator, or save writer.
const Island = preload("res://app/gameplay/starting_island.gd")
const Job = preload("res://app/gameplay/checkpoint_job.gd")
const Book = preload("res://presentation/read_models/village_book.gd")
const Utility = preload("res://ai/humans/utility_selector.gd")
const Daily = preload("res://simulation/humans/daily_life.gd")
const VALUES = [0,1,540,999,1000,1300,3499,3500,7499,7500]
const SAW = "Saw wilting crops at West Ridge."
const PERSON = ["person",15,0]

class Copy extends RefCounted:
	var events:={}
	var view: Dictionary
	func _init(s: RefCounted) -> void:
		view=s.display_state().duplicate(true)
		for e in s.snapshot().ledger.events: events[e.event_id]=e
	func event(id: int) -> Dictionary:
		return events.get(id,{}).duplicate(true)
	func book() -> RefCounted:
		var b:=Book.new()
		b.bind(self,view)
		return b
	func villager(id: int) -> Dictionary:
		return view.world.villagers.filter(func(v):return v.id==id)[0]

func need(f: Copy, actor: int, id: int, value: int) -> void:
	var trace: Dictionary=f.events[id].facts
	var v:=f.villager(actor)
	var band: String="low" if value<3500 else ("raised" if value<7500 else "urgent")
	v.needs.hunger_bps=value
	trace.input.needs.hunger_bps=value
	var original:={"traits":trace.input.traits,"needs":trace.input.needs,"current_intent":trace.input.previous_intent}
	# Isolate the threshold. Una's previous meal also blocks a repeat.
	assert(Daily.willing({"needs":trace.input.needs,"current_intent":null},"eat")==(value>=1000))
	if actor==26:
		assert(original.current_intent.action_key=="eat" and not Daily.willing(original,"eat"))
	else:
		assert(Daily.willing(original,"eat")== (value>=1000))
	for i in trace.candidates.size():
		var row: Dictionary=trace.candidates[i]
		trace.candidates[i]=Utility.score_candidate(row.action_key,original,row.target_id)
	assert(Utility.valid_trace(trace,actor,{},true,true,true))
	var book:=f.book()
	var person: Dictionary=book.page(["person",actor,0])
	var why: Dictionary=book.page(["why",actor,id])
	assert("Hungry" not in person.copy+why.copy and "Hunger "+band in person.copy)
	if actor==26:
		assert("No task was offered. No recorded cause." in why.copy)
		assert("Hunger then" not in why.copy and "Missed" not in why.copy)
	else:
		assert("Hunger then · "+band+"." in why.copy)
		assert("No meal was offered." in why.copy)
	# On a later display current pressure can change without changing that choice.
	v.needs.hunger_bps=10000-value
	var later:=f.book()
	var latest: Dictionary=later.page(["person",actor,0])
	assert("Hunger "+("urgent" if value<=2500 else ("raised" if value<=6500 else "low")) in latest.copy)
	assert(later.page(["why",actor,id])==why)
	print("NEED ",JSON.stringify([actor,id,value,person,why,latest]))

func corrupt(s: RefCounted) -> void:
	for kind in ["missing","truncated","float","negative","overflow","wrong_actor","future"]:
		var f:=Copy.new(s)
		var e: Dictionary=f.events[219]
		match kind:
			"missing": f.events.erase(219)
			"truncated": e.facts.candidates.clear()
			"float": e.facts.input.needs.hunger_bps=540.0
			"negative": e.facts.input.needs.hunger_bps=-1
			"overflow": e.facts.input.needs.hunger_bps=10001
			"wrong_actor": e.actors=[15]
			"future": e.tick=25
		var b:=f.book()
		var why: Dictionary=b.page(["why",26,219])
		var person: Dictionary=b.page(["person",26,0])
		assert("No task was offered" not in why.copy+person.copy)
		assert("incomplete" in why.copy and ("unavailable" in person.copy or "incomplete" in person.copy))
		print("GAP ",kind," ",why.copy)
	for kind in ["absent","foreign","malformed","unrelated","wrong_owner","float_link","unlinked","missing_record","future"]:
		var f:=Copy.new(s)
		var m: Dictionary=f.view.world.memories.filter(func(item):return item.id==76)[0]
		match kind:
			"absent": f.events.erase(172)
			"foreign": f.events[172].actors=[14]
			"malformed": f.events[172].targets=[76.0]
			"unrelated": f.events[211].facts.input.context.field.evidence=170
			"wrong_owner": m.owner_id=14
			"float_link": m.interpretation_event_id=171.0
			"unlinked": f.events[211].parent_event_ids=[]
			"missing_record": f.events[172].facts.clear()
			"future": f.events[172].tick=25
		var b:=f.book()
		var direct: Dictionary=b.page(PERSON)
		var why: Dictionary=b.page(["why",15,211])
		assert(direct==b.page(PERSON))
		assert("Saw wilting" not in direct.copy+why.copy)
		assert("Water was available" in direct.copy and "Fetch water" in why.copy)
		print("ISOLATED ",kind," ",JSON.stringify(direct))

func navigation(s: RefCounted) -> Dictionary:
	var fresh:=Book.new()
	fresh.bind(s,s.display_state())
	var direct:=fresh.page(PERSON)
	assert(SAW in direct.copy)
	for at in [["why",15,211],["beliefs",15,0],["person",26,0],["why",26,219]]:
		var b:=Book.new()
		b.bind(s,s.display_state())
		for i in 4:
			b.page(at)
			assert(b.page(PERSON)==direct)
	print("DIRECT ",JSON.stringify(direct))
	return direct

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	var t:=int(args[0])
	var mode:=args[1]
	assert(OS.is_debug_build() and t in [0,24,36] and mode in ["write","read"])
	var s: RefCounted
	if mode=="write":
		s=Island.create(true,true,true,true,true,true)
		assert(s.awaken("village"))
		if t: assert(s.advance_time(t))
		assert(Job.write("village",s.snapshot()).ok)
	else:
		var loaded:=Job.read("village")
		assert(loaded.ok and not loaded.recovered)
		s=loaded.session
	var before: Dictionary=s.snapshot()
	assert(before.world.tick==t)
	var b:=Book.new()
	b.bind(s,s.display_state())
	for pair in [[6,46],[26,219],[15,211]]:
		if t==0 and pair[0]!=6: continue
		print("REAL ",JSON.stringify([pair,b.page(["person",pair[0],0]),b.page(["why",pair[0],pair[1]])]))
	if t==0:
		for value in VALUES:
			if value>=1000: need(Copy.new(s),6,46,value)
	elif t==24:
		for value in VALUES: need(Copy.new(s),26,219,value)
		navigation(s)
		corrupt(s)
	else:
		var old:=b.page(["why",15,211])
		assert(SAW in old.copy and "Earlier" in old.chapter)
		assert("No task was offered. No recorded cause." in b.page(["why",26,219]).copy)
	assert(before==s.snapshot())
	if t==24:
		assert(s.advance_time(12))
		b.bind(s,s.display_state())
		var next:=Book.new()
		next.bind(s,s.display_state())
		assert(b.page(PERSON)==next.page(PERSON) and SAW not in b.page(PERSON).copy)
		assert(SAW in b.page(["why",15,211]).copy)
		print("ADVANCED ",JSON.stringify(b.page(PERSON)))
	print("RECORDS_OK ",t," ",mode)
	quit()
