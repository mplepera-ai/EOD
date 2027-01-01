extends SceneTree
## Ordered M3 traces and sample exports. Each process owns its fixture and RNG.
const Patch = preload("res://prototypes/eod_miracles/storm/fire_patch.gd")
const Rules = preload("res://domain/humans/meaning_rules.gd")
const Strict = preload("res://persistence/snapshots/meaning_validation.gd")
const ROUTES := ["dry","wet","crosswind","no_fuel","rain_after","failed_cast","lightning",
	"suppression","damp","damp_bolt","edge","quiet"]
var checks := 0
var failures := 0
var folder := ""
var samples := {}
var traces := {}
var rows := PackedStringArray(["route,tick,wind,remaining_gust,reserve,lit,spent_fuel,cottage_heat,events,draws,accepted"])

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		if failures < 8: print("FAIL ",label)
		failures += 1

func act(g: Patch, action: String, target: int, accept := true) -> void:
	var q := g.quote(action,target)
	var result := g.commit(q)
	check(q.ok == accept and result.ok == accept,"cast %s at %d" % [action,target])

func inputs(g: Patch, route: String) -> void:
	if g.tick == 0:
		match route:
			"wet": act(g,"spark",Patch.START,false)
			"no_fuel": act(g,"lightning",Patch.ROCK,false)
			"failed_cast":
				var q := g.quote("lightning",Patch.START)
				q.cost = 1
				check(not g.commit(q).ok,"price substitution")
				g.cancel()
			"crosswind":
				act(g,"spark",Patch.START)
				act(g,"gust",Patch.START)
			"lightning": act(g,"lightning",Patch.START)
			"damp": act(g,"spark",Patch.DAMP)
			"damp_bolt": act(g,"lightning",Patch.DAMP)
			"edge": act(g,"spark",8)
			"quiet": pass
			_: act(g,"spark",Patch.START)
	if g.tick == 1:
		if route == "rain_after": act(g,"rain",Patch.START)
		if route == "suppression": act(g,"extinguish",Patch.START)

func observe(view: Dictionary, pos: Vector2i, outside: bool) -> Dictionary:
	# Synthetic sight test only. Horizon of 400 cm, opaque walls, no memory.
	var dist := absi(pos.x-view.x_cm) + absi(pos.y-view.z_cm)
	var visible := outside and dist < 400
	var keys := ["stage","x_cm","z_cm","intensity_pct"] if visible else []
	var data := Rules.perceive(view,{"visibility_bps":10000 if visible else 0,
		"attention_bps":8000,"distance_quality_bps":maxi(0,10000-dist*25),"perceivable_fact_keys":keys})
	check(data.ok,"perception schema")
	check((data.quality_bps > 0) == visible and data.perceived_facts.is_empty() != visible,"sight filter")
	return data

func expose(g: Patch, route: String) -> void:
	var cues := []
	for event: Dictionary in g.events:
		var v: Dictionary = event.view
		if v.stage == "flame" and event.cell not in [Patch.START,24,Patch.DAMP]: continue
		if v.stage == "ash" and event.cell != Patch.START: continue
		check(v.size() == 8 and v.has_all(["stage","tick","x_cm","z_cm","wind","radius_cm",
			"duration_ticks","intensity_pct"]),"visible fields")
		cues.append({"graphics":v,"outdoors":observe(v,Vector2i(550,350),true),
			"indoors":observe(v,Vector2i(550,350),false),"distant":observe(v,Vector2i(-500,100),true)})
	samples[route] = cues

func run(route: String, rate: int, seed_value: int, export_data: bool) -> Dictionary:
	var g := Patch.new(route == "wet",seed_value)
	var initial := g.fuel.reduce(func(a: int,b: int) -> int: return a+b,0) as int
	var spent := 0
	var previous := 0
	var hashes := []
	inputs(g,route)
	for frame in range(0,Patch.END+1,rate):
		# All scripted intents are dispatched on whole ticks even in a four-tick batch.
		for step in rate:
			if frame+step > Patch.END: break
			if frame+step:
				g.advance()
				spent += previous
				inputs(g,route)
			previous = Patch.COUNT - g.fire.count(0)
			var remaining := g.fuel.reduce(func(a: int,b: int) -> int: return a+b,0) as int
			check(remaining + spent == initial,route+" fuel accounting")
			check(g.tick == frame+step,route+" tick boundary")
			hashes.append(var_to_str(g.snapshot()).sha256_text())
			if export_data:
				rows.append("%s,%d,%s,%d,%d,%d,%d,%d,%d,%d,%d" % [route,g.tick,g.wind,g.gust_left,
					g.reserve,previous,spent,g.heat,g.events.size(),g.rolls.size(),g.commands.size()])
	if route in ["wet","no_fuel","failed_cast","quiet"]:
		check(g.events.is_empty() and g.reserve == 5 and not spent and g.snapshot().rng.is_empty(),route+" inert")
	if route in ["dry","lightning"]: check(g.heat == 3,route+" sustained heat")
	if route in ["suppression","rain_after"]: check(not g.heat and spent == 1,route+" contained")
	if export_data:
		print(route," heat=",g.heat," spent=",spent," reserve=",g.reserve," events=",g.events.size(),
			" draws=",g.rolls.size()," digest=",hashes.back())
		expose(g,route)
		traces[route] = {"commands":g.commands,"receipts":g.snapshot().receipts,
			"events":g.events,"rolls":g.rolls,"rng":var_to_str(g.snapshot().rng),"tick_sha256":hashes}
	return {"state":g.snapshot(),"ticks":hashes}

func write_file(name: String, data: String) -> void:
	var out := FileAccess.open(folder.path_join(name),FileAccess.WRITE)
	check(out != null,"file "+name)
	if out:
		out.store_string(data+"\n")
		out.close()

func _initialize() -> void:
	print("M3_ROUTES detached trial | synthetic wind, fire, walls and cottage | no work or belief")
	var args := OS.get_cmdline_user_args()
	if args.size(): folder = args[0]
	for seed_value in [Patch.DEFAULT_SEED,7,41,1901]:
		for route: String in ROUTES:
			var slow := run(route,1,seed_value,seed_value == Patch.DEFAULT_SEED)
			var fast := run(route,4,seed_value,false)
			check(Strict.same_data(slow,fast),route+" first mismatch in batch replay, seed "+str(seed_value))
	if folder:
		write_file("routes.csv","\n".join(rows))
		write_file("exposure.json",JSON.stringify(samples,"\t"))
		write_file("trace.json",JSON.stringify(traces))
	print("M3_ROUTES checks=",checks," failures=",failures)
	quit(int(failures > 0))
