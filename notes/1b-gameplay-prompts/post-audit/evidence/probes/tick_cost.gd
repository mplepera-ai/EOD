extends SceneTree
## Wall time of one advance_time(1) at several ticks. args: <profile> <marks> [rain20]
const Island = preload("res://app/gameplay/starting_island.gd")
func _initialize() -> void:
	var a: Array = OS.get_cmdline_user_args()
	var profile: String = a[0]
	var marks: Array = Array(a[1].split(",")).map(func(x): return int(x))
	var flags: Array = {"plain": [], "rain": [], "settlement": [true, true, true], "drought": [true, true, true, true], "focus": [true, true, true, true, true]}[profile]
	var c := Callable(Island, "create")
	var s = c.callv(flags.slice(0, mini(flags.size(), c.get_argument_count())))
	if profile != "plain": assert(s.awaken(profile))
	if a.size() > 2:
		assert(s.advance_time(20))
		assert(s.cast_power(s.preview_power("rain", 0)).ok)
	for m: int in marks:
		var now: int = s.snapshot().world.tick
		if m - 1 > now: assert(s.advance_time(m - 1 - now))
		var samples := []
		for i in 3:
			var t0 := Time.get_ticks_usec()
			var ok: bool = s.advance_time(1)
			samples.append((Time.get_ticks_usec() - t0) / 1000)
			if not ok: samples.append(-1)
		samples.sort()
		print("TC ", JSON.stringify({"profile": profile, "tick": s.snapshot().world.tick, "ms_min": samples[0], "ms_med": samples[1], "events": s.snapshot().ledger.events.size()}))
	quit(0)
