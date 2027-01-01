extends RefCounted
## A household remembers visits and help with its rota. An affinity is local
## to one day and is evidence of time together, never an inferred family tie.
const Care = preload("care_priority.gd")
const Model = preload("choice_model.gd")
const Daily = Care.Daily
const Config = Daily.Config
var ties := {}
var use_rapport := true
var history := []
var protected_pairs := 0

static func pair_key(a: int, b: int) -> String:
	return "%s-%s"%[mini(a,b),maxi(a,b)]

func record(now: int, a: int, b: int, kind: String) -> void:
	assert(a!=b)
	var key := pair_key(a,b)
	if not ties.has(key): ties[key] = {"visits":0,"help":0,"last":-999}
	var tie: Dictionary = ties[key]
	if kind=="visit":
		tie.last = now
		tie.visits += 1
	else: tie.help += 1
	history.append([now,a,b,kind,tie.visits,tie.help])

# Include both walks, any wait for the other arrival, and the conversation.
# Reuse V3's threshold even for an unmet need with no available place.
static func clear_through(person: Dictionary, start: int, finish: int) -> bool:
	@warning_ignore("integer_division")
	var pulses := finish/Config.CADENCE-start/Config.CADENCE
	var future := {"needs":person.needs.duplicate()}
	for key in Config.DRIFT:
		future.needs[key] += pulses*Config.DRIFT[key]
	return Care.before_visit(future,"",true)=="socialize"

static func willing(w: Dictionary, now: int) -> bool:
	return w.free and now>=w.next_visit and Daily.willing(w.person,"socialize") and \
		Care.before_visit(w.person,"",true)=="socialize"

func invite(a: Dictionary, b: Dictionary, now: int, finish: int) -> Dictionary:
	if not willing(a,now) or not willing(b,now): return {}
	var pair: Dictionary = ties.get(pair_key(a.id,b.id),{"visits":0,"help":0,"last":-999})
	if now-pair.last<96 or a.last_friend==b.id or b.last_friend==a.id: return {}
	if not clear_through(a.person,now,finish) or not clear_through(b.person,now,finish):
		protected_pairs += 1
		return {}
	var reasons := ["Meet a new neighbor","Catch up again"]
	var why: String = reasons[int(pair.visits>0)]
	if pair.help: why = "Shared chores"
	elif a.friend==b.id or b.friend==a.id: why = "A familiar face"
	var rapport := mini(12,pair.visits*2+pair.help*3)
	var affinity := 6*int(a.friend==b.id or b.friend==a.id)
	var novelty := 12*int(pair.visits==0)
	var score := (rapport if use_rapport else 0)+affinity+novelty
	for w: Dictionary in [a,b]:
		var other: int = a.id if w.id==b.id else b.id
		var raw := Model.Selector.score_candidate("socialize",w.person,other)
		@warning_ignore("integer_division")
		score += raw.final_score+mini(25,(now-w.next_visit)/3)
	return {"score":score,"why":why,"help":pair.help,"met":pair.visits}

func finish(a: Dictionary, b: Dictionary, now: int) -> void:
	assert(a.current.partner==b.id and b.current.partner==a.id)
	assert(a.current.end==now and b.current.end==now)
	var both := Care.pair(Care.before_visit(a.person,"",true),Care.before_visit(b.person,"",true))
	assert(both==["socialize","socialize"])
	record(now,a.id,b.id,"visit")
	for who: Dictionary in [a,b]:
		who.last_friend = who.current.partner
		@warning_ignore("integer_division")
		who.next_visit = now+102-who.person.traits.sociability/120
		who.person.needs.social_bps = maxi(0,who.person.needs.social_bps-Daily.RELIEF.socialize)
