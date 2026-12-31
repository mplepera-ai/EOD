extends SceneTree
## IV-01–03. Alter disposable projections, never the session or a saved world.
const Island=preload("res://app/gameplay/starting_island.gd")
const Book=preload("res://presentation/read_models/village_book.gd")
const Water="Water was available for dry crops."
const Sight="Saw wilting crops at West Ridge."
var checks:=0
var failures:=0

class Copy extends RefCounted:
	var view: Dictionary
	var events:={}
	func _init(s: RefCounted) -> void:
		view=s.display_state().duplicate(true)
		for e in s.snapshot().ledger.events: events[e.event_id]=e
	func event(id: int) -> Dictionary:
		return events.get(id,{}).duplicate(true)
	func book() -> RefCounted:
		var b:=Book.new()
		b.bind(self,view)
		return b
	func person(id: int) -> Dictionary:
		return view.world.villagers.filter(func(v): return v.id==id)[0]

func check(ok: bool, label: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		print("FAIL ",label)

func receipts() -> void:
	var s:=Island.create(true,true,true,true,true,true)
	assert(s.awaken("village") and s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(36))
	for kind in ["intact","record","id","type","link","update","report","listener","no_listener"]:
		var c:=Copy.new(s)
		match kind:
			"record": c.events[284].facts.erase("record")
			"id": c.events[284].facts.record.erase("id")
			"type": c.events[284].facts.record=0
			"link": c.events[285].facts.erase("memory_created_event_id")
			"update": c.events[285].facts.erase("signed_deltas")
			"report": c.events[281].facts.erase("report")
			"listener": c.events[281].targets=[8]
			"no_listener": c.events[281].targets=[]
		var b:=c.book()
		var card: Dictionary=b.page(["person",6,0])
		var why: Dictionary=b.page(["why",6,449])
		var belief: Dictionary=b.page(["beliefs",6,0])
		var values: Dictionary=b.page(["values",6,0])
		var witness: Dictionary=b.page(["beliefs",7,0])
		var story: Dictionary=b.page(["why",7,243])
		check("Built the cairn" in why.get("copy","") and card==b.page(["person",6,0]),kind+" outcome")
		if kind=="intact":
			check(why.links.follow==["memory",6,86] and belief.links.account==why.links.follow,"linked basis")
			check("Told Alder" in witness.copy and "Heard from Briar" in belief.copy,"testimony")
		else:
			check("unavailable" in why.get("copy","") and "unavailable" in card.copy,kind+" explicit gap")
			check(why.get("links",{}).get("follow",[]).slice(0,1)!=["memory"],kind+" invalid follow")
			check("missing" in belief.get("copy","") and "unavailable" in values.get("copy",""),kind+" basis")
		if kind in ["report","listener","no_listener"]:
			check("Saw rain" in witness.copy and "Told" not in witness.copy+story.get("copy",""),kind+" witness")

func decisions(s: RefCounted) -> void:
	for kind in ["missing","wrong","magnitude","truncated","idle","modifier","traits"]:
		var c:=Copy.new(s)
		var actor:=26 if kind in ["truncated","idle"] else 6
		var id:=219 if actor==26 else 46
		var rows: Array=c.events[id].facts.candidates
		var row: Dictionary=rows.filter(func(r): return r.action_key=="set_table" if actor==6 else r.action_key=="idle")[0]
		match kind:
			"missing": row.erase("pressure_key")
			"wrong": row.pressure_key="energy_bps"
			"magnitude": row.need_bps=8000
			"truncated": rows[0]={"action_key":"idle","target_id":0,"final_score":5}
			"idle": row.need_bps=540
			"modifier": row.modifiers.clear()
			"traits": row.erase("trait_contributions")
		var b:=c.book()
		var why: Dictionary=b.page(["why",actor,id])
		check("incomplete" in why.copy and "No task" not in why.copy and "then" not in why.copy,kind+" choice")
		if actor==26: check("incomplete" in b.page(["person",actor,0]).copy,kind+" person")
	for kind in ["old","target","action","tick","end"]:
		var c:=Copy.new(s)
		var intent: Dictionary=c.person(26).current_intent
		match kind:
			"old": intent.decision_event_id=127
			"target": intent.target_id=65
			"action": intent.action_key="eat"
			"tick": c.events[219].tick=12
			"end": intent.planned_end_tick+=12
		var b:=c.book()
		var page: Dictionary=b.page(["person",26,0])
		check("unavailable" in page.copy and "offered" not in page.copy and not page.links.has("why"),kind+" stale intent")
		check("Now ·" not in b.page(["why",26,intent.decision_event_id]).copy,kind+" not live")
		if kind=="tick": check("incomplete" in b.page(["why",26,219]).copy,"stale decision time")
		if kind=="old": check("Earlier" in b.page(["why",26,127]).chapter,"real earlier decision")
	var real:=Copy.new(s)
	var retained:=0
	for v in real.view.world.villagers:
		if v.current_intent.planned_end_tick>24: continue
		var b:=real.book()
		var page: Dictionary=b.page(["person",v.id,0])
		check("earlier" in page.copy and "Earlier" in b.page(page.links.why).chapter,"retained intent")
		retained+=1
	check(retained>0,"exercised carried intent")

func sightings(s: RefCounted) -> void:
	for kind in ["intact","type","place","plot","site","other_field","source","observation","interpretation","creation","earlier","reading"]:
		var c:=Copy.new(s)
		match kind:
			"type": c.events[154].event_type="human.decision"
			"place": c.events[154].facts.place="East Meadow"
			"plot": c.events[154].facts.plot=2
			"site","other_field":
				if kind=="other_field":
					c.events[154].facts.place="East Meadow"
					c.events[154].facts.plot=2
				var m: Dictionary=c.view.world.memories.filter(func(r): return r.id==76)[0]
				m.encoded_facts.place="East Meadow"
				c.events[172].facts.record=m.duplicate(true)
				c.events[170].facts.perceived_facts.place="East Meadow"
			"source": c.events[154].tick=25
			"observation": c.events[170].tick=25
			"interpretation": c.events[171].tick=25
			"creation": c.events[172].tick=25
			"earlier": c.events[172].tick=13
			"reading": c.events[171].facts.selected_key="possible_keeper"
		var b:=c.book()
		var card: Dictionary=b.page(["person",15,0])
		var why: Dictionary=b.page(["why",15,211])
		check(Water in why.copy and ((Sight in why.copy) if kind=="intact" else "Saw" not in why.copy),kind+" historical sight")
		if c.view.world.tick==24:
			check(Water in card.copy and ((Sight in card.copy) if kind=="intact" else "Saw" not in card.copy),kind+" cold sight")
			check(card==b.page(["person",15,0]),kind+" back")

func _initialize() -> void:
	assert(OS.is_debug_build())
	var s:=Island.create(true,true,true,true,true,true)
	assert(s.awaken("village") and s.advance_time(24))
	decisions(s)
	sightings(s)
	assert(s.advance_time(12))
	sightings(s)
	receipts()
	print("DEFENSIVE ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
