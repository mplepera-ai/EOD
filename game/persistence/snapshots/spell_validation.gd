extends RefCounted
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")

## Replay only the bounded physical rules. Check every typed delta and causal edge
## against the exact IDs allocated between registration and human maintenance.
static func matches(work: RefCounted, records: Array, index: int) -> bool:
	for draft: Dictionary in work.drafts:
		if index >= records.size(): return false
		draft.event_id = work.first_id
		work.first_id += 1
		if not Same.same_data(records[index],draft): return false
		index += 1
	return true

static func valid(world: Dictionary, events: Array) -> bool:
	var records := []
	for e: Dictionary in events:
		if e.source_system == Spell.SOURCE: records.append(e)
	if not world.has("spell"): return records.is_empty()
	var s: Variant = world.spell
	if not s is Dictionary or not s.get("divine") is Dictionary: return false
	var god: Variant = s.divine.get("god")
	if not god is int or not god in world.identities or god != world.entity_next-1: return false
	if world.tick > Spell.DURATION or world.spatial.island == null or world.villagers.size() != 40: return false
	for group: Array in [world.villagers,world.households,world.settlements,world.memories,world.spatial.sites,world.spatial.objects]:
		for r: Dictionary in group:
			if god in [r.get("id"),r.get("site_id"),r.get("entity_id")]: return false
	if god == world.spatial.island.island_id: return false
	var expected := Spell.initial(god)
	var index := 0
	for tick in range(world.tick+1):
		if tick > 0:
			var weather := Spell.new(expected,tick,records[index].event_id if index < records.size() else 0)
			weather.weather()
			if not matches(weather,records,index): return false
			index += weather.drafts.size()
		while index < records.size() and records[index].tick == tick:
			var event: Dictionary = records[index]
			var request: Variant = event.facts.get("command")
			if not request is Dictionary: return false
			var cmd := Spell.quote(expected,tick,request.get("power"),request.get("target"))
			if cmd.has("error") or not Same.same_data(cmd,request): return false
			var work := Spell.new(expected,tick,event.event_id)
			work.apply(cmd)
			if not matches(work,records,index): return false
			index += work.drafts.size()
	return index == records.size() and Same.same_data(expected,s)
