extends RefCounted
## A detached work unit. Its deltas and cells are published together by WorldSession.
const Sight = preload("res://simulation/humans/local_sight.gd")
const Targets = preload("res://simulation/environment/power_targets.gd")
const CENTRES := [Vector2i(-4,-2), Vector2i(0,2), Vector2i(4,-2)]
const CELL_CM := 500
const DURATION := 72
const DRY := 100
const STRESS := 3500
const DAMAGE := 1400
const RECOVERY_TICKS := 5
const CHARGES := 2
const RAIN := 5200
const COST := {"rain":2,"growth":1,"heal":2,"move":1,"sign":1}
const POWER_RESERVE := 5
const GROWTH := 3
const DELAY := {"rain":6,"growth":3,"heal":5,"move":2,"sign":4}
const SOURCE := "island.spell"
var state: Dictionary
var drafts: Array = []
var first_id: int
var now: int
var _casting := false

static func initial(god: int, profile := "rain") -> Dictionary:
	var cells := []
	for plot in range(3):
		for z in range(-1,2):
			for x in range(-1,2):
				var p: Vector2i = (CENTRES[plot] + Vector2i(x,z)) * CELL_CM
				cells.append({"id":cells.size()+1,"plot":plot,"x_cm":p.x,"z_cm":p.y,
					"water":4800 + plot*1050 + x*210 + z*140,"state":"healthy",
					"dry":0,"severe":0,"recovery":0,"cause":0})
	var s := {"version":2,"profile":profile,"cells":cells,"divine":{"god":god,"reserve":CHARGES,
		"ready":{"rain":0},"serial":0,"showers":0}}
	if profile in ["witnesses","stories","settlement"]:
		s.version = 3
		if profile in ["stories","settlement"]:
			s.version = 4
			s.gatherings = []
		if profile=="settlement":
			s.version = 5
			s.jobs = []
		s.frames = []
		s.through = 0
	if profile in ["powers","witnesses","stories","settlement"]:
		s.divine.reserve = POWER_RESERVE
		for power in COST: s.divine.ready[power] = 0
	return s

static func bed_at(cells: Array, x: Variant, z: Variant) -> int:
	if not x is int or not z is int: return 0
	for c: Dictionary in cells:
		if x >= c.x_cm-250 and x < c.x_cm+250 and z >= c.z_cm-250 and z < c.z_cm+250:
			return c.id
	return 0

static func cost(s: Dictionary, power: String) -> int:
	return 1 if s.profile == "rain" else COST[power]

static func quote(s: Dictionary, tick: int, power: Variant, target: Variant, world: Dictionary = {}) -> Dictionary:
	if not power is String or not s.divine.ready.has(power): return {"error":"Unknown power"}
	if tick >= DURATION: return {"error":"Dry spell ended"}
	var d: Dictionary = s.divine
	if d.reserve < cost(s,power): return {"error":"Not enough reserve"}
	if d.ready[power] > tick: return {"error":"Ready in %d s" % (d.ready[power]-tick)}
	var cmd := {"power":power,"source":d.god,"serial":d.serial+1,"tick":tick,
		"target":target.duplicate(true) if target is Dictionary else target,"cost":cost(s,power)}
	if power not in ["rain","growth"]:
		var details := Targets.details(world,s.cells,power,target)
		if details.has("error"): return details
		cmd.merge(details)
		return cmd
	if not target is int or target < 0 or target >= CENTRES.size(): return {"error":"Select a field"}
	var ids := []
	var changed := false
	var dry := false
	var alive := false
	for c: Dictionary in s.cells:
		if c.plot != target: continue
		if power == "growth":
			if c.state == "damaged": continue
			alive = true
			if c.water < STRESS:
				dry = true
				continue
			if c.state != "recovering" or c.recovery == 0: continue
		ids.append(c.id)
		if c.water < 10000: changed = true
	if power == "rain" and not changed: return {"error":"Soil saturated"}
	if ids.is_empty():
		if not alive: return {"error":"Crops permanently lost"}
		return {"error":"Soil too dry" if dry else "Already fully grown"}
	cmd.beds = ids
	return cmd

func _init(s: Dictionary, tick: int, next: int) -> void:
	state = s
	now = tick
	first_id = next

func emit(kind: String, location: Dictionary, facts: Dictionary, delta: Dictionary,
		parents: Array, actors: Array = [], targets: Array = []) -> int:
	# Immediate crop transitions belong to the cast. Later weather is independent.
	if state.profile in ["witnesses","stories","settlement"] and (kind != "crop" or not _casting):
		Sight.describe(kind,facts,delta,state.cells)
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

func apply(cmd: Dictionary, world: Dictionary = {}) -> void:
	_casting = true
	var d: Dictionary = state.divine
	d.reserve -= cmd.cost
	d.ready[cmd.power] = now + DELAY[cmd.power]
	d.serial = cmd.serial
	if cmd.power == "growth":
		grow(cmd)
		return
	if cmd.power != "rain":
		Targets.apply(self,world,cmd)
		return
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

func grow(cmd: Dictionary) -> void:
	var changes := []
	var parents := []
	for id: int in cmd.beds:
		var c: Dictionary = state.cells[id-1]
		var remaining := maxi(0,c.recovery-GROWTH)
		changes.append([id,c.recovery,remaining])
		c.recovery = remaining
		if c.cause and not parents.has(c.cause): parents.append(c.cause)
	parents.sort()
	var p: Vector2i = CENTRES[cmd.target]*CELL_CM
	var cause := emit("growth",{"x_cm":p.x,"z_cm":p.y},{"command":cmd,"cells":changes},
		{"reserve":state.divine.reserve},parents,[state.divine.god])
	for id: int in cmd.beds:
		var c: Dictionary = state.cells[id-1]
		c.cause = cause
		if c.recovery == 0: transition(c,"healthy")
