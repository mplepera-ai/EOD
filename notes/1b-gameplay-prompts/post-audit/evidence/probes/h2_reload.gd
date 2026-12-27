extends SceneTree
## Fresh process: load the slot written by h2_save_growth.gd, continue, then save again.
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
func _initialize() -> void:
	var slot: String = OS.get_cmdline_user_args()[0]
	var disk = Save.new("test")
	var t0 := Time.get_ticks_msec()
	var loaded: Dictionary = disk.load_slot(slot)
	var t1 := Time.get_ticks_msec()
	var s = Island.Session.new()
	var restored: bool = loaded.get("ok", false) and s.restore_candidate(loaded.snapshot)
	var tick: int = s.snapshot().world.tick if restored else -1
	var cont: bool = restored and s.advance_time(12)
	var again: Dictionary = disk.save_snapshot(slot + "_after", s.snapshot()) if cont else {}
	print("H2_FRESH ", JSON.stringify({"slot": slot, "loaded": loaded.get("ok", false), "load_error": loaded.get("error", ""),
		"load_ms": t1 - t0, "restored": restored, "tick": tick, "continued_12": cont, "resave_ok": again.get("ok", false),
		"resave_bytes": again.get("bytes", 0), "resave_error": again.get("error", "")}))
	quit(0)
