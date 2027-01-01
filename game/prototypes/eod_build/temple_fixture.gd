extends RefCounted
## R3/R4 PUBLIC paper example. Positions are statements, never assignments.
## The review clock ends at 840. Construction has a separate local tick.
const Storage = preload("res://persistence/codecs/continuous_storage.gd")
const Plans = preload("res://prototypes/eod_build/building_plans.gd")
const Site = preload("res://prototypes/eod_build/temple_site.gd")
const HALL := 91000
const HOUSE := 91050
const VOLUNTEER := 6
const EXAMPLES := ["hall", "skeptical", "home", "divided", "shortage", "declined",
	"blocked", "interrupted", "withdrawn", "inspection", "quiet"]
const ANCHOR := {"clearing": 65, "agreement": 491, "arrival": 504, "built": 511,
	"object": 104, "builders": [6, 11, 14], "stones": 3, "x_cm": -3400, "z_cm": -600}
# Public event, completed tick, participant. Two separately announced occasions.
const RETURNS := [[[91001, 480, 11], [91002, 504, 14], [91003, 528, 15]],
	[[91004, 720, 11], [91005, 744, 14], [91006, 768, 8]]]
const VOICES := [[91101, 780, 11, "ask"], [91102, 792, 14, "ask"], [91107, 798, 7, "object"],
	[91103, 804, 6, "back"], [91104, 816, 8, "back"], [91105, 828, 10, "back"], [91106, 840, 15, "back"]]
const DISSENT := [[91108, 810, 9, "object"], [91109, 822, 12, "object"], [91110, 834, 13, "object"]]
const QUOTE := {"plan": HALL, "revision": 1, "timber": 12, "labor": 8, "places": 6,
	"x_cm": -3400, "z_cm": 160}
const STAGES := ["footprint", "sills", "posts", "frame", "ties", "rafters", "boards", "secured", "open"]
var digest: String
var origins := {}
var after := {"delivered": []}
var _initial: Dictionary

func _init(example: String) -> void:
	assert(example in EXAMPLES)
	# R4 starts with loose stock. These IDs never come from B2's trees or cargo.
	var ids: Array = after.delivered
	for i in (10 if example == "shortage" else 12):
		var id := "store-%02d" % (i + 1)
		ids.append(id)
		origins[id] = 1 # Opening inventory in the first review receipt.
	var shared: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://prototypes/eod_build/first-home.json"))
	var house := Plans.cottage(shared)
	house.owner = 91051
	house.center = Site.HOME
	house.work = Vector2i(Site.HOME.x, Site.RACK.y)
	house.area = Site.area(false)
	house.entrances = [Site.DOOR]
	var stages := []
	for i in STAGES.size():
		stages.append({"name": STAGES[i], "installed": mini(2 * i, QUOTE.timber), "labor": i})
	var hall := {"name": "Open timber temple", "need": "gathering", "owner": 91052,
		"units": QUOTE.places, "priority": 3, "center": Site.CENTER, "work": Site.DROP,
		"area": Site.area(true), "entrances": Site.EXITS, "stages": stages}
	var discussion := example not in ["skeptical", "quiet"]
	var statements: Array = VOICES.duplicate(true) if discussion else []
	if example == "divided":
		statements.append_array(DISSENT.duplicate(true))
		statements.sort_custom(func(a, b): return a[1] < b[1])
	var public_record := {"anchor": ANCHOR.duplicate(true), "rain": 0 if example == "quiet" else 191,
		"shrine": [90001, 90002, 90003, 90004] if discussion else [],
		"quote": QUOTE.duplicate(true), "occasions": RETURNS.duplicate(true) if discussion else [],
		"voices": statements, "as_of": 840}
	_initial = {"chapter": "b5", "format": "eod.b5.detached.v1", "initiator": "scripted_council",
		"initial": 0, "tick": 0, "example": example, "plans": {HALL: hall, HOUSE: house},
		"rack": Site.RACK, "pos": Site.RACK, "land": Site.parcel(example == "blocked"),
		"needs": {"shelter": int(example == "home"), "gathering": 6},
		"limit": 2, "projects": {}, "job": {}, "yard": ids.duplicate(), "incoming": [],
		"stored": [], "cargo": [], "lost": [], "paused": false, "labor": 0,
		"record": public_record, "reviewed": false, "food_short": example == "home",
		"shift": 0, "decision": 0, "interrupted": false, "hold": "",
		"power": 0, "devotion": 0}
	digest = Storage.digest(var_to_bytes(_initial)).hex_encode()

func initial_state() -> Dictionary:
	return _initial.duplicate(true)

static func support(record: Dictionary) -> Dictionary:
	# Count each person's latest declaration on this exact plan once.
	var latest := {}
	var result := {"backers": [], "objections": [], "petitioners": [], "reason": ""}
	if record.anchor != ANCHOR or record.quote != QUOTE or record.shrine != [90001, 90002, 90003, 90004]:
		result.reason = "no_request" if record.shrine.is_empty() else "wrong_evidence"
		return result
	if record.occasions.size() != 2:
		result.reason = "missing_visits"
		return result
	var visits := [{}, {}]
	var seen := {}
	var last := 0
	for i in 2:
		for row: Array in record.occasions[i]:
			if seen.has(row[0]) or row[1] <= last or row[1] > record.as_of or row[1] <= record.as_of - 720:
				result.reason = "invalid_visits"
				return result
			if i == 1 and visits[1].is_empty() and row[1] - last < 180:
				result.reason = "visits_too_close"
				return result
			last = row[1]
			seen[row[0]] = true
			visits[i][row[2]] = true
		if visits[i].size() < 3:
			result.reason = "missing_visits"
			return result
	for statement: Array in record.voices:
		if statement[1] <= last or statement[1] > record.as_of or statement[1] <= record.as_of - 720: continue
		if seen.has(statement[0]):
			result.reason = "duplicate_evidence"
			return result
		seen[statement[0]] = true
		var person: int = statement[2]
		var prior: Array = latest.get(person, [])
		if prior.is_empty() or statement[1] > prior[1] or (statement[1] == prior[1] and statement[0] > prior[0]):
			latest[person] = statement
	for person: int in latest:
		match latest[person][3]:
			"object": result.objections.append(person)
			"ask", "back":
				result.backers.append(person)
				if latest[person][3] == "ask" and visits[0].has(person) and visits[1].has(person):
					result.petitioners.append(person)
	if result.petitioners.size() < 2: result.reason = "no_request"
	elif result.backers.size() < 6 or result.backers.size() < 2 * result.objections.size():
		result.reason = "insufficient_support"
	return result
