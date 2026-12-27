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
		elif world.get("spell",{}).get("profile") in ["stories","settlement","drought","focus"]:
			card.evidence = story_evidence(snapshot,villager.id)
		if world.get("spell",{}).get("profile") in ["settlement","drought","focus"]:
			card.activity = activity(snapshot,villager)
		if world.get("spell",{}).get("profile")=="focus": card.judgment=judgment(snapshot,villager)
		card.label = "Villager " + str(entity_id)
		card.household_id = villager.household_id
		card.settlement_id = villager.settlement_id
		card.alive = villager.alive
		card.action = "No current intent" if villager.current_intent == null else str(villager.current_intent.action_key).left(64)
		if world.get("spell",{}).get("profile") in ["drought","focus"]: card.action=card.action.replace("_"," ")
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
			if card.object_type=="sacred_focus" and world.get("spell",{}).get("profile")=="focus":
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
				var event: Dictionary = snapshot.ledger.events[job.anchor-1]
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
	var events: Array = snapshot.ledger.events
	var cause: int = snapshot.world.spell.sacred.cause
	var unknown := "The story of these stones is incomplete."
	if cause<=0 or cause>events.size(): return unknown
	var built: Dictionary = events[cause-1]
	if built.event_type!="human.focus_built" or built.targets!=[id]: return unknown
	var claim_id: int = built.facts.claim
	if claim_id<=0 or claim_id>=cause: return unknown
	var claim: Dictionary = events[claim_id-1]
	if claim.event_type!="human.claim_shared" or claim.facts.origin!=built.facts.origin: return unknown
	var topic: String = {"shower":"rain","shoots":"new shoots","steadier":"a recovery"}.get(claim.facts.report,"a change")
	if claim.facts.has("place"): topic+=" at "+claim.facts.place
	var line := "%d saw %s and told %d.\n" % [claim.actors[0],topic,claim.targets[0]]
	for row: Dictionary in built.facts.people:
		if row.update<=0 or row.update>=cause or row.decision<=0 or row.decision>=cause: return unknown
		var update: Dictionary = events[row.update-1]
		var choice: Dictionary = events[row.decision-1]
		if update.actors!=[row.id] or choice.actors!=[row.id] or row.update not in choice.parent_event_ids: return unknown
		if choice.facts.selected_action!="construct_sacred_focus": return unknown
		line+="%d · %s · %s\n" % [row.id,"heard" if row.id==claim.targets[0] else "saw",
			"devotion" if update.facts.signed_deltas.devotion_bps else "reverence"]
	return line+"Each chose to bring a stone.\nThey built this cairn together at %d s." % built.tick

static func judgment(snapshot: Dictionary, v: Dictionary) -> String:
	var summary := "No belief recorded"
	for b: Dictionary in v.beliefs:
		if b.subject_id==snapshot.world.spell.divine.god:
			summary="Recognition %d  ·  Devotion %d\nTrust %d  ·  Reverence %d\nFear %d  ·  Dependence %d  (bps)" % [
				b.recognition_bps,b.devotion_bps,b.trust_bps,b.reverence_bps,b.fear_bps,b.dependence_bps]
	var meanings := {"possible_keeper":"Perhaps the valley keeper.","unsure":"I’m unsure.","passing_cloud":"A passing cloud.",
		"good_soil":"Good soil.","second_wind":"A second wind.","sun_glint":"A glint of sun.","loose_stone":"A loose stone."}
	for i in range(snapshot.world.memories.size()-1,-1,-1):
		var m: Dictionary = snapshot.world.memories[i]
		if m.owner_id!=v.id: continue
		var e: Dictionary = snapshot.ledger.events[m.interpretation_event_id-1]
		if meanings.has(e.facts.selected_key):
			var f: Dictionary = m.encoded_facts
			var cue: String = f.get("report",f.get("sight",""))
			var labels := {"shower":"rain","shoots":"new shoots","steadier":"a recovery","glow":"a light","displacement":"a stone move"}
			var source := "Heard of" if f.has("report") else "Saw"
			return "%s %s · %s\n%s" % [source,labels.get(cue,cue),meanings[e.facts.selected_key],summary]
	return summary
