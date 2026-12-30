extends SceneTree
## Run with assertions and an empty output directory. See notes/parallel/villagers.
const Playback = preload("playback.gd")
const Journeys = preload("journeys.gd")
const Routes = preload("routes.gd")
const Walker = preload("walker.gd")
const Island = Journeys.Island
var output := ""
var trace: FileAccess
var proof := []

func _initialize() -> void:
	if not OS.is_debug_build() or OS.get_cmdline_user_args().size() != 1:
		printerr("Expected debug Godot and -- /absolute/output/directory")
		quit(2)
		return
	output = OS.get_cmdline_user_args()[0]
	assert(output.is_absolute_path() and DirAccess.dir_exists_absolute(output))
	assert(Engine.get_version_info().hash.begins_with("ed1daf0bf"))
	controls()
	for scenario: String in ["quiet", "rain"]:
		var reference := {}
		for comparison: Array in [[1,32], [1,144], [4,32], [4,144]]:
			var result := measure(scenario, comparison[0], comparison[1], reference.is_empty())
			if reference.is_empty():
				reference = result
			assert(result == reference, "Frame-rate divergence: " + scenario + str(comparison))
			print("MATCH ", scenario, " ", comparison, " ", JSON.stringify(result))
		var clean: RefCounted = Island.create(true,true,true,true,true,true)
		assert(clean.awaken("village"))
		for t in range(1, Journeys.WINDOW + 1):
			assert(clean.advance_time(1))
			if scenario == "rain" and t == Journeys.RAIN_TICK:
				assert(clean.cast_power(clean.preview_power("rain", 0)).ok)
		assert(digest(clean.snapshot()) == reference.authority)
		print("CLEAN ", scenario, " snapshot, RNG and ordered ledger match")
	print("V1_PROBE_OK")
	quit()

func digest(value: Variant) -> String:
	return JSON.stringify(value).sha256_text()

func measure(scenario: String, rate: int, fps: int, save: bool) -> Dictionary:
	proof.clear()
	if save:
		trace = FileAccess.open(output.path_join(scenario + ".csv"), FileAccess.WRITE)
		trace.store_line("mode,tick,actor,decision,action,phase,loaded,budget_cm,end,reason,path_cm_xz")
	var play := Playback.new(scenario == "rain", observe)
	play.rate = rate
	var previous := 0
	@warning_ignore("integer_division")
	var frames := Journeys.WINDOW * fps / rate
	for f in range(1, frames + 1):
		@warning_ignore("integer_division")
		var now := f * 1000000 / fps
		play.spend(now - previous)
		previous = now
		# Sample the same presentation at four subframes per simulated second.
		if f * rate * 4 % fps == 0:
			for mode in ["original", "walking"]:
				for id in play.source.names:
					proof.append(str(play.position(mode, id)))
	assert(play.current.tick == Journeys.WINDOW and play.time_us == 0)
	var sim: RefCounted = play.source
	assert(sim.names.size() == 40 and sim.trips.size() == sim.source_jobs.size())
	var snapshot: Dictionary = sim.session.snapshot()
	while sim.busy() and sim.tick < Journeys.WINDOW + 180:
		observe(sim.advance())
	assert(not sim.busy())
	for row: Dictionary in sim.trips:
		if row.urgent and row.result != "source blocked":
			assert(row.depart == row.start)
		assert(row.result != "in progress")
		if row.pickup >= 0 and row.arrival >= 0:
			assert(row.depart < row.pickup and row.pickup < row.arrival)
	if save:
		trace.close()
		trace = null
		var jobs := FileAccess.open(output.path_join(scenario + ".json"), FileAccess.WRITE)
		jobs.store_line(JSON.stringify({"names":sim.names, "original":sim.source_jobs,
			"walking":sim.trips, "window":Journeys.WINDOW, "drain":sim.tick}))
		jobs.close()
	return {"authority":digest(snapshot), "rng":digest(snapshot.world.rng_streams),
		"motion":digest(proof), "reservations":digest(sim.trips), "through":sim.tick}

func observe(frame: Dictionary) -> void:
	for mode in ["original", "walking"]:
		if frame[mode].is_empty():
			continue
		assert(frame[mode].size() == 40)
		for id in frame[mode]:
			var s: Dictionary = frame[mode][id]
			if mode == "walking":
				assert(Playback.distance(s.path) <= s.budget + 0.0001)
				assert(not s.loaded or s.budget <= 120)
			var points := PackedStringArray()
			for p: Vector2i in s.path:
				points.append("%d %d" % [p.x, p.y])
			var row := [mode, str(frame.tick), str(id), str(s.decision), s.action,
				s.phase, str(int(s.loaded)), str(s.budget), str(s.end), s.reason, "|".join(points)]
			proof.append(row)
			if trace:
				trace.store_csv_line(row)

func controls() -> void:
	# Two actual Move quotes. Protected routes refuse a stone. The legal
	# placement remains in the spatial snapshot used by the segment test.
	var world: RefCounted = Island.create(true,true,true,true,true,true)
	assert(world.awaken("village") and world.advance_time(2))
	var target := {"entity_id":66, "x_cm":-1100, "z_cm":0}
	assert(world.preview_power("move", target).has("error"))
	target.x_cm = -1300
	assert(world.cast_power(world.preview_power("move", target)).ok)
	var live := Routes.obstacles(world.display_state().world)
	assert(Routes.obstruction(Vector2i(-1500,0), Vector2i(-1100,0), live) == "stone 66")
	assert(Routes.obstruction(Vector2i(-1500,-145), Vector2i(-1100,-145), live) == "")
	assert(Routes.obstruction(Vector2i(-1100,-2300), Vector2i(-820,-2050), live) == "meal table")
	assert(world.advance_time(22))
	var carrier: Dictionary = Routes.starts(world.display_state().world).filter(
		func(r): return r.action == "fetch_water").front()
	var test := Walker.new(carrier.home, 0)
	var loaded := test.begin(carrier, "")
	var distance := 0.0
	for tick in range(25,150):
		var motion := test.step(tick, live)
		assert(motion.reason == "")
		distance += Playback.distance(motion.path)
		if test.job.is_empty():
			break
	assert(loaded.pickup > 24 and loaded.arrival > loaded.pickup and test.pos == carrier.home)
	assert(carrier.back == [Vector2i(-1500,-145), carrier.home])
	assert(distance > 6078 and distance < 6081)
	print("CLEAR actual carrier path after Move ", distance, " cm")
	print("MOVE 66 accepted (-1300,0), guarded ford refused, clear lip and table corner verified")

	# Synthetic direct paths isolate closure during a step and simultaneous
	# urgent departures. No authoritative stone or emergency is invented.
	var a := Walker.new(Vector2i.ZERO, 0)
	var b := Walker.new(Vector2i.ZERO, 1)
	var route := {"actor":10, "decision":1, "action":"rest", "home":Vector2i.ZERO,
		"start":0, "end":12, "urgent":false, "partner":0, "hold":1,
		"out":[Vector2i(1000,0)], "back":[Vector2i.ZERO]}
	var old := a.begin(route, "")
	assert(old.release > 0)
	var urgent := route.merged({"decision":2, "start":1, "end":13,
		"urgent":true, "action":"tend_crops"}, true)
	var trip := a.begin(urgent, "")
	var peer := b.begin(urgent.merged({"actor":11, "decision":3}, true), "")
	a.step(2, [])
	b.step(2, [])
	assert(old.interrupt == 1 and trip.depart == 1 and peer.depart == 1)
	var stopped := a.pos
	var obstruction := [{"id":66, "stone":Vector2i(330,0)}]
	for t in [3,4,5]:
		var s := a.step(t, obstruction)
		assert(s.phase == "blocked" and s.reason == "stone 66" and a.pos == stopped)
		assert(trip.arrival == -1)
	for t in range(6,28):
		a.step(t, [])
	assert(trip.wait_ticks == 3 and trip.arrival == 12 and trip.finish == 21)
	print("FIXTURE simultaneous release 1, blocked 3..5 at ", stopped,
		", resumed 6, arrival ", trip.arrival, ", home ", trip.finish)
	b.cancel(2, "withdrawn")
	b.step(3, [])
	assert(peer.arrival == -1 and peer.finish == 3 and b.pos == Vector2i.ZERO)
	assert(Playback.at([Vector2i.ZERO,Vector2i(0,100),Vector2i(100,100)],0.5) == Vector2(0,100))
	print("FIXTURE interruption at 2, no arrival, home 3, corner interpolation verified")
