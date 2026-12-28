extends RefCounted
## A meeting offers two contexts. Only reciprocal socialize choices can speak.
const Config = preload("res://simulation/humans/human_config.gd")
const Context = preload("res://ai/humans/action_context.gd")
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const Local = preload("res://simulation/humans/local_witnesses.gd")
const Readings = preload("res://simulation/humans/local_readings.gd")
const Meaning = preload("res://simulation/humans/human_meaning.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const SOURCE := "human.conversation"
const TYPE := "human.claim_shared"
const STREAM := "human.story_loss"
const REACH := 600
const COOLDOWN := 24
const PER_TICK := 2
const PER_ORIGIN := 3

static func distance(a: Dictionary, b: Dictionary) -> int:
	for p in [a,b]:
		if not p.get("entity_id") is int or p.entity_id<=0 or not p.get("site_id") is int or p.site_id<=0: return -1
		for key in ["x_cm","z_cm"]:
			if not Spatial.integer(p.get(key),-Spatial.MAX_CM,Spatial.MAX_CM): return -1
	if a.entity_id == b.entity_id or b.site_id != a.site_id: return -1
	if a.state != "stationary" or b.state != "stationary": return -1
	var d := Spatial.distance_squared(a.x_cm,a.z_cm,b.x_cm,b.z_cm)
	return d if d <= REACH*REACH else -1

## History is already ordered and validated. An origin can involve each
## participant only once. Never route using a listener's private beliefs.
static func plan(people: Array, villagers: Array, events: Array, tick: Variant, drought := false) -> Array:
	if not tick is int or tick <= 0 or tick % Config.CADENCE != 0: return []
	var roster := {}
	for v: Dictionary in villagers:
		if v.alive: roster[v.id] = v
	var positions := {}
	for p: Dictionary in people:
		if not p.entity_id is int or not roster.has(p.entity_id): continue
		positions[p.entity_id] = p
	var ids := positions.keys()
	ids.sort()
	var stories := {}
	var used := {}
	var counts := {}
	var ready := {}
	var busy := {}
	var total := 0
	for e: Dictionary in events:
		if e.tick > tick: break
		if e.source_system == SOURCE:
			var origin: int = e.facts.origin
			var speaker: int = e.actors[0]
			ready[speaker] = e.tick+COOLDOWN
			counts[origin] = counts.get(origin,0)+1
			if not used.has(origin): used[origin] = {}
			for id in [speaker,e.targets[0]]:
				used[origin][id] = true
				if e.tick == tick: busy[id] = true
			if e.tick == tick: total += 1
		elif e.source_system=="human.meaning" and e.event_type=="human.memory_created" and e.tick<tick:
			var m: Dictionary = e.facts.record
			if not m.encoded_facts.get("sight") in (Readings.REPORTS if drought else Readings.TELLABLE): continue
			if not roster.has(m.owner_id) or not m.id in roster[m.owner_id].memory_ids: continue
			if not stories.has(m.owner_id): stories[m.owner_id] = []
			stories[m.owner_id].push_front(e)
	var result := []
	# Rotate first refusal by seven places (coprime with forty). Nearest
	# listener wins, then lowest ID. A speaker prefers recent evidence.
	@warning_ignore("integer_division")
	var offset: int = (tick/Config.CADENCE-2)*7
	for i in ids.size():
		if total >= PER_TICK: break
		var a: int = ids[posmod(i+offset,ids.size())]
		if busy.has(a) or ready.get(a,0)>tick: continue
		for anchor: Dictionary in stories.get(a,[]):
			var memory: Dictionary = anchor.facts.record
			var origin: int = memory.source_event_id
			var past: Dictionary = used.get(origin,{})
			if counts.get(origin,0)>=PER_ORIGIN or past.has(a): continue
			var b := 0
			var best := REACH*REACH+1
			for id: int in ids:
				if busy.has(id) or past.has(id): continue
				var d := distance(positions[a],positions[id])
				if d>=0 and d<best:
					b = id
					best = d
			if b==0: continue
			result.append({"speaker":a,"listener":b,"anchor":anchor.event_id,"memory":memory})
			busy[a] = true
			busy[b] = true
			counts[origin] = counts.get(origin,0)+1
			total += 1
			break
	return result

## The expression table receives only encoded sensory evidence and one
## distortion draw. Provenance and decisions stay outside the spoken words.
static func words(encoded: Dictionary, speaker: Variant, draw: Variant) -> Dictionary:
	if not speaker is int or speaker<=0 or not draw is int or draw<0: return {}
	if not Readings.supported(encoded) or not encoded.get("sight") in Readings.REPORTS: return {}
	var f := {"report":encoded.sight,"heard_from":speaker,"tone":"tentative" if draw%2 else "plain"}
	if encoded.has("place"): f.place = encoded.place
	return f

static func perception(f: Dictionary) -> Dictionary:
	if not Readings.supported(f) or not f.has("report"): return {}
	var keys := f.keys()
	keys.sort()
	var input := {"visibility_bps":10000,"distance_quality_bps":10000,
		"attention_bps":8200 if f.tone=="plain" else 3200,"perceivable_fact_keys":keys}
	return {"input":input,"seen":Rules.perceive(f,input)}

static func draft(pair: Dictionary, tick: int, decisions: Dictionary, draw: int, ordinal: int) -> Dictionary:
	var parents := [pair.anchor,decisions[pair.speaker],decisions[pair.listener]]
	parents.sort()
	var facts := words(pair.memory.encoded_facts,pair.speaker,draw)
	facts.merge({"origin":pair.memory.source_event_id,"draw":draw,"ordinal":ordinal,"depth":1})
	return {"event_type":TYPE,"source_system":SOURCE,"tick":tick,"location":{},
		"actors":[pair.speaker],"targets":[pair.listener],"initiating_command":"conversation",
		"parent_event_ids":parents,"facts":facts,"state_deltas":{},"importance":"notable",
		"retention_policy":"full","tags":["human","conversation"]}

static func locate(claim: Dictionary, people: Array) -> void:
	for p: Dictionary in people:
		if p.entity_id==claim.actors[0]:
			claim.location = {"x_cm":p.x_cm,"z_cm":p.z_cm}
			claim.facts.status = "shared"
			return

# An unchanged selection keeps its old decision. It cannot authorize a
# new report. Leave both neighbors available for other offers this window.
static func fresh_pairs(pairs: Array, previous: Dictionary) -> Array:
	var result := []
	for pair: Dictionary in pairs:
		if previous.get(pair.speaker)==pair.listener or previous.get(pair.listener)==pair.speaker: continue
		result.append(pair)
	return result

static func opportunity(world: RefCounted, ledger: RefCounted, maintenance: RefCounted, ids: Array, provider: RefCounted = null, view := {}) -> bool:
	var tick: int = world.clock.tick()
	var people := []
	var villagers: Array
	if view.is_empty():
		people = Local.capture(world)
		villagers = world.humans.snapshot().villagers
	else:
		for id: int in ids: people.append(view.presence[id])
		villagers = view.roster.values()
	var frames: Array = world.spell.gatherings
	if frames.is_empty() or frames[-1].people != people:
		frames.append({"first":tick,"people":people})
	var pairs := plan(people,villagers,ledger.social_records(),tick,world.spell.profile in ["drought","focus","village"])
	if world.spell.profile=="village":
		var previous := {}
		for v: Dictionary in villagers:
			if v.current_intent!=null and v.current_intent.action_key=="socialize":
				previous[v.id]=v.current_intent.target_id
		pairs=fresh_pairs(pairs,previous)
	if provider==null: provider = Context.new()
	for pair: Dictionary in pairs:
		for id in [pair.speaker,pair.listener]:
			var context: Dictionary = provider.context_for(id)
			context.social_partner_id = pair.listener if id==pair.speaker else pair.speaker
			provider.supply(id,context)
	if world.spell.profile=="village": preload("res://simulation/humans/daily_life.gd").offer(world,provider,view)
	if not maintenance.step(world,ledger,ids,provider): return false
	var ordinal := 0
	for pair: Dictionary in pairs:
		var decisions := {}
		for id in [pair.speaker,pair.listener]:
			var intent: Dictionary = world.humans.read("villagers",id).current_intent
			if world.spell.profile in ["settlement","drought","focus","village"] and intent.start_tick!=tick: continue
			if intent.action_key=="socialize" and intent.target_id==provider.context_for(id).social_partner_id:
				decisions[id] = intent.decision_event_id
		if decisions.size()!=2: continue
		var m: Dictionary = world.humans.read("memories",pair.memory.id)
		if m!=pair.memory or m.owner_id!=pair.speaker: return false
		var prior := []
		for id: int in world.humans.read("villagers",pair.listener).memory_ids:
			prior.append(world.humans.read("memories",id))
		var known := Readings.familiar(pair.listener,prior,m.encoded_facts.sight)
		if known.is_empty(): return false
		ordinal += 1
		var claim := draft(pair,tick,decisions,world.rng.draw(STREAM),ordinal)
		if world.spell.profile in ["settlement","drought","focus","village"]: locate(claim,people)
		var source: int = ledger.record_event(claim)
		if source==0: return false
		var row := perception(public_words(claim.facts))
		var catalog := Readings.build(row.seen.perceived_facts,row.seen.quality_bps,known.known,world.spell.legend,world.spell.profile in ["focus","village"])
		var result := Meaning.process(world,ledger,source,[pair.listener],[row.input],catalog)
		if not result.ok or result.observers.size()!=1: return false
	return true

static func public_words(facts: Dictionary) -> Dictionary:
	var result := {}
	for key in ["heard_from","report","tone","place"]:
		if facts.has(key): result[key] = facts[key]
	return result
