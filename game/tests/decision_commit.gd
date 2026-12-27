extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const World = preload("res://domain/world/world_state.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const FOOD := {"food_available":true,"rest_available":false,"safety_destination_available":false,
	"social_partner_id":0,"care_available":false}
var checks := 0
var failures := 0
func check(ok: bool, name: String) -> void:
	checks += 1
	if not ok:
		print("FAIL ",name)
		failures += 1

func stage(s: RefCounted, count: int, fault: String) -> bool:
	var before: Dictionary = s._world.snapshot()
	var w := World.new()
	w.restore_validated(before)
	var ledger: RefCounted = s._ledger.fork_tick()
	var m := Maintenance.new()
	m._latest = ledger.latest_causes()
	var old: Dictionary = w.humans.read("villagers",6).current_intent
	for i in count:
		assert(w.clock.advance(12))
		assert(m.step(w,ledger,w.humans.ordered_villager_ids(),s._context_provider))
	var actor: Dictionary = w.humans.read("villagers",6)
	var id: int = actor.current_intent.decision_event_id
	assert(ledger.event(id).facts.selected_action == "eat" and old.action_key == "idle")
	match fault:
		"prior": actor.current_intent = old
		"null": actor.current_intent = null
		"owner": actor.current_intent = w.humans.read("villagers",7).current_intent
		"end": actor.current_intent.planned_end_tick += 1
		"start": actor.current_intent.start_tick += 1
		"target": actor.current_intent.target_id = 7
		"action": actor.current_intent.action_key = "rest"
		"unchanged":
			var other: Dictionary = w.humans.read("villagers",8)
			other.current_intent = null
			w.humans.replace_villager(other)
	w.humans.replace_villager(actor)
	var accepted: bool = s._commit_tick(before,w,ledger)
	print("fault=",fault," prior=",old.decision_event_id," eating=",id," boundaries=",count," accepted=",accepted)
	return accepted

func _initialize() -> void:
	var base := Island.create()
	assert(base.advance_time(132))
	for fault in ["prior","null","owner","end","start","target","action","unchanged"]:
		var many: bool = fault not in ["prior","null"]
		var s = Island.Session.new()
		var control = Island.Session.new()
		for r in [s,control]:
			assert(r.restore_candidate(base.snapshot()) and r.set_action_context(6,FOOD))
			if many: assert(r.set_action_context(7,FOOD))
		var old: Dictionary = s.snapshot()
		var w = s._world
		var l = s._ledger
		var n := 2 if many else 1
		var accepted := stage(s,n,fault)
		check(not accepted and s.snapshot()==old and is_same(s._world,w) and is_same(s._ledger,l),"rollback "+fault)
		if not accepted: check(s.advance_time(12*n),"clean retry")
		check(s.advance_time(12) and control.advance_time(12*n+12),"continue")
		print("tick=",s.snapshot().world.tick," events=",s.snapshot().ledger.events.size()," control=",control.snapshot().ledger.events.size())
		check(s.snapshot()==control.snapshot(),"same continuation")
	print("DECISION_COMMIT checks=",checks," failures=",failures)
	quit(int(failures>0))
