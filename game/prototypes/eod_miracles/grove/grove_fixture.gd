extends RefCounted
## Detached M2 experiment. One finite catchment, no live weather or save access.
## The three reaches advance simultaneously. Amounts are whole litres.
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const EXAMPLE := "res://prototypes/eod_miracles/first-home.json"
const SPRING := 701
const WILLOW := 304
const CONTROL := 305
const HOUSE := 501
const CAPACITY := 47
const RELEASE := 4
const SOIL_CAP := [4,9,3]
const ABSORB := [1,2,1]
const POOL_CAP := [2,3,2]
const PRICE := {"spring":Spell.COST.rain, "growth":Spell.COST.growth, "harvest":0}
const MATURITY := 12
const END := 36
const DEADLINES := [4,8,12,16,20,24]
const TARGET_L := 2
# Local cm in this experiment. The other lanes have different world frames.
const GEOMETRY := {701:[0,0], 304:[400,100], 305:[800,100], 501:[1000,-100]}

var tick := 0
var revision := 0
var opened := false
var spring_left := CAPACITY
var surface: Array[int] = [0,0,0]
var soil: Array[int] = [0,0,0,0] # spring, wet roots, outlet, independent dry roots
var transit: Array[int] = [0,0] # next tick's downstream inputs, counted exactly once
var used := 0
var escaped := 0
var released := 0
var absorbed := 0
var overflow := 0
var growth: Array[int] = [0,0]
var boost := 0
var ready := 0
var reserve := Spell.POWER_RESERVE
var occupied := false
var owner_online := true
var harvest_id := 0
var loose: Array[String] = []
var owned: Array[String] = ["prior-101-A","prior-101-B"]
var yield_count: int
var events: Array[Dictionary] = []
var commands: Array[Dictionary] = []
var readings: Array[Array] = []
var _pending := {}
var _serial := 0
var _receipts := {}

func _init() -> void:
	var example: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(EXAMPLE))
	assert(example.fixture == "eod.first-home.v1" and example.loose_timber == 0)
	assert(example.home.id == HOUSE and example.household.id == 101)
	yield_count = int(example.trees[0].yield_timber)

static func total(amounts: Array[int]) -> int:
	var result := 0
	for amount in amounts: result += amount
	return result

func water() -> Dictionary:
	return {"source":spring_left,"surface":total(surface),"flow":total(transit),
		"soil":total(soil),"used":used,"out":escaped}

func balanced() -> bool:
	var sum := 0
	for amount: int in water().values():
		if amount < 0: return false
		sum += amount
	for i in 3:
		if soil[i] < 0 or soil[i] > SOIL_CAP[i]: return false
		if surface[i] < 0 or surface[i] > POOL_CAP[i]: return false
	return sum == CAPACITY and soil[3] == 0 and transit.min() >= 0

# A single hypothetical 2 L trip covers a missed inspection. Measurements never
# issue an offer, add water, or affect the next sample.
func trips() -> Array[int]:
	var needed: Array[int] = [0,0]
	for sample: Array in readings:
		for plot in 2: needed[plot] += int(sample[plot] < TARGET_L)
	return needed

func stage(id := WILLOW) -> String:
	if id == WILLOW and harvest_id: return "Stump"
	if id != WILLOW and id != CONTROL: return "No tree"
	var age := growth[0 if id == WILLOW else 1]
	if age >= MATURITY: return "Mature"
	if age >= 7: return "Young"
	if age >= 3: return "Leafing"
	return "Sapling"

func _error(action: String, target: int) -> String:
	if not PRICE.has(action): return "Unknown action"
	if target == HOUSE: return "The cottage footprint is occupied."
	if target == CONTROL: return "The dry plot stays untouched for comparison."
	if action == "spring":
		if target != SPRING: return "Choose the spring among the rocks."
		if spring_left == 0: return "The spring has run dry. Restart for another trial."
		if opened: return "The spring is already flowing."
	else:
		if target != WILLOW: return "Choose the living willow."
		if occupied: return "A structure blocks these roots."
		if harvest_id: return "This tree was harvested once."
		if action == "growth":
			if stage() == "Mature": return "This willow is fully grown."
			if growth[0] == MATURITY-1: return "One more wet tick will finish growth."
			if tick < ready or boost > 0: return "Forest Growth is still active."
			if soil[1] == 0: return "Dry roots. Let water soak in before casting."
		elif not owner_online: return "The harvest fixture is unavailable."
		elif stage() != "Mature": return "Only a mature tree can yield timber."
	if tick >= END and action != "harvest": return "This season has ended. Restart the trial."
	if reserve < PRICE[action]: return "Not enough reserve."
	return ""

func _proposal(action: String, target: int, id: int) -> Dictionary:
	var reason := _error(action,target)
	if reason: return {"ok":false,"error":reason}
	return {"ok":true,"action":action,"target":target,"tick":tick,"revision":revision,
		"id":id,"cost":PRICE[action]}

func quote(action: String, target: int) -> Dictionary:
	_serial += 1
	var q := _proposal(action,target,_serial)
	_pending = q.duplicate(true) if q.ok else {}
	return q

func cancel() -> void:
	_pending = {}

func commit(q: Dictionary) -> Dictionary:
	var id: Variant = q.get("id")
	if not id is int: return {"ok":false,"error":"Missing command ID."}
	if _receipts.has(id):
		var past: Dictionary = _receipts[id]
		if not Same.same_data(q,past.request): return {"ok":false,"error":"Command ID reused."}
		return {"ok":true,"replay":true,"receipt":past.receipt.duplicate(true)}
	if not Same.same_data(q,_pending): return {"ok":false,"error":"Preview changed or cancelled."}
	cancel()
	var checked := _proposal(q.action,q.target,id)
	if not checked.ok: return checked
	if not Same.same_data(q,checked): return {"ok":false,"error":"The plot changed. Aim again."}
	# The detached owner publishes only after every check. No UI callbacks here.
	var before := reserve
	reserve -= checked.cost
	revision += 1
	match checked.action:
		"spring":
			opened = true
		"growth":
			boost = Spell.GROWTH
			ready = tick + Spell.DELAY.growth
		"harvest":
			# Fixed response from the absent material owner for one mature generation.
			harvest_id = checked.id
			for n in yield_count: loose.append("%d-%d" % [WILLOW,n+1])
	var seen := _event(checked.action,checked.target,checked.id)
	var receipt := {"id":checked.id,"tick":tick,"event":seen,"revision":revision,
		"before":before,"after":reserve,"cost":checked.cost,"pieces":loose.duplicate()}
	commands.append(checked)
	_receipts[id] = {"request":checked.duplicate(true),"receipt":receipt}
	return {"ok":true,"replay":false,"receipt":receipt.duplicate(true)}

func _event(kind: String, target: int, command_id: int) -> int:
	var id := events.size() + 1
	# Public geometry is kept separate from command and spending records.
	var view := {"kind":kind,"cm":GEOMETRY[target].duplicate(),"radius_cm":120 if target == SPRING else 85,
		"stage":stage(target) if target != SPRING else kind,"duration_ms":650,
		"intensity_bps":10000 if kind != "dry" else 0}
	events.append({"event":id,"tick":tick,"command":command_id,"target":target,"view":view})
	return id

func advance() -> void:
	if tick >= END: return
	tick += 1
	revision += 1
	released = mini(RELEASE,spring_left) if opened else 0
	spring_left -= released
	if released and spring_left == 0: _event("dry",SPRING,0)
	# Read old channel contents before replacing them. Only the last spill exits.
	var inputs := [released,transit[0],transit[1]]
	absorbed = 0
	for i in 3:
		var incoming: int = inputs[i] + surface[i]
		var soak := mini(incoming,mini(ABSORB[i],SOIL_CAP[i] - soil[i]))
		soil[i] += soak
		absorbed += soak
		surface[i] = mini(POOL_CAP[i],incoming - soak)
		var excess: int = incoming - soak - surface[i]
		if i < 2: transit[i] = excess
		else:
			overflow = excess
			escaped += excess
	# Root moisture drives both plots by the same rule. Water use here includes
	# evaporation, so the water comparison is independent of the harvest switch.
	for i in 2:
		var bed := 1 if i == 0 else 3
		if soil[bed] == 0: continue
		soil[bed] -= 1
		used += 1
		if i == 0 and (occupied or harvest_id): continue
		var tree := WILLOW if i == 0 else CONTROL
		var prior := stage(tree)
		if prior == "Mature": continue
		var extra := int(i == 0 and boost > 0)
		growth[i] = mini(MATURITY,growth[i] + 1 + extra)
		boost -= extra
		if stage(tree) != prior:
			_event("stage",tree,0)
			if stage(tree) == "Mature": boost = 0
	if tick % 4 == 0:
		for i: int in [0,2]:
			if surface[i] > 0: surface[i] -= 1
			elif soil[i] > 0: soil[i] -= 1
			else: continue
			used += 1
	if tick in DEADLINES: readings.append([soil[1],soil[3]])
	if OS.is_debug_build():
		var water_balanced := balanced()
		assert(water_balanced)

func snapshot() -> Dictionary:
	return {"tick":tick,"revision":revision,"opened":opened,"spring_left":spring_left,
		"surface":surface,"soil":soil,"transit":transit,"used":used,"escaped":escaped,
		"released":released,"absorbed":absorbed,"overflow":overflow,"growth":growth,
		"boost":boost,"reserve":reserve,"ready":ready,"loose":loose,"owned":owned,
		"events":events,"commands":commands,"receipts":_receipts,"harvest_id":harvest_id,
		"readings":readings}.duplicate(true)

# Trusted test tape only. Rebuild through the actual command boundary. Neither
# balances nor receipts are accepted as inputs. UI gestures are discarded.
func tape() -> Dictionary:
	return {"fixture":"M2.grove.1","tick":tick,"commands":commands.duplicate(true),
		"issued":_serial,"digest":var_to_str([snapshot(),_serial]).sha256_text()}

func replay(data: Dictionary) -> RefCounted:
	if data.get("fixture") != "M2.grove.1" or not data.get("tick") is int: return null
	if not data.get("issued") is int or data.issued < 0 or data.issued > 1000000: return null
	if data.tick < 0 or data.tick > END or not data.get("commands") is Array: return null
	var next: RefCounted = get_script().new()
	for q: Variant in data.commands:
		if not q is Dictionary or not q.get("tick") is int or q.tick < next.tick or q.tick > data.tick: return null
		if not q.get("id") is int or q.id <= next._serial: return null
		if not q.get("action") is String or not q.get("target") is int: return null
		while next.tick < q.tick: next.advance()
		next._serial = q.id - 1 # Cancelled previews consume numbers but own no state.
		var preview: Dictionary = next.quote(q.action,q.target)
		if not Same.same_data(q,preview) or not next.commit(preview).ok: return null
	while next.tick < data.tick: next.advance()
	if data.issued < next._serial: return null
	next._serial = data.issued
	if data.get("digest") != var_to_str([next.snapshot(),next._serial]).sha256_text(): return null
	return next
