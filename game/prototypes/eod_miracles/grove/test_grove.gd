extends SceneTree
## M2 detached grove and harvest responses. No save slot, scene or game clock.
const Grove = preload("res://prototypes/eod_miracles/grove/grove_fixture.gd")

var checks := 0
var failures := 0
var report: Array = []

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	print("M2_GROVE detached water, reserve and B harvest fixtures")
	refusals()
	revalidate()
	compare_routes()
	deadlines()
	harvest()
	if OS.get_cmdline_user_args().size(): export_examples(OS.get_cmdline_user_args()[0])
	print("M2_GROVE checks=", checks, " failures=", failures)
	quit(int(failures > 0))

func state(g: RefCounted) -> Dictionary:
	return g.snapshot()

func denied(g: RefCounted, action: String, target: int, label: String) -> void:
	var before := state(g)
	var q: Dictionary = g.quote(action, target)
	check(not q.ok and not q.get("error", "").is_empty() and state(g) == before, label)

func rejected(g: RefCounted, q: Dictionary, label: String) -> void:
	var before := state(g)
	var result: Dictionary = g.commit(q)
	check(not result.ok and not result.get("error", "").is_empty() and state(g) == before, label)

func accepted(g: RefCounted, action: String, target: int, cost: int) -> Dictionary:
	var before := state(g)
	var reserve: int = g.reserve
	var q: Dictionary = g.quote(action, target)
	check(q.ok and q.action == action and q.target == target and q.cost == cost and q.tick == g.tick
		and q.revision == g.revision and state(g) == before, "pure quote for " + action)
	var result: Dictionary = g.commit(q)
	check(result.ok and not result.replay and g.reserve == reserve - cost, "first commit of " + action)
	if not result.ok: return q
	var receipt: Dictionary = result.receipt
	var event: Dictionary = g.events[-1]
	check(receipt.id == q.id and receipt.event == event.event and event.command == q.id
		and event.target == target and event.view.kind == action and receipt.pieces == g.loose
		and receipt.before == reserve and receipt.after == g.reserve, "linked receipt for " + action)
	var after := state(g)
	var again: Dictionary = g.commit(q.duplicate(true))
	check(again.ok and again.replay and again.receipt == receipt and state(g) == after,
		"same-tick replay of " + action)
	receipt.pieces.append("forged")
	check(state(g) == after, "receipt is a detached value for " + action)
	var changed := q.duplicate(true)
	changed.target = 501
	rejected(g, changed, "same ID with altered target for " + action)
	return q

func refusals() -> void:
	var g := Grove.new()
	check(g.reserve == 5 and g.owned.size() == 2 and g.owned[0] != g.owned[1]
		and g.loose.is_empty() and not g.opened and g.spring_left == 47, "initial stock and source")
	denied(g, "spring", 304, "tree cannot serve as spring")
	denied(g, "growth", 304, "roots still dry")
	denied(g, "growth", 305, "dry control")
	denied(g, "growth", 501, "structure")
	denied(g, "harvest", 304, "immature sapling")
	denied(g, "harvest", 305, "control cannot supply stock")
	denied(g, "unknown", 701, "unsupported action")
	g.reserve = 1
	denied(g, "spring", 701, "insufficient reserve")
	var wet := Grove.new()
	accepted(wet, "spring", 701, 2)
	denied(wet, "spring", 701, "spring already open")
	for i in 3: wet.advance()
	denied(wet, "growth", 305, "no growth across the dry boundary")
	denied(wet, "growth", 501, "no planting on the structure")
	wet.occupied = true
	denied(wet, "growth", 304, "occupied root plot")
	wet.occupied = false
	wet.reserve = 0
	denied(wet, "growth", 304, "growth unaffordable")

func revalidate() -> void:
	var changes := {"id":-1, "action":"growth", "target":501, "revision":-1, "tick":1, "cost":0}
	for key in changes:
		var g := Grove.new()
		var q: Dictionary = g.quote("spring", 701)
		q[key] = changes[key]
		rejected(g, q, "edited " + key)
	var g := Grove.new()
	var q: Dictionary = g.quote("spring", 701)
	g.cancel()
	rejected(g, q, "cancelled quote")
	q = g.quote("spring", 701)
	g.advance()
	rejected(g, q, "old tick")
	q = g.quote("spring", 701)
	g.revision += 1
	rejected(g, q, "stale world revision")
	q = g.quote("spring", 701)
	g.reserve = 0
	rejected(g, q, "reserve changed before commit")
	g = Grove.new()
	accepted(g, "spring", 701, 2)
	for i in 3: g.advance()
	q = g.quote("growth", 304)
	g.occupied = true
	rejected(g, q, "plot occupied after aim")

# Count physical stores once. Channel arrivals and release rates are flows, never extra stock.
func water(g: RefCounted) -> int:
	var total: int = g.spring_left + g.used + g.escaped
	for pool in [g.soil, g.surface, g.transit]:
		for litres in pool:
			if not litres is int or litres < 0:
				return -1
			total += litres
	return total

func stage_for(points: int) -> String:
	if points < 3: return "Sapling"
	if points < 7: return "Leafing"
	if points < 12: return "Young"
	return "Mature"

func compare_routes() -> void:
	var quiet := Grove.new()
	var wet := Grove.new()
	var fast := Grove.new()
	var stock := quiet.owned.duplicate(true)
	accepted(wet, "spring", 701, 2)
	var spring := accepted(fast, "spring", 701, 2)
	check(water(fast) == 47 and fast.spring_left == 47 and fast.tick == 0,
		"opening does not immediately emit water")
	var first_mature := [-1, -1]
	var routes := [wet, fast]
	record(wet,fast)
	for t in range(1, Grove.END + 1):
		quiet.advance()
		check(water(quiet) == 47 and quiet.spring_left == 47 and quiet.growth == [0, 0]
			and quiet.reserve == 5 and quiet.owned == stock and quiet.loose.is_empty(), "unassisted t%d" % t)
		for index in routes.size():
			var g: RefCounted = routes[index]
			var old_used: int = g.used
			var old_escaped: int = g.escaped
			var old_points: int = g.growth[0]
			var active: bool = g.boost > 0
			# Derive each reach's available volume from the previous boundary only.
			var release := mini(4, g.spring_left)
			var head: int = g.soil[0] + g.surface[0] + release
			var roots: int = g.soil[1] + g.surface[1] + g.transit[0]
			var edge: int = g.soil[2] + g.surface[2] + g.transit[1]
			var dew := int(t % 4 == 0)
			var draw := int(roots > 0)
			g.advance()
			var at := " route %d t%d" % [index, t]
			check(g.tick == t and g.spring_left == maxi(0, 47 - t * 4)
				and water(g) == 47 and g.balanced(), "independent mass accounting" + at)
			check(g.released == release and g.escaped - old_escaped == g.overflow and g.overflow >= 0,
				"only terminal overflow exits" + at)
			check(head == g.soil[0] + g.surface[0] + g.transit[0] + dew * int(head > 0)
				and roots == g.soil[1] + g.surface[1] + g.transit[1] + draw
				and edge == g.soil[2] + g.surface[2] + g.overflow + dew * int(edge > 0),
				"one-tick flow across each boundary" + at)
			check(g.used - old_used == draw + dew * (int(head > 0) + int(edge > 0)),
				"root use plus periodic bank evaporation" + at)
			check(g.soil[3] == 0 and g.growth[1] == 0 and g.stage(305) == "Sapling",
				"dry control isolated" + at)
			check(g.owned == stock and g.loose.is_empty(), "no harvest from growth" + at)
			check(g.growth[0] == mini(12, old_points + draw * (2 if active else 1))
				and g.stage() == stage_for(g.growth[0]), "wet ticks and stage thresholds" + at)
			if t == 1:
				check(g.soil[1] == 0 and g.transit[0] > 0 and g.transit[1] == 0 and g.escaped == 0,
					"first hop still in flight" + at)
			if t < 3:
				check(g.soil[2] == 0 and g.escaped == 0, "no instant downstream arrival" + at)
			if g.stage() == "Mature" and first_mature[index] == -1:
				first_mature[index] = t
		if t == 3:
			var points: int = fast.growth[0]
			accepted(fast, "growth", 304, 1)
			check(fast.boost == 3 and fast.growth[0] == points and fast.loose.is_empty(),
				"boost waits for wet ticks")
			denied(fast, "growth", 304, "cannot stack boosts")
		if t == 6:
			check(fast.boost == 0 and fast.growth[0] == wet.growth[0] + 3, "three accelerated ticks")
		check(fast.water() == wet.water(), "growth cannot alter the water budget")
		record(wet,fast)
		if t in [3, 6, 11, 12, Grove.END]:
			print("M2_WATER tick=", t, " left=", fast.spring_left, " surface=", fast.surface,
				" transit=", fast.transit, " soil=", fast.soil, " used=", fast.used,
				" escaped=", fast.escaped, " growth=", fast.growth, " spring_only=", wet.growth)
	check(first_mature[1] > 3 and first_mature[1] < first_mature[0], "earlier maturity, both routes viable")
	check(first_mature == [13,10],"expected maturity ticks")
	check(wet.reserve == 3 and fast.reserve == 2 and fast.escaped > 0 and fast.transit == [0, 0],
		"finite water and final prices")
	denied(fast, "spring", 701, "no refilling an exhausted source")
	denied(fast, "growth", 304, "no growth beyond maturity")
	var end := state(fast)
	fast.advance()
	check(state(fast) == end, "season stops without phantom water or ticks")
	check(fast.commit(spring).get("replay", false) and state(fast) == end, "late spring retry")
	print("M2_MATURE spring_only=", first_mature[0], " accelerated=", first_mature[1])

func harvest() -> void:
	var g := Grove.new()
	var stock := g.owned.duplicate(true)
	accepted(g, "spring", 701, 2)
	for i in 3: g.advance()
	accepted(g, "growth", 304, 1)
	for i in 3: g.advance()
	accepted(g, "growth", 304, 1)
	for i in 16: g.advance()
	check(g.stage() == "Mature" and g.loose.is_empty() and g.owned == stock,
		"repeated growth never supplies timber")
	var q: Dictionary = g.quote("harvest", 304)
	g.owner_online = false
	rejected(g, q, "missing B response at commit")
	denied(g, "harvest", 304, "no owner, no harvest")
	g.owner_online = true
	var receipt := accepted(g, "harvest", 304, 0)
	var distinct := {}
	for log_id in g.loose:
		distinct[log_id] = true
	check(g.stage() == "Stump" and g.loose.size() == 3 and distinct.size() == 3
		and not distinct.has(stock[0]) and not distinct.has(stock[1]) and g.owned == stock,
		"three unique loose units with original household stock intact")
	denied(g, "harvest", 304, "no second harvest")
	denied(g, "growth", 304, "no boost on a stump")
	g.advance()
	var end := state(g)
	check(g.commit(receipt).get("replay", false) and state(g) == end
		and water(g) == 47 and g.loose.size() == 3, "late receipt replay adds nothing")
	print("M2_HARVEST owned=", g.owned, " loose=", g.loose, " stage=", g.stage())
	# Simulate removal for transport. Custody cannot resurrect the tree.
	g.loose.clear()
	check(g.stage() == "Stump" and g.harvest_id == receipt.id, "spent generation stays spent")
	denied(g, "harvest", 304, "no second harvest after mock removal")

func deadlines() -> void:
	var g := Grove.new()
	var dry := Grove.new()
	accepted(g, "spring", 701, 2)
	for i in range(1,37):
		g.advance()
		dry.advance()
		if i == 12:
			check(g.growth[0] == 11 and g.soil[1] > 0, "one point before maturity")
			denied(g,"growth",304,"no charge for an ineffective boost")
		if i == 20: check(g.trips() == [0,5], "finite supply prevents five shortfalls")
	check(g.readings == [[2,0],[6,0],[8,0],[8,0],[4,0],[0,0]],"water measured after each deposit and loss")
	check(g.trips() == [1,6] and dry.trips() == [6,6], "demand returns after depletion")
	check(g.used == 38 and g.escaped == 9 and g.transit == [0,0] and g.balanced(), "source reconciled exactly")
	print("M2_TRIPS estimate only, ticks=", Grove.DEADLINES," wet/dry L=",g.readings,
		" unmet=",g.trips()," no spring=",dry.trips())
	var blocked := Grove.new()
	accepted(blocked,"spring",701,2)
	for i in 10: blocked.advance()
	accepted(blocked,"growth",304,1)
	blocked.occupied = true
	for i in 8: blocked.advance()
	check(blocked.growth == [9,0] and blocked.stage() == "Young" and blocked.loose.is_empty(),
		"structure cannot mature through a pending boost")
	denied(blocked,"harvest",304,"blocked mature footprint")

func record(natural: RefCounted, fast: RefCounted) -> void:
	var w: Dictionary = fast.water()
	report.append([fast.tick,fast.released,fast.absorbed,fast.overflow,w.source,w.surface,
		w.flow,w.soil,w.used,w.out,fast.soil[1],fast.soil[3],natural.growth[0],fast.growth[0],
		fast.growth[1],natural.stage(),fast.stage(),fast.loose.size(),fast.owned.size()])

func export_examples(folder: String) -> void:
	var file := FileAccess.open(folder.path_join("water.csv"),FileAccess.WRITE)
	check(file != null,"open water report")
	if file == null: return
	file.store_line("tick,release_L,infiltration_L,spill_L,source_L,surface_L,transit_L,soil_L,used_L,escaped_L,willow_soil_L,dry_soil_L,natural_points,boosted_points,dry_points,natural_stage,boosted_stage,loose,household")
	for row: Array in report:
		file.store_csv_line(PackedStringArray(row.map(func(v: Variant): return str(v))))
	file.close()
	var g := Grove.new()
	for i in 11:
		if i > 0: g.advance()
		if i in [0,3,10]:
			var q := g.quote({0:"spring",3:"growth",10:"harvest"}[i],701 if i == 0 else 304)
			check(g.commit(q).ok, "example request")
	var samples := {"fixture":"detached M2, local X/Z cm, whole litres", "commands":g.commands,
		"receipts":[], "events":g.events,"loose":g.loose,"owned":g.owned}
	for cmd: Dictionary in g.commands: samples.receipts.append(g.commit(cmd).receipt)
	file = FileAccess.open(folder.path_join("exchange.json"),FileAccess.WRITE)
	check(file != null,"open exchange report")
	if file == null: return
	file.store_line(JSON.stringify(samples,"  "))
	file.close()
