extends RefCounted
const SettlementCheck = preload("res://persistence/snapshots/settlement_validation.gd")
const WitnessCheck = preload("res://persistence/snapshots/witness_validation.gd")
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

static func valid(world: Dictionary, events: Array, legacy := false) -> bool:
	var records := []
	for e: Dictionary in events:
		if e.source_system == Spell.SOURCE: records.append(e)
	if not world.has("spell"): return records.is_empty()
	var s: Variant = world.spell
	if not s is Dictionary or not s.get("divine") is Dictionary: return false
	var god: Variant = s.divine.get("god")
	if not god is int or not god in world.identities or (s.get("profile") not in ["witnesses","stories","settlement","drought","focus","village"] and god != world.entity_next-1): return false
	if (s.get("profile") not in ["drought","focus","village"] and world.tick > Spell.DURATION) or world.spatial.island == null or world.villagers.size() != 40: return false
	for group: Array in [world.villagers,world.households,world.settlements,world.memories,world.spatial.sites,world.spatial.objects]:
		for r: Dictionary in group:
			if god in [r.get("id"),r.get("site_id"),r.get("entity_id")]: return false
	if god == world.spatial.island.island_id: return false
	var profile: Variant = "rain" if legacy else s.get("profile")
	if profile in ["settlement","drought","focus","village"]:
		return WitnessCheck.valid_header(world) and SettlementCheck.valid(world,events) and WitnessCheck.valid(world,events)
	if not profile is String or profile not in ["rain","powers","witnesses","stories"]: return false
	if profile in ["witnesses","stories"] and not WitnessCheck.valid_header(world): return false
	var expected := Spell.initial(god,profile)
	var physical := {}
	if profile in ["powers","witnesses","stories"]:
		physical = origin(world,events)
		if physical.is_empty(): return false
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
			var context := physical
			if profile in ["witnesses","stories"] and request.get("power") in ["move","heal"]:
				context = WitnessCheck.at_event(physical,s.frames,event.event_id)
				if context.is_empty(): return false
			var cmd := Spell.quote(expected,tick,request.get("power"),request.get("target"),context)
			if cmd.has("error") or not Same.same_data(cmd,request): return false
			var work := Spell.new(expected,tick,event.event_id)
			work.apply(cmd,physical)
			if not matches(work,records,index): return false
			index += work.drafts.size()
	if legacy:
		expected.version = 1
		expected.erase("profile")
	if profile in ["powers","witnesses","stories"]:
		if not Same.same_data(physical.spatial,world.spatial): return false
		for i in world.villagers.size():
			var v: Dictionary = world.villagers[i]
			if not Same.same_data(physical.villagers[i].health,v.health) or v.needs.health_bps != v.health.acute_urgency_bps: return false
	if index != records.size(): return false
	if profile in ["witnesses","stories"]:
		if profile=="stories": expected.gatherings = s.get("gatherings")
		for key in ["frames","legend","through"]: expected[key] = s.get(key)
		if not Same.same_data(expected,s): return false
		return WitnessCheck.valid(world,events)
	return Same.same_data(expected,s)

# A new powers island always registers all forty villagers before play. Recover
# starting health from those facts and restore the authored row of stones for
# forward verification. Never add an injury when converting a rain-only save.
static func origin(world: Dictionary, events: Array) -> Dictionary:
	var copy := {"villagers":world.villagers.duplicate(true),"spatial":world.spatial.duplicate(true)}
	if copy.spatial.objects.size()!=3: return {}
	for i in 3:
		var obj: Dictionary = copy.spatial.objects[i]
		var presence := Spell.Targets.find(copy.spatial.presences,obj.entity_id)
		if presence.is_empty(): return {}
		for row in [obj,presence]:
			row.x_cm = (i-1)*900
			row.z_cm = 0
		presence.site_id = 0
	var registered := {}
	var decisions := {}
	for e: Dictionary in events:
		if e.source_system == "human.utility" and e.event_type == "human.decision":
			decisions[e.actors[0]] = e.event_id
		if e.source_system != "human.registration" or e.event_type != "human.villager_registered": continue
		var r: Variant = e.facts.get("record")
		if not r is Dictionary or not r.get("id") is int or not r.get("health") is Dictionary: return {}
		if not r.health.get("condition_bps") is int or not r.health.get("acute_urgency_bps") is int: return {}
		registered[r.id] = r.health
	for v: Dictionary in copy.villagers:
		if not registered.has(v.id): return {}
		v.health = registered[v.id].duplicate(true)
		if decisions.get(v.id,0) != (v.current_intent.decision_event_id if v.current_intent != null else 0): return {}
	return copy
