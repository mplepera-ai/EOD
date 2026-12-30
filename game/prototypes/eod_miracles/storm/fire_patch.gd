extends RefCounted
## M3 only. A detached 9 × 5 grass fire. No world, stock, work or save authority.
const Spell = preload("res://simulation/environment/dry_spell.gd")
const NamedRng = preload("res://core/rng/named_rng.gd")
const Strict = preload("res://persistence/snapshots/meaning_validation.gd")
const WIDTH := 9
const COUNT := 45
const START := 21
const HOUSE := 25
const ROCK := 31
const WET := 10
const DAMP := 13
const END := 16
const DIRECTIONS := {"N":Vector2i.UP,"E":Vector2i.RIGHT,"S":Vector2i.DOWN,"W":Vector2i.LEFT}
const COST := {"spark":1,"extinguish":1,"gust":1,"lightning":2,"rain":Spell.COST.rain}
const DELAY := {"spark":2,"extinguish":2,"gust":3,"lightning":4,"rain":Spell.DELAY.rain}
const CROSS := [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
const DEFAULT_SEED := 63
var tick := 0
var revision := 0
var reserve: int = Spell.POWER_RESERVE
var ready := {}
var wind := "E"
var gust_left := 0
var _gust_event := 0
var heat := 0
var fuel: Array[int] = []
var moisture: Array[int] = []
var fire: Array[int] = [] # current ignition event, zero for unlit
var events: Array[Dictionary] = []
var commands: Array[Dictionary] = []
var rolls: Array[Dictionary] = []
var _receipts := {}
var _rng: NamedRng
var _seed: int
var _serial := 0
var _pending := {}

func _init(wet_start := false, seed_value := DEFAULT_SEED) -> void:
	_seed = seed_value
	_rng = NamedRng.new(_seed)
	for action: String in COST: ready[action] = 0
	for i in COUNT:
		fuel.append(0 if i in [5,HOUSE,ROCK,44] else 3)
		var wet := i in [0,1,9,WET,18] or (wet_start and i == START)
		moisture.append(85 if wet else 45 if i in [2,11,DAMP,19,27,35,43] else 10)
		fire.append(0)

static func xy(i: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(i % WIDTH, i / WIDTH)

static func cell(p: Vector2i) -> int:
	if p.x < 0 or p.x >= WIDTH or p.y < 0 or p.y >= 5: return -1
	return p.y * WIDTH + p.x

func chance(i: int) -> int:
	if i < 0 or i >= COUNT or fuel[i] <= 0 or moisture[i] >= 70 or fire[i]: return 0
	return 100 if moisture[i] <= 20 else 50

func area(action: String, target: int) -> Array[int]:
	var cells: Array[int] = []
	if target < 0 or target >= COUNT: return cells
	for i in COUNT:
		var d := (xy(i) - xy(target)).abs()
		if action == "gust" or i == target or (action == "rain" and maxi(d.x,d.y) <= 1) \
				or (action == "extinguish" and d.x + d.y == 1):
			cells.append(i)
	return cells

func _deny(reason: String) -> Dictionary:
	return {"ok":false,"error":reason}

func _evaluate(action: String, target: int, direction: String) -> Dictionary:
	if not COST.has(action): return _deny("Unknown power")
	if target < 0 or target >= COUNT: return _deny("Outside the patch")
	if not DIRECTIONS.has(direction): return _deny("Choose a wind direction")
	if tick >= END: return _deny("Trial finished")
	if reserve < COST[action]: return _deny("Not enough reserve")
	if tick < ready[action]: return _deny("Ready on tick %d" % ready[action])
	var cells := area(action,target)
	var percent := 100
	if action in ["spark","lightning"]:
		if target == HOUSE: return _deny("Protected cottage")
		if not fuel[target]: return _deny("No fuel here")
		if fire[target]: return _deny("Already burning")
		percent = chance(target)
		if not percent: return _deny("Too wet to ignite")
	elif action == "extinguish":
		if not cells.any(func(i: int) -> bool: return fire[i] > 0):
			return _deny("Aim over active fire")
	elif action == "rain":
		if cells.all(func(i: int) -> bool: return moisture[i] >= 90):
			return _deny("Already saturated")
	elif action == "gust" and direction == wind:
		return _deny("Wind already blows that way")
	return {"ok":true,"action":action,"id":_serial,"cell":target,"tick":tick,
		"cost":COST[action],"direction":direction,"revision":revision,"area":cells,"chance":percent}

func quote(action: String, target: int, direction := "N") -> Dictionary:
	_serial += 1
	_pending = _evaluate(action,target,direction)
	return _pending.duplicate(true)

func cancel() -> void:
	_pending = {}

func commit(q: Dictionary) -> Dictionary:
	if q.get("id") is int and _receipts.has(q.id):
		var past: Dictionary = _receipts[q.id]
		if not Strict.same_data(q,past.quote): return _deny("Command conflict")
		return {"ok":true,"replay":true,"receipt":past.duplicate(true)}
	if not _pending.get("ok",false) or not Strict.same_data(q,_pending):
		return _deny("Aim again")
	cancel()
	if not Strict.same_data(q,_evaluate(q.action,q.cell,q.direction)): return _deny("Conditions changed")
	commands.append(q.duplicate(true))
	revision += 1
	reserve -= q.cost
	ready[q.action] = tick + DELAY[q.action]
	var first := events.size() + 1
	var effect := 0
	match q.action:
		"spark","lightning":
			var bolt: bool = q.action == "lightning"
			var flash := _emit(q.cell,"bolt" if bolt else "sparks",0,q.id,100 if bolt else 45)
			if _passes("m3.ignition",q.cell,q.cell,q.chance):
				_light(q.cell,flash)
				effect = 1
		"gust":
			wind = q.direction
			gust_left = 3
			_gust_event = _emit(22,"wind",0,q.id,75)
		"rain","extinguish":
			for i: int in q.area:
				moisture[i] = maxi(moisture[i],90 if q.action == "rain" else 75)
				var parent := fire[i]
				if parent: effect += 1
				fire[i] = 0
				_emit(i,"shower" if q.action == "rain" else "mist",parent,q.id,80)
	var result := {"quote":q.duplicate(true),"before":reserve + q.cost,"after":reserve,
		"first":first,"last":events.size(),"fires_changed":effect}
	_receipts[q.id] = result
	return {"ok":true,"replay":false,"receipt":result.duplicate(true)}

func _emit(i: int, stage: String, parent: int, command: int, intensity: int) -> int:
	# Only the view is offered to graphics and observers. One sample per affected tile.
	var view := {"tick":tick,"stage":stage,"x_cm":xy(i).x*100+50,"z_cm":xy(i).y*100+50,
		"radius_cm":500 if stage == "wind" else 50,"intensity_pct":intensity,
		"duration_ticks":3 if stage == "wind" else 1,"wind":wind}
	var id := events.size()+1
	events.append({"id":id,"cell":i,"parent":parent,"command":command,"view":view,
		"wind_event":_gust_event if stage == "flame" else 0})
	return id

func _light(i: int, parent: int) -> void:
	fire[i] = _emit(i,"flame",parent,0,100)

func _passes(stream: String, source: int, target: int, percent: int) -> bool:
	if percent <= 0 or percent >= 100: return percent >= 100
	var value := _rng.draw(stream) % 100
	rolls.append({"tick":tick,"stream":stream,"from":source,"to":target,"percent":percent,"roll":value})
	return value < percent

func fan(i: int, direction: String) -> Dictionary:
	var d: Vector2i = DIRECTIONS[direction]
	var side := Vector2i(-d.y,d.x)
	var result := {}
	for offset in [-1,0,1]:
		var target := cell(xy(i) + d + side * offset)
		var percent := chance(target)
		if percent > 0: result[target] = percent if offset == 0 else percent * 15 / 100
	result.sort()
	return result

func advance() -> void:
	if tick >= END: return
	cancel()
	tick += 1
	revision += 1
	# Read the old fire mask throughout. First successful source wins each target.
	var spread := {}
	var exposed := 0
	for i in COUNT:
		if not fire[i]: continue
		if heat < 3 and not exposed and xy(i) - xy(HOUSE) in CROSS:
			exposed = fire[i]
		var targets := fan(i,wind)
		for target: int in targets:
			if not spread.has(target) and _passes("m3.spread",i,target,targets[target]):
				spread[target] = fire[i]
	if exposed:
		heat += 1
		_emit(HOUSE,"heat",exposed,0,heat * 30)
	for i in COUNT:
		if fire[i]:
			fuel[i] -= 1
			if fuel[i] == 0:
				_emit(i,"ash",fire[i],0,0)
				fire[i] = 0
			else:
				_emit(i,"flame",fire[i],0,fuel[i]*33)
		elif spread.has(i):
			_light(i,spread[i])
	if gust_left > 0:
		gust_left -= 1
		if not gust_left:
			wind = "E"
			_emit(22,"lull",_gust_event,0,20)
			_gust_event = 0

func snapshot() -> Dictionary:
	# Pending previews and their transient serial are deliberately outside committed state.
	return {"tick":tick,"revision":revision,"reserve":reserve,"ready":ready,"wind":wind,
		"gust_left":gust_left,"heat":heat,"fuel":fuel,"moisture":moisture,"fire":fire,
		"commands":commands,"receipts":_receipts,"events":events,"rolls":rolls,
		"seed":_seed,"rng":_rng.snapshot(),"gust_event":_gust_event}.duplicate(true)
