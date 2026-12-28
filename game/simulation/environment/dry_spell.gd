extends RefCounted
## A detached work unit. Its deltas and cells are published together by WorldSession.
const Sight = preload("res://simulation/humans/local_sight.gd")
const Targets = preload("res://simulation/environment/power_targets.gd")
const CENTRES := [Vector2i(-4,-2), Vector2i(0,2), Vector2i(4,-2)]
const CELL_CM := 500
const DURATION := 72
const DRY_END := 66
const WATER_UNITS := 2
const BUCKET := 4800
const ROW_SIZE := 3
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
var _immediate := false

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
	if profile in ["witnesses","stories","settlement","drought","focus","village"]:
		s.version = 3
		if profile in ["stories","settlement","drought","focus","village"]:
			s.version = 4
			s.gatherings = []
		if profile in ["settlement","drought","focus","village"]:
			s.version = 5
			s.jobs = []
			if profile in ["drought","focus","village"]:
				s.version = 6
				s.response = {"free":WATER_UNITS,"held":0,"carried":0,"delivered":0,
					"healed":0,"irrigated":[],"alerted":[],"trips":[],"harvest":{}}
		s.frames = []
		s.through = 0
	if profile in ["powers","witnesses","stories","settlement","drought","focus","village"]:
		s.divine.reserve = POWER_RESERVE
		for power in COST: s.divine.ready[power] = 0
	if profile in ["focus","village"]:
		s.version = 7
		s.sacred = {"pending":{},"object":0,"cause":0}
		s.divine.carry = 0
		s.divine.earned = 0
	if profile=="village":
		s.version=8
		s.daily={"ready":{},"last":{},"denied":{},"partners":{}}
	return s

static func bed_at(cells: Array, x: Variant, z: Variant) -> int:
	if not x is int or not z is int: return 0
	for c: Dictionary in cells:
		if x >= c.x_cm-250 and x < c.x_cm+250 and z >= c.z_cm-250 and z < c.z_cm+250:
			return c.id
	return 0

static func cost(s: Dictionary, power: String) -> int:
	return 1 if s.profile == "rain" else COST[power]

static func quote(s: Dictionary, tick: int, power: Variant, target: Variant, world: Dictionary = {}, legacy_move := false) -> Dictionary:
	if not power is String or not s.divine.ready.has(power): return {"error":"Unknown power"}
	if s.profile not in ["drought","focus","village"] and tick >= DURATION: return {"error":"Dry spell ended"}
	var d: Dictionary = s.divine
	if d.reserve < cost(s,power): return {"error":"Not enough reserve"}
	if d.ready[power] > tick: return {"error":"Ready in %d s" % (d.ready[power]-tick)}
	var cmd := {"power":power,"source":d.god,"serial":d.serial+1,"tick":tick,
		"target":target.duplicate(true) if target is Dictionary else target,"cost":cost(s,power)}
	if power not in ["rain","growth"]:
		var details := Targets.details(world,s.cells,power,target,legacy_move)
		if details.has("error"): return details
		cmd.merge(details)
		# Version the changed command only. Profiles without service sites
		# retain their existing command representation.
		if power=="move" and s.profile in ["settlement","drought","focus","village"] and not legacy_move:
			cmd.placement_version=2
			if s.profile=="village":
				# Preserve both plot lips and the ford beside the pond.
				var center: bool=absi(target.z_cm)<=45 and absi(target.x_cm)<=2550 and absi(target.x_cm+1100)>=160
				var grass: bool=target.z_cm< -315 and target.z_cm>=-1060 and absi(target.x_cm)<1040
				var east: bool=target.z_cm>320 and target.z_cm<1060 and target.x_cm>1710 and target.x_cm<=2550
				if not (center or grass or east):
					return {"error":"Keep village routes clear"}
				cmd.placement_version=3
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
	if state.profile in ["witnesses","stories","settlement","drought","focus","village"] and (kind != "crop" or not _immediate):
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
		if state.profile not in ["drought","focus","village"] or now<=DRY_END: c.water = maxi(0,c.water-DRY)
		if c.state == "damaged": continue
		c.dry = c.dry+1 if c.water < STRESS else 0
		c.severe = c.severe+1 if c.water < DAMAGE else 0
		if c.severe >= 7: transition(c,"damaged")
		elif c.dry >= 3: transition(c,"stressed")
		elif c.state == "recovering":
			c.recovery -= 1
			if c.recovery == 0: transition(c,"healthy")

func apply(cmd: Dictionary, world: Dictionary = {}) -> void:
	_immediate = true
	var d: Dictionary = state.divine
	d.reserve -= cmd.cost
	d.ready[cmd.power] = now + DELAY[cmd.power]
	d.serial = cmd.serial
	if cmd.power == "growth":
		grow(cmd)
		return
	if cmd.power != "rain":
		Targets.apply(self,world,cmd)
		if state.profile in ["drought","focus","village"] and cmd.power=="heal": state.response.healed+=1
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

## One visible warning per field, tied to actual crop transitions. A distant
## observer can see a wilting stand more readily than a single drooping bed.
func check_fields() -> void:
	var r: Dictionary = state.response
	for plot in CENTRES.size():
		if plot in r.alerted: continue
		var parents := []
		for c: Dictionary in state.cells:
			if c.plot==plot and c.state=="stressed": parents.append(c.cause)
		if parents.size()<ROW_SIZE: continue
		parents.sort()
		var p: Vector2i = CENTRES[plot]*CELL_CM
		emit("field_stress",{"x_cm":p.x,"z_cm":p.y},
			{"sight":"wilting","place":Sight.Readings.PLACES[plot],"plot":plot,"count":parents.size()},{},parents)
		r.alerted.append(plot)
	if now==DRY_END:
		var viable := [0,0,0]
		for c: Dictionary in state.cells:
			if c.state!="damaged": viable[c.plot]+=1
		r.harvest={"beds":viable,"delivered":r.delivered,"healed":r.healed,"showers":state.divine.showers}

static func workable(s: Dictionary, plot: int, water: bool) -> Array:
	var rows := []
	for c: Dictionary in s.cells:
		if c.plot!=plot: continue
		if water and c.state=="stressed" and c.water<STRESS: rows.append(c)
		if not water and c.state=="recovering" and c.water>=STRESS and c.recovery>0: rows.append(c)
		if rows.size()==ROW_SIZE: break
	return rows

## A carrier waters a single furrow. A tender advances only moist recovering
## plants. Neither action passes through the divine command or its cost path.
func labor(j: Dictionary, p: Dictionary) -> bool:
	var water: bool = j.action=="fetch_water"
	var rows := workable(state,j.plot,water)
	if rows.is_empty(): return false
	var changes := []
	var causes := [j.anchor]
	var r: Dictionary = state.response
	var delta := {}
	if water:
		if r.carried!=1 or j.plot in r.irrigated: return false
		r.carried-=1
		r.delivered+=1
		r.irrigated.append(j.plot)
		delta={"carried":-1,"delivered":1}
	for c: Dictionary in rows:
		if c.cause and not causes.has(c.cause): causes.append(c.cause)
		if water:
			changes.append([c.id,c.water,mini(10000,c.water+BUCKET)])
			c.water=changes.back()[2]
			c.dry=0
			c.severe=0
			c.recovery=RECOVERY_TICKS
		else:
			changes.append([c.id,c.recovery,c.recovery-1])
			c.recovery-=1
	causes.sort()
	var cause := emit("water_crops" if water else "tend_crops",Targets.position(p),
		{"cells":changes,"plot":j.plot,"decision":j.decision},delta,causes,[j.actor],[j.site])
	_immediate=true # Group immediate transitions under their physical cause.
	for c: Dictionary in rows:
		c.cause=cause
		if water: transition(c,"recovering")
		elif c.recovery==0: transition(c,"healthy")
	return true
