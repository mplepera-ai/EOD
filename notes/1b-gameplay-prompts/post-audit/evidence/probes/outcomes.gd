extends SceneTree
## Harvest and focus outcomes for one route.  args: <profile> <route...>
## route tokens: silence | rain:<plot>@<tick> | sign@<tick> | grow:<plot>@<tick>
const Island = preload("res://app/gameplay/starting_island.gd")
func make(profile: String):
	var c := Callable(Island, "create")
	var flags := [true, true, true, true, profile == "focus"]
	if profile == "rain": flags = []
	var s = c.callv(flags.slice(0, mini(flags.size(), c.get_argument_count())))
	var a := Callable(s, "awaken")
	assert(a.callv([profile] if a.get_argument_count() > 0 else []))
	return s
func _initialize() -> void:
	var args: Array = OS.get_cmdline_user_args()
	var profile: String = args[0].split(":")[0]
	var end_tick: int = 108 if profile in ["drought", "focus"] else 72
	if ":" in args[0]: end_tick = int(args[0].split(":")[1])
	for route: String in args.slice(1):
		var s = make(profile)
		var cmds := []
		if route != "silence":
			for tok: String in route.split("+"):
				var parts := tok.split("@")
				var kind := parts[0]
				cmds.append({"kind": kind, "tick": int(parts[1])})
		cmds.sort_custom(func(x, y): return x.tick < y.tick)
		var log := []
		var harvest := {}
		var focus_tick := -1
		for t in range(1, end_tick + 1):
			for c in cmds:
				if c.tick == t - 1:
					var res: Dictionary
					if c.kind.begins_with("rain:"): res = s.cast_power(s.preview_power("rain", int(c.kind.split(":")[1])))
					elif c.kind.begins_with("grow:"): res = s.cast_power(s.preview_power("growth", int(c.kind.split(":")[1])))
					elif c.kind == "sign": res = s.cast_power(s.preview_power("sign", {"x_cm": -2500, "z_cm": -1550}))
					log.append([c.kind, c.tick, res.get("ok", false), res.get("error", "")])
			if not s.advance_time(1):
				log.append(["advance_failed", t])
				break
			var w: Dictionary = s.snapshot().world
			if w.spell.has("response") and not w.spell.response.harvest.is_empty() and harvest.is_empty(): harvest = w.spell.response.harvest.duplicate(true)
			if w.spell.has("sacred") and w.spell.sacred.object and focus_tick < 0: focus_tick = w.tick
		var snap: Dictionary = s.snapshot()
		var w2: Dictionary = snap.world
		var alive := 0
		for c in w2.spell.cells: if c.state != "damaged": alive += 1
		var built := {}
		for e in snap.ledger.events:
			if e.event_type == "human.focus_built": built = {"event": e.event_id, "tick": e.tick, "actors": e.actors, "claim": e.facts.claim, "origin": e.facts.origin, "object": e.targets}
		var claims := []
		for e in snap.ledger.events:
			if e.event_type == "human.claim_shared": claims.append([e.event_id, e.tick, e.actors[0], e.targets[0], e.facts.get("origin"), e.facts.get("tone")])
		print("OUT ", JSON.stringify({"profile": profile, "route": route, "cmds": log, "harvest": harvest,
			"alive_end": alive, "tick_end": w2.tick, "reserve_end": w2.spell.divine.reserve, "focus_tick": focus_tick,
			"built": built, "claims": claims.slice(0, 8), "claim_count": claims.size(), "events": snap.ledger.events.size()}))
	print("OUT_DONE")
	quit(0)
