extends SceneTree
## The only corruptions here are in disposable read views. Never import them.
const Island=preload("res://app/gameplay/starting_island.gd")
const Book=preload("res://presentation/read_models/village_book.gd")
const Hud=preload("res://presentation/ui/village_hud.gd")
var n:=0
var hud:=Hud.new()

class Fixture extends RefCounted:
	var events:={}
	var reads:=0
	var view: Dictionary
	func _init(s: RefCounted) -> void:
		view=s.display_state().duplicate(true)
		for e in s.snapshot().ledger.events: events[e.event_id]=e.duplicate(true)
	func event(id: int) -> Dictionary:
		reads+=1
		return events.get(id,{}).duplicate(true)
	func book() -> RefCounted:
		var b:=Book.new()
		assert(b.bind(self,view))
		return b

func check(ok: bool,label: String) -> void:
	n+=1
	if not ok:
		push_error("FAIL: "+label)
		quit(1)
		assert(ok,label)

func village(at: int, rain:=0) -> RefCounted:
	var s:=Island.create(true,true,true,true,true,true)
	check(s.awaken("village"),"start")
	if rain:
		check(s.advance_time(rain) and s.cast_power(s.preview_power("rain",0)).ok,"west")
	if at>rain: check(s.advance_time(at-rain),"route")
	return s

func unavailable(b: RefCounted,at: Array) -> void:
	check(b.page(at)==b.missing() or (at[0]=="why" and "Available tasks are unknown" in b.page(at).copy),"unavailable "+str(at))

func household() -> void:
	var s:=village(0)
	var b:=Book.new()
	var at:=["why",6,46]
	b.bind(s,s.display_state())
	var original: Dictionary=b.page(at)
	check("Hungry" not in original.copy and "No meal was offered." in original.copy and "Hunger then · low." in original.copy and "Holly" not in original.copy,"original")
	check(not original.links and "Only task offered" in original.copy and "vs" not in original.copy,"single offer")
	unavailable(b,["why",13,46])
	unavailable(b,["site",104,0])
	for bad in [true,false,0,-2,6.0,"6",null]:
		unavailable(b,["person",bad,0])
		unavailable(b,["why",6,bad])
		check(not b.event(bad),"malformed id")
	check(s.advance_time(7),"seven")
	b.bind(s,s.display_state())
	var ready: Dictionary=b.page(at)
	check(b.event(86).parent_event_ids==[46] and "Still available" in ready.copy and not ready.links,"unclaimed")
	check("Holly" not in ready.copy and "Nobody has used it yet" in ready.copy,"no prophecy")
	check(s.advance_time(13),"twenty")
	b.bind(s,s.display_state())
	var done: Dictionary=b.page(at)
	check("Earlier" in done.chapter and "Holly used it" in done.copy and "No meal" in done.copy,"extra place")
	check(done.links.follow==["why",13,117] and b.event(184).parent_event_ids.has(86),"used")
	var meal: Dictionary=b.page(done.links.follow)
	check("Hunger fell" in meal.copy and meal.links.follow==at,"reciprocal")
	var f:=Fixture.new(s)
	f.view.world.villagers[0].needs.hunger_bps=9999
	check(f.book().page(at)==done,"no rescoring")
	var idle: Dictionary=f.events[46].facts.candidates.pop_front()
	check("incomplete" in f.book().page(at).copy,"no fabricated rival")
	f.events[46].facts.candidates.push_front(idle)
	f.events[184].actors=[13.0]
	check("Later use unknown" in f.book().page(at).copy,"float actor")
	f.events[86].parent_event_ids=[86]
	check("Holly" not in f.book().page(at).copy,"cycle")
	f.events[46].event_id=46.0
	unavailable(f.book(),at)
	f.events.erase(46)
	unavailable(f.book(),at)
	print("TABLE ",JSON.stringify(done))

func water() -> void:
	for cast in [0,25,29]:
		var s:=village(36,cast)
		var b:=Book.new()
		b.bind(s,s.display_state())
		var d: Dictionary=b.page(["why",15,211])
		check("wilting" in d.copy and "Back home" in d.copy,"trip")
		check(("Picked up" in d.copy)==(cast!=25),"pickup")
		check(("Watered" in d.copy)==(cast==0),"delivered")
		if cast:
			var ref:=304 if cast==25 else 335
			check(b.event(ref).parent_event_ids.has(249 if cast==25 else 263),"release")
			check(("No dry beds" if cast==25 else "No beds still qualified") in d.copy and "No water delivered" in d.copy,"loss")
			check(("before pickup" if cast==25 else "after pickup") in d.copy,"phase")
		else: check(b.event(291).parent_event_ids.has(263),"receipt")
		print("POND ",cast," ",JSON.stringify(d))

# Compare the full projection, including private link addresses. Exercise its
# drawing and input paths too, with stable surrogate captions for each key.
func surface(b: RefCounted,addresses: Array) -> Array:
	var out:=[]
	for at in addresses:
		var d: Dictionary=b.page(at)
		out.append(d.duplicate(true))
		var actions:={"close":"Close","back":"Back"}
		for key in d.links:
			var to: Array=d.links[key]
			actions[key]="View "+b.name_of(to[1]) if key=="follow" else key.capitalize()
		d.merge({"face":at[1],"actions":actions,"left":true})
		hud.hits.clear()
		hud.paint.clear()
		hud.regions.clear()
		hud.captions.clear()
		hud.page=0
		hud.detail(Rect2(0,0,640,294),d)
		out.append([hud.captions,hud.hits,hud.paint.filter(func(row):return row[0]=="text"),hud.pages].duplicate(true))
	return out

func stories() -> void:
	var s:=village(20,20)
	var b:=Book.new()
	b.bind(s,s.display_state())
	var then: Array=b.pin(["beliefs",6,0])
	check(then[2]==-1,"before word")
	check(s.advance_time(36),"clearing")
	b.bind(s,s.display_state())
	var earlier: Dictionary=b.page(then)
	check("Earlier" in earlier.chapter and "Heard from" not in earlier.copy and earlier.links.has("newer"),"pin")
	var listener:=["beliefs",6,0]
	var witness:=["beliefs",7,0]
	var site:=["site",104,0]
	var a: Dictionary=b.page(listener)
	var c: Dictionary=b.page(witness)
	check("Heard from Briar" in a.copy and "Perhaps" in a.copy and "24 s" in a.copy,"listener")
	check("Saw rain" in c.copy and "Unsure" in c.copy and "No settled" in c.copy,"uncertain")
	check(b.page(c.links.account).links.follow==listener and b.page(a.links.account).links.follow==witness,"perspective")
	for person in [11,14]:
		check("Saw rain" in b.page(["beliefs",person,0]).copy,"direct")
	var unknown:=["beliefs",39,0]
	check("No memory" in b.page(unknown).copy and not b.page(unknown).links,"no knowledge")
	var levels: Dictionary=b.page(a.links.values)
	for term in Book.DIMENSIONS: check(term.capitalize() in levels.copy,"six")
	check("210" in levels.copy and "105" in levels.copy and "0 → 210" in b.page(a.links.account).copy,"update")
	unavailable(b,["memory",6,77])
	unavailable(b,["memory",7,86])
	unavailable(b,["values",7,0])
	var visit: Dictionary=b.event(234)
	check(visit.event_type=="human.visit_completed" and visit.actors.has(7) and visit.actors.has(8),"meeting")
	for id in visit.parent_event_ids:
		var e: Dictionary=b.event(id,"human.decision")
		if e:
			var meet: Dictionary=b.page(["why",e.actors[0],id])
			check("No story passed" in meet.copy and not meet.links.has("follow"),"company")
			print("MEETING ",JSON.stringify(meet))
	check("Told Alder" in b.page(["why",7,243]).copy and "Heard from Briar" in b.page(["why",6,242]).copy,"exchange")
	var first: Dictionary=b.page(["memory",9,79])
	var second: Dictionary=b.page(["memory",9,87])
	check("Saw rain" in first.copy and "Unsure" in first.copy and "No linked" in first.copy,"Dara direct")
	check("Heard from Clover" in second.copy and "Perhaps" in second.copy and "0 →" in second.copy,"Dara hears")
	check(first.links.newer==["memory",9,87] and second.links.older==["memory",9,79],"both accounts")
	check(b.page(["beliefs",9,0]).links.account==first.links.newer,"current basis")
	check(b.page(second.links.follow).title=="Clover","actual source")
	print("CONFLICT ",JSON.stringify([first,second]))
	var place: Dictionary=b.page(site)
	check("Alder, Fern, Iris" in place.copy and "keeper" not in place.copy,"public")
	var link: Array=place.links.builders
	for who in [6,11,14]:
		var row: Dictionary=b.page(link)
		check(row.links.follow[1]==who and "Reached the clearing" in row.copy,"builder")
		var decision: Dictionary=b.page(row.links.follow)
		check("Agreed" in decision.copy and "Built" in decision.copy and decision.links.follow[0]=="memory","participation")
		link=row.links.another
	print("RAIN ",JSON.stringify([a,c,levels,place]))
	var f:=Fixture.new(s)
	var addresses:=[listener,a.links.account,a.links.values,site,place.links.builders,unknown]
	var before:=surface(f.book(),addresses)
	f.events[191].facts.clear()
	f.events[202].facts.selected_key="possible_keeper"
	f.events[281].facts.origin=99999
	f.events[281].facts.draw=99999
	f.events[448].facts.clear()
	f.view.world.villagers[1].traits.caution=9999
	check(surface(f.book(),addresses)==before,"hidden source, causes, speaker traits, public surface")
	f.events[281].targets=[8]
	unavailable(f.book(),a.links.account)
	f.events[281].targets=[6]
	f.events[281].facts.heard_from=7.0
	unavailable(f.book(),a.links.account)
	f.events[281].facts.heard_from=7
	f.events[281].facts.report="glow"
	unavailable(f.book(),a.links.account)
	f.events[281].facts.report="shower"
	f.view.world.villagers[1].name_seed=0
	var names: RefCounted=f.book()
	check(names.name_of(6)!=names.name_of(7) and names.page(a.links.account).links.follow==witness,"duplicates")
	f.view.world.villagers[1].alive=false
	check(not f.book().page(a.links.account).links.has("follow"),"gone")
	f.events[285].targets=[70]
	check("No linked" in f.book().page(a.links.account).copy,"different subject")
	f.events.erase(504)
	unavailable(f.book(),site)
	f.events.erase(283)
	unavailable(f.book(),a.links.account)
	f=Fixture.new(s)
	f.view.world.villagers[0].memory_ids=[]
	unavailable(f.book(),a.links.account)
	check("missing" in f.book().page(listener).copy,"expired")
	f=Fixture.new(s)
	var cached:=f.book()
	cached.page(site)
	var cost:=f.reads
	for i in 50: cached.page(site)
	check(f.reads-cost<=300,"no repeat scans")
	var replacement:=village(56)
	check(cached.bind(replacement,replacement.display_state()),"replacement")
	unavailable(cached,site)
	check(cached.page(unknown).links.is_empty(),"quiet")
	var two:=village(42,29)
	check(two.cast_power(two.preview_power("rain",2)).ok and two.advance_time(14),"east")
	cached.bind(two,two.display_state())
	check("cloud" in cached.page(witness).copy and "No settled" in cached.page(witness).copy,"alternative")
	unavailable(cached,site)
	var saved: Dictionary=s.snapshot()
	check(s.advance_time(52),"visits")
	b.bind(s,s.display_state())
	var later: Dictionary=b.page(site)
	if later.links.has("visits"):
		check("visit at" in b.page(later.links.visits).copy,"visits")
	print("LATER ",JSON.stringify(later))
	var stable:=Island.Session.new()
	check(stable.restore_candidate(saved),"restore")
	b.bind(stable,stable.display_state())
	check(b.page(listener)==a and b.page(site)==place and stable.snapshot()==saved,"read isolation")

func _initialize() -> void:
	root.add_child(hud)
	household()
	water()
	stories()
	print("WHY_OK ",n)
	quit()
