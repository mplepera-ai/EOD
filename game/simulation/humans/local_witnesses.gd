extends RefCounted
const Sight = preload("res://simulation/humans/local_sight.gd")
const Readings = preload("res://simulation/humans/local_readings.gd")
const Meaning = preload("res://simulation/humans/human_meaning.gd")

static func capture(world: RefCounted) -> Array:
	var frame := []
	for owner: int in world.humans.ordered_villager_ids():
		frame.append(world.spatial.read("presences",owner))
	return frame

## Called once per staged physical batch, after all its IDs are assigned. Never
## stream the batch to the live session, the display or a save before validation.
static func deliver(world: RefCounted, ledger: RefCounted, first: Variant) -> bool:
	var s: Dictionary = world.spell
	if not first is int or first <= 0 or first >= ledger.next_id(): return false
	if first <= s.through: return true # Already sealed, even if later records now exist.
	var end: int = ledger.next_id()
	for event_id in range(first,end):
		if event_id <= s.through: continue
		var e: Dictionary = ledger.event(event_id)
		if e.source_system != "island.spell" or e.tick != world.clock.tick(): return false
		s.through = event_id
		if not e.facts.has("sight"): continue
		var frame := capture(world)
		if s.frames.is_empty() or s.frames[-1].people != frame:
			s.frames.append({"first":event_id,"people":frame})
		var group := Sight.observers(frame,e,s.cells,e.tick)
		if group.is_empty(): return false
		# Phase 0B accepts one catalog per call. A sorted singleton prevents
		# sharing another witness's catalog or exposure across this batch.
		for id: int in group.rows:
			var row: Dictionary = group.rows[id]
			var past := []
			for m: int in world.humans.read("villagers",id).memory_ids:
				past.append(world.humans.read("memories",m))
			var prior := Readings.familiar(id,past,row.seen.perceived_facts.sight)
			if prior.is_empty(): return false
			var catalog := Readings.build(row.seen.perceived_facts,row.seen.quality_bps,prior.known,s.legend,s.profile in ["focus","village"])
			var result := Meaning.process(world,ledger,event_id,[id],[row.input],catalog)
			if not result.ok or result.observers.size() != 1: return false
	return true
