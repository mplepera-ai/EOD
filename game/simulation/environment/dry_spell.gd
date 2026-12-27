extends RefCounted
## A detached work unit. Its deltas and cells are published together by WorldSession.
const CENTRES := [Vector2i(-4,-2), Vector2i(0,2), Vector2i(4,-2)]
const CELL_CM := 500
const DURATION := 72
const DRY := 100
const STRESS := 3500
const DAMAGE := 1400
const RECOVERY_TICKS := 5
const CHARGES := 2
const RAIN := 5200
const COST := {"rain":1}
const DELAY := {"rain":6}
const SOURCE := "island.spell"
var state: Dictionary
var drafts: Array = []
var first_id: int
var now: int

static func initial(god: int) -> Dictionary:
	var cells := []
	for plot in range(3):
		for z in range(-1,2):
			for x in range(-1,2):
				var p: Vector2i = (CENTRES[plot] + Vector2i(x,z)) * CELL_CM
				cells.append({"id":cells.size()+1,"plot":plot,"x_cm":p.x,"z_cm":p.y,
					"water":4800 + plot*1050 + x*210 + z*140,"state":"healthy",
					"dry":0,"severe":0,"recovery":0,"cause":0})
	return {"version":1,"cells":cells,"divine":{"god":god,"reserve":CHARGES,
		"ready":{"rain":0},"serial":0,"showers":0}}

static func bed_at(cells: Array, x: Variant, z: Variant) -> int:
	if not x is int or not z is int: return 0
	for c: Dictionary in cells:
		if x >= c.x_cm-250 and x < c.x_cm+250 and z >= c.z_cm-250 and z < c.z_cm+250:
			return c.id
	return 0

static func quote(s: Dictionary, tick: int, power: Variant, target: Variant) -> Dictionary:
	if not power is String or not COST.has(power): return {"error":"Unknown power"}
	if tick >= DURATION: return {"error":"Dry spell ended"}
	var d: Dictionary = s.divine
	if d.reserve < COST[power]: return {"error":"Reserve spent"}
	if d.ready[power] > tick: return {"error":"Ready in %d s" % (d.ready[power]-tick)}
	if not target is int or target < 0 or target >= CENTRES.size(): return {"error":"Select a field"}
	var ids := []
	var changed := false
	for c: Dictionary in s.cells:
		if c.plot == target:
			ids.append(c.id)
			if c.water < 10000: changed = true
	if not changed: return {"error":"Soil saturated"}
	return {"power":power,"source":d.god,"serial":d.serial+1,"tick":tick,
		"target":target,"cost":COST[power],"beds":ids}

func _init(s: Dictionary, tick: int, next: int) -> void:
	state = s
	now = tick
	first_id = next

func emit(kind: String, location: Dictionary, facts: Dictionary, delta: Dictionary,
		parents: Array, actors: Array = [], targets: Array = []) -> int:
	drafts.append({"event_type":"island."+kind,"tick":now,"location":location,"actors":actors,
		"targets":targets,"source_system":SOURCE,"initiating_command":kind,
		"parent_event_ids":parents,"facts":facts,"state_deltas":delta,
		"importance":"notable","retention_policy":"full","tags":["environment"]})
	return first_id + drafts.size() - 1

func transition(c: Dictionary, to: String) -> void:
	if c.state == to: return
	var parents := [] if c.cause == 0 else [c.cause]
	c.cause = emit("crop",{"x_cm":c.x_cm,"z_cm":c.z_cm},
		{"plot":c.plot,"bed":c.id,"water":c.water,"dry":c.dry,"severe":c.severe},
		{"before":c.state,"after":to},parents)
	c.state = to

func weather() -> void:
	for c: Dictionary in state.cells:
		c.water = maxi(0,c.water-DRY)
		if c.state == "damaged": continue
		c.dry = c.dry+1 if c.water < STRESS else 0
		c.severe = c.severe+1 if c.water < DAMAGE else 0
		if c.severe >= 7: transition(c,"damaged")
		elif c.dry >= 3: transition(c,"stressed")
		elif c.state == "recovering":
			c.recovery -= 1
			if c.recovery == 0: transition(c,"healthy")

func apply(cmd: Dictionary) -> void:
	var d: Dictionary = state.divine
	d.reserve -= cmd.cost
	d.ready[cmd.power] = now + DELAY[cmd.power]
	d.serial = cmd.serial
	d.showers += 1
	var changes := []
	var causes := []
	for id: int in cmd.beds:
		var c: Dictionary = state.cells[id-1]
		if c.water == 10000: continue
		var before: int = c.water
		c.water = mini(10000,before+RAIN)
		changes.append([id,before,c.water])
		c.dry = 0
		c.severe = 0
		if c.cause and not causes.has(c.cause): causes.append(c.cause)
	causes.sort()
	var p: Vector2i = CENTRES[cmd.target]*CELL_CM
	var rain_id := emit("rain",{"x_cm":p.x,"z_cm":p.y},
		{"command":cmd,"cells":changes},{"reserve":d.reserve},causes,[d.god])
	for row: Array in changes:
		var c: Dictionary = state.cells[row[0]-1]
		c.cause = rain_id
		if c.state == "stressed":
			c.recovery = RECOVERY_TICKS
			transition(c,"recovering")
