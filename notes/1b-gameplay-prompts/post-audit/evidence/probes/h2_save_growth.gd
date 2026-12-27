extends SceneTree
## H2 · real on-disk save size and per-tick cost across a long continuous session.
## args: <profile drought|focus> <route silence|rain20> <ticks,comma,separated> [reload]
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")

func _initialize() -> void:
	var a: Array = OS.get_cmdline_user_args()
	var profile: String = a[0]
	var route: String = a[1]
	var marks: Array = Array(a[2].split(",")).map(func(x): return int(x))
	var c := Callable(Island, "create")
	var flags := [true, true, true, true, profile == "focus"]
	var s = c.callv(flags.slice(0, c.get_argument_count()))
	assert(s.awaken(profile))
	var disk = Save.new("test")
	var slot := profile + "_" + route
	for mark: int in marks:
		var now: int = s.snapshot().world.tick
		if route == "rain20" and now < 20 and mark >= 20:
			assert(s.advance_time(20 - now))
			assert(s.cast_power(s.preview_power("rain", 0)).ok)
			now = 20
		var t0 := Time.get_ticks_usec()
		var ok: bool = s.advance_time(mark - now - 1) if mark - now > 1 else true
		var t1 := Time.get_ticks_usec()
		var one: bool = s.advance_time(1)
		var t2 := Time.get_ticks_usec()
		var snap: Dictionary = s.snapshot()
		var t3 := Time.get_ticks_usec()
		var valid: bool = Validation.valid_snapshot(snap)
		var t4 := Time.get_ticks_usec()
		var res: Dictionary = disk.save_snapshot(slot, snap)
		var t5 := Time.get_ticks_usec()
		var w: Dictionary = snap.world
		var spell: Dictionary = w.spell
		var body: String = Codec.new().encode(snap)
		var sizes := {}
		for k in ["frames", "gatherings", "jobs", "cells"]:
			if spell.has(k): sizes[k] = Codec.new().encode(spell[k]).length()
		sizes.ledger = Codec.new().encode(snap.ledger).length()
		sizes.villagers = Codec.new().encode(w.villagers).length()
		sizes.memories = Codec.new().encode(w.memories).length()
		var file_bytes := 0
		if res.get("ok", false): file_bytes = FileAccess.get_file_as_bytes(res.path).size()
		print("H2 ", JSON.stringify({"profile": profile, "route": route, "tick": w.tick, "advance_ok": ok and one,
			"bulk_ms": (t1 - t0) / 1000, "one_tick_ms": (t2 - t1) / 1000, "validate_ms": (t4 - t3) / 1000,
			"save_ms": (t5 - t4) / 1000, "save_ok": res.get("ok", false), "save_error": res.get("error", ""),
			"file_bytes": file_bytes, "snapshot_bytes": body.length(), "events": snap.ledger.events.size(),
			"memories": w.memories.size(), "frames": spell.get("frames", []).size(),
			"gatherings": spell.get("gatherings", []).size(), "parts": sizes,
			"reserve": spell.divine.reserve, "object": spell.get("sacred", {}).get("object", 0)}))
	# Reload from disk in-process, continue 12 ticks, compare against uninterrupted continuation.
	var loaded: Dictionary = disk.load_slot(slot)
	var r = Island.Session.new()
	var restored: bool = loaded.get("ok", false) and r.restore_candidate(loaded.snapshot)
	var cont_r: bool = restored and r.advance_time(12)
	var cont_s: bool = s.advance_time(12)
	print("H2_RELOAD ", JSON.stringify({"loaded": loaded.get("ok", false), "restored": restored,
		"continued": cont_r and cont_s, "same_after_12": restored and r.snapshot() == s.snapshot()}))
	print("H2_DONE")
	quit(0)
