extends RefCounted
## Small reproducible inputs only. Neither worker IDs nor proposed tasks are
## world identities. Fern uses a verified extract of the Rain record.
const Store = preload("res://domain/humans/human_store.gd")
const ROOT := "res://prototypes/eod_agents/"
const HOME := ROOT+"first-home.json"
const FERN := ROOT+"fern-input.json"
const KEYS := ["forester","carrier","fern"]

# Both fixtures contain only small whole numbers. Godot JSON reads floats.
static func _typed(value: Variant) -> Variant:
	if value is Dictionary or value is Array:
		for k in (value.keys() if value is Dictionary else range(value.size())):
			value[k] = _typed(value[k])
	elif value is float:
		var whole_number := int(value)
		assert(value==whole_number)
		return whole_number
	return value

static func read(path: String) -> Dictionary:
	return _typed(JSON.parse_string(FileAccess.get_file_as_string(path)))

static func _task(id: int, kind: String, source: int, site: int, units: int, tick: int) -> Dictionary:
	return {"id":id,"kind":kind,"source":source,"site":site,"remaining":units,
		"revision":1,"expires":tick+60,"reachable":true}

static func _fern() -> Dictionary:
	var f := read(FERN)
	var ctx: Dictionary = f.input.context
	var v := {"id":f.worker,"alive":true,"traits":f.input.traits,"needs":f.input.needs,
		"current_intent":f.input.previous_intent,"beliefs":[f.belief]}
	return {"case":"fern","basis":"Rain input 751","tick":f.tick,"decision":f.event,
		"revision":1,"person":v,"context":ctx,"partner_event":f.partner_event,
		"partner_target":f.partner_target,"focus_object":f.focus_object,
		"tasks":[_task(1,"socialize",f.worker,ctx.social_partner_id,1,f.tick),
			_task(2,"pray",ctx.field.evidence,ctx.field.site,1,f.tick)]}

static func make(key: String, after_cut := true) -> Dictionary:
	if key=="fern": return _fern()
	assert(key in KEYS)
	var h := read(HOME)
	var carrier := key=="carrier"
	var worker: Dictionary = h.workers[int(carrier)]
	var v := Store.villager_spec(int(carrier),-2000000)
	v.merge({"id":worker.id,"alive":true,"current_intent":null})
	var tree: Dictionary = h.trees[0]
	var tick: int = h.tick
	var loose: int = h.loose_timber
	var basis: String = h.fixture
	var tasks: Array
	if carrier:
		# A second, hypothetical supply observation, never a simulated cut.
		# One mat at the worker's starting point is a separate test input.
		if after_cut:
			tick += 12
			loose = tree.yield_timber
			basis = "Later observation · tree 301 cut, three loose units"
		v.needs.energy_bps = 1600
		tasks = [_task(3,"rest",worker.id,h.household.id,1,tick),
			_task(4,"haul",tree.id,h.home.id,loose,tick)]
	else:
		v.needs.hunger_bps = 3000
		tasks = [_task(1,"eat",h.meal.id,h.meal.id,h.meal.portions,tick),
			_task(2,"fell",tree.id,h.home.id,tree.yield_timber,tick)]
	return {"case":key,"basis":basis,"tick":tick,"decision":worker.id,"revision":1,
		"person":v,"fixture":h,"worker":worker,"tasks":tasks,"loose":loose,
		"felled":[tree.id] if loose else [],"at_site":0,"in_transit":0,"mat":true}
