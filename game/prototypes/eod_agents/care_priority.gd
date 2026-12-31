extends RefCounted
## Optional company requires two free people. A confirmed meal or rest is
## protected even if its utility is lower. An unmet need is not a booking.
const Daily = preload("res://simulation/humans/daily_life.gd")

static func due(person: Dictionary) -> String:
	var best := ""
	for key in ["eat","rest"]:
		# A previous identical action can prevent an immediate rebooking.
		# It does not make unresolved hunger or fatigue disappear.
		if not Daily.willing({"needs":person.needs,"current_intent":null},key): continue
		if best.is_empty() or person.needs[Daily.PRESSURE[key]]>person.needs[Daily.PRESSURE[best]]:
			best = key
	return best

static func before_visit(person: Dictionary, booked: String, wants_visit: bool) -> String:
	if booked in ["eat","rest"]: return booked
	var need := due(person)
	if not need.is_empty(): return "await_"+need
	return "socialize" if wants_visit else "idle"

static func pair(a: String, b: String) -> Array:
	if a=="socialize" and b=="socialize": return [a,b]
	return ["idle" if a=="socialize" else a,"idle" if b=="socialize" else b]

# The V2 projection remains an auditable raw ranking. Only this separate
# policy result decides what the preview schedules.
static func schedule(records: Dictionary) -> Dictionary:
	var choices := {}
	var plan := {}
	for id in records:
		var r: Dictionary = records[id]
		var input: Dictionary = r.original.input
		var person := {"needs":input.needs,"current_intent":input.previous_intent}
		choices[id] = before_visit(person,r.original.selected_action,r.proposal.get("selected_action")=="socialize")
	for id in records:
		var r: Dictionary = records[id]
		var other: int = r.partner
		var reply: String = choices[other] if other and records[other].partner==id else "idle"
		plan[id] = pair(choices[id],reply)[0]
	return plan
