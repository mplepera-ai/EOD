extends RefCounted
const Stories = preload("res://persistence/snapshots/story_validation.gd")
const Exchange = preload("res://simulation/humans/story_exchange.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const Sight = preload("res://simulation/humans/local_sight.gd")
const Readings = preload("res://simulation/humans/local_readings.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")

## Phase 0B validates arithmetic, complete chains, edges and owner anchors.
## This additionally proves who should have seen what, in which order, and
## whether the entire catalog was supported by that person's earlier evidence.
static func valid_frame(frame: Variant, world: Dictionary) -> bool:
	if not Spatial.exact(frame,["first","people"]) or not frame.first is int: return false
	if not frame.people is Array or frame.people.size()!=world.villagers.size(): return false
	var spatial: Dictionary = world.spatial.duplicate(true)
	spatial.presences = frame.people.duplicate(true)
	for i in frame.people.size():
		if not frame.people[i] is Dictionary or frame.people[i].get("entity_id") != world.villagers[i].id: return false
	for o: Dictionary in spatial.objects:
		var p := {"entity_id":o.entity_id,"x_cm":o.x_cm,"z_cm":o.z_cm,"site_id":0,"state":o.state}
		spatial.presences.append(p)
	return Spatial.validate(spatial,world)

# Re-quote historical heals and movement clearance with the same people
# that occupied the island when the command was admitted. Keep the replayed
# stone positions, and never overwrite current presences in the save.
static func at_event(physical: Dictionary, frames: Array, event_id: int) -> Dictionary:
	var people := []
	for frame: Dictionary in frames:
		if frame.first > event_id: break
		people = frame.people
	if people.is_empty(): return {}
	var view := physical.duplicate(true)
	for i in people.size(): view.spatial.presences[i] = people[i]
	return view

static func valid_header(world: Dictionary) -> bool:
	var s: Dictionary = world.spell
	if not s.get("frames") is Array or not s.get("through") is int: return false
	if not s.get("legend") is int or s.legend != s.divine.god+int(s.profile not in ["focus","village"]) or not s.legend in world.identities: return false
	var objects: Array = world.spatial.objects
	var extra := objects.size()-3
	if extra<0 or extra>int(s.profile in ["focus","village"]) or objects[2].entity_id+1!=s.divine.god: return false
	if s.legend != world.entity_next-1-world.memories.size()-extra: return false
	if extra and objects[3].entity_id<=s.legend: return false
	for v: Dictionary in world.villagers:
		for b: Dictionary in v.beliefs:
			if b.subject_id != s.legend or not b.last_update_event_id: return false
	for i in world.memories.size():
		var id: int = s.legend+i+1
		if extra and id>=objects[3].entity_id: id+=1
		if world.memories[i].id != id: return false
	if s.profile in ["stories","settlement","drought","focus","village"]:
		if not s.get("gatherings") is Array: return false
		for f: Variant in s.gatherings:
			if not valid_frame(f,world): return false
	var frames: Array = s.frames
	for frame: Variant in frames:
		if not valid_frame(frame,world): return false
	return true

static func valid(world: Dictionary, events: Array) -> bool:
	var s: Dictionary = world.spell
	if s.profile in ["stories","settlement","drought","focus","village"] and not Stories.valid(world,events): return false
	var frames: Array = s.frames
	var villagers := {}
	for v: Dictionary in world.villagers: villagers[v.id] = v
	var next_frame := 0
	var people := []
	var expected := []
	var last := 0
	var actual := []
	for e: Dictionary in events:
		if e.source_system == "human.meaning":
			actual.append(e)
			continue
		if e.source_system==Exchange.SOURCE or e.event_type==Exchange.TYPE:
			if s.profile not in ["stories","settlement","drought","focus","village"]: return false
			var heard := Exchange.perception(Exchange.public_words(e.facts))
			if heard.is_empty(): return false
			expected.append([e.targets[0],e,heard])
			continue
		if e.source_system != "island.spell": continue
		last = e.event_id
		if not e.facts.has("sight"): continue
		if next_frame < frames.size() and frames[next_frame].first == last:
			if people == frames[next_frame].people: return false
			people = frames[next_frame].people
			next_frame += 1
		if people.is_empty(): return false
		var group := Sight.observers(people,e,s.cells,e.tick)
		if group.is_empty(): return false
		for id: int in group.rows: expected.append([id,e,group.rows[id]])
	if next_frame != frames.size() or s.through != last or expected.size()!=world.memories.size(): return false
	var cursor := 0
	var prior := {}
	var anchored := {}
	for i in expected.size():
		if cursor+3 > actual.size(): return false
		var owner: int = expected[i][0]
		var source: Dictionary = expected[i][1]
		var row: Dictionary = expected[i][2]
		var observation: Dictionary = actual[cursor]
		var interpretation: Dictionary = actual[cursor+1]
		var memory: Dictionary = actual[cursor+2]
		if observation.event_type != "human.observation" or observation.actors != [owner]: return false
		if source.source_system==Exchange.SOURCE:
			if observation.event_id!=source.event_id+1 or interpretation.event_id!=source.event_id+2 or memory.event_id!=source.event_id+3: return false
		if observation.facts.source_event_id != source.event_id or not Same.same_data(observation.facts.perception_input,row.input): return false
		if not Same.same_data(observation.facts.perceived_facts,row.seen.perceived_facts): return false
		if interpretation.event_type != "human.interpretation" or interpretation.parent_event_ids != [observation.event_id]: return false
		if memory.event_type != "human.memory_created" or memory.facts.record.id != world.memories[i].id: return false
		if memory.facts.record.interpretation_event_id != interpretation.event_id: return false
		if not Same.same_data(interpretation.facts.trait_inputs,villagers[owner].traits): return false
		var facts: Dictionary = row.seen.perceived_facts
		var known := Readings.familiar(owner,prior.get(owner,[]),Readings.topic(facts))
		if known.is_empty(): return false
		var catalog := Readings.build(facts,row.seen.quality_bps,known.known,s.legend,s.profile in ["focus","village"])
		var saved := []
		for score: Dictionary in interpretation.facts.candidates: saved.append(score.candidate)
		if catalog.is_empty() or not Same.same_data(saved,catalog): return false
		if not prior.has(owner): prior[owner] = []
		prior[owner].append(memory.facts.record)
		var start := cursor
		cursor += 3
		if cursor < actual.size() and actual[cursor].event_type == "human.belief_updated":
			var change: Dictionary = actual[cursor].facts
			if change.interpretation_event_id != interpretation.event_id: return false
			if not anchored.has(owner) and not Same.same_data(change.old_values,Rules.zero_values()): return false
			anchored[owner] = true
			cursor += 1
		for j in range(start,cursor):
			if actual[j].tick != source.tick or actual[j].actors != [owner]: return false
	for v: Dictionary in world.villagers:
		if not v.beliefs.is_empty() and not anchored.has(v.id): return false
	return cursor == actual.size()
