extends RefCounted
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const Fixed = preload("res://core/numeric/fixed_point.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Readings = preload("res://simulation/humans/local_readings.gd")
const RADIUS := {"shower":1450,"shoots":1000,"steadier":850,"displacement":2200,"glow":2300,
	"wilting":260,"lost":260,"upright":260}
const SALIENCE := {"shower":9400,"shoots":8700,"steadier":7600,"displacement":9100,"glow":10000,
	"wilting":5300,"lost":6000,"upright":5300}

## Freeze only public geometry and visible changes into the physical draft. The
## allowlist in inspect_at never projects the command, deltas or numeric beds.
static func describe(kind: String, facts: Dictionary, delta: Dictionary, cells: Array) -> void:
	match kind:
		"rain","growth":
			facts.sight = "shower" if kind == "rain" else "shoots"
			facts.place = Readings.PLACES[facts.command.target]
			if kind == "rain":
				facts.wet = true
				var posture := {"stressed":"lifting","healthy":"upright","recovering":"lifting","damaged":"broken"}
				facts.shapes = []
				for change: Array in facts.cells:
					var shape: String = posture[cells[change[0]-1].state]
					facts.shapes.append(shape)
					facts[shape] = true
		"heal": facts.sight = "steadier"
		"move": facts.sight = "displacement"
		"sign": facts.sight = "glow"
		"crop":
			facts.sight = {"stressed":"wilting","healthy":"upright","damaged":"lost"}[delta.after]
			facts.place = Readings.PLACES[facts.plot]

## Resolve nearest changing bed, or require both endpoints of a movement.
## Squared centimetres avoid floating point ordering and rounding at the edge.
static func distance(p: Dictionary, e: Dictionary, cells: Array) -> int:
	var d := Spatial.distance_squared(p.x_cm,p.z_cm,e.location.x_cm,e.location.z_cm)
	match e.facts.sight:
		"shower","shoots":
			d = Fixed.MAX
			for row: Array in e.facts.cells:
				var c: Dictionary = cells[row[0]-1]
				d = mini(d,Spatial.distance_squared(p.x_cm,p.z_cm,c.x_cm,c.z_cm))
		"displacement":
			var start: Dictionary = e.state_deltas.before
			d = maxi(d,Spatial.distance_squared(p.x_cm,p.z_cm,start.x_cm,start.z_cm))
	return d

static func inspect_at(p: Dictionary, e: Dictionary, cells: Array, tick: Variant) -> Dictionary:
	if not p.get("entity_id") is int or not p.get("site_id") is int or not p.get("state") is String: return {}
	if not Fixed.in_range(p.get("x_cm"),-Spatial.MAX_CM,Spatial.MAX_CM) or not Fixed.in_range(p.get("z_cm"),-Spatial.MAX_CM,Spatial.MAX_CM): return {}
	if not tick is int or not e.get("tick") is int or not e.get("event_id") is int: return {}
	var cue: String = e.facts.sight
	if cue == "glow" and tick >= e.facts.expires: return {"reason":"expired"}
	if tick != e.tick: return {"reason":"different tick"}
	var d := distance(p,e,cells)
	var limit: int = RADIUS[cue]*RADIUS[cue]
	if cue=="wilting" and e.get("event_type")=="island.field_stress": limit=1750*1750
	if d > limit: return {"reason":"out of range","d2":d}
	# All authored commons are outdoors. Private interiors are never visible
	# from an outdoor occurrence. Unaware people have zero attention.
	if p.state == "indoors": return {"reason":"indoors","d2":d}
	var attention: int = SALIENCE[cue] if p.state in ["stationary","walking"] else 0
	var keys := ["sight"]
	if e.facts.has("place"): keys.append("place")
	if cue == "shower":
		keys.append("wet")
		for i in e.facts.cells.size():
			var c: Dictionary = cells[e.facts.cells[i][0]-1]
			if Spatial.distance_squared(p.x_cm,p.z_cm,c.x_cm,c.z_cm) == d:
				keys.append(e.facts.shapes[i])
				break
	keys.sort()
	var input := {"visibility_bps":10000,"distance_quality_bps":10000-Fixed.multiply_divide(d,9500,limit).value,
		"attention_bps":attention,"perceivable_fact_keys":keys}
	var seen := Rules.perceive(e.facts,input)
	if not seen.ok: return {}
	if seen.quality_bps == 0: return {"reason":"unaware","d2":d}
	return {"reason":"eligible","d2":d,"input":input,"seen":seen}

static func observers(frame: Array, e: Dictionary, cells: Array, tick: int) -> Dictionary:
	var by_id := {}
	for p: Variant in frame:
		if not p is Dictionary or not p.get("entity_id") is int or p.entity_id <= 0: return {}
		if by_id.has(p.entity_id) and by_id[p.entity_id] != p: return {}
		by_id[p.entity_id] = p
	var ids := by_id.keys()
	ids.sort()
	var result := {}
	for id: int in ids:
		var row := inspect_at(by_id[id],e,cells,tick)
		if row.is_empty(): return {}
		if row.reason == "eligible": result[id] = row
	return {"rows":result}
