extends "res://prototypes/eod_build/building_run.gd"
## The proposal is a local input, never a power or an executable R system.
## Authorize each request here, then use the same atomic B4 operations.
const Council = preload("res://prototypes/eod_build/temple_fixture.gd")
const Site = Council.Site
const HALL = Council.HALL
const HOUSE = Council.HOUSE

func actor(kind: String, _site: int) -> int:
	if kind in ["review", "meals", "propose", "reserve", "pause"]: return 0
	return Council.VOLUNTEER

func request(kind: String, site := HALL) -> Dictionary:
	return {"revision": _s.tick, "kind": kind, "site": site, "worker": actor(kind, site)}

static func holds(s: Dictionary, site: int) -> Array:
	var reasons := []
	if s.food_short: reasons.append("food")
	if site == HALL:
		var support := Council.support(s.record)
		if support.reason: reasons.append(support.reason)
		if s.needs.shelter > 0 and (not s.projects.has(HOUSE) or not Tasks.capacity(s.projects[HOUSE])):
			reasons.append("shelter")
	if s.hold and s.hold not in reasons: reasons.append(s.hold)
	var plan: Dictionary = s.plans[site]
	var p: Dictionary = s.projects.get(site, {})
	if Land.survey(s.land, plan, site if p.get("index", -1) >= 0 else 0) != "":
		reasons.append("access")
	var needed: int = plan.stages.back().installed if p.is_empty() else Tasks.remaining(p)
	var available: int = s.yard.size()
	if s.job.get("site") == site: available += s.cargo.size()
	else: available -= s.job.get("held", []).size()
	if available < needed: reasons.append("timber")
	if 8 - s.labor < plan.stages.back().labor - p.get("labor", 0): reasons.append("labor")
	return reasons

func view() -> Dictionary:
	var s := super.view()
	s.support = Council.support(s.record)
	s.holds = holds(s, HALL)
	if s.cards.has(HALL) and not s.holds.is_empty(): s.cards[HALL].reason = s.holds.front()
	return s

static func interruption(s: Dictionary) -> String:
	if s.interrupted or s.job.get("site") != HALL: return ""
	if s.example == "interrupted" and s.cargo.size() == 2 and s.pos != Site.RACK:
		return "route_closed"
	if s.example == "withdrawn" and s.labor == 1: return "insufficient_support"
	if s.example == "inspection" and s.labor == 7: return "inspector_declined"
	return ""

func _apply(s: Dictionary, cmd: Dictionary, facts: Dictionary) -> String:
	var site: int = cmd.site
	var p: Dictionary = s.projects.get(site, {})
	var vote := Council.support(s.record)
	facts.cairn = s.record.anchor.object
	facts.plan_revision = s.record.quote.revision
	if cmd.kind == "review":
		if s.reviewed or site != HALL: return "wrong_review"
		s.reviewed = true
		facts.public_record = s.record.duplicate(true)
		facts.support = vote
		facts.opening_inventory = s.yard.duplicate()
		facts.holds = holds(s, site)
		facts.cause = "public_request" if not vote.reason else vote.reason
		return ""
	if not s.reviewed: return "review_required"
	if cmd.kind == "propose":
		if site == HALL and vote.reason: return vote.reason
		var result := super._apply(s, cmd, facts)
		if result.is_empty():
			facts.holds = holds(s, site)
			if site == HALL:
				facts.cause = "public_request"
				facts.support = vote
				facts.review = 1
		return result
	if p.is_empty(): return "no_proposal"
	if cmd.kind == "meals":
		# Separate public fixture observation. A single person eating is not this signal.
		if site != HALL or not s.food_short: return "no_food_report"
		s.food_short = false
		facts.cause = "food_secured"
		facts.holds = holds(s, site)
		return ""
	if s.job and s.job.site != site: return "wrong_job"
	var stop := interruption(s)
	if stop:
		if cmd.kind != "pause": return stop
		s.interrupted = true
		s.hold = stop
		if stop == "insufficient_support":
			s.record.voices.append([91111, 864, 10, "withdraw"])
			s.record.as_of = 864
			facts.statement = s.record.voices.back().duplicate()
			facts.support = Council.support(s.record)
		facts.cause = stop
		facts.released = s.job.held.duplicate()
		facts.custody = s.cargo.duplicate()
		s.job.held.clear()
		s.shift = 0
		if s.cargo.is_empty():
			s.job = {}
		else:
			# In transit, retain only the carrier and the load. No collection rights.
			s.job.kind = "stranded"
			s.paused = true
		return ""
	if cmd.kind == "resume":
		if not s.paused or s.hold != "route_closed" or s.job.get("kind") != "stranded": return "no_route_hold"
		# Explicit new route report and renewed consent in this fixture.
		s.hold = ""
		if not holds(s, site).is_empty(): return "still_deferred"
		s.job.kind = "build"
		s.job.held = s.yard.slice(0, Tasks.remaining(p) - s.cargo.size())
		s.shift = site
		s.decision = s.tick + 1
		s.paused = false
		facts.cause = "route_reopened_and_volunteered"
		facts.held = s.job.held.duplicate()
		facts.custody = s.cargo.duplicate()
		return ""
	var reasons := holds(s, site)
	if not reasons.is_empty(): return reasons.front()
	if cmd.kind in ["volunteer", "decline"]:
		if s.shift or s.job or p.index >= 0: return "already_offered"
		if (cmd.kind == "decline") != (s.example == "declined"): return "wrong_choice"
		if cmd.kind == "decline":
			s.hold = "no_volunteer"
			facts.cause = s.hold
		else:
			s.shift = site
			s.decision = s.tick + 1
			facts.cause = "chose_shift"
		facts.choice = cmd.kind
		facts.work_budget = 8 - s.labor
		return ""
	if site != s.shift: return "no_volunteer"
	if cmd.kind not in ["reserve", "claim", "move", "pickup", "deliver", "work"]: return "outside_example"
	facts.decision = s.decision
	if cmd.kind == "deliver" and p.stock.size() + s.cargo.size() > 4: return "bay_full"
	var error := super._apply(s, cmd, facts)
	if not error.is_empty(): return error
	if cmd.kind == "work" and Tasks.complete(p):
		s.shift = 0
		if site == HALL:
			facts.exits_checked = Site.EXITS.size()
			facts.cause = "inspected_open"
	facts.holds = holds(s, HALL) if site == HOUSE and cmd.kind == "work" else []
	return ""

func _valid(s: Dictionary) -> bool:
	if s.record.anchor != Council.ANCHOR or s.power != 0 or s.devotion != 0: return false
	if not Site.route_safe(s.pos) or s.labor > 8 or not Site.layout_safe(): return false
	if s.paused:
		if s.job.get("kind") != "stranded" or s.cargo.is_empty() or s.job.held or s.shift: return false
	elif s.job and (s.shift != s.job.site or s.job.kind != "build"): return false
	return super._valid(s)
