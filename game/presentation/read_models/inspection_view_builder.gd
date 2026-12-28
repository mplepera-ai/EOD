extends RefCounted
const View = preload("res://presentation/read_models/inspection_view_state.gd")
## Explicit, bounded public physical cues; never infer motives or copy private arrays.
static func build(snapshot: Dictionary, entity_id: int) -> RefCounted:
	var world: Dictionary = snapshot.world
	var presence: Dictionary = {}
	for item: Dictionary in world.spatial.presences:
		if item.entity_id == entity_id: presence = item
	if presence.is_empty(): return View.new()
	var card: Dictionary = {"entity_id": entity_id, "selected": true, "site_id": presence.site_id, "state": str(presence.state).left(64)}
	for villager: Dictionary in world.villagers:
		if villager.id != entity_id: continue
		card.kind = "villager"
		if world.get("spell",{}).get("profile") == "witnesses":
			card.evidence = direct_evidence(snapshot,villager)
		elif world.get("spell",{}).get("profile") in ["stories","settlement","drought","focus","village"]:
			card.evidence = story_evidence(snapshot,villager.id)
		if world.get("spell",{}).get("profile") in ["settlement","drought","focus","village"]:
			card.activity = activity(snapshot,villager)
		if world.get("spell",{}).get("profile") in ["focus","village"]: card.judgment=judgment(snapshot,villager)
		card.label = "Villager " + str(entity_id)
		card.household_id = villager.household_id
		card.settlement_id = villager.settlement_id
		card.alive = villager.alive
		card.action = "No current intent" if villager.current_intent == null else str(villager.current_intent.action_key).left(64)
		if world.get("spell",{}).get("profile") in ["drought","focus","village"]: card.action=card.action.replace("_"," ")
		card.health = "Good" if villager.health.condition_bps >= 7500 else ("Reduced" if villager.health.condition_bps >= 3500 else "Poor")
		card.cues = []
		for key: String in ["hunger", "energy", "safety", "social"]:
			var value: int = villager.needs[key + "_bps"]
			card.cues.append({"label": key.capitalize() + " need", "cue": "Low" if value < 3500 else ("Raised" if value < 7500 else "Urgent")})
		card.cues.append({"label": "Health urgency", "cue": "Low" if villager.health.acute_urgency_bps < 3500 else ("Raised" if villager.health.acute_urgency_bps < 7500 else "Urgent")})
		return View.new(card)
	for item: Dictionary in world.spatial.objects:
		if item.entity_id == entity_id:
			card.kind = "world_object"
			card.object_type = str(item.object_type).left(64)
			card.label = card.object_type.capitalize() + " " + str(entity_id)
			if card.object_type=="sacred_focus" and world.get("spell",{}).get("profile") in ["focus","village"]:
				card.label="The stone clearing"
				card.activity="A shared sacred focus"
				card.history=focus_history(snapshot,entity_id)
			return View.new(card)
	return View.new()

# Project only this person's encoded observation and its selected reading.
# Ambient crop changes must never turn into a memory of the original cast.
static func direct_evidence(snapshot: Dictionary, person: Dictionary) -> Dictionary:
	var remembered := {"title":"No direct memory","line":"Nothing unusual caught my eye."}
	var best: Dictionary = {}
	var ambient := ["wilting","lost","upright"]
	for m: Dictionary in snapshot.world.memories:
		if m.owner_id != person.id: continue
		var cue: String = m.encoded_facts.sight
		if cue in ambient and not best.is_empty() and best.encoded_facts.sight not in ambient: continue
		best = m
	if best.is_empty(): return remembered
	var facts: Dictionary = best.encoded_facts
	var labels := {"shower":"Shower","shoots":"Sprouting crops","steadier":"Someone looked stronger",
		"glow":"A brief light","displacement":"A stone moved","wilting":"Wilting crops",
		"lost":"Withered crops","upright":"Recovered crops"}
	var readings := {"unsure":"I couldn’t tell what caused it.","passing_cloud":"Just a passing cloud, I think.",
		"good_soil":"The soil must be good.","second_wind":"They caught their breath.",
		"loose_stone":"It must have rolled loose.","sun_glint":"Sunlight catching something.",
		"dry_weather":"The ground is drying out.","normal_recovery":"The stalks are standing tall again.",
		"possible_keeper":"Could it be the valley keeper?"}
	for e: Dictionary in snapshot.ledger.events:
		if e.event_id != best.interpretation_event_id or e.actors != [person.id]: continue
		var title: String = labels[facts.sight]
		if facts.has("place"): title += " · "+facts.place
		return {"title":title,"line":readings[e.facts.selected_key]}
	return remembered

## Only words actually exchanged and personal sensory memories go on the
## card. A claim never grants access to either person's private reading.
static func story_evidence(snapshot: Dictionary, id: int) -> Dictionary:
	var direct := {}
	var report := {}
	var labels := {"shower":"Rain","shoots":"New shoots","steadier":"Someone recovering",
		"displacement":"A moving stone","glow":"A brief light","wilting":"Wilting crops",
		"upright":"Recovered crops","lost":"Withered crops"}
	var ambient := ["wilting","lost","upright"]
	for m: Dictionary in snapshot.world.memories:
		if m.owner_id!=id: continue
		var facts: Dictionary = m.encoded_facts
		if facts.has("heard_from"):
			report = facts
		elif direct.is_empty() or facts.sight not in ambient or direct.encoded_facts.sight in ambient:
			direct = m
	var saw := ""
	var told := ""
	if not direct.is_empty():
		var f: Dictionary = direct.encoded_facts
		saw = "Saw · "+labels[f.sight]
		if f.has("place"): saw += " at "+f.place
		for e: Dictionary in snapshot.ledger.events:
			if e.event_type=="human.claim_shared" and e.actors==[id] and e.facts.origin==direct.source_event_id:
				told = "Told Villager "+str(e.targets[0])
	if not report.is_empty():
		var source := "Heard from "+str(report.heard_from)
		var words: String = labels[report.report]
		if report.has("place"): words += " at "+report.place
		if report.tone=="tentative": words += "?"
		if saw.is_empty(): return {"title":source,"line":words}
		return {"title":saw,"line":source+" · "+words}
	if not saw.is_empty(): return {"title":saw,"line":told if told else "I saw it myself."}
	return {"title":"No story yet","line":"I haven’t seen or heard anything."}

static func activity(snapshot: Dictionary, v: Dictionary) -> String:
	var s: Dictionary=snapshot.world.spell
	if s.get("profile")=="village":
		for job: Dictionary in s.jobs:
			if job.actor==v.id: return daily_activity(job)
		for trip: Dictionary in s.response.trips:
			if trip.actor!=v.id: continue
			if trip.phase=="cancelled": return "Going home · no dry beds" if trip.reason=="No dry beds" else "Job ended · heading home"
			if trip.phase=="completed" and snapshot.world.tick==trip.effect: return "Watered a row" if trip.action=="fetch_water" else "Tending moist crops"
			if trip.phase=="completed": return "Homeward · "+("watered" if trip.action=="fetch_water" else "tended")+" crops"
			if trip.phase=="reserved" and snapshot.world.tick==trip.start: return "Dry crops · pond trip next" if trip.action=="fetch_water" else "Moist crops · tend next"
			if trip.phase=="pickup" and snapshot.world.tick==trip.effect-1: return "Pouring water on crops"
		if s.daily.denied.has(str(v.id)):
			return "Missed a table place" if s.daily.denied[str(v.id)]=="eat" else "Missed a rest mat"
		if v.current_intent!=null:
			if v.current_intent.action_key=="idle": return "At home · free time"
			if v.current_intent.action_key=="socialize":
				for e: Dictionary in snapshot.ledger.events:
					if e.event_type=="human.claim_shared" and v.current_intent.decision_event_id in e.parent_event_ids:
						if snapshot.world.tick==e.tick:
							return ("Telling " if e.actors==[v.id] else "Listening to ")+str(v.current_intent.target_id)
						return "Spoke earlier with "+str(v.current_intent.target_id)
				return "At home · no reply"
	var pending: Dictionary = snapshot.world.spell.get("sacred",{}).get("pending",{})
	for row: Dictionary in pending.get("people",[]):
		if row.id!=v.id: continue
		if pending.phase=="returning": return "Returning from the clearing"
		if pending.phase=="arrived":
			return {"construct_sacred_focus":"Arranging the stones","attend_focus":"Beside the stones","pray":"Praying at the stones"}[pending.action]
		return {"construct_sacred_focus":"Gathering stones","attend_focus":"Visiting the stones","pray":"Going to pray"}[pending.action]
	for j: Dictionary in snapshot.world.spell.get("response",{}).get("trips",[]):
		if j.actor!=v.id: continue
		var field: String = ["West Ridge","Mill Field","East Meadow"][j.plot]
		match j.phase:
			"reserved": return "Fetching pond water" if j.action=="fetch_water" else "Going to tend "+field
			"pickup": return "Carrying water to "+field
			"completed": return ("Watered " if j.action=="fetch_water" else "Tended ")+field
			"cancelled","blocked": return j.phase.capitalize()+" · "+j.reason
	for job: Dictionary in snapshot.world.spell.jobs:
		if job.actor!=v.id: continue
		var place := "the table" if job.action=="eat" else "the rest mat"
		match job.phase:
			"reserved": return "Planning to "+job.action+" · place reserved"
			"departed": return "Walking to "+place
			"arrived": return "Eating at the table" if job.action=="eat" else "Resting on the mat"
			"blocked","cancelled": return job.phase.capitalize()+" · "+job.reason
			"completed":
				var event: Dictionary = _lookup(snapshot.ledger,job.anchor)
				var change: Dictionary = event.state_deltas.values()[0]
				var label := "Hunger" if job.action=="eat" else "Fatigue"
				var result := "%s  %d%% → %d%%" % [label,change.before/100,change.after/100]
				return ("Done" if job.effect==snapshot.world.tick else "Returning")+" · "+result
	if v.current_intent==null: return "At home"
	match v.current_intent.action_key:
		"socialize":
			for event: Dictionary in snapshot.ledger.events:
				if event.event_type=="human.claim_shared" and v.current_intent.decision_event_id in event.parent_event_ids:
					return "Spoke with Villager "+str(v.current_intent.target_id)
			return "Waiting for a conversation"
		"idle": return "At home · idle"
	return "Pending · "+v.current_intent.action_key

static func focus_history(snapshot: Dictionary, id: int) -> String:
	var events: Dictionary = snapshot.ledger
	var cause: int = snapshot.world.spell.sacred.cause
	var unknown := "The story of these stones is incomplete."
	if cause<=0 or cause>=events.event_next: return unknown
	var built: Dictionary = _lookup(events,cause)
	if built.get("event_type")!="human.focus_built" or built.targets!=[id]: return unknown
	var claim_id: int = built.facts.claim
	if claim_id<=0 or claim_id>=cause: return unknown
	var claim: Dictionary = _lookup(events,claim_id)
	if claim.get("event_type")!="human.claim_shared" or claim.facts.origin!=built.facts.origin: return unknown
	var topic: String = {"shower":"rain","shoots":"new shoots","steadier":"a recovery"}.get(claim.facts.report,"a change")
	if claim.facts.has("place"): topic+=" at "+claim.facts.place
	var line := "%d saw %s and told %d.\n" % [claim.actors[0],topic,claim.targets[0]]
	for row: Dictionary in built.facts.people:
		if row.update<=0 or row.update>=cause or row.decision<=0 or row.decision>=cause: return unknown
		var update: Dictionary = _lookup(events,row.update)
		var choice: Dictionary = _lookup(events,row.decision)
		if update.get("actors")!=[row.id] or choice.get("actors")!=[row.id] or row.update not in choice.parent_event_ids: return unknown
		if choice.facts.selected_action!="construct_sacred_focus": return unknown
		line+="%d · %s · %s\n" % [row.id,"heard" if row.id==claim.targets[0] else "saw",
			"devotion" if update.facts.signed_deltas.devotion_bps else "reverence"]
	return line+"Each chose to bring a stone.\nThey built this cairn together at %d s." % built.tick

const MEANINGS := {"possible_keeper":"Perhaps the valley keeper.","unsure":"I’m unsure.","passing_cloud":"A passing cloud.",
	"good_soil":"Good soil.","second_wind":"A second wind.","sun_glint":"A glint of sun.","loose_stone":"A loose stone."}
const TOPICS := {"shower":"rain","shoots":"new shoots","steadier":"a recovery","glow":"a light","displacement":"a stone move"}

static func _lookup(ledger: Dictionary, id: int) -> Dictionary:
	if ledger.has("by_id"): return ledger.by_id.get(id,{})
	return ledger.events[id-1] if id>0 and id<=ledger.events.size() else {}

static func _event(events: Dictionary, id: Variant, kind: String, owner: int) -> Dictionary:
	if not id is int or id<1 or id>=events.event_next: return {}
	var e: Dictionary = _lookup(events,id)
	if e.get("event_id")!=id or e.get("event_type")!=kind or e.get("actors")!=[owner]: return {}
	return e

# Follow the observer's own links. An origin is used only to pair accounts,
# never to supply missing words or another person's interpretation.
static func _account(events: Dictionary, m: Dictionary) -> Dictionary:
	var seen := _event(events,m.observation_event_id,"human.observation",m.owner_id)
	var reading := _event(events,m.interpretation_event_id,"human.interpretation",m.owner_id)
	if not seen or not reading or reading.parent_event_ids!=[seen.event_id]: return {}
	var f: Dictionary = m.encoded_facts
	if seen.parent_event_ids!=[m.source_event_id] or seen.facts.perceived_facts!=f: return {}
	var meaning: String = MEANINGS.get(reading.facts.selected_key,"")
	var topic: String = TOPICS.get(f.get("report",f.get("sight","")),"")
	if not topic or not meaning: return {}
	var origin: int = m.source_event_id
	var heard := f.has("heard_from")
	var line := "Saw "+topic
	if heard:
		var claim := _event(events,origin,"human.claim_shared",f.heard_from)
		if not claim or claim.targets!=[m.owner_id] or claim.facts.report!=f.report or claim.facts.tone!=f.tone: return {}
		origin=claim.facts.origin
		line="Heard from %d · %s%s" % [f.heard_from,topic,"?" if f.tone=="tentative" else ""]
	if origin<1 or origin>=seen.event_id or _lookup(events,origin).get("event_id")!=origin: return {}
	if _lookup(events,origin).get("event_type")!="island."+{"shower":"rain","shoots":"growth","steadier":"heal",
			"glow":"sign","displacement":"move"}[f.get("report",f.get("sight",""))]: return {}
	return {"origin":origin,"heard":heard,"line":line+" · "+meaning}

static func judgment(snapshot: Dictionary, v: Dictionary) -> String:
	var events: Dictionary = snapshot.ledger
	var subject: int = snapshot.world.spell.divine.god
	var personal := []
	for m: Dictionary in snapshot.world.memories:
		if m.owner_id==v.id and m.id in v.memory_ids: personal.append(m)
	for b: Dictionary in v.beliefs:
		if b.subject_id!=subject: continue
		var summary := "Recognition %d  ·  Devotion %d\nTrust %d  ·  Reverence %d\nFear %d  ·  Dependence %d  (bps)" % [
			b.recognition_bps,b.devotion_bps,b.trust_bps,b.reverence_bps,b.fear_bps,b.dependence_bps]
		var missing := "Belief evidence incomplete.\n"+summary
		var update := _event(events,b.last_update_event_id,"human.belief_updated",v.id)
		if not update or update.targets!=[subject] or update.facts.subject_id!=subject: return missing
		var made := _event(events,update.facts.memory_created_event_id,"human.memory_created",v.id)
		var reading: int = update.facts.interpretation_event_id
		if not made or update.parent_event_ids!=[reading,made.event_id]: return missing
		var record: Dictionary = made.facts.record
		if record not in personal or record.interpretation_event_id!=reading or made.targets!=[record.id]: return missing
		var basis := _account(events,record)
		if not basis: return missing
		var line: String = "Basis · "+basis.line
		for m: Dictionary in personal:
			if m.encoded_facts.has("heard_from")==basis.heard: continue
			var other := _account(events,m)
			if other and other.origin==basis.origin:
				line+="\n"+("Later · " if m.created_tick>record.created_tick else "Also · ")+other.line
				break
		return line+"\n"+summary
	for i in range(personal.size()-1,-1,-1):
		var account := _account(events,personal[i])
		if account: return account.line+"\nNo belief recorded"
	return "No belief recorded"

static func daily_activity(j: Dictionary) -> String:
	if j.phase=="home": return "Back home · free time"
	if j.phase=="cancelled": return "Stopped · task interrupted"
	if j.action=="socialize":
		var who:=str(j.target)
		match j.phase:
			"reserved": return "Invited to chat with "+who
			"departed": return "Joining neighbor "+who
			"arrived": return "Chatting with "+who
			_: return "Heading home from "+who
	var why: String={"set_table":"Table full","eat":"Hungry","rest":"Tired"}[j.action]
	var place: String={"set_table":"set a place","eat":"meal table","rest":"rest mat"}[j.action]
	match j.phase:
		"reserved": return why+" · "+place+" next"
		"departed": return why+" · off to "+place
		"arrived": return {"set_table":"Setting an extra place","eat":"Eating · hunger","rest":"Resting · fatigue"}[j.action]
	return {"set_table":"Place set · heading home","eat":"Fed · heading home","rest":"Rested · heading home"}[j.action]
