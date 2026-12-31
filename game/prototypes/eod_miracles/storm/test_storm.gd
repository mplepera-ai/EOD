extends SceneTree
## Independent boundary, accounting and command checks for the isolated M3 patch.
const Patch = preload("res://prototypes/eod_miracles/storm/fire_patch.gd")
const PRICES := {"spark":1, "lightning":2, "extinguish":1, "gust":1, "rain":2}
const DELAYS := {"spark":2, "lightning":4, "extinguish":2, "gust":3, "rain":6}
const WIND := {"E":Vector2i.RIGHT, "W":Vector2i.LEFT, "N":Vector2i.UP, "S":Vector2i.DOWN}
const STAGES := ["sparks","bolt","flame","ash","heat","wind","lull","mist","shower"]
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 12: print("FAIL ", label)

func _initialize() -> void:
	print("M3_STORM detached grass, trial reserve and cottage proxy")
	refusals()
	controls()
	uncertainty()
	boundaries()
	print("M3_STORM checks=", checks, " failures=", failures)
	quit(int(failures > 0))

func point(cell: int) -> Vector2i:
	return Vector2i(cell % 9, floori(cell / 9.0))

func footprint(action: String, cell: int) -> Array[int]:
	var ids: Array[int] = []
	for i in 45:
		var d := (point(i) - point(cell)).abs()
		if i == cell or action == "gust" or (action == "rain" and maxi(d.x, d.y) <= 1) \
				or (action == "extinguish" and d.x + d.y <= 1):
			ids.append(i)
	return ids

func denied(g: RefCounted, action: String, cell: int, direction := "N") -> void:
	var before: Dictionary = g.snapshot()
	var q: Dictionary = g.quote(action, cell, direction)
	var label := "denied %s at %d t%d" % [action, cell, g.tick]
	check(not q.ok and not q.get("error", "").is_empty() and g.snapshot() == before, label)
	check(not g.commit(q).ok and g.snapshot() == before, "no publication on " + label)

func rejected(g: RefCounted, q: Dictionary, label: String) -> void:
	var before: Dictionary = g.snapshot()
	var reply: Dictionary = g.commit(q)
	check(not reply.ok and not reply.get("error", "").is_empty() and g.snapshot() == before, label)

func cast(g: RefCounted, action: String, cell: int, direction := "N") -> Dictionary:
	var before: Dictionary = g.snapshot()
	var budget: int = g.reserve
	var count: int = g.commands.size()
	var q: Dictionary = g.quote(action, cell, direction)
	check(q.ok and q.cost == PRICES[action] and q.action == action and q.cell == cell
		and q.tick == g.tick and q.revision == g.revision and g.snapshot() == before, "pure " + action)
	if not q.ok: return {}
	var area: Array = q.area.duplicate()
	area.sort()
	check(area == footprint(action, cell), "clipped " + action + " at " + str(cell))
	var result: Dictionary = g.commit(q)
	check(result.ok and not result.replay and g.reserve == budget - PRICES[action]
		and g.commands.size() == count + 1, "single debit for " + action)
	if not result.ok: return {}
	var after: Dictionary = g.snapshot()
	var r: Dictionary = result.receipt
	check(r.quote == q and r.before == budget and r.after == g.reserve
		and r.first == before.events.size()+1 and r.last == g.events.size() and r.first <= r.last
		and g.ready[action] == g.tick + DELAYS[action], "receipt bounds and cooldown")
	if action in ["extinguish","rain"]:
		var affected := 0
		var clipped := true
		for i in 45:
			if i in area:
				if before.fire[i] > 0: affected += 1
				if g.fire[i] or g.moisture[i] < 70: clipped = false
			elif g.fire[i] != before.fire[i] or g.moisture[i] != before.moisture[i]:
				clipped = false
		check(clipped and affected == r.fires_changed and g.fuel == before.fuel,
			"only covered cells suppressed, fuel unchanged")
	r.quote.area.clear()
	check(g.snapshot() == after, "returned receipt detached")
	var again: Dictionary = g.commit(q.duplicate(true))
	check(again.ok and again.replay and again.receipt == after.receipts[q.id] and g.snapshot() == after,
		"exact retry of " + action)
	var changed := q.duplicate(true)
	changed.cost = 0
	rejected(g, changed, "cannot reuse accepted ID with a new cost")
	return q

func refusals() -> void:
	for action: String in ["spark", "lightning"]:
		var g := Patch.new()
		for cell: int in [-1, 45, Patch.HOUSE, Patch.ROCK, Patch.WET]:
			denied(g, action, cell)
		denied(Patch.new(true), action, Patch.START)
		g.reserve = 0
		denied(g, action, Patch.START)
	denied(Patch.new(), "unknown", Patch.START)
	denied(Patch.new(), "extinguish", Patch.START)
	denied(Patch.new(), "gust", Patch.START, "SE")
	denied(Patch.new(), "gust", Patch.START, "E")
	var soaked := Patch.new()
	cast(soaked, "rain", Patch.START)
	for i in 6: soaked.advance()
	denied(soaked, "rain", Patch.START)
	var changes := {"id":-1, "cost":0, "tick":1, "revision":-1, "action":"lightning",
		"cell":Patch.HOUSE, "area":[-1], "chance":0, "work":1}
	for key in changes:
		var g := Patch.new()
		var q: Dictionary = g.quote("spark", Patch.START)
		q[key] = changes[key]
		rejected(g, q, "tampered " + key)
	var g := Patch.new()
	var original := g.quote("spark",Patch.START)
	original.cost = true
	rejected(g,original,"strict bool substitution")
	var stale := g.quote("spark",Patch.START)
	g.quote("lightning",Patch.START)
	rejected(g,stale,"superseded aim")
	var q: Dictionary = g.quote("gust", Patch.START, "N")
	q.direction = "S"
	rejected(g, q, "gust direction changed")
	q = g.quote("spark", Patch.START)
	g.cancel()
	rejected(g, q, "cancel")
	q = g.quote("spark", Patch.START)
	g.advance()
	rejected(g, q, "intervening tick")
	q = g.quote("spark", Patch.START)
	g.revision += 1
	rejected(g, q, "intervening revision")
	q = g.quote("spark", Patch.START)
	g.reserve = 0
	rejected(g, q, "intervening spend")
	g = Patch.new()
	q = g.quote("spark", Patch.START)
	g.moisture[Patch.START] = 70
	rejected(g, q, "target now wet")
	g = Patch.new()
	q = g.quote("spark", Patch.START)
	g.fuel[Patch.START] = 0
	rejected(g, q, "fuel gone")

# Check independent geometric reachability. Never infer adjacency from a flat index delta.
func step(g: RefCounted) -> void:
	var fire: Array = g.fire.duplicate()
	var fuel: Array = g.fuel.duplicate()
	var wind: Vector2i = WIND[g.wind]
	var heat: int = g.heat
	var exposed := false
	var reachable := {}
	for i in 45:
		if not fire[i]: continue
		var d := (point(i) - point(Patch.HOUSE)).abs()
		if d.x + d.y == 1: exposed = true
		for side in [-1, 0, 1]:
			reachable[point(i) + wind + Vector2i(-wind.y, wind.x)*side] = true
	g.advance()
	var support := true
	var bounded := true
	var accounted := true
	for i in 45:
		if g.fuel[i] != fuel[i] - int(fire[i] > 0): accounted = false
		if not g.fire[i]: continue
		if g.fuel[i] <= 0 or g.moisture[i] >= 70 or g.fire[i] > g.events.size(): support = false
		if not fire[i] and not reachable.has(point(i)): bounded = false
	var label := " t%d wind %s" % [g.tick, wind]
	check(g.fire.size() == 45 and g.fuel.size() == 45 and g.moisture.size() == 45
		and not g.fire[Patch.ROCK] and not g.fire[Patch.HOUSE] and support, "supported cells" + label)
	check(accounted, "only old flames consume one fuel" + label)
	check(bounded, "no wrapping or same-tick chain" + label)
	check(g.heat == mini(3, heat + int(exposed)), "cottage heat" + label)

func history(g: RefCounted) -> void:
	var data: Dictionary = g.snapshot()
	check(data.receipts.size() == g.commands.size(), "no receipts outside accepted commands")
	for cmd: Dictionary in g.commands:
		check(data.receipts[cmd.id].quote == cmd, "one receipt per cast")
		var receipt: Dictionary = data.receipts[cmd.id]
		check(receipt.size() == 6 and receipt.has_all(["quote","before","after","first","last","fires_changed"]),
			"cast only, no work or award")
	var prior := 0
	for i in g.events.size():
		var e: Dictionary = g.events[i]
		var v: Dictionary = e.view
		var p := point(e.cell)
		check(e.id == i+1 and 0 <= e.parent and e.parent < e.id
			and prior <= v.tick and v.tick <= g.tick, "forward event order")
		check(e.cell >= 0 and e.cell < 45 and v.x_cm == p.x*100+50 and v.z_cm == p.y*100+50
			and v.stage in STAGES and (v.stage != "heat" or e.cell == Patch.HOUSE), "bounded event")
		check(v.size() == 8 and not v.has("reserve") and not v.has("command")
			and v.radius_cm > 0 and v.duration_ticks > 0 and v.intensity_pct in range(101)
			and v.wind in WIND, "physical presentation only")
		if e.command:
			var r: Dictionary = data.receipts[e.command]
			check(r.first <= e.id and e.id <= r.last and e.cell in r.quote.area, "action inside footprint")
		prior = v.tick
		if v.stage == "lull" or e.wind_event:
			var origin: int = e.parent if v.stage == "lull" else e.wind_event
			check(origin > 0 and origin < e.id and g.events[origin-1].view.stage == "wind", "gust parent")

func controls() -> void:
	var east := Patch.new()
	var north := Patch.new()
	var rain := Patch.new()
	var stop := Patch.new()
	var bolt := Patch.new()
	var dry := cast(east, "spark", Patch.START)
	for g in [north, rain, stop]: cast(g, "spark", Patch.START)
	var lightning := cast(bolt, "lightning", Patch.START)
	check(dry.get("chance") == 100 and lightning.get("chance") == 100
		and east.fire[Patch.START] > 0 and bolt.fire[Patch.START] > 0, "certain dry ignition")
	cast(north, "gust", Patch.START, "N")
	cast(rain, "rain", Patch.START)
	cast(stop, "extinguish", Patch.START)
	check(rain.fire.count(0) == 45 and stop.fire.count(0) == 45, "immediate suppression")
	for t in range(1, Patch.END + 1):
		for g in [east, north, rain, stop, bolt]: step(g)
		check(north.wind == ("N" if t < 3 else "E") and north.gust_left == maxi(0, 3-t), "gust lifetime")
		check(rain.fire.count(0) == 45 and stop.fire.count(0) == 45 and rain.heat == 0
			and stop.heat == 0, "no ghost ignition or cottage exposure")
		if t == 1:
			check(east.fire[22] > 0 and east.fire[12] == 0 and north.fire[12] > 0
				and north.fire[22] == 0 and bolt.fire[22] > 0, "east and crosswind diverge")
	check(east.heat > 0 and east.reserve == 4 and bolt.reserve == 3 and rain.reserve == 2
		and stop.reserve == 3 and north.reserve == 3, "finite costs and hazard reduction")
	for g in [east, north, rain, stop, bolt]: history(g)
	var last := Patch.new()
	cast(last,"spark",24)
	step(last)
	cast(last,"extinguish",24)
	step(last)
	check(last.heat == 1,"extinguishing does not undo exposure")
	var exhausted := Patch.new()
	cast(exhausted,"spark",Patch.START)
	cast(exhausted,"lightning",8)
	cast(exhausted,"rain",Patch.START)
	for t in 6: exhausted.advance()
	for action: String in PRICES: denied(exhausted,action,Patch.DAMP)
	check(exhausted.reserve == 0,"no regeneration")
	history(exhausted)
	var final: Dictionary = east.snapshot()
	east.advance()
	check(east.snapshot() == final and east.commit(dry).get("replay", false)
		and east.snapshot() == final, "clock stop and late retry")
	print("M3_HEAT east=", east.heat, " north=", north.heat, " rain=", rain.heat,
		" extinguish=", stop.heat, " lightning=", bolt.heat)
	for action: String in ["spark", "lightning"]:
		var g := Patch.new()
		cast(g, action, Patch.START)
		var delay := 2 if action == "spark" else 4
		for t in delay:
			denied(g, action, Patch.DAMP)
			step(g)
		check(g.quote(action, Patch.DAMP).ok, action + " available after cooldown")

func uncertainty() -> void:
	var lit := 0
	for seed_value in range(1, 33):
		var g := Patch.new(false, seed_value)
		var q := cast(g, "spark", Patch.DAMP)
		check(q.get("chance") == 50 and g.rolls.size() == 1, "one uncertain ignition roll")
		var roll: Dictionary = g.rolls[0]
		check(roll.stream == "m3.ignition" and roll.percent == 50 and roll.roll >= 0
			and roll.roll < 100 and (g.fire[Patch.DAMP] > 0) == (roll.roll < 50),
			"published odds matched by actual ignition draw")
		var bolt := Patch.new(false, seed_value)
		var other := cast(bolt, "lightning", Patch.DAMP)
		check(other.get("chance") == 50 and bolt.rolls.size() == 1
			and (g.fire[Patch.DAMP] > 0) == (bolt.fire[Patch.DAMP] > 0), "matched ignition rule")
		lit += int(g.fire[Patch.DAMP] > 0)
	check(lit > 0 and lit < 32, "both uncertain outcomes seen")
	print("M3_DAMP 32 matched seeds | ignited=", lit, " missed=", 32-lit)

func boundaries() -> void:
	var runs := 0
	for cell in 45:
		var p := point(cell)
		if p.x not in [0, 8] and p.y not in [0, 4]: continue
		var rain := Patch.new()
		cast(rain, "rain", cell)
		for label: String in WIND:
			var g := Patch.new()
			if not g.quote("spark", cell).ok: continue
			cast(g, "spark", cell)
			if not g.fire[cell]: continue
			var stop := Patch.new()
			cast(stop, "spark", cell)
			cast(stop, "extinguish", cell)
			if label != "E": cast(g, "gust", cell, label)
			for i in 3: step(g)
			runs += 1
	check(runs >= 4, "boundary trials exercised")
	print("M3_EDGES boundary wind trials=", runs)
