extends "res://tests/dry_spell.gd"
const Sight = preload("res://simulation/humans/local_sight.gd")
const Readings = preload("res://simulation/humans/local_readings.gd")
const Delivery = preload("res://simulation/humans/local_witnesses.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Random = preload("res://core/rng/named_rng.gd")
const WitnessScene = preload("res://preview/local_witnesses.tscn")

class Interrupted extends Session:
	var abort := true
	var written := []
	var waiting := false
	var saved := false
	func store_checkpoint(data: Dictionary) -> void:
		written.append(data)
		saved = preload("res://persistence/save_service.gd").new().save_snapshot("inside",data).ok

	func _witnesses(world: RefCounted, ledger: RefCounted, first: int) -> bool:
		var count := written.size()
		request_checkpoint(store_checkpoint)
		waiting = written.size()==count and ledger.next_id()>first and world.spell.divine.reserve==3
		return super._witnesses(world,ledger,first) and not abort

func person(data: Dictionary, id: int) -> Dictionary:
	return Spell.Targets.find(data.world.spatial.presences,id)

func owners(data: Dictionary, e: Dictionary) -> Array:
	var ids := []
	for m: Dictionary in data.world.memories:
		if m.source_event_id != e.event_id: continue
		ids.append(m.owner_id)
		check(Readings.supported(m.encoded_facts) and m.encoded_facts.sight==e.facts.sight,"only projected facts")
		var o: Dictionary = data.ledger.events[m.observation_event_id-1]
		var i: Dictionary = data.ledger.events[m.interpretation_event_id-1]
		check(o.parent_event_ids==[e.event_id] and i.parent_event_ids==[o.event_id] and o.actors==[m.owner_id],"direct chain")
		print(e.event_id," ",m.owner_id," ",o.facts.quality_bps," ",i.facts.selected_key," ",i.facts.confidence_bps)
	print(e.facts.sight," ",ids)
	check(not ids.is_empty() and ids==Sight.observers(data.world.spell.frames[-1].people,e,data.world.spell.cells,e.tick).rows.keys(),"one per eligible observer")
	return ids

func edges(data: Dictionary, e: Dictionary) -> void:
	var cells: Array = data.world.spell.cells
	var p: Dictionary = person(data,13).duplicate()
	for id in [6,7,11,13,25]:
		var villager := person(data,id)
		var row := Sight.inspect_at(villager,e,cells,20)
		print("SIGHT ",id," ",villager.x_cm," ",villager.z_cm," d2=",row.d2," ",row.reason)
	p.merge({"x_cm":-2000,"site_id":0,"state":"walking"},true)
	for offset in [-1,0,1]:
		p.z_cm = -1500-1450-offset
		var row := Sight.inspect_at(p,e,cells,20)
		check(row.reason==("eligible" if offset<=0 else "out of range") and row.d2==(1450+offset)**2,"±1 cm")
		if offset==0: check(row.seen.quality_bps==470,"inclusive quality")
	p.z_cm = -1500
	check(Sight.observers([p,p],e,cells,20).rows.keys()==[13],"deduplicate")
	for key in ["entity_id","site_id","x_cm","z_cm"]:
		for bad in [false,1.0]:
			var malformed := p.duplicate()
			malformed[key] = bad
			check(Sight.inspect_at(malformed,e,cells,20).is_empty(),"integer "+key)
	p.state = "indoors"
	check(Sight.inspect_at(p,e,cells,20).reason=="indoors","interior")
	p.state = "asleep"
	check(Sight.inspect_at(p,e,cells,20).reason=="unaware","zero attention")
	var quiet := initial.duplicate(true)
	for v in quiet.world.villagers: person(quiet,v.id).state="asleep"
	var s := Session.new()
	check(s.restore_candidate(quiet) and s.cast_power(s.preview_power("rain",0)).ok,"unseen rain")
	var after := s.snapshot()
	check(after.world.rng_streams==quiet.world.rng_streams and after.world.memories==quiet.world.memories
		and after.world.villagers==quiet.world.villagers,"zero human effect")
	for event in after.ledger.events.slice(quiet.ledger.events.size()):
		check(event.source_system=="island.spell","no observation")

func interpret(data: Dictionary, e: Dictionary, id: int, known: bool) -> Dictionary:
	var seen: Dictionary = Sight.inspect_at(person(data,id),e,data.world.spell.cells,e.tick).seen
	var catalog := Readings.build(seen.perceived_facts,seen.quality_bps,known,data.world.spell.legend)
	var v := Spell.Targets.find(data.world.villagers,id,"id")
	return Rules.interpret(catalog,v.traits,seen,Random.new(data.world.seed))

func privacy(data: Dictionary, e: Dictionary) -> void:
	var hidden := e.duplicate(true)
	hidden.source_system = "weather"
	hidden.actors = []
	hidden.parent_event_ids = []
	hidden.facts.command.merge({"source":999,"cost":0,"serial":849},true)
	hidden.facts.designer_says_divine = true
	hidden.facts.private_health = 1010
	hidden.facts.cells[0][1] = 0
	hidden.state_deltas.reserve = 0
	hidden.facts.shapes[-1] = "broken"
	hidden.facts.broken = true
	var baseline := interpret(data,e,13,false)
	var variant := interpret(data,hidden,13,false)
	var stored: Dictionary = data.ledger.events[133].facts.duplicate(true)
	stored.erase("observation_event_id")
	check(Codec.new().encode(baseline)==Codec.new().encode(variant) and baseline==stored,"complete normalized comparison")
	print("CATALOG original=",Codec.new().encode(baseline).sha256_text()," hidden=",Codec.new().encode(variant).sha256_text())
	check(baseline.selected_key=="possible_keeper" and baseline.attributed_subject_id!=data.world.spell.divine.god,"independent subject")
	check(interpret(data,e,7,false).selected_key=="unsure" and interpret(data,e,11,false).selected_key=="passing_cloud","distance changes explanation")
	check(interpret(data,e,11,true).selected_key=="possible_keeper","private prior changes explanation")
	check(Readings.familiar(11,[data.world.memories[-1]],"shower").is_empty(),"other person's experience")
	check(Readings.build({"sight":"steadier","health":0},9000,false,56).is_empty(),"unapproved key")
	var broken: Dictionary = baseline.candidates[0].candidate.duplicate(true)
	broken.base_support_bps = true
	check(Rules.sorted_candidates([broken],{56:true}).is_empty(),"malformed catalog")
	for action in ["subject","owner","frame","watermark","fraction","catalog"]:
		var bad := data.duplicate(true)
		match action:
			"subject":
				for event in bad.ledger.events:
					if event.event_type=="human.interpretation" and event.actors==[11]:
						event.facts.candidates[1].candidate.attributed_subject_id = bad.world.spell.divine.god
			"owner": bad.world.memories[-1].owner_id=11
			"frame": bad.world.spell.frames[0].people[7].state="indoors"
			"watermark": bad.world.spell.through-=1
			"fraction": bad.world.spell.frames[0].first=1.0
			"catalog": bad.ledger.events[133].facts.candidates[0].candidate.valence_key="hopeful"
		check(not disk.validate(disk.make_envelope(bad)).ok and not Session.new().restore_candidate(bad),"reject re-signed "+action)

func paused(data: Dictionary) -> void:
	var s := fresh()
	var next := data.duplicate(true)
	person(next,13).merge({"x_cm":4000,"z_cm":0,"site_id":0,"state":"walking"},true)
	person(next,25).merge({"x_cm":-2500,"z_cm":-1550,"site_id":0,"state":"walking"},true)
	check(s.restore_candidate(next),"two walking presences at same tick")
	var growth: Dictionary = s.cast_power(s.preview_power("growth",0)).event
	var ids := owners(s.snapshot(),growth)
	check(25 in ids and 13 not in ids and growth.tick==20,"paused event uses new frame")
	check(s.snapshot().world.spell.frames.size()==2 and s.snapshot().world.memories.slice(0,12)==data.world.memories,"preserve earlier frame")
	var heal: Dictionary = s.cast_power(s.preview_power("heal",9)).event
	check(9 in owners(s.snapshot(),heal) and heal.tick==20,"visible improvement")
	var altered := heal.duplicate(true)
	altered.state_deltas.after.condition_bps = 30
	altered.facts.command.before.condition_bps = 10
	altered.targets.clear()
	check(interpret(s.snapshot(),heal,8,false)==interpret(s.snapshot(),altered,8,false),"private health hidden")
	var after: Dictionary = s.snapshot()
	person(after,9).merge({"x_cm":4000,"z_cm":-800,"site_id":0,"state":"walking"},true)
	check(s.restore_candidate(after),"walking after healing preserves original location")
	check(disk.save_snapshot("walking",s.snapshot()).ok and disk.load_slot("walking",false).snapshot==s.snapshot(),"both frames valid after load")

func stone_and_light() -> void:
	var s := fresh()
	var stone: int = initial.world.spatial.objects[-1].entity_id
	var move: Dictionary = s.cast_power(s.preview_power("move",{"entity_id":stone,"x_cm":1600,"z_cm":700})).event
	owners(s.snapshot(),move)
	var p: Dictionary = person(initial,13).duplicate()
	p.merge({"x_cm":-900,"z_cm":0,"site_id":0},true)
	check(Sight.inspect_at(p,move,[],20).reason=="out of range","only origin visible")
	p.x_cm = 3300
	check(Sight.inspect_at(p,move,[],20).reason=="out of range","only destination visible")
	var later: Dictionary = s.snapshot()
	person(later,13).merge({"x_cm":1600,"z_cm":800,"state":"walking","site_id":0},true)
	check(s.restore_candidate(later),"later bystander cannot obstruct a completed stone move")
	var light: Dictionary = s.cast_power(s.preview_power("sign",{"x_cm":1600,"z_cm":700})).event
	var ids := owners(s.snapshot(),light)
	check(13 in ids,"arriving observer sees only the new light")
	check(Sight.inspect_at(person(s.snapshot(),ids[0]),light,[],light.facts.expires).reason=="expired","light exclusive end")
	check(s.advance_time(light.facts.expires-20),"advance to expiration")
	var memories: Array = s.snapshot().world.memories.filter(func(m):return m.encoded_facts.sight=="glow")
	check(memories.size()==ids.size(),"no sign replay")

func screen() -> void:
	root.size = Vector2i(1280,720)
	var g := WitnessScene.instantiate()
	root.add_child(g)
	g.set_process(false)
	await process_frame
	g.time_controls.buttons.Fast.pressed.emit()
	for i in 5: g._process(1.0)
	g.time_controls.buttons.Pause.pressed.emit()
	g.animate_attention(4)
	g.buttons.rain.pressed.emit()
	tap(g,g.camera.unproject_position(Vector3(-20,0.2,-10)))
	g.cast.pressed.emit()
	check(g.pulses.size()==9 and g.fields.tick==20,"one local cue each")
	var saved: Dictionary = g.session.snapshot()
	g.animate_attention(4)
	for i in 4:
		g.refresh()
		g._sync()
		check(g.pulses.is_empty() and saved==g.session.snapshot(),"no redraw reactions")
	g.checkpoint(false)
	g.checkpoint(true)
	check(g.notice=="Checkpoint restored" and g.pulses.is_empty() and saved==g.session.snapshot(),"silent restore")
	for pair in [[13,"keeper"],[11,"cloud"],[7,"couldn’t"],[25,"Nothing"]]:
		tap(g,g.camera.unproject_position(g.world.pool().visual_position(pair[0])+Vector3.UP*1.5))
		await process_frame
		await process_frame
		print("touch ",pair[0]," ",g.panel.card().get("entity_id")," ",g.panel.card().get("evidence"))
		check(g.panel.visible and g.panel.card().entity_id==pair[0] and pair[1] in g.panel.card().evidence.line,"local card "+str(pair[0]))
		g.panel.clear_requested.emit()
	g.queue_free()
	await process_frame

func run() -> void:
	var base := Island.create(true)
	check(base.awaken("witnesses") and base.advance_time(20),"West Ridge")
	initial = base.snapshot()
	var s := Interrupted.new()
	check(s.restore_candidate(initial),"start")
	var cmd := s.preview_power("rain",0)
	for value in [false,0.0]:
		var bad: Dictionary
		for key in ["target","source","serial","tick","cost"]:
			bad = cmd.duplicate(true)
			bad[key] = value
			reject(s,bad)
	reject(s,cmd)
	check(s.waiting and s.written==[initial] and s.saved and disk.load_slot("inside",false).snapshot==initial,"abort flushes only old state")
	s.abort = false
	var rain: Dictionary = s.cast_power(cmd).event
	var data := s.snapshot()
	check(s.waiting and s.written==[initial,data] and s.saved
		and disk.load_slot("inside",false).snapshot==data,"deferred checkpoint has full chain")
	reject(s,cmd)
	check(Delivery.deliver(s._world,s._ledger,rain.event_id) and data==s.snapshot(),"duplicate delivery")
	check(owners(data,rain)==range(7,16) and rain.facts.cells.size()==9,"nine witnesses of one shower")
	check(data.ledger.events[135].parent_event_ids==[134,135] and data.ledger.events[135].facts.signed_deltas.recognition_bps==231,"belief trace")
	edges(data,rain)
	privacy(data,rain)
	paused(data)
	stone_and_light()
	var visitor := Session.new()
	var arrival := data.duplicate(true)
	person(arrival,25).merge({"x_cm":-2500,"z_cm":-1550,"site_id":0,"state":"walking"},true)
	check(visitor.restore_candidate(arrival) and visitor.advance_time(5),"arrive after shower")
	var card := preload("res://presentation/read_models/inspection_view_builder.gd")
	var later := visitor.snapshot()
	check(card.direct_evidence(later,{"id":25}).title=="Recovered crops · West Ridge","sees later crops without inferring shower")
	check(s.advance_time(6),"later weather")
	var found := false
	for m in s.snapshot().world.memories:
		if m.encoded_facts.sight=="upright" and m.source_event_id>rain.event_id: found=true
	check(found,"later recovery has separate source")
	var second: Dictionary = s.cast_power(s.preview_power("rain",0)).event
	var repeated := false
	for m in s.snapshot().world.memories:
		if m.source_event_id==second.event_id and m.owner_id==11:
			repeated = s.event(m.interpretation_event_id).facts.selected_key=="possible_keeper"
	check(repeated,"real second shower prior")
	await screen()
	print("WITNESSES checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
