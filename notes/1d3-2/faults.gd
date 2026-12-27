extends SceneTree
const Session = preload("res://app/bootstrap/world_session.gd")
const Island = preload("res://app/gameplay/starting_island.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")

class Fault extends Session:
	var fault := ""
	var checkpoint := {}
	var retained := {}
	func _stage_live(d: Dictionary) -> void:
		request_checkpoint(func(data): checkpoint=data)
		assert(checkpoint.is_empty())
		retained = d
		match fault:
			"null","stale":
				var decision: Dictionary = d.events.filter(func(e): return e.event_type=="human.decision" and e.facts.input.previous_intent!=null)[-1]
				for v in d.world.villagers:
					if v.id==decision.actors[0]:
						assert(v.current_intent.decision_event_id==decision.event_id)
						v.current_intent = null if fault=="null" else decision.facts.input.previous_intent
			"actor": d.events[-1].actors=[99999]
			"order":
				var tmp = d.events[0]
				d.events[0]=d.events[1]
				d.events[1]=tmp
			"cause": d.events[-1].parent_event_ids=[1]
			"witness":
				var seen = d.events.filter(func(e): return e.event_type=="human.observation")[0]
				assert(seen.actors!=[6])
				seen.actors=[6]
			"twice": d.world.spell.response.delivered+=1
			"ghost": d.world.spatial.objects.pop_back()
			"last":
				assert(d.world.tick==56 and d.events[-1].event_id==486)
				d.world.spatial.presences.pop_back()
			"cost": d.world.spell.divine.reserve+=1
			"alias":
				d.world.spell.cells[0]=d.world.spell.cells[1]
				d.world.spell.cells[0].water+=1
			"rng": d.world.rng_streams.values()[0].state+=1
			"typed": d.world.tick=float(d.world.tick)
			"allocator": d.event_next+=1
			"index": d.latest[99999]={}
			"delta": d.events[-1].state_deltas={"stones":4}

func indexes(s: RefCounted, snap: Dictionary) -> void:
	var events: Array = snap.ledger.events
	var ledger: RefCounted = s._ledger
	var m := Session.Maintenance.new()
	m.seed_causes(ledger)
	assert(ledger.latest_causes()==m._latest)
	assert(ledger.claims()==events.filter(func(e):return e.source_system=="human.conversation"))
	assert(ledger.social_records()==events.filter(func(e):return e.source_system=="human.conversation" or (e.source_system=="human.meaning" and e.event_type=="human.memory_created")))
	assert(ledger.display(snap.world.spell).events==events.filter(func(e):return e.source_system in ["human.conversation","human.meaning","island.spell"] or e.event_type=="human.focus_built"))

func action(s: RefCounted, ticks: int) -> bool:
	if ticks==0: return s.cast_power(s.preview_power("rain",0)).ok
	return s.advance_time(ticks)

func test(before: Dictionary, ticks: int, expected: Dictionary, names: Array) -> void:
	var s = Fault.new()
	assert(Validation.valid_snapshot(expected))
	for name in names:
		assert(s.restore_candidate(before))
		indexes(s,before)
		var a: Dictionary = s._revision
		s.fault = name
		s.checkpoint={}
		assert(not action(s,ticks))
		assert(is_same(a,s._revision) and Session.Continuous.anchored(a,s._world,s._ledger))
		assert(s.snapshot()==before and s.checkpoint==before)
		indexes(s,before)
		s.fault=""
		s.checkpoint={}
		assert(action(s,ticks))
		s.retained.world.spell.cells[0].water+=1
		s.retained.events.clear()
		assert(s.snapshot()==expected and s.checkpoint==expected)
		indexes(s,expected)
		print("REJECT ",name," retry=",expected.world.tick," next=",expected.ledger.event_next)

func _initialize() -> void:
	var s := Island.create(true,true,true,true,true)
	assert(s.awaken("focus") and s.advance_time(20))
	var before: Dictionary = s.snapshot()
	var quote: Dictionary = s.preview_power("rain",0)
	var bad := quote.duplicate(true)
	bad.cost=0
	assert(not s.cast_power(bad).ok and before==s.snapshot())
	var root: Dictionary = s._ledger._index
	s._ledger._index=root.duplicate()
	assert(not s.advance_time(1) and not s.cast_power(quote).ok)
	s._ledger._index=root
	assert(s._world.spell.cells[0].is_read_only() and s._ledger._record(1).facts.is_read_only())
	var prior: Array = s._ledger._claims
	s._ledger._claims=[]
	assert(not s.advance_time(1))
	s._ledger._claims=prior
	var exposed: Array = s._ledger.social_records()
	exposed.clear()
	assert(s.snapshot()==before and s.cast_power(quote).ok)
	var rain: Dictionary = s.snapshot()
	assert(not s.cast_power(quote).ok and s.snapshot()==rain)
	test(before,0,rain,["cost","witness","alias","typed"])
	assert(s.advance_time(36))
	var built: Dictionary = s.snapshot()
	test(rain,36,built,["last","actor","order","cause","ghost","allocator","index","delta","null","stale","rng"])
	var dry := Island.create(true,true,true,true)
	assert(dry.awaken("drought") and dry.advance_time(33))
	var pickup: Dictionary = dry.snapshot()
	assert(dry.advance_time(1))
	test(pickup,1,dry.snapshot(),["twice"])
	var broken := built.duplicate(true)
	broken.ledger.event_next+=1
	assert(not s.restore_candidate(broken) and s.snapshot()==built)
	print("FAULTS_OK 16 atomic faults, 2 broken anchors, invalid and stale commands, external allocator gap")
	quit()
