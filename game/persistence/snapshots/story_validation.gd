extends RefCounted
const Exchange = preload("res://simulation/humans/story_exchange.gd")
const Random = preload("res://core/rng/named_rng.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const Config = preload("res://simulation/humans/human_config.gd")

## Rebuild each window from its own positions, previous verified events
## and actual intents. Never seek through an unchecked provenance pointer.
static func valid(world: Dictionary, events: Array) -> bool:
	var frames: Array = world.spell.gatherings
	var next := 0
	var people := []
	var history := []
	var choices := {}
	var cursor := 0
	var random := Random.new(world.seed)
	for e: Dictionary in events:
		# At 0 a neighbor may already have chosen the same partner as a
		# later report offer. Carry that real decision into the first window.
		# The same-tick test below still bars it from authorizing a claim.
		if world.spell.profile=="village" and e.tick==0 and e.source_system=="human.utility":
			choices[e.actors[0]]=e
		if e.source_system==Exchange.SOURCE or e.event_type==Exchange.TYPE:
			if e.source_system!=Exchange.SOURCE or e.event_type!=Exchange.TYPE: return false
			if e.tick<=0 or e.tick%Config.CADENCE!=0: return false
	for tick in range(Config.CADENCE,world.tick+1,Config.CADENCE):
		if next<frames.size() and frames[next].first==tick:
			if frames[next].people==people: return false
			people = frames[next].people
			next += 1
		if people.is_empty(): return false
		while cursor<events.size() and events[cursor].tick<tick:
			history.append(events[cursor])
			cursor += 1
		var pairs := Exchange.plan(people,world.villagers,history,tick,world.spell.profile in ["drought","focus","village"])
		if world.spell.profile=="village":
			var previous := {}
			for id in choices:
				var f: Dictionary=choices[id].facts
				if f.selected_action=="socialize": previous[id]=f.selected_target
			pairs=Exchange.fresh_pairs(pairs,previous)
		var partners := {}
		for pair: Dictionary in pairs:
			partners[pair.speaker] = pair.listener
			partners[pair.listener] = pair.speaker
		var company := {}
		var claims := []
		var weather := false
		for j in range(cursor,events.size()):
			var event: Dictionary = events[j]
			if event.tick!=tick: break
			if event.source_system=="island.spell": weather = true
			if event.source_system=="human.utility":
				if weather or not claims.is_empty(): return false
				var owner: int = event.actors[0]
				var partner: int=event.facts.input.context.social_partner_id
				if partner!=partners.get(owner,0):
					# Settlement replay already proves the exact opportunity. Verify
					# ordinary company is reciprocal and disjoint from every story.
					if world.spell.profile!="village" or not partner or partners.has(owner) or partners.has(partner): return false
					if event.facts.selected_action!="socialize": return false
					company[owner]=partner
				choices[owner] = event
			if event.source_system==Exchange.SOURCE:
				if weather: return false
				claims.append(event)
		for id in company:
			if company.get(company[id])!=id: return false
		var index := 0
		for pair: Dictionary in pairs:
			var decisions := {}
			for id in [pair.speaker,pair.listener]:
				if not choices.has(id): return false
				var decision: Dictionary = choices[id]
				if world.spell.profile in ["settlement","drought","focus","village"] and decision.tick!=tick: continue
				if decision.facts.selected_action=="socialize" and decision.facts.selected_target==partners[id]:
					decisions[id] = decision.event_id
			if decisions.size()!=2: continue
			if index>=claims.size(): return false
			var expected := Exchange.draft(pair,tick,decisions,random.draw(Exchange.STREAM),index+1)
			if world.spell.profile in ["settlement","drought","focus","village"]: Exchange.locate(expected,people)
			expected.event_id = claims[index].event_id
			if not Same.same_data(expected,claims[index]): return false
			index += 1
		if index!=claims.size(): return false
	return next==frames.size() and Same.same_data(random.snapshot().get(Exchange.STREAM),world.rng_streams.get(Exchange.STREAM))
