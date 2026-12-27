extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Maintenance = preload("res://simulation/humans/human_maintenance.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
const FOOD := {"food_available": true, "rest_available": false, "safety_destination_available": false,
	"social_partner_id": 0, "care_available": false}

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if OS.get_cmdline_user_args().is_empty(): fresh()
	else: paired()
	quit()

func fresh() -> void:
	var s: RefCounted = Starting.create()
	var ticks := []
	var mixed := []
	var digests := []
	var memory := [OS.get_static_memory_usage()]
	var counts := [Performance.get_monitor(Performance.OBJECT_COUNT)]
	for tick: int in range(1, 289):
		var before: int = s._ledger.next_id()
		var start := Time.get_ticks_usec()
		var ok: bool = s.advance_time(1)
		ticks.append(Time.get_ticks_usec()-start)
		assert(ok and s._ledger.next_id()-before == (40 if tick in [12,144,192,276] else 0))
		if tick in [156,288]:
			memory.append(OS.get_static_memory_usage())
			counts.append(Performance.get_monitor(Performance.OBJECT_COUNT))
	digests.append(Codec.new().encode(s.snapshot()).sha256_text())
	# Separate trajectory. Build the three contexts outside the timed region.
	s = Starting.create()
	for tick: int in range(1, 277):
		if tick not in [144,192,276]:
			assert(s.advance_time(1))
			continue
		assert(s.set_action_context(6 + mixed.size(), FOOD))
		var before: int = s._ledger.next_id()
		var start := Time.get_ticks_usec()
		var ok: bool = s.advance_time(1)
		mixed.append(Time.get_ticks_usec()-start)
		assert(ok and s._ledger.next_id()-before == 41)
	digests.append(Codec.new().encode(s.snapshot()).sha256_text())
	print(JSON.stringify({"ticks": ticks, "mixed": mixed, "memory": memory, "objects": counts, "digests": digests}))

func paired() -> void:
	var versions := ["A61", "fix", "A62"]
	var scripts := {}
	for v: String in versions:
		scripts[v] = load(OS.get_cmdline_user_args()[0] + "/" + v + "/app/bootstrap/incremental_tick_validation.gd")
	var initial: RefCounted = Starting.create()
	var order := ["012","210","120","021","201","102"]
	for tick: int in [144,192,276]:
		assert(initial.advance_time(tick-12-initial._world.clock.tick()))
		for mixed: bool in [false,true]:
			var s := Session.new()
			assert(s.restore_candidate(initial.snapshot()))
			if mixed: assert(s.set_action_context(6, FOOD))
			var ids: Array = s._world.humans.ordered_villager_ids()
			var w: RefCounted = s._world.fork_maintenance(null,ids)
			var l: RefCounted = s._ledger.fork_tick()
			var m := Maintenance.new()
			m._latest = l.latest_causes()
			assert(w.clock.advance(12) and m.step(w,l,ids,s._context_provider))
			assert(l._tail.size() == (41 if mixed else 40))
			var prev: Dictionary = s._world.validation_view()
			var next: Dictionary = w.validation_view()
			for block in range(-1,12):
				for index in order[block % 6]:
					var version: String = versions[int(index)]
					var validator: Script = scripts[version]
					var batch := []
					for i in range(12):
						var start := Time.get_ticks_usec()
						var ok: bool = validator.valid(prev,next,s._ledger,l) if mixed else validator.valid_threshold_only_maintenance(s._world,w,s._ledger,l)
						batch.append(Time.get_ticks_usec()-start)
						assert(ok)
					if block >= 0:
						print(JSON.stringify({"tick":tick,"version":version,"mixed":mixed,"block":block,"us":batch}))
	print("PAIRED_OK")
