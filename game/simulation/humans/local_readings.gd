extends RefCounted
## The content table knows no raw events, IDs of casters, or world services.
const Human = preload("res://domain/humans/human_schema.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const NATURAL := {"shower":"passing_cloud","shoots":"good_soil","steadier":"second_wind",
	"displacement":"loose_stone","glow":"sun_glint","wilting":"dry_weather",
	"lost":"dry_weather","upright":"normal_recovery"}
const PLACES := ["West Ridge","Mill Field","East Meadow"]
const TELLABLE := ["shower","shoots","steadier","displacement","glow"]
const REPORTS := ["shower","shoots","steadier","displacement","glow","wilting"]
const POSTURES := ["upright","bent","lifting","broken"]

static func topic(f: Dictionary) -> String:
	return f.report if f.has("report") else f.sight

static func supported(f: Variant) -> bool:
	if f is Dictionary and f.has("report"):
		if not f.report is String or f.report not in REPORTS: return false
		if not f.get("heard_from") is int or f.heard_from<=0 or f.get("tone") not in ["plain","tentative"]: return false
		var keys := ["report","heard_from","tone"]
		if f.report in ["shower","shoots","wilting"]:
			keys.append("place")
			if not f.get("place") in PLACES: return false
		return Human.exact(f,keys)
	if not f is Dictionary or not f.get("sight") is String or not NATURAL.has(f.sight): return false
	if f.sight == "shower":
		for key in POSTURES:
			if Human.exact(f,["sight","place","wet",key]):
				return f.wet is bool and f.wet and f[key] is bool and f[key] and f.place is String and f.place in PLACES
		return false
	if f.sight in ["shoots","wilting","lost","upright"]:
		return Human.exact(f,["sight","place"]) and f.place is String and f.place in PLACES
	return Human.exact(f,["sight"])

## Only matching experience is needed. No memory IDs or owner data cross into build().
static func familiar(owner: Variant, memories: Array, sight: String) -> Dictionary:
	if not owner is int or owner <= 0: return {}
	var known := false
	for m: Variant in memories:
		if not m is Dictionary or not m.get("owner_id") is int or m.owner_id != owner: return {}
		if not supported(m.get("encoded_facts")): return {}
		if topic(m.encoded_facts) == sight: known = true
	return {"known":known}

static func reading(key: String, base: int, quality_weight: int, traits: Dictionary,
		valence: String, subject := 0, effects := {}) -> Dictionary:
	return {"interpretation_key":key,"base_support_bps":base,
		"evidence_weights":{"observation_quality_bps":quality_weight},"trait_weights":traits,
		"valence_key":valence,"attributed_subject_id":subject,"belief_effects":effects}

static func build(facts: Variant, quality: Variant, known: Variant, legend: Variant, focus := false) -> Array:
	if not supported(facts) or not quality is int or quality <= 0 or quality > 10000: return []
	if not known is bool or not legend is int or legend <= 0: return []
	var cue := topic(facts)
	var ordinary: String = NATURAL[cue]
	var rows := [
		reading(ordinary,4800,1100,{"skepticism":2500},"neutral"),
		reading("unsure",6650,-4300,{"caution":1800},"uncertain")]
	# A clearly perceived, abrupt change may suggest the valley's legendary keeper.
	# A crop drying or gradually recovering by itself is no such evidence.
	if quality >= 4800 and cue in TELLABLE:
		var base := 1900 + (1400 if known else 0)
		var helpful: bool = cue in ["shoots","steadier"] or (cue == "shower" and not facts.has("broken"))
		var effects := {"recognition":360}
		if helpful and not facts.has("report"): effects["trust"] = 170
		if focus and helpful:
			if facts.has("report"): effects["reverence"] = 180
			else: effects["devotion"] = 220
		rows.append(reading("possible_keeper",base,4800,{"curiosity":2200,"skepticism":-1700},
			"hopeful" if helpful else "surprised",legend,effects))
	return Rules.sorted_candidates(rows,{legend:true})
