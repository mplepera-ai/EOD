extends RefCounted
const Routine = preload("res://simulation/humans/settlement_routine.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const World = preload("res://domain/world/world_state.gd")
const Ledger = preload("res://events/event_ledger.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const Human = preload("res://domain/humans/human_schema.gd")
const Spatial = preload("res://domain/spatial/spatial_schema.gd")

## Recover the bounded island at registration. No trip, need, decision, frame
## or final position from the candidate is trusted as a starting condition.
static func origin(saved: Dictionary, events: Array, ledger: RefCounted) -> Dictionary:
	var data := saved.duplicate(true)
	var spatial: Dictionary = data.spatial
	var drought: bool = saved.spell.profile in ["drought","focus","village"]
	if drought and saved.tick > 24*(events.size()+1): return {}
	var focus: bool = saved.spell.profile in ["focus","village"]
	var extra: int = spatial.objects.size()-3
	if spatial.sites.size()!=(18 if focus else 17 if drought else 12) or spatial.presences.size()!=43+extra or events.size()<45: return {}
	var layout := Routine.sites()
	if drought: layout.append_array(Routine.Response.sites())
	if focus: layout.append(Routine.Focus.site())
	if extra:
		spatial.objects.pop_back()
		spatial.presences.pop_back()
	for i in spatial.sites.size():
		var site: Dictionary = spatial.sites[i]
		if i<4:
			var center: Vector2i = Routine.COMMONS[i]
			if site.site_type!="commons" or site.center_x_cm!=center.x or site.center_z_cm!=center.y or site.radius_cm!=1800: return {}
		else:
			var expected: Dictionary = layout[i-4]
			expected.site_id = site.site_id
			if not Same.same_data(site,expected): return {}
	var registered := {}
	for i in 45:
		var event: Dictionary = events[i].duplicate(true)
		if event.source_system!="human.registration" or event.tick!=0: return {}
		if event.event_type=="human.villager_registered":
			var v: Variant = event.facts.get("record")
			if not Human.exact(v,Human.VILLAGER) or not v.id is int or event.actors!=[v.id]: return {}
			registered[v.id] = v.duplicate(true)
		event.erase("event_id")
		if ledger.record_event(event)!=i+1: return {}
	if registered.size()!=40: return {}
	for i in 40:
		var id: int = data.villagers[i].id
		if not registered.has(id) or registered[id].name_seed!=i: return {}
		data.villagers[i] = registered[id]
		@warning_ignore("integer_division")
		var home: Dictionary = spatial.sites[i/10]
		spatial.presences[i] = {"entity_id":id,"site_id":home.site_id,"state":"stationary",
			"x_cm":home.center_x_cm+(i%5-2)*500,"z_cm":home.center_z_cm+(-650 if i%10<5 else 650)}
	for i in 3:
		var o: Dictionary = spatial.objects[i]
		o.x_cm = (i-1)*900
		o.z_cm = 0
		spatial.presences[40+i] = {"entity_id":o.entity_id,"site_id":0,"state":o.state,"x_cm":o.x_cm,"z_cm":0}
	data.tick = 0
	data.memories = []
	data.entity_next = saved.spell.legend+1
	data.identities = data.identities.slice(0,data.identities.size()-saved.memories.size()-extra)
	data.spell = Spell.initial(saved.spell.divine.god,saved.spell.profile)
	data.spell.legend = saved.spell.legend
	for stream in data.rng_streams.keys():
		if stream.begins_with("human."): data.rng_streams.erase(stream)
	if not Spatial.validate(spatial,data) or not Human.validate(data,ledger.snapshot()): return {}
	return data

static func valid(saved: Dictionary, events: Array) -> bool:
	var ledger := Ledger.new()
	var start := origin(saved,events,ledger)
	if start.is_empty(): return false
	var world := World.new()
	world.restore_validated(start)
	if not Routine.open(world,ledger): return false
	var maintenance := Routine.Maintenance.new()
	var ids: Array = world.humans.ordered_villager_ids()
	var commands := []
	for e: Dictionary in events:
		if e.source_system==Spell.SOURCE and e.facts.has("command"): commands.append(e)
	# PR #9 and earlier recorded untagged moves. Replay that prefix
	# exactly, then disallow any downgrade after the first v2 move.
	var protected_moves: bool = saved.spell.profile=="village"
	var index := 0
	for tick in range(saved.tick+1):
		if tick and not Routine.advance(world,ledger,maintenance,ids): return false
		while index<commands.size() and commands[index].tick==tick:
			var cmd: Variant = commands[index].facts.command
			if not cmd is Dictionary or commands[index].event_id!=ledger.next_id(): return false
			var legacy := false
			if cmd.get("power")=="move":
				legacy=not cmd.has("placement_version")
				if legacy and protected_moves: return false
				if not legacy: protected_moves=true
			var quote := Spell.quote(world.spell,tick,cmd.get("power"),cmd.get("target"),world.snapshot(),legacy)
			if quote.has("error") or not Same.same_data(quote,cmd) or not Routine.cast(world,ledger,quote): return false
			index+=1
	return index==commands.size() and Same.same_data(ledger.snapshot().events,events) and Same.same_data(world.snapshot(),saved)
