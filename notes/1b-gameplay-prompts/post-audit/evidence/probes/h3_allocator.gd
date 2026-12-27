extends SceneTree
## H3 · one accepted allocate_entity() call on an awakened session.
const Island = preload("res://app/gameplay/starting_island.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
const Save = preload("res://persistence/save_service.gd")

func flags_for(profile: String) -> Array:
	match profile:
		"rain", "powers": return [profile == "powers", false, false, false, false]
		"witnesses": return [true, false, false, false, false]
		"stories": return [true, true, false, false, false]
		"settlement": return [true, true, true, false, false]
		"drought": return [true, true, true, true, false]
		"focus": return [true, true, true, true, true]
	return [false, false, false, false, false]

func build(profile: String):
	var f: Array = flags_for(profile)
	var c := Callable(Island, "create")
	var s = c.callv(f.slice(0, c.get_argument_count()))
	if profile != "plain":
		var a := Callable(s, "awaken")
		assert(a.callv([profile] if a.get_argument_count() > 0 else []))
	return s

func _initialize() -> void:
	var profiles: Array = OS.get_cmdline_user_args()
	for profile: String in profiles:
		var s = build(profile)
		if profile != "plain": assert(s.advance_time(4))
		var before_valid: bool = Validation.valid_snapshot(s.snapshot())
		var id: int = s.allocate_entity()
		var after_valid: bool = Validation.valid_snapshot(s.snapshot())
		var adv1: bool = s.advance_time(1)
		var adv12: bool = s.advance_time(12)
		var tick: int = s.snapshot().world.tick
		var service = Save.new("test")
		var saved: Dictionary = service.save_snapshot("alloc_probe", s.snapshot())
		var cast_ok := false
		if profile != "plain" and s.has_method("cast_power"):
			cast_ok = s.cast_power(s.preview_power("rain", 1)).get("ok", false)
		print("H3 ", JSON.stringify({"profile": profile, "allocated": id, "valid_before": before_valid,
			"valid_after_alloc": after_valid, "advance_1": adv1, "advance_12": adv12, "tick_after": tick,
			"save_ok": saved.get("ok", false), "save_error": saved.get("error", ""), "cast_after": cast_ok}))
	print("H3_DONE")
	quit(0)
