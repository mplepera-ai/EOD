extends "res://tests/dry_spell.gd"
const Exchange = preload("res://simulation/humans/story_exchange.gd")
const Readings = preload("res://simulation/humans/local_readings.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Random = preload("res://core/rng/named_rng.gd")
const View = preload("res://presentation/read_models/inspection_view_builder.gd")
const StoryScene = preload("res://preview/stories_travel.tscn")

class Interrupt extends Session:
	var abort := false
	var rejected := false
	func _commit_candidate(data: Dictionary) -> bool:
		if abort:
			for e: Dictionary in data.ledger.events:
				if e.source_system==Exchange.SOURCE:
					rejected = true
					e.facts.origin += 1
					break
		return super._commit_candidate(data)

func claims(data: Dictionary) -> Array:
	return data.ledger.events.filter(func(e):return e.source_system==Exchange.SOURCE)

func resident(data: Dictionary,id: int) -> Dictionary:
	return Spell.Targets.find(data.world.villagers,id,"id")

func position(data: Dictionary,id: int) -> Dictionary:
	return Spell.Targets.find(data.world.spatial.presences,id)

func schedule(data: Dictionary,tick: int) -> Array:
	return Exchange.plan(data.world.spatial.presences,data.world.villagers,data.ledger.events,tick)

func knowledge(data: Dictionary,id: int) -> Array:
	return data.world.memories.filter(func(m):return m.owner_id==id)

func verify_route(before: Dictionary, after: Dictionary) -> void:
	var offered := schedule(before,24)
	check(offered.size()==2 and offered[0].speaker==7 and offered[0].listener==6 and offered[1].speaker==8 and offered[1].listener==9,"stable native opportunities")
	var reversed := before.duplicate(true)
	reversed.world.spatial.presences.reverse()
	reversed.world.villagers.reverse()
	check(offered==schedule(reversed,24),"reverse roster insertion")
	check(claims(before).is_empty() and not before.world.rng_streams.has(Exchange.STREAM),"no early draw")
	check(claims(after).size()==2 and schedule(after,24).is_empty(),"window sealed")
	var first: Dictionary = claims(after)[0]
	check(first.actors==[7] and first.targets==[6] and first.event_id==150 and first.parent_event_ids==[116,146,147],"real memory and both decisions")
	for id in [6,7,8,9]:
		check(resident(after,id).current_intent.action_key=="socialize","voluntary opportunity")
	check(knowledge(before,6).is_empty() and knowledge(after,25).is_empty(),"unaware controls")
	var heard: Array = knowledge(after,6)
	check(heard.size()==1 and heard[0].source_event_id==150 and heard[0].encoded_facts=={"heard_from":7,"report":"shower","tone":"plain","place":"West Ridge"},"report only")
	check(knowledge(after,9).size()==2 and knowledge(after,9)[0]==knowledge(before,9)[0] and knowledge(after,9)[1].source_event_id==155,"two sources preserved")
	check(resident(after,6).beliefs[0].last_update_event_id==154 and resident(after,6).beliefs[0].trust_bps==0,"report recognition only")
	check(after.ledger.events[114].facts.selected_key=="unsure" and after.ledger.events[151].facts.selected_key=="possible_keeper","disagreement")
	for n in [104,114,115,116,146,147,150,151,152,153,154]:
		var e: Dictionary = after.ledger.events[n-1]
		print("TRACE ",n," ",e.event_type," ",e.actors," -> ",e.targets," parents=",e.parent_event_ids,
			" ",e.facts.get("selected_key","")," ",e.facts.get("signed_deltas",{}))
	for id in [7,6,9,25]: print("CARD ",id," ",View.story_evidence(after,id))

func boundaries(before: Dictionary) -> void:
	var data := before.duplicate(true)
	var p := position(data,6)
	p.x_cm = -3599
	check(schedule(data,24)[0].listener==8,"nearest available listener wins ahead of a farther neighbor")
	position(data,8).state="walking"
	for gap in [599,600,601]:
		p.x_cm = -3000-gap
		var s := Session.new()
		check(s.restore_candidate(data) and s.advance_time(1),"actual listener movement "+str(gap))
		check(knowledge(s.snapshot(),6).size()==int(gap<=600),"inclusive speech radius")
		print("DISTANCE ",gap," heard=",knowledge(s.snapshot(),6).size())
	p.x_cm = -3500
	for key in ["x_cm","z_cm","entity_id","site_id"]:
		for value in [true,1.0]:
			var bad := p.duplicate()
			bad[key] = value
			check(Exchange.distance(bad,position(data,7))<0,"typed "+key)
	check(Exchange.distance(p,p)<0,"self")
	p.site_id=0
	check(Exchange.distance(p,position(data,7))<0,"no common site")
	p.site_id=4
	p.state="walking"
	check(Exchange.distance(p,position(data,7))<0,"unavailable")
	for v in data.world.villagers: position(data,v.id).state="walking"
	var quiet := Session.new()
	check(quiet.restore_candidate(data) and quiet.advance_time(1),"quiet round")
	var result := quiet.snapshot()
	check(claims(result).is_empty() and result.world.memories==before.world.memories and result.world.rng_streams==before.world.rng_streams,"no quiet draw or transmission")
	var reluctant := Island.create(true)
	check(reluctant.awaken("stories") and reluctant.advance_time(20) and reluctant.cast_power(reluctant.preview_power("rain",0)).ok,"low social need")
	check(reluctant.advance_time(4) and claims(reluctant.snapshot()).is_empty() and not reluctant.snapshot().world.rng_streams.has(Exchange.STREAM),"eligible but idle")
	var missing := before.duplicate(true)
	resident(missing,7).memory_ids.clear()
	check(not schedule(missing,24).any(func(pair):return pair.speaker==7),"missing owned memory")
	check(not Session.new().restore_candidate(missing),"reject detached memory")

func attacks(before: Dictionary, after: Dictionary) -> void:
	var s := Interrupt.new()
	check(s.restore_candidate(before),"staged")
	var world: RefCounted = s._world
	var ledger: RefCounted = s._ledger
	s.abort = true
	check(not s.advance_time(1) and s.rejected and s.snapshot()==before and is_same(world,s._world) and is_same(ledger,s._ledger),"rollback after RNG and social publication")
	s.abort = false
	check(s.advance_time(1) and s.snapshot()==after,"retry abort exactly once")
	check(s.draw_random(Exchange.STREAM)==-1 and s.advance_time(0) and s.snapshot()==after,"reserved stream and paused refresh")
	var claim: Dictionary = claims(after)[0].duplicate(true)
	claim.erase("event_id")
	check(s.record_event(claim)==0 and not s.process_human_event(150,[6],[],[]).ok and s.snapshot()==after,"cannot inject consumed story")
	for attack in ["remove","wrong owner","parent","cycle","depth","tone","draw","order","rng","decimal","bool","site","listener","origin","private"]:
		var bad := after.duplicate(true)
		var e: Dictionary = bad.ledger.events[149]
		match attack:
			"remove": bad.world.memories.remove_at(3)
			"wrong owner": e.actors=[8]
			"parent","cycle":
				var replacement := 119 if attack=="parent" else 153
				e.parent_event_ids[0] = replacement
				for edge in bad.ledger.edges:
					if edge.child_event_id==150 and edge.parent_event_id==116: edge.parent_event_id=replacement
			"depth": e.facts.depth=2
			"tone": e.facts.tone="tentative"
			"draw": e.facts.draw+=2
			"order": e.facts.ordinal=2
			"rng": bad.world.rng_streams[Exchange.STREAM].state+=1
			"decimal": e.facts.heard_from=7.0
			"bool": e.facts.ordinal=true
			"site": bad.world.spell.gatherings[0].people[0].site_id=0
			"listener": e.targets=[25]
			"origin": e.facts.origin=105
			"private": e.facts.hidden_god=55
		check(not s.restore_candidate(bad) and s.snapshot()==after and not disk.validate(disk.make_envelope(bad)).ok,"reject re-signed "+attack)
	print("Rejected malformed claims, mismatched anchors, cycles and re-signed changes")

func privacy(after: Dictionary) -> void:
	# A different physical tick changes the whole water vector, never the words.
	var s := fresh()
	check(s.advance_time(21) and s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(3),"second physical route")
	var other: Dictionary = s.snapshot()
	check(after.ledger.events[103].facts.cells!=other.ledger.events[103].facts.cells,"different hidden soil")
	var first := Exchange.public_words(claims(after)[0].facts)
	var second := Exchange.public_words(claims(other)[0].facts)
	check(first==second and Exchange.perception(first)==Exchange.perception(second),"equal public words and inputs")
	var trace: Dictionary = after.ledger.events[151].facts.duplicate(true)
	var comparison: Dictionary = other.ledger.events[claims(other)[0].event_id+1].facts.duplicate(true)
	for t in [trace,comparison]: t.erase("observation_event_id")
	check(Codec.new().encode(trace)==Codec.new().encode(comparison),"identical full score catalog and outcome")
	print("PRIVATE soil T20 vs T21 scores ",Codec.new().encode(trace).sha256_text()," ",Codec.new().encode(comparison).sha256_text())
	first.tone = "tentative"
	var seen: Dictionary = Exchange.perception(first).seen
	var catalog := Readings.build(first,seen.quality_bps,false,after.world.spell.legend)
	var choice := Rules.interpret(catalog,resident(after,6).traits,seen,Random.new(910003))
	check(choice.selected_key=="unsure" and choice.candidates.size()==2,"expressed uncertainty matters")
	check(Exchange.words(knowledge(after,6)[0].encoded_facts,6,1).is_empty(),"one hop")
	for bad in [true,6.0]:
		first.heard_from=bad
		check(Exchange.perception(first).is_empty(),"strict speaker ID")
	first.heard_from=7
	first.origin=104
	check(Readings.build(first,8000,false,56).is_empty(),"no private provenance in catalog")

func cooldown(after: Dictionary) -> void:
	var d := after.duplicate(true)
	for v in d.world.villagers:
		if v.id not in [6,7]: position(d,v.id).state="walking"
	var s := Session.new()
	check(s.restore_candidate(d) and s.advance_time(2) and s.cast_power(s.preview_power("rain",0)).ok,"new story during cooldown")
	var stopped := s.snapshot()
	check(schedule(stopped,36).is_empty(),"speaker cooldown and no echo from listener")
	check(s.advance_time(21) and claims(s.snapshot()).size()==2 and s.snapshot().world.rng_streams==stopped.world.rng_streams,"cooldown quiet through tick 47")
	var next := schedule(s.snapshot(),48)
	check(next.size()==1 and next[0].speaker==7 and next[0].listener==6 and next[0].memory.source_event_id!=104,"only new story ready")
	check(s.advance_time(1) and claims(s.snapshot()).size()==3,"exact expiry")

func screen() -> void:
	root.size = Vector2i(1280,720)
	var g := StoryScene.instantiate()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	await process_frame
	g.set_speed("Fast")
	for i in 5: g._process(1.0)
	g.set_speed("Pause")
	g.buttons.rain.pressed.emit()
	tap(g,g.camera.unproject_position(Vector3(-20,0.2,-10)))
	g.cast.pressed.emit()
	g.animate_attention(4)
	g.set_speed("Fast")
	g._process(1.0)
	g.set_speed("Pause")
	check(g.exchanges.size()==2 and g.pulses.is_empty(),"distinct social cue")
	var saved: Dictionary = g.session.snapshot()
	g.animate_attention(4)
	for i in 3:
		g.refresh()
		g._sync()
		check(g.exchanges.is_empty() and g.session.snapshot()==saved,"no replay on refresh")
	g.checkpoint(false)
	g.checkpoint(true)
	check(g.notice=="Checkpoint restored" and g.exchanges.is_empty() and g.session.snapshot()==saved,"restore silent")
	var card: Dictionary = View.story_evidence(saved,6)
	card.line="edited"
	check(View.story_evidence(g.session.snapshot(),6).line=="Rain at West Ridge","detached view")
	g.queue_free()
	await process_frame

func dense() -> void:
	var d := initial.duplicate(true)
	var index := 0
	for v: Dictionary in d.world.villagers:
		var p := position(d,v.id)
		p.merge({"site_id":4,"x_cm":-2700+50*(index%8),"z_cm":-2200+50*floori(index/8.0)},true)
		index+=1
	var s := Session.new()
	check(s.restore_candidate(d) and s.advance_time(20),"dense commons")
	for tick in [20,26]:
		check(s.advance_time(tick-s.snapshot().world.tick) and s.cast_power(s.preview_power("rain",0)).ok,"dense shower")
	check(s.advance_time(46),"dense horizon")
	var data := s.snapshot()
	var windows := {}
	var origins := {}
	var latest := {}
	var reached := {}
	var ok := true
	for c in claims(data):
		var a: int = c.actors[0]
		var b: int = c.targets[0]
		var origin: int = c.facts.origin
		if not reached.has(origin): reached[origin]=[]
		if a==b or a in reached[origin] or b in reached[origin] or c.targets.size()!=1 or c.facts.depth!=1: ok=false
		if c.tick-latest.get(a,-100)<Exchange.COOLDOWN: ok=false
		latest[a]=c.tick
		reached[origin].append_array([a,b])
		windows[c.tick]=windows.get(c.tick,0)+1
		origins[origin]=origins.get(origin,0)+1
	check(ok and origins.size()==2 and windows.values().max()==Exchange.PER_TICK and origins.values().max()==Exchange.PER_ORIGIN,"dense bounds")
	check(schedule(data,72).is_empty() and claims(data).size()==6,"exhausted origins")
	print("DENSE 40 villagers, windows=",windows," origins=",origins," max recipients=1 depth=1")

func run() -> void:
	var base := Island.create(true,true)
	check(base.awaken("stories"),"opt in")
	initial = base.snapshot()
	check(base.advance_time(20) and base.cast_power(base.preview_power("rain",0)).ok and base.advance_time(3),"rain before round")
	var before: Dictionary = base.snapshot()
	check(base.advance_time(1),"share")
	var after: Dictionary = base.snapshot()
	verify_route(before,after)
	boundaries(before)
	attacks(before,after)
	privacy(after)
	check(base.advance_time(12),"tentative round")
	var later: Dictionary = base.snapshot()
	check(claims(later).size()==3 and claims(later)[2].facts.tone=="tentative","bounded loss")
	check(View.story_evidence(later,12).line.ends_with("?") and knowledge(later,12)[0]==knowledge(after,12)[0],"differing report never overwrites direct")
	check(base.advance_time(36) and claims(base.snapshot()).size()==3 and base.snapshot().world.rng_streams.get(Exchange.STREAM)==later.world.rng_streams.get(Exchange.STREAM),"origin cap and no extra draws")
	cooldown(after)
	dense()
	await screen()
	print("STORIES checks=",checks," failures=",failures)
	quit(int(failures>0))
